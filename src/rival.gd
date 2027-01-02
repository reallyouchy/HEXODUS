extends RefCounted
## How well computer-led peoples think, and what each difficulty gives them.
##
## Every level plays by the same rules. The higher ones plan their research, spend their gold, keep their units up to date,
## hold their cities and pick their fights, and their land yields a little more.

## name: what their land yields, how fast they learn, units above the usual army, settlements above the usual number, wits.
## Wits: 0 plays from turn to turn, 1 plans research and mends its mistakes, 2 also spends gold and holds its cities, 3 also strikes
## together and where it hurts.
const LEVELS = [
{"name": "Gentle", "yield": 0.75, "learn": 0.75, "army": -1, "towns": -1, "wits": 0, "guards": 0, "text": "Slow rivals that keep small armies and rarely plan ahead"},
{"name": "Standard", "yield": 1.0, "learn": 1.0, "army": 0, "towns": 0, "wits": 1, "guards": 0, "text": "Rivals plan their research and play on even terms"},
{"name": "Hard", "yield": 1.4, "learn": 1.25, "army": 2, "towns": 1, "wits": 2, "guards": 1, "text": "Rivals spend their gold well, guard their cities and start with a warrior. +40% yields"},
{"name": "Brutal", "yield": 1.6, "learn": 1.4, "army": 4, "towns": 2, "wits": 3, "guards": 2, "text": "Rivals attack together and pick the weakest target, and start with two warriors. +60% yields"}]
static func level(sim): return LEVELS[clampi(int(sim.options.get("difficulty", 1)), 0, 3)]
static func wits(sim): return level(sim).wits

## What a people cannot do without, in the order it should be learned. Between these it follows whatever is cheap.
const ROAD = ["Stone Tools", "Fire", "Language", "Shelter", "Domestication", "Pottery", "Agriculture", "Construction", "Animal Husbandry", "Metallurgy", "Wheel", "Writing", "Bronze", "Masonry", "Currency", "Government", "Horseriding", "Iron", "Engineering", "Philosophy", "Machines", "Gunpowder", "Architecture", "Banking", "Printing Press", "Scientific Method", "Steam Engine", "Steel", "Electricity", "Mechanization", "Internal Combustion", "Computers", "Automation", "Rocketry", "Reusable Heavy-Lift Spacecraft", "Engineered Biospheres", "Interstellar Propulsion", "Fusion Power", "Stellar Engineering Science", "Black Hole Singularity", "Space Navigation", "Galactic Charter"]
## The discoveries that open the worlds, the stars and the galaxies. From the Digital age on they come before all else.
const SKY = ["Rocketry", "Reusable Heavy-Lift Spacecraft", "Engineered Biospheres", "Interstellar Propulsion", "Black Hole Singularity"]

## The next discovery on the way to the next thing on that road that can be begun today, or "".
static func aim(sim, f):
 if wits(sim) < 1: return ""
 var lore = sim.lore
 var ctx = lore.context(sim, f)
 # What its road to victory needs comes first, as far as this age and the next go. Bread and shelter come before that.
 var road = Array(ROAD)
 if "Agriculture" in f.tech: road = intent(sim, f).learn.filter(func(k): return lore.nodes.has(k) and lore.nodes[k].age <= f.age + 1) + road
 if f.age >= sim.PLANETARY - 1: road = SKY + road
 for key in road:
  if key in f.tech or not lore.nodes.has(key): continue
  if lore.nodes[key].age > f.age + 2 or lore.haste(sim, key) > 1.4:
   if key in SKY: continue
   return ""
  var path = {}
  var line = [key]
  while line:
   var k = line.pop_back()
   if path.has(k) or k in f.tech: continue
   path[k] = true
   line.append_array(lore.nodes[k].needs)
  var best = ""
  for k in path:
   var st = lore.status(sim, f, k, ctx)
   if st[1] and not lore.early(sim, f, k) and (best == "" or lore.price(k) * (1.0 if st[2] else 5.0) < lore.price(best) * (1.0 if lore.status(sim, f, best, ctx)[2] else 5.0)): best = k
  if best: return best
 return ""

