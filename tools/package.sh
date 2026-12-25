#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/{web,linux,windows,macos,packages}
touch build/.gdignore
for target in Web Linux Windows macOS; do
  godot --headless --export-release "$target" > "build/export-$target.log" 2>&1 || { tail -40 "build/export-$target.log"; exit 1; }
  if grep -E 'ERROR:' "build/export-$target.log"; then exit 1; fi
done
godot --headless --script tools/halls.gd
chmod +x build/linux/HEXODUS.x86_64
for system in web linux windows; do
  cd "build/$system"
  case "$system" in
    web) files=(index.html index.js index.*.js index.wasm index.pck index.png index.*.png halls/*.pck) ;;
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
cp build/macos/HEXODUS-macos.zip build/packages/
(cd build/packages && sha256sum HEXODUS-*.zip > SHA256SUMS.txt)
