extends RefCounted
## The stock market. Companies grow out of what a people really does: rails laid make a railway worth something, wells an
## oil company. A share pays a little every turn, and its price follows the trade behind it, war and hard times.
const NEED = "Stocks"
const HOUSE = "Stock exchange"
## A hundred shares to a company, whoever holds them.
const SHARES = 100
const YIELD = 0.025
## What a trade needs before anyone founds a company on it.
const START = 2
## [discovery, icon, what it lives on]
const TRADES = {
"Shipping": ["Stocks", "Harbor", "harbors and trade routes"], "Bank": ["Stocks", "Bank", "banks and savings"], "Mining": ["Stocks", "Mine", "mines and quarries"], "Textiles": ["Stocks", "Plantation", "plantations and pastures"],
"Railways": ["Steam Engine", "Railroad", "railroads and stations"], "Steel": ["Mechanization", "Foundry", "foundries and factories"], "Electric": ["Electricity", "Coal plant", "power stations"], "Oil": ["Petroleum", "Oil well", "oil wells and refineries"],
"Airlines": ["Aviation", "Airport", "airports"], "Broadcasting": ["Telecommunications", "Broadcast tower", "broadcast towers and theaters"], "Computing": ["Computers", "Electronics plant", "electronics plants and research labs"], "Spaceways": ["Orbital Mechanics", "Spaceport", "works beyond the planet"]}
const WORKS = {"Shipping": ["Harbor"], "Bank": ["Bank", "National bank", "Sukiennice"], "Railways": ["Train station"], "Steel": ["Foundry", "Factory", "Smelter"], "Oil": ["Refinery"], "Broadcasting": ["Broadcast tower", "Theater"], "Computing": ["Electronics plant", "Research lab", "Quantum lab"], "Spaceways": ["Spaceport"]}
const LAND = {"Mining": ["Mine", "Quarry"], "Textiles": ["Plantation", "Pasture"], "Oil": ["Oil well"], "Airlines": ["Airport"], "Electric": ["Coal plant", "Oil plant", "Hydro dam", "Geothermal plant", "Wind farm", "Solar farm", "Nuclear plant"]}

## Every company in the world: {"0:Shipping": {price, past}}.
static func board(sim):
 if not sim.options.has("stocks"): sim.options.stocks = {}
 return sim.options.stocks
static func home(k): return int(k.get_slice(":", 0))
static func line(k): return k.get_slice(":", 1)
static func label(sim, k): return "%s %s" % [sim.label(home(k)), line(k)]
static func price(sim, k): return maxi(1, roundi(board(sim)[k].price)) if board(sim).has(k) else 0
static func held(f, k): return int(f.get("shares", {}).get(k, 0))
static func sold(sim, k): return sim.players.reduce(func(n, f): return n + held(f, k), 0)
static func open(sim, f): return sim.towns(f.id).any(func(c): return c.built.any(func(b): return sim.Instead.WORKS.get(b, b) == HOUSE))
static func worth(sim, f): return f.get("shares", {}).keys().reduce(func(n, k): return n + held(f, k) * price(sim, k), 0)
## What the shares of one company, or of all of them, bring in a turn.
static func pays(sim, f, k): return held(f, k) * board(sim)[k].price * YIELD if board(sim).has(k) else 0.0
static func dividends(sim, f): return int(f.get("shares", {}).keys().reduce(func(n, k): return n + pays(sim, f, k), 0.0))

## How large each trade of a people is.
static func sizes(sim, f):
 var out = {}
 for k in TRADES: if sim.has(TRADES[k][0], f): out[k] = 0.0
 for c in sim.towns(f.id):
  for b in c.built: for k in WORKS: if out.has(k) and b in WORKS[k]: out[k] += 2.0
  for i in sim.territory(c):
   var t = sim.world.tiles[i]
   for k in LAND: if out.has(k) and t.improvement in LAND[k]: out[k] += 1.0
   if out.has("Railways") and t.get("road", "") == "Railroad": out.Railways += 0.5
 if out.has("Shipping"): out.Shipping += 1.5 * sim.Trade.running(sim, f).size()
 if out.has("Bank"): out.Bank += minf(8.0, f.bank / 400.0)
 if out.has("Spaceways"): for a in f.get("realm", {}).get("built", {}).values(): out.Spaceways += a.size()
 return out

