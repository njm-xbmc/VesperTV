#!/usr/bin/env python3
"""VesperTV pairing relay — the "phone not on this Wi-Fi" path of
Add Playlist > "From my phone" (lib/services/phone_pairing_service.dart).

The phone encrypts the playlist form in the browser (AES-GCM, key only in the
QR code's URL fragment) and PUTs the ciphertext here; the TV polls with GET
and the blob is deleted on first read or after TTL seconds. This process
never sees a key or a plaintext, keeps everything in memory only, and logs
no request lines or bodies.

    GET  /p             -> the phone form (pair.html)
    PUT  /api/s/<id>    -> store {"iv","ct"} once (409 if already there)
    GET  /api/s/<id>    -> 200 + delete, or 404

It also hosts the **vault** for Settings > Transfer to another device >
Different network (lib/services/cloud_transfer.dart): opaque ciphertext
blobs on disk, each with an expiry and a write token (only its SHA-256 is
kept). The app derives id, token and key from the code; nothing here can
decrypt a blob. Expired blobs are deleted.

    PUT    /api/v/<id>  -> store/replace; headers X-Vault-Token, X-Vault-Ttl
                           (seconds). 409 if the id has another token.
    GET    /api/v/<id>  -> 200 + blob (any number of times until expiry,
                           or once when stored with X-Vault-Once: 1), 404
    DELETE /api/v/<id>  -> 204 (X-Vault-Token must match), 404

**Cloud sync** (lib/services/cloud_sync.dart, dev-notes/cloud-sync.md) keeps
one encrypted snapshot per sync secret in the same folder, versioned so two
devices can't overwrite each other blindly. It expires SYNC_TTL after the
last device checked in (GET or PUT).

    GET    /api/sync/<id> -> 200 + blob + ETag "<version>"; 304 when
                             If-None-Match matches; 404
    PUT    /api/sync/<id> -> 204 + ETag; X-Vault-Token, If-Match "<version>"
                             ("0" = create). 412 version changed, 403 token
    DELETE /api/sync/<id> -> 204 (X-Vault-Token must match), 404
    DELETE /api/sync/<id>/device -> 204: frees this device's slot
                             (X-Vault-Token + X-Sync-Device), 404
    GET    /api/sync/<id>/devices -> 200 JSON: the live slots (hashed id,
                             last check-in, "you" for the caller's own
                             X-Sync-Device), the limit (X-Vault-Token), 404
    DELETE /api/sync/<id>/devices/<slot> -> 204: frees another device's
                             slot and marks it removed (X-Vault-Token)

**At most SYNC_MAX_DEVICES (6) devices per sync** (owner, 2026-11-04; 4
until 2026-12-18: ~866 synced devices used ~8 GB a month, so the limit is
only there against abuse, not for cost). Each
device sends a random X-Sync-Device id on every sync call; the meta keeps
a hash of it and its last check-in. A new id past the limit gets 403 with
X-Sync-Error: device-limit. The limit is per sync (secret), not per link
code, so a new link code or the recovery code doesn't get around it. A
device silent for SYNC_DEVICE_IDLE loses its slot (lost or sold box).
Any device of the sync can list the slots and free one (Settings > Sync >
Devices on this sync, 2026-11-29: a Reddit user couldn't tell which of
his 4 were taken). Each device may send its name sealed with the sync's
key (X-Sync-Label, base64url): the relay keeps it beside the slot as is
and can't read it; a device refused for the limit can still list them. A freed slot's hash is kept in "gone" for
SYNC_DEVICE_IDLE: that device gets 403 X-Sync-Error: device-removed instead
of quietly taking a place again (linking it again gives it a new id).

**Reset sync code** PUTs a small "reset" marker with X-Sync-Revoke: 1: the
snapshot is overwritten, the device list dropped, further PUTs get 410,
and the marker itself is deleted after SYNC_REVOKED_TTL (devices that
were offline still learn the code was reset if they come back by then).

App calls (the TV's GET /api/s/<id> and everything under /api/v/) carry
`X-VesperTV-App`, so forks that kept this relay's address can be told
apart. PAIR_REQUIRE_APP=1 rejects calls without it (403); until then they
are only counted (hourly line on stderr, no ids) — 1.0.14/1.0.15 don't
send it yet. The phone's browser PUT /api/s/<id> is never checked.

**Traffic** (2026-12-18): every request's bytes in (request line, headers,
body) and out (status, headers, body) are counted by kind (sync, vault,
logs, assist, ai+mcp, play, other) and printed once an hour on stderr
next to the app-calls line, with the sync GETs answered 200 / 304 and the
sync PUTs. Totals only: no ids, tokens or addresses.

It also forwards **Send log** (Settings > Help, lib/services/
app_log.dart) to the owner's private Discord channel. The app redacts the
text first. With PAIR_LOG_READ_KEY set, the log is also kept for 14 days
(LOG_KEEP) so the GitHub issue helper can read it from the code a user
puts in an issue (.github/workflows/issue-helper.yml); it is never shown
to anyone else.

    POST   /api/log     -> 204; text/plain body (<= 1 MB), X-Log-Code
                           header (LOG-XXXXXX). 429 after LOG_PER_HOUR per
                           IP, 503 without PAIR_LOG_WEBHOOK or
                           PAIR_LOG_READ_KEY, 502 if neither Discord nor the
                           store took it.
    GET    /api/log/<code> -> 200 text/plain with the right X-Log-Key
                           header (403 otherwise), 404 if unknown/expired or
                           without PAIR_LOG_READ_KEY.

PAIR_LOG_WEBHOOK (the Discord webhook URL) and PAIR_LOG_READ_KEY are
secrets: they live only in /etc/pair-relay.env on the VPS (the key also in
the repo's VESPER_LOG_READ_KEY Actions secret), never in the repo.

**Play on TV** (play_link.py): a phone of a sync asks one of the sync's
TVs to play something through a long-poll; messages are sealed on the
devices and kept in memory only (at most 30 s).

    GET  /api/sync/<id>/play, POST /api/sync/<id>/play/<slot>,
    POST /api/sync/<id>/play/reply   (see play_link.py)

**Vesper AI link** (ai_link.py): an AI app's MCP requests and the phone
page reach the viewer's TV through a long-poll; nothing is stored.

    POST /mcp/<secret>, GET /mcp/<secret>, GET /ai,
    GET /api/ai/poll, POST /api/ai/reply   (see ai_link.py)

Stdlib only. Listens on 127.0.0.1; nginx terminates TLS in front of it.
"""
import hashlib
import hmac
import json
import os
import re
import sys
import threading
import time
import urllib.error
import urllib.request
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import ai_link
import assist_link
import play_link

