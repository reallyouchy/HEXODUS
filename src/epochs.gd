extends RefCounted
## The climate of the ages. The Stone era opens in a glacial period: ice and tundra reach far toward the middle of the
## world, and draw back as the peoples come to the New Stone age. After that every age has one spell of weather of its own,
## some kind and some cruel. Industry then warms the world for good (see climate.gd), until the makers of the planetary age
## learn to set it as they please.
##
## All of it is one number, how far the world stands from its usual warmth, and one rule that says what grows at that warmth.
## Every tile keeps the country it had, so what the ice took comes back when the ice goes.
const GLACIAL = -5.0
## The mean age of the living peoples between which the ice goes.
const THAW = [0.5, 1.9]
## What a degree is worth on the scale from pole to equator.
const COLDER = 0.1
const WARMER = 0.036
## The ice caps feel warmth more than anything else does.
const CAPS = 3.5
## What the caps hold: metres of sea when all of them are gone, and how many degrees that is worth to a low coast.
const HELD = 7.0
const PUSH = 1.2
## Each age has its spell: [name, what it does, degrees, turns, odds of disasters, kind of harvest, what it was like on Earth].
const SPELLS = {
1: ["The cold comes back", "The ice halts for a while, and blizzards are twice as likely", -1.5, 10, {"Blizzard": 2.0, "Avalanche": 1.4}, "", "So it went some 12,900 years ago, in the Younger Dryas"],
2: ["The green desert", "Rain reaches the dry lands. Desert and savannah give +1 food, and rivers flood more often", 0.3, 14, {"Flood": 1.4, "Drought": 0.2, "Sandstorm": 0.2}, "green", "The Sahara was grassland with lakes until about 5,500 years ago"],
3: ["The drying", "The rains move off. Savannah and dry grassland away from water give 1 less food", 0.2, 10, {"Drought": 1.8, "Sandstorm": 1.8}, "dry", "The Sahara dried out as the first cities rose"],
4: ["The great drought", "Year after year without rain. Savannah and dry grassland away from water give 1 less food, and droughts and locusts are far more likely", 0.2, 12, {"Drought": 2.4, "Locusts": 2.0, "Wildfire": 1.5}, "dry", "A drought 4,200 years ago helped to bring down Akkad and the Old Kingdom"],
5: ["The mild centuries", "Warm, steady weather. Farms in cool country give +1 food", 0.4, 14, {"Blizzard": 0.5, "Drought": 0.7}, "mild", "Rome grew in weather like this"],
6: ["The dim sun", "Ash from far volcanoes veils the sky. Farms in cool country give 1 less food", -1.0, 8, {"Blizzard": 1.8, "Eruption": 1.5}, "cold", "In 536 the sun gave its light without brightness for more than a year"],
7: ["The warm centuries", "Long summers. Farms in cool country give +1 food", 0.5, 14, {"Blizzard": 0.5, "Drought": 1.2}, "mild", "Vines grew in England and the Norse farmed in Greenland"],
8: ["The years of rain", "The sun hardly shows. Farms on rivers and in wetland give 1 less food, and floods are twice as likely", -0.3, 9, {"Flood": 2.2, "Plague": 1.5}, "sodden", "The rains of 1315 began the Great Famine"],
9: ["The little ice age", "Rivers freeze and harvests come late. Farms in cool country give 1 less food", -0.8, 14, {"Blizzard": 2.0, "Avalanche": 1.5, "Hurricane": 0.7}, "cold", "The Thames froze hard enough for fairs"],
10: ["The year without a summer", "One great eruption cools the whole world for a short while. Farms in cool country give 1 less food", -1.2, 5, {"Blizzard": 1.8}, "cold", "Tambora, 1815"],
11: ["The restless ocean", "Warm water slides across the seas, and storms, floods, fires and droughts all come more often", 0.3, 9, {"Hurricane": 1.8, "Flood": 1.6, "Drought": 1.6, "Wildfire": 1.6}, "", "El Niño"]}
const ICE_AGE = ["Glacial period", "Ice and tundra reach far beyond the poles, the sea stands 120 metres lower and land bridges join the shores. Blizzards are twice as likely. It ends as the peoples of the world come to the New Stone age", {"Blizzard": 2.0, "Avalanche": 1.3, "Hurricane": 0.4, "Wildfire": 0.5, "Tornado": 0.5}]
const LAND = ["Ice", "Tundra", "Taiga", "Forest", "Grassland", "Savannah", "Desert", "Bog"]
## What a people that commands the climate can ask of it: [degrees, name, what it brings].
const AIMS = [[-1.0, "Cooler", "Ice returns to the poles, the sea falls and storms grow rarer. Farms in cool country give 1 less food"],
[0.0, "As it was", "The warmth the world had before the first engines"],
[1.0, "Milder", "Tundra turns to woodland, and farms in cool country give +1 food. Storms come a little more often"]]
const SKIES = [["calm", "Calm skies", "Storms, floods, fires and droughts strike your cities a quarter as often and a grade weaker"],
["rain", "Rain on time", "Farms away from water in your land give +1 food, and no drought reaches your cities"]]

