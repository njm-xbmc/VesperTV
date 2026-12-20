"""Remote assistance (dev-notes/remote-assist.md): a helper sees VesperTV's
screen on someone's box and presses its buttons.

The box (the host) opens a session and shows a 6-digit code; the helper joins
with it. Both sides then exchange sealed messages (AES-GCM with a key the two
derive from their own X25519 keys) and the host posts sealed screen frames.
This relay never sees a key or anything readable: it matches the code, keeps
each side's waiting messages and the newest frame in memory, and forgets the
session when it ends. Nothing is written anywhere.

    POST /api/assist/open            {"pk"} -> {"code","sid","token"}
    POST /api/assist/join            {"code","pk"} -> {"sid","token","pk"}
    GET  /api/assist/<sid>/poll?after=N
    POST /api/assist/<sid>/send      sealed bytes -> 204
    POST /api/assist/<sid>/frame     sealed bytes (host) -> 204
    GET  /api/assist/<sid>/frame?after=S   (helper) -> 200 bytes | 204
    POST /api/assist/<sid>/end       -> 204
"""
import base64
import binascii
import hmac
import json
import re
import secrets
import threading
import time

ASSIST_ERROR = "X-Assist-Error"
PATH_RE = re.compile(r"^/api/assist/([0-9a-f]{32})/(poll|send|frame|end)$")

CODE_LIFE = 600          # an unjoined code lives 10 min
MAX_LIFE = 3600          # a session lives at most 1 h
IDLE = 90                # a joined side silent this long ends it
POLL_WAIT = 25           # message polls (nginx: proxy_read_timeout 35 s)
FRAME_WAIT = 20          # frame polls
MAX_MSG = 64 * 1024
MAX_FRAME = 768 * 1024
QUEUE = 200              # messages kept per direction
FRAMES_PER_SEC = 5
MAX_SESSIONS = 60
MAX_WAITERS = 200
OPENS_PER_HOUR = 20      # per IP
FAILED_JOINS_PER_HOUR = 20

_lock = threading.Lock()
_sessions = {}           # sid -> _Session
_codes = {}              # code -> sid (unjoined sessions)
_waiters = 0
_ip_hits = {}            # (kind, ip) -> (hour, count)


class _Session:
    __slots__ = ("sid", "code", "host_pk", "helper_pk", "host_token", "helper_token",
                 "opened", "joined", "seen", "ended", "queues", "next", "frame",
                 "frame_seq", "frame_times", "cond")

    def __init__(self, sid, code, host_pk, now):
        self.sid = sid
        self.code = code
        self.host_pk = host_pk
        self.helper_pk = None
        self.host_token = secrets.token_urlsafe(32)
        self.helper_token = None
        self.opened = now
        self.joined = None
        self.seen = {"host": now, "helper": now}
        self.ended = False
        # role -> [(seq, bytes)]: messages waiting FOR that role
        self.queues = {"host": [], "helper": []}
        self.next = {"host": 0, "helper": 0}
        self.frame = None
        self.frame_seq = 0
        self.frame_times = []
        self.cond = threading.Condition(_lock)


def _b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def _unb64(text):
    if not isinstance(text, str) or len(text) > 100:
        return None
    try:
        return base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))
    except (binascii.Error, ValueError):
        return None


def _ip(h):
    return h.headers.get("Fly-Client-IP") or h.headers.get("X-Real-IP") or h.client_address[0]


