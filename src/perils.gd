extends RefCounted
## How long a disaster lasts and where it goes. An earthquake is over in a moment. A fire, a flood, a wave from the sea and
## an eruption hold the ground for one turn, and leave a scar that fades. Storms and swarms are travellers: they cross the
## map turn by turn and hurt whatever they pass over. Sickness keeps to the towns, and goes with whoever leaves them.
const Almanac = preload("res://src/almanac.gd")

## What travels: [tiles a turn on a world of middling size, turns it lives, more for each grade, how wide it is].
const ROVE = {"Hurricane": [2.4, 5, 1, 1], "Blizzard": [1.4, 3, 1, 1], "Sandstorm": [1.7, 2, 1, 1], "Tornado": [2.0, 2, 0, 0], "Locusts": [1.3, 4, 1, 1]}
## What stands still for the turn it strikes.
const STAND = ["Wildfire", "Flood", "Tsunami", "Eruption", "Drought"]
## Turns until burnt ground is green again, until ash has turned to soil, and until dry ground has drunk its fill.
const SCAR = 6
const ASH = 6
const PARCHED = 3
const NAMES = {"Hurricane": "hurricane", "Blizzard": "blizzard", "Sandstorm": "sandstorm", "Tornado": "tornado", "Locusts": "swarm of locusts"}

static func pace(sim, kind): return maxi(1, roundi(ROVE[kind][0] * sqrt(sim.world.tiles.size() / 2500.0)))

# ---- the ground

static func hurt(t, until): t.ill = maxi(t.get("ill", -1), until)

## The share of its harvest that struck ground still gives, from 0 to 1.
static func bounty(t, turn):
 if t.get("ill", -1) < turn: return 1.0
 if t.get("flooded", -99) == turn or t.get("burning", -99) == turn: return 0.0
 var k = 1.0
 if t.has("burnt"): k = minf(k, lerpf(0.35, 1.0, clampf(float(turn - t.burnt) / SCAR, 0.0, 1.0)))
 if t.has("ashfall"): k = minf(k, lerpf(0.4, 1.0, clampf(float(turn - t.ashfall) / ASH, 0.0, 1.0)))
 k = minf(k, 1.0 - 0.65 * dryness(t, turn))
 if t.get("stripped", -99) >= turn: k = minf(k, 0.25)
 return k

## Mud, ash and cinders feed the soil once the ground has healed: food on top of the harvest, and for how many turns.
const SILT = {"flooded": [1, 1, 8, "River mud"], "ashfall": [ASH + 1, 2, 16, "Volcanic soil"], "burnt": [SCAR + 1, 1, 8, "Wood ash in the soil"]}
static func soil(t, turn):
 var best = []
 if t.water or t.get("fallout", 0) > turn or t.get("ill", -1) >= turn or t.kind not in ["Plains", "Hills"] or t.bio in ["Ice", "Sea ice"]: return best
 for k in SILT:
  if not t.has(k): continue
  var since = turn - int(t[k]) - SILT[k][0]
  var lasts = SILT[k][2]
  # Banks keep half of the mud off the fields.
  if k == "flooded" and t.get("banked", false): lasts = int(lasts * 0.5)
  if since < 0 or since >= lasts: continue
  if best.is_empty() or SILT[k][1] > best[0]: best = [SILT[k][1], lasts - since, SILT[k][3]]
 return best
static func silt(t, turn):
 var s = soil(t, turn)
 return s[0] if s else 0

## 1 while a drought lasts, and less with every turn after it.
static func dryness(t, turn): return 0.0 if not t.has("parched") else clampf(1.0 - float(turn - t.parched) / PARCHED, 0.0, 1.0)

## Why nothing can be raised or mended on a tile this turn.
static func barred(t, turn):
 if t.get("ill", -1) < turn: return ""
 if t.get("flooded", -99) == turn: return "Under water until the flood drains, next turn"
 if t.get("burning", -99) == turn: return "On fire until next turn"
 return ""

