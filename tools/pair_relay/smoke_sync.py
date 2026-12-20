"""Explicit, disposable sync smoke test (stdlib only).

Creates a random test-only blob, checks conditional requests, then deletes it.
No user data, sync secrets or ids are printed. Never run against production
without the owner's approval. Usage: python smoke_sync.py BASE_URL
"""
import base64
import hashlib
import json
import secrets
import sys
import threading
import urllib.error
import urllib.request

MAX_DEVICES = 6  # relay SYNC_MAX_DEVICES (4 until 2026-12-18)


def smoke(base):
    url = base.rstrip("/") + "/api/sync/" + secrets.token_urlsafe(24)
    token = secrets.token_urlsafe(32)
    device = secrets.token_urlsafe(16)
    # Opaque fixture bytes, not an app snapshot. >8 KB catches missing nginx
    # sync routing, where the generic pairing limit would reject the upload.
    blob = b"\x01" + secrets.token_bytes(16383)

    def request(method, data=None, *, suffix="", **headers):
        req = urllib.request.Request(url + suffix, data=data, method=method, headers={
            "X-VesperTV-App": "VesperTV", "X-Vault-Token": token,
            "X-Sync-Device": device, **headers})
        try:
            response = urllib.request.urlopen(req, timeout=30)
        except urllib.error.HTTPError as error:
            response = error
        with response:
            return response.code, response.headers, response.read()

    created = False
    try:
        status, headers, _ = request("PUT", blob, **{"If-Match": '"0"'})
        if status != 204 or headers.get("ETag") != '"1"':
            raise RuntimeError(f"create: expected 204/version 1, got {status}")
        created = True
        if request("GET")[2] != blob:
            raise RuntimeError("GET did not return the test blob")
        if request("GET", **{"If-None-Match": '"1"'})[0] != 304:
            raise RuntimeError("conditional GET did not return 304")
        if request("PUT", blob, **{"If-Match": '"0"'})[0] != 412:
            raise RuntimeError("stale update did not return 412")
        if request("PUT", blob, **{"If-Match": '"1"'})[1].get("ETag") != '"2"':
            raise RuntimeError("update did not return version 2")
        # The relay allows MAX_DEVICES per sync; fill the rest, then one more.
        others = [secrets.token_urlsafe(16) for _ in range(MAX_DEVICES - 1)]
        second, extra = others[0], secrets.token_urlsafe(16)
        for other in others:
            if request("GET", **{"X-Sync-Device": other})[0] != 200:
                raise RuntimeError("could not fill the test device slots")
        status, headers, _ = request("GET", **{"X-Sync-Device": extra})
        if (status != 403 or headers.get("X-Sync-Error") != "device-limit"
                or headers.get("X-Sync-Max-Devices") != str(MAX_DEVICES)):
            raise RuntimeError("extra device GET was not refused")
        if request("PUT", blob, **{"If-Match": '"2"', "X-Sync-Device": extra})[0] != 403:
            raise RuntimeError("extra device PUT was not refused")
        if request("DELETE", suffix="/device", **{"X-Sync-Device": second})[0] != 204:
            raise RuntimeError("test device could not leave")
        if request("GET", **{"X-Sync-Device": extra})[0] != 200:
            raise RuntimeError("leaving did not free the test slot")
        # Devices on this sync: list the places, free one, that device is
        # told it was removed.
        status, _, body = request("GET", suffix="/devices")
        listing = json.loads(body) if status == 200 else {}
        if len(listing.get("devices", [])) != MAX_DEVICES:
            raise RuntimeError(f"device list: expected {MAX_DEVICES} places, got {status}")
        gone = hashlib.sha256(extra.encode("ascii")).hexdigest()[:32]
        if request("DELETE", suffix="/devices/" + gone)[0] != 204:
            raise RuntimeError("removing a test device failed")
        status, headers, _ = request("GET", **{"X-Sync-Device": extra})
        if status != 403 or headers.get("X-Sync-Error") != "device-removed":
            raise RuntimeError("removed test device was not refused")
        smoke_play(request, tv=device, phone=others[1])
        marker = b"\x01" + secrets.token_bytes(63)
        if request("PUT", marker, **{"If-Match": '"2"', "X-Sync-Revoke": "1"})[0] != 204:
            raise RuntimeError("test reset marker was not accepted")
        if request("GET")[2] != marker:
            raise RuntimeError("test reset did not replace the old snapshot")
        if request("PUT", blob, **{"If-Match": '"3"'})[0] != 410:
            raise RuntimeError("test reset still allowed an upload")
    finally:
        if created and request("DELETE")[0] != 204:
            raise RuntimeError("test blob cleanup failed")
    if request("GET")[0] != 404:
        raise RuntimeError("deleted test blob did not return 404")
    print("Sync smoke passed: >8 KB, 304/412, device limit/leave, devices list/remove, "
          "Play on TV poll/send/answer, reset/410, cleanup/404.")


def smoke_play(request, *, tv, phone):
    """Play on TV: one opaque message from the phone's place to the TV's
    long-poll and its answer back (play_link.py). Fixture bytes only."""
    tv_slot = hashlib.sha256(tv.encode("ascii")).hexdigest()[:32]
    status, headers, _ = request("POST", b"offline fixture", suffix="/play/" + tv_slot,
                                 **{"X-Sync-Device": phone})
    if status != 409 or headers.get("X-Play-Error") != "offline":
        raise RuntimeError(f"Play on TV: a TV not polling should be offline, got {status}")
    got = {}
    poll = threading.Thread(target=lambda: got.setdefault(
        "poll", request("GET", suffix="/play", **{"X-Sync-Device": tv})))
    poll.start()
    sent = {}
    message = b"" + secrets.token_bytes(31)
    answer = b"" + secrets.token_bytes(15)

    def phone_send():
        # The poll must be held open first: retry while "offline".
        for _ in range(20):
            result = request("POST", message, suffix="/play/" + tv_slot,
                             **{"X-Sync-Device": phone})
            if result[0] != 409:
                break
            threading.Event().wait(0.5)
        sent["send"] = result

    sender = threading.Thread(target=phone_send)
    sender.start()
    poll.join(70)
    status, _, body = got.get("poll", (0, None, b""))
    if status != 200:
        raise RuntimeError(f"Play on TV: the poll got {status}, not the message")
    item = json.loads(body)
    if base64.urlsafe_b64decode(item["b"] + "=" * (-len(item["b"]) % 4)) != message:
        raise RuntimeError("Play on TV: the TV got other bytes")
    reply = json.dumps({"id": item["id"],
                        "b": base64.urlsafe_b64encode(answer).decode()}).encode()
    if request("POST", reply, suffix="/play/reply", **{"X-Sync-Device": tv})[0] != 204:
        raise RuntimeError("Play on TV: the answer was refused")
    sender.join(40)
    if sent.get("send", (0, None, b""))[0] != 200 or sent["send"][2] != answer:
        raise RuntimeError("Play on TV: the phone did not get the answer")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: python smoke_sync.py BASE_URL")
    smoke(sys.argv[1])
