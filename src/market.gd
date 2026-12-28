extends RefCounted
## Supply and demand. Whatever a people buys with gold grows dearer the next time, and so do its materials; both ease
## back a tenth of the way each turn. What a city is short of, and what it can spare, decides what merchants carry.
const ITEM = 0.15
const PART = 0.05
const EASE = 0.9

static func heat(f, k): return f.get("demand", {}).get(k, 0.0)

## How many times its usual price an order costs in gold just now.
static func surge(sim, f, k):
 k = sim.order_name(k)
 var up = ITEM * heat(f, k)
 for m in sim.bill(k): up += PART * heat(f, m)
 return 1.0 + up

static func bought(sim, f, k):
 k = sim.order_name(k)
 if not f.has("demand"): f.demand = {}
 for m in [k] + sim.bill(k).keys(): f.demand[m] = heat(f, m) + 1.0

static func ease(f):
 var d = f.get("demand", {})
 for k in d.keys():
  d[k] *= EASE
  if d[k] < 0.1: d.erase(k)

## Why the price stands above the usual one, in a few words, or "".
static func words(sim, f, k):
 var up = roundi((surge(sim, f, k) - 1.0) * 100.0)
 if up < 1: return ""
 k = sim.order_name(k)
 var hot = sim.bill(k).keys().filter(func(m): return heat(f, m) >= 0.1)
 var why = (["you bought this lately"] if heat(f, k) >= 0.1 else []) + ([" and ".join(hot).to_lower() + (" is" if hot.size() == 1 else " are") + " in demand"] if hot else [])
 return "+%d%%: %s. Eases by a tenth each turn" % [up, ", ".join(why)]

## ---------------------------------------------------------------- what a city wants
## What a city likes to keep of a good: enough for its size, its orders and its plants, and a little more of what its
## people have been buying. That last part never goes above BIAS, so no city can pull in everything.
const BIAS = 4.0
static func wants(sim, c, k):
 var n = 3.0 + c.pop / 5.0
 var orders = ([c.job] if c.get("job", "") else []) + c.get("queue", [])
 for o in orders.slice(0, 3):
  if not sim.paid(c, o): n += sim.bill(o).get(k, 0)
 for b in c.get("built", []):
  for r in sim.industry.RECIPES.get(b, []): n += 2.0 * r[0].get(k, 0)
 if c.owner < sim.players.size(): n += minf(BIAS, heat(sim.players[c.owner], k))
 return n
static func short(sim, c, k): return maxf(0.0, wants(sim, c, k) - sim.at_hand(c, k))
static func spare(sim, c, k): return maxi(0, floori(sim.at_hand(c, k) - wants(sim, c, k) * 0.7))

## A merchant's load, one good at a time: each piece is whatever the far end is still shortest of. {good: how many}
static func load(sim, here, there, hold, skip = {}):
 var out = {}
 var give = {}
 var ask = {}
 for k in sim.industry.LEDGER:
  if k in ["Gold", "Uranium"] or skip.has(k): continue
  var s = spare(sim, here, k)
  var d = short(sim, there, k) if there else 3.0
  if s < 1 or d < 1.0: continue
  give[k] = s
  ask[k] = d
 for n in hold:
  var best = ""
  for k in give: if give[k] >= 1 and ask[k] >= 1.0 and (best == "" or ask[k] > ask[best]): best = k
  if best == "": break
  give[best] -= 1
  ask[best] -= 1.0
  out[best] = out.get(best, 0) + 1
 # With every need met the rest of the hold evens out the two stores, so a good that one place digs up reaches them all.
 var left = hold
 for k in out: left -= out[k]
 if there == null: return out
 var here_has = {}
 var there_has = {}
 for k in sim.industry.LEDGER:
  if k in ["Gold", "Uranium"] or skip.has(k): continue
  here_has[k] = sim.at_hand(here, k) - out.get(k, 0)
  there_has[k] = sim.at_hand(there, k) + out.get(k, 0)
 while left > 0:
  var best = ""
  for k in here_has: if here_has[k] - there_has[k] >= 2 and here_has[k] > 2 and (best == "" or here_has[k] - there_has[k] > here_has[best] - there_has[best]): best = k
  if best == "": break
  here_has[best] -= 1
  there_has[best] += 1
  out[best] = out.get(best, 0) + 1
  left -= 1
 return out

## A free people has no books. It gives what is short at the other end, out of what the land about it bears.
const BEARS = ["Wood", "Stone", "Copper", "Tin", "Iron", "Coal"]
static func wild_load(sim, f, there, hold, at, skip = {}):
 var bears = {}
 for i in sim.world.patch(at, 2):
  var t = sim.world.tiles[i]
  if t.water: continue
  if t.bio in ["Forest", "Jungle", "Taiga", "Mangroves"]: bears["Wood"] = true
  if t.kind in ["Hills", "Mountains", "Volcano"]: bears["Stone"] = true
  if t.res in BEARS: bears[t.res] = true
 var goods = BEARS.filter(func(k): return bears.has(k) and not skip.has(k)).filter(func(k): return k in ["Wood", "Stone"] or (sim.has("Metallurgy", f) and k in ["Copper", "Tin"]) or (sim.has("Iron", f) and k in ["Iron", "Coal"]))
 if goods.is_empty(): return {}
 var ask = {}
 for k in goods: ask[k] = short(sim, there, k) if there else 1.0
 var out = {}
 for n in hold:
  var best = goods[0]
  for k in goods: if ask[k] > ask[best]: best = k
  ask[best] -= 1.5
  out[best] = out.get(best, 0) + 1
 return out