## What the ground still carries of it, in words.
static func scars(t, turn):
 if t.get("waking", -1) >= turn: return "About to erupt"
 if t.has("shelf"): return "Dry sea floor, %s" % ("under water in %d turns" % maxi(1, t.shelf.due - turn) if t.shelf.has("due") else "until the ice melts")
 var rich = soil(t, turn)
 if rich: return "%s, +%d food for %d more turn%s" % [rich[2], rich[0], rich[1], "" if rich[1] == 1 else "s"]
 if t.get("ill", -1) < turn: return ""
 if t.get("flooded", -99) == turn: return "Flooded this turn"
 if t.get("burning", -99) == turn: return "Burning"
 var pct = roundi(100.0 * (1.0 - bounty(t, turn)))
 if pct <= 0: return ""
 var why = "Volcanic ash" if t.has("ashfall") and turn - t.ashfall < ASH else ("Burnt ground" if t.has("burnt") and turn - t.burnt < SCAR else ("Stripped by locusts" if t.get("stripped", -99) >= turn else "Drought"))
 return "%s, %d%% less food" % [why, pct]

static func flood(sim, ground):
 for i in ground:
  sim.world.tiles[i].flooded = sim.turn
  if sim.Highways.Dykes.guard(sim.world, i) > 0: sim.world.tiles[i].banked = true
  else: sim.world.tiles[i].erase("banked")
  hurt(sim.world.tiles[i], sim.turn)

static func burn(sim, ground):
 for i in ground:
  var t = sim.world.tiles[i]
  t.burning = sim.turn
  t.burnt = sim.turn
  hurt(t, sim.turn + SCAR)

static func ashen(sim, ground):
 for i in ground:
  var t = sim.world.tiles[i]
  if t.water: continue
  t.ashfall = sim.turn
  hurt(t, sim.turn + ASH)

static func parch(sim, ground):
 for i in ground:
  var t = sim.world.tiles[i]
  if t.water: continue
  t.parched = sim.turn
  hurt(t, sim.turn + PARCHED)

# ---- what is under way

## Note a disaster that will still be there when the player looks: what it is, where, and how long it has left.
static func begin(sim, kind, at, grade, path, rng, way = Vector3.ZERO):
 var live = sim.hazards.live
 live = live.filter(func(e): return e.kind != kind or e.at != at)
 var e = {"kind": kind, "at": at, "grade": grade, "path": path.duplicate(), "born": sim.turn, "left": 1}
 if kind in ROVE:
  e.left = ROVE[kind][1] + ROVE[kind][2] * grade - 1
  e.at = path[-1]
  var p = sim.world.tiles[e.at].p
  if way == Vector3.ZERO: way = heading(sim, kind, p, rng)
  e.way = way.slide(p).normalized()
 elif kind == "Drought": e.left = 3 + grade
 live.append(e)
 sim.hazards.live = live

## The way the wind carries it. Tornadoes run with the westerlies, and a swarm goes where the wind goes.
static func heading(sim, kind, p, rng):
 var dir = sim.skies.wind(p)
 if kind == "Tornado" and dir.dot(Vector3.UP.cross(p)) < 0.0: dir = -dir
 return dir.rotated(p, rng.randf_range(-0.5, 0.5))

## Out at sea, some turns before the coast it is making for. -1 where there is no such water.
static func offing(sim, coast, rng):
 var w = sim.world
 var far = pace(sim, "Hurricane") * 2 + 1
 var here = [coast]
 var seen = {coast: true}
 for n in far:
  var next = []
  for i in here: for a in w.tiles[i].adj:
   if seen.has(a) or not w.tiles[a].water or w.tiles[a].kind == "Lake" or w.tiles[a].bio == "Sea ice": continue
   seen[a] = true
   next.append(a)
  if next.is_empty(): break
  here = next
 return -1 if here == [coast] else here[rng.randi() % here.size()]

static func spawn_at_sea(sim, coast, grade, rng):
 var at = offing(sim, coast, rng)
 if at < 0: return false
 var p = sim.world.tiles[at].p
 begin(sim, "Hurricane", at, grade, [at], rng, sim.world.tiles[coast].p - p)
 sim.hazards.live[-1].fresh = true
 tell(sim, at, "A hurricane (%s) has formed at sea and moves about %d tiles a turn" % [sim.hazards.grade_name("Hurricane", grade), pace(sim, "Hurricane")], 5)
 return true