static func book(sim) -> Dictionary:
 if not sim.options.has("clime"):
  # A game from before this keeps the world it knows, and hears nothing of the ages it has left behind.
  sim.options.clime = {"nature": 0.0, "tuned": 0.0, "ice": false, "done": SPELLS.keys().filter(func(a): return a <= mean_age(sim)), "log": []}
 return sim.options.clime

## The age of the world: the mean of all the peoples that live in it.
static func mean_age(sim) -> float:
 var sum = 0.0
 var n = 0
 for f in sim.players:
  if f.has("dormant"): continue
  sum += f.age
  n += 1
 return sum / maxi(1, n)

static func spell(sim) -> Array: return SPELLS.get(int(book(sim).get("spell", [-1])[0]), [])
## A game of longer or shorter ages has longer or shorter spells, so that each stays within its age.
static func lasts(sim, a) -> int: return maxi(3, roundi(SPELLS[a][3] * sim.breadth()))
static func spell_left(sim) -> int: return maxi(0, int(book(sim).get("spell", [0, 0])[1]) - sim.turn)
static func icy(sim) -> bool: return book(sim).nature < -0.75
static func natural(sim) -> float: return book(sim).nature + (spell(sim)[2] if spell(sim) else 0.0)
static func tuned(sim) -> float: return book(sim).tuned
## How far the world stands from its usual warmth, in degrees.
static func total(sim) -> float: return natural(sim) + tuned(sim) + sim.society.warming

## What the sky does of itself to the odds of a disaster.
static func odds(sim, kind) -> float:
 var e = spell(sim)
 var k = float(e[4].get(kind, 1.0)) if e else 1.0
 if icy(sim): k *= lerpf(1.0, ICE_AGE[2].get(kind, 1.0), clampf(book(sim).nature / GLACIAL, 0.0, 1.0))
 if kind in sim.Climate.FED: k *= 1.0 + 0.2 * tuned(sim)
 return k

## Food that the climate gives a tile or takes from it. Kept on the society as one word, since every tile asks.
static func harvest(sim, t) -> int:
 var how: String = sim.society.harvest
 var farm: bool = t.improvement == "Farm"
 var n = 0
 if how != "":
  match how:
   "green": n = int(t.bio in ["Desert", "Savannah"])
   "dry": n = -int((t.bio == "Savannah" or t.bio == "Grassland" and t.wet < 0.42) and t.river < 0 and not t.get("oasis", false))
   "mild": n = int(farm and t.heat < 0.6)
   "cold": n = -int(farm and t.heat < 0.6)
   "sodden": n = -int(farm and (t.river >= 0 or t.bio in sim.Planet.WETLANDS))
 if farm and t.owner >= 0 and t.owner < sim.players.size() and t.river < 0 and sky(sim, sim.players[t.owner]) == "rain": n += 1
 return n
static func harvest_name(sim) -> String:
 var e = spell(sim)
 if e: return e[0].to_lower()
 return "climate set by its keepers"

static func tell(sim, text): for f in sim.players: if not f.has("dormant"): sim.log_event(f.id, text)

# ---- the turning of the ages

## The glacial period at the opening of a game that begins in the Stone era.
static func dawn(sim):
 sim.options.erase("clime")
 var b = book(sim)
 b.done = SPELLS.keys().filter(func(a): return a < mean_age(sim))
 if mean_age(sim) < THAW[1]:
  b.ice = true
  b.nature = goal(sim)
  # Nobody wakes under the ice: the country round every camp and town stays as it was.
  var near = {}
  for e in sim.units + sim.cities + sim.posts: for i in sim.world.patch(e.at, 2): near[i] = true
  bare_shelf(sim, near)
  for n in 9: turn_land(sim, 99999, near)
  sim.society.changed.clear()
 wake(sim)

