extends RefCounted
## The race for worlds, stars and galaxies: how many a victory asks for, how many a rival wants, and how it goes and gets them.

## Places of the age's own map that a victory asks for, never more than half of what the map offers.
const NEED = {"planetary": 4, "stellar": 5, "galactic": 3}
const SCALES = ["planetary", "stellar", "galactic"]
const WORDS = {"planetary": ["Worlds", "worlds beyond the home world", "world"], "stellar": ["Stars", "other star systems", "star"], "galactic": ["Galaxies", "other galaxies", "galaxy"]}
const LAND = ["Terrestrial", "Moon", "Dwarf", "Gas giant", "Ice giant"]

static func scale_of(sim): return SCALES[clampi(sim.win_age() - sim.PLANETARY, 0, 2)]
## Every place of a scale where people could live, the home aside.
static func lands(sim, scale):
 match scale:
  "planetary":
   var out = []
   for b in sim.system.bodies: for o in [b] + b.moons: if not sim.Realms.home(sim, o.name) and sim.Realms.kind(sim, scale, o.name) in LAND: out.append(o.name)
   return out
  "stellar": return sim.galaxy.systems.filter(func(s): return s.habitable > 0 and not sim.Realms.home(sim, s.name)).map(func(s): return s.name)
 return sim.cosmos.galaxies.filter(func(g): return not sim.Realms.home(sim, g.name) and not sim.Doom.ruin(sim, g.name)).map(func(g): return g.name)
static func need(sim, scale = scale_of(sim)): return clampi(lands(sim, scale).size() / 2, 1, NEED[scale])
## A place is held by the people who live there, by a claim to its star, or by a station of yours over it.
static func held(sim, f, scale):
 if not f.has("space") or not f.has("stars"): return []
 var out = sim.Townships.places(sim, f).filter(func(e): return e[0] == scale).map(func(e): return e[1])
 if f.has("realm"): for k in sim.Realms.stations(f): if k not in out and not sim.Realms.home(sim, k) and scale_at(sim, k) == scale: out.append(k)
 return out
static func scale_at(sim, k): return "stellar" if sim.galaxy.find(k) >= 0 else ("galactic" if sim.cosmos.find(k) >= 0 else "planetary")
static func mine(sim, f, scale = scale_of(sim)): return held(sim, f, scale).size()
static func short(sim, f): return "%s %d of %d" % [WORDS[scale_of(sim)][0], mine(sim, f), need(sim)]
## Places past the number asked for go on counting, a little each, up to the same number again.
static func extra(sim, f): return clampf(float(mine(sim, f) - need(sim)) / need(sim), 0.0, 1.0)
## Progress on a path, with the places held as a quarter of it. Only a path that is done reads as full.
static func weigh(sim, f, part, done):
 var n = mine(sim, f)
 var v = clampf(part, 0.0, 1.0) * 0.75 + 0.25 * minf(1.0, n / float(need(sim))) + 0.1 * extra(sim, f)
 return 1.0 if done and n >= need(sim) else minf(v, 0.99)
## Who holds the most of the age's places: [the people, how many], or nobody.
static func leader(sim):
 var best = null
 var most = 0
 for f in sim.players:
  if f.has("dormant"): continue
  var n = mine(sim, f)
  if n > most:
   most = n
   best = f
 return [best, most]

# ---- what a rival wants, and how it goes after it

## How many places of a scale a people goes for. It grows with its age, its wealth, its level and its temper.
static func goal(sim, f, scale):
 var kind = sim.Temperament.kind(f)
 var n = need(sim, scale) + int(sim.options.get("difficulty", 1)) - 1
 n += 2 * clampi(f.age - sim.PLANETARY - SCALES.find(scale), 0, 2)
 n += mini(3, int(f.stock.get("Gold", 0) / 2500))
 n += int(kind in ["Conqueror", "Merchant", "Builder", "Opportunist"]) - int(kind == "Isolationist")
 if scale == scale_of(sim): n += 1
 return clampi(n, 2, maxi(2, ceili(lands(sim, scale).size() * 0.7)))

## How much is under way at once.
static func wave(sim, f): return clampi(1 + sim.Rival.wits(sim) + int(f.stock.get("Components", 0) / 40), 1, 4)

## What a place is worth: living worlds first, then rich moons and belts, then what lies on the way or under a rival's nose.
static func worth(sim, f, scale, k):
 var R = sim.Realms
 var v = 0.0
 match scale:
  "planetary":
   v = {"Terrestrial": 5.0, "Moon": 4.0, "Belt": 3.0, "Gas giant": 3.0, "Dwarf": 2.5, "Ice giant": 2.5, "Comet": 0.5}.get(R.kind(sim, scale, k), 0.0)
   if sim.breathable(f, k): v += 4.0
  "stellar":
   var s = sim.galaxy.systems[sim.galaxy.find(k)]
   v = 3.0 * minf(s.habitable, 2.0) + 0.2 * s.worlds + 2.0 * int(R.stands(f, k).size() > 0)
  _: v = 4.0
 # One that a rival has its eye on goes first, and one that a rival at peace already lives on goes last.
 for o in sim.players:
  if o.id == f.id or not o.has("realm"): continue
  if R.station_at(o, k): v += 1.0
  if sim.Armada.holds(sim, o, scale, k): v -= 1.5
 return v

