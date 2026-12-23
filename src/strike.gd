extends RefCounted
## Aircraft, missiles and nuclear arms. All of them live in cities. An aircraft flies out, does its work and is
## home before the turn ends. Missiles and bombs are spent. Nuclear arms need something to carry them: the
## atomic bomb a bomber, the nuclear missile a silo, a submarine or an aircraft.

const NUKES = ["Atomic bomb", "Nuclear missile"]
const CARRIERS = {"Atomic bomb": ["Bomber"], "Nuclear missile": ["Bomber", "Jet fighter", "Air wing"]}
const SUB_RANGE = 9
const SILO_RANGE = 15
const GUARD = 6
const PATROL = 4

static func mode(sim, u): return sim.UNITS[u.kind][7]
static func flies(sim, u): return mode(sim, u) in ["Air", "Missile"]

static func vessel(sim, u):
 for v in sim.units: if v.uid == u.get("aboard", -1): return v
 return null

static func cargo(sim, v): return sim.units.filter(func(u): return u.get("aboard", -1) == v.uid)

## A silo in the land of the city that keeps the missile, within three tiles.
static func silo(sim, u):
 for i in sim.world.patch(u.at, 3):
  var t = sim.world.tiles[i]
  if t.improvement == "Missile silo" and t.owner == u.owner: return i
 return -1

## What launches this weapon: {at, range, by, carrier}, or {why} when nothing can.
static func platform(sim, u):
 if u.mp <= 0: return {"why": "Rest until next turn"}
 var reach = sim.Warfare.reach(sim, u)
 if u.kind not in NUKES: return {"at": u.at, "range": reach, "by": "", "carrier": null}
 var sub = vessel(sim, u)
 if sub: return {"at": sub.at, "range": SUB_RANGE, "by": "submarine", "carrier": sub} if sub.mp > 0 else {"why": "The submarine must rest until next turn"}
 if u.kind == "Nuclear missile":
  var pit = silo(sim, u)
  if pit >= 0: return {"at": pit, "range": SILO_RANGE, "by": "silo", "carrier": null}
 var planes = sim.units.filter(func(v): return v.owner == u.owner and v.at == u.at and v.kind in CARRIERS[u.kind] and v.mp > 0)
 if planes:
  planes.sort_custom(func(a, b): return sim.Warfare.reach(sim, a) > sim.Warfare.reach(sim, b))
  return {"at": u.at, "range": sim.Warfare.reach(sim, planes[0]), "by": planes[0].kind.to_lower(), "carrier": planes[0]}
 if u.kind == "Atomic bomb": return {"why": "Needs a rested bomber in the same city to carry it"}
 return {"why": "Needs a missile silo near this city, a submarine, or a rested aircraft in the same city"}

static func enemy_at(sim, u, id):
 var f = sim.players[u.owner]
 var c = sim.city_at(id)
 if c and c.owner in f.war: return c
 if id in f.vision:
  for v in sim.units: if v.at == id and v.owner in f.war: return v
 return null

## What stands on enemy ground here that bombs could wreck.
static func works_at(sim, id):
 var t = sim.world.tiles[id]
 return t.improvement if t.improvement else (t.get("building", "") if t.get("building", "") else (t.road if t.get("road", "") in ["Road", "Railroad"] else ""))

static func check(sim, u, id):
 var p = platform(sim, u)
 if p.has("why"): return p.why
 var f = sim.players[u.owner]
 if not f.seen.has(id): return "You have never seen that land"
 if sim.world.near(p.at, id) > p.range + 0.44: return "Beyond the range of %d tiles" % p.range
 var t = sim.world.tiles[id]
 var prey = enemy_at(sim, u, id)
 if prey: return ""
 var town = sim.city_at(id)
 if town: return "That is your own city" if town.owner == u.owner else "Declare war in diplomacy first"
 if t.owner >= 0 and t.owner != u.owner and t.owner not in f.war: return "Declare war in diplomacy first"
 if u.kind in NUKES: return "" if t.owner != u.owner else "That is your own land"
 if t.owner in f.war and works_at(sim, id): return ""
 return "Nothing to strike there"

static func targets(sim, u):
 var p = platform(sim, u)
 if p.has("why") or sim.UNITS[u.kind][2] <= 0: return []
 return sim.world.patch(p.at, p.range + 1).filter(func(i): return check(sim, u, i) == "")

