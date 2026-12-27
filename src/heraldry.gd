extends RefCounted
## Each people's two colours: a bright one for outlines and a deep one of its own to go behind it.
static func main(sim, id):
 return Color(sim.CIVS[sim.players[id].civ][7]) if id >= 0 and id < sim.players.size() else Color("d9c9a0")

static func deep(sim, id):
 if id < 0 or id >= sim.players.size(): return Color("3a2f3d")
 var civ = sim.players[id].civ
 var c = Color(sim.CIVS[civ][7])
 return Color.from_hsv(fposmod(c.h + [0.5, 0.36, 0.62, 0.44, 0.56, 0.3, 0.68][civ % 7], 1.0), [0.62, 0.5, 0.7][civ % 3], [0.27, 0.33, 0.23, 0.3][civ % 4])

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