HOST = os.environ.get("PAIR_HOST", "127.0.0.1")
PORT = int(os.environ.get("PAIR_PORT", "8930"))
PAGE = os.environ.get("PAIR_PAGE", os.path.join(os.path.dirname(__file__), "pair.html"))
# Link a device's QR (2026-11-20): https://<this host>/sync#<16-digit code>.
# Android opens VesperTV for it (an App Link, verified with ASSET_LINKS);
# elsewhere this page shows the code. The code is after the #, which
# browsers never send: it never reaches this server.
SYNC_PAGE = os.environ.get(
    "PAIR_SYNC_PAGE", os.path.join(os.path.dirname(__file__), "sync.html"))
ASSIST_PAGE = os.environ.get(
    "PAIR_ASSIST_PAGE", os.path.join(os.path.dirname(__file__), "assist.html"))
# A fork running its own relay (B2B VESPER TV on Fly.io) sets its own app.
_APP_PACKAGE = os.environ.get("PAIR_APP_PACKAGE", "com.nox.nox_iptv")
_APP_CERT = os.environ.get(
    "PAIR_APP_CERT",
    "C9:2A:34:6A:C5:B6:19:1A:37:3B:35:72:FA:0F:BD:72:"
    "AB:DD:5F:64:DB:49:7B:D3:21:61:7B:8C:C4:56:24:31")
ASSET_LINKS = json.dumps([{
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
        "namespace": "android_app",
        "package_name": _APP_PACKAGE,
        # The release signing certificate (CLAUDE.md §5).
        "sha256_cert_fingerprints": [_APP_CERT],
    },
}]).encode()
TTL = 600            # seconds a blob may wait for its TV
MAX_BODY = 8 * 1024  # an encrypted form is well under 2 KB
MAX_ITEMS = 2000     # memory cap; oldest are dropped first

ID_RE = re.compile(r"^/api/s/([A-Za-z0-9_-]{16,64})$")

VAULT_DIR = os.environ.get("PAIR_VAULT_DIR", "/var/lib/pair-relay")
VAULT_MAX_TTL = 7 * 24 * 3600          # raise for cloud sync later
VAULT_MAX_BODY = 8 * 1024 * 1024       # a gzipped setup is ~100-300 KB
VAULT_MAX_TOTAL = 2 * 1024 * 1024 * 1024  # disk cap for all blobs
VAULT_PRUNE_EVERY = 300
VAULT_ID_RE = re.compile(r"^/api/v/([A-Za-z0-9_-]{22,64})$")
TOKEN_RE = re.compile(r"^[A-Za-z0-9_-]{32,128}$")

SYNC_ID_RE = re.compile(r"^/api/sync/([A-Za-z0-9_-]{22,64})$")
SYNC_TTL = 90 * 24 * 3600              # deleted after 3 months unused (owner)
SYNC_TOUCH_EVERY = 24 * 3600           # GETs rewrite the expiry once a day
SYNC_MAX_BODY = 4 * 1024 * 1024        # heavy user ~600 KB gzipped (2026-11-04)
SYNC_PER_HOUR = 1200                   # requests per IP (memory only)
SYNC_MAX_DEVICES = 6                   # owner, 2026-11-04 (3), 2026-11-13 (4), 2026-12-18 (6)
SYNC_DEVICE_IDLE = 30 * 24 * 3600      # a silent device's slot frees up
SYNC_DEVICE_TOUCH = 3600               # last-seen rewritten at most hourly
SYNC_REVOKED_TTL = 30 * 24 * 3600      # how long a reset marker stays
DEVICE_HEADER = "X-Sync-Device"
LABEL_HEADER = "X-Sync-Label"
LABEL_RE = re.compile(r"^[A-Za-z0-9_-]{40,600}$")
DEVICE_RE = re.compile(r"^[A-Za-z0-9_-]{16,64}$")
SYNC_DEVICE_RE = re.compile(r"^/api/sync/([A-Za-z0-9_-]{22,64})/device$")
SYNC_DEVICES_RE = re.compile(
    r"^/api/sync/([A-Za-z0-9_-]{22,64})/devices(?:/([0-9a-f]{32}))?$")
# Play on TV (play_link.py): the TV's poll, a phone's message to a place,
# the TV's answer.
SYNC_PLAY_RE = re.compile(
    r"^/api/sync/([A-Za-z0-9_-]{22,64})/play(?:/([0-9a-f]{32}|reply))?$")
# Test builds +609/+610 send no device id; turn on once those are gone.
REQUIRE_DEVICE = os.environ.get("PAIR_SYNC_REQUIRE_DEVICE", "") == "1"
VERSION_RE = re.compile(r'^(?:W/)?"?(\d{1,12})"?$')
_sync_hits = {}  # ip -> (hour bucket, count)