static func goal(sim) -> float: return GLACIAL * (1.0 - smoothstep(THAW[0], THAW[1], mean_age(sim))) if book(sim).ice else 0.0

## What is worked out from the book again whenever it changes, and when a game is loaded.
static func wake(sim):
 gauge(sim)
 var e = spell(sim)
 var was = sim.society.harvest
 sim.society.harvest = e[5] if e else ("mild" if tuned(sim) > 0.5 else "cold" if tuned(sim) < -0.5 else "")
 if was != sim.society.harvest: sim.work_cache.clear()

static func play_round(sim):
 var b = book(sim)
 var was = b.nature
 b.nature = move_toward(b.nature, goal(sim), 0.22 / maxf(0.2, sim.breadth()))
 if was < -0.75 and b.nature >= -0.75: tell(sim, "The glacial period is over   ·   the ice draws back to the poles, new country lies open, and the sea closes over the land bridges")
 elif was <= GLACIAL + 0.1 and b.nature > GLACIAL + 0.1: tell(sim, "The world grows warmer   ·   the great ice has begun to melt")
 if b.has("spell") and sim.turn >= b.spell[1]:
  tell(sim, "%s is over" % spell(sim)[0])
  b.erase("spell")
 # Once someone holds the climate in hand it has no more moods of its own.
 if keepers(sim).is_empty():
  if not b.has("spell"):
   var at = int(mean_age(sim))
   if b.get("age", -1) != at:
    b.age = at
    b.since = sim.turn
   # An age is some turns old before its weather turns, and one that went by unseen keeps its weather to itself.
   for a in SPELLS:
    if a != at or a in b.done or sim.turn < b.since + SETTLE * sim.breadth(): continue
    b.done.append(a)
    b.spell = [a, sim.turn + lasts(sim, a)]
    tell(sim, "%s   ·   %s, for %d turns" % [SPELLS[a][0], SPELLS[a][1], lasts(sim, a)])
    break
 else: b.erase("spell")
 wake(sim)
 rise(sim)
 # The ice goes and comes in steps too, more of it at a time the faster the world warms or cools.
 if sim.turn % 2 == 0: turn_land(sim, maxi(6, sim.world.tiles.size() / (55 if b.ice and was < 0.0 else 110)))
 if b.ice:
  var left = iced(sim)
  if b.get("iced", left) - left >= 5:
   tell(sim, "The ice draws back   ·   it covers %d%% of the land now, %d%% not long ago" % [left, b.iced])
   b.iced = left
  elif left > b.get("iced", 0): b.iced = left
 gauge(sim)
 for k in THIN:
  if melted(sim) >= k[0] and k[0] > b.get("thin", 0.0):
   b.thin = k[0]
   tell(sim, "%s   ·   the sea stands %.1f m higher, and more low coast will go under" % [k[1], sim.Climate.sea_level(sim)])
  elif melted(sim) < k[0] - 0.15 and b.get("thin", 0.0) == k[0]: b.thin = 0.0
 if sim.turn % 3 == 0:
  b.log.append([snappedf(total(sim), 0.01), snappedf(sim.society.warming, 0.01)])
  if b.log.size() > 200: b.log = range(0, b.log.size(), 2).map(func(k): return b.log[k])
 # Man-made warming is announced as it passes each mark.
 for k in MARKS:
  if sim.society.warming >= k[0] and k[0] > b.get("mark", 0.0):
   b.mark = k[0]
   tell(sim, "The world is %.1f° warmer than before the first engines   ·   %s" % k)
## Turns into an age before its spell begins.
const SETTLE = 7
const MARKS = [[0.5, "the ice caps begin to melt. Factories, furnaces and power plants that burn feed it"], [1.0, "the sea starts to take low coasts. Sea walls hold it off"],
[2.0, "deserts spread, and storms, floods and fires come much more often"], [3.0, "whole coasts are going under"], [4.5, "little of the old climate is left"]]

# ---- the low sea

