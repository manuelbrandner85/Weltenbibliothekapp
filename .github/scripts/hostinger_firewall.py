"""Hostinger VPS firewall helper for the LiveKit workflows.

Usage: hostinger_firewall.py open-ssh | ensure-media | close-ssh

Safety rule: the VPS is shared, and Hostinger firewalls drop everything that is
not explicitly accepted. This script therefore only touches the firewall that
is ALREADY active on the VPS. It never activates one, and it never syncs a
firewall that had unsynced changes made by somebody else.

Env: HOSTINGER_API_TOKEN, VPS_HOST, GITHUB_ENV.
open-ssh exports FIREWALL_ID, VPS_VM_ID and FIREWALL_RULE_ID for later steps.
API reference: https://developers.hostinger.com
"""

import ipaddress
import json
import os
import sys
import time
import urllib.error
import urllib.request

BASE = "https://developers.hostinger.com/api/vps/v1"
SYNC_TIMEOUT_S = 90
SYNC_POLL_S = 5

# Permanent LiveKit ports. Port ranges use a colon in the Hostinger API.
MEDIA_RULES = [
    ("TCP", "7981"),  # RTC TCP fallback
    ("UDP", "60001:61000"),  # WebRTC media
    ("UDP", "3479"),  # built-in TURN
    ("TCP", "3479"),
    ("UDP", "5349"),  # TURN over TLS
    ("TCP", "5349"),
]


class FirewallError(Exception):
    """Expected failure with a message that is safe to log."""


def api(method, path, body=None):
    request = urllib.request.Request(
        BASE + path,
        method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={
            "Authorization": "Bearer " + os.environ["HOSTINGER_API_TOKEN"].strip(),
            "Accept": "application/json",
            "Content-Type": "application/json",
            "User-Agent": "github-actions-firewall-helper",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            return json.loads(response.read() or b"{}")
    except urllib.error.HTTPError as error:
        hint = " (HOSTINGER_API_TOKEN prüfen)" if error.code in (401, 403) else ""
        raise FirewallError(f"{method} {path}: HTTP {error.code}{hint}") from None
    except (OSError, ValueError) as error:
        raise FirewallError(f"{method} {path}: {type(error).__name__}") from None


def export(name, value):
    with open(os.environ["GITHUB_ENV"], "a", encoding="utf-8") as env_file:
        env_file.write(f"{name}={value}\n")


def runner_ip():
    for url in ("https://api.ipify.org", "https://ipv4.icanhazip.com"):
        try:
            with urllib.request.urlopen(url, timeout=10) as response:
                return str(ipaddress.IPv4Address(response.read().decode().strip()))
        except (OSError, ValueError):
            continue
    raise FirewallError("Runner-IP nicht ermittelbar")


def find_vm(host):
    for vm in api("GET", "/virtual-machines"):
        if any(ip.get("address") == host for ip in vm.get("ipv4") or []):
            return vm
    raise FirewallError(f"Kein VPS mit IP {host} in diesem Hostinger-Konto")


def get_firewall(firewall_id):
    return api("GET", f"/firewall/{firewall_id}")


def require_synced(firewall):
    if not firewall.get("is_synced"):
        raise FirewallError(
            "Firewall hat nicht synchronisierte Änderungen. "
            "Bitte im hPanel prüfen, es wurde nichts geändert."
        )


def is_open(firewall, protocol, port):
    """True if the port is accepted from anywhere."""
    wanted = {(protocol, port)}
    if (protocol, port) == ("TCP", "22"):
        wanted.add(("SSH", "22"))
    return any(
        rule.get("action") == "accept"
        and rule.get("source") == "any"
        and (rule.get("protocol"), str(rule.get("port"))) in wanted
        for rule in firewall.get("rules") or []
    )


def add_rule(firewall_id, protocol, port, source="any", detail="any"):
    return api(
        "POST",
        f"/firewall/{firewall_id}/rules",
        {
            "protocol": protocol,
            "port": port,
            "source": source,
            "source_detail": detail,
        },
    )


def sync(firewall_id, vm_id):
    # Re-check right before syncing: the active firewall may have been swapped.
    vm = api("GET", f"/virtual-machines/{vm_id}")
    if str(vm.get("firewall_group_id")) != str(firewall_id):
        raise FirewallError("Firewall ist nicht mehr auf dem VPS aktiv, kein Sync")
    api("POST", f"/firewall/{firewall_id}/sync/{vm_id}")
    deadline = time.monotonic() + SYNC_TIMEOUT_S
    while not get_firewall(firewall_id).get("is_synced"):
        if time.monotonic() > deadline:
            raise FirewallError("Firewall-Sync nicht rechtzeitig bestätigt")
        time.sleep(SYNC_POLL_S)
    print("✅ Firewall synchronisiert")


def open_ssh():
    vm = find_vm(os.environ["VPS_HOST"])
    firewall_id = vm.get("firewall_group_id")
    if not firewall_id:
        print("ℹ️  Keine Firewall auf dem VPS aktiv, es wird nichts geändert")
        return
    firewall = get_firewall(firewall_id)
    require_synced(firewall)
    export("FIREWALL_ID", firewall_id)
    export("VPS_VM_ID", vm["id"])
    if is_open(firewall, "TCP", "22"):
        print("✓ SSH ist bereits offen, keine temporäre Regel nötig")
        return
    rule = add_rule(firewall_id, "TCP", "22", "custom", runner_ip())
    # Export before syncing, so cleanup also runs if the sync fails.
    export("FIREWALL_RULE_ID", rule["id"])
    print("✅ Temporäre SSH-Regel angelegt")
    sync(firewall_id, vm["id"])


def ensure_media():
    firewall_id = os.environ["FIREWALL_ID"]
    firewall = get_firewall(firewall_id)
    missing = [rule for rule in MEDIA_RULES if not is_open(firewall, *rule)]
    if not missing:
        print("✓ Alle LiveKit-Ports sind bereits offen")
        return
    require_synced(firewall)
    for protocol, port in missing:
        add_rule(firewall_id, protocol, port)
        print(f"✅ {protocol} {port} hinzugefügt")
    sync(firewall_id, os.environ["VPS_VM_ID"])


def close_ssh():
    rule_id = os.environ.get("FIREWALL_RULE_ID")
    if not rule_id:
        print("ℹ️  Kein Cleanup nötig (keine temporäre Regel gesetzt)")
        return
    firewall_id = os.environ["FIREWALL_ID"]
    api("DELETE", f"/firewall/{firewall_id}/rules/{rule_id}")
    print("✅ Temporäre SSH-Regel gelöscht")
    # Without this sync the deleted rule would stay active on the VPS.
    sync(firewall_id, os.environ["VPS_VM_ID"])


def main(command):
    commands = {
        "open-ssh": open_ssh,
        "ensure-media": ensure_media,
        "close-ssh": close_ssh,
    }
    if command not in commands:
        print(__doc__)
        return 2
    if command == "open-ssh" and not os.environ.get("HOSTINGER_API_TOKEN", "").strip():
        print("::warning::HOSTINGER_API_TOKEN fehlt, SSH-Freischaltung übersprungen")
        return 0
    try:
        commands[command]()
    except FirewallError as error:
        if command == "open-ssh":
            # SSH may still work, so let the next step decide.
            print(f"::warning::SSH-Freischaltung: {error}")
            return 0
        print(f"::error::{command}: {error}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else ""))
