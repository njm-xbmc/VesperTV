# Pairing relay

Server half of Add Playlist > **From my phone** when the phone is *not* on the TV's Wi-Fi
(the Wi-Fi path needs no server: the TV serves `assets/pair/pair.html` itself).

- `relay.py` — stdlib Python, memory-only, no access log. Stores one AES-GCM blob per session
  (`PUT /api/s/<id>`), hands it to the TV once (`GET /api/s/<id>`, then deleted), expires after
  10 min. It never receives the key: that lives in the QR code's URL fragment.
- **Vault** (same process, `/api/v/<id>`): Settings > Transfer > *Different network*
  (`lib/services/cloud_transfer.dart`). The app uploads its setup encrypted under a key derived
  from a 16-digit code; the relay keeps the ciphertext on disk in `PAIR_VAULT_DIR`
  (`/var/lib/pair-relay`, systemd `StateDirectory`) until its expiry (≤ 7 days), serves it to any
  number of GETs, and deletes it on expiry or a `DELETE` with the write token (stored hashed).
  Caps: 8 MB per blob, 2 GB total (507 when full); expired files are pruned every 5 min. Built so
  short-lived link codes for cloud sync reuse this vault with `X-Vault-Once: 1`:
  one download, one device, then deleted. Ordinary Transfer uploads remain multi-read.
- **Cloud sync** (`/api/sync/<id>`, `lib/services/cloud_sync.dart`): opaque ciphertext
  up to 4 MB, versioned with ETags and conditional uploads. Deleted after **90 days**
  without a GET/PUT (the UI calls this 3 months). GET, including 304, extends expiry
  at most once a day. Wrong token = 403, stale version = 412, over 4 MB = 413,
  over 1,200 requests/hour/IP = 429. Shares the vault's 2 GB disk cap (507).
  Files use an `s.` prefix, so even identical vault/sync ids never collide.
  Each sync has **6 device slots** (`SYNC_MAX_DEVICES`; 4 until 2026-12-18) identified by hashed
  random `X-Sync-Device` ids. A seventh device gets 403 plus `X-Sync-Error: device-limit` /
  `X-Sync-Max-Devices: 6`. Why 6 (owner, 2026-12-18): "easier to give away to users than to take away";
  reassess with growth. ~866 synced devices used ~8 GB a month (2026-12-18) and the Oracle server has
  10 TB/month, so the limit is a cap against abuse, not a cost. The app also caps a household at 6
  devices across its household sync and its profile syncs (`ProfileSync`, dev-notes/cloud-sync.md).
  `DELETE /api/sync/<id>/device` frees the caller's slot; 30 days idle frees it automatically.
  **Devices on this sync (2026-11-29):** `GET /api/sync/<id>/devices` (X-Vault-Token) lists the live
  slots (hash, last check-in, `you`, and the device's `X-Sync-Label`: its name sealed with the sync key,
  kept as is, unreadable here); `DELETE /api/sync/<id>/devices/<slot>` frees another device's slot and
  refuses that device for 30 days (`X-Sync-Error: device-removed`). Same nginx `/api/sync/` location.
  Reset (`X-Sync-Revoke: 1`) overwrites the old encrypted snapshot, drops its slots and leaves
  only an opaque reset marker for 30 days. Later PUTs on the old id return 410; GETs do not
  extend the marker's expiry. The relay never decrypts the snapshot or marker.