## On the first turn a people is given the guards its level of difficulty grants.
static func survive(sim, f):
 if f.has("primed"): return
 f.primed = true
 if sim.turn < 5: for i in level(sim).guards: sim.spawn(f.id, "Stone warrior", sim.Siege.berth(sim, f.id, "Stone warrior", f.home))

## Gold is for use: first what lies broken or stands open, then units that are out of date, then whatever is being built.
static func spend(sim, f):
 if wits(sim) < 2 and not (wits(sim) == 1 and sim.turn % 4 == f.id % 4) or not sim.has("Currency", f): return
 var keep = 25 + 12 * f.age
 for u in sim.troops(f.id):
  if f.stock.Gold < keep: return
  if sim.heir(u.kind) and f.stock.Gold - sim.upgrade_price(u) >= keep and sim.upgrade_check(u) == "": sim.upgrade(u)
 var bought = 0
 for c in sim.towns(f.id):
  if bought >= maxi(1, wits(sim)) + int(f.stock.Gold / (keep * 12.0)): return
  var k = c.job
  if not k or "@" in k or k in sim.WONDERS or sim.Projects.ROWS.has(k) or sim.Instead.for_hire(sim, k): continue
  var price = sim.gold_cost(k, c)
  if f.stock.Gold - price < keep or not sim.allowed(k, c): continue
  f.stock.Gold -= price
  sim.Creeds.spent(sim, f, price)
  sim.Market.bought(sim, f, k)
  # Gold brings the thing ready made, for rivals as for players.
  if not sim.paid(c, k):
   if not c.has("paid"): c.paid = {}
   c.paid[k] = 1
  sim.complete_item(c, k)
  if c.job == k:
   c.job = ""
   sim.next_in_queue(c)
  bought += 1

## Does this unit stay in its city? One guard to a city while there is anyone to guard against.
static func holds(sim, f, u):
 if wits(sim) < 2: return false
 var c = sim.city_at(u.at)
 if c == null or c.owner != f.id or sim.UNITS[u.kind][7] != "Land": return false
 if not f.war and not sim.beasts.any(func(b): return b.has("tribe") and sim.world.near(b.at, c.at) < 6.0): return false
 for v in sim.troops(f.id): if v != u and v.at == u.at and v.uid < u.uid and sim.Warfare.fights(sim, v): return false
 return true

## The best blow this unit can strike from where it stands: what it deals against what it takes. Null when none is worth it.
static func blow(sim, f, u, targets):
 var reach = sim.Warfare.reach(sim, u) + 0.5
 var best = null
 var top = 0.0
 var clever = wits(sim) >= 3
 for v in targets:
  if sim.world.near(u.at, v.at) > reach: continue
  var x = sim.prey(u, v.at)
  if x == null: continue
  var worth = 1.0
  if not x.has("label"):
   var cast = sim.Warfare.forecast(sim, u, x, x.has("pop"))
   worth = cast[0] - cast[1] * (1.1 if u.hp > 60 else 1.8)
   if cast[0] >= x.hp: worth += 60.0
   if cast[1] >= u.hp: worth -= 80.0
   if x.has("pop"): worth += 15.0
   if clever: worth += (100 - x.hp) * 0.4
  else: worth = 20.0
  if worth > top or best == null and worth > -15.0:
   top = worth
   best = x
 return best

## A beaten unit goes home to mend while there is a home near enough to reach.
static func retreats(sim, f, u):
 if wits(sim) < 1 or u.hp >= 42: return false
 var towns = sim.towns(f.id)
 if not towns: return false
 towns.sort_custom(func(a, b): return sim.world.near(a.at, u.at) < sim.world.near(b.at, u.at))
 if sim.world.near(towns[0].at, u.at) > 9.0: return false
 if u.at in sim.territory(towns[0]):
  sim.fortify(u)
  return true
 var hop = sim.approach(u, towns[0].at)
 if hop < 0: return false
 sim.step(u, hop)
 return true

# ---- what a people is after

