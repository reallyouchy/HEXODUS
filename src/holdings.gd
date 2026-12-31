extends RefCounted
## Places that belong to somebody who does not give their orders: a city run by a governor, a colony, a puppet, a people or a
## city state under an overlord. On the map their borders and name plates are dotted, and each kind has a sign of its own.
const Siege = preload("res://src/siege.gd")
const Stewards = preload("res://src/stewards.gd")
const Colonies = preload("res://src/colonies.gd")
## The colour of governors everywhere: borders, plates, their troops and the city panel.
const GOVERNOR = Color("cdb0ff")
const SIGN = {"governor": "Governor", "colony": "Colony", "puppet": "Puppet", "vassal": "Vassal"}

## "governor", "colony", "puppet", or "" for a city its people rule themselves.
static func kind(c):
 if Siege.puppet(c): return "puppet"
 var run = Stewards.run(c)
 if run and run != "Colony": return "governor"
 return "colony" if run or Colonies.young(c) or Colonies.overseas(c) else ""

## Whom a whole people or a city state answers to, or -1.
static func lord(sim, id):
 if id < 0: return -1
 if id < sim.players.size(): return sim.players[id].get("overlord", -1)
 var q = id - sim.players.size()
 return sim.posts[q].get("overlord", -1) if q < sim.posts.size() and not sim.posts[q].get("fallen", false) else -1

## What the hover box says of a tile's owner, or "".
static func words(sim, c, id):
 var over = lord(sim, id)
 if over >= 0: return "Under %s" % sim.label(over)
 if c == null: return ""
 match kind(c):
  "governor": return "Run by Governor %s" % Stewards.run(c)
  "colony": return "Colony"
  "puppet": return "Puppet, governs itself"
 return ""

## The second colour of the dots: the governor's own, the overlord's, or none where the ground shows between them.
static func between(sim, k, id, Arms):
 if k == "governor": return GOVERNOR
 if k != "vassal": return Color(0, 0, 0, 0)
 var a = Arms.main(sim, lord(sim, id))
 var b = Arms.main(sim, id)
 # Two colours too much alike would run into one unbroken line.
 return a if Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length() > 0.45 else Color(a, 0.0)

## The same on a name plate, where every dash has to stand out from the rim of its owner.
static func trim(sim, k, id, Arms):
 var c = between(sim, k, id, Arms)
 if c.a > 0.0: return c.lightened(0.15)
 return Color(Arms.main(sim, lord(sim, id) if k == "vassal" else id).lightened(0.5), 1.0)

## Every people's land for the borders, in parts: {key: [tiles, colour, hash, null, second, tone, dotted, between]}. What
## somebody rules in person has their number as its key, the rest "number~kind".
static func areas(sim, w, knows, Arms):
 var held = {}
 for c in sim.cities:
  var k = kind(c)
  if k and lord(sim, c.owner) < 0: for i in sim.territory(c): held[i] = k
 var out = {}
 for i in w.tiles.size():
  var o = w.tiles[i].owner
  if o < 0 or not knows.call(i): continue
  var k = "vassal" if lord(sim, o) >= 0 else held.get(i, "")
  var key = "%d~%s" % [o, k] if k else o
  if not out.has(key): out[key] = [{}, Arms.main(sim, o), 0, null, Arms.second(sim, o), sim.tone(o), k != "", between(sim, k, o, Arms)]
  out[key][0][i] = true
 for key in out: out[key][2] = hash(out[key][0].keys())
 return out
