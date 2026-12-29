extends RefCounted
## Each people's two colours. The first is what they are known by on the map; the second lies behind their crest and runs
## beside the first along their borders. Both can be changed on the page of players.
const SECOND = ["1c5fb8", "3a1f6e", "1f6b4a", "2a3f8f", "7a3b1c", "f2c14e", "0f3d7a", "a3262e", "e8b83a", "b5202c", "7a1f1f", "2b2b6e", "1d6e50", "e6bd4a", "1f5fa8", "c9322e", "b3202c", "5a2f16", "f0f0f4", "b3283a", "e8cf60", "1c6b46", "f2efe4", "1e7a56", "2450a8", "b03a34", "e3c24a", "c23a4a", "f1dfa6", "2f5e3a", "8c1f28", "f0c850", "f2f2f2", "a82436", "f0ece0", "6b3a1e", "ecd9a0", "d8b25a", "f0c648", "7a2f2a", "1f2a33", "3c4f86", "1f6f7e", "f3efe0", "f0dfb0", "e2c24c", "f0cc58", "e8c23c", "f0e0b8", "f6d23c", "b8482f", "b0262e", "1c4a9a", "f4f2e6", "f0d9a8", "c8303a", "f0d070", "1d3f7a", "b01f2e", "7a2050", "f0d060", "f2ead8", "f2f2f2", "2c6a3c", "2458a8", "f2f2f0", "a8242e", "e8c040", "c02c34", "f0d080", "1f7048"]
## City states wear the colour of their archetype over black (archetypes.gd). Barbarians are red and black.
const BLACK = Color("15161c")
const RED = Color("d8281f")
const Archetypes = preload("res://src/archetypes.gd")
## One sign for every city state and one for all barbarians, where a people shows its crest.
const STATE = "../production/city_state"
const HORDES = "../production/barbarian"
## The colours to choose from.
const SWATCHES = ["f4f0e6", "b9c0c8", "6f7884", "2b2e36", "d0342c", "8c1f28", "f0713c", "b8602c", "f0a838", "f3cf4a", "c9d850", "7a9a34", "3fae58", "1f6b46", "41dbc1", "1f8a94", "5fb6ff", "2f78d0", "24418f", "7d6ff0", "5a2f8c", "b77af0", "e07ac8", "a02c6a", "e89aa8", "8a5a3a"]

static func camp(sim, id):
 var q = id - sim.players.size()
 return q >= 0 and q < sim.posts.size() and sim.posts[q].type == "Warden"

static func main(sim, id):
 if id < 0: return Color("d9c9a0")
 if id < sim.players.size(): return sim.hue(sim.players[id])
 return RED if camp(sim, id) else state(sim, id)

## The colour of a city state, by its archetype. A free city has none and stays pale.
static func state(sim, id):
 var q = id - sim.players.size()
 return Archetypes.hue(Archetypes.of(sim.posts[q])) if q < sim.posts.size() and sim.posts[q].type == "Envoy" else Color("d9c9a0")

static func second(sim, id):
 if id < 0: return Color("3a2f3d")
 if id < sim.players.size():
  var own = sim.players[id].get("hues", [])
  return Color(own[1]) if own.size() > 1 else Color(SECOND[sim.players[id].civ % SECOND.size()])
 return Color("0c0c0f") if camp(sim, id) else BLACK

## The second colour as a ground for writing: dark enough for pale letters, whatever was chosen.
static func deep(sim, id):
 var c = second(sim, id)
 return Color.from_hsv(c.h, minf(c.s, 0.8), minf(c.v, 0.36))

static func crest(sim, id): return "../civilizations/" + sim.CIVS[sim.players[id].civ][6]

static func faith_sign(sim, id):
 return sim.Emblems.of(sim.players[id].mark) if sim.players[id].get("mark", "") else "Religion"

## Who leads in a settlement's culture or faith, or -1.
static func leader(sim, split):
 var top = -1
 var n = 0
 for id in split: if id < sim.players.size() and split[id] > n:
  n = split[id]
  top = id
 return top

## The peoples behind a settlement's culture or faith, as [id, percent], largest first. What is left over follows nobody.
static func shares(sim, c, aspect):
 var out = []
 for id in c[aspect]:
  if id >= sim.players.size() or c[aspect][id] <= 0: continue
  out.append([id, minf(100.0, 100.0 * c[aspect][id] / maxf(1.0, c.pop))])
 out.sort_custom(func(a, b): return a[1] > b[1])
 return out

## Green while there is plenty left, then yellow, then red.
static func fading(f): return Color("e2574c") if f < 0.34 else (Color("f0cd4a") if f < 0.67 else Color("67d87a"))
