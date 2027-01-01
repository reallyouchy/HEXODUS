extends RefCounted
## Aircraft, missiles and nuclear arms. All of them live in cities. An aircraft flies out, does its work and is
## home before the turn ends. Missiles and bombs are spent. Nuclear arms need something to carry them: the
## atomic bomb a bomber, the nuclear missile a silo, a submarine or an aircraft.

const NUKES = ["Atomic bomb", "Nuclear missile"]
const CARRIERS = {"Atomic bomb": ["Bomber", "Stealth bomber", "Stratospheric bomber", "Antimatter bomber", "Eclipse bomber"], "Nuclear missile": ["Bomber", "Stealth bomber", "Jet fighter", "Air wing", "Stratospheric bomber", "Swarm fighter", "Star fighter", "Antimatter bomber", "Phase fighter", "Eclipse bomber"]}
const SUB_RANGE = 9
const SILO_RANGE = 15
const GUARD = 6
const PATROL = 4
## Guns and missiles on wheels: they need no order, and fire once a turn at what flies within three tiles.
const FLAK = ["Mobile air defense"]
const SCREEN = 3

## How many aircraft fit on a ship's deck: two on the first carriers, three from the Planetary Age.
static func deck(sim, kind): return 0 if sim.Warfare.arm(kind) != "Carrier" else (2 if kind in ["Aircraft carrier", "Supercarrier"] else 3)
## The carriers of this aircraft's people that still have room for it.
static func decks(sim, u):
 if mode(sim, u) != "Air": return []
 return sim.units.filter(func(v): return v.owner == u.owner and v.uid != u.get("aboard", -1) and deck(sim, v.kind) > cargo(sim, v).size())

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
 # A blow against a settlement falls on the settlement, never on whoever stands in it.
 if c and c.owner != u.owner: return c if c.owner in f.war else null
 if id in f.vision:
  for v in sim.units: if v.at == id and v.owner in f.war and not sim.Warfare.unseen(sim, f, v): return v
 var q = sim.post_at(id)
 if q and q.id in f.war: return q
 return null

## What stands on enemy ground here that bombs could wreck.
static func works_at(sim, id):
 var t = sim.world.tiles[id]
 return t.improvement if t.improvement else (t.get("building", "") if t.get("building", "") else (t.road if sim.Highways.ranked(t) > 1 else ("Power lines" if t.get("cable", false) else ("Water main" if t.get("pipe", false) else ""))))

static func check(sim, u, id):
 var p = platform(sim, u)
 if p.has("why"): return p.why
 var f = sim.players[u.owner]
 # Missiles and nuclear arms can be sent anywhere in range, whatever is there or not.
 var free = mode(sim, u) == "Missile" or u.kind in NUKES
 if not free and not f.seen.has(id): return "You have never seen that land"
 if sim.world.near(p.at, id) > p.range + 0.44: return "Beyond the range of %d tiles" % p.range
 var t = sim.world.tiles[id]
 var prey = enemy_at(sim, u, id)
 if prey: return ""
 var town = sim.city_at(id)
 if town and town.owner == u.owner: return "That is your own city"
 # No war is needed to use a weapon. Using it is what starts one: see wronged().
 if free: return ""
 if town: return "Declare war in diplomacy first"
 var post = sim.post_at(id)
 if post: return "Declare war on %s first" % post.label
 if t.owner >= 0 and t.owner != u.owner and t.owner not in f.war: return "Declare war in diplomacy first"
 if t.owner in f.war and works_at(sim, id): return ""
 return "Nothing to strike there"

static func targets(sim, u):
 var p = platform(sim, u)
 if p.has("why") or (sim.UNITS[u.kind][2] <= 0 and u.kind not in NUKES): return []
 # The same rules as check(), with everything that holds for the whole sweep worked out once.
 var f = sim.players[u.owner]
 var free = mode(sim, u) == "Missile" or u.kind in NUKES
 var far: float = p.range + 0.44
 var tiles: Array = sim.world.tiles
 var towns = {}
 for c in sim.cities: if not towns.has(c.at): towns[c.at] = c.owner in f.war or free and c.owner != u.owner
 var posts = {}
 for q in sim.posts: if not posts.has(q.at): posts[q.at] = q.id in f.war or free
 var foes = {}
 for v in sim.units: if v.owner in f.war and not towns.has(v.at) and not sim.Warfare.unseen(sim, f, v): foes[v.at] = true
 var out = []
 for i: int in sim.world.patch(p.at, p.range + 1):
  if (not free and not f.seen.has(i)) or sim.world.near(p.at, i) > far: continue
  if towns.get(i, false) or posts.get(i, false) or (foes.has(i) and f.vision.has(i)):
   out.append(i)
   continue
  if towns.has(i) or posts.has(i): continue
  var holder = tiles[i].owner
  var hostile = holder in f.war
  if not free and holder >= 0 and holder != u.owner and not hostile: continue
  if free or (hostile and works_at(sim, i)): out.append(i)
 return out

