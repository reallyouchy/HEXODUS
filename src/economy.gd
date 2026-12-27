extends RefCounted
## The whole of a people's money: how far its economy has come, how fast prices climb, what the bank does about it, and
## what goes wrong when nobody does anything. Prices bought in gold follow inflation (Money.dear).
const Money = preload("res://src/money.gd")
const Bank = preload("res://src/bank.gd")

## Each stage of an economy: [name, discovery that opens it, icon, what it brings].
const STAGES = [
["Barter", "", "../production/market", "Goods change hands for goods"],
["Coinage", "Currency", "Gold", "Gold can buy work and land, and prices begin to move"],
["Banking", "Banking", "../production/bank", "Savings earn interest, and the bank can steer prices"],
["Stock markets", "Stocks", "Economy", "Fortunes are made on paper, and lost there"],
["National currency", "Fiat Currency", "../production/bank", "Money rests on trust in whoever prints it"],
["World coin", "Cryptocurrency", "Crypto", "A coin that belongs to no country"],
["Stellar economy", "Galactic Charter", "Star", "Trade between the stars"]]

static func stage(sim, f):
 var at = 0
 for i in STAGES.size(): if STAGES[i][1] != "" and sim.has(STAGES[i][1], f): at = i
 return at

## How the bank leans: [effect on prices each turn, share of income it costs or lends, words].
const STANCES = {
"Tight money": [-5.0, -0.08, "Prices fall. Income is 8% lower"],
"Steady": [0.0, 0.0, "The bank lets prices find their level"],
"Easy money": [4.0, 0.08, "Income is 8% higher. Prices climb"]}

## Disasters of money: [discovery that makes them possible, chance a turn, turns they last, share of income lost, words, guard].
const DISASTERS = {
"Debasement panic": ["Currency", 0.005, 5, 0.25, "Nobody trusts the coins, and prices leap", "Keep inflation under 8%"],
"Bank run": ["Banking", 0.005, 4, 0.2, "Savers empty the vaults", "Keep some gold in hand beside your deposits"],
"Trade slump": ["Trade", 0.004, 8, 0.2, "Merchants stay at home", "Trade with more than one people"],
"Market crash": ["Stocks", 0.006, 8, 0.35, "Fortunes made on paper are gone in a day", "Tight money cools the market"],
"Hyperinflation": ["Fiat Currency", 0.004, 6, 0.5, "Money loses its worth by the hour", "Keep inflation under 15%"],
"Debt crisis": ["Stocks", 0.004, 8, 0.3, "Lenders want their money back at once", "Never let the treasury run dry"],
"Bankruptcy": ["Banking", 0.0, 10, 0.5, "The lenders have taken what they could", "Never owe more than your banks would lend"],
"Great depression": ["Stocks", 0.0015, 10, 0.35, "Banks fail one after another across the whole world", "Keep debts low and money tight"]}
## What every people that knows the discovery feels at once.
const WORLDWIDE = ["Great depression"]

static func income(sim, f): return sim.towns(f.id).reduce(func(s, c): return s + sim.income(c)[3], 0)

## What pushes prices up or holds them down, as [cause, percent].
static func drivers(sim, f):
 var out = []
 if not sim.has("Currency", f): return out
 var made = 20.0 + 6.0 * maxi(1, income(sim, f))
 out.append(["A growing economy", 1.0 + 0.2 * f.age])
 out.append(["Gold lying in the treasury", clampf(4.0 * f.stock.Gold / made - 1.0, 0.0, 9.0)])
 var foes = f.war.filter(func(w): return w < sim.players.size()).size()
 if foes: out.append(["War", 2.0 * foes])
 if f.bank > 0: out.append(["Savings kept in the bank", -minf(5.0, 5.0 * f.bank / made)])
 var lanes = sim.Trade.running(sim, f).size()
 if lanes: out.append(["Goods brought by merchants", -minf(3.0, 0.8 * lanes)])
 if Money.issued(f): out.append(["Trust in the %s" % f.coin.name, clampf((1.0 - Money.rate(f)) * 14.0, -4.0, 10.0)])
 var lean = f.get("stance", "Steady")
 if lean != "Steady": out.append(["The bank   ·   " + lean.to_lower(), STANCES[lean][0]])
 if f.get("crisis", {}): out.append([f.crisis.kind, 12.0 if f.crisis.kind in ["Hyperinflation", "Debasement panic"] else 2.0])
 return out.filter(func(r): return absf(r[1]) >= 0.05)

static func goal(sim, f): return clampf(drivers(sim, f).reduce(func(s, r): return s + r[1], 0.0), -3.0, 80.0)

