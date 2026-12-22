extends RefCounted
## Production chains. Facilities in settlements turn stockpiled materials into goods each turn,
## limited by their workers. Shortfalls are imported automatically once a people trades,
## so a map without tin or coal slows an economy instead of stopping it.
const RAW = ["Wood", "Stone", "Clay", "Copper", "Tin", "Iron", "Coal", "Oil", "Uranium"]
const GOODS = ["Tools", "Bronze", "Steel", "Machinery", "Fuel", "Electronics", "Components"]
const PRICES = {"Wood": 3, "Stone": 3, "Clay": 3, "Copper": 6, "Tin": 7, "Iron": 10, "Coal": 6, "Oil": 9, "Uranium": 30}
## facility: [[inputs, outputs, discovery needed]] tried in order each cycle
const RECIPES = {
"Workshop": [[{"Wood": 1, "Stone": 1}, {"Tools": 1}, ""], [{"Copper": 1, "Tin": 1}, {"Bronze": 1}, "Bronze"]],
"Foundry": [[{"Iron": 2, "Coal": 1}, {"Steel": 1}, ""], [{"Iron": 2, "Wood": 3}, {"Steel": 1}, ""]],
"Factory": [[{"Steel": 1, "Tools": 1}, {"Machinery": 1}, ""]],
"Refinery": [[{"Oil": 1}, {"Fuel": 2}, ""]],
"Electronics plant": [[{"Copper": 1, "Machinery": 1}, {"Electronics": 1}, ""]],
"Spaceport": [[{"Electronics": 1, "Steel": 1}, {"Components": 1}, ""]]}
const CHAIN = ["Workshop", "Foundry", "Refinery", "Factory", "Electronics plant", "Spaceport"]
const RESERVE = 30
const IMPORT_CAP = 8

func price(f, k):
 for group in f.get("prices", {}):
  if k in preload("res://src/livelihood.gd").DATA.basket[group]: return f.prices[group]
 return PRICES.get(k, 8)

func can_import(sim, f):
 return sim.has("Coinage", f) and (f.routes.size() > 0 or sim.has("Trade", f))

## Take inputs from stock, importing what is missing if allowed. Returns false and takes nothing if short.
func take(sim, f, inputs, ledger):
 var cost = 0
 var buy = {}
 for k in inputs:
  var short = max(0, inputs[k] - f.stock.get(k, 0))
  if short > 0:
   if k in GOODS or not can_import(sim, f): return false
   buy[k] = short
   cost += short * price(f, k)
 if cost > 0:
  var bought = ledger.imports.values().reduce(func(a, b): return a + b, 0)
  if f.stock.Gold - cost < RESERVE or bought + buy.values().reduce(func(a, b): return a + b, 0) > IMPORT_CAP: return false
  f.stock.Gold -= cost
  ledger.spent += cost
  for k in buy:
   f.stock[k] = f.stock.get(k, 0) + buy[k]
   ledger.imports[k] = ledger.imports.get(k, 0) + buy[k]
 for k in inputs: f.stock[k] -= inputs[k]
 return true

func run(sim, f):
 for k in RAW + GOODS:
  if not f.stock.has(k): f.stock[k] = 0
 var ledger = {"made": {}, "short": {}, "imports": {}, "spent": 0}
 var towns = sim.towns(f.id)
 var target = 12 + 6 * towns.size()
 var fusion = towns.any(func(c): return "Fusion plant" in c.built)
 for c in towns:
  c.powered = true
  var workers = 1 + int(c.pop / 6)
  for facility in CHAIN:
   if not facility in c.built: continue
   for cycle in workers:
    var done = false
    var idle = true
    for r in RECIPES[facility]:
     if r[2] and not sim.has(r[2], f): continue
     if r[1].keys().all(func(k): return f.stock.get(k, 0) >= target): continue
     idle = false
     if take(sim, f, r[0], ledger):
      for k in r[1]:
       f.stock[k] = f.stock.get(k, 0) + r[1][k]
       ledger.made[k] = ledger.made.get(k, 0) + r[1][k]
      done = true
      break
    if idle: break
    if not done:
     ledger.short[facility] = ledger.short.get(facility, 0) + 1
     break
  var grid = fusion and ("Fusion plant" in c.built or sim.territory(c).any(func(i): return sim.world.tiles[i].improvement == "Power lines"))
  if "Factory" in c.built and not grid:
   var fuel = "Fuel" if f.stock.get("Fuel", 0) > 0 else "Coal"
   c.powered = take(sim, f, {fuel: 1}, ledger)
   if not c.powered: ledger.short["Power"] = ledger.short.get("Power", 0) + 1
 f.industry = ledger
 return ledger
