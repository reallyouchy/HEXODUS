# HEXODUS development status

Tracks Master Development Pass II. **Implemented** works in play. **Partial** works but lacks scope from the brief. **Tested** has automated or rendered checks. **Open** is not started.

## Priority 1 — Foundations

| Feature | State | Notes |
| --- | --- | --- |
| Repository audit | Implemented | Godot 4.7.2 headless and Xvfb renders run in CI-like scripts. |
| Continuous terrain mesh | Implemented, tested | `globe.gd` subdivides every cell wedge; heights come from `planet.sample`, a pure function of position, so cells share seamless edges. Flat shading uses screen derivatives for low-poly facets. |
| Optional hex outline and borders | Implemented | Drawn in the terrain shader from per-cell data textures. Grid fades with distance. |
| Tectonic world generation | Implemented, tested | Plates grow from seeds; convergent, divergent and subduction boundaries raise ranges, arcs, trenches, rifts and ridges. Hotspots, thermal erosion, sea level by land share. |
| Climate | Implemented | Latitude, altitude lapse, wind bands with rain shadows, coastal currents, seasonal amplitude, soil fertility. |
| Drainage | Implemented | Priority-flood fill, lakes in deep basins, flow accumulation, rivers with tributaries, deltas, valleys. |
| Water | Implemented | Depth-colored transparent sea with waves, foam, freezing seas and fresnel. Lakes at their own level. River ribbons with flow. |
| Fog of war as clouds | Implemented | Cloud deck reads exploration from a data texture; explored land out of sight is desaturated. |
| Night settlement lights | Implemented | Settlements glow at night by size, with firelit flicker that spreads into surrounding territory as towns grow. Peoples with Electricity light their land further out, along improved cells, in a steadier, whiter light. |
| Interstellar politics | Implemented, tested | `src/interstellar.gd` and `galaxy.gd`: six star-faring polities (Vellan Concord, Thraxi Hegemony, Oru Collective, Sable Choir, Kethri Drift, Ilith Remnant), each with a home star, a sphere of systems and a temperament. Surveys or colonies inside a sphere make first contact. Proposals (greetings, star charts, trade compact, non-aggression, union charter) wait for a reply delayed by light-lag relays, halved with Wormhole Physics. Colonies in a sphere without non-aggression cause friction. Autonomous colonies without a charter may declare independence and become polities; a charter costs 20 gold. A union charter counts as two alliances toward the diplomatic victory. Contacts panel in the galaxy view. |
| Cosmic web | Implemented, tested | `src/cosmos.gd` and `src/webmap.gd`: about 190 galaxies on filaments between 16 clusters, with voids between, drawn as a navigable 3D map. Cosmic Cartography names every galaxy; Wormhole Physics sends wormhole expeditions (12 aluminium, travel time by distance) that chart a galaxy for +3 scholarship each. Opened from the galaxy view. |
| Remaking land | Implemented, tested | `src/terraform.gd`. Whole worlds are remade by an orbital station that carries the right work (atmosphere plant, orbital mirrors, comet harbor, seed vault, mantle engine), the home world included. One region is remade by its city: a sky dome on one tile gives control of everything within 3 tiles (`REACH`). Settlements in the way of a global change have a chance of being lost (`far_risk`, `home_risk`), cut to a quarter under a dome (`SHELTER`); `src/ui/reshape.gd` shows each risk first. `src/skydome.gd` draws the air. `tests/terraform.gd` checks the rules, `tests/terraform_shots.gd` takes pictures. |
| Off-world settlement | Implemented, tested | Worlds with an outpost or colony can be settled on their own surface maps: click a cell and raise a habitat (2 aluminium; outposts hold 2, colonies 6). Each habitat adds production and scholarship, colonies also food, all credited to the capital. With Terraforming a colony begins terraforming (8 aluminium): over three stages its lowlands turn to tundra, grassland and forest, visible on the surface, and the world grows food. |
| Music and sound | Implemented | `tools/music.py` (numpy + ffmpeg) synthesizes original audio: seven seamlessly looping age themes (stone, bronze, medieval, renaissance, industrial, modern, space), ten leader motifs in each civilization's mode, and effects for earthquakes, thunder, the congress gavel, cinematic stings and first contact. The score follows the player's age, switches to the space theme in the solar, galaxy and cosmic views, and plays the leader's motif during an audience, with crossfades. |
| Cinematics | Implemented | Short skippable sequences with letterbox bars, a slow sweep around the planet and a title card: a new age (with a line for each of the fifteen ages) and first contact with a star-faring polity. Leader audiences have their own camera work. |
| Online multiplayer | Implemented, tested | `src/netplay.gd`: host-authoritative turn-based play over WebSockets (port 47800). In setup a seat can be Human (this device), Online (another computer) or AI. The host opens a lobby showing its addresses; players join from the title screen (Join online game). On an online seat's turn the host sends the compressed game state; that player plays on their copy and sends it back; the host finishes the turn and shares the result. Desktop builds host; any build, web included, joins. Hotseat and online seats can mix. A host can take over a seat whose player left. `tests/net.sh` runs a host and a client over localhost. A player who drops can rejoin and takes back the empty online seat. Chat between players (Chat button, and on the waiting screen). Hosting games announce themselves on the local network, and the join screen lists them; web builds join by address. Not yet: internet lobby server. |
| Earth map with true starts | Implemented, tested | New-game Map tab: World = Generated or Earth. The Earth is baked offline by `tools/earth.py` into `art/earth.png` and `art/earth_climate.png`: coastlines and lakes from a GSHHS-derived 2.5' mask (the Caspian, Great Lakes, Victoria and Baikal are water), relief and ocean depth read back from the NOAA ETOPO1 colour relief, Koppen-Geiger climate zones (Beck et al. 2018) and forest cover from NASA Blue Marble. Biomes, wetness and mountains follow those zones and that relief (Sahara desert, Amazon and Congo jungle, Siberian taiga, prairie grassland, Tibetan and Andean highlands, Greenland and Antarctic ice). Hand fixes keep what the cell grid would lose: 24 named lakes, 15 sea passages (Gibraltar, Bosporus, Bab-el-Mandeb and the Red Sea, Hormuz, Malacca, the Channel, the Danish straits, Bering, Taiwan, Korea, Torres, Bass, the Gulf of California, the Adriatic, Hudson Strait), 7 land bridges (Sinai, Central America and Panama, the Malay peninsula, Baja, Italy, Jutland, Korea) and 39 islands (Sri Lanka, Taiwan, the Caribbean, Mediterranean islands, Iceland, Madagascar, Tasmania, New Zealand, Hawaii, Pacific islands and others). 32 great rivers (Nile, Amazon, Congo, Niger, Mississippi, Missouri, Yangtze, Yellow, Mekong, Ganges, Indus, Brahmaputra, Tigris, Euphrates, Danube, Volga, Rhine, Ob, Yenisei, Lena, Amur, Mackenzie, Yukon, St Lawrence, Parana, Orinoco, Zambezi, Murray, Columbia, Colorado, Rio Grande and others) follow their real courses. `tests/earth_check.gd` checks these at both map sizes. True starts (on by default) place each people in its homeland: Egypt on the Nile, Macedon at Pella, Mali at Niani, Scythia on the Pontic steppe, the Inca at Cusco, the Tang at Chang'an, Hawaii on the Big Island, the Norse at Trondheim, with the free peoples in Germania, the Levant and Mongolia. Works at standard and large sizes. |
| Society and environment | Implemented, tested | `src/society.gd`: every settlement has jobs (worked land and staffed buildings), unemployment, wealth, a living standard, birth and death rates, and crime (idle, crowded, poor places; courthouses and Law reduce it, crime skims gold). Residents migrate from the worst to the best living standard among connected settlements, carrying their culture across borders. Where the people do not share their rulers' culture, settlements revolt or secede to the people whose culture they share. Factories, foundries and refineries pollute; pollution hurts health and warms the planet; warming melts ice and makes droughts, storms and fires more frequent; fusion, Climate Science, recycling centers and the climate pact cut emissions. Copper, tin, iron, coal, oil, gold and uranium deposits run out as they are worked. New buildings: school, university, courthouse, hospital, recycling center. City panel shows education, living standard, crime, jobs and pollution; the economy window shows warming. |
| AI expansion and pacing | Tuned, tested | AI peoples now found settlements up to 2 plus one per two ages (to 8), choosing sites by food, rivers, coast and deposits, and build schools, markets, courthouses, hospitals and universities. AI launches probes, colonies and a wormhole expedition. Discovery work grows with age and empire size has diminishing returns. The exodus needs two star colonies and one charted galaxy. Religious and cultural victories need a developed world (12+ settlements; religion needs all four peoples and the Early Middle Age). Three AI test campaigns ended between turns 80 and 120. |
| Discovery knowledge tree | Implemented, tested | `knowledge.gd`: 165 discoveries in 25 branches across all 15 ages. No science pool: each discovery within reach advances from its branch's practical activity (hunting, gathering, farming, building, voyages, trade, battles, mines, factories, projects) multiplied by skilled people and institutions. Conditions use materials, terrain, practice counts, settlements, buildings, routes and projects, with alternative ways. Contact through routes or alliances teaches discoveries and waives material conditions. Unmet conditions can be forced as the focus at a third of the pace, so geography never locks progress. |
| Age advancement | Implemented | An age opens with the first discovery learned from it, in every age up to the last. |
| Tree window | Implemented | Branch lanes by age, prerequisite curves with the selection highlighted, pan by drag, zoom by wheel or buttons, search, a detail panel with every requirement and why it is unmet, and focus selection. |
| Lasting discovery effects | Implemented | New discoveries add food, production, gold, culture, scholarship, power or movement. 18 more units span the ages (scout, chariot, horsemen, knights, trebuchet, cannon, galleon, ironclad, riflemen, artillery, infantry, destroyer, jet fighter, submarine, mech infantry, drone swarm, warp frigate, battle station) and 12 more buildings (granary, harbor, observatory, amphitheater, bank, laboratory, stock exchange, broadcast tower, airport, research lab, arcology, quantum lab), each opened by a discovery. The AI trains its strongest land unit, keeps siege to about a third of its army, retires units that are badly outdated in peacetime and builds the new buildings. |
| Material resource progression | Implemented, tested | Coal, oil and clay generate on the map and gate discoveries. |

