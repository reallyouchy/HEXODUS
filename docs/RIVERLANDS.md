# HEXODUS 0.9.3 · Riverlands

Open project.godot in Godot 4.8. The Web preset uses a single thread. The web ZIP places index.html at its root. Upload the ZIP as an HTML game on itch.io and enable browser play. Use a new campaign for the revised starts and footprints. Existing saves retain their original units and landmark locations.

See [the field guide](PLAY.md) for mechanics, controls and balance choices.

## Landmarks

Each wonder contributes once per settlement. The first explorer receives 15 culture, later explorers receive 5. New maps use the same names on generated planets and Earth.

| Landmark | Tiles | Food | Industry | Culture | Visual |
| --- | ---: | ---: | ---: | ---: | --- |
| Polar Auroras | Varies | 0 | 0 | 5 | Animated curtains around both polar circles |
| Victoria Falls | 2 | 2 | 1 | 3 | White water and drifting spray |
| Great Barrier Reef | 4 | 3 | 0 | 2 | Turquoise shallows and mottled reef beds |
| Mount Everest | 1 | 0 | 3 | 3 | Snow ridges around a central horn |
| Mount Kilimanjaro | 1 | 1 | 2 | 3 | Broad summit and basalt tones |
| Salar de Uyuni | 2 | 0 | 2 | 3 | Pale salt flats |
| Redwood National Park | 3 | 2 | 2 | 2 | Tall conifers with layered crowns |
| Grand Canyon | 3 | 0 | 2 | 4 | Banded cliffs and a winding channel |

## Art direction

These four generated sheets contain 64 reference studies for Earth terrain. They are concept art. The game draws procedural geometry and materials. The first three sheets progress from plains to hills, mountains and volcanoes. Wetland highlands are exploratory concepts. The generator places wetlands on plains.

- [Cold](TileReferences/Cold.png) covers ice, tundra, taiga and steppe.
- [Warm](TileReferences/Warm.png) covers desert, savannah, jungle and grassland.
- [Valleys](TileReferences/Valleys.png) covers forest, wetlands and river variations.
- [Water](TileReferences/Water.png) covers oceans, reefs, seagrass, kelp, ice, lakes and coasts.

## Verification

Run `godot --headless --import` once in the project folder. Use `godot --headless -s tests/channels.gd` for river navigation and wetland distribution. Use `godot --headless -s tests/riverlands.gd` for UI, mechanics and save checks. Use `godot --headless -s tests/river_balance.gd` to compare river and upland food, inspect crater profiles and verify starts across eight worlds. Results in older development reports describe their respective builds.
