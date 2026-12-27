extends RefCounted
## The tax a people pays at home: so much gold from every resident, weighed against how content they are, how fast
## families grow and how well they obey. Foreign merchants pay nothing here.
const NEED = "Currency"
## [name, gold from each resident, happiness, births per 1,000, crime]
const RATES = [
 ["None", 0.0, 6, 1.5, 0],
 ["Light", 0.25, 0, 0.0, 0],
 ["Firm", 0.5, -6, -1.0, 3],
 ["Heavy", 0.9, -14, -3.0, 8]]

static func open(sim, f): return sim.has(NEED, f)
static func rate(f): return clampi(int(f.get("market_tax", 1)), 0, RATES.size() - 1)
static func set_rate(f, k): f.market_tax = clampi(k, 0, RATES.size() - 1)
static func row(sim, f): return RATES[rate(f) if open(sim, f) else 1]

static func yields(sim, c):
 var f = sim.players[c.owner]
 return int(c.pop * RATES[rate(f)][1]) if open(sim, f) else 0
static func total(sim, f): return sim.towns(f.id).reduce(func(s, c): return s + yields(sim, c), 0)
static func mood(sim, c): return row(sim, sim.players[c.owner])[2]
static func births(sim, f): return row(sim, f)[3]
static func crime(sim, c): return row(sim, sim.players[c.owner])[4]

static func words(k):
 var r = RATES[k]
 var out = ["%d gold from every 10 residents" % roundi(r[1] * 10.0) if r[1] else "No gold from residents"]
 if r[2]: out.append("%+d happiness" % r[2])
 if r[3]: out.append("%s births" % ("more" if r[3] > 0 else "fewer"))
 if r[4]: out.append("%+d crime" % r[4])
 return "   ·   ".join(out)

static func ai(sim, f):
 if not open(sim, f) or (sim.turn + f.id) % 8: return
 var sad = sim.towns(f.id).any(func(c): return c.get("loyalty", 100.0) < 45.0)
 set_rate(f, 1 if sad else (2 if f.stock.Gold < 20 and f.age > 4 else (0 if f.stock.Gold > 400 else 1)))