## The nearest enemy aircraft on guard over a tile. A defender covers six tiles round its city, a patrol four
## round the tile it circles. Each rises once a turn.
static func guard(sim, u, id):
 var best = null
 for d in sim.units:
  if d.owner == u.owner or d.owner not in sim.players[u.owner].war or d.get("rose", -1) == sim.turn: continue
  if d.kind in FLAK:
   if sim.world.near(d.at, id) <= SCREEN + 0.44 and (best == null or sim.power(d) > sim.power(best)): best = d
   continue
  # Nothing that flies finds a stealth bomber. Only guns on the ground below it do.
  if mode(sim, d) != "Air" or u.kind == "Stealth bomber": continue
  var beat = d.get("patrol", -1)
  if (d.defend and sim.world.near(d.at, id) <= GUARD) or (beat >= 0 and sim.world.near(beat, id) <= PATROL):
   if best == null or sim.power(d) > sim.power(best): best = d
 return best

static func weapon(sim, u): return mode(sim, u) == "Missile" or u.kind in NUKES
## Everyone at peace with this people whom the weapon would hit there. Using it is an act of war against them all.
static func wronged(sim, u, id):
 if not weapon(sim, u): return []
 var ring = [id] + (sim.world.tiles[id].adj if u.kind in NUKES else [])
 var out = {}
 for i in ring: if sim.world.tiles[i].owner >= 0: out[sim.world.tiles[i].owner] = true
 for c in sim.cities: if c.at in ring: out[c.owner] = true
 for q in sim.posts: if q.at in ring and not q.get("fallen", false): out[q.id] = true
 for v in sim.units: if v.at in ring and v.get("aboard", -1) < 0: out[v.owner] = true
 return out.keys().filter(func(k): return k != u.owner and k not in sim.players[u.owner].war)

## Send it. Returns "" when it flew, whatever became of it.
static func launch(sim, u, id):
 var why = check(sim, u, id)
 if why: return why
 for k in wronged(sim, u, id): sim.provoke(k)
 var p = platform(sim, u)
 var plane = u if mode(sim, u) == "Air" else (p.carrier if p.carrier and mode(sim, p.carrier) == "Air" else null)
 var nuke = u.kind in NUKES
 var word = {"from": p.at, "to": id, "kind": plane.kind if plane else u.kind, "nuke": nuke, "back": plane != null, "stopped": false, "owner": u.owner, "bomb": u.kind}
 u.mp = 0
 if p.carrier:
  p.carrier.mp = 0
  if p.by == "submarine": p.carrier.struck_at = sim.turn
 for v in [u, plane]:
  if v:
   v.defend = false
   v.patrol = -1
 var prey = enemy_at(sim, u, id)
 var victim = (prey.id if prey.has("label") else prey.owner) if prey else sim.world.tiles[id].owner
 var f = sim.players[u.owner]
 # Ballistic missiles climb above every fighter; aircraft and cruise missiles can be met.
 var d = guard(sim, u, id) if plane or u.kind == "Cruise missile" else null
 var softened = false
 if d:
  d.rose = sim.turn
  var flyer = plane if plane else u
  flyer.hp -= int(sim.power(d) * 0.45) if plane else 60
  if plane and d.kind not in FLAK: d.hp -= int(sim.power(plane) * (0.12 if plane.kind == "Bomber" else 0.3))
  if d.hp <= 0: sim.units.erase(d)
  softened = true
  sim.log_event(d.owner, ("%s opened fire on a %s" if d.kind in FLAK else "%s rose to meet a %s") % [sim.unit_name(d), word.kind.to_lower()])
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
  sim.log_event(u.owner, "%s destroyed a %s" % [u.kind, what.to_lower()] if what else "%s struck open ground" % u.kind)
  if what and victim >= 0 and victim != u.owner and victim < sim.players.size(): sim.log_event(victim, "A %s destroyed your %s" % [u.kind.to_lower(), what.to_lower()])
  u.xp += 1
  if mode(sim, u) == "Missile": sim.units.erase(u)
 if victim >= 0 and victim < sim.players.size() and victim != u.owner: sim.remember(sim.players[victim], u.owner, 1.0, sim.label(u.owner) + " struck from the air")
 word.victim = victim
 sim.strikes.append(word)
 return ""

static func wreck(sim, id):
 var t = sim.world.tiles[id]
 var what = works_at(sim, id)
 sim.Strata.blame(sim, id, "bombed into rubble")
 if t.improvement: sim.Instead.wreck(sim, id)
 elif t.get("building", ""):
  for c in sim.cities:
   if c.get("sites", {}).get(what, -1) == id:
    sim.Instead.damage(sim, c, what)
 elif what:
  if what in ["Power lines", "Water main"]: t.erase("cable" if what == "Power lines" else "pipe")
  else: t.road = "Path"
  sim.lane_cache.clear()
 sim.work_cache.clear()
 sim.shifts.clear()
 return what

