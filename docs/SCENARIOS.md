# Scenarios: the approved plan

This page holds what was agreed, and all of it is built: the scenario file (`docs/SCENARIO-FILE.md`, `src/scenario.gd`), the screens
(`src/ui/scenarios.gd`), a scenario for each of the 71 leaders, and the maker, which has rebuilt Washington
(`tests/scenarios.gd`). The leaders' notes are in `tools/history`, and `FAST=1` with that test checks them all.

## The idea

Every one of the 71 leaders gets a historic scenario: a real moment on the Earth map with borders, cities, armies, wars and
grudges already in place, in the manner of a grand strategy game. The same tool that makes them is given to players. If a
built-in scenario cannot be rebuilt in the maker, that is a fault of the maker.

## The three parts

1. **Scenario file.** One file holds the map, start date, borders, cities and their loyalty, armies, technology, treaties and
   grudges, who arrives later and on which turn or date, goals and events.
2. **Map and scenario maker**, one tool.
   - Map: paint land, height, biome, rivers and resources on a flat 2D map or on a simplified 3D globe. Both edit one world.
   - Peoples: place civilizations, city states, cities, armies and borders. Custom peoples reuse existing rulers, backgrounds,
     models and music.
   - Goals from a list: capture or hold cities, survive until a date, reach a population, technology or sum of gold, ally with
     or destroy someone, build a wonder.
   - Events as "when, then". When: a date, a city falls, a war starts, a goal is met. Then: declare war, offer peace, start a
     disaster, bring in a people or an army, make a city revolt, give gold, show a message.
3. **A scenario for every leader**, each with its own situation, goals and events. Leaders of similar dates share a world.

Before starting, the player chooses **Story** (goals and events) or **Sandbox** (the same start with nothing scripted).

## Order of work

1. Scenario file, goals and events, with Washington in 1775 as the first one to play.
2. The maker, tested by rebuilding Washington in it.
3. The other 70 leaders, in batches.

## Washington, 1775

He holds Philadelphia with a small Continental army. Boston, New York and Charleston are British, with loyalty near revolt.
Britain has regulars, a fleet and most of its strength overseas. France is friendly and neutral. The Haudenosaunee stand to
the north. The player may fight, stir the colonies, win over France or make peace.

## Assumed until the owner says otherwise

- A scenario can be shared as a single file.
- "Joint" means the map maker and scenario maker are one tool, not two people editing together online.
- Each leader has their own date. The right rulers of the time are named, reusing the look of an existing ruler at first.

## What to watch

- Scale: a tile of the Standard Earth is about 450 km across, so the thirteen colonies cover about five tiles. Huge is about
  240 km. Use Huge or a finer map.
- Already in the game: Earth and homelands, colonies and their tax, loyalty, revolt and secession, city states, alliances and wars.
- Missing: the file format, borders set in advance, starts in a later age, briefings, goals and events.

## Built: the map half of the maker

Title screen, Map Maker. One world on a flat map or a globe, with brushes for land, height, biome, rivers and resources, fill,
undo, saved maps in `user://maps` and Play.

- `src/paint.gd`: the map as plain JSON data (`read`, `write`, `sound`), what each brush does to a tile, and `lay`, which turns a
  map into a world. To start a game on a map, pass `Paint.settings(map)` as the `map` option of `Simulation.setup`. Add `homes`
  to it to choose where each people begins.
- `src/maker.gd`: the two views and the hand. Tools for peoples, cities and borders plug in through `on_tile` (called with the
  tile clicked, in place of painting), `on_draw` (draw more on `marks`, with `spot(point)` for the place on the screen and
  `ring_tile`) and `on_change`.
- `src/ui/maker.gd`: the panels and windows.

Every coast is a beach until it is painted as a cliff, and a copy of the Earth keeps the cliffs it has (`Paint.settle`), great rivers as rivers that carry ships (three tiles at least, down to a sea or a lake,
hills on their way made level), and natural wonders by a click. Any country goes on any ground. `Paint.streams` says which
rivers will carry ships and which would run dry.

On the scenario side, brushes lay borders, what each people has found, and works on the land. `src/tale.gd` keeps them as
`ground`, `sight` and `works` (see SCENARIO-FILE.md) and works out whose land is whose by the same rules as the game. The colours,
the borders and the veil over unknown tiles are drawn by one shader for both views, `DRESS` in `src/maker.gd`.
`tests/drawn.gd` plays a drawn map and checks that everything on it stands as it was drawn.