## Priority 2 — Civilization simulation

| Feature | State | Notes |
| --- | --- | --- |
| Production chains | Implemented, tested | `industry.gd`: workshops (tools, bronze), foundries (steel, with charcoal fallback), refineries (fuel), factories (machinery, need coal or fuel for full output), electronics plants and spaceports (stone into aluminium). Facility throughput scales with residents; output stops at a stock target. Units and launches consume goods. Missing materials are imported at market prices once a people trades. Economy window shows stocks, output, shortages and imports. |
| Health and occupations | Implemented | Health falls with crowding, rises with water and medicine, slows growth and can bring sickness. Residents show as farmers, laborers and specialists. |
| Traditions from history | Implemented | Each age offers the two tradition families the people's own record supports: agrarian, scholarly, maritime, pastoral, martial, mercantile, artisan or devotional, scored from farming, study, voyages and coasts, hunting, battles, routes, builds and faith. Each family has its own name for every age and its own lasting effect. |
| Cultural identity | Implemented | Culture spreads by proximity, routes, migration and output; settlements show a leading or blended culture. Blended settlements gain +2 culture and +2 scholarship, a foreign majority costs 2 production, and loyalty falls where another people's culture holds two thirds of a settlement and outshines its rulers nearby, until it joins them peacefully. Courthouses and garrisons slow the drift. |
| Unrest | Implemented | Unhappy cities strike, resist and can break away. Hasty reform brings disorder. |
| Missionaries | Implemented | After Mysticism, a people with a faith trains missionaries who spend themselves to convert a settlement. AI sends them toward the nearest unconverted settlements. |
| Diplomatic memory and AI judgment | Implemented | AI peoples now weigh routes, maps, alliances and peace by relations, temperament, common enemies, relative might and grievances. War declarations leave grievances with the victim and its allies that fade slowly; refusals explain themselves. AI seeks peace after long wars it is not winning. Audiences show grievance. |
| Unit panel on the right | Implemented | Settlements stay on the left. |
| Opening gameplay | Implemented | Major starts sit farther apart. Every people starts with a hunting band and a scout (the AI's scout roams toward unexplored land). A next-step guide follows the opening from Fire through the first camp, production, a tradition, farming, a second and third settlement and a government, then steps aside. |

## Priority 3 — Space

| Feature | State | Notes |
| --- | --- | --- |
| Star system map | Implemented | `system.gd` generates the home system from the world seed: star, four rocky worlds, an asteroid belt, two gas giants with moons, two ice giants, a dwarf and a comet on an eccentric orbit. `orrery.gd` draws it in 3D on a square-root distance scale with orbits, rings, a comet tail and moving bodies; drag to turn, wheel to zoom, click to select. Opens from the Space window after Orbital Flight. |
| Missions | Implemented | Probes, orbital stations, outposts, mining stations, helium-3 harvesters and colonies cost aluminium. Transfer times follow orbital distance and launch windows follow planetary alignment. Mining and harvesting feed iron, copper, fuel and uranium into the economy; stations, outposts and colonies add scholarship, food and production. AI launches stations and mining. |
| Galaxy map | Implemented | `galaxy.gd` spins 150 star systems along four arms around a central black hole, with stellar classes, binaries, nebulae, neutron stars, clusters and habitable worlds. `starmap.gd` draws it in 3D with a star haze and voyage lanes. Opens from the star system map after Warp Theory or Generation Ships. |
| Interstellar voyages | Implemented | Warp probes survey systems; generation ships and warp colonies found colonies. Travel time follows distance and drive; messages lag by distance. Colonies add scholarship and production, and after enough time and distance they become autonomous and give less. |
| Other planet surfaces | Implemented | Surveyed rocky worlds and moons open as their own continuous globes: a rust world with polar ice and craters, grey cratered moons, a hot sulfur world under thick cloud and icy moons. Generated from the body's name with the same plate code; airless worlds have no seas or haze. View-only for now. |

## Priority 4 — Content and presentation

| Feature | State | Notes |
| --- | --- | --- |
| Six victory paths | Implemented, tested | Domination (half of the rival capitals), cultural (cultural majority and tourism), religious (faith majority across peoples), economic (share of world wealth, reserves and routes), scientific (the launch sequence ending in Exodus) and diplomatic (five alliances). Progress for every path shows in the Chronicle. After victory, Keep playing continues as a sandbox. |

| New-game setup | Implemented, tested | Players tab: leader and human or AI for each of four seats (hotseat for several humans). Map tab: land share (archipelago to pangaea), climate, rainfall, tectonic plates, typed or rerolled seed, reveal map. Game tab: difficulty (AI output 80–150%), pace, turn limit or none, and each victory path on or off. Options are saved with the campaign. World size: standard (2,562 cells) or large (10,242 cells); models and decorations scale with the cells. |

| Ideas merged from alpha 0.2.0 | Implemented | Victory paths must hold for three turns in a row (the Chronicle shows how long each has held). Run trial in the knowledge tree spends gold and a material (wood, then stone, tools and electronics by age) to push a discovery a fifth of the way, once a turn or twice on a faster pace. Not taken: the 642-cell compact world (kept Standard and Large at Michael's request), and alpha 0.2.0's single-trial knowledge model, exhibitions and space freighters, which overlap systems this branch already has. |
| Faceted relief terrain | Implemented | The planet surface now uses the relief builder and terrain shader from the completed alpha 0.2.0 build (`src/relief.gd`, `art/relief.gdshader`): low-poly cells with shared rims, corners and edge midpoints, exaggerated mountain ranges with snow by heat and height, river channels cut along cell edges, coastlines clipped at sea level with beaches and foam, lava on volcanoes and one mesh for land, sea floor and lakes. It runs over our generated worlds and the real-data Earth at both world sizes (relief is flattened by about a quarter on Large), with our lenses, territory tint, frontier lines, unexplored greying, night lights, weather and cloud cover kept. |
| Unit and wonder art | Implemented | `tools/units.py` (Blender, bpy) builds 22 more low-poly models into `art/units.glb`, merged into the kit at run time: chariot, horseman, knight, cannon, galleon, ironclad, rifleman, infantry, destroyer, jet, submarine, mech, drone swarm, warp ship and battle station, plus Hanging Gardens, Colossus, Great Lighthouse, Machu Picchu terraces, Hagia Sophia dome, Forbidden City palace, Eiffel Tower and Apollo launch pad. |
| Wonders | Implemented | 67 models from `tools/monuments.py` and `tools/monuments_more.py` (Blender, bpy) in `art/wonders.glb`. `src/presence.gd` holds the birds, mist, blossom, lights and sounds of each. `src/estates.gd` holds the landform, water, planting, village, animals and real size of each; `src/raising.gd` the building scene; `src/boons.gd` the bonuses; `src/works.gd` the sites (`SITES`, and `HEART` for those in the city). `tests/estates.gd` photographs them |
| Barbarians, roads, galaxy | Implemented | `src/hordes.gd` runs camps and bands inside the list of beasts. `src/highways.gd` plans and prices roads. `tools/galaxy.py` bakes the plan of the galaxy, which `art/galaxy.gdshader` gives depth |
| Great people | Implemented | 29 great people from Hatshepsut and Zoroaster to Katherine Johnson and Valentina Tereshkova, earned by being first to a discovery, building, culture level, battle record, settlement count, trade network or space project. Nine kinds: merchant, prophet, scientist, artist, general, engineer, admiral, statesman (+legitimacy and relations), explorer (charts the lands around every settlement) and astronaut (aluminium). Every major people hears who joined whom. |
| Trade lanes | Implemented | Routes with other peoples become lanes between real settlements (two per partner after Railways), worth more with distance, partner size, goods you lack, markets and harbors, and by sea with Sailing. Domestic lanes (from Trade, Engineering, Railways and markets) send food and production to smaller settlements. Enemy troops on a lane cut it. Caravans and ships travel the lanes on the globe; the Economy window lists every lane. |
| World wonders | Implemented | Twenty-three wonders, one per world, including Chichen Itza, the Potala Palace and Neuschwanstein: Pyramids, Great Wall, Colosseum, Hanging Gardens, Great Library, Colossus, Great Lighthouse, Machu Picchu, Hagia Sophia, Forbidden City, Eiffel Tower and the Apollo Program. Every major people hears when one is finished; a city racing for a wonder that is finished elsewhere keeps its work for the next project. AI capitals compete for them. |
| Reshaped ground | Implemented | `src/earthworks.gd` writes quarries (benched pits with a spiral haul road), open-cut mines, hillside terraces and flooded paddies into the terrain height field, along with the ground of six wonders: Petra's cliff, Machu Picchu's saddle and peaks, the canyon and lake of Hoover Dam, the Acropolis and the crags under the Potala Palace and Neuschwanstein. `Planet.carve` holds each tile's shape; `Townscape.carving` decides it; `Globe.refine` draws those tiles with a dense mesh pinned to the rim, at every quality setting. Shapes always fade out at the tile rim. `facies.w` marks worked ground for the shader. Models carry masonry only. |
| Civilization roster | Implemented | Twelve civilizations. Added in Pass II polish: Persia (Cyrus; +2 gold and +1 culture per settlement, Immortals, pairidaeza), Japan (now led by Oda Nobunaga), Aztec (Moctezuma; food beside lakes and wetlands, +2 power, eagle warriors, chinampas) and Kush (Amanirenas; production from iron, copper, gold and stone, Ta-Seti archers, iron forge), each with a rigged court figure, its own theme, greeting, temperament and Earth homeland. Earlier: eight civilizations: Egypt, Macedon, Mali and Scythia, plus Inca (Pachacuti; food from hills and mountains, Warak'aq slingers, terrace farms), Tang (Wu Zetian; river and population scholarship, crossbowmen, imperial academy), Hawaii (Kamehameha; sea movement and coastal food, wa'a, heiau) and Norse (Harald Hardrada; sea power and coastal gold, longships, mead hall). Each has its own diplomacy greeting and AI temperament. The four new leaders have their own low-poly figures with jointed head and arms, made in Blender (`tools/leaders.py`, run with the bpy module: `python3.11 tools/leaders.py`) and exported to `art/leaders.glb`, plus their own audience scenes. |
| Second roster | Implemented | Thirty-five more rulers, 53 civilizations in all. Their bonuses are in `src/gifts_data.gd`. Their figures come from `tools/rulers.py`, their hand-built sets from `tools/stages.py` (`art/stages/<Key>.glb`), and `src/stages.gd` gives each a sky, light, weather, floor, entrance, camera move and lines. New units and structures borrow existing map models for now. |
| Leader audiences | Implemented, tested | Full-screen cinematic audience: letterbox bars, camera push-in from a wide shot, close-up while the leader answers, lower-third name, quote, relations and choices. All ten leaders (eight civs plus the two free-people envoys) are rigged caricature figures built in Blender by `tools/court.py` (`python3.11 tools/court.py [Key]` → `art/court/<Key>.glb`): metaball bodies with bold masculine or feminine proportions, a skeleton with eye, brow and jaw bones, and five actions each in a personal style (Idle, Greet, Talk, Angry, Pleased). Replies play Talk, then Angry on refusals or war and Pleased on success. Previews: `tests/court.gd`, `tests/audience.gd`. |
| Natural disasters | Implemented, tested | `src/disasters.gd`: hazards come from worldgen. Earthquakes near plate boundaries (fault distance stored per tile), eruptions at volcanoes, floods on every river, hurricanes on warm wet coasts, tsunamis on coasts near faults, droughts in deserts and savannah, wildfires in dry forest and grassland, blizzards in cold lands. Seasons shift the odds. Each round every settlement rolls against the worst hazard around it; damage includes residents, walls, buildings, improvements, stores and nearby units, while ash and silt enrich the soil. Discoveries soften each kind (Engineering, Irrigation, Telegraph and others). New-game option Off, Normal or Frequent; Hazards map lens with a legend of exposed settlements; bursts on the globe and a notice when one strikes your land. |
| Espionage | Implemented, tested | `src/statecraft.gd`: one agent each from Writing, Printing, Telegraph, Radio and Computing. Missions: gather intelligence (reveals settlements, reports stores and discoveries), steal knowledge (half the work of a discovery the target knows), sabotage, incite unrest (legitimacy), counter-intelligence. Odds rise with era and fall with the target's guards; caught agents cost relations and leave a grievance. AI peoples guard themselves and spy on leaders or enemies. Intelligence window from Diplomacy. |
| Religious schisms and reformation | Implemented, tested | A people without its own faith whose settlements mostly follow a foreign faith breaks away into a Reformed church when relations sour. Any founder can reform its faith in the Religion window: a new tenet replaces the oldest, costing legitimacy, once every 25 turns. |
| International organizations | Implemented, tested | `src/statecraft.gd`: an assembly founded once anyone has Writing grows with the most advanced people through eight tiers: regional council, international congress, world council, planetary organization, interplanetary council, stellar organization, galactic organization, intergalactic institution. Sessions come faster at higher tiers. Fourteen resolutions unlock by tier: trade standards, heritage accord, freedom of faith, scholars' exchange, arms limitation, embargo on the strongest people, world's fair, collective security (enforced: unprovoked war costs legitimacy and angers members), climate pact, planetary defense, orbital commons, colonial rights, galactic commons, cosmic heritage. Votes weigh population share, allies, treaties and legitimacy; AI votes by interest and temperament. |
| Treaties and coercion | Implemented, tested | Embassies (Writing, 5 gold) open the way to open borders, research pacts (Scholarship; each side advances discoveries the other knows), non-aggression pacts (breaking one costs legitimacy and trust), defensive pacts (an attack on one draws the other in) and migration accords. Without open borders, a people's armies cannot cross another's land once that people has Writing. Coercion: sanctions (Trade), ultimatums for tribute when far stronger, peace with reparations when winning, and vassalage over a beaten people (tribute each turn, joins its overlord's wars). AI peoples propose and weigh these by temperament, strength and memory, and offer them to human players. Shown in the audience screen and the diplomacy list. |
| Combat depth | Implemented, tested | Every attack weighs terrain (hills +25% and forest, jungle or taiga +20% defense; wetland -10% attack), river crossings (-20%), high ground (+10%) or attacking uphill (-10%), weather (storms, snow and cyclones cut ranged and air attacks by 30% and others by 10%), fortification (+30% defense until the unit moves; AI garrisons fortify), city walls, morale (rises with victories and supply, falls with losses nearby and lack of supply; scales strength from 80% to 120%), flanking (+8% per friendly unit beside the target, up to three) and combined arms (+15% with two kinds of unit). Retaliation uses the same modifiers. The battle notice lists the main modifiers. Nuclear strikes leave fallout: pollution, wrecked improvements, extra warming and a lasting grievance with every people. |
| Map lenses | Implemented | Eleven lenses on the globe and minimap: terrain, borders, climate, resources, hazards, population, culture (leading culture per settlement), religion (leading faith), trade (partners and sanctions), diplomacy (war, allies, vassals, treaty partners) and environment (pollution and nearly exhausted deposits), each with a legend. |
| Encyclopedia | Implemented | Replaces the field guide: searchable entries in six categories generated from game data (guide topics, all discoveries with age, branch and effect, units, buildings, peoples, and world entries for disasters, resolutions, interstellar proposals and agent missions). |
| Settings and accessibility | Implemented | Separate music, effects and ambience volume; sound, day and night, weather and first-turns guide toggles; Reduce motion (skips cinematics and steadies the audience camera). Settings persist between sessions. |
| Save slots | Implemented | Autosave plus three slots with civilization, turn and time, from the title screen (Load) and the game menu. |
| Weather fronts | Implemented, tested | `src/weather.gd`: up to 16 fronts (rain, storm, snow, cyclone) spawn from climate and season and move with the wind belts: trade winds west, westerlies east, polar easterlies west; cyclones form over warm summer oceans, curve poleward and die over land or cold water. Storms and snow cost units a move; cyclones also damage ships. Drawn in the cloud shader as banded decks, dark storm cores with lightning and spiral cyclones; tile info names the weather; follows the Weather setting; saved with the campaign. |

Other Priority 4 items

Open unless listed above.

## Checks

- `tests/test.sh` — world invariants, systems, campaign and smoke playthrough.
- `tests/terrain.gd` — revealed-map renders for two seeds (run under Xvfb).
- `tests/capture.gd` — title and opening turn through the real controller.

## v0.8.0 interface and game-flow pass
- End Turn button walks through pending actions (production, government, tradition, discovery, idle units); Shift+Enter ends the turn at once; Skip button for units.
- Victory cup replaces the Chronicle; minimap expand (M) and options; smooth pan.
- Resources show only after their revealing discovery (`REVEAL` in simulation.gd).
- Fog of war: white cloud blanket that follows the land, with walls down to explored ground.
- Territory: 7 hexes at founding, then one tile at a time from culture (`grow_border`).
- Pathfinding (`find_path`, `follow`, `march`) with drawn routes and turn numbers.
- City panel: Production queue (grouped, scrollable) and Population tabs.
- Natural wonders (`Planet.NATURALS`, real ones on the Earth map) and the aurora curtain.
- Great people spawn as units and act from home territory.
- Scenes for wonders (orbit, day-night sweep), natural wonders, disasters (shake/tint) and great people.
- Victory/defeat cinematics; end menu with standings, resident chart and replay (`history`).
- Title screen shows the galaxy. Debug panel: ~ or F12. No menu lists it.

## 0.32

- `src/opening.gd` flies the camera through the galaxy of the title screen: `birth` opens the game and `fly` begins a campaign. `art/bang.gdshader` and `art/voyage.gdshader` are laid over it, and `tools/bang.py` makes both sounds.
- `src/charts.gd` says which lands and routes each leader of a scenario knows. `OUT=folder godot --headless --script tests/v54_charts.gd` draws them all on one sheet.
- `tests/test.sh` runs its tests side by side (`JOBS=4` for four at once), or only those named after it.
- `src/ui/encyclopedia.gd` builds the Encyclopedia from the rules themselves; `src/lore.gd` has the history lines, and `art/atlas/` the pictures of land and natural wonders, photographed with `tests/wonders_shots.gd`.
- The rulers' halls are packed apart from the game by `tools/halls.gd` and fetched by `src/depot.gd` when a ruler is met, which keeps a web build under itch.io's limits. See `docs/ITCH.md`.
- `tools/wildsong.py` makes the rain forest, floodplain and sea cliff sounds.

## 0.17

- `src/loyalty.gd` holds loyalty, rebels and free cities; `src/projects.gd` the projects; `src/realms.gd` the rules of the three space ages and `src/ui/realms.gd` their panels.
- `src/spacescape.gd` is the base of the three space maps: `orrery.gd` (planets), `starmap.gd` (the galaxy) and `webmap.gd` (the cosmic web). Each sets its own camera environment. World textures come from `tools/worlds.py`.
- Path, sight and border caches in `simulation.gd` are cleared by `reset_routes()` and `redraw_borders()`. Call the first after land, roads or towns change and the second after only territory does.
- `src/parley.gd` weighs, counters and seals bargains; `src/ui/table.gd` is the table. A deal is `{give, take, pacts}` as its proposer sees it.
- `src/money.gd` holds currencies, exchange rates and how they spread (`city.coin`, `player.coin`); `src/ui/mint.gd` is its window.
- City stores live in `city.stock`; `player.stock` is the sum of them, kept by `tally()`. Use `gain`, `spend` and, in tests, `stash`.
- `src/ui/stores.gd` draws a city's stores and `src/ui/museum.gd` the museum halls.
- `src/trade.gd` moves merchants a turn at a time; `src/treasures.gd` holds great works, relics and artifacts. The list itself is `src/collection.gd`. Every one has its own handmade piece and shares nothing but its stand:
  - `tools/sculpt/` models relics, artifacts and fossils in code (`kit.py` has the clay, `make.py [names]` writes `art/works/models/*.glb`; needs numpy, scipy, scikit-image, pillow and fast-simplification).
  - `tools/paint.py <studies> [names]` paints the paintings stroke by stroke at the proportions of the originals. The studies are not in the repository. `tools/pages.py` sets the writings and scores, `tools/songs.py` and `tools/treasures.py music` play the tunes.
  - `src/pedestal.gd` puts a piece on its altar, plinth or column. `gallery()` in `src/main.gd` shows it and lets the player turn it. `tools/pedestals.gd` renders the icons after a model changes.
- `src/strike.gd` has the rules for aircraft, missiles and nuclear arms, and `src/sortie.gd` flies them and any other arcing shot. `Simulation.bombard` is a city's own fire.
- `tools/uniques.py` writes `art/uniquetroops.glb` and `art/uniques.glb`. `Townscape.STATURE` keeps wonders in scale with each other.
- `Works.SITES` lists what each wonder asks of its land.
- `ui.gd` sets the one panel style: teal, gold rim, gold main button. Use its constants instead of new colors.
- `art/icons/res` has one coin picture per resource, drawn by `Atlas.coin`.
- `tests/cities.gd` and `tests/arsenal.gd` cover the new rules.

## 0.12

- `docs/NEXT.md` says what comes next.
- `src/clans.gd` holds city states and barbarian clans; `LANDS` is the ground each looks for, scored after the peoples have chosen. Owners below `players.size()` are peoples; ids from there on are `posts`.
- `Planet.geodesic` builds a sphere at any frequency (`map.freq`). `depth` still gives the two older sizes.
- `Planet.shoreline` shapes every sea coast from the blended share of sea, so waterlines and cliffs ignore cell borders.
- `HIGH` and `DEEP` in planet.gd pin the elevation range on generated maps.
- `tests/vista.gd` photographs a chosen kind of country (see the header for its environment variables).
- Leader faces and some clothing use MakeHuman data released as CC0 by Data Collection AB, Joel Palmius and Jonas Hauquier, with CC0 pieces by Margaret Toigo, Elvaerwyn, culturalibre, RehmanPolanski, aethelraed, mindfront and wdg.
- This source continues from the 0.11.3 web build, recovered from the compiled package, so some earlier comments are missing.

## 0.13.1

- `globe.gd` cuts ground per tile (`tile_begin`, `tile_step`, `tile_done`) and joins tiles into regions (`join_region`). With `streaming` on, as `main.gd` sets it, only the nearest 150 known tiles are cut while loading; `stream_land` cuts the rest a few milliseconds a frame, nearest first. `shown` holds the tiles whose ground is ready, and `laid(i)` is what fog, scenery and weather ask before showing anything. With `streaming` off, as in the tests, `rebuild` cuts everything known at once.
- Neighbours share rim samples (`rim_cache`) and rim slopes (`rim_acc`), so tiles cut at different times still meet without a crack. After a large reveal tiles are first cut roughly (`rough_tiles`) and redone near the camera when there is time.
- `townscape.refresh` furnishes a few tiles a frame while streaming and goes on from `cursor`.
- `art/lattice.png` (made by `tools/lattice.py`) is a 64 x 64 x 64 block of random values, imported as a 3D texture and shared by every ground, water, river, road and building shader as the global uniform `lattice`.
- Weather clouds, fronts and twisters appear only over country that has been seen.
- `planet.gd`: `shoreline` shapes cliffs from smooth waves, and `seaside` lowers and rounds mountains that stand in the sea.

## 0.13

- `src/earthworks.gd` reshapes ground for quarries, mines, terraces, paddies and the carved wonders.
- `src/clouds.gd` and `art/clouds.gdshader` build the sky from eleven kinds of cloud, each at its own height and chosen from the climate, relief and weather below. Whatever stands between the camera and the land it looks at thins out. The painted cloud overlay is gone.
- `src/pace.gd` lets world generation and terrain building pause between bites. `main.gd` turns it on while the leader loading screen is up; everything else runs straight through as before.
- Woods, buildings and herds are kept per tile as ready-made instance buffers (`woods_of`, `packed`, `herd_pack`) and copied into pooled multimeshes. Woods refill over several frames and are split by direction so that the camera frustum can skip them.
- `planet.gd`, shape of water: `shore_line` gives the one waterline between land and sea and `shoreline` its beach or cliff; a floor behind it keeps the sea out of low ground. `settle_lakes` gives connected lakes one level a little under their banks and `lake_field` draws their shores well inside the tiles. `settle_beds` lays river floors that fall all the way; only the Grand Canyon is cut deep. `settle_marshes` sets wetlands level with their surroundings, and `sample` returns the height of their standing water as its sixth value, which `tile_wedge` lays as a sheet.
- `planet.gd`, shape of rock: `join_range` ties neighbouring peaks into ranges and high plains; `islets` shapes a lone island the same way on its own tile and those around it. `tests/seams.gd` compares the ground on both sides of tile edges.
- Trees have three levels of detail (`Arbor.add_far`, `Globe.tree_level`); the plain cones once used far away are gone.
- `heritage.gd`: where each natural wonder stands on the true Earth, for each world size, with the rivers and lakes some of them need. `survey` says which are left out because a people starts there. `landmarks.gd` shapes the ground of every wonder; those in `WHOLE` are drawn as one piece over all their tiles.
- `planet.gd`: `carve_coasts`, `settle_coasts` and `sink_basins` shape shores, gulfs and lakes. The `fray`, `rifts`, `arcs` and `basins` options steer them. `SETTING`, `natural_fits` and `dress` keep every natural wonder in its own kind of country.
- `Globe.visuals` holds the advanced visual settings; `apply_visuals` puts them into effect. At the highest ground detail the tiles under a low camera are cut at `CLOSEST`.
- `art/breaker.gdshader` throws spray up the foot of sea cliffs in time with the surge in `art/water.gdshader`.
- Rivers are one sheet of water, not ribbons. `river_lines` lists stations along every stream, `river_sheet` splits the ground near them into a fine mesh, and `river_corner` blends level, flow, depth and strength from every stream in reach. `art/river.gdshader` shares its colours and ripples with `art/water.gdshader`; if you change one, change the other.
- `src/trifles.gd` holds nineteen small scenes (a mossy log, a termite mound, lilies, driftwood) and `strew`, which sets them beside trees and rocks in the right country. Add a scene in `scene`, name it in `KINDS`, and list it in `COUNTRY`.
- The wall of cloud recedes with sight and closes in again when land is forgotten. `recede` compares what is known with what was; `build_bank` pairs each departing cloud head with a place in the new edge; `ease_sight` glides them across in `RECEDE` seconds while the deck sinks behind them. Animation off, or a very large reveal, switches at once.
- `src/shots.gd` holds how each ruler is photographed: side, metres of picture height, rise, lens, turn of the body, tilt and mirrored set. `stages.gd` `shot()` frames from the eye bone, so a new ruler needs one line there. Check that nothing held crosses the face; `aim='up'` in `tools/rulers.py` stands a prop upright.
- `Globe.visuals.rulers` and `.lens` follow the preset at -1. `raise_stage` reads them, and `keep_pace` in `main.gd` lowers a hall's 3D scale in steps when frames run long, except at Ultra.
- `art/lens.gdshader` is the depth of field: one full-screen quad drawn first in the transparent pass, so flames and mist stay on top. The Compatibility renderer has no depth of field of its own.
- A cloth colour from `woven(kind, pitch, hit, ground, thread)` in `tools/figures.py` is drawn by `art/figure.gdshader` from the material's name (`cloth~kind~pitch~ground~thread`) and vertex alpha, so patterns stay sharp without textures.
- `tests/courtshots.gd` photographs halls without a game: WHO, AT, SIZE, MOOD, FACE, SETUP and QUALITY are read from the environment. After changing a figure, run `tools/faces.gd` too.
- `src/gifts_data.gd` holds every bonus in the game as one line per thing; `src/gifts.gd` reads those lines, applies them and writes their text. After changing `CIVS`, run `godot --headless --script tools/bonus_text.gd`, then `tests/gifts.gd`, which finds repeats and mistakes.
- `Almanac.eclipse()` decides the two eclipses of a year; `globe.gd` lights them and `art/sky.gdshader` draws them.

## Characters and stages (0.42.0)

Who stands where is decided in one place. `src/cast.gd` turns a city state, clan, great person or governor and age into a stable presentation key: `StateTyre`, `ClanSea`, `FreeCity`, `GpEnheduanna`, `GovChiyo07`. Rulers keep the key in `CIVS`. Everything the game needs about a cast key (scene, shot, lines, sources, sounds) is in `src/cast_data.gd`, which is written by a tool and never edited by hand.

| File | Holds |
| --- | --- |
| `tools/court.py`, `tools/rulers.py` | The 71 rulers and two consorts |
| `tools/cast_minors.py`, `tools/cast_people.py`, `tools/cast_governors.py` | City states, clans, great people, governors |
| `tools/cast_space.py` | The human great people and governors of the space ages |
| `tools/cast.py` | Clothes, props and light shared by the four above, and the writer of `cast_data.gd` |
| `tools/groom.py` | Hair, brows and beards, and the fit of whatever is worn on the head |
| `tools/lean.py` | Run on every figure and hall as it is written: keeps only the moving part of a face in the mesh with expressions, rounds coordinates, and turns off distance models. More than halves what ships |
| `src/living.gd`, `tools/cards.gd` | The moving great people cards, and the tool that films them |

Rebuilding needs Python with `bpy` 5.x, `numpy` and `Pillow`, and the CC0 MakeHuman assets, whose folder is named in `HUMAN_DATA`.

```sh
export HUMAN_DATA=/path/to/makehuman/assets
python3 tools/cast.py --list                 # every key
FULL=1 python3 tools/cast.py StateTyre       # one figure and its set
FULL=1 python3 tools/rulers.py Lincoln       # one ruler
python3 tools/cast.py --data                 # src/cast_data.gd, after any change to words, shots or light
godot --headless --path . --import
WHO=StateTyre godot --path . --rendering-method gl_compatibility --script tools/faces.gd   # portrait; no WHO means all
godot --path . --rendering-method gl_compatibility --script tools/cards.gd                     # the moving cards of the great people
```

Checks:

```sh
godot --headless --path . --script tests/coverage.gd          # every roster entry has its own model, set, portrait, lines
WRITE=1 godot --headless --path . --script tests/coverage.gd  # also writes docs/coverage
godot --path . --rendering-method gl_compatibility --script tests/company.gd   # switching, claims, fifteen ages, save, silence
WHO=GpHomer,GovAmara07 AT=0.8,9 SIZE=1280x720 OUT=/tmp/shots godot --path . --rendering-method gl_compatibility --script tests/courtshots.gd
```

`tools/windows.py <version> <sha>` packs a finished Windows export as one ZIP and as checked parts with `Combine-HEXODUS.bat`.

## 0.45.0 notes

- `src/clash.gd` holds how each unit fights (`STYLE`) and draws what it throws. A new unit needs a row there, one in `src/gifts_data.gd` and one in `src/emblems.gd`.
- `src/ui/economy.gd` and `src/economy.gd` hold inflation and economic disasters. `f.prices` belongs to the market; the history of inflation is `f.inflation_log`.
- `sim.clashes` keeps the attacks on human players since their last turn, and `main.gd` `play_raids` shows them.
- `art/space/*_h.webp` are height maps made from the matching `*_n.webp` normal maps. `art/world.gdshader` lifts the sphere by them. `art/island.gdshader` draws every galaxy of the web from its name.
- `SHOTS=title,menus,land,space tests/pass_shots.gd` opens every menu and photographs it.
- Units are built by `tools/troops.py`, `legion.py`, `signature.py`, `uniques.py`, `future.py` and `people.py`. `tools/body.py` makes people and horses, `tools/engines.py` wheels, treads, hulls, sails, barrels and elephants. Every moving part carries a code there, and `figure`, `machine` and `ride` in `art/works.gdshader` move it. What a figure is doing travels in the custom data that `src/troops.gd` sets.
- `tests/lineup.gd` photographs any models side by side, still or in motion, and `tests/drill.gd` lets companies march and fight on real ground (`SEA=1` for fleets).
- Animals come from `tools/beasts.py` and `tools/shoal.py`. The part behind the point of UV.y says how far a piece goes along with its joint. `tests/wild.gd` photographs herds, woods and resources on real ground.
- Leaves are pictures: `tools/foliage.py` draws `art/foliage.png`, `src/leafage.gd` lays cards that carry a place in it (UV2), and `art/woodland.gdshader` cuts them out. The wake of a ship is `art/wake.gdshader`, laid by `launch` and `trail` in `src/troops.gd`.
- The kit of `tools/shapes.py` lays leaf cards too (surface code 21, `leaf`, `bough`, `crown`, `stem`; code 22 is bark), and `art/works.gdshader` cuts them out of the same picture through the global uniform `foliage`. The picture has 3 columns and 4 rows; a new row means running every tool that lays cards again. A still part may carry in UV2.x how much finer its courses and windows are drawn (the palaces do).
- Parts of the kit such as `lathe`, `dome` and `loft` answer nothing, so `s.box(...) or s.dome(...)` in a list draws both. `finer` puts a finer box, rock, gable, hip, blob or tree in place of the old one without changing the run of chance.
- Rocks, dead wood, cactus and coral come from `src/stones.gd`, birds from `src/birds.gd`. Sets of the leader scenes: `tools/stages.py [Name]` and `tools/cast.py --sets [Name]`; run several at once.
- The ground is eight painted pictures: `tools/soil.py` makes `art/ground_albedo.webp` (colour) and `art/ground_normal.webp` (slope and height), imported as an array of eight layers in the order of the names in `src/ground.gd`. `lay_ground` in `art/terrain.gdshader` lays them on seven flat sheets round the globe so that nothing stretches, and `MEANS` there must match `MEAN` in the tool. Sand, turf and leaf litter follow the blended dryness of the land, not the tile. The shore of a lake or pool is drawn in `art/water.gdshader` (`lap`) from a depth that runs on below zero up the bank.
