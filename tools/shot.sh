#!/usr/bin/env bash
# Saves a picture of a scene, using a software graphics driver so it works without a graphics card.
#   tools/shot.sh <scene> <png>
#   tools/shot.sh <scene> <png> --seconds 3        let the scene run first (default 1)
#   tools/shot.sh <scene> <png> --size 1280x720    default 1920x1080
#   tools/shot.sh <scene> <png> --press <action>   hold down an input action, such as game_tuning for F1
set -uo pipefail

usage() { sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
[ $# -ge 2 ] || usage
scene="$1"; png="$(realpath -m "$2")"; shift 2
seconds=1; size=1920x1080; press=""
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || usage
  case "$1" in
    --seconds) seconds="$2" ;;
    --size) size="$2" ;;
    --press) press="$2" ;;
    *) usage ;;
  esac
  shift 2
done

cd "$(dirname "$0")/.."
scene="res://${scene#res://}"
GODOT="${GODOT_BIN:-godot}"
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
command -v xvfb-run >/dev/null 2>&1 || { echo "The screenshot tools are missing. Run tools/setup.sh first." >&2; exit 1; }

driver="$(compgen -G '/usr/share/vulkan/icd.d/lvp_icd*.json' | head -n 1)"
[ -n "$driver" ] || { echo "The software graphics driver is missing. Run tools/setup.sh first." >&2; exit 1; }
export VK_ICD_FILENAMES="$driver" VK_DRIVER_FILES="$driver"

[ -f .godot/global_script_class_cache.cfg ] || timeout 600 "$GODOT" --headless --path . --import >/dev/null 2>&1
mkdir -p "$(dirname "$png")"
rm -f "$png"
# A fixed frame rate makes slow drawing look the same as fast drawing.
timeout 900 xvfb-run -a -s "-screen 0 ${size}x24" "$GODOT" --path . --rendering-driver vulkan --audio-driver Dummy \
  --windowed --resolution "$size" --fixed-fps 60 res://tools/shot/shot.tscn -- "$scene" "$png" "$seconds" "$press" >"$LOG" 2>&1
code=$?
if [ $code -ne 0 ] || [ ! -s "$png" ] || grep -qE 'SCRIPT ERROR|SHADER ERROR|(^|[^A-Z])ERROR:' "$LOG"; then
  cat "$LOG" >&2
  echo "The picture didn't come out cleanly. See above." >&2
  exit 1
fi
echo "Saved $png"
