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
## Colonies have both taxes of their own, so that a homeland can squeeze them or leave them be.
static func colony_rate(f): return clampf(f.get("colony_tax", rate(f)), 0.0, MOST)
static func set_colony_rate(f, v): f.colony_tax = clampf(v, 0.0, MOST)
static func colony_duty(f): return clampf(f.get("colony_duty", duty(f)), 0.0, MOST)
static func set_colony_duty(f, v): f.colony_duty = clampf(v, 0.0, MOST)
## The rate this one city pays.
static func here(sim, c):
 var f = sim.players[c.owner]
 if not open(sim, f): return USUAL
 return colony_rate(f) if sim.Colonies.overseas(c) else rate(f)
## Those who live far from the court ask what they pay for: a tax on a colony moves its loyalty every turn.
static func grudge_at(v): return snappedf((USUAL - v) * 15.0, 0.1)
static func grudge(sim, c): return grudge_at(here(sim, c)) if sim.Colonies.overseas(c) and open(sim, sim.players[c.owner]) else 0.0

static func yields(sim, c):
 var f = sim.players[c.owner]
 return int(c.pop * PURSE * here(sim, c)) if open(sim, f) else 0
static func total(sim, f): return sim.towns(f.id).reduce(func(s, c): return s + yields(sim, c), 0)
static func colonial(sim, f): return sim.Colonies.held(sim, f).reduce(func(s, c): return s + yields(sim, c), 0)
static func mood_at(v): return roundi(6.0 - 60.0 * v)
static func births_at(v): return snappedf((USUAL - v) * (15.0 if v < USUAL else 11.0), 0.1)
static func crime_at(v): return maxi(0, roundi((v - USUAL) * 30.0))
static func mood(sim, c): return maxi(0, mood_at(here(sim, c))) if sim.Creeds.has(sim, sim.players[c.owner], "bell") else mood_at(here(sim, c))
static func births(sim, c): return births_at(here(sim, c))
static func crime(sim, c): return crime_at(here(sim, c))

## The share a people takes of what another people's merchant earns in its cities.
static func toll_rate(sim, host, id, city = null):
 if id == host.id or not open(sim, host): return 0.0
 var share = colony_duty(host) if city and sim.Colonies.overseas(city) else duty(host)
 return minf(share, PACT) if sim.has_accord(host.id, id, "Trade pact") else share
static func toll(sim, host, id, worth, city = null): return roundi(worth * toll_rate(sim, host, id, city))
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

## The same in a few words, for a slider that has only half the room.
## What a point of grudge is worth in loyalty, as in loyalty.gd.
const WEIGHT = 14.0
static func brief(v, colony = false):
 var out = ["%+d happiness" % mood_at(v)] if mood_at(v) else []
 if colony: out.append("%+.0f%% loyalty" % (grudge_at(v) * WEIGHT * (1.3 if grudge_at(v) < 0.0 else 0.65)))
 elif births_at(v): out.append("%s births" % ("more" if births_at(v) > 0 else "fewer"))
 return "   ·   ".join(out) if out else "Nobody minds"
static func duty_brief(v): return "%+d relations a visit" % welcome_at(v) if welcome_at(v) else "No goodwill won or lost"

static func ai(sim, f):
 if not open(sim, f) or (sim.turn + f.id) % 8: return
 var sad = sim.towns(f.id).any(func(c): return c.get("loyalty", 100.0) < 45.0)
 set_rate(f, 0.1 if sad else (0.2 if f.stock.Gold < 20 and f.age > 4 else (0.0 if f.stock.Gold > 400 else 0.12)))
 # A rival leaves its colonies lightly taxed, and lighter still while one of them wavers.
 set_colony_rate(f, 0.0 if sim.Colonies.held(sim, f).any(func(c): return c.get("loyalty", 100.0) < 70.0) else 0.1)
 set_duty(f, 0.2 if f.stock.Gold < 20 and f.age > 4 else 0.1)