## Turns the ash of each weapon stays deadly, and what a turn in it costs troops and cities.
const ASH = {"Atomic bomb": 8, "Nuclear missile": 12, "Antimatter bomb": 4}
const BURN = 18
static func hot(sim, id): return sim.world.tiles[id].get("fallout", 0) > sim.turn

## A nuclear explosion levels the tile it hits and the ring around it, seven tiles in all. Nothing people have
## raised is left there but the wonders. The ground then lies under radioactive ash.
static func blast(sim, u, id, far = 1):
 var f = sim.players[u.owner]
 var ring = [id] + sim.world.tiles[id].adj if far < 2 else Array(sim.world.patch(id, 2))
 var dead = 0
 var hurt = {}
 for v in sim.units.duplicate():
  if v.at not in ring or v.get("aboard", -1) >= 0: continue
  hurt[v.owner] = true
  v.hp -= 200 if v.at == id else 85
  if v.hp <= 0:
   sim.units.erase(v)
   dead += 1
 for v in sim.beasts.duplicate(): if v.at in ring: sim.beasts.erase(v)
 for c in sim.cities:
  # Buildings that stand on their own tile outside the ring survive; whatever is in town does not.
  var struck = ring.any(func(i): return i == c.at or i in c.get("merged", []))
  for k in c.built.duplicate():
   if k in sim.WONDERS: continue
   var site = c.get("sites", {}).get(k, -1)
   if site in ring or (struck and site < 0):
    sim.Instead.damage(sim, c, k)
  if not struck: continue
  hurt[c.owner] = true
  var center = c.at == id
  var share = 0.35 if center else 0.55
  c.pop = maxi(1, int(c.pop * share))
  if c.has("people"): c.people = maxf(0.2, c.people * share)
  c.census = c.pop
  c.armor = 0
  c.hp = 1 if center else maxi(1, c.hp - 80)
  c.prod = 0
  c.job = ""
  c.queue = []
  c.erase("paid")
  sim.blight(c, 4)
 for q in sim.posts:
  if q.at in ring: q.hp = 1 if q.at == id else maxi(1, q.hp - 80)
 for i in ring:
  var t = sim.world.tiles[i]
  if t.owner >= 0: hurt[t.owner] = true
  sim.Instead.wreck(sim, i)
  t.road = ""
  t.erase("cable")
  t.erase("pipe")
  t.fallout = sim.turn + ASH[u.kind]
  t.burnt = sim.turn
 sim.lane_cache.clear()
 sim.work_cache.clear()
 sim.shifts.clear()
 f.nuked = f.get("nuked", 0) + 1
 f.scars = f.get("scars", []) + ring
 sim.fallout(id)
 sim.log_event(u.owner, "%s fell. %d units were lost in the blast, and ash covers %d tiles for %d turns" % [u.kind, dead, ring.size(), ASH[u.kind]])
 for who in hurt:
  if who != u.owner and who < sim.players.size(): sim.log_event(who, "%s used a %s   ·   everything within the blast is gone, and the ash will kill for %d turns" % [sim.label(u.owner), u.kind.to_lower(), ASH[u.kind]])

## A turn in the ash: troops sicken, and cities lose people and strength.
static func smoulder(sim, f):
 var sick = 0
 for u in sim.troops(f.id):
  if u.get("aboard", -1) >= 0 or not hot(sim, u.at): continue
  u.hp -= BURN
  sick += 1
 if sick: sim.log_event(f.id, "Radioactive ash burned %d of your units" % sick)
 for c in sim.towns(f.id):
  if not hot(sim, c.at): continue
  c.hp = maxi(1, c.hp - BURN)
  c.armor = 0
  if c.has("people"): c.people = maxf(0.2, c.people * 0.94)
  if c.pop > 1 and sim.turn % 2 == 0: c.pop -= 1
  c.census = c.pop
  c.pollution = c.get("pollution", 0.0) + 2.0
  sim.log_event(f.id, "%s suffers under radioactive ash   ·   %d turns left" % [c.name, sim.world.tiles[c.at].fallout - sim.turn])
 if f.id == 0: for q in sim.posts: if q.at >= 0 and hot(sim, q.at): q.hp = maxi(1, q.hp - BURN)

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
  if sim.Warfare.arm(v.kind) == "Submarine" and v.owner == u.owner and sim.world.near(v.at, u.at) < 1.5 and cargo(sim, v).is_empty(): return v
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
   elif mode(sim, u) == "Air" and sim.city_at(u.at) and sim.city_at(u.at).owner == u.owner: u.erase("aboard")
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
 if u.kind in NUKES and not f.war.any(func(w): return w < sim.players.size() and sim.players[w].get("nuked", 0) > 0): return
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