## While the ice holds the water the sea stands some 120 metres lower. Every coast runs out over its shelf, shallow straits
## between two lands fall dry, and so do narrow bays. Everyone can walk over, and nobody can stay: the sea takes it all back as the ice melts.
const NARROW = 5
const LOW = 24.0
const KEPT = ["water", "kind", "bio", "res", "river", "form", "base", "height", "rug", "level", "wet", "outlet", "cliff", "haven", "dry"]
static func sill(w, i) -> bool:
 var t = w.tiles[i]
 return t.water and t.kind == "Shallow ocean" and t.get("natural_id", 0) <= 0 and not t.has("dry")
## The Strait of Gibraltar never closed.
static func never(sim, i) -> bool:
 if sim.options.get("map", {}).get("type", "") != "terra": return false
 var p: Vector3 = sim.world.tiles[i].p
 return absf(rad_to_deg(asin(clampf(p.y, -1.0, 1.0))) - 36.0) < 4.0 and absf(rad_to_deg(atan2(p.x, p.z)) + 5.5) < 5.0

static func bare_shelf(sim, _near):
 var w = sim.world
 # Every land by itself, by the first tile found of it.
 var land = {}
 var size = {}
 for i in w.tiles.size():
  if w.tiles[i].water or land.has(i): continue
  var todo = [i]
  land[i] = i
  while todo:
   var a = todo.pop_back()
   size[i] = size.get(i, 0) + 1
   for b in w.tiles[a].adj: if not w.tiles[b].water and not land.has(b):
    land[b] = i
    todo.append(b)
 # The shallows are waded outward from every shore at once. Where two lands meet in the middle there was a bridge.
 var from = {}
 var far = {}
 var back = {}
 var todo = []
 for i in land: if size[land[i]] >= 4:
  far[i] = 0
  from[i] = land[i]
  todo.append(i)
 var k = 0
 while k < todo.size():
  var a = todo[k]
  k += 1
  if far[a] >= NARROW: continue
  for b in w.tiles[a].adj: if not far.has(b) and sill(w, b) and not never(sim, b):
   far[b] = far[a] + 1
   from[b] = from[a]
   back[b] = a
   todo.append(b)
 var best = {}
 for a in far: for b in w.tiles[a].adj:
  if not far.has(b) or a > b or from[a] == from[b] or far[a] + far[b] > NARROW or far[a] + far[b] == 0: continue
  var pair = [mini(from[a], from[b]), maxi(from[a], from[b])]
  if not best.has(pair) or far[a] + far[b] < best[pair][0]: best[pair] = [far[a] + far[b], a, b]
 var bare = {}
 for pair in best: for end in best[pair].slice(1):
  while back.has(end):
   bare[end] = far[end]
   end = back[end]
 # A bridge is broad where the sea about it is shallow too, and a bay with land on nearly every side is dry.
 for i in bare.keys(): for a in w.tiles[i].adj: if sill(w, a) and not bare.has(a) and w.tiles[a].adj.filter(func(b): return not w.tiles[b].water or bare.has(b)).size() >= 3: bare[a] = 2
 for i in w.tiles.size(): if sill(w, i) and not bare.has(i) and not never(sim, i) and w.tiles[i].adj.filter(func(b): return not w.tiles[b].water).size() >= 5: bare[i] = 1
 # All round every land the shelf lies open, here one tile wide and there two. Where a river comes out its mouth stays water.
 var mouths = {}
 for t in w.tiles: if t.river >= 0 and w.tiles[t.river].water: mouths[t.river] = true
 for i in w.tiles.size():
  if bare.has(i) or mouths.has(i) or not sill(w, i) or never(sim, i) or w.tiles[i].bio == "Sea ice": continue
  if w.tiles[i].adj.any(func(a): return not w.tiles[a].water): bare[i] = 1
  elif absi(hash([i / 3, w.world_seed, "broad"])) % 4 < 1 and w.tiles[i].adj.filter(func(a): return sill(w, a) and not mouths.has(a) and w.tiles[a].adj.any(func(b): return not w.tiles[b].water)).size() >= 2: bare[i] = 2
 for i in mouths: bare.erase(i)
 var by = shift(sim)
 for i in bare:
  var t = w.tiles[i]
  var was = {}
  for q in KEPT: if t.has(q): was[q] = t[q]
  sim.Terraform.make_land(w, i)
  t.bio = "Tundra" if t.heat < 0.55 else "Grassland" if t.wet > 0.35 else "Savannah"
  if t.heat + by < 0.06 and not _near.has(i) and not t.adj.any(func(a): return w.tiles[a].bio == "Jungle"): t.bio = "Ice"
  t.shelf = {"was": was, "need": lerpf(-3.0, -4.3, clampf(bare[i] - 1.0, 0.0, 1.0)) + lerpf(2.2, 1.5, clampf(bare[i] - 1.0, 0.0, 1.0)) * float(absi(hash([i / 4, "shelf"])) % 100) / 100.0}
 if bare: sim.Climate.settle(sim)

