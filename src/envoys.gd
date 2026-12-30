extends RefCounted
## Peoples of other stars at the bargaining table. They sit there like any ruler: goods, promises and treaties on both sides,
## weighed by the same scales (src/parley.gd). What they own is kept in their row of src/starfolk.gd, and what is made here is
## only the chair they sit in: the few figures of a ruler that the table asks for.

const GOODS = ["Gold", "Components", "Steel", "Aluminium", "Uranium", "Helium-3", "Antimatter"]
## What each temper has most of, and what they pay well for.
const RICH = {"trade": ["Gold", "Steel"], "learning": ["Helium-3", "Uranium"], "wonders": ["Aluminium", "Steel"], "growth": ["Components", "Aluminium"], "strength": ["Uranium", "Antimatter"]}

## The goods that can cross between the stars in this world: those of the list that it knows of.
static func wares(sim): return GOODS.filter(func(k): return k in ["Gold", "Components", "Helium-3", "Antimatter"] or k in sim.industry.LEDGER)

## Their store. It fills again with the years, and never runs over.
static func hold(sim, name):
 var e = sim.Starfolk.row(sim, name)
 var care = sim.Starfolk.TEMPERS[e.temper][1] if e.kind == "empire" else "trade"
 var full = func(k):
  var r = 6 + absi(hash([name, k])) % 14
  return 60 + r * 8 if k == "Gold" else (r + 22 if k in RICH.get(care, []) else r)
 if not e.has("hold"):
  e.hold = {}
  e.held = sim.turn
  for k in wares(sim): e.hold[k] = full.call(k)
 var gone = sim.turn - int(e.get("held", sim.turn))
 if gone > 0:
  e.held = sim.turn
  for k in wares(sim):
   var most = full.call(k)
   if e.hold.get(k, 0) < most: e.hold[k] = mini(most, e.hold.get(k, 0) + maxi(1, int(ceil(most * gone / 40.0))))
 return e.hold

static func seat(sim, id):
 var name = sim.Starfolk.called(sim, id)
 var me = sim.p
 var e = sim.Starfolk.row(sim, name)
 var c = sim.Starfolk.contact(sim, me, name)
 var out = {"id": id, "folk": name, "stock": hold(sim, name), "war": [me.id] if sim.Starfolk.at_war(sim, me, name) else [], "allies": [me.id] if "Alliance" in c.treaties else [], "opinion": {me.id: c.rel}, "seen": {}, "works": [], "acts": {}, "grudges": {}}
 out.parley = e.get("parley", {})
 return out

static func might(sim, g): return 40.0 + sim.Starfolk.force(sim, g.folk)
static func pacts(sim): return ["Make peace"] + sim.ties.PROPOSALS.keys().filter(func(k): return k != "Exchange maps")
static func sworn(sim, g): return sim.Starfolk.contact(sim, sim.p, g.folk).treaties

static func goods(sim, f):
 return wares(sim).filter(func(k): return f.has("folk") or k != "Gold" or sim.has("Currency", f)).map(func(k): return [k, int(f.stock.get(k, 0))])

static func terms(sim, f, g):
 var name = f.folk if f.has("folk") else g.folk
 var out = ["Maps"]
 if not f.has("folk") and sim.Starfolk.sanctioned(f, name): out.insert(0, "Lift sanctions")
 return out

static func bar(sim, f, g, k, on = []):
 var name = f.folk if f.has("folk") else g.folk
 var me = g if f.has("folk") else f
 var mine = sworn(sim, {"folk": name})
 var war = sim.Starfolk.at_war(sim, me, name)
 if k == "Make peace": return "" if war else "You are not at war"
 if war and "Make peace" not in on: return "Make peace first"
 if k in mine: return "Already agreed"
 if k == "Trade pact" and sim.Starfolk.sanctioned(me, name): return "Sanctions stand between you"
 if k not in ["Embassy", "Trade pact"] and "Embassy" not in mine and "Embassy" not in on: return "Needs an embassy"
 if k == "Alliance" and (mine + on).filter(func(t): return t not in ["Embassy", "Alliance", "Make peace"]).size() < 2: return "Agree two other treaties first"
 return ""

static func term_price(sim, g, f, t, losing):
 if t == "Lift sanctions": return 25.0 if not losing else 15.0
 if t == "Maps": return 14.0 if losing else 10.0
 return 0.0

static func peace_price(sim, g, f):
 var since = sim.turn - sim.Starfolk.row(sim, g.folk).war.get(f.id, sim.turn)
 return clampf(60.0 * ((sim.Starfolk.mine(sim, f) + 20.0) / might(sim, g) - 1.0), -140.0, 150.0) + 2.5 * since - 12.0

static func swear(sim, f, g, k):
 var c = sim.Starfolk.contact(sim, f, g.folk)
 if k == "Make peace":
  sim.Starfolk.row(sim, g.folk).war.erase(f.id)
  c.rel = maxf(c.rel, -5)
  sim.log_event(f.id, "Peace with the %s" % g.folk)
  sim.Clans.Gifts.event(sim, f, "peace")
  return
 if k not in c.treaties: c.treaties.append(k)
 c.pending = c.pending.filter(func(m): return m.kind != k)

static func honor(sim, a, b, t):
 if t == "Maps" and a.has("folk"):
  sim.Starfolk.chart(sim, b, {"name": a.folk})
 elif t == "Lift sanctions": sim.Realms.state(a).sanctions.erase(b.folk)

## Carry out what was agreed with somebody of another star. `d` is seen from the one who proposed it.
static func seal(sim, f, g, d):
 var name = g.folk if g.has("folk") else f.folk
 for side in [[f, g, d.give], [g, f, d.take]]:
  for k in side[2].goods:
   var n = side[2].goods[k]
   if side[0].has("folk"): side[0].stock[k] = side[0].stock.get(k, 0) - n
   else: sim.spend(side[0], k, n)
   if side[1].has("folk"): side[1].stock[k] = side[1].stock.get(k, 0) + n
   else: sim.gain(side[1], k, n, sim.capital(side[1].id))
  for t in side[2].terms: honor(sim, side[0], side[1], t)
 var me = f if g.has("folk") else g
 var them = g if g.has("folk") else f
 for k in pacts(sim): if k in d.pacts: swear(sim, me, them, k)
 sim.Starfolk.shift(sim, me, name, 2 + mini(6, int(d.give.goods.size() + d.take.goods.size() + d.pacts.size())))
 sim.log_event(me.id, "A bargain struck with the %s   ·   %s" % [name, sim.Parley.line(sim, d if me == f else sim.Parley.flip(d))])
 sim.tally(me)
 me.acts.deal = me.acts.get("deal", 0) + 1
 return ""
