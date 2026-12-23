extends RefCounted
## What the culture, religion and population lenses draw over the land: who presses on whom, and by how much a turn.
## Each flow is {from, to, id, n}: two map tiles, the people behind it, and residents won over each turn.
static func flows(sim, aspect):
 var out = []
 for f in sim.players:
  if f.has("dormant"): continue
  if aspect == "culture" and not sim.has("Language", f) or aspect == "faith" and not f.faith: continue
  for c in sim.towns(f.id):
   if aspect == "culture" and not sim.follows(c) or aspect == "faith" and not sim.faithful(c): continue
   var n = 0.0
   if aspect == "culture":
    var was = sim.p
    sim.p = f
    var v = sim.income(c)
    n = sim.city_influence(c, v) / 12.0 + v[5] / 3.0
    sim.p = was
   else: n = 1.0 + int("Sacred site" in c.built) + sim.Faiths.wide(f, "spread")
   for o in sim.cities:
    if o.owner != f.id and (sim.world.near(c.at, o.at) < 5 or o.owner in f.routes): out.append({"from": c.at, "to": o.at, "id": f.id, "n": n})
 if aspect == "faith":
  # A holy city preaches to everyone around it, whoever rules it.
  for c in sim.cities:
   if not c.has("holy") or not sim.players[c.holy].faith: continue
   for o in sim.cities: if o != c and sim.world.near(c.at, o.at) < 9.0: out.append({"from": c.at, "to": o.at, "id": c.holy, "n": 1.0, "holy": true})
 # One arrow for each pair and people.
 var joined = {}
 for e in out:
  var key = [e.from, e.to, e.id]
  if joined.has(key): joined[key].n += e.n
  else: joined[key] = e
 return joined.values()

## Growth of a settlement for the population lens: [percent a turn, turns to the next resident, food to spare].
static func growth(sim, c):
 var was = sim.p
 if c.owner < sim.players.size(): sim.p = sim.players[c.owner]
 var net = sim.income(c)[0]
 var g = sim.Life.growth(sim, c, net)
 var rates = sim.society.vital(sim, c)
 sim.p = was
 return [(rates[0] - rates[1]) / 10.0, g[1], net]