## What each way to win asks a people to build, to learn and to be. The character of its ruler leans it one way, and how far
## it has come on every road decides the rest.
const PLANS = {
"Domination": {"bent": {"Conqueror": 0.5, "Raider": 0.35, "Opportunist": 0.2, "Zealot": 0.1}, "build": ["Barracks", "Smelter", "Stable", "City walls", "Workshop", "Foundry", "Factory", "Courthouse"],
 "learn": ["Bronze", "Horseriding", "Iron", "Stirrup", "Gunpowder", "Steel", "Internal Combustion", "Aviation", "Materials Science"], "army": 1.6, "towns": 2},
"Cultural": {"bent": {"Builder": 0.35, "Isolationist": 0.25, "Peacemaker": 0.2, "Scholar": 0.1}, "build": ["Monument", "Temple", "Amphitheater", "Garden", "Theater", "Museum", "Park", "Broadcast tower"],
 "learn": ["Literature", "Drama", "Theater", "Painting", "Printing Press", "Television"], "army": 0.8, "towns": 1},
"Religious": {"bent": {"Zealot": 0.45, "Peacemaker": 0.1}, "build": ["Temple", "Sacred site", "Monument", "Garden", "Amphitheater"],
 "learn": ["Ritual", "Religion", "Theology", "Scholasticism", "Printing Press"], "army": 1.0, "towns": 1},
"Economic": {"bent": {"Merchant": 0.45, "Schemer": 0.2, "Opportunist": 0.1}, "build": ["Market", "Harbor", "Bank", "Courthouse", "Stock exchange", "Train station", "National bank"],
 "learn": ["Trade", "Currency", "Sailing", "Banking", "Stocks", "Fiat Currency"], "army": 0.9, "towns": 1},
"Scientific": {"bent": {"Scholar": 0.45, "Builder": 0.15, "Isolationist": 0.15}, "build": ["Library", "University", "School", "Observatory", "Laboratory", "Research lab", "Spaceport", "Quantum lab"],
 "learn": ["Writing", "Philosophy", "Paper", "Scientific Method", "Electricity", "Computers", "Rocketry", "Fusion Power"], "army": 0.9, "towns": 1},
"Diplomatic": {"bent": {"Diplomat": 0.45, "Guardian": 0.25, "Peacemaker": 0.25}, "build": ["Market", "Monument", "Courthouse", "Library", "City walls"],
 "learn": ["Writing", "Currency", "Diplomacy", "Telecommunications"], "army": 0.9, "towns": 0}}

## The victory this people plays for. It is weighed again every 24 turns, and what has been begun is not lightly dropped.
static func plan(sim, f):
 if f.has("aim") and (sim.turn - f.aim.turn < 24 or not sim.towns(f.id)): return f.aim.k
 var kind = sim.Temperament.kind(f)
 var best = ""
 var top = -1.0
 var far = {}
 if sim.turn > 30: for row in sim.standings(f): far[row[0]] = float(row[1])
 for k in PLANS:
  var v = PLANS[k].bent.get(kind, 0.0) + 0.9 * far.get(k, 0.0) + 0.12 * int(f.get("aim", {}).get("k", "") == k) + (absi(hash([f.id, sim.world.world_seed, k])) % 100) * 0.0015
  if v > top:
   top = v
   best = k
 f.aim = {"k": best, "turn": sim.turn}
 return best

static func intent(sim, f): return PLANS[plan(sim, f)]

## Whether someone is about to win: holding a path already, or most of the way along one as the paths open. Looked at every few turns.
static var near_win = {}
static func closing(sim, o):
 if sim.turn < sim.claim_turn() - 10: return false
 if near_win.get("turn", -99) != sim.turn or near_win.get("seed") != sim.world.world_seed: near_win = {"turn": sim.turn, "seed": sim.world.world_seed}
 if not near_win.has(o.id): near_win[o.id] = o.get("streak", {}).values().any(func(n): return n > 0) or sim.standings(o).any(func(row): return row[1] >= 0.85)
 return near_win[o.id]

## How many settlements a people wants today. It grows with every age and never passes what it can govern.
static func towns(sim, f):
 var kind = sim.Temperament.kind(f)
 # As many as it can govern, less one or two for those who like it small and more for those who do not.
 var most = sim.Seasons.rule(f)
 var want = maxi(2, roundi(most * 0.7)) + level(sim).towns
 if most > 5: want += intent(sim, f).towns + int(kind in ["Conqueror", "Merchant", "Builder"]) - int(kind == "Isolationist")
 if sim.Creeds.has(sim, f, "agoge"): return mini(want, 4)
 want += 3 * int(sim.Creeds.has(sim, f, "satrapy")) + int(sim.Creeds.has(sim, f, "homestead"))
 return clampi(want, 1, sim.reach_of_rule(f) + int(kind == "Conqueror"))