const TIDES = 4
## The sea comes back over the shelf, with a few turns' warning to whoever is on it.
static func rise(sim):
 # It comes in steps, a whole stretch of coast at a time, so that the change is seen.
 if sim.turn % TIDES != 0: return
 var w = sim.world
 var due = []
 var told = {}
 for i in w.tiles.size():
  var t = w.tiles[i]
  if not t.has("shelf") or book(sim).nature < t.shelf.need: continue
  if not t.shelf.has("due"):
   t.shelf.due = sim.turn + TIDES
   for u in sim.units: if u.at == i and u.owner < sim.players.size(): told[u.owner] = i
  elif sim.turn >= t.shelf.due: due.append(i)
 for id in told: sim.log_event(id, "The sea is coming back over this ground   ·   move on within 4 turns", told[id])
 if due.is_empty(): return
 for i in due: flood(sim, i)
 sim.Climate.settle(sim)
 tell(sim, "The sea has risen to %d m below its old shore   ·   %d tiles of open shelf are under water" % [roundi(-sim.Climate.sea_level(sim)), due.size()])
 if not w.tiles.any(func(t): return t.has("shelf")): tell(sim, "The last land bridge is under the sea   ·   from now on only boats cross")

static func flood(sim, i):
 var t = sim.world.tiles[i]
 var was = t.shelf.was
 sim.Climate.strip(sim, i, "drowned as the ice melted")
 for k in KEPT: t.erase(k)
 t.merge(was, true)
 t.improvement = ""
 t.erase("shelf")
 t.erase("clime")
 sim.society.changed.append(i)
## How much of the ice that lay at the poles before the first engines has melted, from 0 to 1.
static func melted(sim) -> float: return sim.society.melted
static func gauge(sim):
 var all = 0
 var gone = 0
 for t in sim.world.tiles:
  var own = t.clime[0] if t.has("clime") else t.bio
  if own not in ["Ice", "Sea ice"]: continue
  all += 1
  gone += int(t.bio not in ["Ice", "Sea ice"])
 sim.society.melted = float(gone) / maxi(1, all)
const THIN = [[0.25, "A quarter of the polar ice has melted"], [0.5, "Half of the polar ice has melted"], [0.99, "The ice caps are gone"]]

static func shelf(sim) -> int: return sim.world.tiles.filter(func(t): return t.has("shelf")).size()

# ---- what grows where

## The country a tile is at this warmth, from the country it is by nature.
static func country(t, by, shift: float) -> String:
 var h: float = t.heat + shift
 if shift < 0.0:
  if h < 0.06: return "Ice"
  if by in ["Tundra", "Taiga", "Forest", "Grassland", "Bog"]:
   if h < (0.16 if by != "Grassland" else 0.19): return "Tundra"
   if by == "Forest" and h < 0.26: return "Taiga"
  return by
 # It takes most of a degree before anything new can root.
 if shift < 0.03: return by
 if by == "Ice" and t.heat + CAPS * shift > 0.05: by = "Tundra"
 if by == "Tundra" and h > 0.21: by = "Taiga" if t.wet > 0.3 else "Grassland"
 if by == "Taiga" and h > 0.45: by = "Forest"
 if by == "Grassland" and h > 0.68 and t.wet < 0.36: by = "Savannah"
 if by == "Savannah" and h > 0.8 and t.wet < 0.3 and t.river < 0: by = "Desert"
 return by

static func shift(sim) -> float:
 var d = total(sim)
 return d * (COLDER if d < 0.0 else WARMER)

