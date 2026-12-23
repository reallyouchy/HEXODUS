#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/{web,linux,windows,packages}
touch build/.gdignore
for target in Web Linux Windows; do
  godot --headless --export-release "$target" > "build/export-$target.log" 2>&1 || { tail -40 "build/export-$target.log"; exit 1; }
  if grep -E 'ERROR:' "build/export-$target.log"; then exit 1; fi
done
# The browser fetches the leaders' courts beside the game, in a second file.
godot --headless --export-pack Courts build/web/courts.pck > build/export-Courts.log 2>&1
python3 - <<'PY'
import os
page = open('build/web/index.html').read()
page = page.replace('"fileSizes":{', '"fileSizes":{"courts.pck":%d,' % os.path.getsize('build/web/courts.pck'), 1)
start = 'engine.startGame({'
assert page.count(start) == 1 and '"courts.pck"' in page
page = page.replace(start, "const courts = engine.preloadFile('courts.pck', 'courts.pck');\n\t\tconst begin = engine.start.bind(engine);\n\t\tengine.start = (...options) => courts.then(() => begin(...options));\n\t\t" + start)
open('build/web/index.html', 'w').write(page)
for name in ('index.pck', 'courts.pck'):
    size = os.path.getsize('build/web/' + name)
    assert size < 200e6, '%s is %d MB: itch.io refuses single files above 200 MB' % (name, size >> 20)
PY
chmod +x build/linux/HEXODUS.x86_64
for system in web linux windows; do
  cd "build/$system"
  case "$system" in
    web) files=(index.html index.js index.*.js index.wasm index.pck courts.pck index.png index.*.png) ;;
    linux) files=(HEXODUS.x86_64) ;;
    windows) files=(HEXODUS.exe) ;;
  esac
  if [[ -f ../../docs/PLAY.md ]]; then
    cp ../../docs/PLAY.md HOW-TO-PLAY.txt
    cp ../../art/{Cinzel,Lato}-OFL.txt .
    cp ../../docs/{NOTICES,Godot-COPYRIGHT}.txt .
    files+=(HOW-TO-PLAY.txt Cinzel-OFL.txt Lato-OFL.txt NOTICES.txt Godot-COPYRIGHT.txt)
  fi
  zip -q -FS "../packages/HEXODUS-$system.zip" "${files[@]}"
  unzip -tq "../packages/HEXODUS-$system.zip"
  cd ../..
done
(cd build/packages && sha256sum HEXODUS-*.zip > SHA256SUMS.txt)
