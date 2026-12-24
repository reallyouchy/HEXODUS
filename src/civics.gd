extends RefCounted
## What makes each civilization play differently. Every people has a way of living that rewards a
## particular kind of map and strategy, so choosing a leader changes where to settle and what to build.
const Works = preload("res://src/works.gd")
const Roster = preload("res://src/roster.gd")
const Planet = preload("res://src/planet.gd")
const MOUNTED = ["Comanche rider", "Qauchin", "Ashvapati", "Winged hussar", "Songhai lancer", "Hakkapeliitta", "Chang suek", "Loricatus", "Íjász", "Norman knight", "Horse Archer", "Horsemen", "Chariot", "Companion", "Mandekalu", "Knights", "Keshig", "War elephant", "Paladin", "Mamluk", "Mansabdar", "Llanero", "Cossack", "Carbantos", "Bucellarii", "Conquistador", "Ghulam", "War cart", "Ballista elephant", "Khepesh chariot", "Dragão", "Hun raider"]
const BOWS = ["Ashvapati", "Íjász", "Archers", "Ta-Seti archers", "Crossbowmen", "Warak'aq", "Horse Archer", "Keshig", "Bucellarii", "Ghulam", "Terracotta guard", "Hun raider"]
const MELEE = ["Stone warrior", "Sparabara", "Khevsur", "Huscarl", "Spearmen", "Bronze Guard", "Legion", "Impi", "Praetorian", "Immortals", "Samurai", "Eagle warrior", "Holkan", "Medjay", "Mohawk warrior", "Imbangala", "Nim warrior", "Kasir guard", "Toa", "Redum", "Spartiate", "Legio X Equestris", "Sarawit", "Sacred Band", "Gibborim"]
const SCHOLARLY = ["Library", "School", "University", "Imperial academy", "Observatory", "Laboratory", "Research lab", "Palatine school", "Madrasa", "Hall of Worthies", "House of Wisdom", "Tablet house", "Royal library", "Edubba", "Imperial observatory"]
const TITLES = ["Gift of the river", "Hammer and anvil", "Lords of the gold road", "Riders of the open steppe", "Terraces in the sky", "Imperial examinations", "Wayfinders", "Sea kings", "The King's Peace", "Rule the realm by force", "Lake city", "Land of the bow", "Keepers of the long count", "All roads lead here", "The Dhamma", "The great migration", "Mistress of the seas", "Horns of the buffalo", "The Grand Army",
"The Delaware crossing", "Father of Europe", "Righteousness of the faith", "The Lawgiver", "Peace with all", "The Liberator", "The brightest star of the north", "Fury of the Iceni", "Correct sounds for the people", "The Palapa oath", "The Great Law of Peace", "She who would not kneel", "One empire, one law, one throne for two", "First servant of the state", "The keys of Granada", "The round city", "King of the four quarters", "King of the world, reader of tablets", "He who saw the deep", "Builder of Babylon", "A hundred and two hospitals", "The long white cloud", "An eye for an eye", "The great builder", "The school of Hellas", "Come and take them", "All under heaven, one measure", "The die is cast", "The cross on the coin", "An ox hide's worth of land", "The scholar emperor", "The scourge of God", "The perfect prince", "I will maintain", "The shepherd king", "Lords of the southern plains", "A house divided", "The Royal Road", "Lord of the fortunate conjunction", "Mother of the empire", "A golden age", "Lord of the three crowns", "King of kings, queen of queens", "Found it in wood, left it in stone", "Masters of the great river", "The Lion of the North", "The North Sea empire", "Fish in the water, rice in the fields", "Crown of the empire", "The apostolic crown", "The Domesday book", "The Golden"]

static func civ(sim, owner): return sim.players[owner].civ if owner >= 0 and owner < sim.players.size() else -1

static func moves(f, k, domain):
 match f.civ:
  3: return int(domain == "Land") + int(k in MOUNTED)
  6: return int(domain == "Sea")
  15: return int(k in MOUNTED)
  16: return 2 * int(domain == "Sea")
  17: return int(k in MELEE)
 return Roster.moves(f, k, domain)