## Everyone who knows this country and has land or people near it hears of it.
static func tell(sim, at, text, reach):
 var near = {}
 for i in sim.world.patch(at, reach): near[i] = true
 for f in sim.players:
  if f.has("dormant") or not f.seen.has(at): continue
  if sim.towns(f.id).any(func(c): return near.has(c.at)) or sim.troops(f.id).any(func(u): return near.has(u.at)): sim.log_event(f.id, text, at)

static func round_(sim, rng):
 var hz = sim.hazards
 var w = sim.world
 var was = hz.live
 hz.live = []
 for i in w.tiles.size():
  # A volcano that has been stirring goes off on its day.
  if w.tiles[i].get("waking", -1) == sim.turn: blow(sim, i, rng)
 for e in was:
  if e.kind in ROVE:
   if rove(sim, e, rng): hz.live.append(e)
  elif e.kind == "Drought":
   e.left -= 1
   if e.left <= 0: continue
   parch(sim, e.path)
   hz.live.append(e)
  elif e.kind == "Ash":
   e.left -= 1
   drift(sim, e)
   if e.left > 0: hz.live.append(e)

## The build-up: smoke, a glow and shaking for two or three turns, so that people can get out of the way.
static func stir(sim, i, rng):
 var t = sim.world.tiles[i]
 if t.get("waking", -1) >= sim.turn: return
 t.waking = sim.turn + 2 + rng.randi() % 2
 tell(sim, i, "The ground shakes and smoke stands over a volcano   ·   it will erupt in about %d turns" % (t.waking - sim.turn), 4)

static func blow(sim, i, rng):
 var t = sim.world.tiles[i]
 t.erase("waking")
 var hz = sim.hazards
 var affected = sim.cities.filter(func(c): return c.at in t.adj)
 hz.strike(sim, "Eruption", affected[0] if affected else hz.nearest(sim, i), i, hz.roll(sim, "Eruption", rng), rng)

## Ash goes on falling for some turns after the mountain is quiet, a ring wider each time, and farther down the wind.
static func drift(sim, e):
 var w = sim.world
 var p = w.tiles[e.at].p
 var wind = sim.skies.wind(p)
 e.ring += 1
 var fell = []
 for i in w.patch(e.at, e.ring + 1):
  var t = w.tiles[i]
  if t.water or t.has("ashfall") and sim.turn - t.ashfall < ASH - 1: continue
  var off = (t.p - p) / w.spacing
  if off.length() <= e.ring * (0.55 + 0.75 * maxf(0.0, off.normalized().dot(wind))) + 0.3: fell.append(i)
 ashen(sim, fell)

## One turn of a traveller. False when it has blown itself out.
static func rove(sim, e, rng):
 var w = sim.world
 var hz = sim.hazards
 var wide = ROVE[e.kind][3]
 var crossed = []
 for n in pace(sim, e.kind):
  var next = onward(sim, e, rng)
  if next < 0:
   e.left = 0
   break
  var here = w.tiles[e.at].p
  var there = w.tiles[next].p
  e.way = (e.way.slide(there).normalized() * 0.75 + (there - here).slide(there).normalized() * 0.4).normalized()
  e.at = next
  crossed.append(next)
 if crossed.is_empty(): return false
 e.path = crossed
 var t = w.tiles[e.at]
 e.left -= 1
 # Each lives on something: warm water, cold, sand, open plains, or green leaves.
 match e.kind:
  "Hurricane":
   if not t.water: e.left -= 1 + int(t.kind in ["Mountains", "Hills"])
   elif Almanac.heat(sim.turn, t) < 0.5: e.left -= 1
   if not t.water: e.grade = maxi(0, e.grade - 1)
  "Blizzard": if Almanac.heat(sim.turn, t) > 0.42: e.left -= 2
  "Sandstorm": if t.bio not in ["Desert", "Savannah"]: e.left -= 1
 var ground = {}
 for i in crossed:
  ground[i] = true
  if wide: for a in w.tiles[i].adj: if e.kind in ["Hurricane"] or not w.tiles[a].water: ground[a] = true
 pass_over(sim, e, ground.keys(), rng)
 if e.left > 0: return true
 tell(sim, e.at, "The %s has %s" % [NAMES[e.kind], "broken up over land" if e.kind == "Hurricane" and not t.water else ("flown on" if e.kind == "Locusts" else "blown itself out")], 3)
 return false

