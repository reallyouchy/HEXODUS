#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/build/test-data"
mkdir -p "$XDG_DATA_HOME"
touch build/.gdignore
godot --headless --editor --import > build/import.log 2>&1
for test in v53_space gifts minor_lands clan_ways religion suzerain reforms cities arsenal starts courts orders knowledge unlocks knowledge_ui planet heritage systems hordes campaign smoke fieldwork seasons coasts channels shores river_balance riverlands earthworks loading seams disasters scale scenes tidy reach_shots cracks climate offshore intrigue usual_wonders menu_colors coverage leaving companies lands wonder_sizes rivers longwall easing sizes companies_replay compile ground_rules hearths space heavens starkinds strata frontier pass_shots agents borders xenos outland menus hover reigns perils bank stocks models outposts boats riverside sparks colonies realms_law anthem scenarios drawn v53_realm v53_terrain v53_town v53_weather v53_combat; do
  timeout 180 godot --headless --script "tests/$test.gd" >"build/$test.log" 2>&1 || { cat "build/$test.log"; exit 1; }
  if grep -E 'SCRIPT ERROR|ERROR:' "build/$test.log" | grep -v 'resources still in use'; then cat "build/$test.log"; exit 1; fi
  tail -n 1 "build/$test.log"
done
