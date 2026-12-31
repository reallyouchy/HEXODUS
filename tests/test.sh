#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
touch build/.gdignore
godot --headless --editor --import > build/import.log 2>&1
# Independent of each other, so several run at once: JOBS sets how many. Each has a folder of its own for saves and settings.
one() {
  export XDG_DATA_HOME="$PWD/build/test-data/$1"
  mkdir -p "$XDG_DATA_HOME"
  local log="build/$1.log" code=0
  timeout 180 godot --headless --script "tests/$1.gd" >"$log" 2>&1 &
  local game=$!
  # A script that stops on an error leaves the game standing, so it is ended there and then.
  while kill -0 $game 2>/dev/null; do
    if grep -q 'SCRIPT ERROR' "$log"; then sleep 1; kill $game 2>/dev/null || true; break; fi
    sleep 0.3
  done
  wait $game || code=$?
  if [ $code != 0 ] || grep -E 'SCRIPT ERROR|ERROR:' "$log" | grep -Eqv 'resources still in use|leaked at exit|Pages in use exist at exit'; then cat "$log"; echo "FAILED $1"; return 1; fi
  echo "$1: $(tail -n 1 "$log")"
}
export -f one
tests="v65 v64 v63 v62 legions v61 v53_space gifts minor_lands clan_ways religion suzerain reforms cities arsenal starts courts orders knowledge unlocks knowledge_ui planet heritage systems hordes campaign smoke fieldwork seasons coasts channels shores river_balance riverlands earthworks loading seams disasters scale scenes tidy reach_shots cracks climate offshore intrigue usual_wonders menu_colors coverage leaving companies lands wonder_sizes rivers longwall easing sizes companies_replay compile ground_rules hearths space heavens starkinds strata frontier pass_shots agents borders xenos outland menus hover reigns perils bank stocks models outposts boats riverside sparks colonies realms_law anthem scenarios drawn v53_realm v53_terrain v53_town v53_weather v53_combat v54 v54_charts v55 v60"
if [ $# -gt 0 ]; then tests="$*"; fi
printf '%s\n' $tests | xargs -P "${JOBS:-$(( ($(nproc) + 1) / 2 ))}" -I{} bash -c 'one {}'
