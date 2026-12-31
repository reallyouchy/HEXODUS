extends RefCounted
## What the banks of a people hold, what they lend, and what happens to whoever cannot pay it back.

## The gold each house has room for. Savings are one sum, shared by every bank a people runs.
const HOLDS = {"Bank": 300, "Sukiennice": 400, "National bank": 2500}
## Banks beyond the planet: the room of each, and the world coins it mints a turn once there are any.
const VAULTS = {"Orbital bank": [8000, 1], "Interstellar bank": [30000, 2], "Intergalactic bank": [120000, 4]}
const GROWTH = 0.04
## The most interest one house pays in a turn, so that no hoard grows without end.
const TOP = {"Bank": 12, "Sukiennice": 16, "National bank": 50, "Orbital bank": 80, "Interstellar bank": 130, "Intergalactic bank": 220}
## What a loan costs: a fee when it is taken, and a little more on what is left each turn.
const FEE = 0.1
const INTEREST = 0.015
## The share of each turn's gold that goes to the lenders until nothing is owed.
const CUT = 0.3
## How long nobody lends to a people that has failed once.
const SHUNNED = 20

static func houses(sim, f):
 var out = []
 for c in sim.towns(f.id): for k in HOLDS: if k in c.built: out.append([c, k])
 for a in beyond(f): out.append(a)
 return out
## [place, kind] of every bank in space.
static func beyond(f):
 var out = []
 var built = f.get("realm", {}).get("built", {})
 for place in built: for k in built[place]: if VAULTS.has(k): out.append([place, k])
 return out
static func space_here(f, place): return beyond(f).any(func(e): return e[0] == place)
static func holds(k): return VAULTS[k][0] if VAULTS.has(k) else HOLDS[k]
static func room(sim, f): return int(houses(sim, f).reduce(func(n, e): return n + holds(e[1]), 0) * (1.0 + 0.01 * sim.Boons.rule(sim, f, "hold%")) * twice(sim, f))
static func twice(sim, f): return 2 if sim.Creeds.has(sim, f, "bourse") else 1
static func full(sim, f): return f.bank > 0 and f.bank >= room(sim, f)
## Savings grow only as far as the vaults go.
static func growth(sim, f): return clampi(maxi(1, int(f.bank * GROWTH * twice(sim, f))), 0, mini(maxi(0, room(sim, f) - f.bank), houses(sim, f).reduce(func(n, e): return n + TOP[e[1]], 0) * twice(sim, f))) if f.bank > 0 else 0
static func here(c): return HOLDS.keys().any(func(k): return k in c.built)

static func move_check(sim, f, n):
 if not sim.has("Currency", f) or not sim.has("Banking", f): return "Learn Banking first"
 if n < 0: return "" if -n <= f.bank else "You have %d saved" % f.bank
 if room(sim, f) == 0: return "Build a Bank first"
 if n > f.stock.Gold: return "You have %d gold" % f.stock.Gold
 return "Your banks are full" if f.bank + n > room(sim, f) else ""
static func move(sim, f, n):
 var why = move_check(sim, f, n)
 if why or n == 0: return why
 f.bank += n
 f.stock.Gold -= n
 if not full(sim, f): f.erase("bank_told")
 return ""

# ---- loans

static func fee(sim, f): return maxf(0.0, FEE * (1.0 - 0.01 * sim.Boons.rule(sim, f, "lend%")))
static func dearer(sim, f): return maxf(0.0, INTEREST * (1.0 - 0.01 * sim.Boons.rule(sim, f, "lend%")))
static func owed(f): return int(ceil(f.get("debt", 0.0) - 0.001))
## The most the banks would lend in all: a share of what they hold room for, and more to whoever earns more.
static func credit(sim, f): return int(room(sim, f) * 0.5) + 12 * maxi(0, sim.Economy.income(sim, f)) if room(sim, f) else 0
static func loan_most(sim, f): return maxi(0, credit(sim, f) - owed(f))
static func loan_check(sim, f, n):
 if not sim.has("Banking", f): return "Learn Banking first"
 if room(sim, f) == 0: return "Build a Bank first"
 if sim.turn < f.get("shunned", 0): return "Nobody lends to you until turn %d" % f.shunned
 if n <= 0: return "The banks will lend no more until some of it is paid back"
 return "The banks lend %d more at most" % loan_most(sim, f) if n > loan_most(sim, f) else ""