static func onward(sim, e, rng):
 var w = sim.world
 var here = w.tiles[e.at]
 var best = -1
 var top = -INF
 for a in here.adj:
  var t = w.tiles[a]
  if e.kind != "Hurricane" and t.water: continue
  if e.kind in ["Tornado", "Locusts"] and t.kind == "Mountains": continue
  var s = (t.p - here.p).normalized().dot(e.way) + rng.randf() * 0.5
  if a in e.path: s -= 1.2
  if e.kind == "Locusts": s += 0.35 * float(t.improvement in ["Farm", "Plantation"]) + 0.15 * float(t.bio in ["Grassland", "Savannah"])
  if e.kind == "Sandstorm": s += 0.4 * float(t.bio == "Desert")
  if s > top:
   top = s
   best = a
 return best

## What a traveller does on the way. Its first landfall is a disaster like any other; after that every turn takes its own toll.
static func pass_over(sim, e, ground, rng):
 var w = sim.world
 var hz = sim.hazards
 var land = ground.filter(func(i): return not w.tiles[i].water)
 if e.get("fresh", false) and land:
  e.erase("fresh")
  var at = land[0]
  for i in land: if w.tiles[i].owner >= 0:
   at = i
   break
  hz.strike(sim, e.kind, hz.nearest(sim, at), at, e.grade, rng, true)
  return
 if e.kind == "Locusts":
  for i in land:
   if w.tiles[i].improvement not in ["Farm", "Plantation"] and w.tiles[i].bio not in ["Grassland", "Savannah"]: continue
   w.tiles[i].stripped = sim.turn + 2
   hurt(w.tiles[i], sim.turn + 2)
 elif e.kind == "Hurricane":
  for i in land:
   w.tiles[i].erase("parched")
   if w.tiles[i].river >= 0 and sim.Highways.Dykes.rank(w.tiles[i]) == 0 and rng.randf() < 0.35: flood(sim, [i])
 var lost = []
 var toll = hz.harm(sim, e.kind, ground, 1 + int(e.grade > 0), rng, lost)
 var dead = 0
 for at in toll[1]: dead += toll[1][at]
 var text = "The %s passes over" % NAMES[e.kind]
 if dead: text += "   ·   %d %s lost" % [dead, "resident" if dead == 1 else "residents"]
 if lost: text += "   ·   " + ", ".join(lost.slice(0, 3))
 for id in toll[0]: if id < sim.players.size() and (dead or lost or e.kind == "Locusts"): sim.log_event(id, text, e.at)

# ---- sickness

## Sickness goes from a town along its caravans and with the households that leave it, and to whoever lives close by.
static func contagion(sim, scale, rng):
 var sick = sim.cities.filter(func(c): return c.get("plague", 0) > sim.turn)
 for c in sick:
  var ways = {}
  for k in c.get("drift", {}): if c.drift[k] > 0.08: ways[k] = [0.2, "with families leaving"]
  for o in sim.cities:
   if o.at != c.at and sim.world.near(o.at, c.at) < 6.0 and not ways.has(o.at): ways[o.at] = [0.06, "by travellers from"]
  for f in sim.players:
   for t in f.get("lanes", []):
    if t.path.is_empty() or c.at not in [t.path[0], t.path[-1]]: continue
    ways[t.path[-1] if t.path[0] == c.at else t.path[0]] = [0.2, "by merchants from"]
  for at in ways:
   var o = sim.city_at(at)
   if o == null or o.at == c.at or o.pop < 3 or o.owner >= sim.players.size() or o.get("plague", 0) > sim.turn - 12: continue
   var odds = ways[at][0] * scale * (0.4 if "Medicine" in sim.players[o.owner].tech else 1.0)
   if rng.randf() > odds: continue
   sim.hazards.strike(sim, "Plague", o, o.at, clampi(rng.randi() % 2 + int(c.get("plague", 0) - sim.turn > 4), 0, 2), rng)
   var ev = sim.hazards.recent[-1]
   ev.msg += "   ·   carried %s %s" % [ways[at][1], c.name]
   sim.log_event(o.owner, "The sickness in %s came %s %s" % [o.name, ways[at][1], c.name], o.at)
