#!/usr/bin/env bash
# Builds the version that runs in a phone's browser, into build/web/.
# The first run downloads Godot's export templates, about 1.3 GB, and keeps the one file it needs.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="4.8-stable"
BASE="${GODOT_BASE_URL:-https://github.com/godotengine/godot/releases/download}/${VERSION}"
TPZ="Godot_v${VERSION}_export_templates.tpz"
TEMPLATE="web_nothreads_release.zip"
TEMPLATES="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${VERSION/-/.}"
OUT="build/web"

fail() { echo "BUILD FAILED: $1" >&2; exit 1; }
LOG="$(mktemp)"; tmp="$(mktemp -d)"
trap 'rm -rf "$LOG" "$tmp"' EXIT

if [ ! -s "$TEMPLATES/$TEMPLATE" ]; then
  echo "Downloading the export templates..."
  curl -fsSL --retry 3 -o "$tmp/$TPZ" "$BASE/$TPZ"
  curl -fsSL --retry 3 -o "$tmp/sums.txt" "$BASE/SHA512-SUMS.txt"
  want="$(awk -v f="$TPZ" '{n = $2; sub(/^\*/, "", n)} n == f {print $1}' "$tmp/sums.txt")"
  have="$(sha512sum "$tmp/$TPZ" | cut -d' ' -f1)"
  [ -n "$want" ] && [ "$want" = "$have" ] || fail "the templates don't match their published checksum."
  mkdir -p "$TEMPLATES"
  python3 - "$tmp/$TPZ" "templates/$TEMPLATE" "$TEMPLATES/$TEMPLATE" <<'PY'
import os, shutil, sys, zipfile
archive, member, target = sys.argv[1:]
with zipfile.ZipFile(archive) as z, z.open(member) as source, open(target + ".part", "wb") as out:
    shutil.copyfileobj(source, out)
os.replace(target + ".part", target)
PY
fi

rm -rf "$OUT"; mkdir -p "$OUT"
touch build/.gdignore # Or Godot would import one build's files into the next.
[ -f .godot/global_script_class_cache.cfg ] || godot --headless --path . --import >/dev/null 2>&1 || true
code=0
timeout 600 godot --headless --path . --export-release Web "$OUT/index.html" >"$LOG" 2>&1 || code=$?
if [ $code -ne 0 ] || grep -qE 'SCRIPT ERROR|(^|[^A-Z])ERROR:' "$LOG"; then cat "$LOG" >&2; fail "Godot couldn't export the game."; fi
for ext in html js wasm pck; do [ -s "$OUT/index.$ext" ] || { cat "$LOG" >&2; fail "index.$ext is missing."; }; done

# The .pck holds the whole game, so a mistake in what got packed shows up here.
pck="$PWD/$OUT/index.pck"
(cd "$tmp" && timeout 120 godot --headless --main-pack "$pck" --quit-after 60) >"$LOG" 2>&1 || { cat "$LOG" >&2; fail "the packed game doesn't start."; }
if grep -qE 'SCRIPT ERROR|(^|[^A-Z])ERROR:' "$LOG" || ! grep -q 'The menu found ' "$LOG"; then cat "$LOG" >&2; fail "the packed game doesn't start."; fi
grep 'The menu found ' "$LOG"
echo "Built $OUT ($(du -sh "$OUT" | cut -f1))"