static func near(sim, s, k): return sim.Armada.where(sim, s.scale, k).distance_to(sim.Armada.where(sim, s.scale, s.at)) / sim.Armada.leap(sim, s)
static func bound(sim, r, test, scale, k): return r.fleet.any(func(x): return x.scale == scale and test.call(x) and (x.at == k and not x.to or x.to and sim.Armada.goal_of(x) == k))

## Sends a craft to the best of these that it can reach. Ways are costly to work out, so only the first few are tried.
static func go(sim, f, s, spots):
 var vals = {}
 for k in spots: vals[k] = worth(sim, f, s.scale, k) - 1.2 * near(sim, s, k)
 spots.sort_custom(func(a, b): return vals[a] > vals[b])
 for k in spots.slice(0, 4): if sim.Armada.send_check(sim, f, s, k) == "": return sim.Armada.send(sim, f, s, k) == ""
 return false

static func sites(sim, scale):
 match scale:
  "planetary":
   var out = lands(sim, scale)
   for k in [sim.system.part("Belt")]: if k and k not in out: out.append(k)
   return out
 return lands(sim, scale)

## Whether settlers could set up home there the day they arrive.
static func ready(sim, f, scale, k):
 if scale == "planetary": return not sim.settled(f, k) and f.space.probed.has(k) and sim.settle_check({"at": k, "to": "", "scale": scale}) == ""
 return sim.Armada.found_check(sim, f, {"unit": {"kind": sim.Armada.SETTLERS[scale]}, "at": k, "to": "", "scale": scale}) == ""

static func think(sim, f):
 var R = sim.Realms
 var A = sim.Armada
 var r = R.state(f)
 for s in r.fleet.duplicate():
  if s.to or s not in r.fleet: continue
  if A.probe(s):
   if R.survey_check(sim, f, s) == "": R.survey(sim, f, s)
   else: go(sim, f, s, sites(sim, s.scale).filter(func(k): return k != s.at and not R.probed(sim, f, s.scale, k) and not bound(sim, r, A.probe, s.scale, k)))
  elif A.station(s):
   if not R.home(sim, s.at) and R.probed(sim, f, s.scale, s.at) and R.establish_check(sim, f, s) == "": R.establish(sim, f, s)
   else: go(sim, f, s, sites(sim, s.scale).filter(func(k): return k != s.at and R.probed(sim, f, s.scale, k) and not R.station_at(f, k) and not bound(sim, r, A.station, s.scale, k)))
  elif R.settler(s):
   if not R.home(sim, s.at) and ready(sim, f, s.scale, s.at):
    if s.scale == "planetary": ground(sim, f, s)
    else: A.found(sim, f, s)
   else: go(sim, f, s, sites(sim, s.scale).filter(func(k): return k != s.at and ready(sim, f, s.scale, k) and not bound(sim, r, R.settler, s.scale, k)))
 # Guns first every third time, so that what is won can be kept. Then places, the widest map before the narrower ones.
 if (sim.turn + f.id) % 2: return
 var maps = SCALES.filter(func(k): return R.open(sim, f, k))
 maps.reverse()
 for scale in maps: muster(sim, f, scale)
 for scale in maps: order(sim, f, scale)

## A town goes down on the first open tile after one drawn by lot.
static func ground(sim, f, s):
 var n = sim.world_frame(s.at).tiles.size()
 var from = 12 + absi(hash([s.at, sim.turn, f.id])) % maxi(1, n - 24)
 for j in 6: if sim.settle_world(s, (from + j * 7) % n) == "": return