APP_HEADER = "X-VesperTV-App"
REQUIRE_APP = os.environ.get("PAIR_REQUIRE_APP", "") == "1"
APP_REPORT_EVERY = 3600

LOG_WEBHOOK = os.environ.get("PAIR_LOG_WEBHOOK", "")
LOG_MAX_BODY = 1024 * 1024
LOG_PER_HOUR = 5
LOG_CODE_RE = re.compile(r"^LOG-[2-9A-HJ-NP-Z]{6}$")
LOG_READ_KEY = os.environ.get("PAIR_LOG_READ_KEY", "")
LOG_KEEP = 14 * 24 * 3600
LOG_STORE_MAX = 300 * 1024 * 1024  # oldest logs go first past this
LOG_GET_RE = re.compile(r"^/api/log/(LOG-[2-9A-HJ-NP-Z]{6})$")
_log_lock = threading.Lock()
_log_hits = {}  # ip -> [timestamps in the last hour]

_vault_lock = threading.Lock()
_app_lock = threading.Lock()
_app_counts = {"app": 0, "other": 0}

# Traffic per hour (totals only: never ids, tokens or addresses).
TRAFFIC_KINDS = ("sync", "vault", "logs", "assist", "ai+mcp", "play", "other")
_traffic_lock = threading.Lock()


def _traffic_zero():
    t = {k: [0, 0] for k in TRAFFIC_KINDS}  # kind -> [bytes in, bytes out]
    t["sync_get_200"] = t["sync_get_304"] = t["sync_put"] = 0
    return t


_traffic = _traffic_zero()


def _traffic_kind(path):
    """Which line a request's bytes go on, from its path alone."""
    if path.startswith("/api/sync/"):
        return "play" if SYNC_PLAY_RE.match(path) else "sync"
    if path.startswith("/api/v/"):
        return "vault"
    if path.startswith("/api/log"):
        return "logs"
    if path.startswith("/api/assist/") or path in ("/help", "/help/"):
        return "assist"
    if (path.startswith("/api/ai/") or path.startswith("/mcp/")
            or path.startswith("/oauth/") or path.startswith("/.well-known/oauth")
            or path in ("/ai", "/ai/", "/hub", "/hub/")):
        return "ai+mcp"
    return "other"


def _traffic_add(path, method, status, got, sent):
    kind = _traffic_kind(path)
    with _traffic_lock:
        _traffic[kind][0] += got
        _traffic[kind][1] += sent
        if kind == "sync" and SYNC_ID_RE.match(path):
            if method == "GET" and status in (200, 304):
                _traffic[f"sync_get_{status}"] += 1
            elif method == "PUT":
                _traffic["sync_put"] += 1


def _mb(n):
    return f"{n / 1e6:.1f} MB" if n >= 100_000 else f"{n / 1e3:.0f} KB"


def _traffic_line():
    """The hourly traffic line, and the counters start again. None when
    nothing came in."""
    global _traffic
    with _traffic_lock:
        t, _traffic = _traffic, _traffic_zero()
    total_in = sum(t[k][0] for k in TRAFFIC_KINDS)
    total_out = sum(t[k][1] for k in TRAFFIC_KINDS)
    if not total_in and not total_out:
        return None
    parts = ", ".join(f"{k} {_mb(t[k][0])}/{_mb(t[k][1])}"
                      for k in TRAFFIC_KINDS if t[k][0] or t[k][1])
    return (f"traffic last hour: in {_mb(total_in)}, out {_mb(total_out)} "
            f"(in/out: {parts}); sync GET 200={t['sync_get_200']} "
            f"304={t['sync_get_304']}, PUT={t['sync_put']}")


class _Counted:
    """A request's rfile / wfile that counts the bytes going through it."""

    __slots__ = ("_f", "n")

    def __init__(self, f):
        self._f = f
        self.n = 0

    def read(self, *a):
        b = self._f.read(*a)
        self.n += len(b)
        return b

    def readline(self, *a):
        b = self._f.readline(*a)
        self.n += len(b)
        return b

    def readinto(self, buf):
        n = self._f.readinto(buf)
        self.n += n or 0
        return n

    def write(self, b):
        r = self._f.write(b)
        self.n += len(b)
        return r

    def __getattr__(self, name):
        return getattr(self._f, name)


def _app_reporter():
    while True:
        time.sleep(APP_REPORT_EVERY)
        with _app_lock:
            app, other = _app_counts["app"], _app_counts["other"]
            _app_counts["app"] = _app_counts["other"] = 0
        if app or other:
            print(f"app calls last hour: {app} with {APP_HEADER}, {other} "
                  f"without ({'rejected' if REQUIRE_APP else 'allowed'})",
                  file=sys.stderr, flush=True)
        line = _traffic_line()
        if line:
            print(line, file=sys.stderr, flush=True)


def _vault_paths(vid):
    return (os.path.join(VAULT_DIR, vid + ".bin"),
            os.path.join(VAULT_DIR, vid + ".meta"))


def _vault_meta(vid):
    """The blob's {"exp", "tok", "size"}, or None if missing/expired."""
    blob, meta = _vault_paths(vid)
    try:
        with open(meta, "r", encoding="utf-8") as f:
            m = json.load(f)
    except (OSError, ValueError):
        return None
    if m.get("exp", 0) <= time.time():
        _vault_remove(vid)
        return None
    return m


def _vault_remove(vid):
    for p in _vault_paths(vid):
        try:
            os.remove(p)
        except OSError:
            pass


def _vault_total():
    total = 0
    try:
        for name in os.listdir(VAULT_DIR):
            if name.endswith(".bin"):
                try:
                    total += os.path.getsize(os.path.join(VAULT_DIR, name))
                except OSError:
                    pass
    except OSError:
        pass
    return total