## The nearest enemy aircraft on guard over a tile. A defender covers six tiles round its city, a patrol four
## round the tile it circles. Each rises once a turn.
static func guard(sim, u, id):
 var best = null
 for d in sim.units:
  if d.owner == u.owner or d.owner not in sim.players[u.owner].war or mode(sim, d) != "Air" or d.get("rose", -1) == sim.turn: continue
  var beat = d.get("patrol", -1)
  if (d.defend and sim.world.near(d.at, id) <= GUARD) or (beat >= 0 and sim.world.near(beat, id) <= PATROL):
   if best == null or sim.power(d) > sim.power(best): best = d
 return best

## Send it. Returns "" when it flew, whatever became of it.
static func launch(sim, u, id):
 var why = check(sim, u, id)
 if why: return why
 var p = platform(sim, u)
 var plane = u if mode(sim, u) == "Air" else (p.carrier if p.carrier and mode(sim, p.carrier) == "Air" else null)
 var nuke = u.kind in NUKES
 var word = {"from": p.at, "to": id, "kind": plane.kind if plane else u.kind, "nuke": nuke, "back": plane != null, "stopped": false, "owner": u.owner, "bomb": u.kind}
 u.mp = 0
 if p.carrier: p.carrier.mp = 0
 for v in [u, plane]:
  if v:
   v.defend = false
   v.patrol = -1
 var prey = enemy_at(sim, u, id)
 var victim = prey.owner if prey else sim.world.tiles[id].owner
 var f = sim.players[u.owner]
 # Ballistic missiles climb above every fighter; aircraft and cruise missiles can be met.
 var d = guard(sim, u, id) if plane or u.kind == "Cruise missile" else null
 var softened = false
 if d:
  d.rose = sim.turn
  var flyer = plane if plane else u
  flyer.hp -= int(sim.power(d) * 0.45) if plane else 60
  if plane: d.hp -= int(sim.power(plane) * (0.12 if plane.kind == "Bomber" else 0.3))
  if d.hp <= 0: sim.units.erase(d)
  softened = true
  sim.log_event(d.owner, "%s rose to meet a %s" % [sim.unit_name(d), word.kind.to_lower()])
  if flyer.hp <= 0:
   word.stopped = true
   word.back = false
   sim.units.erase(flyer)
   if not plane or u != plane: sim.units.erase(u)
   sim.log_event(u.owner, "%s was shot down before it reached its target" % word.kind)
   sim.strikes.append(word)
   sim.last_combat = ["intercepted"]
   return ""
 if nuke:
  sim.units.erase(u)
  blast(sim, u, id)
 elif prey:
  sim.flying = true
  if softened: u.hit = 0.6
  u.mp = 1
  sim.attack(u, prey, prey.has("pop"))
  u.erase("hit")
  sim.flying = false
 else:
  var what = wreck(sim, id)
  sim.log_event(u.owner, "%s destroyed a %s" % [u.kind, what.to_lower()])
  if victim >= 0: sim.log_event(victim, "A %s destroyed your %s" % [u.kind.to_lower(), what.to_lower()])
  u.xp += 1
  if mode(sim, u) == "Missile": sim.units.erase(u)
 if victim >= 0 and victim != u.owner: sim.remember(sim.players[victim], u.owner, 1.0, sim.label(u.owner) + " struck from the air")
 word.victim = victim
 sim.strikes.append(word)
 return ""

static func wreck(sim, id):
 var t = sim.world.tiles[id]
 var what = works_at(sim, id)
 if t.improvement: t.improvement = ""
 elif t.get("building", ""):
  t.erase("building")
  for c in sim.cities:
   if c.get("sites", {}).get(what, -1) == id:
    c.built.erase(what)
    c.sites.erase(what)
    c.get("desks", {}).erase(what)
 elif what:
  t.road = "Trail"
  sim.lane_cache.clear()
 sim.work_cache.clear()
 return what