static func borrow(sim, f, n):
 var why = loan_check(sim, f, n)
 if why: return why
 f.stock.Gold += n
 f.debt = f.get("debt", 0.0) + n * (1.0 + fee(sim, f))
 sim.log_event(f.id, "Borrowed %d gold   ·   %d owed. %d%% of your gold goes to the banks until it is paid" % [n, owed(f), int(CUT * 100)])
 return ""
static func repay(sim, f, n):
 n = mini(mini(n, owed(f)), f.stock.Gold)
 if n <= 0: return "You owe nothing" if owed(f) == 0 else "You have no gold"
 f.stock.Gold -= n
 f.debt = f.debt - n
 if f.debt < 0.5: clear(sim, f)
 return ""
static func clear(sim, f):
 f.erase("debt")
 f.erase("strain")
 sim.log_event(f.id, "Your loans are paid back")

## What the lenders take from this turn's gold.
static func due(f, made): return mini(owed(f), ceili(maxf(0.0, made) * CUT)) if owed(f) else 0
## More is owed than anyone would lend, and it only grows from here.
static func strained(sim, f): return owed(f) > 0 and owed(f) > credit(sim, f) * 1.4 + 40 or owed(f) > 0 and f.stock.Gold <= 0 and sim.Economy.income(sim, f) <= 0
const PATIENCE = 6

## Once for each people, each turn.
static func turn(sim, f, made):
 if f.bank > 0: f.bank += growth(sim, f)
 if sim.Ledger.member(sim, f): for e in beyond(f): f.coins = sim.Ledger.held(f) + VAULTS[e[1]][1]
 if full(sim, f) and not f.has("bank_told"):
  f.bank_told = true
  sim.log_event(f.id, "Your banks are full   ·   %d gold saved, and no more interest until there is room" % f.bank)
 if not owed(f): return
 var pay = mini(due(f, made), f.stock.Gold)
 f.stock.Gold -= pay
 f.debt = (f.debt - pay) * (1.0 + dearer(sim, f))
 if f.debt < 0.5: return clear(sim, f)
 if not strained(sim, f):
  f.erase("strain")
  return
 f.strain = f.get("strain", 0) + 1
 if f.strain >= PATIENCE: return sim.Economy.strike(sim, f, "Bankruptcy")
 sim.log_event(f.id, "You owe more than you can carry   ·   bankrupt in %d turn%s" % [PATIENCE - f.strain, "" if PATIENCE - f.strain == 1 else "s"])

## The lenders take what there is, the rest is written off, and nobody trusts this people with money for a while.
static func ruin(sim, f):
 var lost = owed(f)
 f.erase("debt")
 f.erase("strain")
 f.stock.Gold = int(f.stock.Gold * 0.25)
 f.bank = 0
 f.shunned = sim.turn + SHUNNED
 sim.shake(f, 15.0)
 # Soldiers who are not paid go home: the last hired first.
 var gone = sim.troops(f.id).filter(func(u): return sim.UNITS[u.kind][2] > 0)
 gone = gone.slice(maxi(1, gone.size() - ceili(gone.size() * 0.15))) if gone.size() > 3 else []
 for u in gone: sim.units.erase(u)
 return "%d gold of debt is written off   ·   your savings are gone%s" % [lost, "   ·   %d unpaid companies went home" % gone.size() if gone else ""]

## The computer peoples borrow only in need, and pay back as soon as they can. Spare gold goes to the vault.
static func think(sim, f):
 if not sim.has("Banking", f): return
 if owed(f) and f.stock.Gold > 60: repay(sim, f, f.stock.Gold - 60)
 elif not owed(f) and f.war and f.stock.Gold < 15 and loan_most(sim, f) >= 40: borrow(sim, f, mini(80, int(loan_most(sim, f) * 0.5)))
 elif not owed(f) and f.stock.Gold > 400: move(sim, f, mini(f.stock.Gold - 300, maxi(0, room(sim, f) - f.bank)))
 elif f.stock.Gold < 30 and f.bank > 0: move(sim, f, -mini(100, f.bank))
