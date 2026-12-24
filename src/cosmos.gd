extends RefCounted
## The cosmic web: galaxies strung along filaments between clusters, with empty voids between.
## Positions in megaparsecs; home sits near the middle. Wormhole expeditions chart distant
## galaxies late in the game.
var galaxies = []
var filaments = []
var nodes = []
const KINDS = ["Spiral", "Elliptical", "Dwarf", "Lenticular", "Irregular"]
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
