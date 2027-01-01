extends RefCounted
## The three ages beyond the planet. Each has its own map, currency, structures, projects and danger.
##  Planetary: orbits move, so routes lengthen and shorten. The star's light becomes Energy, and flares put it out.
##  Stellar:   systems are claimed within reach of a relay. Antimatter grows there, and raiders come for it.
##  Galactic:  galaxies lie on filaments. Dark energy flows only along open ones, and the Hush closes them.
##             Like electricity it is made and drawn each turn and never kept.
const SCALES = {
"planetary": ["Planetary age", "Energy", "Orbit", "Collect the light of your star, mine the belt and move your people off one world."],
"stellar": ["Stellar age", "Antimatter", "Space", "Claim systems within reach of a relay and hold them against raiders."],
"galactic": ["Galactic age", "Dark energy", "Exodus", "Open the filaments between galaxies and keep the Hush from closing them."]}
const REACH = 7500.0
const Groundworks = preload("res://src/groundworks.gd")

## name: [scale, discovery, components, realm currency, kinds of place, what it gives each turn, text, icon]
const STRUCTURES = {
"Solar collector": ["planetary", "Rocketry", 1, 0, ["Star", "Terrestrial", "Moon"], {"Energy": 3}, "+3 energy", "Solar farm"],
"Radiation shield": ["planetary", "Lasers", 2, 6, ["Home"], {}, "Solar storms no longer empty your batteries", "Orbit"],
"Fuel depot": ["planetary", "Reusable Heavy-Lift Spacecraft", 2, 6, ["Gas giant", "Ice giant", "Moon"], {}, "Every crossing takes a turn less", "Launch pad"],
"Belt foundry": ["planetary", "Megastructural Engineering", 2, 10, ["Belt", "Dwarf"], {"Steel": 3, "Aluminium": 2}, "+3 steel and +2 aluminium", "Foundry"],
"Orbital shipyard": ["planetary", "Megastructural Engineering", 3, 14, ["Home", "Moon"], {"Components": 1}, "+1 component", "Spaceport"],
"Orbital habitat": ["planetary", "Artificial Gravity", 3, 12, ["Home", "Terrestrial", "Moon", "Dwarf"], {"food": 6, "prod": 3}, "+6 food and +3 production at home", "Orbit"],
"Ice observatory": ["planetary", "Engineered Biospheres", 2, 8, ["Comet", "Dwarf", "Ice giant"], {"sch": 6}, "+6 science", "Research lab"],
"Asteroid mine": ["planetary", "Reusable Heavy-Lift Spacecraft", 2, 4, ["Belt", "Dwarf", "Comet"], {"Iron": 3, "Copper": 2}, "+3 iron and +2 copper", "Mine"],
"Surface mine": ["planetary", "Reusable Heavy-Lift Spacecraft", 2, 5, ["Terrestrial", "Moon"], {"Aluminium": 2, "Uranium": 1}, "+2 aluminium and +1 uranium. One for each town", "Mine"],
"Cloud scoop": ["planetary", "Fusion Power", 3, 8, ["Gas giant"], {"Helium-3": 2}, "+2 helium-3 from the upper clouds", "Refinery"],
"Ice drill": ["planetary", "Fusion Power", 3, 8, ["Ice giant"], {"Helium-3": 1, "food": 4}, "+1 helium-3, and +4 food at home from clean water", "Refinery"],
"Orbital battery": ["planetary", "Lasers", 2, 8, ["Home", "Terrestrial", "Moon", "Gas giant", "Ice giant", "Dwarf", "Belt", "Comet"], {}, "Guards this place: strength 90, fights beside your fleets and shields the ground below from bombardment", "Missile silo"],
"Antimatter ring": ["planetary", "Antimatter", 5, 24, ["Star", "Moon", "Dwarf"], {"Antimatter": 1}, "+1 antimatter", "Quantum lab"],
"Space elevator": ["planetary", "Megastructural Engineering", 8, 30, ["Home", "Terrestrial"], {"Components": 2, "prod": 8}, "Wonder   ·   +2 components and +8 production. Any unit reaches orbit for nothing", "Broadcast tower"],
"Planet ring": ["planetary", "Artificial Gravity", 10, 40, ["Home", "Terrestrial"], {"sch": 14, "prod": 6}, "Wonder   ·   a ring of land around a whole planet: +14 science and +6 production", "Star ark"],
"Dreadmoon": ["planetary", "Stellar Engineering Science", 14, 80, ["Moon", "Gas giant"], {}, "Wonder   ·   a moon made into a weapon: every fleet of yours fights with +50% strength, and bombardment needs no fuel", "Interstellar station"],
"Solar array": ["planetary", "Fusion Power", 7, 28, ["Home", "Terrestrial"], {"Energy": 26, "food": 4}, "Wonder   ·   a peel of mirrors round a whole world: +26 energy and +4 food from fields that are never dark", "Solar array"],
"Dyson sphere": ["planetary", "Stellar Megastructures", 20, 160, ["Star"], {"Energy": 60, "prod": 20}, "Wonder   ·   the star closed in: +60 energy and +20 production", "Solar farm"],
"Dome city": ["planetary", "Engineered Biospheres", 4, 12, ["Terrestrial", "Moon", "Dwarf"], {"food": 3}, "Room for 8 more residents, and +3 food. One for each town", "Palace"],
"Deflector array": ["planetary", "Lasers", 2, 8, ["Home", "Terrestrial", "Moon", "Dwarf", "Gas giant", "Ice giant"], {}, "Meteors, comets and storms do a third of the harm here", "Orbit"],
"Freeport": ["planetary", "Reusable Heavy-Lift Spacecraft", 2, 6, ["Terrestrial", "Moon", "Dwarf", "Belt", "Gas giant"], {"Gold": 6}, "+6 gold from passing freighters", "Market"],
"Fleet academy": ["planetary", "Artificial Gravity", 3, 10, ["Home", "Moon", "Terrestrial"], {"sch": 3}, "+3 science. Every warship you launch begins one rank higher", "Barracks"],
"Far-side observatory": ["planetary", "Engineered Biospheres", 2, 6, ["Moon", "Dwarf"], {"sch": 5}, "+5 science, and warning of disasters 3 turns sooner", "Observatory"],
"World gate": ["planetary", "Black Hole Singularity", 4, 24, ["Home", "Terrestrial", "Moon", "Gas giant", "Ice giant", "Dwarf", "Belt"], {}, "Craft step from one world gate of yours to any other around this star in 1 turn", "Launch pad"],
"Star forge": ["planetary", "Stellar Engineering Science", 9, 50, ["Star"], {"Steel": 8, "Aluminium": 6, "Components": 3}, "Wonder   ·   metal drawn straight from the star: +8 steel, +6 aluminium and +3 components", "Foundry"],
"Solar eye": ["planetary", "Megastructural Engineering", 7, 30, ["Star"], {"sch": 20}, "Wonder   ·   a telescope that uses the star as its lens: +20 science", "Observatory"],
"Storm crown": ["planetary", "Climate Control", 8, 36, ["Gas giant"], {"Energy": 16, "Helium-3": 3}, "Wonder   ·   a ring of kites in the storms of a giant: +16 energy and +3 helium-3", "Power"],
"Ice cathedral": ["planetary", "Artificial Gravity", 6, 22, ["Comet", "Dwarf", "Ice giant"], {"culture": 8, "Gold": 10}, "Wonder   ·   halls cut in old ice where pilgrims come: +8 influence and +10 gold", "Ice cathedral"],
"Atmosphere plant": ["planetary", "Stellar Engineering Science", 4, 12, ["Home", "Terrestrial", "Moon", "Dwarf"], {}, "Your station can thicken or thin the air of the whole world", "Weather control"],
"Orbital mirrors": ["planetary", "Stellar Engineering Science", 3, 12, ["Home", "Terrestrial", "Moon", "Dwarf"], {}, "Your station can warm or cool the whole world", "Solar farm"],
"Comet harbor": ["planetary", "Stellar Engineering Science", 4, 12, ["Home", "Terrestrial", "Moon", "Dwarf"], {}, "Your station can raise or drain the seas of the whole world", "Spaceport"],
"Seed vault": ["planetary", "Stellar Megastructures", 4, 12, ["Home", "Terrestrial", "Moon", "Dwarf"], {}, "Your station can sow the whole world with the country you choose", "Garden"],
"Mantle engine": ["planetary", "Stellar Megastructures", 6, 16, ["Home", "Terrestrial", "Moon", "Dwarf"], {}, "Your station can raise mountains, level them and redraw the shores of the whole world", "Geothermal plant"],
"Dyson swarm": ["planetary", "Stellar Megastructures", 8, 60, ["Star"], {"Energy": 24}, "+24 energy", "Satellite"],
"Orbital sanctum": ["planetary", "Artificial Gravity", 2, 6, ["Home", "Terrestrial", "Moon", "Gas giant", "Ice giant", "Dwarf"], {}, "Your faith spreads from here. Keeps 1 great work", "Temple"],
"World academy": ["planetary", "Engineered Biospheres", 3, 8, ["Home", "Terrestrial", "Moon"], {"sch": 5}, "+5 science. Keeps 1 great work", "University"],
"Gallery of worlds": ["planetary", "Neural Web", 2, 6, ["Home", "Terrestrial", "Moon", "Dwarf"], {}, "+30% influence here. Keeps 3 great works", "Museum"],
"Colonial court": ["planetary", "Stellar Constitution", 2, 6, ["Terrestrial", "Moon", "Dwarf", "Belt"], {}, "+28% loyalty here", "Courthouse"],
"Star cathedral": ["stellar", "Interstellar Propulsion", 4, 6, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula"], {}, "Your faith spreads faster from here. +30% influence here. Keeps 2 great works", "Temple"],
"Stellar university": ["stellar", "Superintelligent Systems", 4, 8, ["Star", "Binary", "Star cluster"], {"sch": 10}, "+10 science. Keeps 2 great works", "University"],
"Star theater": ["stellar", "Space Navigation", 3, 6, ["Star", "Binary", "Star cluster", "Nebula"], {}, "+60% influence here. Keeps 3 great works", "Theater"],
"Regional capital": ["stellar", "Interstellar Propulsion", 3, 6, ["Star", "Binary", "Star cluster"], {}, "+56% loyalty here", "Palace"],
"Void temple": ["galactic", "Dark Energy", 5, 10, ["Galaxy"], {}, "Your faith fills this galaxy. +60% influence here. Keeps 2 great works", "Temple"],
"Galactic memory": ["galactic", "Universal Law", 6, 14, ["Galaxy"], {}, "+120% influence here. Keeps 5 great works", "Museum"],
"Relay": ["stellar", "Interstellar Propulsion", 2, 0, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula", "Black hole"], {}, "Systems within 7,500 light years can be claimed", "Broadcast tower"],
"Starlifter": ["stellar", "Stellar Engineering Science", 3, 6, ["Star", "Binary"], {"Antimatter": 3}, "+3 antimatter", "Refinery"],
"Penrose engine": ["stellar", "Black Hole Singularity", 6, 20, ["Black hole"], {"Antimatter": 9}, "+9 antimatter from a spinning black hole", "Orbit"],
"Star nursery": ["stellar", "Stellar Engineering Science", 3, 8, ["Nebula", "Star cluster"], {"sch": 8}, "+8 science", "Research lab"],
"Stellar engine": ["stellar", "Stellar Engineering Science", 12, 40, ["Star", "Binary"], {"Energy": 20, "sch": 12}, "Wonder   ·   mirrors that steer a star: +20 energy and +12 science", "Orbit"],
"Pulsar clock": ["stellar", "Space Navigation", 3, 8, ["Neutron star"], {}, "Fleets between the stars cross in half the time", "Lunar port"],
"Ringworld": ["stellar", "Stellar Megastructures", 8, 30, ["Star", "Binary"], {"food": 16, "prod": 14}, "Wonder   ·   a band of land around a star: +16 food and +14 production at home", "Star ark"],
"Stellar shipyard": ["stellar", "Interstellar Propulsion", 3, 6, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula"], {"Components": 1}, "+1 component. Lays down starships and star weapons, and mends them", "Spaceport"],
"Orbital bank": ["planetary", "Cryptocurrency", 3, 8, ["Home", "Terrestrial", "Moon", "Dwarf", "Gas giant", "Ice giant"], {"Gold": 10}, "+10 gold and room for 8,000 gold of savings. Mints 1 world coin a turn once there is one", "Bank"],
"Interstellar bank": ["stellar", "Galactic Charter", 4, 12, ["Star", "Binary", "Star cluster"], {"Gold": 20}, "+20 gold and room for 30,000 gold of savings. Mints 2 world coins a turn", "Bank"],
"Intergalactic bank": ["galactic", "Universal Law", 6, 14, ["Galaxy"], {"Gold": 40}, "+40 gold and room for 120,000 gold of savings. Mints 4 world coins a turn", "Bank"],
"Star exchange": ["stellar", "Space Navigation", 3, 8, ["Star", "Binary", "Star cluster"], {"Gold": 12}, "+12 gold from the traffic between stars", "Market"],
"Bastion": ["stellar", "Stellar Megastructures", 4, 10, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula", "Black hole"], {}, "Raiders break against it. Strength 160 beside your fleets", "Missile silo"],
"Star gate": ["stellar", "Space Navigation", 5, 14, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula", "Black hole"], {}, "Fleets step from one star gate of yours to any other in 1 turn, even to a star in another galaxy", "Launch pad"],
"Star shield": ["stellar", "Stellar Megastructures", 4, 12, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula", "Black hole"], {}, "Supernovae, gamma bursts, plague and ion storms do a third of the harm here", "Orbit"],
"Colony hub": ["stellar", "Interstellar Propulsion", 4, 8, ["Star", "Binary", "Star cluster"], {"food": 5, "prod": 3}, "Room for 10 more residents, +5 food and +3 production", "Palace"],
"Gas refinery": ["stellar", "Interstellar Propulsion", 3, 6, ["Nebula"], {"Helium-3": 4, "Antimatter": 1}, "+4 helium-3 and +1 antimatter", "Refinery"],
"Deep array": ["stellar", "Dark Energy", 3, 8, ["Star", "Binary", "Neutron star", "Black hole"], {"sch": 7}, "+7 science, and warning of disasters 3 turns sooner", "Observatory"],
"War college": ["stellar", "Galactic Charter", 4, 10, ["Star", "Binary"], {"sch": 4}, "+4 science. Every warship you launch begins one rank higher", "Barracks"],
"Pulsar lighthouse": ["stellar", "Space Navigation", 8, 34, ["Neutron star"], {"Gold": 10}, "Wonder   ·   every fleet of yours goes half as far again in one leg between the stars. +10 gold", "Great Lighthouse"],
"Library of suns": ["stellar", "Superintelligent Systems", 9, 36, ["Star cluster"], {"sch": 26}, "Wonder   ·   a book kept in the flicker of a thousand stars: +26 science", "Library"],
"Horizon city": ["stellar", "Black Hole Singularity", 12, 46, ["Black hole"], {"prod": 18, "Antimatter": 6}, "Wonder   ·   a city at the edge of a black hole, where a day outlasts a year outside: +18 production and +6 antimatter", "Palace"],
"Black hole harvester": ["stellar", "Black Hole Singularity", 14, 50, ["Black hole"], {"Antimatter": 16, "Energy": 40}, "Wonder   ·   two bowls over the poles of a black hole take what its spin gives: +16 antimatter and +40 energy", "Black hole harvester"],
"Birch planet": ["stellar", "Stellar Megastructures", 20, 70, ["Black hole"], {"food": 40, "prod": 24, "culture": 10}, "Wonder   ·   shells of country round a black hole, wider than a million worlds: room for 40 more residents, +40 food, +24 production and +10 influence", "Birch planet"],
"Artificial cluster": ["stellar", "Stellar Megastructures", 16, 60, ["Star", "Binary", "Star cluster", "Nebula", "Neutron star"], {"Energy": 30, "sch": 18, "prod": 10}, "Wonder   ·   suns towed together and set in a lattice: +30 energy, +18 science and +10 production", "Artificial cluster"],
"Painted nebula": ["stellar", "Space Navigation", 7, 28, ["Nebula"], {"culture": 14}, "Wonder   ·   a cloud of light years shaped into a picture: +14 influence", "Painted nebula"],
"Filament gate": ["galactic", "Black Hole Singularity", 4, 0, ["Galaxy"], {}, "Opens this cluster, so its filaments carry dark energy. Each charted galaxy joined to home gives 1 a turn. Craft step from gate to gate in 1 turn", "Launch pad"],
"Void well": ["galactic", "Dark Energy", 5, 10, ["Galaxy"], {"Dark energy": 5}, "+5 dark energy a turn while a path home is open", "Black hole weapon"],
"Galactic shipyard": ["galactic", "Black Hole Singularity", 5, 8, ["Galaxy"], {"Components": 2}, "+2 components. Lays down the great ships and the galaxy breaker, and mends them", "Spaceport"],
"Void bastion": ["galactic", "Dark Energy", 6, 12, ["Galaxy"], {}, "Guards this galaxy: strength 280, and fights beside your fleets", "Missile silo"],
"Beacon": ["galactic", "Space Navigation", 4, 12, ["Galaxy"], {}, "The Hush cannot take this cluster", "Satellite"],
"Galactic archive": ["galactic", "Universal Law", 5, 16, ["Galaxy"], {"sch": 14}, "+14 science while a path home is open", "Library"],
"Quasar tap": ["galactic", "Stellar Megastructures", 7, 14, ["Galaxy"], {"Dark energy": 8}, "+8 dark energy a turn while a path home is open", "Power"],
"Galactic bazaar": ["galactic", "Galactic Charter", 5, 10, ["Galaxy"], {"Gold": 24}, "+24 gold while a path home is open", "Market"],
"Cradle worlds": ["galactic", "Black Hole Singularity", 6, 12, ["Galaxy"], {"food": 12}, "Room for 30 more residents, and +12 food while a path home is open", "Palace"],
"Void shield": ["galactic", "Dark Energy", 6, 14, ["Galaxy"], {}, "Quasars, collisions and dark tides do a third of the harm here", "Orbit"],
"Crown of stars": ["galactic", "Universal Law", 16, 60, ["Galaxy"], {"prod": 40, "culture": 12}, "Wonder   ·   a thousand suns set in a ring: +40 production and +12 influence", "Star ark"],
"Artificial galaxy": ["galactic", "Technological Singularity", 24, 90, ["Galaxy"], {"prod": 50, "sch": 40, "Dark energy": 6}, "Wonder   ·   a galaxy that nobody found, because it was made: +50 production, +40 science and +6 dark energy a turn", "Artificial galaxy"],
"Cosmic loom": ["galactic", "Technological Singularity", 18, 70, ["Galaxy"], {"Dark energy": 12}, "Wonder   ·   mends the web itself: the Hush can close no cluster within two filaments of it. +12 dark energy a turn", "Orbit"],
"Choir of galaxies": ["galactic", "Universal Consciousness", 14, 60, ["Galaxy"], {"culture": 30, "sch": 20}, "Wonder   ·   every mind in a galaxy singing one note: +30 influence and +20 science", "Choir of galaxies"]}

## name: [scale, discovery, components, realm currency, kinds, turns, what comes home, text, repeats]
const PROJECTS = {
"Asteroid capture": ["planetary", "Reusable Heavy-Lift Spacecraft", 2, 4, ["Belt"], 6, {"Iron": 14, "Aluminium": 8, "Copper": 6}, "Tow a metal asteroid home: 14 iron, 8 aluminium, 6 copper", true],
"Giant skimming": ["planetary", "Fusion Power", 2, 4, ["Gas giant", "Ice giant"], 7, {"Helium-3": 12}, "Scoop fuel from the clouds: 12 helium-3", true],
"Comet harvest": ["planetary", "Engineered Biospheres", 2, 4, ["Comet"], 6, {"growth": 6}, "Water and organics: every city gains 6 food", true],
"Grand tour": ["planetary", "Global Positioning", 1, 0, ["Gas giant"], 8, {"survey": 1, "culture": 20}, "One probe passes every world: all bodies surveyed, +20 culture", false],
"Planetary defense": ["planetary", "Lasers", 3, 10, ["Home"], 5, {"culture": 25, "guard": 1}, "Turns aside comets and asteroids for good", false],
"Moon capture": ["planetary", "Planetary Engineering", 7, 40, ["Terrestrial", "Gas giant", "Ice giant"], 10, {"Iron": 20, "Uranium": 6, "culture": 15}, "Celestial work   ·   a stray body is drawn into orbit and mined: 20 iron, 6 uranium, +15 culture", true],
"Great salvage": ["planetary", "Reusable Heavy-Lift Spacecraft", 2, 4, ["Ruins", "Belt"], 5, {"Components": 6, "Steel": 6}, "Combs wreckage for parts: 6 components and 6 steel", true],
"Census of stars": ["stellar", "Interstellar Propulsion", 2, 4, ["Black hole", "Star cluster"], 6, {"survey": 1, "culture": 20}, "Surveys every system within 12,000 light years", false],
"Seed ships": ["stellar", "Engineered Biospheres", 4, 10, ["Star", "Binary"], 8, {"seed": 1}, "Makes one more world here habitable", true],
"Giant ignition": ["planetary", "Stellar Engineering Science", 8, 50, ["Gas giant"], 12, {"ignite": 1, "culture": 30}, "Celestial work   ·   a gas giant lit as a second sun: +8 energy a turn, warm moons, and room for star works", true],
"World forging": ["planetary", "Stellar Megastructures", 8, 40, ["Ruins"], 10, {"forge": 1, "culture": 30}, "Celestial work   ·   gathers the rubble of a broken world into a new one", true],
"Star birth": ["stellar", "Stellar Megastructures", 8, 20, ["Nebula", "Neutron star"], 12, {"birth": 1, "culture": 40}, "Celestial work   ·   gathers gas until a new star lights, with worlds that can live", true],
"Great peace": ["stellar", "Galactic Charter", 4, 24, ["Star", "Binary"], 8, {"peace": 1, "culture": 40}, "Ends raids for good, +10 relations with every polity", false],
"Rogue world hunt": ["stellar", "Dark Energy", 3, 6, ["Star", "Binary", "Neutron star", "Black hole"], 7, {"Antimatter": 14, "culture": 10}, "Finds a world without a sun and mines it: 14 antimatter, +10 culture", true],
"Star fair": ["stellar", "Space Navigation", 3, 8, ["Star", "Binary", "Star cluster"], 6, {"fair": 6, "Gold": 40}, "Every people you have met sends its best: +40 gold and +6 relations with all of them", true],
"Star drift survey": ["galactic", "Dark Energy", 4, 6, ["Galaxy"], 6, {"Antimatter": 14, "culture": 15}, "Maps what nobody can see: 14 antimatter, +15 culture", true],
"Lantern": ["galactic", "Dark Energy", 3, 12, ["Galaxy"], 4, {"dispel": 1}, "Drives the Hush from this cluster", true],
"Rekindling": ["galactic", "Universal Consciousness", 10, 80, ["Galaxy"], 12, {"rekindle": 1, "culture": 100}, "Ends the Hush everywhere, for good", false]}

## Each of these can stand only once in the whole game.
const WONDERS = ["Space elevator", "Solar array", "Black hole harvester", "Birch planet", "Artificial cluster", "Artificial galaxy", "Planet ring", "Dreadmoon", "Dyson sphere", "Ringworld", "Stellar engine", "Star forge", "Solar eye", "Storm crown", "Ice cathedral", "Pulsar lighthouse", "Library of suns", "Horizon city", "Painted nebula", "Crown of stars", "Cosmic loom", "Choir of galaxies"]
## The works that craft step between, by age.
const GATES = {"planetary": "World gate", "stellar": "Star gate", "galactic": "Filament gate"}
const SCHOOLS = ["Fleet academy", "War college"]
## Whether the works of a place stand idle: raiders hold it, or something from the sky has shut it down.
static func still(sim, f, place): return f.realm.raid.has(place) or sim.Tempests.still(sim, place)
## The wonders a people has standing in space, as [name, place].
static func wonders(f):
 var out = []
 var built = f.get("realm", {}).get("built", {})
 for place in built: for k in built[place]: if k in WONDERS: out.append([k, place])
 return out
## Gives every world of a star system its lane, and lays them anew when a great work there has changed what they need:
## a ringworld takes a lane of its own among the worlds, and so does a Dreadmoon.
static func lanes(sim, sky):
 var ringed = false
 var guards = []
 var here = sim.star_of(sky.bodies[0].name) if sky.bodies else ""
 for f in sim.players:
  if not f.has("realm"): continue
  ringed = ringed or "Ringworld" in f.realm.get("built", {}).get(here, [])
  # A Dreadmoon is a world of its own. Built at a moon, it goes round that moon's planet in a lane outside all its moons.
  for k in f.realm.get("built", {}): if "Dreadmoon" in f.realm.built[k]: guards.append(sky.parent_of(k).name if sky.parent_of(k) else k)
 var needs = [ringed, guards, sky.bodies.size()]
 if sky.laid == needs: return
 sky.laid = needs
 sky.lay_out(ringed, guards)

static func taken(sim, k):
 for f in sim.players: if f.has("realm") and (has(f, k) or f.realm.get("yard", []).any(func(j): return j.kind == k)): return f.id
 return -1

static func state(f):
 if not f.has("realm"): f.realm = {"Energy": 6.0, "built": {}, "fleet": [], "work": [], "done": [], "claims": {}, "hush": [], "raid": {}, "storm": -99}
 if f.realm.has("Antimatter"):
  f.stock.Antimatter = f.stock.get("Antimatter", 0) + int(f.realm.Antimatter)
  f.realm.erase("Antimatter")
 return f.realm

# ---- stores. Every place keeps its own, and only a supply line carries anything from one to another.

## Electricity and dark energy are not kept anywhere. What is spare this turn may be used anywhere, and is gone next turn.
const CHARGE = ["Energy", "Dark energy"]
const LOAD = 8
## The works that are rooms of a station, built onto it as buildings are built in a city. Everything else is infrastructure:
## it stands by itself and goes its own way round the world.
const HALLS = ["Orbital shipyard", "Orbital habitat", "Orbital sanctum", "Orbital bank", "Fleet academy", "World academy", "Gallery of worlds", "Colonial court", "Freeport", "Atmosphere plant", "Seed vault", "Ice observatory", "Far-side observatory", "Star cathedral", "Stellar university", "Star theater", "Regional capital", "Stellar shipyard", "Interstellar bank", "Star exchange", "Colony hub", "War college", "Star nursery", "Void temple", "Galactic memory", "Intergalactic bank", "Galactic shipyard", "Galactic archive", "Galactic bazaar", "Cradle worlds"]
static func hall(k): return k in HALLS

## The home world by any of its names. What lies there is what its cities hold, and nothing else.
static func home(sim, place): return place in [sim.system.bodies[2].name, sim.galaxy.systems[sim.galaxy.home].name, "Home galaxy"]

## The home star is worked from the home world, so whatever is spent or made there lies in the stores of home.
static func hearth(sim, place): return place == "Star" or home(sim, place)

static func purse(sim, f, m, place = "Home galaxy"):
 var r = state(f)
 if m in CHARGE:
  var pw = lines(sim, f, m)
  return maxf(0.0, pw[0] - pw[1] - spent(sim, f, m))
 if hearth(sim, place): return f.stock.get(m, 0)
 return r.get("stores", {}).get(place, {}).get(m, 0)

## What has been used of either this turn, beyond what the works draw.
const SPENT = {"Energy": "drawn", "Dark energy": "darkened"}
static func spent(sim, f, m):
 var used = state(f).get(SPENT[m], [-1, 0.0])
 return used[1] if used[0] == sim.turn else 0.0

static func put(sim, f, place, m, n):
 var r = state(f)
 if m in CHARGE: return
 if hearth(sim, place):
  # Whole units only in the cities. What is left over waits for the next load.
  if not r.has("crumbs"): r.crumbs = {}
  var all = r.crumbs.get(m, 0.0) + n
  r.crumbs[m] = all - floorf(all)
  if all >= 1.0: sim.gain(f, m, int(all))
  return
 if not r.has("stores"): r.stores = {}
 if not r.stores.has(place): r.stores[place] = {}
 r.stores[place][m] = minf(999.0, r.stores[place].get(m, 0) + n)

static func charge(sim, f, m, n, place = "Home galaxy"):
 if n <= 0: return
 if m in CHARGE:
  state(f)[SPENT[m]] = [sim.turn, spent(sim, f, m) + n]
  return
 if hearth(sim, place): sim.spend(f, m, n)
 else: state(f).stores[place][m] -= n

## What lies in a place, fullest first.
static func lying(sim, f, place):
 var out = {}
 var keys = ["Components", "Helium-3", "Antimatter", "Iron", "Copper", "Steel", "Aluminium", "Uranium"]
 for m in keys + state(f).get("stores", {}).get(place, {}).keys():
  if m in CHARGE: continue
  var n = purse(sim, f, m, place)
  if n >= 1.0 and not out.has(m): out[m] = int(n)
 return out

## Every place with something in it, or something standing on it, that a line could reach.
static func depots(sim, f):
 var out = [sim.system.bodies[2].name]
 var r = state(f)
 for k in r.built.keys() + r.get("stores", {}).keys() + f.space.sites.keys() + r.claims.keys() + f.stars.colonies.keys() + f.stars.get("charted", {}).keys():
  if k not in out and not home(sim, k): out.append(k)
 return out

static func haul(sim, a, b):
 var ca = sim.cosmos.find(a)
 var cb = sim.cosmos.find(b)
 if ca >= 0 and cb >= 0: return 2 + ceili(sim.cosmos.galaxies[ca].pos.distance_to(sim.cosmos.galaxies[cb].pos) / 14.0)
 if ca > 0 or cb > 0: return 5
 var gx = sim.galaxy
 var i = gx.find(a)
 var j = gx.find(b)
 if i < 0: i = gx.find(sim.star_of(a))
 if j < 0: j = gx.find(sim.star_of(b))
 if i < 0 or j < 0: return 5
 if gx.place_of(gx.systems[i].name) != gx.place_of(gx.systems[j].name): return 6
 if i != j: return 1 + ceili(gx.systems[i].pos.distance_to(gx.systems[j].pos) / 2700.0)
 var sky = sim.sky(gx.systems[i].name)
 if a == gx.systems[i].name or b == gx.systems[j].name:
  if i != gx.home: return 1
 if home(sim, a): a = sky.home_body()
 if home(sim, b): b = sky.home_body()
 return maxi(1, sky.transfer(b, sim.turn, a)[0])

# ---- trade among the worlds. A merchant in orbit works a route between two places as a merchant on the ground does
# between two cities: out with what one end has to spare, home with what lies at the other.

const HOLD = 2
static func trader(s): return s.unit.kind in ["Merchant", "Interstellar merchant", "Intergalactic merchant"]
static func settler(s): return s.unit.kind in ["Settler", "Interstellar settler", "Intergalactic settler"]

## Where a merchant could trade from the place it lies at.
## Merchants set out from a settlement: home, or a place where people of yours live.
static func settlement(sim, f, scale, place): return home(sim, place) or station_at(f, place) or sim.Armada.holds(sim, f, scale, place)
static func port_at(sim, place):
 var n = sim.Starfolk.at(sim, place)
 return n != "" and sim.Starfolk.row(sim, n).kind == "port"
## Whether anybody waits at a place to load and unload: a station or a town, yours or that of a people you are at peace with.
static func manned(sim, f, scale, place):
 if home(sim, place) or port_at(sim, place) or settlement(sim, f, scale, place) or natives(sim, f, place): return true
 return sim.players.any(func(o): return o.id != f.id and o.id not in f.war and o.has("realm") and (station_at(o, place) or sim.Armada.holds(sim, o, scale, place)))
static func markets(sim, f, s): return reachable(sim, f, s).filter(func(k): return manned(sim, f, s.scale, k))
static func reachable(sim, f, s):
 if s.to: return []
 var out = []
 if s.scale == "planetary":
  var sky = sim.sky_of(s.at)
  for k in depots(sim, f): if k != s.at and (k == sky.key or sky.kind_of(k) != ""): out.append(k)
  for b in sky.bodies: for o in [b] + b.moons: if o.name not in out and o.name != s.at and (o.name == sky.home_body() or f.space.probed.has(o.name) and sky.own): out.append(o.name)
 elif s.scale == "galactic":
  # Whoever lives in a charted galaxy will trade, and so will your own people there.
  for k in ["Home galaxy"] + f.stars.get("galaxies", {}).keys() + f.stars.get("charted", {}).keys(): if k != s.at and k not in out and sim.cosmos.find(k) >= 0 and not sim.Doom.ruin(sim, k): out.append(k)
 else:
  var hub = sim.galaxy.systems[sim.galaxy.home].name
  var towns = [hub] + depots(sim, f)
  for n in sim.Starfolk.ours(sim, "stellar"): if port_at(sim, sim.Starfolk.row(sim, n).seat) and sim.Starfolk.known(sim, f, n) and not sim.Starfolk.hostile(sim, f, n) and sim.Starfolk.row(sim, n).seat != s.at: towns.append(sim.Starfolk.row(sim, n).seat)
  for n in sim.ties.contacts(f):
   var q = sim.galaxy.polity(n)
   if q and q.has("home") and not sim.Starfolk.sanctioned(f, n): towns.append(sim.galaxy.systems[q.home].name)
  for k in towns:
   if k != "" and k != s.at and k not in out and (sim.galaxy.find(k) >= 0 and sim.galaxy.place_of(k) == sim.galaxy.place_of(s.at) or f.stars.get("charted", {}).has(k)): out.append(k)
 return out

static func route_check(sim, f, s, b):
 if not trader(s): return "Only merchants trade"
 if s.to: return "Still under way"
 if not settlement(sim, f, s.scale, s.at): return "Bring the merchant into a settlement of yours first"
 if b not in markets(sim, f, s): return ("Establish %s there first" % a_station(sim, s.scale, b) if b in reachable(sim, f, s) else "Nothing to trade with there") if b != s.at else "Choose another place"
 return "Requires Reusable Heavy-Lift Spacecraft" if s.scale == "planetary" and b != "Star" and kind(sim, "planetary", b) not in ["Home", "Moon"] and not sim.has("Reusable Heavy-Lift Spacecraft", f) else ""

## What a merchant would take from one end to the other: the good asked for, or whatever that end has most to spare.
static func cargo(sim, f, a, b, want = ""):
 var out = {}
 # A free port buys whatever comes with coin of its own, and keeps no store of yours.
 if port_at(sim, a) or port_at(sim, b): return out
 var lies = lying(sim, f, a)
 if want: 
  if lies.get(want, 0) >= 1: out[want] = mini(LOAD, lies[want])
  return out
 var spare = []
 for m in lies:
  var n = lies[m]
  # Supplies go out until both ends hold the same. Ores and gases go home whole.
  if m in ["Energy", "Components"] or not home(sim, b): n = int((n - purse(sim, f, m, b)) / 2.0)
  if home(sim, a) and m not in ["Energy", "Components", "Helium-3", "Antimatter"]: continue
  if n >= 1: spare.append([mini(LOAD, n), m])
 spare.sort_custom(func(x, y): return x[0] > y[0])
 for e in spare.slice(0, HOLD): out[e[1]] = e[0]
 return out

## The people at the far end who pay for what they are brought, if it is not your own place.
static func buyers(sim, f, k):
 var q = natives(sim, f, k)
 return q if q and sim.ties.contacts(f).has(q.name) else null

static func trades_with(sim, f, name):
 var q = sim.galaxy.polity(name)
 return q and q.has("home") and f.has("realm") and f.realm.fleet.any(func(s): return s.has("route") and s.route.b == sim.galaxy.systems[q.home].name)

## What a route would come to, worked out before anyone agrees to it.
static func forecast(sim, f, s, b, out_ = "", back = ""):
 var a = s.at
 var time = haul(sim, a, b)
 var them = buyers(sim, f, b)
 # A trade pact doubles what they pay.
 var deal = 2 if them and "Trade pact" in sim.ties.contacts(f)[them.name].treaties else 1
 return {"turns": time * 2, "out": cargo(sim, f, a, b, out_), "back": {} if them else cargo(sim, f, b, a, back), "gold": (8 + 4 * time) * deal if them else takings(sim, a, b), "science": (6 + 3 * sim.Aliens.age(sim, them)) * deal if them else 0, "with": them.name if them else ""}

## Gold a round trip between two of your own places brings.
static func takings(sim, a, b): return haul(sim, a, b) * (8 if sim.cosmos.find(a) >= 0 and sim.cosmos.find(b) >= 0 else 2) + (10 if port_at(sim, a) or port_at(sim, b) else 0)

static func open_route(sim, f, s, b, out_ = "", back = ""):
 var why = route_check(sim, f, s, b)
 if why: return why
 s.route = {"a": s.at, "b": b, "out": out_, "back": back, "load": {}}
 embark(sim, f, s)
 return ""

static func close_route(sim, f, s):
 if not s.has("route"): return
 for m in s.route.load: put(sim, f, s.route.a if s.to != s.route.b else s.route.b, m, s.route.load[m])
 s.erase("route")

static func embark(sim, f, s):
 var r = s.route
 var goal = r.b if s.at == r.a else r.a
 # A people who are paid in goods send nothing back but gold and knowledge.
 r.load = {} if buyers(sim, f, s.at) else cargo(sim, f, s.at, goal, r.out if goal == r.b else r.back)
 for m in r.load: charge(sim, f, m, r.load[m], s.at)
 s.to = goal
 s.since = sim.turn
 s.due = sim.turn + haul(sim, s.at, goal)

## An enemy fleet over either end, or raiders in the system, holds merchants where they are.
static func shut(sim, f, s):
 for k in [s.route.a, s.route.b]:
  if state(f).raid.has(k) or state(f).raid.has(sim.star_of(k)): return true
  for id in f.war: if id < sim.players.size() and sim.players[id].has("realm") and sim.players[id].realm.fleet.any(func(x): return x.at == k and not x.to and sim.Armada.warship(sim, x)): return true
 return false

static func carry(sim, f):
 for s in state(f).fleet:
  if not s.has("route") or shut(sim, f, s): continue
  var r = s.route
  if s.to and sim.turn < s.due: continue
  if s.to:
   s.at = s.to
   s.to = ""
   var them = buyers(sim, f, s.at)
   if them and s.at == r.b:
    var pay = forecast(sim, f, {"at": r.a}, r.b)
    sim.gain(f, "Gold", pay.gold + r.load.values().reduce(func(n, x): return n + x, 0))
    if f.target != "" and f.target not in f.tech: f.study[f.target] = f.get("study", {}).get(f.target, 0.0) + pay.science
    sim.ties.contacts(f)[them.name].rel = mini(100, sim.ties.contacts(f)[them.name].rel + 2)
   else:
    for m in r.load: put(sim, f, s.at, m, r.load[m])
    if s.at == r.a: sim.gain(f, "Gold", takings(sim, r.a, r.b))
   r.load = {}
  embark(sim, f, s)

static func open(sim, f, scale):
 match scale:
  "planetary": return sim.Projects.spacefaring(f)
  "stellar": return sim.has("Interstellar Propulsion", f) or sim.has("Stellar Engineering Science", f)
 return sim.has("Black Hole Singularity", f) or sim.has("Space Navigation", f)

static func money(scale): return SCALES[scale][1]
static func stands(f, place): return state(f).built.get(place, [])
static func has(f, thing): return state(f).built.values().any(func(a): return thing in a)

static func kind(sim, scale, place):
 match scale:
  "planetary":
   var fate = sim.Doom.ruin(sim, place)
   if fate == "Ruins": return "Ruins"
   if fate == "Ignited": return "Star"
   var s = sim.sky_of(place)
   return "Star" if place == s.key else s.kind_of(place)
  "stellar":
   var i = sim.galaxy.find(place)
   return sim.galaxy.systems[i].kind if i >= 0 else ""
 return ("Void" if sim.Doom.ruin(sim, place) else "Galaxy") if sim.cosmos.find(place) >= 0 else ""

## Whether a people has a footing in a place to build on.
## A station of yours there, or your own people, is the settlement every order needs. Home needs none.
static func footing(sim, f, scale, place):
 if home(sim, place) or station_at(f, place) or sim.Townships.lived(sim, f, scale, place): return ""
 match scale:
  "planetary":
   if kind(sim, scale, place) == "Home": return ""
   # The home star is worked from the home world.
   if place == "Star" and sim.sky_of(place).own: return ""
   return ("Send a probe, then establish %s here" if not f.space.probed.has(place) else "Establish %s here first") % a_station(sim, scale, place)
  "stellar": return "Send a star probe, then establish an interstellar station here" if not f.stars.probed.has(place) else "Establish an interstellar station here first"
 return "Send a void probe, then establish an intergalactic station here" if not f.stars.get("charted", {}).has(place) else "Establish an intergalactic station here first"

# ---- probes and stations: how a people first reaches a place

## Where a people keeps a station, as {place: turn}.
static func stations(f):
 var r = state(f)
 if not r.has("stations"): r.stations = {}
 return r.stations
## What a station is called where it stands: over a world, out in the open beside a star, between the stars, between galaxies.
static func station_name(sim, scale, place):
 if scale != "planetary": return sim.Armada.STATIONS[scale]
 return "Orbital station" if kind(sim, scale, place) not in ["Star", "Belt", "Comet"] else "Deep space station"
static func a_station(sim, scale, place):
 var w = station_name(sim, scale, place).to_lower()
 return ("a " if w[0] == "d" else "an ") + w
static func station_at(f, place): return f.has("realm") and f.realm.get("stations", {}).has(place)
## Whether a place has been looked at by a probe of yours, on its own map.
static func probed(sim, f, scale, place):
 match scale:
  "planetary": return home(sim, place) or f.space.probed.has(place) or place == "Star" and sim.sky_of(place).own
  "stellar": return home(sim, place) or f.stars.probed.has(place)
 return home(sim, place) or f.stars.get("charted", {}).has(place)

static func survey_check(sim, f, s):
 if not sim.Armada.probe(s): return "Only a probe can survey"
 if s.to: return "Still under way"
 if kind(sim, s.scale, s.at) in ["", "Void", "Ruins"]: return "Nothing here to survey"
 if probed(sim, f, s.scale, s.at): return "Already surveyed"
 return ""

## The probe goes down to look and is spent. What it sees shows the place's ground and riches.
static func survey(sim, f, s):
 var why = survey_check(sim, f, s)
 if why: return why
 match s.scale:
  "planetary": f.space.probed[s.at] = true
  "stellar":
   f.stars.probed[s.at] = true
   for b in sim.sky(s.at).bodies: for o in [b] + b.moons: f.space.probed[o.name] = true
  _:
   if not f.stars.has("charted"): f.stars.charted = {}
   f.stars.charted[s.at] = sim.turn
 state(f).fleet.erase(s)
 sim.log_event(f.id, "%s surveyed %s" % [sim.title(s.unit.kind), s.at])
 return ""

static func establish_check(sim, f, s):
 if not sim.Armada.station(s): return "Only a station can be established"
 if s.to: return "Still under way"
 # Over the home world a station has one use: to remake the world below.
 if home(sim, s.at) and s.scale != "planetary": return "Your home needs no station"
 if station_at(f, s.at): return "A station of yours is already here"
 if kind(sim, s.scale, s.at) in ["", "Void", "Ruins"]: return "Nothing here to orbit"
 if kind(sim, s.scale, s.at) != "Star" and not probed(sim, f, s.scale, s.at): return "Send a probe here first"
 if s.scale == "planetary" and s.at == "Star" and sim.sky_of(s.at).own: return "The home star is worked from the home world"
 for o in sim.players: if o.id != f.id and o.id in f.war and sim.Armada.holds(sim, o, s.scale, s.at): return "%s holds this place, and you are at war" % sim.label(o.id)
 return ""

## The station settles into orbit. It is the settlement of that place from now on.
static func establish(sim, f, s):
 var why = establish_check(sim, f, s)
 if why: return why
 stations(f)[s.at] = sim.turn
 if f.id < sim.humans and not f.realm.get("kept", {}).has(s.at): sim.Stewards.far_new(f, s.at)
 state(f).fleet.erase(s)
 sim.log_event(f.id, "%s established at %s" % [station_name(sim, s.scale, s.at), s.at])
 return ""

## How many places of each age a people has settled: worlds, star systems and galaxies.
static func counts(sim, f):
 var worlds = {}
 for k in f.get("space", {}).get("worlds", {}): if f.space.worlds[k].get("habitats", []): worlds[k] = true
 for k in f.get("space", {}).get("sites", {}): if f.space.sites[k] == "Colony": worlds[k] = true
 var systems = {}
 for k in f.get("stars", {}).get("colonies", {}): systems[k] = true
 return {"planets": 1 + worlds.size(), "systems": 1 + systems.size(), "galaxies": 1 + f.get("stars", {}).get("galaxies", {}).size()}

static func build_check(sim, f, k, place):
 var why = plan_check(sim, f, k, place)
 return why if why else dues(sim, f, k, place)

## Whether an order can join the queue. What it costs is paid when its turn comes, so it may wait there for freight.
static func plan_check(sim, f, k, place):
 var row = STRUCTURES[k]
 if kind(sim, row[0], place) not in row[4]: return "Cannot stand here"
 if not sim.has(row[1], f): return "Requires " + row[1]
 var foot = footing(sim, f, row[0], place)
 if foot: return foot
 if Groundworks.on(sim, k, place): return Groundworks.check(sim, f, k, place)
 if k in stands(f, place): return "Already built"
 if state(f).get("yard", []).any(func(j): return j.kind == k and j.place == place): return "Under construction"
 return "Built by %s" % sim.label(taken(sim, k)) if k in WONDERS and taken(sim, k) >= 0 else ""

## What an order takes from the store of its place.
static func bill(sim, k):
 if sim.Armada.weapon(sim, k): return sim.Doom.ARMS[k][2]
 if sim.Armada.HIRE.has(k): return {"Gold": sim.Armada.HIRE[k][0]}
 var row = costs(sim, k)
 var out = {}
 if row[2]: out["Components"] = row[2]
 # A work draws electricity or dark energy each turn instead of paying it once.
 if row[3] and money(row[0]) not in CHARGE: out[money(row[0])] = row[3]
 return out

## What a work draws each turn: electricity in the planetary age, dark energy in the galactic, unless it makes the same itself.
static func draw(k):
 var row = costs(null, k)
 if PROJECTS.has(k): return ceili(row[3] / 4.0) if row[0] == "galactic" else 0
 return 0 if money(row[0]) not in CHARGE or row[5].has(money(row[0])) else ceili(row[3] / 4.0)
## [made, drawn] of either in a turn.
static func lines(sim, f, m): return dark(sim, f) if m == "Dark energy" else grid(sim, f)

## Dark energy a turn, as [made, drawn]. Whatever makes it has to be joined to home by open filaments. A great project of
## the galactic age draws it for as long as it is under way.
static func dark(sim, f):
 if not f.has("realm") or not open(sim, f, "galactic"): return [0, 0]
 var r = f.realm
 var made = 0.0
 var drawn = 0
 var net = network(sim, f)
 for place in r.built:
  if still(sim, f, place): continue
  for k in r.built[place]:
   if STRUCTURES[k][0] != "galactic": continue
   if net.has(node_of(sim, place)): made += STRUCTURES[k][5].get("Dark energy", 0)
   drawn += draw(k)
 for j in r.get("yard", []) + r.work: if j.due >= 0 and PROJECTS.has(j.kind): drawn += draw(j.kind)
 for k in f.stars.get("charted", {}): if net.has(node_of(sim, k)): made += 1.0
 for e in sim.Townships.places(sim, f): if e[0] == "galactic" and net.has(node_of(sim, e[1])): made += sim.Townships.makes(sim, f, e[0], e[1]).get("Dark energy", 0.0)
 return [int(made + sim.Starfolk.yields(sim, f, "Dark energy") + sim.Heavens.yields(sim, f, "Dark energy") + sim.Finds.yields(sim, f, "Dark energy")), drawn]

## Electricity a turn, as [made, drawn]. Collectors and works make it; every other work of the planetary age draws it.
static func grid(sim, f):
 if not f.has("realm") or not sim.Projects.spacefaring(f): return [0, 0]
 var r = f.realm
 var made = 1.0
 var drawn = 0
 for place in r.built:
  if still(sim, f, place): continue
  for k in r.built[place]:
   made += STRUCTURES[k][5].get("Energy", 0)
   if STRUCTURES[k][0] == "planetary": drawn += draw(k)
 # Each sky dome on another world draws 2 a turn.
 for place in f.get("space", {}).get("worlds", {}): drawn += 2 * sim.Terraform.domes(sim, f, place).size()
 made += sim.Townships.yields(sim, f, "Energy") + sim.Starfolk.yields(sim, f, "Energy") + sim.Heavens.yields(sim, f, "Energy") + sim.Finds.yields(sim, f, "Energy")
 for k in sim.Doom.ruins(sim): if sim.Doom.ruin(sim, k) == "Ignited" and sim.Doom.ruins(sim)[k].by == f.id: made += 8
 if sim.turn - r.get("storm", -99) < 3: made = 0.0
 return [int(made), drawn]
## The share of its work a work that draws power can do: all of it while there is enough, less when there is not.
static func powered(sim, f, m = "Energy"):
 var pw = lines(sim, f, m)
 return 1.0 if pw[1] <= pw[0] else float(pw[0]) / pw[1]

## Gold is paid out of the treasury wherever the order is given.
static func till(sim, m, place): return sim.system.bodies[2].name if m == "Gold" else place
static func dues(sim, f, k, place):
 var due = bill(sim, k)
 if PROJECTS.has(k) and draw(k) > purse(sim, f, "Dark energy"): return "Needs %d dark energy a turn to spare, has %d" % [draw(k), int(purse(sim, f, "Dark energy"))]
 for m in due:
  var got = purse(sim, f, m, till(sim, m, place))
  if got < due[m]: return "Needs %d %s, has %d" % [due[m], "spare " + {"Energy": "electricity"}.get(m, m.to_lower()) + " this turn" if m in CHARGE else m.to_lower() + " here", int(got)]
 return ""

static func pay(sim, f, k, place):
 var due = bill(sim, k)
 for m in due: charge(sim, f, m, due[m], till(sim, m, place))

## Money replaces time out here as it does at home, never materials. No wonder and no project can be bought.
static func gold(sim, f, k, part = 1.0): return sim.Money.dear(f, maxi(10, int((20 * term(k) + 8 * bill(sim, k).get("Components", 0)) * part)))
static func any_check(sim, f, k, place, scale): return plan_check(sim, f, k, place) if STRUCTURES.has(k) else (task_check(sim, f, k, place) if PROJECTS.has(k) else ship_check(sim, f, k, place, scale))
static func buy_check(sim, f, k, place, scale):
 if not sim.has("Currency", f): return "Requires Currency"
 if k in WONDERS: return "Wonders cannot be bought"
 if PROJECTS.has(k): return "Projects cannot be bought"
 if sim.Armada.HIRE.has(k): return "Hired in the production list, for gold"
 var why = any_check(sim, f, k, place, scale)
 if why: return why
 if f.stock.get("Gold", 0) < gold(sim, f, k): return "Needs %d gold" % gold(sim, f, k)
 return dues(sim, f, k, place)

static func buy(sim, f, k, place, scale, tile = -1):
 var why = buy_check(sim, f, k, place, scale)
 if why: return why
 f.stock.Gold -= gold(sim, f, k)
 pay(sim, f, k, place)
 raise(sim, f, {"kind": k, "place": place, "since": sim.turn, "due": sim.turn, "scale": scale, "tile": tile})
 moor(sim, f, k)
 return ""

## A craft that was paid for lies at its berth for the turn it was bought. Only hired crews are ready at once.
static func moor(sim, f, k):
 if STRUCTURES.has(k) or PROJECTS.has(k) or sim.Armada.HIRE.has(k): return
 state(f).fleet.back().berth = sim.turn

## Pays off the turns that an order under way still needs.
static func rush_price(sim, f, j): return gold(sim, f, j.kind, clampf(float(j.due - sim.turn) / maxf(1.0, j.due - j.since), 0.1, 1.0))
static func rush(sim, f, j):
 if j.kind in WONDERS or PROJECTS.has(j.kind) or j.due < 0: return "This cannot be bought"
 var n = rush_price(sim, f, j)
 if f.stock.get("Gold", 0) < n: return "Needs %d gold" % n
 f.stock.Gold -= n
 state(f).yard.erase(j)
 raise(sim, f, j)
 moor(sim, f, j.kind)
 start(sim, f, j.place)
 return ""

static func build(sim, f, k, place, tile = -1):
 var why = plan_check(sim, f, k, place)
 return why if why else order(sim, f, k, place, "", tile)

static func order(sim, f, k, place, scale = "", tile = -1):
 var r = state(f)
 if not r.has("yard"): r.yard = []
 r.yard.append({"kind": k, "place": place, "since": -1, "due": -1, "scale": scale if scale else costs(sim, k)[0]})
 # What is built on the ground is the towns' own work, beside whatever the station overhead is busy with.
 if Groundworks.on(sim, k, place):
  r.yard.back().ground = true
  r.yard.back().tile = tile
 start(sim, f, place)
 return ""

static func queue(f, place): return state(f).get("yard", []).filter(func(j): return j.place == place)
## The orders of the station alone, or of the towns on the ground below it. Both are paid out of the same store.
static func lane(f, place, ground): return queue(f, place).filter(func(j): return j.get("ground", false) == ground)
static func costs(sim, k): return STRUCTURES[k] if STRUCTURES.has(k) else (PROJECTS[k] if PROJECTS.has(k) else [sim.Armada.age(sim, k), "", hull(sim, k), 0])

## The first order of a place begins as soon as its store can pay for it.
static func start(sim, f, place): for ground in [false, true]: begin_line(sim, f, place, ground)
static func begin_line(sim, f, place, ground):
 var line = lane(f, place, ground)
 if line.is_empty() or line[0].due >= 0: return
 if dues(sim, f, line[0].kind, place): return
 pay(sim, f, line[0].kind, place)
 line[0].since = sim.turn
 # A governor who knows how to build shortens the work.
 line[0].due = sim.turn + maxi(1, ceili(term(line[0].kind) * (1.0 - sim.Governors.at(sim, f, place, "build%") / 100.0)))

## Struck from the queue. What was paid goes back into the store.
static func cancel(sim, f, j):
 var due = bill(sim, j.kind)
 if j.due >= 0: for m in due: put(sim, f, till(sim, m, j.place), m, due[m])
 state(f).yard.erase(j)
 start(sim, f, j.place)

static func sooner(f, j):
 var y = state(f).yard
 var line = lane(f, j.place, j.get("ground", false))
 var at = line.find(j)
 if at < 2 and line[0].due >= 0 or at < 1: return
 var a = y.find(line[at - 1])
 var b = y.find(j)
 y[a] = j
 y[b] = line[at - 1]

## Turns of work, by size.
static func term(k): return 2 + ceili(STRUCTURES[k][2] / 2.5) if STRUCTURES.has(k) else (PROJECTS[k][5] if PROJECTS.has(k) else (1 if k in ["Belt privateer", "Star corsair", "Void condottiere"] else (2 if k in ["Rail missile", "Nova torpedo", "Void torpedo"] else 4)))

static func raise(sim, f, j):
 var r = state(f)
 if PROJECTS.has(j.kind): return finish(sim, f, j)
 if not STRUCTURES.has(j.kind):
  sim.uid += 1
  var u = {"owner": f.id, "kind": j.kind, "at": f.home, "hp": 100, "mp": 0, "xp": 0, "rank": 0, "force": 1, "supply": -1, "defend": false, "uid": sim.uid, "road": false}
  var scale = j.get("scale", "planetary")
  if scale == "stellar" and sim.galaxy.find(j.place) < 0 or scale == "galactic" and sim.cosmos.find(j.place) < 0: scale = "planetary"
  if sim.Armada.spec(sim, j.kind)[2] > 0:
   for k in SCHOOLS: if has(f, k): u.rank += 1
   u.xp = 9 * u.rank
  r.fleet.append({"unit": u, "at": j.place, "to": "", "since": sim.turn, "due": sim.turn, "scale": scale})
  return sim.log_event(f.id, "%s launched at %s" % [sim.title(j.kind), j.place])
 if not r.built.has(j.place): r.built[j.place] = []
 r.built[j.place].append(j.kind)
 if Groundworks.on(sim, j.kind, j.place): Groundworks.set_down(sim, f, j.kind, j.place, j.get("tile", -1))
 if j.kind in WONDERS: sim.honor(f, 40)
 sim.log_event(f.id, "%s raised at %s" % [j.kind, j.place])

# ---- fleets built, fought and lost out there

static func ships(sim, f, scale = "planetary"): return sim.Armada.roster(sim, f, scale)
static func hull(sim, k): return 1 + ceili(sim.Armada.spec(sim, k)[1] / 45.0)
static func ship_check(sim, f, k, place, scale = "planetary"): return sim.Armada.build_check(sim, f, k, place, scale)
static func ship(sim, f, k, place, scale = "planetary"):
 var why = ship_check(sim, f, k, place, scale)
 if why: return why
 return order(sim, f, k, place, scale)

static func might(sim, f, s): return (power(sim, s) + (sim.rule_bonus(f, "pow") + sim.Faiths.wide(f, "power") if sim.Armada.warship(sim, s) else 0)) * (1.5 if has(f, "Dreadmoon") else 1.0) * (1.0 + 0.1 * s.unit.get("rank", 0))
static func lost(sim, f, s, how):
 state(f).fleet.erase(s)
 sim.log_event(f.id, "%s was lost %s" % [sim.unit_name(s.unit), how])
 return ""

# ---- fire from orbit

static func marks(sim, f, s):
 if s.to or s.scale != "planetary" or kind(sim, "planetary", s.at) != "Home" or sim.Armada.spec(sim, s.unit.kind)[7] != "Space" or not sim.Armada.warship(sim, s): return []
 return sim.cities.filter(func(c): return c.owner in f.war and (c.at in f.seen or "Satellite" in f.projects))
static func fuel(f): return ["", 0] if has(f, "Dreadmoon") else (["Antimatter", 1] if f.stock.get("Antimatter", 0) >= 1 else ["Helium-3", 3])
static func bombard_check(sim, f, s, c):
 if s.get("spent", -1) == sim.turn: return "This fleet has acted this turn"
 if c == null or c not in marks(sim, f, s): return "No enemy city below"
 var e = fuel(f)
 return "Needs 1 antimatter or 3 helium-3" if e[1] and f.stock.get(e[0], 0) < e[1] else ""

static func bombard(sim, f, s, c):
 var why = bombard_check(sim, f, s, c)
 if why: return why
 s.spent = sim.turn
 var e = fuel(f)
 if e[1]: sim.spend(f, e[0], e[1])
 var heavy = e[0] != "Helium-3"
 var g = sim.players[c.owner] if c.owner < sim.players.size() else null
 var covered = g and g.has("realm") and (g.realm.get("guard", false) or sim.Armada.shield(sim, g, s.at) > 0.0)
 if covered:
  s.unit.hp -= 24
  if s.unit.hp <= 0: return lost(sim, f, s, "over " + c.name)
 var part = (0.18 if heavy else 0.08) * (0.4 if covered else 1.0)
 c.hp = maxi(1, c.hp - int((70 if heavy else 40) * (0.4 if covered else 1.0)))
 c.pop = maxi(1, c.pop - int(c.pop * part))
 if c.has("people"): c.people = maxf(0.2, c.people * (1.0 - part))
 c.census = c.pop
 var fell = ""
 if heavy and not covered:
  var can = c.built.filter(func(k): return k not in sim.WONDERS and c.get("sites", {}).get(k, -1) < 0)
  if can:
   fell = can.back()
   c.built.erase(fell)
   c.get("desks", {}).erase(fell)
 sim.work_cache.clear()
 sim.log_event(f.id, "%s bombarded from orbit%s" % [c.name, "   ·   the %s fell" % fell.to_lower() if fell else ""], c.at)
 if g: sim.log_event(g.id, "%s struck %s from orbit" % [sim.label(f.id), c.name], c.at)
 return ""

# ---- worlds that belong to someone else

## The people whose home this star is, unless you have already taken it.
static func natives(sim, f, name):
 if f.stars.colonies.has(name) and sim.Starfolk.row(sim, sim.Starfolk.at(sim, name)) == null: return null
 var q = sim.Aliens.of(sim, name)
 return q if q and not held(sim, f, name) else null
static func garrison(sim, f, q): return maxf(0.0, 30.0 + 26.0 * sim.Aliens.age(sim, q) - state(f).get("hurt", {}).get(q.name, 0.0))

static func assault(sim, f, s):
 var q = natives(sim, f, s.at)
 if q == null: return "No enemy here"
 var r = state(f)
 if not r.has("hurt"): r.hurt = {}
 var them = garrison(sim, f, q)
 var mine = maxf(5.0, might(sim, f, s))
 var c = sim.ties.contacts(f)
 if not c.has(q.name): c[q.name] = {"met": sim.turn, "rel": q.temper, "treaties": [], "pending": []}
 c[q.name].rel = -60
 c[q.name].treaties = []
 r.hurt[q.name] = r.hurt.get(q.name, 0.0) + mine * 0.45
 s.unit.hp -= clampi(int(26.0 * them / mine), 3, 80)
 s.flash = sim.turn
 if s.unit.hp <= 0: return lost(sim, f, s, "against the " + q.name)
 sim.Starfolk.wage(sim, f, q.name)
 if garrison(sim, f, q) > 0.0:
  sim.log_event(f.id, "Assault on the %s   ·   %d strength left" % [q.name, garrison(sim, f, q)])
  return ""
 f.stars.colonies[s.at] = sim.turn
 r.claims[s.at] = sim.turn
 sim.honor(f, 30)
 sim.log_event(f.id, "%s fell   ·   the %s live under your rule" % [s.at, q.name])
 return ""

# ---- how the computer peoples live out here

## The computer peoples send probes ahead, then stations, and settlers only where a station of theirs stands.
const HOMES = {"planetary": 0, "stellar": 1, "galactic": 2}
static func home_of(sim, scale): return [sim.system.bodies[2].name, sim.galaxy.systems[sim.galaxy.home].name, "Home galaxy"][HOMES[scale]]
static func frontier(sim, f):
 var r = state(f)
 var A = sim.Armada
 for s in r.fleet.duplicate():
  if s.to or not (A.probe(s) or A.station(s)): continue
  if A.probe(s):
   if survey_check(sim, f, s) == "":
    survey(sim, f, s)
    continue
   var fresh = A.places(sim, s.scale, s.at).filter(func(k): return not probed(sim, f, s.scale, k) and kind(sim, s.scale, k) not in ["", "Void", "Ruins", "Star"] and not r.fleet.any(func(x): return x != s and A.probe(x) and A.goal_of(x) == k) and send_check(sim, f, s, k) == "")
   if fresh: send(sim, f, s, fresh[(sim.turn + s.unit.uid) % fresh.size()])
  else:
   if not home(sim, s.at) and probed(sim, f, s.scale, s.at) and establish_check(sim, f, s) == "":
    establish(sim, f, s)
    continue
   var good = ["Terrestrial", "Moon", "Belt", "Gas giant"] if s.scale == "planetary" else []
   var spots = A.places(sim, s.scale, s.at).filter(func(k): return not home(sim, k) and probed(sim, f, s.scale, k) and not station_at(f, k) and (good.is_empty() or kind(sim, s.scale, k) in good) and send_check(sim, f, s, k) == "")
   if spots: send(sim, f, s, spots[(sim.turn + s.unit.uid) % spots.size()])
 if (sim.turn + f.id) % 4: return
 for scale in ["planetary", "stellar", "galactic"]:
  if not open(sim, f, scale): continue
  var hub = home_of(sim, scale)
  if queue(f, hub).size() > 1: continue
  var craft = r.fleet.filter(func(x): return x.scale == scale)
  var mine = stations(f).keys().filter(func(k): return (A.places(sim, scale, hub).has(k)))
  var kind_ = ""
  if not craft.any(A.probe) and sim.has(A.spec(sim, A.PROBES[scale])[0], f): kind_ = A.newest(sim, f, "Probe", scale)
  elif not craft.any(A.station) and mine.size() < [4, 4, 2][HOMES[scale]] and sim.has(A.spec(sim, A.STATIONS[scale])[0], f): kind_ = A.newest(sim, f, "Station", scale)
  if kind_ and ship_check(sim, f, kind_, hub, scale) == "" and not queue(f, hub).any(func(j): return j.kind == kind_): order(sim, f, kind_, hub, scale)

static func think(sim, f):
 var r = state(f)
 frontier(sim, f)
 sim.Doom.think(sim, f)
 # Settlers go where there is ground to stand on and nobody has come yet.
 for s in r.fleet.duplicate():
  if not settler(s) or s.to or s.scale != "planetary": continue
  if not home(sim, s.at) and sim.settle_check(s) == "":
   sim.settle_world(s, 12 + hash([s.at, sim.turn]) % 200)
   continue
  for b in sim.system.bodies: for o in [b] + b.moons:
   if not s.to and not home(sim, o.name) and f.space.probed.has(o.name) and kind(sim, "planetary", o.name) in ["Terrestrial", "Moon"] and sim.settle_check({"at": o.name, "to": "", "scale": "planetary"}) == "" and not sim.settled(f, o.name): send(sim, f, s, o.name)
 for s in r.fleet.duplicate():
  if s.to: continue
  if sim.Armada.weapon(sim, s.unit.kind) or settler(s) or trader(s): continue
  if s.scale != "planetary": continue
  var near = sim.Armada.hostile(sim, f, s).filter(func(k): return sim.Armada.strike_check(sim, f, s, k) == "") if f.war else []
  if near and might(sim, f, s) > 20.0: sim.Armada.strike(sim, f, s, near[0])
  elif sim.Descent.think(sim, f, s): continue
  elif marks(sim, f, s) and bombard_check(sim, f, s, marks(sim, f, s)[0]) == "": bombard(sim, f, s, marks(sim, f, s)[0])
  elif s.scale == "planetary" and f.war and purse(sim, f, "Energy") > 3 and s.unit.hp > 50:
   # To where an enemy stands, or home to guard the sky.
   var goal = ""
   for id in f.war:
    if id >= sim.players.size() or not sim.players[id].has("realm"): continue
    for x in sim.players[id].realm.fleet: if x.scale == "planetary" and not x.to and sim.sky_of(x.at).own: goal = x.at
    if goal == "": for p in sim.players[id].realm.built: if kind(sim, "planetary", p) != "" and sim.sky_of(p).own and p != "Star": goal = p
   if goal and goal != s.at: send(sim, f, s, goal, true)
 sim.Armada.think(sim, f)
 if (sim.turn + f.id) % 3: return
 # Merchants carry supplies out and ores home, wherever they are wanted most.
 for s in r.fleet:
  if not trader(s) or s.to or s.has("route"): continue
  var best = ""
  var most = 0
  for k in markets(sim, f, s):
   if route_check(sim, f, s, k): continue
   var n = 0
   for e in [cargo(sim, f, s.at, k), cargo(sim, f, k, s.at)]: for m in e: n += e[m]
   if r.fleet.any(func(x): return x.has("route") and x.route.b == k): n = 0
   if n > most:
    most = n
    best = k
  if best: open_route(sim, f, s, best)
 if Groundworks.think(sim, f): return
 var spare = f.stock.get("Components", 0)
 if spare < 3: return
 if sim.has("Engineered Biospheres", f) and sim.turn % 9 == f.id % 9 and f.space.sites.values().count("Colony") < 4 and not r.fleet.any(settler) and not queue(f, sim.system.bodies[2].name).any(func(j): return sim.Armada.class_of(j.kind) == "Settler"):
  order(sim, f, sim.Armada.newest(sim, f, "Settler"), sim.system.bodies[2].name)
  return
 for k in STRUCTURES:
  var row = STRUCTURES[k]
  if row[0] != "planetary" or not sim.has(row[1], f) or spare < row[2] + 2: continue
  for place in ["Star", sim.system.bodies[2].name, "Moon", sim.system.part("Belt"), sim.system.part("Titanus"), sim.system.part("Glacier")]:
   if Groundworks.on(sim, k, place): continue
   var why = build_check(sim, f, k, place)
   if why == "":
    build(sim, f, k, place)
    return
   # A merchant goes ahead of the builders.
   if why.begins_with("Needs") and not home(sim, place):
    var hub = sim.system.bodies[2].name
    if r.fleet.filter(trader).size() < 2 and not queue(f, hub).any(func(j): return sim.Armada.class_of(j.kind) == "Merchant"): order(sim, f, sim.Armada.newest(sim, f, "Merchant"), hub)
    return
 if r.fleet.filter(func(s): return s.scale == "planetary" and sim.Armada.warship(sim, s)).size() < 3: for place in r.built: if "Orbital shipyard" in r.built[place]:
  # One of the three best it knows, so that a fleet has more than one kind of ship in it.
  var kinds = ships(sim, f).filter(func(k): return sim.Armada.spec(sim, k)[2] > 0 and not sim.Armada.HIRE.has(k))
  var pick = kinds[maxi(0, kinds.size() - 1 - (sim.turn + f.id) % 3)] if kinds else ""
  if pick and spare >= hull(sim, pick) + 2 and ship_check(sim, f, pick, place) == "" and queue(f, place).is_empty() and home(sim, place): ship(sim, f, pick, place)
 # In war, gold buys what the yards cannot lay down in time.
 if f.war and sim.has(sim.Armada.spec(sim, "Belt privateer")[0], f) and f.stock.get("Gold", 0) > 180 and r.fleet.filter(func(s): return sim.Armada.HIRE.has(s.unit.kind)).size() < 2 and queue(f, sim.system.bodies[2].name).is_empty(): ship(sim, f, sim.Armada.newest(sim, f, "Mercenary"), sim.system.bodies[2].name)


static func project_check(sim, f, k, place):
 var why = task_check(sim, f, k, place)
 return why if why else dues(sim, f, k, place)

static func task_check(sim, f, k, place):
 var row = PROJECTS[k]
 if kind(sim, row[0], place) not in row[4]: return "Cannot be done here"
 if not sim.has(row[1], f): return "Requires " + row[1]
 var foot = footing(sim, f, row[0], place)
 if foot: return foot
 if not row[8] and k in state(f).done: return "Already done"
 if (state(f).work + state(f).get("yard", [])).any(func(w): return w.kind == k and (w.place == place or not row[8])): return "Under way"
 if k == "Lantern" and node_of(sim, place) not in state(f).hush: return "The Hush is not here"
 return ""

static func begin(sim, f, k, place):
 var why = task_check(sim, f, k, place)
 return why if why else order(sim, f, k, place)

static func finish(sim, f, w):
 var r = state(f)
 var row = PROJECTS[w.kind]
 if w.kind not in r.done: r.done.append(w.kind)
 for g in row[6]:
  var n = row[6][g]
  match g:
   "culture": sim.honor(f, n)
   "growth": for c in sim.towns(f.id): c.food += n
   "guard", "rekindle", "peace": r[g] = true
   "fair": for c in sim.ties.contacts(f).values(): c.rel += n
   "seed": sim.galaxy.systems[sim.galaxy.find(w.place)].habitable += 1
   "dispel": r.hush.erase(node_of(sim, w.place))
   "ignite": sim.Doom.ruins(sim)[w.place] = {"kind": "Ignited", "turn": sim.turn, "by": f.id}
   "forge": sim.Doom.ruins(sim).erase(w.place)
   "birth":
    sim.Doom.ruins(sim)[w.place] = {"kind": "Star", "turn": sim.turn, "by": f.id, "worlds": 5, "habitable": 2}
    sim.Doom.mend(sim, w.place)
   "survey":
    if row[0] == "planetary": for b in sim.system.bodies: for o in [b] + b.moons: f.space.probed[o.name] = true
    else: for i in sim.galaxy.systems.size(): if sim.galaxy.distance(i) < 12000.0: f.stars.probed[sim.galaxy.systems[i].name] = true
   _: sim.gain(f, g, n)
 if w.kind == "Great peace": for c in sim.ties.contacts(f).values(): c.rel += 10
 if w.kind == "Rekindling": r.hush = []
 sim.log_event(f.id, "%s complete   ·   %s" % [w.kind, row[7]])

# ---- planetary: fleets and moving worlds

## Craft can always climb. Anything else rides a heavy lifter.
static func orbit_check(sim, f, u):
 if not sim.Projects.spacefaring(f): return sim.Projects.waits(f)
 if sim.UNITS[u.kind][7] != "Space" and not sim.has("Reusable Heavy-Lift Spacecraft", f): return "Requires Reusable Heavy-Lift Spacecraft"
 if sim.UNITS[u.kind][7] == "Sea": return "Ships of the sea stay at sea"
 if u.mp <= 0: return "Needs movement"
 var c = sim.city_at(u.at)
 if not (c and c.owner == f.id) and sim.world.tiles[u.at].improvement != sim.Projects.PAD and sim.UNITS[u.kind][7] != "Space": return "Lift off from a city or a launch pad"
 if sim.UNITS[u.kind][7] != "Space" and not has(f, "Space elevator") and f.stock.get("Components", 0) < 1: return "Needs 1 component"
 return ""

static func orbit(sim, f, u):
 var why = orbit_check(sim, f, u)
 if why: return why
 if sim.UNITS[u.kind][7] != "Space" and not has(f, "Space elevator"): sim.spend(f, "Components", 1)
 sim.units.erase(u)
 sim.Descent.leave(sim, f, u)
 if u.hp <= 0: return ""
 state(f).fleet.append({"unit": u, "at": sim.system.bodies[2].name, "to": "", "since": sim.turn, "due": sim.turn, "scale": "planetary"})
 sim.log_event(f.id, "%s reached orbit" % sim.unit_name(u))
 return ""

static func land_check(sim, f, s):
 if s.to: return "Still under way"
 if s.scale != "planetary" or kind(sim, "planetary", s.at) != "Home": return "Return to your home world first"
 return "" if landing(sim, f, s) >= 0 else "No open ground near your cities"

static func landing(sim, f, s):
 for c in sim.towns(f.id):
  for i in [c.at] + sim.world.tiles[c.at].adj:
   if not sim.world.tiles[i].water and not sim.units.any(func(o): return o.at == i): return i
 return -1

static func land(sim, f, s):
 var why = land_check(sim, f, s)
 if why: return why
 s.unit.at = landing(sim, f, s)
 s.unit.mp = 0
 sim.units.append(s.unit)
 state(f).fleet.erase(s)
 sim.refresh_vision(f)
 return ""

static func speed(sim, s): return maxi(4, sim.Armada.spec(sim, s.unit.kind)[4])
static func power(sim, s): return sim.Armada.spec(sim, s.unit.kind)[2] * s.unit.hp / 100.0 * sim.Siege.weight(s.unit)

static func trip(sim, f, s, place):
 var path = sim.Armada.way(sim, f, s, place)
 return path.back()[1] if path else 0

static func fare(s): return {"planetary": 1, "stellar": 2, "galactic": 3}[s.scale]
static func send_check(sim, f, s, place): return sim.Armada.send_check(sim, f, s, place)
static func send(sim, f, s, place, strike = false): return sim.Armada.send(sim, f, s, place, strike)
static func shift(sim, f, s, up = null): return sim.Armada.shift(sim, f, s, s.scale == "planetary" if up == null else up)

static func fleet_at(f, scale, place): return state(f).fleet.filter(func(s): return s.scale == scale and s.at == place and not s.to)

# ---- stellar: claims

static func held(sim, f, place): return place == sim.galaxy.systems[sim.galaxy.home].name or state(f).claims.has(place) or f.stars.colonies.has(place) or station_at(f, place)

static func in_reach(sim, f, place):
 var gx = sim.galaxy
 var here = gx.systems[gx.find(place)].pos
 if here.distance_to(gx.systems[gx.home].pos) <= REACH: return true
 # In another galaxy the first claim is staked near its heart, or beside any star where a gate already stands.
 var far = gx.place_of(place)
 if far != "Home galaxy" and f.stars.get("charted", {}).has(far) and here.distance_to(gx.middle_of(far)) <= 1.6 * REACH: return true
 for k in state(f).built: if "Relay" in state(f).built[k] or "Star gate" in state(f).built[k]: if gx.systems[gx.find(k)].pos.distance_to(here) <= REACH: return true
 return false

static func claim_cost(f): return 2 + state(f).claims.size()
static func claim_check(sim, f, place):
 if held(sim, f, place): return "Already yours"
 if not f.stars.probed.has(place): return "Survey it first"
 if not in_reach(sim, f, place): return "Out of reach. Build a relay nearer"
 for o in sim.players: if o.id != f.id and sim.Armada.holds(sim, o, "stellar", place): return "Held by " + sim.label(o.id)
 var c = claim_cost(f)
 if purse(sim, f, "Antimatter") < c: return "Needs %d antimatter at home" % c
 return ""

static func claim(sim, f, place):
 var why = claim_check(sim, f, place)
 if why: return why
 charge(sim, f, "Antimatter", claim_cost(f))
 state(f).claims[place] = sim.turn
 var q = sim.galaxy.polity_of(sim.galaxy.find(place))
 if q and sim.ties.contacts(f).has(q.name) and "Non-aggression" not in sim.ties.contacts(f)[q.name].treaties: sim.ties.contacts(f)[q.name].rel -= 8
 sim.log_event(f.id, "Claimed the %s system" % place)
 return ""

# ---- galactic: filaments

static func node_of(sim, place):
 var i = sim.cosmos.find(place)
 var best = 0
 for k in sim.cosmos.nodes.size(): if sim.cosmos.nodes[k].distance_to(sim.cosmos.galaxies[i].pos) < sim.cosmos.nodes[best].distance_to(sim.cosmos.galaxies[i].pos): best = k
 return best

static func gates(sim, f):
 var out = {0: true}
 for k in state(f).built: if "Filament gate" in state(f).built[k]: out[node_of(sim, k)] = true
 return out

## Clusters joined to home by open filaments. A gate opens its own cluster and every filament leading from it.
static func network(sim, f):
 var r = state(f)
 var g = gates(sim, f)
 var seen = {0: true}
 var todo = [0]
 while todo:
  var a = todo.pop_back()
  for e in sim.cosmos.filaments:
   var b = e[1] if e[0] == a else (e[0] if e[1] == a else -1)
   if b < 0 or seen.has(b) or b in r.hush or not (g.has(a) or g.has(b)): continue
   seen[b] = true
   if g.has(b): todo.append(b)
 return seen

static func beacons(sim, f):
 var out = {0: true}
 for k in state(f).built: if "Beacon" in state(f).built[k]: out[node_of(sim, k)] = true
 for k in state(f).built: if "Cosmic loom" in state(f).built[k]:
  var ring_ = [node_of(sim, k)]
  for n in 2: for e in sim.cosmos.filaments: for x in [[e[0], e[1]], [e[1], e[0]]]: if x[0] in ring_ and x[1] not in ring_ and (n or x[0] == ring_[0]): ring_.append(x[1])
  for j in ring_: out[j] = true
 return out

# ---- turns

## What the realms send home, credited to the capital: "food", "prod" or "sch". Works short of power do less.
static func yields(sim, f, key):
 if not f.has("realm"): return 0
 var total = 0
 var net = null
 var share = {}
 for place in f.realm.built:
  if still(sim, f, place): continue
  for k in f.realm.built[place]:
   var n = STRUCTURES[k][5].get(key, 0)
   if n and draw(k) > 0:
    var m = money(STRUCTURES[k][0])
    if not share.has(m): share[m] = powered(sim, f, m)
    n = n * share[m]
   if n and STRUCTURES[k][0] == "galactic":
    if net == null: net = network(sim, f)
    if not net.has(node_of(sim, place)): n = 0
   total += n
 return total + sim.Townships.yields(sim, f, key) + sim.Starfolk.yields(sim, f, key) + sim.Heavens.yields(sim, f, key) + sim.Finds.yields(sim, f, key)

static func income(sim, f):
 var out = {"Energy": 0.0, "Antimatter": 0.0, "Dark energy": 0.0}
 var r = state(f)
 out.Antimatter += yields(sim, f, "Antimatter")
 for m in CHARGE:
  var pw = lines(sim, f, m)
  out[m] = pw[0] - pw[1]
 if open(sim, f, "stellar"): out.Antimatter += 1.0 + 0.5 * (r.claims.size() + r.get("stations", {}).keys().filter(func(k): return sim.galaxy.find(k) >= 0).size())
 return out

static func turn(sim, f):
 if not sim.Projects.stargazing(f): return
 var r = state(f)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, f.id, "realms"])
 var here = sim.system.bodies[2].name
 # What older games left lying at the home star comes home.
 var left = r.get("stores", {}).get("Star", {})
 if left:
  r.stores.erase("Star")
  for m in left: put(sim, f, here, m, left[m])
 if open(sim, f, "stellar"):
  put(sim, f, here, "Antimatter", 1.0)
  for k in r.claims.keys() + r.get("stations", {}).keys(): if sim.galaxy.find(k) >= 0 and not r.raid.has(k): put(sim, f, k, "Antimatter", 0.5)
 var net = network(sim, f) if open(sim, f, "galactic") else {}
 # What each work can do with the power there is, worked out once for the turn.
 var share = {}
 for m in CHARGE: share[m] = powered(sim, f, m)
 # What a work makes lies where it stands. Only filaments carry by themselves.
 for place in r.built: if not still(sim, f, place): for k in r.built[place]: for g in STRUCTURES[k][5]:
  if g in ["food", "prod", "sch"] + CHARGE: continue
  var far = STRUCTURES[k][0] == "galactic"
  if far and not net.has(node_of(sim, place)): continue
  var n = STRUCTURES[k][5][g] * (share[money(STRUCTURES[k][0])] if draw(k) > 0 else 1.0)
  if g == "Gold": sim.gain(f, "Gold", roundi(n))
  elif g == "culture": sim.honor(f, roundi(n))
  else: put(sim, f, here if far else place, g, n)
 sim.Townships.turn(sim, f)
 sim.Heavens.turn(sim, f)
 sim.Finds.turn(sim, f)
 sim.Starfolk.pay(sim, f)
 carry(sim, f)
 sim.engineer_turn(f)
 for j in r.get("yard", []).duplicate():
  if j.due < 0: start(sim, f, j.place)
  if j.due < 0 or sim.turn < j.due: continue
  r.yard.erase(j)
  raise(sim, f, j)
  start(sim, f, j.place)
 # Hired crews are paid first, and nobody fights on for nothing.
 for s in r.fleet.duplicate():
  if not sim.Armada.HIRE.has(s.unit.kind): continue
  var pay_ = sim.Armada.HIRE[s.unit.kind][1]
  if f.stock.get("Gold", 0) >= pay_: f.stock.Gold -= pay_
  else:
   r.fleet.erase(s)
   sim.log_event(f.id, "%s left your service unpaid" % sim.unit_name(s.unit))
 # A shipyard mends what lies beside it, and rest does the same more slowly.
 for s in r.fleet: if not s.to and s.get("flash", -9) < sim.turn - 1: s.unit.hp = mini(100, s.unit.hp + (25 if sim.Armada.YARD[s.scale] in stands(f, s.at) else 8) + sim.Armada.tended(sim, f, s))
 for s in r.fleet.duplicate():
  if not s.to or s.has("route") or sim.turn < s.due: continue
  sim.Armada.arrive(sim, f, s)
 for w in r.work.duplicate():
  if sim.turn < w.due: continue
  r.work.erase(w)
  finish(sim, f, w)
 # The star flares, and collectors go dark for three turns.
 if rng.randf() < 0.04 and not has(f, "Radiation shield") and has(f, "Solar collector"):
  r.storm = sim.turn
  sim.log_event(f.id, "A solar storm struck   ·   no energy for 3 turns")
 raids(sim, f, r, rng)
 sim.Descent.watch(sim, f)
 hush(sim, f, r, rng)

## Raiders hold a claimed system until a fleet or a bastion throws them out. Nothing there works meanwhile.
static func raids(sim, f, r, rng):
 for place in r.raid.keys():
  var force = 0.0
  # Corsairs may hold a world, not only a star.
  var here = fleet_at(f, "stellar", place) + fleet_at(f, "planetary", place)
  for s in here: force += power(sim, s)
  if force <= 0.0: continue
  r.raid[place] -= force
  for s in here: s.unit.hp = maxi(10, s.unit.hp - 12)
  if r.raid[place] > 0.0: continue
  r.raid.erase(place)
  put(sim, f, place, "Antimatter", 6)
  sim.honor(f, 6)
  sim.log_event(f.id, "Raiders driven from %s   ·   +6 antimatter" % place)
 if r.get("peace", false) or r.claims.size() < 2 or rng.randf() > 0.07: return
 var open_to = r.claims.keys().filter(func(k): return "Bastion" not in stands(f, k) and not r.raid.has(k))
 if open_to.is_empty(): return
 var k = open_to[rng.randi() % open_to.size()]
 r.raid[k] = 80.0 + 12.0 * r.claims.size()
 var foe = sim.ties.contacts(f).keys().filter(func(n): return sim.ties.contacts(f)[n].rel < -20 and sim.galaxy.polity(n) and sim.Aliens.starfaring(sim, sim.galaxy.polity(n)))
 sim.log_event(f.id, "%s seized %s. Send a fleet" % ["The " + foe[0] if foe else "Raiders", k])

## The Hush creeps along filaments from the far side of the web and closes one cluster after another.
static func hush(sim, f, r, rng):
 if r.get("rekindle", false) or f.stars.get("charted", {}).size() < 2 or sim.turn % 6: return
 var safe = beacons(sim, f)
 var cs = sim.cosmos
 if r.hush.is_empty():
  var far = 1
  for k in cs.nodes.size(): if cs.nodes[k].length() > cs.nodes[far].length(): far = k
  if not safe.has(far):
   r.hush.append(far)
   sim.log_event(f.id, "A cluster at the edge of the web has gone silent. The Hush has begun")
  return
 var next = {}
 for e in cs.filaments:
  for x in [[e[0], e[1]], [e[1], e[0]]]: if x[0] in r.hush and x[1] not in r.hush and not safe.has(x[1]): next[x[1]] = true
 if next.is_empty(): return
 var k = next.keys()[rng.randi() % next.size()]
 r.hush.append(k)
 if network(sim, f).size() < 2 or gates(sim, f).has(k): sim.log_event(f.id, "The Hush closed a cluster you had opened")
