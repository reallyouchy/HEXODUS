extends RefCounted
## What waits to be found out there. A few places hold something for whoever comes first, as a forager finds things on the
## ground, and here and there stands a marvel that no one made.

## name: [what comes of it, sign, words]
const FINDS = {
"Derelict ship": [{"ship": 1}, "station", "An old warship, dark but whole. Your crew brings it back to life"],
"Silent archive": [{"study": 60}, "library", "Shelves of light in an empty station. Your scholars copy all they can"],
"Frozen seeds": [{"growth": 4}, "tree", "A vault of seeds from a world that is gone. Every city gains food"],
"Battlefield": [{"Components": 6}, "helmet", "Wrecks of a war nobody remembers. The parts still fit"],
"Refugees": [{"folk": 1}, "settler", "People adrift for three generations. They ask for a home"],
"Star charts": [{"survey": 1}, "compass", "A pilot's charts of every place nearby"],
"Treasure fleet": [{"Gold": 60}, "market", "Holds full of coin that somebody never came back for"],
"Strange matter": [{"Antimatter": 6}, "halo", "It weighs too much for its size. The engineers are delighted"],
"Waking machine": [{"harm": 35}, "eye", "It was not dead. It fired once before it broke apart"],
"Old gate": [{"gate": 1}, "torii", "A ring built by nobody you know. It still turns"]}
## name: [age, kinds of place, what it gives a turn to whoever holds it, sign, colour, words]
const MARVELS = {
"The Everstorm": ["planetary", ["Gas giant"], {"Energy": 3, "culture": 1}, "surf", "ffb080", "One storm that has blown since before there were eyes to see it"],
"Glass canyons": ["planetary", ["Terrestrial", "Moon"], {"sch": 3, "Gold": 2}, "peak", "c0f0ff", "A sea of sand, melted once and cooled in waves"],
"The Fountain": ["planetary", ["Ice giant", "Dwarf", "Comet"], {"food": 3, "Helium-3": 1}, "tide", "a0e8ff", "Water thrown a hundred miles high, falling back as snow"],
"Pillars of dawn": ["stellar", ["Nebula"], {"culture": 5, "sch": 3}, "candles", "ffb0c0", "Towers of gas ten light years tall, with new stars at their tips"],
"The Dancers": ["stellar", ["Binary"], {"Energy": 6, "sch": 3}, "yinyang", "ffe0a0", "Two suns so close that they share one skin"],
"Diamond heart": ["stellar", ["Neutron star"], {"Gold": 10}, "masks", "e0f8ff", "A dead star cooled into a single crystal"],
"The Well": ["stellar", ["Black hole"], {"sch": 9}, "orbit", "ff9a50", "A black hole so still that light goes round it twice before it leaves"],
"Seven sisters": ["stellar", ["Star cluster"], {"culture": 4, "Gold": 4}, "sunwheel", "b0c8ff", "Seven blue suns that every people out here has a story about"],
"World of oceans": ["stellar", ["Star"], {"food": 8}, "shipline", "70c0ff", "A world without a shore, and something singing under it"],
"The Twilight World": ["stellar", ["Star"], {"food": 5, "culture": 3}, "../starry/twilight", "ffb27a", "One face burns and one is ice. Between them a green ring goes all the way round, under a sun that never sets"],
"The Rose": ["galactic", ["Galaxy"], {"culture": 8, "Dark energy": 2}, "lotus", "ff90b0", "Two galaxies in one embrace, opened like a flower"],
"The Lantern field": ["galactic", ["Galaxy"], {"sch": 12}, "lamp", "ffe8a0", "A thousand quasars that flicker in step"],
"The Cold Eye": ["galactic", ["Galaxy"], {"Dark energy": 4}, "eye", "90b0ff", "An empty ring of stars around nothing at all"]}

static func taken(sim):
 if not sim.options.has("finds"): sim.options.finds = {}
 return sim.options.finds