def _vault_prune():
    now = time.time()
    with _vault_lock:
        try:
            names = os.listdir(VAULT_DIR)
        except OSError:
            return
        for name in names:
            path = os.path.join(VAULT_DIR, name)
            if name.endswith(".meta"):
                try:
                    with open(path, "r", encoding="utf-8") as f:
                        exp = json.load(f).get("exp", 0)
                except (OSError, ValueError):
                    exp = 0
                if exp <= now:
                    _vault_remove(name[:-5])
            elif name.endswith(".tmp") or (
                    name.endswith(".bin")
                    and not os.path.exists(path[:-4] + ".meta")):
                # Half-written upload or orphan blob (crash mid-write).
                try:
                    if now - os.path.getmtime(path) > 60:
                        os.remove(path)
                except OSError:
                    pass


def _vault_pruner():
    while True:
        _vault_prune()
        _log_prune()
        time.sleep(VAULT_PRUNE_EVERY)


def _log_dir():
    return os.path.join(VAULT_DIR, "logs")


def _log_save(code, body):
    """Keeps a sent log for the issue helper; False if it couldn't."""
    if not LOG_READ_KEY:
        return False
    d = _log_dir()
    path = os.path.join(d, code + ".txt")
    try:
        os.makedirs(d, mode=0o700, exist_ok=True)
        with _log_lock:
            with open(path + ".tmp", "wb") as f:
                f.write(body)
            os.replace(path + ".tmp", path)
            now = time.time()
            os.utime(path, (now, now))
    except OSError as e:
        print(f"log {code}: not kept ({e.__class__.__name__})",
              file=sys.stderr, flush=True)
        return False
    _log_prune()
    return True


def _log_prune():
    """Drops logs older than LOG_KEEP, then the oldest past LOG_STORE_MAX."""
    d = _log_dir()
    now = time.time()
    with _log_lock:
        try:
            names = os.listdir(d)
        except OSError:
            return
        kept = []
        for name in names:
            path = os.path.join(d, name)
            try:
                st = os.stat(path)
            except OSError:
                continue
            old = now - st.st_mtime
            if old > LOG_KEEP or (name.endswith(".tmp") and old > 60):
                try:
                    os.remove(path)
                except OSError:
                    pass
            elif name.endswith(".txt"):
                kept.append((st.st_mtime, st.st_size, path))
        total = sum(size for _, size, _ in kept)
        for _, size, path in sorted(kept):
            if total <= LOG_STORE_MAX:
                break
            try:
                os.remove(path)
                total -= size
            except OSError:
                pass


def _token_hash(token):
    return hashlib.sha256(token.encode("ascii")).hexdigest()


def _write_atomic(path, data):
    tmp = path + ".tmp"
    with open(tmp, "wb") as f:
        f.write(data)
    os.replace(tmp, path)

_lock = threading.Lock()
_store = {}  # id -> (created, body bytes)


def _prune(now):
    for k in [k for k, (t, _) in _store.items() if now - t > TTL]:
        del _store[k]
    while len(_store) > MAX_ITEMS:
        del _store[min(_store, key=lambda k: _store[k][0])]


def _load_page():
    with open(PAGE, "rb") as f:
        return f.read()