static func order(sim, f, scale):
 var R = sim.Realms
 var A = sim.Armada
 var r = R.state(f)
 var hub = R.home_of(sim, scale)
 var most = wave(sim, f)
 var have = mine(sim, f, scale)
 var left = goal(sim, f, scale) - have
 # Stations hold a place, and people make it worth having. So settlers are counted for themselves.
 var empty = left + have - sim.Townships.places(sim, f).filter(func(e): return e[0] == scale).size()
 if empty <= 0: return
 # A surveyed star within reach of a relay can be claimed for antimatter, and that is the quickest way.
 if scale == "stellar" and left > 0:
  for k in sites(sim, scale).filter(func(k): return f.stars.probed.has(k) and not R.held(sim, f, k)).slice(0, 12): if R.claim(sim, f, k) == "":
   left -= 1
   break
 # What already flies or is being built, by class.
 var busy = {"Probe": 0, "Station": 0, "Settler": 0}
 for x in r.fleet: if x.scale == scale and busy.has(A.class_of(x.unit.kind)): busy[A.class_of(x.unit.kind)] += 1
 for j in r.get("yard", []): if j.get("scale", "") == scale and busy.has(A.class_of(j.kind)): busy[A.class_of(j.kind)] += 1
 var all = sites(sim, scale)
 var seen = all.filter(func(k): return R.probed(sim, f, scale, k))
 var open = seen.filter(func(k): return ready(sim, f, scale, k)).size()
 var bare = seen.filter(func(k): return not R.station_at(f, k) and (scale == "planetary" or not A.holds(sim, f, scale, k))).size()
 var want = {"Settler": mini(mini(open, empty), most) - busy.Settler,
  "Station": mini(mini(bare, most), left if left > 0 or scale == "planetary" else empty - open) - busy.Station,
  "Probe": mini(mini(all.size() - seen.size(), most), left + 1 - (seen.size() - have)) - busy.Probe}
 # Every settlement of this map can build them. The home yard may wait for its parts, the others start only what they can pay.
 var yards = [hub] + R.stations(f).keys().filter(func(k): return k != hub and k in all) + sim.Townships.places(sim, f).filter(func(e): return e[0] == scale and not R.station_at(f, e[1])).map(func(e): return e[1])
 for c in ["Settler", "Station", "Probe"]:
  var k = A.newest(sim, f, c, scale)
  if k == "" or not sim.has(A.spec(sim, k)[0], f) and k not in ["Settler"]: continue
  for y in yards:
   if want[c] <= 0: break
   var line = R.queue(f, y)
   if line.filter(func(j): return A.class_of(j.kind) in ["Settler", "Station", "Probe"]).size() > (most if y == hub else 0): continue
   if A.build_check(sim, f, k, y, scale): continue
   var paid = R.dues(sim, f, k, y) == ""
   # The narrower maps leave something over for the widest one these people have reached.
   if scale != top(sim, f) and R.purse(sim, f, "Components", y) < 12 and y == hub: continue
   if not paid and (y != hub or line.size() > 1): continue
   # Gold is for this before anything else, and in the yard these go ahead of walls and works.
   if paid and sim.Rival.wits(sim) > 0 and f.stock.get("Gold", 0) > 1.5 * R.gold(sim, f, k) + 150 and R.buy(sim, f, k, y, scale) == "": pass
   else:
    R.order(sim, f, k, y, scale)
    var j = f.realm.yard.back()
    for n in line.size(): R.sooner(f, j)
   want[c] -= 1

static func top(sim, f):
 for k in ["galactic", "stellar"]: if sim.Realms.open(sim, f, k): return k
 return "planetary"

# ---- fleets: what to build, where to stand and when to strike

static func guns(sim, f, scale): return f.realm.fleet.filter(func(s): return s.scale == scale and sim.Armada.warship(sim, s))
## Warships a people keeps on a map: more as it holds more, and more still in war.
static func fleet_goal(sim, f, scale):
 var n = 1 + int(mine(sim, f, scale) / 2.5) + int(scale == top(sim, f)) + sim.Rival.wits(sim) / 2
 n = ceili(n * (0.7 + 0.7 * sim.Temperament.part(f, "war")))
 return clampi(n + (3 if f.war or f.has("design") else 0), 1, 12)

static func muster(sim, f, scale):
 var R = sim.Realms
 var A = sim.Armada
 var hub = R.home_of(sim, scale)
 var ours = guns(sim, f, scale)
 var under = f.realm.get("yard", []).filter(func(j): return j.get("scale", "") == scale and A.role(j.kind) != "")
 var n = ours.size() + under.size()
 var most = fleet_goal(sim, f, scale)
 if n >= most or under.size() > 1 + int(not f.war.is_empty()): return
 # In quiet years half a fleet is enough until the land is taken.
 if f.war.is_empty() and n * 2 >= most and (sim.turn / 2 + f.id) % 3: return
 if A.YARD[scale] not in R.stands(f, hub):
  if not R.queue(f, hub).any(func(j): return j.kind == A.YARD[scale]) and R.build_check(sim, f, A.YARD[scale], hub) == "": R.build(sim, f, A.YARD[scale], hub)
  return
 var k = pick(sim, f, scale, ours)
 if k == "" or A.build_check(sim, f, k, hub, scale) or R.dues(sim, f, k, hub): return
 if f.war and f.stock.get("Gold", 0) > 2 * R.gold(sim, f, k) and R.buy(sim, f, k, hub, scale) == "": return
 R.order(sim, f, k, hub, scale)

