#!/usr/bin/env bash
# Full Werkstatt check. Runs every step, never stops early, and writes
# .werkstatt/checks.json (ok | rot | übersprungen per step) plus
# .werkstatt/fehler.log with the exact errors for the auto-fix step.
mkdir -p .werkstatt
LOG=.werkstatt/fehler.log
: > "$LOG"
declare -A R

run() { # name, label, command...
  local name="$1" label="$2"; shift 2
  echo "[GATE] $label ..."
  if "$@" > ".werkstatt/$name.txt" 2>&1; then
    R[$name]=ok
  else
    R[$name]=rot
    { echo "===== $label ====="; tail -n 120 ".werkstatt/$name.txt"; echo; } >> "$LOG"
  fi
}

flutter pub get > .werkstatt/pub.txt 2>&1 || { echo "===== pub get =====" >> "$LOG"; tail -n 60 .werkstatt/pub.txt >> "$LOG"; }

run records "Record-Guard" python3 scripts/check_dart_records.py

icons_check() {
  local tag
  tag="v$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml | tr -d '[:space:]')"
  git fetch -q --depth=1 origin "refs/tags/$tag:refs/tags/$tag" || { echo "Neuer Release, keine Pruefung"; return 0; }
  local new
  new=$(comm -13 <(git grep -hoE '\bIcons\.[a-z0-9_]+' "$tag" -- 'lib/*.dart' | sort -u) \
                 <(git grep -hoE '\bIcons\.[a-z0-9_]+' HEAD -- 'lib/*.dart' | sort -u) | paste -sd' ')
  if [ -n "$new" ]; then echo "Icons fehlen im installierten Release $tag: $new"; return 1; fi
}
run icons "Icons" icons_check

run analyze "Analyse" flutter analyze --no-fatal-infos --no-fatal-warnings
run tests "Tests" flutter test --reporter expanded
run web "Web-Bau" flutter build web --release --dart-define=APP_VERSION=werkstatt

rm -rf build/shots/werkstatt
if ls test_shots/werkstatt/*_test.dart > /dev/null 2>&1; then
  run shots "Vorschaubilder" flutter test test_shots/werkstatt
else
  R[shots]=rot
  echo "===== Vorschaubilder =====" >> "$LOG"
  echo "Keine Datei test_shots/werkstatt/auftrag_<nr>_test.dart. Bitte Vorschaubilder der geänderten Bildschirme anlegen (siehe .github/werkstatt/regeln.md)." >> "$LOG"
  # Worker-/Datenbank-only orders have no screen to show.
  if git diff --quiet origin/main...HEAD -- lib/; then R[shots]=übersprungen; : > "$LOG.tmp"; grep -v "Vorschaubilder\|auftrag_<nr>" "$LOG" > "$LOG.tmp"; mv "$LOG.tmp" "$LOG"; fi
fi

if git diff --quiet origin/main...HEAD -- android/; then
  R[android]=übersprungen
else
  run android "Android-Bau" flutter build apk --debug --target-platform android-arm64
fi

if git diff --quiet origin/main...HEAD -- workers/; then
  R[worker]=übersprungen
else
  worker_check() {
    (cd workers && npx --yes wrangler@3 deploy --dry-run --outdir /tmp/wdry) || return 1
    if ls workers/*.test.mjs > /dev/null 2>&1; then node --test workers/*.test.mjs || return 1; fi
  }
  run worker "Worker" worker_check
fi

{
  printf '{'
  first=1
  for k in records icons analyze tests web shots android worker; do
    [ -z "${R[$k]:-}" ] && continue
    [ $first = 1 ] || printf ','
    first=0
    printf '"%s":"%s"' "$k" "${R[$k]}"
  done
  printf '}\n'
} > .werkstatt/checks.json
cat .werkstatt/checks.json