## Industry needed for an item, after a people's own traditions.
static func price(sim, f, k):
 k = sim.order_name(k)
 if sim.Projects.ROWS.has(k): return roundi(sim.Projects.price(k) * (1.0 - (sim.Boons.rule(sim, f, "space%") / 100.0 if sim.Projects.ROWS[k][5] else 0.0)))
 var base = sim.UNITS[k][1] if k in sim.UNITS else (sim.BUILD[k][1] if k in sim.BUILD else 6 + 4 * sim.address(Works.INFRA[k].tech)[0] - 2 * int(Works.INFRA[k].get("link", false)))
 match f.civ:
  0: if k in sim.WONDERS: base *= 0.75
  15: if k in MOUNTED: base *= 0.75
  16: if k in sim.UNITS and sim.UNITS[k][7] == "Sea": base *= 0.7
  17: if k in MELEE: base *= 0.7
  13: if k == "Settler" or k in Works.INFRA: base *= 0.7
 if k in Works.INFRA: base *= 1.0 - sim.Boons.rule(sim, f, "infra%") / 100.0
 if k in sim.WONDERS: base *= 1.0 - sim.Boons.rule(sim, f, "wonder%") / 100.0
 # Everything takes twice the work it did before 0.32.
 base *= 2
 return maxi(1, roundi(base * Roster.price(sim, f, k) * sim.Faiths.price(f, k) * (0.85 if sim.UNITS.has(k) and sim.UNITS[k][2] > 0 and sim.Clans.granted(sim, f, "Forge treaty") else 1.0)))

static func gold_rate(f): return 2.0 if f.civ == 2 else 3.0

static func income(sim, c, worked, coastal, v):
 var f = sim.players[c.owner]
 var w = sim.world
 var count = func(test): return worked.filter(func(i): return test.call(w.tiles[i])).size()
 match f.civ:
  0: v[0] += count.call(func(t): return t.river >= 0 or t.get("floodplain", false) or t.get("oasis", false))
  1: v[1] += mini(6, sim.troops(f.id).filter(func(u): return w.near(u.at, c.at) < 2.1 and u.kind not in sim.CIVIL).size() * 2)
  2: v[3] += count.call(func(t): return t.bio == "Desert") + 3 * count.call(func(t): return t.res in ["Gold", "Salt"]) + 2 * f.routes.size()
  3: v[0] += count.call(func(t): return t.bio == "Grassland" or t.res in ["Horses", "Cattle", "Sheep"])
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
  10: v[0] += 2 * count.call(func(t): return t.kind == "Lake" or t.bio in Planet.WETLANDS or t.get("floodplain", false))
  11: v[1] += 2 * count.call(func(t): return t.improvement in ["Mine", "Quarry"] or t.res in ["Iron", "Copper", "Gold", "Stone"])
  12: v[2] += count.call(func(t): return t.bio in ["Jungle", "Forest"])
  13: v[1] += mini(6, count.call(func(t): return t.get("road", "") != "")) + mini(4, sim.towns(f.id).size())
  14:
   if sim.faithful(c):
    v[0] += 2 + ceili(maxi(0, v[0]) * 0.1)
    v[4] += 2
  15: v[3] += 2 * f.routes.size() + 2 * count.call(func(t): return t.improvement == "Pasture")
  16: v[3] += int(coastal) * (3 + 3 * int("Harbor" in c.built))
  17: v[1] += count.call(func(t): return t.res in ["Cattle", "Sheep"] or t.improvement == "Pasture") * 2
  18: v[4] += 4 * c.built.filter(func(b): return b in sim.WONDERS).size() + 1
 Roster.income(sim, c, worked, coastal, v)
 return v

static func vigor(sim, c):
 match civ(sim, c.owner):
  14: return 9 * int(sim.faithful(c))
 return Roster.PERKS.get(civ(sim, c.owner), {}).get("vigor", 0)

static func walls(sim, c): return 0

## A new unit leaves the settlement that raised it.
static func trained(sim, c, u):
 if civ(sim, c.owner) == 3 and u.kind in MOUNTED and u.kind != "War elephant":
  var twin = sim.spawn(c.owner, u.kind, sim.Siege.berth(sim, c.owner, u.kind, c.at))
  twin.hp = 70
 if civ(sim, c.owner) == 18 and sim.UNITS[u.kind][2] > 0: u.xp += 2
 if sim.UNITS[u.kind][2] > 0: u.xp += Roster.PERKS.get(civ(sim, c.owner), {}).get("xp", 0)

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
 var perk = Roster.battle(sim, u, target, is_city, close)
 return [att * perk[0], dfn * perk[1], note + perk[2]]

## Spoils a victory brings, on top of the ordinary rewards.
static func victory(sim, u, target, is_city):
 var f = sim.players[u.owner]
 match f.civ:
  1: if is_city: sim.honor(f, 40)
  7:
   if sim.has("Currency", f): f.stock.Gold += 15
   else: sim.gain(f, "Wood", 6)
  10:
   sim.honor(f, 8)
   var home = sim.towns(f.id)
   if home: home[0].prod += 8
  15: if is_city: target.pop += 1
 Roster.victory(sim, u, target, is_city)