## Where each marvel stands. The same for everyone in a game, and never at home.
static func marvels(sim):
 if sim.options.has("marvels") and sim.options.marvels.get("seed", -1) == sim.world.world_seed: return sim.options.marvels.at
 var out = {}
 var rng = sim.Aliens.rng(sim, "marvels")
 for k in MARVELS:
  var row = MARVELS[k]
  var all = []
  match row[0]:
   "planetary": all = sim.Armada.bodies(sim.system)
   "stellar": all = sim.galaxy.inside("Home galaxy").map(func(s): return s.name)
   _: all = sim.cosmos.galaxies.map(func(g): return g.name)
  all = all.filter(func(p): return sim.Realms.kind(sim, row[0], p) in row[1] and not sim.Realms.home(sim, p) and not out.has(p) and sim.Aliens.of(sim, p) == null)
  # It stands where such a world is, and there is always one.
  if k == "The Twilight World":
   var near = all.filter(func(p): return sim.sky(p) != null and sim.sky(p).bodies.any(func(b): return b.get("nature", {}).get("ring", false)))
   if near: all = near
  if all: out[all[rng.randi() % all.size()]] = k
 sim.options.marvels = {"seed": sim.world.world_seed, "at": out}
 return out
static func marvel(sim, place): return marvels(sim).get(place, "")

static func at(sim, scale, place):
 if taken(sim).has(place) or sim.Realms.home(sim, place) or sim.Starfolk.at(sim, place): return ""
 var n = absi(hash([sim.world.world_seed, place, "find"]))
 var odds = {"planetary": 5, "stellar": 6, "galactic": 5}[scale]
 if n % odds: return ""
 var bag = FINDS.keys().filter(func(k): return k != "Old gate" or scale == "stellar")
 return bag[(n / odds) % bag.size()]

## The first craft to come finds what is there. Returns what was found, for the news of it.
static func open(sim, f, s):
 var place = s.at
 if marvel(sim, place) and place not in f.realm.get("marveled", []):
  f.realm.marveled = f.realm.get("marveled", []) + [place]
  sim.honor(f, 15)
  sim.log_event(f.id, "%s   ·   %s. +15 influence" % [marvel(sim, place), MARVELS[marvel(sim, place)][5]])
 var k = at(sim, s.scale, place)
 if k == "": return ""
 taken(sim)[place] = f.id
 var got = FINDS[k][0]
 # A scout knows what to look for.
 var much = 1.5 if sim.Armada.role(s.unit.kind) == "Scout" else 1.0
 for g in got:
  match g:
   "ship": sim.Realms.raise(sim, f, {"kind": {"planetary": "Orbital interceptor", "stellar": "Escort corvette", "galactic": "Phase skirmisher"}[s.scale], "place": place, "since": sim.turn, "due": sim.turn, "scale": s.scale})
   "study": if f.target != "" and f.target not in f.tech: f.study[f.target] = f.get("study", {}).get(f.target, 0.0) + got[g] * much
   "growth": for c in sim.towns(f.id): c.food += got[g] * much
   "folk": sim.Realms.raise(sim, f, {"kind": "Settler", "place": place, "since": sim.turn, "due": sim.turn, "scale": s.scale})
   "survey":
    var near = sim.Armada.places(sim, s.scale, place)
    near.sort_custom(func(a, b): return sim.Armada.where(sim, s.scale, a).distance_to(sim.Armada.where(sim, s.scale, place)) < sim.Armada.where(sim, s.scale, b).distance_to(sim.Armada.where(sim, s.scale, place)))
    for p in near.slice(0, 9):
     match s.scale:
      "planetary": f.space.probed[p] = true
      "stellar": f.stars.probed[p] = true
      _: if p != "Home galaxy" and not f.stars.charted.has(p): f.stars.charted[p] = sim.turn
   "harm": s.unit.hp = maxi(5, s.unit.hp - got[g])
   "gate":
    var b = sim.Realms.state(f).built
    if not b.has(place): b[place] = []
    if "Star gate" not in b[place]: b[place].append("Star gate")
   _: sim.Realms.put(sim, f, "Home galaxy", g, int(got[g] * much))
 sim.log_event(f.id, "%s at %s   ·   %s" % [k, place, FINDS[k][2]])
 return k

## Marvels in places you hold or have built on.
static func mine(sim, f):
 if not f.has("realm"): return []
 return marvels(sim).keys().filter(func(p): return sim.Realms.stands(f, p) or sim.Armada.holds(sim, f, MARVELS[marvels(sim)[p]][0], p))
static func yields(sim, f, key):
 var n = 0
 for p in mine(sim, f): n += MARVELS[marvels(sim)[p]][2].get(key, 0)
 return n
static func turn(sim, f):
 for p in mine(sim, f):
  var got = MARVELS[marvels(sim)[p]][2]
  for g in got:
   if g in ["food", "prod", "sch"]: continue
   if g == "culture": sim.honor(f, got[g])
   else: sim.Realms.put(sim, f, "Home galaxy", g, got[g])