## What a share ought to cost: large trades are worth more, and war and hard times less.
static func goal(sim, f, size):
 var mood = 1.0 - (0.2 if not f.war.is_empty() else 0.0) - (sim.Economy.DISASTERS[f.crisis.kind][3] if f.get("crisis", {}) else 0.0)
 return (8.0 + 9.0 * sqrt(size)) * mood

static func check(sim, f, k, n):
 if not sim.has(NEED, f): return "Discover Stocks first"
 if not open(sim, f): return "Build a Stock exchange first"
 if not board(sim).has(k): return "This company is gone"
 if n < 0: return "" if held(f, k) >= -n else "You hold %d" % held(f, k)
 if home(k) != f.id and home(k) in f.war: return "Not while you are at war with them"
 if sold(sim, k) + n > SHARES: return "Only %d shares are left" % (SHARES - sold(sim, k))
 return "Needs %d gold" % (price(sim, k) * n) if f.stock.Gold < price(sim, k) * n else ""
## Buy with a positive number, sell with a negative one.
static func trade(sim, f, k, n):
 var why = check(sim, f, k, n)
 if why or n == 0: return why
 f.stock.Gold -= price(sim, k) * n
 if not f.has("shares"): f.shares = {}
 f.shares[k] = held(f, k) + n
 if f.shares[k] <= 0: f.shares.erase(k)
 return ""

## Once for each people, each turn: dividends, and what the computer peoples do with spare gold.
static func turn(sim, f):
 f.stock.Gold += dividends(sim, f)
 if f.id < sim.humans or (sim.turn + f.id) % 5 or not open(sim, f): return
 if f.stock.Gold < 20:
  for k in f.get("shares", {}).keys(): return trade(sim, f, k, -mini(5, held(f, k)))
 elif f.stock.Gold > 250:
  var list = board(sim).keys().filter(func(k): return check(sim, f, k, 3) == "")
  if list: trade(sim, f, list[posmod(hash([sim.turn, f.id]), list.size())], 3)

## Once a round: companies are founded and fail, and prices move.
static func round_(sim, rng):
 var b = board(sim)
 for f in sim.players:
  var market = sim.has(NEED, f) and sim.towns(f.id).size() > 0 and (open(sim, f) or b.keys().any(func(k): return home(k) == f.id))
  var size = sizes(sim, f) if market else {}
  for k in TRADES:
   var id = "%d:%s" % [f.id, k]
   var n = size.get(k, 0.0)
   if not b.has(id):
    if n >= START:
     var at = snappedf(goal(sim, f, n), 0.01)
     b[id] = {"price": at, "past": [at]}
     tell(sim, id, "%s has gone public   ·   shares at %d gold" % [label(sim, id), price(sim, id)], f.id)
    continue
   if n <= 0.0:
    tell(sim, id, "%s has failed   ·   its shares are worth nothing" % label(sim, id), f.id)
    b.erase(id)
    for o in sim.players: o.get("shares", {}).erase(id)
    continue
   var e = b[id]
   e.price = snappedf(clampf(lerpf(e.price, goal(sim, f, n), 0.15) * (1.0 + rng.randf_range(-0.05, 0.05)), 1.0, 200.0), 0.01)
   e.past.append(e.price)
   if e.past.size() > 30: e.past.pop_front()
## News for the people it belongs to and for whoever holds shares.
static func tell(sim, k, text, own):
 for o in sim.players: if o.id == own or held(o, k): sim.log_event(o.id, text)

## A crash: every company of this people is worth half as much overnight.
static func crash(sim, f):
 for k in board(sim): if home(k) == f.id: board(sim)[k].price = snappedf(maxf(1.0, board(sim)[k].price * 0.5), 0.01)
