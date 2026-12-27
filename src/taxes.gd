extends RefCounted
## Two taxes, each a share a people sets for itself. The domestic one falls on its own residents and is weighed against
## how content they are, how fast families grow and how well they obey. The foreign one falls on merchants from abroad
## when they trade in its cities, and is weighed against their goodwill and whether they come at all.
const NEED = "Currency"
const USUAL = 0.1
const MOST = 0.5
## Gold a resident would pay at a rate of 100%.
const PURSE = 2.5
## A trade pact holds the foreign tax on that partner to the usual rate.
const PACT = 0.1

static func open(sim, f): return sim.has(NEED, f)
static func rate(f):
 # Saves from before the sliders kept one of four steps.
 if f.has("home_tax"): return clampf(f.home_tax, 0.0, MOST)
 return [0.0, 0.1, 0.2, 0.36][clampi(int(f.get("market_tax", 1)), 0, 3)]
static func set_rate(f, v): f.home_tax = clampf(v, 0.0, MOST)
static func duty(f): return clampf(f.get("duty", USUAL), 0.0, MOST)
static func set_duty(f, v): f.duty = clampf(v, 0.0, MOST)
static func now(sim, f): return rate(f) if open(sim, f) else USUAL

static func yields(sim, c):
 var f = sim.players[c.owner]
 return int(c.pop * PURSE * rate(f)) if open(sim, f) else 0
static func total(sim, f): return sim.towns(f.id).reduce(func(s, c): return s + yields(sim, c), 0)
static func mood_at(v): return roundi(6.0 - 60.0 * v)
static func births_at(v): return snappedf((USUAL - v) * (15.0 if v < USUAL else 11.0), 0.1)
static func crime_at(v): return maxi(0, roundi((v - USUAL) * 30.0))
static func mood(sim, c): return mood_at(now(sim, sim.players[c.owner]))
static func births(sim, f): return births_at(now(sim, f))
static func crime(sim, c): return crime_at(now(sim, sim.players[c.owner]))

## The share a people takes of what another people's merchant earns in its cities.
static func toll_rate(sim, host, id):
 if id == host.id or not open(sim, host): return 0.0
 return minf(duty(host), PACT) if sim.has_accord(host.id, id, "Trade pact") else duty(host)
static func toll(sim, host, id, worth): return roundi(worth * toll_rate(sim, host, id))
## What each visit does to how the two peoples see each other.
static func welcome_at(v): return clampi(roundi(3.4 - 16.0 * v), -4, 3)
static func note(f, n):
 f.duties = f.get("duties", 0) + n
static func close_books(f):
 f.duties_last = f.get("duties", 0)
 f.duties = 0

static func words(v):
 var out = ["%d gold per 10 residents" % roundi(v * PURSE * 10.0) if v else "No gold from residents"]
 if mood_at(v): out.append("%+d happiness" % mood_at(v))
 if births_at(v): out.append("%s births" % ("more" if births_at(v) > 0 else "fewer"))
 if crime_at(v): out.append("%+d crime" % crime_at(v))
 return "   ·   ".join(out)
static func duty_words(v):
 return "%s   ·   %s" % ["Foreign merchants pay nothing" if v == 0.0 else "%d gold of every 100 they earn here" % roundi(v * 100.0), "%+d relations a visit" % welcome_at(v) if welcome_at(v) else "visits win no goodwill"]

static func ai(sim, f):
 if not open(sim, f) or (sim.turn + f.id) % 8: return
 var sad = sim.towns(f.id).any(func(c): return c.get("loyalty", 100.0) < 45.0)
 set_rate(f, 0.1 if sad else (0.2 if f.stock.Gold < 20 and f.age > 4 else (0.0 if f.stock.Gold > 400 else 0.12)))
 set_duty(f, 0.2 if f.stock.Gold < 20 and f.age > 4 else 0.1)
