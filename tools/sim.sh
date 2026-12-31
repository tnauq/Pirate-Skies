#!/usr/bin/env bash
# Runs a simulation without a screen. It uses the game's own rules, so what it finds is true of the game.
#   tools/sim.sh fights 1000      runs sims/fights/run.gd and hands it 1000
# Results go into results/, which isn't saved in the repository. Put the table that matters in the task's note.
set -euo pipefail
cd "$(dirname "$0")/.."
name="${1:?Say which one: $(ls -d sims/*/ 2>/dev/null | xargs -n1 basename 2>/dev/null | tr '\n' ' ')}"; shift
[ -f "sims/$name/run.gd" ] || { echo "There's no sims/$name/run.gd." >&2; exit 1; }
[ -f .godot/global_script_class_cache.cfg ] || godot --headless --path . --import >/dev/null 2>&1 || true
mkdir -p results; touch results/.gdignore
godot --headless --path . --fixed-fps 60 -s "sims/$name/run.gd" -- "$@"
