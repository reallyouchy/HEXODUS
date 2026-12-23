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
