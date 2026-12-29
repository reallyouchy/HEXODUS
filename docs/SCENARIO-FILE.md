# The scenario file

One JSON file is one scenario. The game reads it in `src/scenario.gd`, which also holds the tables of goals, conditions and
actions. The maker (`src/tale.gd`, `src/ui/tale.gd`) writes the same file. Every field but the first few can be left out.

- `format` 1, `name`, `about` (one line), `brief` (blank lines part paragraphs), `by`, `won`, `lost`.
- `you`: the id of the people the player leads. `start` {year, month}, `step` months a turn (12 or more shows only years; years
  before the common era are negative). `limit` last turn, `calm` turns in which only the story starts wars (24).
- `map`: `{"type": "terra", "freq": 48, "seed": 1775}` for the Earth, or `{"paint": …}` with a map from the map maker.
  A tile of freq 48 is about 160 km across. `isles` [[latitude, longitude, radius in tiles]] raises islands too small for the map; the built-in worlds add single tiles only (radius 0).
  `sail` true opens the great rivers of the Earth to ships; `omit` [numbers] leaves out natural wonders by their place in `NATURALS`.
  A painted map also holds `wide` (runs of river tiles that carry ships), `shore` (a letter a tile: `c` cliff, `b` beach,
  and from `À` on, 192 and a bit for each side that is a cliff) and `marvels` {natural wonder: tiles}. A coast with no letter is a
  beach. An island that is cliffs all round gets one beach. Maps without `wide` or `marvels` leave those to the game.
- `peoples` {id: people}. `look` is the key of the ruler in rules.gd whose bonuses, troops and emblem they have; several
  peoples can share a look, and each keeps its own name and color. `face` lends another ruler's face. `name`, `ruler`, `color`, `age` (everything of earlier ages is known),
  `tech` (more to know, or `-Name` to take away), `government`, `policies`, `character`, `gold`, `stock`, `capital`, `faith` {name}, `known`
  ("all" or degrees round the capital; left out, the countries, seas and roads its own time had heard of, from `src/charts.gd`), `arrives` {year, month}, `overlord`, `war` [ids], `allies` [ids], `opinion` {id: n}, `pacts` {id: [names]}.
  - `cities`: `name`, `at` [latitude, longitude] or a tile, `pop`, `loyalty`, `land` (border in tiles), `fixed` (the exact tile, not moved by the rules below), `built` (added to what such a town
    usually has; `bare` for only these), `colony`, `anger` and `grievance` (loyalty lost each turn while this people rules), `hearts` {id: percent}.
  - `units`: `unit`, `at` a city's name or a place, `count`, `force` 1 to 4, `xp`, `name`. `claims`: [latitude, longitude, radius].
    `sites` {building or wonder: tile} puts one on a tile of the city's land, `faiths` {id: percent} says whom its people follow, `hp` its health.
  - `units` also take `hp`, and `guard` for troops dug in.
  - `ground`: the land they hold, tile by tile, in place of `land` and `claims`. `sight`: the tiles they have found, in place of `known`.
    Lists of tiles are written in runs: the first tile, how many follow on from it, the next first tile, and so on.
- `works` {name: runs of tiles}: fields, mines, forts, roads and lines on the land. A city with any on its land gets no fields of its own.
- `camps`: [{`clan`, `at`}] places barbarian camps by hand. Without it the clans camp where nobody lives.
- Great people and great pieces: there is one of each, by its name in the game. A great person stands on the map as a unit with `unit`
  "Great person" and `person`. `treasures` [names] on a city puts relics, artifacts and works of art in its halls, and on a people wherever
  they fit. What finds no room waits in store. `deeds` {name: 0 to 2} counts deeds already done for a great person of that age or for a relic.
  `hidden`: [{`name`, `at`, `first`}] hides a piece on a tile, for whoever comes there `first` or else for scholars to dig up.
  `absent` [names]: great people and pieces that never appear in this scenario.
- Events know `great` {person, who} and `treasure` {item, who}, both as something that happens and as something to wait for.
  What an event of the story will bring is kept for it.
