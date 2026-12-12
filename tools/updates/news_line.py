"""Prints the news line for a patch changelog, or nothing.

The newest entry of lib/data/neuigkeiten.dart, as '@@' + hex of its UTF-8
JSON (older app versions skip such a line). Nothing when the last patch in
update_history already carried the same entry, so news is shown only once.

usage: python3 tools/updates/news_line.py
env:   SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY (optional, for the check)
"""
import json
import os
import re
import sys
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def newest():
    with open(os.path.join(ROOT, "lib", "data", "neuigkeiten.dart"), encoding="utf-8") as f:
        src = f.read()
    m = re.search(r"r'''(.*?)'''", src, re.S)
    data = json.loads(m.group(1))
    return data["updates"][0]


def line(entry):
    raw = json.dumps(entry, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    return "@@" + raw.hex()


def last_patch_changelog():
    url, key = os.environ.get("SUPABASE_URL"), os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        return ""
    req = urllib.request.Request(
        f"{url}/rest/v1/update_history?type=eq.patch&select=changelog&order=published_at.desc&limit=1",
        headers={"apikey": key, "Authorization": f"Bearer {key}"},
    )
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            rows = json.load(r)
        return (rows[0].get("changelog") or "") if rows else ""
    except Exception as e:  # the check is a nicety, never a blocker
        print(f"news_line: check skipped ({e})", file=sys.stderr)
        return ""


def main():
    out = line(newest())
    if out in last_patch_changelog().splitlines():
        return
    print(out)


if __name__ == "__main__":
    main()
