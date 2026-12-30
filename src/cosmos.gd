extends RefCounted
## The cosmic web: galaxies strung along filaments between clusters, with empty voids between.
## Positions in megaparsecs; home sits near the middle. Wormhole expeditions chart distant
## galaxies late in the game.
var galaxies = []
var filaments = []
var nodes = []
const KINDS = ["Spiral", "Elliptical", "Dwarf", "Lenticular", "Irregular"]
## What a galaxy of each kind may be, more closely: [name, share, form in art/galaxy_body.gdshader, arms, a line, what is added].
## It comes from the name, so nothing about it has to be saved.
const SORTS = {
"Spiral": [["Grand spiral", 4, 0, 2, "Two great arms, wound by billions of years", ""], ["Barred spiral", 4, 1, 2, "A bar of old suns turns at its heart, and the arms hang from its ends", ""], ["Many-armed spiral", 3, 0, 5, "Its arms fork and fork again", ""], ["Woolly spiral", 2, 7, 3, "No arms, only tufts of young suns", ""],
 ["Quasar", 1, 0, 2, "The hole in its middle outshines all its stars together", "jets"], ["Merging pair", 2, 8, 2, "Two galaxies falling through each other, with tails of torn-out stars", ""]],
"Elliptical": [["Giant ball of stars", 4, 2, 0, "Old suns by the trillion, and hardly any gas", ""], ["Shell galaxy", 2, 9, 0, "Ripples of stars, left by everything it has swallowed", ""], ["Radio galaxy", 1, 2, 0, "Two beams from its heart reach far beyond its last stars", "jets"]],
"Lenticular": [["Lens galaxy", 3, 3, 0, "A disc that has used up its gas", ""], ["Polar ring galaxy", 1, 3, 0, "A second ring goes round it, over both poles", "ring"], ["Sombrero galaxy", 2, 3, 0, "A bright bulge in a dark brim of dust", "bulge"]],
"Irregular": [["Ragged galaxy", 3, 4, 0, "Pulled out of shape by a neighbour", ""], ["Ring galaxy", 2, 6, 0, "Something fell through its middle once", ""], ["Starburst galaxy", 2, 4, 0, "It makes suns a hundred times faster than ours, and blows its gas out at both sides", "wind"], ["Jellyfish galaxy", 1, 10, 0, "It falls through hot gas, and trails its own behind it", ""]],
"Dwarf": [["Dwarf galaxy", 3, 5, 0, "A few hundred million suns", ""], ["Ghost galaxy", 1, 5, 0, "As wide as ours, with so few stars that you can see through it", "faint"], ["Blue dwarf", 2, 4, 0, "Small, young and hot", ""]]}
static func sort(g):
 var rows = SORTS.get(g.kind, SORTS.Spiral)
 if g.name == "Home galaxy": return SORTS.Spiral[1]
 var sum = 0
 for e in rows: sum += e[1]
 var at = absi(hash([g.name, "sort"])) % sum
 for e in rows:
  at -= e[1]
  if at < 0: return e
 return rows[0]
## What one galaxy looks like, always the same for the same name: its form, its arms and how they are wound, and its colours.
## The body on the map of the web, the sky inside it and the places of its stars are all made from this.
static func look(g):
 var kind = sort(g)
 var r = RandomNumberGenerator.new()
 r.seed = hash(g.name)
 var out = {"kind": kind, "form": 20 if g.name == "Home galaxy" else kind[2], "extra": kind[5],
  "old": [Color("ffcf94"), Color("ffb27a"), Color("ffe3b8"), Color("ffc4a0")][r.randi() % 4],
  "young": [Color("7fa8ff"), Color("9fd0ff"), Color("a795ff"), Color("6fd6e8"), Color("c9d6ff")][r.randi() % 5],
  "rosy": [Color("ff5c8d"), Color("ff7a5a"), Color("e86bff")][r.randi() % 3]}
 if kind[0] == "Blue dwarf": out.merge({"old": Color("cfe4ff"), "young": Color("4f86ff"), "rosy": Color("5fe0ff")}, true)
 out.arms = float(kind[3]) + (r.randi() % 2 if kind[3] > 2 else 0)
 out.wind = r.randf_range(2.2, 4.4) * (1 if r.randf() < 0.5 else -1)
 out.squash = Vector3(1.0, r.randf_range(0.45, 0.95), r.randf_range(0.6, 1.0))
 out.rng = r
 return out