- `states` can also have `age` and `tech` as a people has (which soldiers they lend, how well they build and defend), `land` (how wide they roam), `pop` (which also sets how far they can grow), `built`, `bare`, `ground`, `overlord` (an id) and `opinion` {id: n} of each people toward them.
- `states`: city states, `name` as in clans.gd, or `look` for that and any `name`; `at` if it stands elsewhere, `archetype` (a name from src/archetypes.gd) to choose what the name would not. `clans` false for no barbarians.
- `later` true: whoever history brings after the first day (`scenarios/worlds/later.json`) enters in the year they really did, where their ground is still free. A story takes those of its own time.
- `goals`: `id`, `kind`, its fields, and `text`, `optional`, `by` (a date). All that are not optional must be met to win; one that can
  no longer be met loses. `hold` with `until` is judged on that date. `towns` counts
  the settlements you hold. A `peace` that was never broken is met on its date, or once all the rest is done. Rivals leave a wonder that is a goal alone.
- `events`: `id`, `when` [conditions, all must be true], `then` [actions], `again`. An event happens once unless `again` is true.
- `world`: built-in scenarios can name a file in `scenarios/worlds` that is laid under them. Tables merge field by field, a null
  removes, lists replace, and events are added. A shared file never uses it, because the maker writes scenarios whole.

## Where things stand

When a world is raised (`found` in `src/scenario.gd`), towns are set down by weight, the player's seat and the towns of the goals first.
A town stands on its true place or the nearest free ground, on its own landmass, three tiles from strangers, or two where three would
take it far from home. Land goes to the nearest town, and what does not hang together with its town is given up. This holds for scenarios of players too.

## Who leads a sandbox

`coming` lists the rulers of `HOUR` whose year is still ahead. One takes over a people only if it is their own, by its name or a name in `KIN`.
Any other comes to a free place their people truly held (`HOMELANDS`, `SECOND` in `src/earth.gd`), and is left out when there is none. A people led
by a player keeps its ruler. Whoever picks a later ruler looks on, at most 60 turns, and the calendar then goes on as below.
A sandbox keeps the calendar of an ordinary game (`CALENDAR` in `src/simulation.gd`, 480 turns) from its first day, so the later peoples and city states do
appear; a story keeps its own months a turn. `enlist` picks who may come: the nations of the game first, then others, 80 peoples and 70 city states at most.
Games with true-time starts follow the same rule (`true_time`, `crown_due`, `awaken` in `src/simulation.gd`).

All the built-in scenarios but Washington's are written as short notes in `tools/history/*.txt` and turned into files by
`python3 tools/scenarios.py`, whose first lines explain the notes. Change the notes, not the files.

- Every story has a whole world of its own in `scenarios/worlds`. Its notes give the peoples that matter; `use` fills the rest from the blocks
  of `tools/history/01_blocks_*.txt`, each the peoples and free cities of one region in one age. `with`, `without` and `states` correct one world.
- `tools/ground.py` gives every town its tile, on the tile maps in `tools/land` (written by `tools/land.gd`; write them again when the Earth
  of the generator, `isles`, `sail` or `omit` change). `python3 tools/scenarios.py Saladin` also reports what was moved, crowded or left out.
- `tools/history/techs.lst` says when each technology reached each of 23 parts of the world, and `tools/techs.py` which part a people or a free city belongs to and who was ahead of or behind the neighbours.
  From these the script writes the `age` and `tech` of every people and free city. A `tech=` in the notes still adds to it or takes away; the age in the notes only picks the soldiers, and those a people could not have had yet become older ones.
- `tools/history/washington.world.json` holds the peoples of Washington's world as written by hand; the script fills in the rest of that world.
- `tools/history/chronicle.lst` says from when to when each people and free city was a power. Nobody stands in a world outside those years, hunter-gatherers
  and nameless cultures stand in none, and those who come later go into `scenarios/worlds/later.json`. `alone` leaves a story only the peoples it names itself.
- `tools/history/states.lst` says how great each free city was, and `BECAME` in the script what a town is called from which year on.

`tests/scenarios.gd` checks every file and rebuilds Washington with the maker's own tools.
