#!/bin/bash
# Portable proof renders from the current project, with no machine-specific paths.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT" || exit 1
GODOT_BIN="${GODOT_BIN:-$(command -v godot || command -v godot4 || true)}"
if [ -z "$GODOT_BIN" ]; then
  echo "Godot executable not found; set GODOT_BIN to a Godot 4.7 binary." >&2
  exit 127
fi
if command -v xvfb-run >/dev/null 2>&1; then
  DISPLAY_RUNNER=(xvfb-run -a -s "-screen 0 1280x720x24")
else
  DISPLAY_RUNNER=()
fi
OUT="${ROOT}/screenshots_generated"
mkdir -p "$OUT"
S="$OUT/render_summary.txt"
: > "$S"

framed() {
  n=$1; m=$2; t=$3; x=$4; z=$5
  "${DISPLAY_RUNNER[@]}" "$GODOT_BIN" --path "$ROOT" --main-scene res://framed_shot.tscn \
    --resolution 1280x720 -- "$n" "$m" "$t" "$x" "$z" > "$OUT/F_$n.log" 2>&1
  echo "FRAMED $n rc=$? $(grep -a GAME_SHOT_OK "$OUT/F_$n.log" | tail -1) $(grep -a 'SHOT_RECT fully_inside' "$OUT/F_$n.log" | tail -1)" >> "$S"
}

play() {
  n=$1; m=$2
  "${DISPLAY_RUNNER[@]}" "$GODOT_BIN" --path "$ROOT" --main-scene res://gameshot.tscn \
    --resolution 1280x720 -- "$n" "$m" 0 1.7 40 0 2.2 -20 --capture > "$OUT/F_$n.log" 2>&1
  echo "PLAY $n rc=$? $(grep -a GAME_STATS "$OUT/F_$n.log" | tail -1)" >> "$S"
}

framed 01_wide_day day wide 0 100
framed 02_building_facade day building 12 10
framed 03_multi_buildings day multi 12 10
framed 04_night_lamp night lamp 0 0
play 05_street_day day
play 06_street_night night
echo BATCH_DONE >> "$S"