## A nuclear explosion on a tile. Everyone there dies; the ring around it burns.
static func blast(sim, u, id):
 var wide = 2.25 if u.kind == "Nuclear missile" else 1.5
 var f = sim.players[u.owner]
 var dead = 0
 for v in sim.units.duplicate():
  var far = sim.world.near(v.at, id)
  if far > wide or v.get("aboard", -1) >= 0: continue
  v.hp -= 200 if far < 0.5 else 70
  if v.hp <= 0:
   sim.units.erase(v)
   dead += 1
 for c in sim.cities:
  var far = sim.world.near(c.at, id)
  if far > wide: continue
  var share = 0.5 if far < 0.5 else 0.8
  c.pop = maxi(1, int(c.pop * share))
  if c.has("people"): c.people = maxf(0.2, c.people * share)
  c.armor = 0
  c.hp = 1 if far < 0.5 else maxi(1, c.hp - 60)
  if far < 0.5: c.job = ""
 for i in sim.world.patch(id, 2):
  if sim.world.near(i, id) <= wide: wreck(sim, i)
 f.nuked = f.get("nuked", 0) + 1
 sim.fallout(id)
 sim.log_event(u.owner, "%s fell. %d units were lost in the blast" % [u.kind, dead])
 var owner = sim.world.tiles[id].owner
 if owner >= 0 and owner != u.owner: sim.log_event(owner, "%s used a %s on your land" % [sim.label(u.owner), u.kind.to_lower()])

static func guard_home(sim, u):
 if mode(sim, u) != "Air": return "Only aircraft can do this"
 u.defend = not u.defend
 u.patrol = -1
 return ""

static func patrol_tiles(sim, u):
 if mode(sim, u) != "Air": return []
 return sim.world.patch(u.at, sim.Warfare.reach(sim, u) + 1).filter(func(i): return i != u.at and sim.players[u.owner].seen.has(i) and sim.world.near(u.at, i) <= sim.Warfare.reach(sim, u) + 0.44)

static func patrol(sim, u, id):
 if u.mp <= 0: return "Rest until next turn"
 if id not in patrol_tiles(sim, u): return "Beyond the range of %d tiles" % sim.Warfare.reach(sim, u)
 u.patrol = id
 u.defend = false
 u.mp = 0
 sim.see(sim.players[u.owner], id, 3)
 return ""

## Submarines beside or inside the missile's city can take it aboard, one each.
static func berth(sim, u):
 if u.kind != "Nuclear missile" or u.get("aboard", -1) >= 0: return null
 for v in sim.units:
  if v.kind == "Submarine" and v.owner == u.owner and sim.world.near(v.at, u.at) < 1.5 and cargo(sim, v).is_empty(): return v
 return null

static func load_up(sim, u):
 var v = berth(sim, u)
 if v == null: return "Bring an empty submarine beside this city"
 u.aboard = v.uid
 u.at = v.at
 return ""

## Cargo moves with its submarine and goes down with it. Aircraft and missiles whose city is lost go with it too.
static func settle(sim):
 for u in sim.units.duplicate():
  if not flies(sim, u): continue
  if u.get("aboard", -1) >= 0:
   var v = vessel(sim, u)
   if v: u.at = v.at
   else: sim.units.erase(u)
   continue
  var c = sim.city_at(u.at)
  if c and (c.owner == u.owner or c.owner in sim.players[u.owner].allies): continue
  var homes = sim.towns(u.owner).filter(func(h): return sim.world.near(h.at, u.at) <= sim.UNITS[u.kind][3] * 2)
  if homes and mode(sim, u) == "Air" and (c == null or u.hp > 50):
   homes.sort_custom(func(a, b): return sim.world.near(a.at, u.at) < sim.world.near(b.at, u.at))
   u.at = homes[0].at
  elif c: sim.units.erase(u)

## Computer peoples: strike cities and armies in reach, guard at home otherwise. Nuclear arms only answer
## nuclear arms.
static func ai(sim, u):
 var f = sim.players[u.owner]
 if u.kind in NUKES and not f.war.any(func(w): return sim.players[w].get("nuked", 0) > 0): return
 var spots = targets(sim, u).filter(func(i): return enemy_at(sim, u, i) != null)
 if u.kind in NUKES: spots = spots.filter(func(i): return sim.city_at(i) != null)
 if spots and u.hp > 45:
  spots.sort_custom(func(a, b): return int(sim.city_at(a) != null) > int(sim.city_at(b) != null))
  launch(sim, u, spots[0])
  return
 if mode(sim, u) != "Air" and not f.war: return
 var foes = sim.cities.filter(func(c): return c.owner in f.war)
 var near = sim.bases(u)
 if foes and near:
  foes.sort_custom(func(a, b): return sim.world.near(a.at, u.at) < sim.world.near(b.at, u.at))
  near.sort_custom(func(a, b): return sim.world.near(a, foes[0].at) < sim.world.near(b, foes[0].at))
  if sim.world.near(near[0], foes[0].at) + 1 < sim.world.near(u.at, foes[0].at):
   sim.rebase(u, near[0])
   return
 if mode(sim, u) == "Air": u.defend = true
