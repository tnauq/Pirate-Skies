#!/usr/bin/env bash
# Imports the project and runs every test without a screen. Passing this is the bar for every pull request.
#   tools/check.sh           everything
#   tools/check.sh hull      only the tests with "hull" in their name, for a quick look while working
set -uo pipefail
cd "$(dirname "$0")/.."

GODOT="${GODOT_BIN:-godot}"
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT

fail() {
  echo
  echo "CHECK FAILED: $1"
  exit 1
}

# The loop's own rules and the task list. These take a second.
if [ $# -eq 0 ] && command -v node >/dev/null 2>&1; then
  node --test tools/loop/loop.test.mjs >"$LOG" 2>&1 || { cat "$LOG"; fail "the loop's own tests."; }
  node tools/loop/next.mjs --audit || fail "docs/TASKS.md has a mistake in it."
fi

command -v "$GODOT" >/dev/null 2>&1 || fail "Godot isn't installed. Run tools/setup.sh first."

# On a fresh copy the first import can complain about classes it hasn't found yet, so only the last one counts.
echo "Importing the project..."
[ -f .godot/global_script_class_cache.cfg ] || timeout 600 "$GODOT" --headless --path . --import >/dev/null 2>&1
timeout 600 "$GODOT" --headless --path . --import >"$LOG" 2>&1
code=$?
# Godot can print a script error and still exit with 0, so read what it said.
if [ $code -ne 0 ] || grep -qE '(^|[^A-Z])ERROR:' "$LOG"; then
  cat "$LOG"
  fail "the project didn't import cleanly."
fi

# Every script and asset has a .uid or .import file beside it, and those have to be committed too.
missing="$(git ls-files --others --exclude-standard -- '*.uid' '*.import' 2>/dev/null)"
if [ -n "$missing" ]; then
  echo "These files belong in the commit too:"
  echo "$missing" | sed 's/^/  /'
  # On GitHub everything is committed, so a new one means it was left out.
  [ -z "${CI:-}" ] || fail "some .uid or .import files weren't committed."
fi

# Several copies of Godot share the tests out, one for each core. Each has its own folder for saves,
# because every test starts by emptying it. CHECK_JOBS=1 runs them in one copy.
jobs="${CHECK_JOBS:-$(nproc)}"
[ $# -eq 0 ] || jobs=1
WORK="$(mktemp -d -t pirate-check-XXXXXX)"
trap 'rm -rf "$LOG" "$WORK"' EXIT
mkdir "$WORK/claims"
echo "Running the tests, $jobs at a time..."
for n in $(seq "$jobs"); do
  mkdir "$WORK/data$n"
  (
    XDG_DATA_HOME="$WORK/data$n" timeout 1800 "$GODOT" --headless --fixed-fps 60 --path . \
      res://tools/testing/run_tests.tscn -- "--share=$WORK/claims" "$@" 2>&1 | tee "$WORK/log$n"
    echo "${PIPESTATUS[0]}" >"$WORK/code$n"
  ) &
done
wait

ran=0
problem=""
for n in $(seq "$jobs"); do
  code="$(cat "$WORK/code$n")"
  log="$WORK/log$n"
  if [ "$code" -eq 124 ]; then
    problem="the tests got stuck."
  elif grep -qE '^[0-9]+ of [0-9]+ tests failed\.' "$log"; then
    problem="see the lines marked FAIL above."
  elif [ "$jobs" -gt 1 ] && grep -qx 'No tests ran.' "$log"; then
    continue # The other copies had claimed them all.
  elif [ "$code" -ne 0 ] || ! grep -qE '^All [0-9]+ tests passed\.' "$log"; then
    problem="${problem:-the tests stopped before the end.}"
  elif grep -qE 'SCRIPT ERROR|Parse Error' "$log"; then
    problem="${problem:-a script error was printed. See above.}"
  fi
  ran=$((ran + $(sed -nE 's/^(All|[0-9]+ of) ([0-9]+) tests .*/\2/p' "$log" | tail -1 | grep . || echo 0)))
done
if [ -n "$problem" ]; then
  grep -hA6 '^  FAIL  ' "$WORK"/log* | sed '/^  ok /d'
  fail "$problem"
fi
# Every claimed test has to have been reported, so one can't go missing between copies.
[ "$ran" -gt 0 ] || fail "no tests ran."
[ "$ran" -eq "$(ls "$WORK/claims" | wc -l)" ] || fail "some tests started and never reported."

echo
echo "All $ran tests passed."
echo "CHECK PASSED"