static func lean(sim, f, k):
 if not sim.has("Banking", f): return "Discover Banking first"
 f.stance = k
 return ""

## How likely each disaster is this turn.
static func risk(sim, f, k):
 var row = DISASTERS[k]
 if not sim.has(row[0], f) or not sim.has("Currency", f) or sim.towns(f.id).is_empty(): return 0.0
 var rise = f.get("inflation", 0.0)
 var v = row[1]
 match k:
  "Debasement panic": v *= (0.3 if rise < 8.0 else 1.0 + rise / 10.0) * float(not Money.issued(f))
  "Bank run": v *= 0.0 if f.bank < 40 else (3.0 if f.stock.Gold * 3 < f.bank else 0.5)
  "Trade slump": v *= 0.6 if f.get("lanes", []).size() > 1 else 1.4
  "Market crash": v *= 0.4 if f.get("stance", "") == "Tight money" else (2.0 if f.get("stance", "") == "Easy money" else 1.0)
  "Hyperinflation": v *= 0.0 if not Money.issued(f) or rise < 15.0 else rise / 6.0
  "Debt crisis": v *= (3.0 if f.stock.Gold < 15 else 0.4) + 4.0 * Bank.owed(f) / maxf(40.0, Bank.credit(sim, f))
  # Bankruptcy is no accident: it comes of itself once a debt has been too heavy for too long.
  "Bankruptcy": return 0.0
  "Great depression": v *= (1.0 if f.get("stance", "") != "Easy money" else 2.0) + (1.5 if Bank.owed(f) else 0.0)
 return v * float(sim.options.get("disasters", 1))

static func strike(sim, f, k, alone = false):
 var row = DISASTERS[k]
 if k in WORLDWIDE and not alone:
  for o in sim.players: if sim.has(row[0], o) and sim.has("Currency", o) and sim.towns(o.id) and not o.has("dormant"): strike(sim, o, k, true)
  return
 f.crisis = {"kind": k, "until": sim.turn + row[2]}
 f.last_crisis = sim.turn
 var note = row[4]
 match k:
  "Bank run":
   var gone = int(f.bank * 0.35)
   f.bank -= gone
   note += "   ·   %d gold of savings lost" % gone
  "Debasement panic": f.inflation = f.get("inflation", 0.0) + 10.0
  "Hyperinflation":
   f.inflation = f.get("inflation", 0.0) + 25.0
   f.bank = int(f.bank * 0.5)
   f.stock.Gold = int(f.stock.Gold * 0.6)
  "Market crash":
   f.bank = int(f.bank * 0.75)
   sim.Stocks.crash(sim, f)
  "Debt crisis":
   sim.shake(f, 6.0)
   if Bank.owed(f): f.debt *= 1.2
  "Bankruptcy": note += ". " + Bank.ruin(sim, f)
  "Great depression":
   sim.Stocks.crash(sim, f)
   sim.shake(f, 5.0)
   f.bank = int(f.bank * 0.7)
 sim.log_event(f.id, "%s   ·   %s. Income is %d%% lower for %d turns" % [k, note, int(row[3] * 100), row[2]])

## Once for each people, each turn: prices move, the bank leans, and now and then something breaks.
static func turn(sim, f):
 if not sim.has("Currency", f): return
 f.inflation = snappedf(lerpf(f.get("inflation", 0.0), goal(sim, f), 0.18), 0.01)
 var past = f.get("inflation_log", [])
 past.append(f.inflation)
 if past.size() > 32: past.pop_front()
 f.inflation_log = past
 if f.id >= sim.humans: f.stance = "Tight money" if f.inflation > 9.0 and sim.has("Banking", f) else "Steady"
 if f.get("crisis", {}) and f.crisis.until <= sim.turn:
  sim.log_event(f.id, "%s is over" % f.crisis.kind)
  f.crisis = {}
 var made = income(sim, f)
 var part = STANCES[f.get("stance", "Steady")][1] - (DISASTERS[f.crisis.kind][3] if f.get("crisis", {}) else 0.0)
 f.stock.Gold = maxi(0, f.stock.Gold + roundi(made * part))
 if f.id >= sim.humans and (sim.turn + f.id) % 3 == 0: Bank.think(sim, f)
 Bank.turn(sim, f, made * (1.0 + part))
 if f.inflation > 20.0: sim.shake(f, 1.0)
 if f.get("crisis", {}) or sim.turn - f.get("last_crisis", -99) < 14: return
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, f.id, "money"])
 for k in DISASTERS:
  if rng.randf() < risk(sim, f, k):
   strike(sim, f, k)
   return
