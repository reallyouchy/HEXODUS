# HEXODUS landscape edition

This edition is based on the uploaded 0.8.2 project. The gameplay world is still a sphere. Zoom out to see the planet against the original star field. Normal gameplay and the photo controls use the same terrain, models and shaders.

## Play and inspect

Open the extracted project.godot in Godot 4.7.2 and allow the first asset import to finish. Press F5. Blender is optional for playing.

Start a new civilization on seed **78**. The opening crosses a savannah coast. Gather wood and advance three turns to unlock Fire. Found a settlement for two hide shelters, a rack and a stone hearth. Try a new game with the full map revealed to compare distant mountain regions. Generated regions depend on the seed, planet and setup options.

Use the menu's **Landscape** button to cycle Low, Medium, High and Ultra. Changing detail in a campaign rebuilds the mesh and may pause the game. The desktop default is High. The browser default is Medium. High and Ultra enable real-time sun shadows and local firelight. Lower settings thin vegetation and reduce terrain subdivision. Ultra adds a shadow split. Ground relief, the climate palette and weather are available at every setting.

| Control | In photo mode |
| --- | --- |
| P | Enter or leave from a running game |
| Esc | Leave |
| Left drag | Rotate the globe |
| Wheel | Zoom |
| Right drag | Turn and tilt the camera |
| Q and E | Rotate the viewing angle |
| R and F | Adjust the tilt |
| T | Cycle live time, dawn, noon, golden hour, dusk and night |
| G | Toggle the grid for the shot |

Photo mode hides the HUD and blocks move orders. Exploration limits still apply. Use your platform's screenshot command. The live simulation stays in the same turn. Leaving restores the previous grid, automatic camera angle and lighting cycle.

## How the landscape works

- **src/geology.gd** maps each biome to four blending weights. These control sandstone, glacial cover, humid vegetation and volcanic rock. The height function forms sediment benches, ice troughs and eroded tropical ridges.
- **src/planet.gd** separates the visual surface from the simulation's original elevation samples. Both use the same cell centers and seeds. Rivers share a bend function between channel carving and water geometry.
- **src/globe.gd** computes smooth normals before dividing the sphere into regions. It culls hidden regions, streams local vegetation and substitutes simpler crowns at distance. Terrain rebuilds on a new map or a detail change. Unit refreshes reuse the landscape.
- **art/terrain.gdshader** blends climate data, ground maps, rock bands, wetness and temperature-dependent snow in planet space. Water, ice, rivers, atmospheric color, border accents and exploration clouds have separate materials.
- **src/habitat.gd** sets species mixes, outcrops, ground cover and height limits per biome. The local random sequence uses the seed and cell ID. A new game using identical settings places the same vegetation.
- **src/soundfields.gd** samples the explored focus tile and nearby known tiles. Up to five ambient loops blend with three spare voices for transitions. Sounds include wind, bird calls, insects, coastal surf, running water, weather, fire and industry. The mix fades with altitude. The original age music, leader themes, title track and music selection logic remain intact. Ambience and Effects use their existing volume controls.
- **src/atlas.gd** uses the current front rather than a turn-number timer for precipitation. Rain and snow streaks are HUD effects and disappear in photo mode. Front clouds and lighting remain in the scene.

## Edit and regenerate

The main kit remains in **tools/Atelier.blend**. Open **tools/Fieldwork.blend** in Blender 4.3.2 for the new collection. The top-level objects are arranged on a contact sheet for editing. Keep their local origins and mesh names. Hunter head and leg pieces must remain parented at their pivots. The game assigns materials and placements at runtime, so Blender's solid viewport will differ from the game.

To use hand edits, preserve the hierarchy, reset top-level translations to zero in an export copy and export the scene to **art/fieldwork.glb** with Y up and material vertex colors. Retain the Color attribute. Reimport in Godot and run the fieldwork test.

The following commands regenerate the procedural originals from the project root. Regeneration replaces the files named by each generator. Save hand edits separately.

```sh
blender -b -t 2 -P tools/fieldwork.py
python3 tools/soundfields.py
godot --headless --editor --import
```

The sound generator uses NumPy, SciPy and FFmpeg. It synthesizes twelve new ambient beds and three action sounds from generated waves and noise. It has no music inputs or outputs. The project also retains its original meadow and rain beds.

## Test and release

Use a disposable data directory for scripted playthroughs. The test suite uses build/test-data. The render scripts use Godot's user data folder. Run capture scripts with a working graphics display.

```sh
bash tests/test.sh
XDG_DATA_HOME="$PWD/build/net-data" bash tests/net.sh
godot --headless --script tests/earth_check.gd
SERIES=gallery godot --audio-driver Dummy --script tests/landscapes.gd -- --gallery
godot --audio-driver Dummy --script tests/valleys.gd
bash tools/package.sh
```

The last step needs matching Godot export templates. The gallery uses staged camera, weather and settlement conditions. Valley studies use a separate simulation on seed 1847. They place a camp on selected natural terrain without changing player saves.

For itch.io, choose an HTML game and upload **HEXODUS-web.zip** intact. Select browser play, a 1280 × 720 frame, click to launch and fullscreen. WebGL 2 is required. The single-thread build does not require cross-origin isolation. Test with the draft page before release. Native Windows and Linux builds can be offered as separate downloads. Browser platform and networking restrictions still apply. No content has been published.

## Credits and limitations

All new assets were generated for this project using the included scripts, the supplied primitive-building routines, GDScript and shaders. No external game assets, stock recordings, photographs or reference artwork were embedded. Preserve the project's existing Godot, font and component notices on distribution.

The graphics use stylized geometry and the GL Compatibility renderer. The sky, haze, moving water and snow use real-time approximations. There is no fluid solver, full atmospheric scattering simulation, independent wildlife AI or complete new animation library for every unit. The camp and two starting figures have the most extensive model changes. Later settlements combine regional structures with existing city cores. The existing progression, cultural art, interface and space systems remain in place. Some terrain intersections, visible vegetation changes at distance, angular cloud boundaries and short river joins can still occur. Browser load time and large-map memory vary by device.
