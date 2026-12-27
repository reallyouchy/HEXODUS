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
const ROAD = ["Stone Tools", "Fire", "Language", "Shelter", "Domestication", "Pottery", "Agriculture", "Construction", "Animal Husbandry", "Metallurgy", "Wheel", "Writing", "Bronze", "Masonry", "Currency", "Government", "Horseriding", "Iron", "Engineering", "Philosophy", "Machines", "Gunpowder", "Architecture", "Banking", "Printing Press", "Scientific Method", "Steam Engine", "Steel", "Electricity", "Mechanization", "Internal Combustion", "Computers", "Automation", "Rocketry", "Fusion Power"]

## The next discovery on the way to the next thing on that road that can be begun today, or "".
static func aim(sim, f):
 if wits(sim) < 1: return ""
 var lore = sim.lore
 var ctx = lore.context(sim, f)
 for key in ROAD:
  if key in f.tech or not lore.nodes.has(key): continue
  if lore.nodes[key].age > f.age + 2: return ""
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
   if st[1] and (best == "" or lore.price(k) * (1.0 if st[2] else 5.0) < lore.price(best) * (1.0 if lore.status(sim, f, best, ctx)[2] else 5.0)): best = k
  if best: return best
 return ""

## A people that lost its last fire to hunger, beasts or weather, and to nobody's army, has kin who walk back to the old ground.
static func survive(sim, f):
 if not f.has("primed"):
  f.primed = true
  if sim.turn < 5: for i in level(sim).guards: sim.spawn(f.id, "Stone warrior", sim.Siege.berth(sim, f.id, "Stone warrior", f.home))
 if sim.towns(f.id) or sim.founders(f.id) or f.get("overrun", false) or f.age > 5 or f.has("dormant"): return
 f.lost = f.get("lost", 0) + 1
 if f.lost < 4: return
 f.lost = 0
 for id in [f.home] + Array(sim.world.patch(f.home, 5)):
  if sim.settle_why(id, f.id) != "" or sim.unit_at(id) or sim.beast_at(id): continue
  if sim.beasts.any(func(b): return sim.world.near(b.at, id) < 2.5): continue
  var band = sim.spawn(f.id, "Settler" if sim.has("Agriculture", f) else "Hunter-gatherer", id)
  band.hp = 100
  f.home = id
  return

## Gold is for use: first what lies broken or stands open, then units that are out of date, then whatever is being built.
static func spend(sim, f):
 if wits(sim) < 2 and not (wits(sim) == 1 and sim.turn % 4 == f.id % 4) or not sim.has("Currency", f): return
 var keep = 25 + 12 * f.age
 for u in sim.troops(f.id):
  if f.stock.Gold < keep: return
  if sim.obsolete(u.kind) and sim.successor(u.kind)[1] and f.stock.Gold - sim.upgrade_price(u) >= keep and sim.upgrade_check(u) == "": sim.upgrade(u)
 var bought = 0
 for c in sim.towns(f.id):
  if bought >= maxi(1, wits(sim)): return
  var k = c.job
  if not k or "@" in k or k in sim.WONDERS or sim.Projects.ROWS.has(k) or sim.Instead.for_hire(sim, k): continue
  var price = sim.gold_cost(k, c)
  if f.stock.Gold - price < keep or sim.lacking(c, k) and not sim.paid(c, k) or not sim.allowed(k, c): continue
  f.stock.Gold -= price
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