## Turns so many tiles into what the climate now makes of them, those farthest from it first. `spare` lists tiles to leave alone.
## Water colder than this freezes over, out from the ice that is there, and never beside what a people holds.
const FREEZE = 0.13
static func turn_land(sim, most, spare = {}):
 var w = sim.world
 var by = shift(sim)
 var due = []
 var froze = false
 for i in w.tiles.size():
  var t = w.tiles[i]
  if spare.has(i) or t.has("shelf"): continue
  # Ground that someone has remade since is what it is now.
  if t.has("clime") and t.clime[1] != t.bio: t.erase("clime")
  var own = t.clime[0] if t.has("clime") else t.bio
  var to = own
  if t.water:
   if t.kind == "Lake": continue
   if own == "Sea ice" and by >= 0.03 and t.heat + CAPS * by > 0.05: to = t.kind
   if own != "Sea ice" and absf(t.p.y) > 0.7 and t.get("natural_id", 0) <= 0 and t.heat + by * (1.0 if by < 0.0 else CAPS) < FREEZE: to = "Sea ice"
  else:
   if t.kind not in ["Plains", "Hills"] or own not in LAND or t.get("domed", false) or t.get("natural_id", 0) > 0: continue
   to = country(t, own, by)
   # No sheet of ice lies beside a rain forest.
   if to == "Ice" and own != "Ice" and t.adj.any(func(a): return w.tiles[a].bio == "Jungle"): to = "Tundra"
  if to == t.bio: continue
  due.append([absf(t.heat - 0.5) + 0.05 * float(absi(hash([i, "clime"])) % 100) / 100.0, i, own, to])
 if due.is_empty(): return
 due.sort()
 # The ice comes from the poles and leaves from its edge.
 if by < float(book(sim).get("last", by)): due.reverse()
 book(sim).last = by
 var n = 0
 for e in due:
  if n >= most: break
  var t = w.tiles[e[1]]
  if t.water:
   if e[3] == "Sea ice" and (t.owner >= 0 or sim.unit_at(e[1]) or sim.beast_at(e[1]) or t.improvement or e[2] != "Sea ice" and (not t.adj.any(func(a): return w.tiles[a].bio in ["Sea ice", "Ice"]) or t.adj.any(func(a): return w.tiles[a].owner >= 0))): continue
   froze = true
  else:
   # The cold never takes what a people already lives on, and nothing they built is swept away.
   if e[3] in ["Ice", "Tundra"] and by < 0.0 and t.owner >= 0: continue
   if t.improvement and not suits(sim, t, e[3]): continue
   if e[3] == "Ice" and (sim.city_at(e[1]) or sim.post_at(e[1])): continue
  t.clime = [e[2], e[3]]
  t.bio = e[3]
  if e[2] == e[3]: t.erase("clime")
  sim.society.changed.append(e[1])
  n += 1
 if n == 0: return
 sim.work_cache.clear()
 if froze: for c in [sim.lane_cache, sim.lane_trees, sim.lane_ground]: c.clear()

static func suits(sim, t, bio) -> bool:
 var rule = sim.Works.INFRA.get(t.improvement, {})
 return bio not in rule.get("not_bios", []) and (not rule.has("bios") or bio in rule.bios)

# ---- the climate in hand

static func commands(sim, f) -> bool: return f != null and sim.Climate.WORKS.cooling[0] in f.projects
static func keepers(sim) -> Array: return sim.players.filter(func(f): return commands(sim, f))
static func aim(f) -> float: return float(f.get("climate", {}).get("aim", 0.0))
static func set_aim(f, v):
 if not f.has("climate"): f.climate = {}
 f.climate.aim = v
static func sky(sim, f) -> String: return f.get("climate", {}).get("sky", "calm") if sim.Climate.WORKS.shield[0] in f.projects else ""
static func set_sky(sim, f, k):
 if not f.has("climate"): f.climate = {}
 f.climate.sky = k
 sim.work_cache.clear()

## Each keeper pulls the world toward the warmth it wants: first what industry added, then beyond.
static func steer(sim, f, pull):
 var b = book(sim)
 var want = aim(f)
 var now = sim.society.warming + b.tuned
 var by = clampf(want - now, -pull, pull)
 if by < 0.0 and sim.society.warming > 0.0:
  var cut = minf(sim.society.warming, -by)
  sim.society.warming -= cut
  by += cut
 b.tuned = clampf(b.tuned + by, -2.0, 2.0)

## Share of the land under ice, in percent.
static func iced(sim) -> int:
 var n = 0
 var all = 0
 for t in sim.world.tiles:
  if t.water: continue
  all += 1
  n += int(t.bio == "Ice")
 return roundi(100.0 * n / maxi(1, all))
