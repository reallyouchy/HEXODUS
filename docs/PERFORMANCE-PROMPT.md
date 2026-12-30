# Performance prompt

This is the brief behind version 0.24.0. Hand it to anyone, or to an AI assistant, for the next performance pass.

## The prompt

> Make HEXODUS run faster without changing anything a player can see, hear or decide. This is background work only.
>
> **Never trade away**
> - No lower detail, shorter view distance, fewer trees, simpler leaders, smaller textures or weaker shaders.
> - No change to the rules, the AI's decisions, world generation or saved games.
>
> **Work on, in this order**
> 1. End of turn in late ages: pathfinding, assigning residents, trade lanes, air strikes.
> 2. Terrain: `Planet.sample`, which every tile, building, tree and road asks for its height.
> 3. Cities, infrastructure and roads (`townscape.gd`) when much of the world is developed.
> 4. The map reveal: no single frame may do all the work of a great reveal.
> 5. The frame itself: a globe at rest should do almost nothing.
> 6. Leader selection and leader screens: build only the ruler the player stops at, and draw nothing hidden behind one.
>
> **How**
> - Measure first with `godot --headless -d --profiling`. Fix the largest number, then measure again.
> - Prefer, in order: do not do it, do it once and keep it, do it later in small bites, do the same sums faster.
> - Give every cache one clear moment when it is emptied, and name that moment in a comment.
> - Reject the cheap reason before the costly one. Water and distance come before slope and height.
> - In hot loops use typed locals and native `sort()` on arrays, not `sort_custom` with a lambda.
> - Set a node or shader property only when its value has changed.
> - The web build has one thread. Anything over about 8 ms belongs in slices.
>
> **Prove it**
> - Keep an untouched copy of the project and run both.
> - Simulation: play the same saves for the same turns and compare a hash of the whole state after every turn.
> - Terrain, buildings, plants and roads: compare hashes of the finished vertices and placements.
> - Any difference is a bug in the change, however small.
> - Then run the test scripts, export the web build and open it in a browser.

## What 0.24.0 did

Same machine, same saves, before and after. The machine has no graphics card, so these are processor times. A browser or an older computer is slower in both columns.

| | 0.23.0 | 0.24.0 |
|---|---|---|
| Simulation of one late turn (turn 262 to 266) | 2.0 to 6.2 s | 0.8 to 1.0 s |
| The whole end of turn in play, same age, two turns | 7.0 s, 11.0 s | 1.3 s, 1.1 s |
| Cutting the ground of 175 tiles | 4.8 s | 3.2 s |
| Raising the buildings, farms and roads on them | 4.6 s | 1.5 s |
| Working out their plants | 1.0 s | 0.6 s |
| Late campaign loaded until the view is complete | 21.6 s | 13.6 s |
| Script time a frame while the view turns | 4.8 ms | 2.3 ms |
| Clicking through four rulers until the last stands there | 1.6 s | 1.5 s |

- State hashes agree after every one of 35 turns from four saves. Ground, buildings, plants, roads and close-up ground agree in three regions, and so does everything standing in one settled late view.
- After a great reveal the roads now arrive over several frames, nearest first, instead of in one long freeze. The finished roads are the same.
- Mended on the way: ground that changed while new land was being joined could stop all further land from appearing.
- `stage_view` still spends most of its time preparing shaders and textures on the first visit to a ruler. That is the next place to look, on a computer with a graphics card.
- Not measured: frame rate on real graphics hardware.
- `tests/seams.gd` fails on 0.23.0 and 0.24.0 alike, with the same numbers: one lone island's edge steps by 0.10. It was left alone, because mending it would change the land.

## After 0.62.0: the end of a turn and the moving camera

Same machine and saves, before and after, without a graphics card. "Longest frame" is the longest time the picture stood still.

| | 0.62.0 | Now |
|---|---|---|
| Longest frame while a turn ends, 163 cities, three turns | 2.6, 6.1, 6.8 s | 0.37, 0.42, 0.38 s |
| Longest frame while a turn ends, 117 cities, three turns | 2.9, 2.4, 3.2 s | 0.64, 0.33, 0.40 s |
| Whole end of turn, 163 cities, three turns | 17.0, 22.2, 19.8 s | 16.9, 15.5, 10.0 s |
| Longest frame while towns catch up afterwards | 0.51 to 0.67 s | 0.22 to 0.37 s |
| Mean frame while towns catch up afterwards | 151 to 201 ms | 15 to 76 ms |
| Time until every town has caught up | 12 to 18 s | 13 to 39 s |
| Camera moving, 163 cities: longest frame at three heights | 114, 93, 86 ms | 54, 32, 29 ms |
| Camera moving, 163 cities: slowest one frame in a hundred | 46, 79, 78 ms | 42, 27, 27 ms |
| Camera moving, 163 cities: mean frame | 25.0, 16.5, 15.2 ms | 22.8, 12.5, 12.1 ms |

Old and new ran side by side under the same load, four copies at once for the turns and two for the camera, so read the comparison and not the seconds. The last mending of the order in which ground is cut came after these runs and left the times within a tenth of a second. State, buildings, ground, roads, tile heights and town centres agree with 0.62.0 after each of three turns on both saves.

- **Towns** (`townscape.gd`, `refresh` and `furnish`): the work is cut into bites of 6 to 30 ms, by the length of the last frame. `await rest()` marks a place where it may stop. The old town stays until the new one and its ground are finished, then both change in the same frame. A second change while work is under way sets `again`. In tests and without streaming everything still runs in one go.
- **Ground under towns** (`globe.gd`, `reground_soon` and `relay_step`): cut a few milliseconds a frame and put in place together, in the same order as before, because the first tile cut decides the points that both sides of an edge share.
- **Cloud bank at the edge of the known world**: the heads over each tile are kept (`tile_heads`, `bank_rim`). Turning the globe only chooses among them. `paint` and `build_world` empty them.
- **Sky domes** (`terraform.gd`, `standing`): one walk over the world instead of one for each people.
- **The round of the peoples** (`society.gd`, `pause`): it may stop between two cities. The figures kept for the round are put aside meanwhile, so nothing drawn in between can change them.
- **The view after a turn** (`rebuild_spread`): fog, borders, scars, animals and towns take a frame each. The buttons are covered meanwhile, as before.
- **City names** (`atlas.gd`, `book`): hunger and the turns left are kept for a fifth of a second and thrown away at every `rebuild` in `main.gd`.
- All towns together take longer to catch up after a turn, because they no longer hold up the picture.
- With turns ended while towns are still being built, rules and roads agree as well. Small details of a few buildings and the last decimals of a few tiles then depend on how the work was split into frames, as they did in 0.62.0.
- Pictures of old and new, drawn in software, show the same land, towns, borders and clouds. The web build exports and opens on the title without errors.
- Left over: the panel of an open city (`city_production`, about 0.1 s each time it is built), and `survey_lanes` with `quick_tree` (about 0.15 s, once when the roads change).
