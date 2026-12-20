#!/usr/bin/env python3
"""Compares the tables, buckets and functions the code uses with the database.

Reads only names from the catalog, never rows. Runs after the migrations and
warns about every name that does not exist, so a forgotten step is noticed.
Needs PROJECT_REF and SUPABASE_ACCESS_TOKEN.
"""
import json
import os
import pathlib
import re
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
PATTERNS = (
    ("table", r"\.from\(\s*['\"]([a-z_0-9]+)['\"]"),
    ("function", r"\.rpc(?:<[^(]*>)?\(\s*['\"]([a-z_0-9]+)['\"]"),
    ("function", r"(?:rest/v1|\$\{rest\})/rpc/([a-z_0-9]+)"),
    ("table", r"(?:rest/v1|\$\{rest\})/(?!rpc\b)([a-z_0-9]+)"),
)
# Known and left out on purpose.
IGNORE = {
    ("function", "ensure_legacy_profile"),  # every member has a session now
    ("function", "touch_legacy_presence"),  # same
    ("table", "live_recordings"),  # nothing records yet, the page says so
    ("table", "user_activity_log"),  # not decided yet
}
QUERY = """
SELECT 'table' AS kind, c.relname AS name FROM pg_class c
  JOIN pg_namespace n ON n.oid = c.relnamespace
  WHERE n.nspname = 'public' AND c.relkind IN ('r', 'v', 'm', 'p')
UNION SELECT 'table', id FROM storage.buckets
UNION SELECT 'column', 'profiles.' || column_name FROM information_schema.columns
  WHERE table_schema = 'public' AND table_name = 'profiles'
UNION SELECT 'function', p.proname FROM pg_proc p
  JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = 'public'
"""


def used(root=ROOT):
    """{(kind, name): first file that uses it}"""
    found = {}
    files = [*root.glob("lib/**/*.dart"), *root.glob("workers/src/**/*.js"),
             *root.glob("supabase/functions/**/*.ts")]
    for path in sorted(files):
        text = path.read_text(encoding="utf-8", errors="ignore")
        for kind, pattern in PATTERNS:
            for name in re.findall(pattern, text):
                found.setdefault((kind, name), path.relative_to(root).as_posix())
    # The columns the profile form saves.
    route = root / "workers/src/routes/profile.js"
    block = re.search(r"PROFILE_COLS = new Set\(\[(.*?)\]", route.read_text(encoding="utf-8"), re.S)
    for name in re.findall(r"'([a-z_]+)'", block.group(1)):
        found.setdefault(("column", "profiles." + name), "profile.js")
    return found


def existing():
    req = urllib.request.Request(
        "https://api.supabase.com/v1/projects/%s/database/query" % os.environ["PROJECT_REF"],
        data=json.dumps({"query": QUERY}).encode(),
        headers={"Authorization": "Bearer " + os.environ["SUPABASE_ACCESS_TOKEN"],
                 "Content-Type": "application/json", "User-Agent": "curl/8"})
    with urllib.request.urlopen(req, timeout=60) as res:
        return {(r["kind"], r["name"]) for r in json.load(res)}


def main():
    want = used()
    missing = sorted(set(want) - existing() - IGNORE)
    print("%d names used, %d missing" % (len(want), len(missing)))
    if missing:
        print("::warning title=Fehlt in der Datenbank::" + " | ".join(
            "%s %s (%s)" % (k, n, want[(k, n)].rsplit("/", 1)[-1]) for k, n in missing))


if __name__ == "__main__":
    sys.exit(main())