- **Play on TV** (`play_link.py`, 2026-12-07, `lib/services/play_on_tv/`): a phone on a sync asks one of the sync's
  TVs to play something when they aren't on the same Wi-Fi. While VesperTV is open on a TV of the sync, it holds one
  long-poll for its own place: `GET /api/sync/<id>/play` (50 s; 200 `{"id","from","b"}` or 204). A phone of the same
  sync posts the sealed message to `POST /api/sync/<id>/play/<slot>` and waits for the answer (30 s for the TV to take
  it, then 25 s): 200 + the TV's sealed answer, 409 `X-Play-Error: offline` (not open there) or `no-device` (not a live
  place of this sync), 504 `no-answer`. The TV answers with `POST /api/sync/<id>/play/reply` `{"id","b"}`. Every call
  needs the sync's `X-Vault-Token` and the caller's own `X-Sync-Device` holding a live place (403 `not-on-sync`); 410
  after a reset. Memory only (nothing on disk, a poll never touches the sync's meta), keyed by a hash of the sync id +
  place; message and answer are sealed on the devices (AES-GCM, a key every device of the sync derives from its
  secret): the relay can't read them. Caps: 16 KB bodies, 120 messages an hour per sync, the per-IP sync budget, 400
  TVs held open at once (503 + `Retry-After: 60`), 200 waiting phones, 5 queued per TV. `GET /api/sync/<id>/devices`
  adds `"play": true` for a place polling now. Same nginx `/api/sync/` location (its 60 s read timeout covers the 50 s
  poll and the phone's 55 s wait). Tests: `test_play_link.py`; `smoke_sync.py` sends one fixture message through.
- **Send log** (`POST /api/log`, Settings > Device & data, `lib/services/app_log.dart`): the app
  sends its redacted log as text with an `X-Log-Code` (`LOG-XXXXXX`); the relay posts it as a
  file to the owner's private Discord channel and keeps nothing. 1 MB cap, 5 an hour per IP (+
  nginx `pairlog` zone). The webhook URL is a secret: `PAIR_LOG_WEBHOOK=` in root-only
  `/etc/pair-relay.env` (`EnvironmentFile`), never in the repo; without it the route answers 503.
  **Issue helper (2026-11-21):** with `PAIR_LOG_READ_KEY=` (a long random string) in the same file, each
  sent log is also kept 14 days in `$PAIR_VAULT_DIR/logs/` (300 MB cap, oldest first) and
  `GET /api/log/LOG-XXXXXX` with header `X-Log-Key: <key>` returns it (403 wrong key, 404 unknown /
  expired). The same key is the GitHub Actions secret `VESPER_LOG_READ_KEY`, which
  `.github/workflows/issue-helper.yml` uses to read the log code a user puts in an issue. No key = old
  behaviour (Discord only, nothing kept). The GET falls under nginx `location /` (no nginx change).
- `pair.html` — copy `assets/pair/pair.html` next to `relay.py` (same file the TV serves).
- `hub.html` — Settings > Media Hub sources > **Manage from phone** (2026-11-11), served at `/hub`. It
  sends JSON-RPC `hub/list|set|remove|url|add` to `/mcp/<link>` like the Vesper phone page (`/ai`);
  the TV answers them in phone-only mode (`McpBridge`, `lib/services/hub_remote.dart`). Its page alone
  allows `img-src https:` for the add-ons' own logos (`ai_link.HUB_CSP`). Lives only here (the TV never
  serves it); deploy it next to `relay.py` with `ai_link.py`.
