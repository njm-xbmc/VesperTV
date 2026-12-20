"""Local-only sync API regressions; Python standard library, no credentials.

Run from the repository root:
    python -m unittest discover -s tools/pair_relay -p "test_*.py" -v
"""
import http.client
import json
from pathlib import Path
import tempfile
import threading
import types
import unittest
from unittest.mock import patch

import relay
import smoke_sync

MAX = relay.SYNC_MAX_DEVICES


class SyncApiTests(unittest.TestCase):
    sid = "fixture_sync_012345678901"
    token = "fixture_write_token_01234567890123456789"
    wrong_token = "different_write_token_0123456789012345"
    blob = b"\x01" + bytes(range(63))
    devices = [f"fixture_device_{i}_0123456789" for i in range(relay.SYNC_MAX_DEVICES + 2)]

    def setUp(self):
        self.directory = tempfile.TemporaryDirectory(prefix="vesper-sync-test-")
        self.addCleanup(self.directory.cleanup)
        self.now = 1_800_000_000
        self.patches = [
            patch.object(relay, "VAULT_DIR", self.directory.name),
            patch.object(relay, "REQUIRE_APP", True),
            patch.object(relay, "REQUIRE_DEVICE", False),
            # Replace only relay's clock, not Python's shared time module.
            patch.object(relay, "time", types.SimpleNamespace(time=lambda: self.now)),
        ]
        for item in self.patches:
            item.start()
            self.addCleanup(item.stop)
        relay._sync_hits.clear()
        self.server = relay.ThreadingHTTPServer(("127.0.0.1", 0), relay.Handler)
        self.server.daemon_threads = True
        self.thread = threading.Thread(
            target=self.server.serve_forever, kwargs={"poll_interval": .01}, daemon=True)
        self.thread.start()
        self.addCleanup(self.close_server)

    def close_server(self):
        self.server.shutdown()
        self.server.server_close()
        self.thread.join(timeout=2)
        self.assertFalse(self.thread.is_alive())

    def request(self, method="GET", *, path=None, body=None, headers=None):
        connection = http.client.HTTPConnection(*self.server.server_address, timeout=3)
        try:
            connection.request(method, path or f"/api/sync/{self.sid}", body=body,
                               headers={"X-VesperTV-App": "VesperTV", **(headers or {})})
            response = connection.getresponse()
            return response.status, dict(response.getheaders()), response.read()
        finally:
            connection.close()

    def put(self, version=0, *, body=None, token=None, path=None, headers=None):
        return self.request("PUT", path=path, body=self.blob if body is None else body,
                            headers={"X-Vault-Token": token or self.token,
                                     "If-Match": f'"{version}"', **(headers or {})})

    def delete(self, *, token=None, path=None, headers=None):
        return self.request("DELETE", path=path,
                            headers={"X-Vault-Token": token or self.token, **(headers or {})})

    def meta_path(self):
        return Path(self.directory.name, f"s.{self.sid}.meta")

    def meta(self):
        return json.loads(self.meta_path().read_text(encoding="utf-8"))

    def test_link_qr_page_and_android_app_link(self):
        status, headers, body = self.request(path="/.well-known/assetlinks.json")
        self.assertEqual(status, 200)
        self.assertEqual(headers["Content-Type"], "application/json")
        target = json.loads(body)[0]["target"]
        self.assertEqual(target["package_name"], "com.nox.nox_iptv")
        self.assertEqual(target["sha256_cert_fingerprints"][0].replace(":", "").lower(),
                         "c92a346ac5b6191a373b3572fa0fbd72abdd5f64db497bd321617b8cc4562431")
        status, headers, body = self.request(path="/sync")
        self.assertEqual(status, 200)
        self.assertTrue(headers["Content-Type"].startswith("text/html"))
        self.assertIn(b"Link this phone to VesperTV", body)
        # The page reads the code from the # only; nothing goes to a server.
        self.assertNotIn(b"fetch(", body)
        self.assertNotIn(b"XMLHttpRequest", body)

    def test_conditional_versions_and_wrong_token(self):
        self.assertEqual(self.request()[0], 404)
        status, headers, _ = self.put()
        self.assertEqual((status, headers["ETag"]), (204, '"1"'))
        self.assertEqual(self.put()[0], 412)
        self.assertEqual(self.put(1, token=self.wrong_token)[0], 403)
        self.assertEqual(self.delete(token=self.wrong_token)[0], 403)
        self.assertEqual(self.request()[2], self.blob)
        status, headers, body = self.request(headers={"If-None-Match": '"1"'})
        self.assertEqual((status, headers["ETag"], body), (304, '"1"', b""))
        self.assertEqual(self.put(1, body=self.blob[::-1])[1]["ETag"], '"2"')
        self.assertEqual(self.request()[2], self.blob[::-1])
        status, headers, _ = self.put(1)
        self.assertEqual((status, headers["ETag"]), (412, '"2"'))
        self.assertEqual(self.delete()[0], 204)
        self.assertEqual(self.delete()[0], 404)
        self.assertEqual(self.request()[0], 404)

    def test_expires_exactly_after_90_days_without_check_in(self):
        self.assertEqual(relay.SYNC_TTL, 90 * 24 * 3600)
        self.put()
        expiry = self.now + relay.SYNC_TTL
        self.assertEqual(self.meta()["exp"], expiry)
        self.now = expiry
        self.assertEqual(self.request()[0], 404)
        self.assertEqual(list(Path(self.directory.name).iterdir()), [])
        # A recovery-code owner may recreate an expired snapshot at version 0.
        self.assertEqual(self.put()[1]["ETag"], '"1"')

    def test_pruner_removes_unused_sync_and_vault_but_keeps_active_sync(self):
        self.put()
        self.put(path=f"/api/v/{self.sid}", headers={"X-Vault-Ttl": "60"})
        self.now += 89 * 24 * 3600
        self.assertEqual(self.request()[0], 200)  # active sync gets a new expiry
        self.now += 2 * 24 * 3600
        relay._vault_prune()
        self.assertEqual(self.request()[0], 200)
        self.assertEqual(self.request(path=f"/api/v/{self.sid}")[0], 404)
        self.now += relay.SYNC_TTL
        relay._vault_prune()
        self.assertEqual(list(Path(self.directory.name).iterdir()), [])

    def test_get_touches_expiry_at_most_once_per_day_even_on_304(self):
        self.put()
        initial = self.meta()["exp"]
        with patch.object(relay, "_write_atomic", wraps=relay._write_atomic) as writes:
            for elapsed in [1, 3600, relay.SYNC_TOUCH_EVERY]:
                self.now = initial - relay.SYNC_TTL + elapsed
                self.assertEqual(self.request(headers={"If-None-Match": '"1"'})[0], 304)
            writes.assert_not_called()
            self.now += 1
            self.assertEqual(self.request(headers={"If-None-Match": '"1"'})[0], 304)
            self.assertEqual(writes.call_count, 1)
            self.assertEqual(self.meta()["exp"], self.now + relay.SYNC_TTL)
            self.assertEqual(self.meta()["ver"], 1)
            self.now += 3600
            self.assertEqual(self.request()[0], 200)
            self.assertEqual(writes.call_count, 1)

    def test_four_megabyte_boundary_and_413_leave_previous_blob_intact(self):
        self.assertEqual(relay.SYNC_MAX_BODY, 4 * 1024 * 1024)
        body = b"x" * relay.SYNC_MAX_BODY
        self.assertEqual(self.put(body=body)[0], 204)
        # Only the declared size is needed: over-limit requests are rejected
        # before reading their body. Avoid a platform-dependent broken pipe.
        self.assertEqual(self.put(1, headers={
            "Content-Length": str(relay.SYNC_MAX_BODY + 1)})[0], 413)
        self.assertEqual(self.request()[2], body)
        self.assertEqual(self.meta()["ver"], 1)

    def test_429_all_methods_per_ip_and_next_hour_resets_counter(self):
        self.assertEqual(relay.SYNC_PER_HOUR, 1200)
        self.put()
        ip = "192.0.2.10"  # documentation-only fixture, no external request
        for method in ["GET", "PUT", "DELETE"]:
            relay._sync_hits[ip] = (int(self.now // 3600), 1200)
            self.assertEqual(self.request(method, headers={"X-Real-IP": ip})[0], 429)
        self.assertEqual(self.request(headers={"X-Real-IP": "192.0.2.11"})[0], 200)
        relay._sync_hits[ip] = (int(self.now // 3600), 1199)
        self.assertEqual(self.request(headers={"X-Real-IP": ip})[0], 200)
        self.assertEqual(self.request(headers={"X-Real-IP": ip})[0], 429)
        self.now += 3600
        self.assertEqual(self.request(headers={"X-Real-IP": ip})[0], 200)
        self.assertEqual(relay._sync_hits[ip][1], 1)

    def test_revocation_is_an_opaque_blob_without_server_interpretation(self):
        # The real app encrypts this. The relay must never decode/act on it.
        marker = b'{"kind":"revoked","arbitrary":"fixture padding"}'
        self.assertEqual(self.put(body=marker)[0], 204)
        self.assertEqual(self.request()[2], marker)
        self.assertEqual(self.put(1, body=self.blob)[0], 204)
        self.assertEqual(self.request()[2], self.blob)

    def test_identical_vault_and_sync_ids_are_isolated_for_read_write_delete(self):
        vault_path = f"/api/v/{self.sid}"
        vault_blob = b"vault fixture" * 5
        self.assertEqual(self.put(path=vault_path, body=vault_blob,
                                 headers={"X-Vault-Ttl": "60"})[0], 204)
        self.assertEqual(self.put()[0], 204)
        self.assertEqual(self.request()[2], self.blob)
        self.assertEqual(self.request(path=vault_path)[2], vault_blob)
        self.assertEqual(self.delete()[0], 204)
        self.assertEqual(self.request(path=vault_path)[2], vault_blob)
        self.assertEqual(self.put()[0], 204)
        self.assertEqual(self.delete(path=vault_path)[0], 204)
        self.assertEqual(self.request()[2], self.blob)
        self.assertEqual({p.name for p in Path(self.directory.name).iterdir()},
                         {f"s.{self.sid}.bin", f"s.{self.sid}.meta"})
        self.assertEqual(self.request(path=f"/api/v/s.{self.sid}")[0], 404)

    def test_sync_and_vault_share_disk_cap_and_failed_update_is_atomic(self):
        with patch.object(relay, "VAULT_MAX_TOTAL", len(self.blob) * 2):
            self.assertEqual(self.put()[0], 204)
            self.assertEqual(self.put(path=f"/api/v/{self.sid}",
                                     headers={"X-Vault-Ttl": "60"})[0], 204)
            self.assertEqual(self.put(1, body=self.blob + b"x")[0], 507)
            self.assertEqual(self.request()[2], self.blob)
            self.assertEqual(self.meta()["ver"], 1)
            self.assertEqual(self.delete(path=f"/api/v/{self.sid}")[0], 204)
            self.assertEqual(self.put(1, body=self.blob + b"x")[0], 204)

    def test_metadata_only_stores_hashed_token_devices_and_policy_fields(self):
        device = self.devices[0]
        self.put(headers={"X-Sync-Device": device})
        meta = self.meta()
        self.assertEqual(set(meta), {"exp", "tok", "size", "ver", "dev"})
        self.assertEqual(meta["tok"], relay._token_hash(self.token))
        self.assertEqual(meta["dev"], {relay._device_hash(device): self.now})
        text = self.meta_path().read_text(encoding="utf-8")
        self.assertNotIn(self.token, text)
        self.assertNotIn(device, text)
        self.put(1, headers={"X-Sync-Revoke": "1", "X-Sync-Device": device})
        self.assertEqual(set(self.meta()), {"exp", "tok", "size", "ver", "revoked"})
        self.put(path=f"/api/v/{self.sid}", headers={"X-Vault-Ttl": "600", "X-Vault-Once": "1"})
        vault_meta = Path(self.directory.name, self.sid + ".meta")
        self.assertEqual(set(json.loads(vault_meta.read_text(encoding="utf-8"))),
                         {"exp", "tok", "size", "once"})

    def test_deploy_smoke_uses_disposable_blob_and_cleans_up(self):
        with patch.object(relay, "REQUIRE_DEVICE", True):
            smoke_sync.smoke("http://127.0.0.1:" + str(self.server.server_port))
        self.assertEqual(list(Path(self.directory.name).iterdir()), [])

    def test_app_header_and_malformed_requests(self):
        for method in ["GET", "PUT", "DELETE"]:
            self.assertEqual(self.request(method, headers={"X-VesperTV-App": ""})[0], 403)
        self.assertEqual(self.put(headers={"If-Match": "garbage"})[0], 400)
        self.assertEqual(self.put(token="short")[0], 400)
        self.assertEqual(self.put(body=b"tiny")[0], 400)
        self.assertEqual(self.request(path="/api/sync/../bad")[0], 404)
        self.assertEqual(list(Path(self.directory.name).iterdir()), [])


    def wait_traffic(self, done):
        # The server counts a request after its answer is sent.
        for _ in range(200):
            with relay._traffic_lock:
                if done(relay._traffic):
                    return
            threading.Event().wait(.01)
        self.fail("traffic counters never caught up")

    def test_hourly_traffic_counts_bytes_by_kind_and_sync_answers(self):
        relay._traffic_line()  # start from zero
        self.assertEqual(self.put()[0], 204)
        self.assertEqual(self.request()[0], 200)
        self.assertEqual(self.request(headers={"If-None-Match": '"1"'})[0], 304)
        self.assertEqual(self.request(path="/api/v/missing_vault_fixture_0123")[0], 404)
        self.assertEqual(self.request(path="/sync")[0], 200)
        self.wait_traffic(lambda t: t["sync_put"] == 1 and t["sync_get_304"] == 1
                          and t["sync_get_200"] == 1 and t["vault"][1] and t["other"][1])
        with relay._traffic_lock:
            t = {k: list(v) if isinstance(v, list) else v for k, v in relay._traffic.items()}
        # In: request lines + headers + the uploaded blob; out: the blob back.
        self.assertGreater(t["sync"][0], len(self.blob))
        self.assertGreater(t["sync"][1], len(self.blob))
        self.assertEqual(t["logs"], [0, 0])
        line = relay._traffic_line()
        self.assertTrue(line.startswith("traffic last hour: in "), line)
        self.assertIn("sync GET 200=1 304=1, PUT=1", line)
        self.assertIn("sync ", line)
        self.assertIn("vault ", line)
        self.assertNotIn("logs ", line)  # kinds with no traffic are left out
        # Totals only: no ids, tokens or addresses.
        for secret in (self.sid, self.token, "127.0.0.1"):
            self.assertNotIn(secret, line)
        # Read = start again; an idle hour prints nothing.
        self.assertIsNone(relay._traffic_line())

    def test_traffic_kinds_from_paths(self):
        kinds = {
            f"/api/sync/{self.sid}": "sync",
            f"/api/sync/{self.sid}/devices": "sync",
            f"/api/sync/{self.sid}/play": "play",
            f"/api/sync/{self.sid}/play/reply": "play",
            f"/api/v/{self.sid}": "vault",
            "/api/log": "logs",
            "/api/log/LOG-ABCDEF": "logs",
            "/api/assist/open": "assist",
            "/help": "assist",
            "/api/ai/poll": "ai+mcp",
            "/mcp/" + "a" * 40: "ai+mcp",
            "/oauth/token": "ai+mcp",
            "/api/s/pairing_fixture_0123": "other",
            "/p": "other",
        }
        for path, kind in kinds.items():
            self.assertEqual(relay._traffic_kind(path), kind, path)

    def fill_devices(self):
        self.assertEqual(relay.SYNC_MAX_DEVICES, 6)
        self.assertEqual(self.put(headers={"X-Sync-Device": self.devices[0]})[0], 204)
        for device in self.devices[1:MAX]:
            self.assertEqual(self.request(headers={"X-Sync-Device": device})[0], 200)
        self.assertEqual(len(self.meta()["dev"]), MAX)

    def test_seventh_device_refused_on_get_and_put_per_sync(self):
        self.fill_devices()
        extra = {"X-Sync-Device": self.devices[MAX]}
        for result in [self.request(headers=extra), self.put(1, headers=extra)]:
            self.assertEqual(result[0], 403)
            self.assertEqual(result[1]["X-Sync-Error"], "device-limit")
            self.assertEqual(result[1]["X-Sync-Max-Devices"], "6")
        self.assertEqual(self.meta()["ver"], 1)
        self.assertEqual(len(self.meta()["dev"]), MAX)
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[1],
                                               "If-None-Match": '"1"'})[0], 304)
        # A different sync id has its own budget. Link codes never
        # participate in the device-slot count.
        self.assertEqual(self.put(path="/api/sync/another_fixture_0123456789", headers=extra)[0], 204)

    def test_leave_frees_only_own_slot_without_deleting_snapshot(self):
        self.fill_devices()
        leave = f"/api/sync/{self.sid}/device"
        first = {"X-Sync-Device": self.devices[0]}
        self.assertEqual(self.delete(path=leave, token=self.wrong_token, headers=first)[0], 403)
        self.assertEqual(len(self.meta()["dev"]), MAX)
        self.assertEqual(self.delete(path=leave, headers=first)[0], 204)
        self.assertEqual(self.delete(path=leave, headers=first)[0], 204)
        self.assertEqual(len(self.meta()["dev"]), MAX - 1)
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[MAX]})[0], 200)
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[MAX + 1]})[0], 403)
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[1]})[2], self.blob)
        self.assertEqual(self.meta()["ver"], 1)

    def test_devices_lists_live_slots_and_marks_the_caller(self):
        self.fill_devices()
        path = f"/api/sync/{self.sid}/devices"
        status, headers, body = self.request(path=path, headers={
            "X-Vault-Token": self.token, "X-Sync-Device": self.devices[2]})
        self.assertEqual(status, 200)
        listing = json.loads(body)
        self.assertEqual(listing["max"], MAX)
        self.assertEqual(len(listing["devices"]), MAX)
        mine = relay._device_hash(self.devices[2])
        self.assertEqual([d["id"] for d in listing["devices"] if d["you"]], [mine])
        self.assertTrue(all(d["seen"] == self.now for d in listing["devices"]))
        # Only hashes: no device id ever comes back.
        for device in self.devices:
            self.assertNotIn(device.encode(), body)
        self.assertEqual(self.request(path=path, headers={"X-Vault-Token": self.wrong_token})[0], 403)
        self.assertEqual(self.request(path=path)[0], 400)
        self.assertEqual(self.request(path=f"/api/sync/another_fixture_0123456789/devices",
                                      headers={"X-Vault-Token": self.token})[0], 404)
        # Idle slots are left out like the limit leaves them out.
        self.now += relay.SYNC_DEVICE_IDLE
        listing = json.loads(self.request(path=path, headers={"X-Vault-Token": self.token})[2])
        self.assertEqual(listing["devices"], [])

    def test_remove_frees_a_slot_and_refuses_that_device_for_30_days(self):
        self.fill_devices()
        gone = relay._device_hash(self.devices[1])
        remove = f"/api/sync/{self.sid}/devices/{gone}"
        self.assertEqual(self.delete(path=remove, token=self.wrong_token)[0], 403)
        self.assertEqual(len(self.meta()["dev"]), MAX)
        self.assertEqual(self.delete(path=remove)[0], 204)
        self.assertNotIn(gone, self.meta()["dev"])
        self.assertEqual(self.meta()["gone"], {gone: self.now})
        # The removed device is told so, on GET and PUT, and takes no place.
        for result in [self.request(headers={"X-Sync-Device": self.devices[1]}),
                       self.put(1, headers={"X-Sync-Device": self.devices[1]})]:
            self.assertEqual(result[0], 403)
            self.assertEqual(result[1]["X-Sync-Error"], "device-removed")
        self.assertEqual(len(self.meta()["dev"]), MAX - 1)
        # Its place is free for a new device (a re-link gets a new id).
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[MAX]})[0], 200)
        # An upload keeps the marker; after 30 days it's gone.
        self.assertEqual(self.put(1, headers={"X-Sync-Device": self.devices[0]})[0], 204)
        self.assertIn(gone, self.meta()["gone"])
        self.now += relay.SYNC_DEVICE_IDLE
        self.assertEqual(self.put(2, headers={"X-Sync-Device": self.devices[0]})[0], 204)
        self.assertNotIn("gone", self.meta())
        # Malformed slot ids never match the route.
        self.assertEqual(self.delete(path=f"/api/sync/{self.sid}/devices/XYZ")[0], 404)

    def test_sealed_labels_kept_beside_slots_listed_and_dropped(self):
        label_a = "A" * 60
        label_b = "b_" * 30
        self.assertEqual(self.put(headers={"X-Sync-Device": self.devices[0],
                                           "X-Sync-Label": label_a})[0], 204)
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[1],
                                               "X-Sync-Label": label_b})[0], 200)
        h0, h1 = (relay._device_hash(d) for d in self.devices[:2])
        self.assertEqual(self.meta()["lbl"], {h0: label_a, h1: label_b})
        # A label that isn't base64url (or too short) is ignored.
        self.request(headers={"X-Sync-Device": self.devices[2], "X-Sync-Label": "x y"})
        self.assertEqual(set(self.meta()["lbl"]), {h0, h1})
        listing = json.loads(self.request(path=f"/api/sync/{self.sid}/devices",
                                          headers={"X-Vault-Token": self.token})[2])
        labels = {d["id"]: d.get("label") for d in listing["devices"]}
        self.assertEqual(labels, {h0: label_a, h1: label_b, relay._device_hash(self.devices[2]): None})
        # A new name replaces the old one at once (not only at the hourly touch).
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[0],
                                               "X-Sync-Label": label_b})[0], 200)
        self.assertEqual(self.meta()["lbl"][h0], label_b)
        # An upload keeps the others' labels.
        self.assertEqual(self.put(1, headers={"X-Sync-Device": self.devices[1]})[0], 204)
        self.assertEqual(set(self.meta()["lbl"]), {h0, h1})
        # Leaving and removal drop the label with the slot.
        self.delete(path=f"/api/sync/{self.sid}/device", headers={"X-Sync-Device": self.devices[0]})
        self.assertEqual(set(self.meta()["lbl"]), {h1})
        self.delete(path=f"/api/sync/{self.sid}/devices/{h1}")
        self.assertNotIn("lbl", self.meta())

    def test_reset_drops_removed_markers(self):
        self.fill_devices()
        gone = relay._device_hash(self.devices[3])
        self.assertEqual(self.delete(path=f"/api/sync/{self.sid}/devices/{gone}")[0], 204)
        self.put(1, headers={"X-Sync-Revoke": "1", "X-Sync-Device": self.devices[0]})
        self.assertNotIn("gone", self.meta())
        self.assertEqual(self.request(path=f"/api/sync/{self.sid}/devices",
                                      headers={"X-Vault-Token": self.token})[0], 410)

    def test_slot_expires_exactly_after_30_days_idle(self):
        self.assertEqual(relay.SYNC_DEVICE_IDLE, 30 * 24 * 3600)
        self.fill_devices()
        start = self.now
        self.now += 29 * 24 * 3600
        for device in self.devices[1:MAX]:
            self.assertEqual(self.request(headers={"X-Sync-Device": device})[0], 200)
        self.now = start + relay.SYNC_DEVICE_IDLE - 1
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[MAX]})[0], 403)
        self.now += 1
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[MAX]})[0], 200)
        self.assertNotIn(relay._device_hash(self.devices[0]), self.meta()["dev"])
        self.assertEqual(len(self.meta()["dev"]), MAX)
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[0]})[0], 403)

    def test_revoke_overwrites_snapshot_drops_devices_and_expires_in_30_days(self):
        self.fill_devices()
        marker = b"encrypted reset marker fixture" * 2
        status, headers, _ = self.put(1, body=marker,
            headers={"X-Sync-Device": self.devices[0], "X-Sync-Revoke": "1"})
        self.assertEqual((status, headers["ETag"]), (204, '"2"'))
        expiry = self.now + 30 * 24 * 3600
        self.assertEqual(relay.SYNC_REVOKED_TTL, 30 * 24 * 3600)
        self.assertEqual(self.meta()["exp"], expiry)
        self.assertTrue(self.meta()["revoked"])
        self.assertNotIn("dev", self.meta())
        self.assertEqual(Path(self.directory.name, f"s.{self.sid}.bin").read_bytes(), marker)
        self.assertEqual(self.meta()["size"], len(marker))
        for device in self.devices[:5]:
            self.assertEqual(self.put(2, headers={"X-Sync-Device": device})[0], 410)
        # Refused/offline devices can learn the reset without claiming a
        # slot or extending the marker's fixed retention period.
        self.now += 29 * 24 * 3600
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[3]})[2], marker)
        self.assertEqual(self.request(headers={"X-Sync-Device": self.devices[1],
            "If-None-Match": '"2"'})[0], 304)
        self.assertEqual(self.meta()["exp"], expiry)
        self.assertNotIn("dev", self.meta())
        self.now = expiry
        self.assertEqual(self.request()[0], 404)
        self.assertEqual(list(Path(self.directory.name).iterdir()), [])

    def test_sync_link_vault_is_once_but_transfer_vault_stays_multi_read(self):
        vault = f"/api/v/{self.sid}"
        self.assertEqual(self.put(path=vault, headers={"X-Vault-Ttl": "600", "X-Vault-Once": "1"})[0], 204)
        self.assertEqual(self.request(path=vault)[2], self.blob)
        self.assertEqual(self.request(path=vault)[0], 404)
        self.assertEqual(list(Path(self.directory.name).iterdir()), [])
        self.assertEqual(self.put(path=vault, headers={"X-Vault-Ttl": "600"})[0], 204)
        self.assertEqual(self.request(path=vault)[2], self.blob)
        self.assertEqual(self.request(path=vault)[2], self.blob)
        self.assertEqual(len(list(Path(self.directory.name).iterdir())), 2)

    def test_require_device_switch_and_legacy_compatibility(self):
        self.assertEqual(self.put()[0], 204)
        self.assertEqual(self.request()[0], 200)
        self.assertNotIn("dev", self.meta())
        with patch.object(relay, "REQUIRE_DEVICE", True):
            self.assertEqual(self.request()[0], 400)
            self.assertEqual(self.put(1)[0], 400)
            self.assertEqual(self.request(headers={"X-Sync-Device": "invalid!"})[0], 400)
            device = {"X-Sync-Device": self.devices[0]}
            self.assertEqual(self.request(headers=device)[0], 200)
            self.assertEqual(self.put(1, headers=device)[0], 204)
            self.assertEqual(self.delete(path=f"/api/sync/{self.sid}/device")[0], 400)
        self.assertEqual(self.request()[0], 200)
        self.assertEqual(len(self.meta()["dev"]), 1)


if __name__ == "__main__":
    unittest.main()