## Where a star may stand in a galaxy of that look, with its edge at 1. `far` runs from 0 to 1, from the middle outward.
static func lie(r, look_, far, k):
 var arms = look_.arms
 match look_.form:
  2, 9: return Vector3(r.randfn(), r.randfn(), r.randfn()).normalized() * far * far * 0.9 * look_.squash
  4: return Vector3(r.randfn(0.0, 0.33), r.randfn(0.0, 0.18), r.randfn(0.0, 0.26)).limit_length(1.0)
  5: return Vector3(r.randfn(), r.randfn(), r.randfn()).limit_length(2.6) * 0.27
  6:
   var a = r.randf() * TAU
   # A few old suns are left in the middle. All the others went out with the ring.
   if k % 12 == 0: return Vector3(r.randfn(), r.randfn() * 0.6, r.randfn()) * 0.07
   return Vector3(cos(a), 0, sin(a)) * r.randfn(0.68, 0.05) + Vector3.UP * r.randfn(0.0, 0.03)
  8: return Vector3(0.2, 0.05, 0.07) * (1 if k % 2 else -1) + Vector3(r.randfn(0.0, 0.17), r.randfn(0.0, 0.09), r.randfn(0.0, 0.17))
  10: return Vector3(r.randfn(0.0, 0.2), 0.5 + r.randfn(0.0, 0.06) - (r.randf() * 0.9 if k % 3 == 0 else 0.0), r.randfn(0.0, 0.2))
 if look_.extra == "ring" and k % 4 == 0:
  var a = r.randf() * TAU
  return Vector3(r.randfn(0.0, 0.02), cos(a), sin(a)) * r.randfn(0.78, 0.03)
 var a = r.randf() * TAU
 # The shader's arms lie where the angle less the winding is a whole part of the turn.
 if arms > 0.0 and look_.form not in [20, 7] and k % 4: a = look_.wind * log(maxf(far, 0.26 if look_.form == 1 else 0.05)) + TAU * (r.randi() % int(arms)) / arms + r.randfn(0.0, 0.16)
 return Vector3(cos(a) * far, r.randfn(0.0, 0.016 + 0.05 * exp(-far * 6.0)), sin(a) * far)
const EXPEDITION = {"tech": "Black Hole Singularity", "components": 12, "mpc_per_turn": 14.0}

func generate(s):
 var rng = RandomNumberGenerator.new()
 rng.seed = s * 131 + 17
 galaxies.clear()
 filaments.clear()
 nodes.clear()
 for k in 16:
  nodes.append(Vector3(rng.randf_range(-110, 110), rng.randf_range(-50, 50), rng.randf_range(-110, 110)))
 nodes[0] = Vector3.ZERO
 var seen = {}
 for a in nodes.size():
  var order = range(nodes.size())
  order.sort_custom(func(x, y): return nodes[a].distance_to(nodes[x]) < nodes[a].distance_to(nodes[y]))
  for b in order.slice(1, 4):
   var key = str(min(a, b)) + "-" + str(max(a, b))
   if seen.has(key): continue
   seen[key] = true
   filaments.append([a, b])
 var syll = ["an", "dro", "me", "sa", "li", "ka", "ter", "vo", "nu", "is", "ra", "ze", "pho", "quel"]
 galaxies.append({"name": "Home galaxy", "kind": "Spiral", "pos": Vector3.ZERO, "cluster": true})
 for k in nodes.size():
  var n = 6 if k else 3
  for j in n:
   galaxies.append(make(rng, syll, nodes[k] + Vector3(rng.randfn(0, 4), rng.randfn(0, 3), rng.randfn(0, 4)), true))
 for f in filaments:
  var a = nodes[f[0]]
  var b = nodes[f[1]]
  var count = int(a.distance_to(b) / 16.0)
  for j in count:
   var t = rng.randf()
   galaxies.append(make(rng, syll, a.lerp(b, t) + Vector3(rng.randfn(0, 3.0), rng.randfn(0, 2.0), rng.randfn(0, 3.0)), false))
 return galaxies

func make(rng, syll, pos, cluster):
 var name = (syll[rng.randi() % syll.size()] + syll[rng.randi() % syll.size()]).capitalize() + " " + str(rng.randi_range(10, 9999))
 var kind = KINDS[rng.randi() % KINDS.size()] if not cluster else ["Elliptical", "Spiral", "Lenticular"][rng.randi() % 3]
 return {"name": name, "kind": kind, "pos": pos, "cluster": cluster}

func find(name):
 for i in galaxies.size():
  if galaxies[i].name == name: return i
 return -1

func turns_to(i):
 return 2 + ceili(galaxies[i].pos.length() / EXPEDITION.mpc_per_turn)

func check(sim, f, name):
 if not sim.has(EXPEDITION.tech, f): return "Requires Black Hole Singularity"
 var i = find(name)
 if i <= 0: return "Choose a distant galaxy"
 var st = f.stars
 if st.get("charted", {}).has(name): return "Already charted"
 if st.get("expeditions", []).any(func(x): return x.target == name): return "An expedition is underway"
 if f.stock.get("Components", 0) < EXPEDITION.components: return "Needs %d components" % EXPEDITION.components
 return ""

func launch(sim, f, name):
 var why = check(sim, f, name)
 if why: return why
 sim.spend(f, "Components", EXPEDITION.components)
 if not f.stars.has("expeditions"): f.stars.expeditions = []
 f.stars.expeditions.append({"target": name, "launched": sim.turn, "arrive": sim.turn + turns_to(find(name))})
 sim.log_event(f.id, "Wormhole expedition bound for %s, %d turns" % [name, turns_to(find(name))])
 return ""

func turn(sim, f):
 if not f.stars.has("expeditions"): return
 for e in f.stars.expeditions.duplicate():
  if sim.turn < e.arrive: continue
  f.stars.expeditions.erase(e)
  if not f.stars.has("charted"): f.stars.charted = {}
  f.stars.charted[e.target] = sim.turn
  sim.log_event(f.id, "Expedition charted the %s galaxy %s" % [galaxies[find(e.target)].kind.to_lower(), e.target])

func charted(f):
 return f.get("stars", {}).get("charted", {}).size()