- `sync.html` — `/sync`, the page a Link a device QR opens without the app (shows the code
  from the link's `#`, never sent here; "Open VesperTV" button). `relay.py` also serves
  `/.well-known/assetlinks.json` (Android App Link for `com.nox.nox_iptv`, release cert), so
  a phone's camera opens VesperTV directly. Deployed 2026-11-20 (owner OK): `relay.py` +
  `sync.html` copied to `/opt/pair-relay/`, backup `relay.py.bak.20261120-200444`, only
  pair-relay restarted.
- `pair-relay.service` — systemd unit (`DynamicUser`, read-only filesystem, 128 MB cap).

## Local tests (no server access)

From the repository root:

```sh
python -m unittest discover -s tools/pair_relay -p 'test_*.py' -v
```

Standard library only; binds an ephemeral loopback port and uses a temporary folder,
fixture tokens and a patched clock. Covers 90-day expiry/pruning, daily touch (including
304), the exact 4 MB cap, 429 per IP/hour, 412/403/304, seventh-device GET/PUT refusal,
the hourly traffic counters (bytes by kind, sync GET 200 / 304, PUTs; no ids in the line),
leave and 30-day slot expiry, reset wipe/410/fixed marker expiry, hashed device metadata,
single-use links versus multi-read Transfer, device-header enforcement and shared disk cap.
`test_play_link.py` (Play on TV): a message to a polling TV and its answer back, offline / no-answer / no-device,
only live places with the sync's token, size and per-sync limits, a reset sync, the devices list's `play` flag, and
nothing written to disk. All expiry checks use a patched clock. The smoke runs only against a disposable local relay.

## Device-limit / reset-wipe redeploy (pending owner approval)

**Do not execute these commands until the owner approves the exact commands for that
session.** Read the owner's private VPS notes first to resolve the SSH destination and
nginx config path. Keep these private details out of this public repository.

1. Run the local tests above. The initial sync route is already deployed; this update
   replaces **only `relay.py`** and uses the reviewed smoke helper. Stage those two files
   only after approval. Do not copy `pair.html`, a systemd unit, an environment file or
   nginx config. No install, daemon-reload, enable or nginx reload is needed.
2. The existing `/api/sync/` prefix location also proxies `/api/sync/<id>/device` and the
   new headers. Keep its **4 MB** body limit, overwritten `X-Real-IP`, no access log and
   all current pairing/vault/log/download locations. For a fresh install, the sample
   `nginx-pair.conf` includes that location; the generic pairing route caps bodies at 8 KB.
3. Leave `PAIR_SYNC_REQUIRE_DEVICE` **unset or 0** for +609/+610 compatibility: those test
   clients send no device id and are not counted. Modern clients are counted immediately.
   Requiring the header (`PAIR_SYNC_REQUIRE_DEVICE=1`) is a separate owner-approved rollout
   after those old clients are retired. Do not edit `/etc/pair-relay.env` for this update.
4. Resolve the two reviewed staged paths from the private notes before submitting these
   exact server commands for approval (run as the service administrator):

```sh
set -eu
# Set these to the reviewed, absolute paths before requesting approval:
: "${PAIR_RELAY_STAGED:?reviewed staged relay.py path}"
: "${PAIR_SMOKE_STAGED:?reviewed staged smoke_sync.py path}"
python3 -m py_compile "$PAIR_RELAY_STAGED" "$PAIR_SMOKE_STAGED"
nginx -t
cp /opt/pair-relay/relay.py /opt/pair-relay/relay.py.bak.$(date +%Y%m%d-%H%M%S)
cp "$PAIR_RELAY_STAGED" /opt/pair-relay/relay.py
systemctl restart pair-relay
systemctl is-active pair-relay
python3 "$PAIR_SMOKE_STAGED" http://127.0.0.1:8930
python3 "$PAIR_SMOKE_STAGED" https://pair.vespertv.app
```

`set -eu` stops before service actions on failed syntax/config validation. Restart
**only pair-relay**. Never restart nginx or Tuliprox; this relay-only update needs no nginx
reload. If validation or either smoke fails, stop and inspect. Do not automatically retry,
deploy other files or delete user data. Resolve the exact timestamped backup and get approval
for any rollback command. No certificates, keys or private environment files need changing.

`smoke_sync.py` creates one random disposable 16 KB fixture under `/api/sync/`, verifies
GET/304/412/update, seventh-device refusal on GET and PUT (`MAX_DEVICES` = 6: against a relay
still on 4 it fails until the new relay.py is deployed), leaving/replacing a slot, then reset
overwrite and 410 on the old id. It deletes its own marker in `finally`, then checks 404.
All device ids and tokens are random fixtures and are never printed. The public smoke also
verifies the nginx body limit/proxy route and new `/device` endpoint. It sends no logs, calls
no Discord API and touches no existing user blob. Record approved rollout/smoke results
in root `HANDOFF.md` and lasting server changes in the owner's private VPS notes.

## Play on TV redeploy (deployed 2026-12-07, owner: "Deploy the vps")

**Deployed 2026-12-07** (both smoke runs passed, local and public). Same rules as above for any redeploy: the owner approves the exact commands first; private details from the owner's
VPS notes. Files: `relay.py` (routes + the devices list's `play` flag), the new `play_link.py` (next to `relay.py`, it
is imported), and the updated `smoke_sync.py`. No nginx, unit or env change.

```sh
set -eu
: "${PAIR_RELAY_STAGED:?reviewed staged relay.py path}"
: "${PAIR_PLAY_STAGED:?reviewed staged play_link.py path}"
: "${PAIR_SMOKE_STAGED:?reviewed staged smoke_sync.py path}"
python3 -m py_compile "$PAIR_RELAY_STAGED" "$PAIR_PLAY_STAGED" "$PAIR_SMOKE_STAGED"
nginx -t
cp /opt/pair-relay/relay.py /opt/pair-relay/relay.py.bak.$(date +%Y%m%d-%H%M%S)
cp "$PAIR_PLAY_STAGED" /opt/pair-relay/play_link.py
cp "$PAIR_RELAY_STAGED" /opt/pair-relay/relay.py
systemctl restart pair-relay
systemctl is-active pair-relay
python3 "$PAIR_SMOKE_STAGED" http://127.0.0.1:8930
python3 "$PAIR_SMOKE_STAGED" https://pair.vespertv.app
```

Restart only pair-relay. Rollback: the timestamped `relay.py.bak.*` back in place (the old relay ignores
`play_link.py`). Watch `journalctl -u pair-relay` and the service's memory after a day: every open TV on a sync holds
one thread for its poll (`MAX_POLLERS` 400 caps it).

## Remote assistance deploy (deployed 2026-12-09, owner: "Yes deploy the vps")

Files: `relay.py` (the `/help` page + `/api/assist/` routes; nothing else differed from the live one), the new
`assist_link.py` and `assist.html` next to it. Staged in `/tmp/assist-stage`, `py_compile` + `test_assist_link`
(11) on the VPS, `relay.py` backed up (`relay.py.bak.20261209-200259`), restart pair-relay only, smoke local + public.
nginx (backup `nginx.conf.bak.assist-20261209-200309`, `nginx -t`, reload): a zone next to `pairlog`,
`limit_req_zone $binary_remote_addr zone=pairassist:1m rate=20r/s;`, and in the pair server after `/api/sync/`:

```nginx
location /api/assist/ {
    client_max_body_size 1m;          # frames: the relay caps them at 768 KB
    limit_req zone=pairassist burst=40 nodelay;
    limit_req_status 429;
    proxy_pass http://127.0.0.1:8930;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_read_timeout 35s;           # long polls answer within 25 s
}
```

Checked over https: `/help` 200, a full session with `assist_host_sim.mjs` + a scripted helper (join, check number,
frames, keys, bye), a 700 KB frame 204 (900 KB = the relay's 400, not nginx's 413). Rollback: the `relay.py.bak`
back in place + the nginx backup, `nginx -t`, reload.

## Remote assistance mouse page (deployed 2026-12-11, owner: "Yes")

`assist.html` only (clicks, holds, wheel, right-click = Back; also the undeployed 096f5dc3 wording). The relay reads
the page on every request: no restart, nginx untouched. Backup `/opt/pair-relay/assist.html.bak.20261211-142136`;
`test_assist_page.mjs` 12 passed first; https `/help` 200 and the served page's sha256 = the repo file (LF).
Rollback: the backup back in place.

## Fresh install (VPS)

```sh
mkdir -p /opt/pair-relay
cp relay.py /opt/pair-relay/ && cp ../../assets/pair/pair.html /opt/pair-relay/
cp pair-relay.service /etc/systemd/system/
systemctl daemon-reload && systemctl enable --now pair-relay
```

Certificate: add the host to the port-80 `server_name`, `mkdir -p /var/www/certbot`, then
`certbot certonly --webroot -w /var/www/certbot -d pair.vespertv.app`.

nginx: append `nginx-pair.conf` inside the `http {}` block (its own `server`, certificate,
`access_log off`, 8 KB body, 5 r/s + burst 20 per IP; `/api/v/` allows 8 MB bodies and 10
uploads/deletes a minute per IP). For an existing install, follow the scoped update above; preserve existing locations.
Back up first, validate with `nginx -t`, and reload nginx so existing streams keep going.

Live since 2026-10-13: `https://pair.vespertv.app` (Cloudflare A record, DNS only).

The app's relay address is `kPairRelayBase` in `lib/services/phone_pairing_service.dart`.

## Forks: run your own relay

`pair.vespertv.app` serves the official VesperTV app only. If you fork the app, deploy this folder
on your own server and point `kPairRelayBase` at it — don't ship a build that uses ours.

App calls (the TV's poll and all vault calls) send `X-VesperTV-App` (`kRelayAppHeaders`). The
relay logs an hourly count of calls with/without it (`journalctl -u pair-relay`) and, with
`PAIR_REQUIRE_APP=1` (on in `pair-relay.service` since 2026-10-17), rejects calls without it with
403. 1.0.14/1.0.15 installs don't send the header, so their Transfer and From-phone pairing stop
working until they update. It's not a secret, only a speed bump: a fork that
copies the header on purpose is deliberate abuse and can be blocked at nginx.

**Traffic line (2026-12-18).** Next to that count, once an hour, the relay prints one line of totals
(no ids, tokens or addresses), counted where each request is read and its answer written (request
line, headers and body both ways):

    traffic last hour: in 2.1 MB, out 11.4 MB (in/out: sync 1.6 MB/10.2 MB, vault 12 KB/900 KB, ai+mcp 300 KB/240 KB, other 150 KB/60 KB); sync GET 200=310 304=5120, PUT=290

Kinds: sync (`/api/sync/<id>` + devices), vault (`/api/v/`), logs (`/api/log`), assist (`/api/assist/`,
`/help`), ai+mcp (`/api/ai/`, `/mcp/`, `/oauth/`, `/ai`, `/hub`), play (`/api/sync/<id>/play`), other
(pairing, pages). A kind with no bytes that hour is left out.