## How many companies it keeps: enough for its towns, more for those who mean to use them.
static func army(sim, f):
 var kind = sim.Temperament.part(f, "war")
 return maxi(2, int((2.0 + 0.8 * sim.towns(f.id).size() + f.age / 3.0) * intent(sim, f).army * (0.8 + 0.5 * kind)) + level(sim).army + (2 + sim.towns(f.id).size() / 2 if f.war or f.has("design") else 0))

## Is this war worth going on with? The side that is winning does not let go until the other has nothing left, unless its
## ruler would rather be liked, or its own people are worn out.
static func presses(sim, f, id):
 if id >= sim.players.size() or not sim.towns(id): return false
 var war = sim.Temperament.part(f, "war") + 0.3 * int(plan(sim, f) == "Domination")
 # Nor does anybody gain by taking still more towns than can be held.
 if sim.stretch(f) > 2: return false
 if war < 0.3 or f.get("weariness", 0.0) > 12.0 + 16.0 * war: return false
 return sim.might(f.id) > sim.might(id) * (1.45 - 0.35 * war)

## The one city a people marches on: the nearest to its own land, and the worst hurt of those. Its troops go there together,
## and only turn aside for an enemy close by.
static func front(sim, f):
 var was = f.get("front", {})
 if was.get("turn", -99) == sim.turn: return was.at
 var best = -1
 var top = INF
 for c in sim.cities:
  if c.owner not in f.war or not f.seen.has(c.at) and c.owner < sim.players.size() and not sim.met(f, sim.players[c.owner]): continue
  var d = INF
  for t in sim.towns(f.id): d = minf(d, sim.world.near(t.at, c.at))
  d += 4.0 * c.hp / float(maxi(1, sim.city_max(c))) + (0.0 if was.get("at", -1) == c.at else 1.5) + 0.02 * sim.armor_of(c)
  if d < top:
   top = d
   best = c.at
 f.front = {"turn": sim.turn, "at": best}
 return best

## The nearest known tile with unknown country beside it that this unit could walk or sail to, or -1.
static func frontier(sim, f, u):
 var w = sim.world
 var sea = sim.UNITS[u.kind][7] == "Sea"
 var old = u.get("trail", -1)
 if old >= 0 and old != u.at and u.get("trail_due", 0) > sim.turn and w.tiles[old].adj.any(func(j): return not f.seen.has(j)): return old
 var best = -1
 var top = INF
 for i in w.patch(u.at, 14):
  if i == u.at or not f.seen.has(i) or w.tiles[i].water != sea or w.tiles[i].kind == "Mountains": continue
  if not w.tiles[i].adj.any(func(j): return not f.seen.has(j)): continue
  # Each scout keeps to a quarter of its own, so that two of them do not walk the same way.
  var d = w.near(i, u.at) + 0.25 * w.near(i, f.home) * (1.0 if sim.turn < 40 else -0.2) + (absi(hash([u.uid, i])) % 30) * 0.1
  if d < top:
   top = d
   best = i
 u.trail = best
 u.trail_due = sim.turn + 14
 return best

static func explore(sim, f, u):
 while u.mp > 0:
  var at = frontier(sim, f, u)
  if at < 0: return false
  var hop = sim.approach(u, at)
  if hop < 0:
   u.trail = -1
   u.trail_due = 0
   return false
  var was = u.at
  sim.step(u, hop)
  if u.at == was: return false
 return true

## The nearest barbarian camp, band or hunting pack that a people at peace should drive off: close to home and already found.
static func menace(sim, f, u):
 var best = null
 var top = 7.5
 for b in sim.beasts:
  if not f.seen.has(b.at): continue
  if not sim.Hordes.ours(b) and (sim.Wildlife.KINDS[b.kind][5] == "flee" or sim.world.near(u.at, b.at) > 2.5): continue
  if not sim.towns(f.id).any(func(c): return sim.world.near(c.at, b.at) < 7.0): continue
  var d = sim.world.near(u.at, b.at)
  if d < top:
   top = d
   best = b
 return best
