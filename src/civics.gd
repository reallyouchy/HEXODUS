extends RefCounted
## What makes each civilization play differently. Every people has a way of living that rewards a
## particular kind of map and strategy, so choosing a leader changes where to settle and what to build.
const Works = preload("res://src/works.gd")
const Planet = preload("res://src/planet.gd")
const MOUNTED = ["Horse Archer", "Horsemen", "Chariot", "Companion", "Mandekalu", "Knights", "Keshig", "War elephant"]
const BOWS = ["Archers", "Ta-Seti archers", "Crossbowmen", "Warak'aq", "Horse Archer", "Keshig"]
const MELEE = ["Spearmen", "Bronze Guard", "Legion", "Impi", "Praetorian", "Immortals", "Samurai", "Eagle warrior", "Holkan", "Medjay"]
const SCHOLARLY = ["Library", "School", "University", "Imperial academy", "Observatory", "Laboratory", "Research lab"]
const TITLES = ["Gift of the river", "Hammer and anvil", "Lords of the gold road", "Riders of the open steppe", "Terraces in the sky", "Imperial examinations", "Wayfinders", "Sea kings", "The King's Peace", "Shrine islands", "Lake city", "Land of the bow", "Keepers of the long count", "All roads lead here", "The Dhamma", "The great migration", "Mistress of the seas", "Horns of the buffalo", "The Grand Army"]

static func civ(sim, owner): return sim.players[owner].civ if owner >= 0 and owner < sim.players.size() else -1

static func moves(f, k, domain):
 match f.civ:
  3: return int(domain == "Land") + int(k in MOUNTED)
  6: return int(domain == "Sea")
  15: return int(k in MOUNTED)
  16: return 2 * int(domain == "Sea")
  17: return int(k in MELEE)
 return 0

## Industry needed for an item, after a people's own traditions.
static func price(sim, f, k):
 var base = sim.UNITS[k][1] if k in sim.UNITS else sim.BUILD[k][1]
 match f.civ:
  0: if k in sim.WONDERS: base *= 0.75
  15: if k in MOUNTED: base *= 0.75
  16: if k in sim.UNITS and sim.UNITS[k][7] == "Sea": base *= 0.7
  17: if k in MELEE: base *= 0.7
  13: if k in ["Settler", "Builder"]: base *= 0.7
 return maxi(1, roundi(base))

static func gold_rate(f): return 2.0 if f.civ == 2 else 3.0

static func income(sim, c, worked, coastal, v):
 var f = sim.players[c.owner]
 var w = sim.world
 var count = func(test): return worked.filter(func(i): return test.call(w.tiles[i])).size()
 match f.civ:
  0: v[0] += count.call(func(t): return t.river >= 0 or t.get("floodplain", false) or t.get("oasis", false))
  1: v[1] += mini(6, sim.troops(f.id).filter(func(u): return w.near(u.at, c.at) < 2.1 and u.kind not in sim.CIVIL).size() * 2)
  2: v[3] += count.call(func(t): return t.bio == "Desert") + 3 * count.call(func(t): return t.res in ["Gold", "Salt"]) + 2 * f.routes.size()
  3: v[0] += count.call(func(t): return t.bio == "Steppe" or t.res in ["Horses", "Cattle", "Sheep"])
  4: v[0] += 2 * count.call(func(t): return t.kind == "Hills")
  5: v[2] += 2 * c.built.filter(func(b): return b in SCHOLARLY).size() + 2 * int(w.tiles[c.at].river >= 0)
  6:
   var sea = count.call(func(t): return t.water)
   v[0] += sea
   v[4] += sea
  7:
   v[0] += count.call(func(t): return t.bio in ["Taiga", "Tundra"])
   v[3] += 2 * int(coastal)
  8:
   if f.war.is_empty():
    v[3] += ceili(v[3] * 0.25)
    v[4] += 2 + ceili(v[4] * 0.25)
  9:
   v[1] += mini(10, c.built.size())
   v[4] += int(coastal) * 2
  10: v[0] += 2 * count.call(func(t): return t.kind == "Lake" or t.bio in Planet.WETLANDS or t.get("floodplain", false))
  11: v[1] += 2 * count.call(func(t): return t.improvement in ["Mine", "Quarry"] or t.res in ["Iron", "Copper", "Gold", "Stone"])
  12: v[2] += count.call(func(t): return t.bio in ["Jungle", "Forest", "Monsoon forest"])
  13: v[1] += mini(6, count.call(func(t): return t.get("road", "") != "")) + mini(4, sim.towns(f.id).size())
  14:
   if sim.faithful(c):
    v[0] += 2 + ceili(maxi(0, v[0]) * 0.1)
    v[4] += 2
  15: v[3] += 2 * f.routes.size() + 2 * count.call(func(t): return t.improvement == "Pasture")
  16: v[3] += int(coastal) * (3 + 3 * int("Harbor" in c.built))
  17: v[1] += count.call(func(t): return t.res in ["Cattle", "Sheep"] or t.improvement == "Pasture") * 2
  18: v[4] += 4 * c.built.filter(func(b): return b in sim.WONDERS).size() + 1
 return v