class Handler(BaseHTTPRequestHandler):
    server_version = "pair"
    sys_version = ""

    def log_message(self, fmt, *args):  # no access log: URLs carry session ids
        pass

    def setup(self):
        super().setup()
        self.rfile = _Counted(self.rfile)
        self.wfile = _Counted(self.wfile)

    def send_response(self, code, message=None):
        self._status = code
        super().send_response(code, message)

    def handle_one_request(self):
        # Keep-alive runs several requests on one connection: count each.
        got, sent = self.rfile.n, self.wfile.n
        self._status = 0
        self.path = ""
        try:
            super().handle_one_request()
        finally:
            if self.path:
                _traffic_add(self.path.split("?", 1)[0], self.command,
                             self._status, self.rfile.n - got,
                             self.wfile.n - sent)

    def do_GET(self):
        self._do_get()

    def do_POST(self):
        self._do_post()

    def _send(self, code, body=b"", ctype="application/json", csp=None):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("Referrer-Policy", "no-referrer")
        self.send_header("X-Content-Type-Options", "nosniff")
        if ctype.startswith("text/html"):
            self.send_header(
                "Content-Security-Policy",
                csp
                or "default-src 'none'; style-src 'unsafe-inline'; "
                "script-src 'unsafe-inline'; connect-src 'self'; "
                "form-action 'none'; base-uri 'none'; frame-ancestors 'none'",
            )
        self.end_headers()
        if body:
            self.wfile.write(body)

    def _app_ok(self):
        """Counts an app call; False (403 sent) if it lacks the app header
        while PAIR_REQUIRE_APP is on."""
        ok = bool(self.headers.get(APP_HEADER))
        with _app_lock:
            _app_counts["app" if ok else "other"] += 1
        if ok or not REQUIRE_APP:
            return True
        self._send(403)
        return False

    def _do_get(self):
        path, _, query = self.path.partition("?")
        if ai_link.oauth_get(self, path, query):
            return
        if path in ("/", "/p", "/p/"):
            try:
                return self._send(200, _load_page(), "text/html; charset=utf-8")
            except OSError:
                return self._send(500)
        if path == "/.well-known/assetlinks.json":
            return self._send(200, ASSET_LINKS)
        if path in ("/help", "/help/"):
            # Remote assistance's helper page (assist_link.py)
            try:
                with open(ASSIST_PAGE, "rb") as f:
                    return self._send(
                        200, f.read(), "text/html; charset=utf-8",
                        csp="default-src 'none'; style-src 'unsafe-inline'; "
                        "script-src 'unsafe-inline'; connect-src 'self'; img-src blob: data:; "
                        "form-action 'none'; base-uri 'none'; frame-ancestors 'none'")
            except OSError:
                return self._send(500)
        if path.startswith("/api/assist/"):
            if not self._app_ok():
                return
            if assist_link.route_get(self, path):
                return
        if path in ("/sync", "/sync/"):
            try:
                with open(SYNC_PAGE, "rb") as f:
                    return self._send(200, f.read(), "text/html; charset=utf-8")
            except OSError:
                return self._send(500)
        if path in ("/ai", "/ai/"):
            return ai_link.phone_page(self)
        if path in ("/hub", "/hub/"):
            return ai_link.hub_page(self)
        mcp = ai_link.SECRET_RE.match(path)
        if mcp:
            return ai_link.mcp_get(self, mcp.group(1))
        if path == "/api/ai/poll":
            if not self._app_ok():
                return
            return ai_link.poll(self)
        lg = LOG_GET_RE.match(path)
        if lg:
            return self._log_get(lg.group(1))
        v = VAULT_ID_RE.match(path)
        if v:
            if not self._app_ok():
                return
            return self._vault_get(v.group(1))
        sy = SYNC_ID_RE.match(path)
        if sy:
            if not self._app_ok() or not self._sync_rate_ok():
                return
            return self._sync_get(sy.group(1))
        ds = SYNC_DEVICES_RE.match(path)
        if ds and not ds.group(2):
            if not self._app_ok() or not self._sync_rate_ok():
                return
            return self._sync_devices(ds.group(1))
        sp = SYNC_PLAY_RE.match(path)
        if sp and not sp.group(2):
            if not self._app_ok() or not self._sync_rate_ok():
                return
            access = self._play_access(sp.group(1))
            if access is None:
                return
            return play_link.poll(self, sp.group(1), access[0])
        m = ID_RE.match(path)
        if not m:
            return self._send(404)
        if not self._app_ok():
            return
        now = time.time()
        with _lock:
            _prune(now)
            item = _store.pop(m.group(1), None)
        if item is None:
            return self._send(404)
        return self._send(200, item[1])

    def do_PUT(self):
        path = self.path.split("?", 1)[0]
        v = VAULT_ID_RE.match(path)
        if v:
            if not self._app_ok():
                return
            return self._vault_put(v.group(1))
        sy = SYNC_ID_RE.match(path)
        if sy:
            if not self._app_ok() or not self._sync_rate_ok():
                return
            return self._sync_put(sy.group(1))
        m = ID_RE.match(path)
        if not m:
            return self._send(404)
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            return self._send(400)
        if length <= 0 or length > MAX_BODY:
            return self._send(413)
        body = self.rfile.read(length)
        try:
            data = json.loads(body)
            if not (isinstance(data, dict) and isinstance(data.get("iv"), str)
                    and isinstance(data.get("ct"), str)):
                raise ValueError
        except ValueError:
            return self._send(400)
        now = time.time()
        with _lock:
            _prune(now)
            if m.group(1) in _store:
                return self._send(409)
            _store[m.group(1)] = (now, body)
        return self._send(204)

    def _do_post(self):
        path = self.path.split("?", 1)[0]
        if ai_link.oauth_post(self, path):
            return
        mcp = ai_link.SECRET_RE.match(path)
        if mcp:
            # The AI app's own servers: no app header to check.
            return ai_link.mcp_post(self, mcp.group(1))
        if path == "/api/ai/reply":
            if not self._app_ok():
                return
            return ai_link.reply(self)
        if path.startswith("/api/assist/"):
            if not self._app_ok():
                return
            if assist_link.route_post(self, path):
                return
        sp = SYNC_PLAY_RE.match(path)
        if sp and sp.group(2):
            if not self._app_ok() or not self._sync_rate_ok():
                return
            access = self._play_access(sp.group(1))
            if access is None:
                return
            me, live = access
            if sp.group(2) == "reply":
                return play_link.reply(self, sp.group(1), me)
            if sp.group(2) not in live:
                self.send_response(409)
                self.send_header(play_link.PLAY_ERROR, "no-device")
                self.send_header("Content-Length", "0")
                self.send_header("Cache-Control", "no-store")
                self.end_headers()
                return
            return play_link.send(self, sp.group(1), me, sp.group(2))
        if path != "/api/log":
            return self._send(405)
        if not self._app_ok():
            return
        return self._log_post()

    def do_DELETE(self):
        path = self.path.split("?", 1)[0]
        d = SYNC_DEVICE_RE.match(path)
        if d:
            if not self._app_ok() or not self._sync_rate_ok():
                return
            return self._sync_leave(d.group(1))
        ds = SYNC_DEVICES_RE.match(path)
        if ds and ds.group(2):
            if not self._app_ok() or not self._sync_rate_ok():
                return
            return self._sync_remove(ds.group(1), ds.group(2))
        v = VAULT_ID_RE.match(path)
        sy = SYNC_ID_RE.match(path)
        if not v and not sy:
            return self._send(404)
        if not self._app_ok():
            return
        if sy and not self._sync_rate_ok():
            return
        vid = v.group(1) if v else _sync_key(sy.group(1))
        token = self.headers.get("X-Vault-Token", "")
        if not TOKEN_RE.match(token):
            return self._send(400)
        with _vault_lock:
            m = _vault_meta(vid)
            if m is None:
                return self._send(404)
            if not hmac.compare_digest(m.get("tok", ""), _token_hash(token)):
                return self._send(403)
            _vault_remove(vid)
        return self._send(204)

    # ----------------------------------------------------------------- log

    def _log_get(self, code):
        """The issue helper reads a kept log (GitHub Actions, secret key)."""
        if not LOG_READ_KEY:
            return self._send(404)
        key = self.headers.get("X-Log-Key", "")
        if not hmac.compare_digest(key.encode(), LOG_READ_KEY.encode()):
            return self._send(403)
        path = os.path.join(_log_dir(), code + ".txt")
        try:
            if time.time() - os.path.getmtime(path) > LOG_KEEP:
                return self._send(404)
            with open(path, "rb") as f:
                body = f.read()
        except OSError:
            return self._send(404)
        return self._send(200, body, "text/plain; charset=utf-8")

    def _log_post(self):
        if not LOG_WEBHOOK and not LOG_READ_KEY:
            return self._send(503)
        code = self.headers.get("X-Log-Code", "")
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            return self._send(400)
        if not LOG_CODE_RE.match(code) or length <= 0:
            return self._send(400)
        if length > LOG_MAX_BODY:
            return self._send(413)
        ip = self.headers.get("Fly-Client-IP") or self.headers.get("X-Real-IP") or self.client_address[0]
        now = time.time()
        with _log_lock:
            for k in [k for k, v in _log_hits.items() if v[-1] < now - 3600]:
                del _log_hits[k]
            hits = [t for t in _log_hits.get(ip, []) if t > now - 3600]
            if len(hits) >= LOG_PER_HOUR:
                return self._send(429)
            hits.append(now)
            _log_hits[ip] = hits
        body = self.rfile.read(length)
        if len(body) != length:
            return self._send(400)
        kept = _log_save(code, body)
        sent = bool(LOG_WEBHOOK) and _post_discord(
            code, body.decode("utf-8", "replace"))
        return self._send(204 if sent or kept else 502)

    # --------------------------------------------------------------- vault

    def _vault_get(self, vid):
        with _vault_lock:
            m = _vault_meta(vid)
            if m is None:
                return self._send(404)
            try:
                with open(_vault_paths(vid)[0], "rb") as f:
                    body = f.read()
            except OSError:
                return self._send(404)
            if m.get("once"):  # a sync link code: one device per code
                _vault_remove(vid)
        return self._send(200, body, "application/octet-stream")

    def _vault_put(self, vid):
        token = self.headers.get("X-Vault-Token", "")
        try:
            ttl = int(self.headers.get("X-Vault-Ttl", "0"))
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            return self._send(400)
        if not TOKEN_RE.match(token) or not 60 <= ttl <= VAULT_MAX_TTL:
            return self._send(400)
        if length < 29 or length > VAULT_MAX_BODY:  # version+nonce+tag
            return self._send(413 if length > VAULT_MAX_BODY else 400)
        body = self.rfile.read(length)
        if len(body) != length:
            return self._send(400)
        tok = _token_hash(token)
        blob, meta = _vault_paths(vid)
        with _vault_lock:
            m = _vault_meta(vid)
            if m is not None and not hmac.compare_digest(m.get("tok", ""), tok):
                return self._send(409)
            old = m.get("size", 0) if m else 0
            if _vault_total() - old + length > VAULT_MAX_TOTAL:
                return self._send(507)
            try:
                _write_atomic(blob, body)
                new = {"exp": int(time.time()) + ttl, "tok": tok,
                       "size": length}
                if self.headers.get("X-Vault-Once") == "1":
                    new["once"] = True
                _write_atomic(meta, json.dumps(new).encode("utf-8"))
            except OSError:
                _vault_remove(vid)
                return self._send(500)
        return self._send(204)

    # ---------------------------------------------------------------- sync

    def _sync_rate_ok(self):
        """False (429 sent) past SYNC_PER_HOUR requests from this IP this
        hour. Counted in memory only; nothing about the IP is written."""
        ip = self.headers.get("Fly-Client-IP") or self.headers.get("X-Real-IP") or self.client_address[0]
        bucket = int(time.time() // 3600)
        with _log_lock:
            for k in [k for k, (b, _) in _sync_hits.items() if b != bucket]:
                del _sync_hits[k]
            _, n = _sync_hits.get(ip, (bucket, 0))
            ok = n < SYNC_PER_HOUR
            if ok:
                _sync_hits[ip] = (bucket, n + 1)
        if not ok:
            self._send(429)
        return ok

    def _send_sync(self, code, version, body=b""):
        self.send_response(code)
        self.send_header("Content-Type", "application/octet-stream")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("ETag", f'"{version}"')
        self.end_headers()
        if body:
            self.wfile.write(body)

    def _sync_get(self, sid):
        vid = _sync_key(sid)
        with _vault_lock:
            m = _vault_meta(vid)
            if m is None:
                return self._send(404)
            version = m.get("ver", 0)
            now = int(time.time())
            seen = self._sync_device(m, now)
            if seen is None:
                return
            touch = (not m.get("revoked")
                     and m["exp"] - now < SYNC_TTL - SYNC_TOUCH_EVERY)
            if touch:
                m["exp"] = now + SYNC_TTL
            if touch or seen:
                try:
                    _write_atomic(_vault_paths(vid)[1],
                                  json.dumps(m).encode("utf-8"))
                except OSError:
                    pass
            if _version(self.headers.get("If-None-Match")) == version:
                return self._send_sync(304, version)
            try:
                with open(_vault_paths(vid)[0], "rb") as f:
                    body = f.read()
            except OSError:
                return self._send(404)
        return self._send_sync(200, version, body)

    def _sync_put(self, sid):
        vid = _sync_key(sid)
        token = self.headers.get("X-Vault-Token", "")
        expected = _version(self.headers.get("If-Match"))
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            return self._send(400)
        if not TOKEN_RE.match(token) or expected is None:
            return self._send(400)
        if length < 29 or length > SYNC_MAX_BODY:  # version+nonce+tag
            return self._send(413 if length > SYNC_MAX_BODY else 400)
        body = self.rfile.read(length)
        if len(body) != length:
            return self._send(400)
        tok = _token_hash(token)
        blob, meta = _vault_paths(vid)
        with _vault_lock:
            m = _vault_meta(vid)
            if m is not None and not hmac.compare_digest(m.get("tok", ""), tok):
                return self._send(403)
            if m is not None and m.get("revoked"):
                return self._send(410)
            current = m.get("ver", 0) if m else 0
            if expected != current:
                return self._send_sync(412, current)
            now = int(time.time())
            revoke = self.headers.get("X-Sync-Revoke") == "1"
            devices = dict((m or {}).get("dev") or {})
            gone = _live_gone(m, now)
            labels = dict((m or {}).get("lbl") or {})
            if not revoke:
                probe = {"dev": devices, "gone": gone}
                if labels:
                    probe["lbl"] = labels
                if self._sync_device(probe, now) is None:
                    return
                devices = probe.get("dev", devices)
                labels = {k: v for k, v in (probe.get("lbl") or {}).items()
                          if k in devices}
            old = m.get("size", 0) if m else 0
            if _vault_total() - old + length > VAULT_MAX_TOTAL:
                return self._send(507)
            version = current + 1
            if revoke:
                new = {"exp": now + SYNC_REVOKED_TTL, "tok": tok,
                       "size": length, "ver": version, "revoked": True}
            else:
                new = {"exp": now + SYNC_TTL, "tok": tok, "size": length,
                       "ver": version}
                if devices:
                    new["dev"] = devices
                if gone:
                    new["gone"] = gone
                if labels:
                    new["lbl"] = labels
            try:
                _write_atomic(blob, body)
                _write_atomic(meta, json.dumps(new).encode("utf-8"))
            except OSError:
                _vault_remove(vid)
                return self._send(500)
        return self._send_sync(204, version)

    def _sync_device(self, m, now):
        """Checks this request's X-Sync-Device against the sync's slots and
        records it in m["dev"] (the caller writes the meta). True = m
        changed, False = unchanged, None = refused (response sent)."""
        device = self.headers.get(DEVICE_HEADER, "")
        if not device:
            if REQUIRE_DEVICE:
                self._send(400)
                return None
            return False
        if not DEVICE_RE.match(device):
            self._send(400)
            return None
        if m.get("revoked"):
            return False  # the device must still learn of the reset
        devices = m.get("dev") or {}
        live = {h: t for h, t in devices.items()
                if now - t < SYNC_DEVICE_IDLE}
        h = _device_hash(device)
        if h in _live_gone(m, now):
            # Removed on another device: it stops instead of taking a
            # place again (linked again = a new id).
            self.send_response(403)
            self.send_header("X-Sync-Error", "device-removed")
            self.send_header("Content-Length", "0")
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            return None
        if h not in live and len(live) >= SYNC_MAX_DEVICES:
            self.send_response(403)
            self.send_header("X-Sync-Error", "device-limit")
            self.send_header("X-Sync-Max-Devices", str(SYNC_MAX_DEVICES))
            self.send_header("Content-Length", "0")
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            return None
        labels = {k: v for k, v in (m.get("lbl") or {}).items()
                  if k in live or k == h}
        label = self.headers.get(LABEL_HEADER, "")
        relabel = bool(LABEL_RE.match(label)) and labels.get(h) != label
        if relabel:
            labels[h] = label
        if (h in live and now - live[h] < SYNC_DEVICE_TOUCH
                and len(live) == len(devices) and not relabel
                and len(labels) == len(m.get("lbl") or {})):
            return False
        live[h] = now
        m["dev"] = live
        if labels:
            m["lbl"] = labels
        else:
            m.pop("lbl", None)
        return True

    def _sync_leave(self, sid):
        """Stop syncing on this device: frees its slot."""
        vid = _sync_key(sid)
        token = self.headers.get("X-Vault-Token", "")
        device = self.headers.get(DEVICE_HEADER, "")
        if not TOKEN_RE.match(token) or not DEVICE_RE.match(device):
            return self._send(400)
        with _vault_lock:
            m = _vault_meta(vid)
            if m is None:
                return self._send(404)
            if not hmac.compare_digest(m.get("tok", ""), _token_hash(token)):
                return self._send(403)
            devices = m.get("dev") or {}
            h = _device_hash(device)
            if devices.pop(h, None) is not None:
                m["dev"] = devices
                (m.get("lbl") or {}).pop(h, None)
                if not m.get("lbl"):
                    m.pop("lbl", None)
                try:
                    _write_atomic(_vault_paths(vid)[1],
                                  json.dumps(m).encode("utf-8"))
                except OSError:
                    return self._send(500)
        return self._send(204)

    def _sync_token_meta(self, vid):
        """The sync's meta when X-Vault-Token is right; else None (sent)."""
        token = self.headers.get("X-Vault-Token", "")
        if not TOKEN_RE.match(token):
            self._send(400)
            return None
        m = _vault_meta(vid)
        if m is None:
            self._send(404)
            return None
        if not hmac.compare_digest(m.get("tok", ""), _token_hash(token)):
            self._send(403)
            return None
        if m.get("revoked"):
            self._send(410)
            return None
        return m

    def _play_access(self, sid):
        """Play on TV: (the caller's place, the sync's live places) when the
        token is the sync's and the caller's X-Sync-Device holds a live place
        on it; else None (response sent). Never writes the meta: a poll is
        not a check-in."""
        device = self.headers.get(DEVICE_HEADER, "")
        if not DEVICE_RE.match(device):
            self._send(400)
            return None
        with _vault_lock:
            m = self._sync_token_meta(_sync_key(sid))
            if m is None:
                return None
            now = int(time.time())
            live = {h for h, t in (m.get("dev") or {}).items()
                    if now - t < SYNC_DEVICE_IDLE}
        me = _device_hash(device)
        if me not in live:
            self.send_response(403)
            self.send_header(play_link.PLAY_ERROR, "not-on-sync")
            self.send_header("Content-Length", "0")
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            return None
        return me, live

    def _sync_devices(self, sid):
        """Devices on this sync: the live slots (no names: those are in
        the encrypted snapshot)."""
        device = self.headers.get(DEVICE_HEADER, "")
        mine = _device_hash(device) if DEVICE_RE.match(device) else None
        with _vault_lock:
            m = self._sync_token_meta(_sync_key(sid))
            if m is None:
                return
            body = json.dumps(
                _sync_devices_reply(m, mine, int(time.time()),
                                    sid=sid)).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _sync_remove(self, sid, slot):
        """Frees another device's slot; that device is refused
        (device-removed) for SYNC_DEVICE_IDLE."""
        vid = _sync_key(sid)
        with _vault_lock:
            m = self._sync_token_meta(vid)
            if m is None:
                return
            now = int(time.time())
            devices = m.get("dev") or {}
            devices.pop(slot, None)
            m["dev"] = devices
            if not devices:
                m.pop("dev")
            (m.get("lbl") or {}).pop(slot, None)
            if not m.get("lbl"):
                m.pop("lbl", None)
            gone = _live_gone(m, now)
            gone[slot] = now
            m["gone"] = gone
            try:
                _write_atomic(_vault_paths(vid)[1],
                              json.dumps(m).encode("utf-8"))
            except OSError:
                return self._send(500)
        return self._send(204)


def _sync_devices_reply(m, mine, now, sid=None):
    live = {h: t for h, t in (m.get("dev") or {}).items()
            if now - t < SYNC_DEVICE_IDLE}
    labels = m.get("lbl") or {}

    def entry(h, t):
        e = {"id": h, "seen": t, "you": h == mine}
        if h in labels:
            e["label"] = labels[h]
        # Play on TV: VesperTV is open there and takes messages now.
        if sid is not None and play_link.online(sid, h):
            e["play"] = True
        return e

    return {
        "max": SYNC_MAX_DEVICES,
        "idle": SYNC_DEVICE_IDLE,
        "now": now,
        "devices": [entry(h, t)
                    for h, t in sorted(live.items(), key=lambda e: -e[1])],
    }


def _live_gone(m, now):
    """The removed devices still refused (hash -> when removed)."""
    return {h: t for h, t in ((m or {}).get("gone") or {}).items()
            if now - t < SYNC_DEVICE_IDLE}


def _device_hash(device):
    """What the meta keeps of a device id: random already, but the relay
    stores nothing a device sent as is."""
    return hashlib.sha256(device.encode("ascii")).hexdigest()[:32]


def _sync_key(sid):
    """Sync blobs share the vault folder; the "s." prefix keeps them apart
    (vault ids can't contain a dot)."""
    return "s." + sid


def _version(header):
    """The number in an ETag-style header, or None."""
    m = VERSION_RE.match((header or "").strip())
    return int(m.group(1)) if m else None


def _summary(text):
    """'App: …' and 'Device: …'/'OS: …' lines from the log's header."""
    keep = []
    for line in text.splitlines()[:12]:
        if line.startswith(("App:", "Device:", "Android:", "OS:")):
            keep.append(line[:120])
    return " · ".join(keep)


def _post_discord(code, text):
    boundary = uuid.uuid4().hex
    payload = json.dumps({
        "content": f"**{code}**  {_summary(text)}"[:1900],
        "allowed_mentions": {"parse": []},
    })
    crlf = "\r\n"
    head = (f'--{boundary}{crlf}Content-Disposition: form-data; '
            f'name="payload_json"{crlf}Content-Type: application/json'
            f'{crlf}{crlf}{payload}{crlf}'
            f'--{boundary}{crlf}Content-Disposition: form-data; '
            f'name="files[0]"; filename="{code}.txt"{crlf}'
            f'Content-Type: text/plain; charset=utf-8{crlf}{crlf}')
    tail = f"{crlf}--{boundary}--{crlf}"
    data = head.encode("utf-8") + text.encode("utf-8") + tail.encode("utf-8")
    for attempt in range(2):
        req = urllib.request.Request(LOG_WEBHOOK, data=data, method="POST", headers={
            "Content-Type": f"multipart/form-data; boundary={boundary}",
            "User-Agent": "VesperTV-relay (https://vespertv.app, 1)",
        })
        try:
            with urllib.request.urlopen(req, timeout=20) as res:
                return 200 <= res.status < 300
        except urllib.error.HTTPError as e:
            if e.code == 429 and attempt == 0:
                try:
                    wait = float(json.loads(e.read()).get("retry_after", 2))
                except (ValueError, AttributeError):
                    wait = 2
                time.sleep(min(wait, 10))
                continue
            print(f"log {code}: discord HTTP {e.code}", file=sys.stderr, flush=True)
            return False
        except (urllib.error.URLError, OSError) as e:
            print(f"log {code}: discord {e}", file=sys.stderr, flush=True)
            return False
    return False


def main():
    _load_page()  # fail fast if the page is missing
    os.makedirs(VAULT_DIR, exist_ok=True)
    threading.Thread(target=_vault_pruner, daemon=True).start()
    threading.Thread(target=_app_reporter, daemon=True).start()
    srv = ThreadingHTTPServer((HOST, PORT), Handler)
    srv.daemon_threads = True
    print(f"pair relay on {HOST}:{PORT}", file=sys.stderr, flush=True)
    srv.serve_forever()


if __name__ == "__main__":
    main()
