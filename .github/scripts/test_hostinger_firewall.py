"""Run: python3 -m unittest discover -s .github/scripts"""

import os
import tempfile
import unittest
from unittest import mock

import hostinger_firewall as hf

HOST = "192.0.2.10"


def rule(rule_id, protocol, port, source="any", detail="any"):
    return {
        "id": rule_id,
        "action": "accept",
        "protocol": protocol,
        "port": port,
        "source": source,
        "source_detail": detail,
    }


class FakeApi:
    """In-memory Hostinger API. Firewall 1 is empty, firewall 2 is in use."""

    def __init__(self, active=2, rules=(), synced=True, sync_works=True):
        self.vm = {"id": 7, "firewall_group_id": active, "ipv4": [{"address": HOST}]}
        self.firewall = {"id": 2, "is_synced": synced, "rules": list(rules)}
        self.sync_works = sync_works
        self.writes = []

    def __call__(self, method, path, body=None):
        if method != "GET":
            self.writes.append((method, path))
        if (method, path) == ("GET", "/virtual-machines"):
            return [self.vm]
        if (method, path) == ("GET", "/virtual-machines/7"):
            return self.vm
        if (method, path) == ("GET", "/firewall/2"):
            return self.firewall
        if (method, path) == ("POST", "/firewall/2/rules"):
            new = {"id": 100 + len(self.firewall["rules"]), "action": "accept", **body}
            self.firewall["rules"].append(new)
            self.firewall["is_synced"] = False
            return new
        if method == "DELETE" and path.startswith("/firewall/2/rules/"):
            rule_id = path.rsplit("/", 1)[1]
            self.firewall["rules"] = [
                r for r in self.firewall["rules"] if str(r["id"]) != rule_id
            ]
            self.firewall["is_synced"] = False
            return {}
        if (method, path) == ("POST", "/firewall/2/sync/7"):
            if not self.sync_works:
                raise hf.FirewallError("sync failed")
            self.firewall["is_synced"] = True
            return {}
        raise AssertionError(f"unexpected call {method} {path}")


class FirewallTest(unittest.TestCase):
    def run_command(self, command, fake):
        """Run like a workflow step and carry GITHUB_ENV over to the next one."""
        with mock.patch.object(hf, "api", fake), mock.patch.object(
            hf, "runner_ip", return_value="198.51.100.5"
        ), mock.patch("builtins.print"):
            code = hf.main(command)
        with open(os.environ["GITHUB_ENV"], encoding="utf-8") as env_file:
            os.environ.update(line.strip().split("=", 1) for line in env_file)
        return code

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        env_path = os.path.join(folder.name, "env")
        open(env_path, "w").close()
        values = {"GITHUB_ENV": env_path, "VPS_HOST": HOST, "HOSTINGER_API_TOKEN": "x"}
        patcher = mock.patch.dict(os.environ, values)
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_no_active_firewall_changes_nothing(self):
        fake = FakeApi(active=None)
        self.assertEqual(self.run_command("open-ssh", fake), 0)
        self.assertEqual(fake.writes, [])
        self.assertNotIn("FIREWALL_ID", os.environ)

    def test_foreign_unsynced_changes_are_not_pushed(self):
        fake = FakeApi(synced=False)
        self.assertEqual(self.run_command("open-ssh", fake), 0)
        self.assertEqual(fake.writes, [])
        self.assertNotIn("FIREWALL_ID", os.environ)

    def test_ssh_already_open_changes_nothing(self):
        fake = FakeApi(rules=[rule(1, "TCP", "22")])
        self.assertEqual(self.run_command("open-ssh", fake), 0)
        self.assertEqual(self.run_command("close-ssh", fake), 0)
        self.assertEqual(fake.writes, [])

    def test_temporary_rule_is_added_removed_and_synced(self):
        fake = FakeApi(rules=[rule(1, "TCP", "443")])
        self.assertEqual(self.run_command("open-ssh", fake), 0)
        self.assertEqual(fake.firewall["rules"][1]["source_detail"], "198.51.100.5")
        self.assertTrue(fake.firewall["is_synced"])
        self.assertEqual(self.run_command("close-ssh", fake), 0)
        self.assertEqual([r["id"] for r in fake.firewall["rules"]], [1])
        self.assertTrue(fake.firewall["is_synced"])

    def test_cleanup_still_runs_after_failed_sync(self):
        fake = FakeApi(sync_works=False)
        self.assertEqual(self.run_command("open-ssh", fake), 0)
        fake.sync_works = True
        self.assertEqual(self.run_command("close-ssh", fake), 0)
        self.assertEqual(fake.firewall["rules"], [])

    def test_cleanup_failure_is_loud(self):
        fake = FakeApi()
        self.run_command("open-ssh", fake)
        fake.sync_works = False
        self.assertEqual(self.run_command("close-ssh", fake), 1)

    def test_swapped_firewall_is_not_synced(self):
        fake = FakeApi()
        self.run_command("open-ssh", fake)
        fake.vm["firewall_group_id"] = 1
        fake.writes.clear()
        self.assertEqual(self.run_command("close-ssh", fake), 1)
        self.assertEqual([method for method, _ in fake.writes], ["DELETE"])

    def test_media_adds_only_missing_rules(self):
        existing = [rule(i, *r) for i, r in enumerate(hf.MEDIA_RULES[1:])]
        fake = FakeApi(rules=[rule(50, "TCP", "22"), *existing])
        self.run_command("open-ssh", fake)
        self.assertEqual(self.run_command("ensure-media", fake), 0)
        self.assertEqual(
            fake.writes, [("POST", "/firewall/2/rules"), ("POST", "/firewall/2/sync/7")]
        )
        fake.writes.clear()
        self.assertEqual(self.run_command("ensure-media", fake), 0)
        self.assertEqual(fake.writes, [])

    def test_missing_token_only_warns(self):
        os.environ["HOSTINGER_API_TOKEN"] = ""
        self.assertEqual(self.run_command("open-ssh", FakeApi()), 0)


if __name__ == "__main__":
    unittest.main()
