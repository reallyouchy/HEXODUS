extends RefCounted
## Production chains. Facilities turn materials from the common stockpile into metals, fuel and spacecraft parts each
## turn, limited by their workers. Shortfalls are imported automatically once a people trades,
## so a map without tin or coal slows an economy instead of stopping it.
const RAW = ["Wood", "Stone", "Horses", "Copper", "Tin", "Iron", "Coal", "Oil", "Uranium", "Aluminium"]
const GOODS = ["Bronze", "Steel", "Components", "Helium-3", "Antimatter"]
const PRICES = {"Wood": 3, "Stone": 3, "Horses": 7, "Copper": 6, "Tin": 7, "Iron": 10, "Coal": 6, "Oil": 9, "Uranium": 30, "Aluminium": 14, "Components": 45, "Helium-3": 40, "Antimatter": 90}
## The whole stockpile, in the order the top bar shows it.
const LEDGER = ["Gold", "Wood", "Stone", "Horses", "Copper", "Tin", "Bronze", "Iron", "Steel", "Coal", "Oil", "Uranium", "Aluminium", "Components", "Helium-3", "Antimatter"]
## facility: [[inputs, outputs, discovery needed]] tried in order each cycle
const RECIPES = {
"Stable": [[{}, {"Horses": 1}, ""]],
"Smelter": [[{"Copper": 1, "Tin": 1}, {"Bronze": 1}, "Bronze"]],
"Foundry": [[{"Iron": 2, "Coal": 1}, {"Steel": 1}, ""], [{"Iron": 2, "Wood": 3}, {"Steel": 1}, ""]],
"Refinery": [[{"Coal": 2}, {"Oil": 1}, ""]]}
const CHAIN = ["Stable", "Smelter", "Foundry", "Refinery"]
## Components are what everything in space is built from. These buildings make them out of any material at all, always from
## whatever the city holds most of: [how many a turn], and what one component takes of each material.
const PLANTS = {"Factory": 1, "Electronics plant": 2, "Spaceport": 3}
const PARTS = {"Wood": 6, "Stone": 6, "Copper": 4, "Tin": 4, "Coal": 4, "Bronze": 3, "Iron": 3, "Oil": 3, "Steel": 2, "Aluminium": 2, "Uranium": 1}
const SPARE = 10
## What a city would melt down next, or "" when it can spare nothing.
func feed(sim, c):
 var best = ""
 var most = 1.0
 for k in PARTS:
  var n = float(sim.at_hand(c, k) - SPARE) / PARTS[k]
  if n >= most:
   most = n
   best = k
 return best
const RESERVE = 30
const IMPORT_CAP = 8

func price(f, k):
 for group in f.get("prices", {}):
  if k in preload("res://src/livelihood.gd").DATA.basket.get(group, []): return roundi(f.prices[group] * (1.0 + 0.05 * f.get("demand", {}).get(k, 0.0)))
 return roundi(PRICES.get(k, 8) * (1.0 + 0.05 * f.get("demand", {}).get(k, 0.0)))

func can_import(sim, f):
 return sim.has("Currency", f) and (f.routes.size() > 0 or sim.has("Trade", f))

## Take inputs from stock, importing what is missing if allowed. Returns false and takes nothing if short.
func take(sim, f, c, inputs, ledger):
 var cost = 0
 var buy = {}
 for k in inputs:
  var short = max(0, inputs[k] - sim.at_hand(c, k))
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
   sim.gain(f, k, buy[k], c)
   ledger.imports[k] = ledger.imports.get(k, 0) + buy[k]
 for k in inputs: sim.spend(f, k, inputs[k], c)
 return true

func run(sim, f):
 for k in RAW + GOODS:
  if not f.stock.has(k): f.stock[k] = 0
 var ledger = {"made": {}, "short": {}, "imports": {}, "spent": 0}
 var towns = sim.towns(f.id)
 var target = 14 + 4 * towns.size()
 var fusion = towns.any(func(c): return "Fusion plant" in c.built)
 for c in towns:
  c.powered = true
  var crew = 1 + int(c.pop / 6)
  for facility in CHAIN:
   if not facility in c.built: continue
   var workers = 1 if facility == "Stable" else crew
   for cycle in workers:
    var done = false
    var idle = true
    for r in RECIPES[facility]:
     if r[2] and not sim.has(r[2], f): continue
     if r[1].keys().all(func(k): return sim.at_hand(c, k) >= target): continue
     idle = false
     if take(sim, f, c, r[0], ledger):
      for k in r[1]:
       sim.gain(f, k, r[1][k], c)
       ledger.made[k] = ledger.made.get(k, 0) + r[1][k]
      done = true
      break
    if idle: break
    if not done:
     ledger.short[facility] = ledger.short.get(facility, 0) + 1
     break
  if sim.has("Rocketry", f):
   for facility in PLANTS:
    if facility not in c.built: continue
    for i in PLANTS[facility]:
     if sim.at_hand(c, "Components") >= target: break
     var k = feed(sim, c)
     if not k:
      ledger.short[facility] = ledger.short.get(facility, 0) + 1
      break
     sim.spend(f, k, PARTS[k], c)
     sim.gain(f, "Components", 1, c)
     ledger.made["Components"] = ledger.made.get("Components", 0) + 1
  var grid = c.get("energy", [0, 0, 0.0])[2] >= 0.99 and c.energy[0] + int(fusion) > 0
  if "Factory" in c.built and not grid:
   var fuel = "Oil" if sim.at_hand(c, "Oil") > sim.at_hand(c, "Coal") else "Coal"
   c.powered = take(sim, f, c, {fuel: 1}, ledger)
   if not c.powered: ledger.short["Power"] = ledger.short.get("Power", 0) + 1
 f.industry = ledger
 return ledger