static func housing(sim, c):
 match civ(sim, c.owner):
  14: return 3 * int(sim.faithful(c))
  9: return 2
 return 0

static func walls(sim, c): return 0

## A new unit leaves the settlement that raised it.
static func trained(sim, c, u):
 if civ(sim, c.owner) == 3 and u.kind in MOUNTED and u.kind != "War elephant":
  var twin = sim.spawn(c.owner, u.kind, c.at)
  twin.hp = 70
 if civ(sim, c.owner) == 18 and sim.UNITS[u.kind][2] > 0: u.xp += 2

## Ground only this people knows how to use.
static func adapts(sim, k, id):
 var t = sim.world.tiles[id]
 if t.water or t.owner != sim.p.id or sim.city_at(id) or t.has("urban") or t.improvement == k or t.get("wonder", ""): return false
 return k == "Farm" and sim.p.civ == 4 and t.kind == "Hills" and t.bio not in ["Ice"]

static func battle(sim, u, target, is_city):
 var att = 1.0
 var dfn = 1.0
 var note = ""
 var here = sim.world.tiles[target.at]
 var close = sim.troops(u.owner).filter(func(v): return v != u and sim.world.near(v.at, target.at) < 1.5).size()
 match civ(sim, u.owner):
  1:
   if close > 0: att = 1.2
   note = "hammer and anvil +20%" if close else ""
  3:
   if target.hp < 100 and u.kind in MOUNTED: att = 1.25
   note = "harrying the wounded +25%" if att > 1.0 else ""
  7:
   if here.form == "Coast" or sim.UNITS[u.kind][7] == "Sea": att = 1.2
   note = "coastal raid +20%" if att > 1.0 else ""
  9:
   att = 1.0 + 0.2 * (1.0 - u.hp / 100.0)
  11:
   if u.kind in BOWS: att = 1.3
   note = "Kushite bows +30%" if att > 1.0 else ""
  15:
   if u.kind in MOUNTED and here.kind == "Plains" and here.bio not in Works.WOODED: att = 1.3
   note = "open ground charge +30%" if att > 1.0 else ""
  17:
   att = 1.0 + 0.12 * mini(3, close)
   note = "buffalo horns +%d%%" % (12 * mini(3, close)) if close else ""
  18:
   if sim.UNITS[u.kind][7] == "Siege": att = 1.3
   elif close > 1: att = 1.15
   note = "grand battery +30%" if att > 1.2 else ("massed columns +15%" if att > 1.0 else "")
 match civ(sim, target.owner):
  4: if here.kind == "Hills": dfn = 1.2
  14: if is_city: dfn = 1.2
  12: if here.bio in Works.WOODED: dfn = 1.25
 return [att, dfn, note]

## Spoils a victory brings, on top of the ordinary rewards.
static func victory(sim, u, target, is_city):
 var f = sim.players[u.owner]
 match f.civ:
  1: if is_city: sim.honor(f, 40)
  7:
   if sim.has("Coinage", f): f.stock.Gold += 15
   else: f.stock.Food += 6
  10:
   sim.honor(f, 8)
   var home = sim.towns(f.id)
   if home: home[0].prod += 8
  15: if is_city: target.pop += 1