## The hull that does most against what the enemy flies, and of which the fleet has fewest.
static func pick(sim, f, scale, ours):
 var A = sim.Armada
 var enemy = []
 for id in f.war: if id < sim.players.size() and sim.players[id].has("realm"): enemy.append_array(guns(sim, sim.players[id], scale))
 var best = ""
 var high = 0.0
 for k in A.roster(sim, f, scale):
  var row = A.spec(sim, k)
  if A.HIRE.has(k) or A.role(k) in ["", "Ballistic"]: continue
  var same = ours.filter(func(s): return A.role(s.unit.kind) == A.role(k)).size()
  var v = row[2] / sqrt(maxf(20.0, row[1])) / (1.0 + 0.5 * same)
  # One tender and one carrier to every four of the others.
  if A.role(k) == "Support": v = 40.0 if ours.size() >= 4 * (same + 1) else 0.0
  elif A.role(k) == "Carrier" and ours.size() < 4 * same: v = 0.0
  if enemy: v *= enemy.reduce(func(n, x): return n + A.edge(k, x.unit.kind) / A.edge(x.unit.kind, k), 0.0) / enemy.size()
  if v > high:
   high = v
   best = k
 return best

## Where the enemy can be hit, the weakest and nearest first: [[place, how strong it is], ...]. Worked out once a turn.
static func fronts(sim, f, s):
 var r = f.realm
 if r.get("fronts", {}).get("turn", -1) != sim.turn: r.fronts = {"turn": sim.turn}
 if r.fronts.has(s.scale): return r.fronts[s.scale]
 var A = sim.Armada
 var hub = sim.Realms.home_of(sim, s.scale)
 var out = []
 for k in A.hostile(sim, f, {"scale": s.scale, "at": hub, "to": "", "unit": s.unit}):
  var n = 0.0
  for e in A.foes(sim, f, {"scale": s.scale, "at": hub, "to": "", "unit": s.unit}, k):
   if e.has("folk"): n += 60.0
   elif e.has("fleet"): n += A.stand(sim, sim.players[e.who], e.fleet) + A.shield(sim, sim.players[e.who], k)
   else: n += 30.0 + A.shield(sim, sim.players[e.who], k)
  # What stands on our own doorstep is met first.
  var close = 60.0 if sim.Realms.home(sim, k) or k in held(sim, f, s.scale) else 0.0
  out.append([k, n, n + 15.0 * near(sim, {"scale": s.scale, "at": hub, "unit": s.unit}, k) - close])
 out.sort_custom(func(a, b): return a[2] < b[2])
 r.fronts[s.scale] = out
 return out

## Orders for one warship. They strike together, hurt ones go home to mend, and in quiet years they stand over what is ours.
static func command(sim, f, s):
 var R = sim.Realms
 var A = sim.Armada
 var wits = sim.Rival.wits(sim)
 var hub = R.home_of(sim, s.scale)
 if s.unit.hp < 45 and wits > 0:
  if s.at != hub and not R.station_at(f, s.at) and A.send_check(sim, f, s, hub) == "": A.send(sim, f, s, hub)
  else: s.guard = true
  return true
 var ours = guns(sim, f, s.scale)
 if f.war:
  var line = fronts(sim, f, s)
  var close = line.filter(func(e): return A.strike_check(sim, f, s, e[0]) == "")
  var beside = ours.filter(func(x): return x.at == s.at and not x.to).reduce(func(n, x): return n + R.might(sim, f, x), 0.0)
  if close and (wits < 1 or beside >= close[0][1] * 0.6 or R.home(sim, close[0][0])): return A.strike(sim, f, s, close[0][0]) == ""
  if line and s.unit.hp > 60:
   # The whole fleet goes for one place, once it is strong enough for it. Until then it gathers at home.
   var fit = ours.filter(func(x): return x.unit.hp > 60)
   var force = fit.reduce(func(n, x): return n + R.might(sim, f, x), 0.0)
   var mark = line.filter(func(e): return e[0] != s.at and (wits < 1 or force >= e[1] * (1.1 if wits > 1 else 0.8)))
   if mark and (wits < 1 or beside >= mark[0][1] * 0.8): if A.send_check(sim, f, s, mark[0][0]) == "": return A.send(sim, f, s, mark[0][0], true) == ""
   if mark and s.at != hub and A.send_check(sim, f, s, hub) == "": return A.send(sim, f, s, hub) == ""
  s.guard = true
  return true
 # Two stay over the home yard. The others each take a place of ours where nobody stands watch.
 if ours.filter(func(x): return x.at == s.at and not x.to).size() > (2 if s.at == hub else 1):
  var bare = held(sim, f, s.scale).filter(func(k): return not ours.any(func(x): return x.at == k and not x.to or x.to and A.goal_of(x) == k))
  if bare and go(sim, f, s, bare): return true
 return false