def _count(kind, ip, limit, add=True, clock=time.time):
    """True while [ip] is under [limit] [kind]s this hour (counts one when add)."""
    hour = int(clock() // 3600)
    with _lock:
        for k in [k for k, (b, _) in _ip_hits.items() if b != hour]:
            del _ip_hits[k]
        _, n = _ip_hits.get((kind, ip), (hour, 0))
        if n >= limit:
            return False
        if add:
            _ip_hits[(kind, ip)] = (hour, n + 1)
        return True


def _send(h, code, body=b"", ctype="application/json", headers=()):
    h.send_response(code)
    h.send_header("Content-Type", ctype)
    h.send_header("Content-Length", str(len(body)))
    h.send_header("Cache-Control", "no-store")
    for k, v in headers:
        h.send_header(k, v)
    h.end_headers()
    if body:
        h.wfile.write(body)


def _json(h, code, obj):
    _send(h, code, json.dumps(obj, separators=(",", ":")).encode())


def _error(h, code, why, retry=None):
    headers = [(ASSIST_ERROR, why)]
    if retry is not None:
        headers.append(("Retry-After", str(retry)))
    _send(h, code, headers=headers)


def _body(h, limit):
    try:
        length = int(h.headers.get("Content-Length", "0"))
    except ValueError:
        return None
    if length <= 0 or length > limit:
        return None
    data = h.rfile.read(length)
    return data if len(data) == length else None


def _expire(now):
    """Ends sessions past their life (call with _lock held)."""
    for sid, s in list(_sessions.items()):
        if s.ended:
            if now - s.seen["host"] > 30 and now - s.seen["helper"] > 30:
                _drop(sid)
            continue
        dead = now - s.opened > MAX_LIFE
        if s.joined is None:
            dead = dead or now - s.opened > CODE_LIFE or now - s.seen["host"] > IDLE
        else:
            dead = dead or now - s.seen["host"] > IDLE or now - s.seen["helper"] > IDLE
        if dead:
            _end(s)
            if s.joined is None:
                _drop(sid)


def _end(s):
    s.ended = True
    _codes.pop(s.code, None)
    s.frame = None
    s.cond.notify_all()


def _drop(sid):
    s = _sessions.pop(sid, None)
    if s is not None:
        _codes.pop(s.code, None)


def _role(s, h):
    """'host' / 'helper' for the caller's token, else None."""
    token = h.headers.get("X-Assist-Token") or ""
    if not token:
        return None
    if hmac.compare_digest(token, s.host_token):
        return "host"
    if s.helper_token and hmac.compare_digest(token, s.helper_token):
        return "helper"
    return None


def _session_for(h, sid, clock):
    """(session, role) or None (an error already sent)."""
    with _lock:
        _expire(clock())
        s = _sessions.get(sid)
        role = _role(s, h) if s is not None else None
    if s is None or role is None:
        _error(h, 404, "no-session")
        return None
    return s, role


def _read_json(h):
    body = _body(h, 2048)
    if body is None:
        return None
    try:
        obj = json.loads(body)
    except ValueError:
        return None
    return obj if isinstance(obj, dict) else None


def open_session(h, clock=time.time):
    obj = _read_json(h)
    pk = _unb64(obj.get("pk")) if obj else None
    if pk is None or len(pk) != 32:
        return _error(h, 400, "bad-key")
    if not _count("open", _ip(h), OPENS_PER_HOUR, clock=clock):
        return _error(h, 429, "too-many", 600)
    with _lock:
        now = clock()
        _expire(now)
        if len(_sessions) >= MAX_SESSIONS:
            full = True
        else:
            full = False
            while True:
                code = "%06d" % secrets.randbelow(1000000)
                if code not in _codes:
                    break
            sid = secrets.token_hex(16)
            s = _Session(sid, code, pk, now)
            _sessions[sid] = s
            _codes[code] = sid
    if full:
        return _error(h, 503, "full", 60)
    _json(h, 200, {"code": code, "sid": sid, "token": s.host_token})


def join(h, clock=time.time):
    ip = _ip(h)
    if not _count("join-fail", ip, FAILED_JOINS_PER_HOUR, add=False, clock=clock):
        return _error(h, 429, "too-many", 600)
    obj = _read_json(h)
    pk = _unb64(obj.get("pk")) if obj else None
    code = obj.get("code") if obj else None
    if pk is None or len(pk) != 32 or not isinstance(code, str) or not re.fullmatch(r"\d{6}", code):
        return _error(h, 400, "bad-request")
    with _lock:
        now = clock()
        _expire(now)
        sid = _codes.pop(code, None)
        s = _sessions.get(sid) if sid else None
        if s is not None and not s.ended and s.joined is None:
            s.helper_pk = pk
            s.helper_token = secrets.token_urlsafe(32)
            s.joined = now
            s.seen["helper"] = now
            # an empty message tells the host's poll someone joined ("pk" rides along)
            s.queues["host"].append((s.next["host"], b""))
            s.next["host"] += 1
            s.cond.notify_all()
            answer = {"sid": s.sid, "token": s.helper_token, "pk": _b64(s.host_pk)}
        else:
            answer = None
    if answer is None:
        _count("join-fail", ip, FAILED_JOINS_PER_HOUR, clock=clock)
        return _error(h, 404, "no-code")
    _json(h, 200, answer)


def _after(h):
    query = h.path.partition("?")[2]
    m = re.search(r"(?:^|&)after=(\d{1,12})(?:&|$)", query)
    return int(m.group(1)) if m else 0


def poll(h, sid, clock=time.time):
    global _waiters
    found = _session_for(h, sid, clock)
    if found is None:
        return
    s, role = found
    after = _after(h)
    with _lock:
        if _waiters >= MAX_WAITERS:
            busy = True
        else:
            busy = False
            _waiters += 1
            try:
                deadline = clock() + POLL_WAIT
                while True:
                    now = clock()
                    s.seen[role] = now
                    msgs = [m for m in s.queues[role] if m[0] >= after]
                    if msgs or s.ended:
                        break
                    left = deadline - now
                    if left <= 0:
                        break
                    s.cond.wait(min(left, 5))
                    _expire(clock())
                # what the caller has read can go
                s.queues[role] = [m for m in s.queues[role] if m[0] >= after]
                answer = {
                    "next": (msgs[-1][0] + 1) if msgs else after,
                    "m": [_b64(m[1]) for m in msgs],
                    "peer": s.joined is not None and not s.ended,
                    "ended": s.ended,
                }
                if role == "host" and s.helper_pk is not None:
                    answer["pk"] = _b64(s.helper_pk)
            finally:
                _waiters -= 1
    if busy:
        return _error(h, 503, "busy", 2)
    _json(h, 200, answer)


def send(h, sid, clock=time.time):
    found = _session_for(h, sid, clock)
    if found is None:
        return
    s, role = found
    body = _body(h, MAX_MSG)
    if body is None:
        return _error(h, 400, "bad-body")
    other = "helper" if role == "host" else "host"
    with _lock:
        if s.ended:
            ended = True
        else:
            ended = False
            if role == "host" or s.joined is not None:
                q = s.queues[other]
                q.append((s.next[other], body))
                s.next[other] += 1
                del q[:-QUEUE]
            s.seen[role] = clock()
            s.cond.notify_all()
    if ended:
        return _error(h, 410, "ended")
    _send(h, 204)


def frame_post(h, sid, clock=time.time):
    found = _session_for(h, sid, clock)
    if found is None:
        return
    s, role = found
    if role != "host":
        return _error(h, 403, "host-only")
    body = _body(h, MAX_FRAME)
    if body is None:
        return _error(h, 400, "bad-body")
    with _lock:
        now = clock()
        s.frame_times = [t for t in s.frame_times if now - t < 1.0]
        if s.ended:
            why = "ended"
        elif len(s.frame_times) >= FRAMES_PER_SEC:
            why = "slow-down"
        else:
            why = None
            s.frame_times.append(now)
            s.frame = body
            s.frame_seq += 1
            s.seen["host"] = now
            s.cond.notify_all()
    if why == "ended":
        return _error(h, 410, "ended")
    if why:
        return _error(h, 429, why, 1)
    _send(h, 204)


def frame_get(h, sid, clock=time.time):
    global _waiters
    found = _session_for(h, sid, clock)
    if found is None:
        return
    s, role = found
    if role != "helper":
        return _error(h, 403, "helper-only")
    after = _after(h)
    with _lock:
        if _waiters >= MAX_WAITERS:
            busy = True
        else:
            busy = False
            _waiters += 1
            try:
                deadline = clock() + FRAME_WAIT
                while not s.ended and (s.frame is None or s.frame_seq <= after):
                    s.seen["helper"] = clock()
                    left = deadline - clock()
                    if left <= 0:
                        break
                    s.cond.wait(min(left, 5))
                s.seen["helper"] = clock()
                data = s.frame if (not s.ended and s.frame is not None and s.frame_seq > after) else None
                seq = s.frame_seq
                ended = s.ended
            finally:
                _waiters -= 1
    if busy:
        return _error(h, 503, "busy", 2)
    if ended:
        return _error(h, 410, "ended")
    if data is None:
        return _send(h, 204)
    _send(h, 200, data, "application/octet-stream", [("X-Assist-Seq", str(seq))])


def end(h, sid, clock=time.time):
    found = _session_for(h, sid, clock)
    if found is None:
        return
    s, _ = found
    with _lock:
        _end(s)
        s.seen["host"] = s.seen["helper"] = clock()
    _send(h, 204)


def route_get(h, path):
    """True when [path] was an assist GET (answered)."""
    m = PATH_RE.match(path)
    if not m:
        return False
    if m.group(2) == "poll":
        poll(h, m.group(1))
    elif m.group(2) == "frame":
        frame_get(h, m.group(1))
    else:
        _error(h, 405, "method")
    return True


def route_post(h, path):
    """True when [path] was an assist POST (answered)."""
    if path == "/api/assist/open":
        open_session(h)
        return True
    if path == "/api/assist/join":
        join(h)
        return True
    m = PATH_RE.match(path)
    if not m:
        return False
    kind = m.group(2)
    if kind == "send":
        send(h, m.group(1))
    elif kind == "frame":
        frame_post(h, m.group(1))
    elif kind == "end":
        end(h, m.group(1))
    else:
        _error(h, 405, "method")
    return True


def stats():
    with _lock:
        return {"sessions": len(_sessions), "waiting": _waiters}
