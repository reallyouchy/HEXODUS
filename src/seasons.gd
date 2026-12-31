extends RefCounted
## What wars and realms rest on, and the seasons. Nothing here goes by the age or the calendar: every rule asks what a people knows,
## holds and builds, so that the times of great empires, plagues and crowded factories come about by themselves.

## A war of peoples takes troops worth the name, and those need metal. Whoever holds far more than can be governed has enough to do
## at home.
static func warlike(sim, f): return sim.Scenario.on(sim) or sim.has("Bronze", f) and sim.stretch(f) <= 3
## Two peoples who could both burn the other's cities keep an armed peace. They go on fighting those who cannot answer.
const BOMB = "Nuclear Physics"
static func standoff(sim, f, o): return not sim.Scenario.on(sim) and sim.has(BOMB, f) and sim.has(BOMB, o)

## How many towns a ruler can hold together: two by word of mouth, and more with each thing that carries orders farther, keeps
## count or arms those who carry them.
const RULE = {"Agriculture": 1, "Hierarchy": 1, "Government": 1, "Iron": 2, "Laws": 1, "Engineering": 1, "Paper": 1, "Compass": 1, "Banking": 1, "Printing Press": 1, "Newspapers": 1,
 "Steam Engine": 2, "Telecommunications": 1, "Aviation": 1, "Computers": 1, "Internet": 1, "Neural Web": 2, "Interstellar Propulsion": 2, "Galactic Charter": 2}
static func rule(f):
 var n = 2
 for k in RULE: if k in f.tech: n += RULE[k]
 return n
## Those who read in their own tongue find out what they have in common, and mind foreign rulers more.
static func nation(sim, f): return 1.0 + 0.2 * int(sim.has("Printing Press", f)) + 0.25 * int(sim.has("Newspapers", f))

# ---- the seasons
## What the land gives in spring, summer, autumn and winter against an ordinary turn. By the poles the winter is harder and the
## one harvest greater. Around the equator the year has a wet and a dry half instead, and winter there means the dry season.
const YEAR = {"mild": [0.95, 1.15, 1.35, 0.5], "cold": [0.8, 1.25, 1.45, 0.3], "tropic": [0.95, 1.3, 1.15, 0.55]}
const LEAN_AS = {"mild": "Winter", "cold": "Winter", "tropic": "Dry season"}
static func zone(t): return "tropic" if absf(t.p.y) < 0.4 and t.heat > 0.45 else ("cold" if absf(t.p.y) > 0.74 or t.heat < 0.33 else "mild")
## The share of a lean season that stores, wells and cold rooms make good.
const STORES = {"Pottery": 0.12, "Agriculture": 0.08, "Engineering": 0.08, "Steam Engine": 0.12, "Electricity": 0.15, "Automation": 0.1}
static func larder(sim, f, c = null):
 var n = 0.0
 for k in STORES: if sim.has(k, f): n += STORES[k]
 if c: n += 0.2 * int("Granary" in c.built) + 0.12 * int(zone(sim.world.tiles[c.at]) == "tropic" and sim.Life.fresh(sim, c))
 return minf(n, 0.85)
static func season_share(sim, c):
 var t = sim.world.tiles[c.at]
 var v = YEAR[zone(t)][sim.Almanac.season(sim.turn, t.p.y)]
 return v if v >= 1.0 or c.owner >= sim.players.size() else 1.0 - (1.0 - v) * (1.0 - larder(sim, sim.players[c.owner], c))
## `taken` is what a cold or dry spell of the climate has already cost these fields (see epochs.gd). Winter in a cold spell and the
## dry season in a dry one are the same want twice over, so only the greater of the two is felt.
static func season_food(sim, c, fields, taken = 0):
 if fields <= 0 or t_domed(sim, c): return 0
 var lean = season_share(sim, c) - 1.0
 if lean < 0.0 and taken < 0 and sim.society.harvest == ("dry" if zone(sim.world.tiles[c.at]) == "tropic" else "cold"): return mini(0, roundi((fields - taken) * lean) - taken)
 return roundi(fields * lean)
static func t_domed(sim, c): return sim.world.tiles[c.at].get("domed", false)
static func season_name(sim, c):
 var t = sim.world.tiles[c.at]
 var k = sim.Almanac.season(sim.turn, t.p.y)
 return (LEAN_AS[zone(t)] if k == 3 else sim.Almanac.SEASONS[k]).to_lower().replace("dry", "the dry")
## "Winter   ·   fields give 58% of the usual", for a settlement or for the ground a people calls home.
static func season_words(sim, c):
 var t = sim.world.tiles[c.at]
 var k = sim.Almanac.season(sim.turn, t.p.y)
 return "%s   ·   fields and game give %d%% of the usual food" % [LEAN_AS[zone(t)] if k == 3 else sim.Almanac.SEASONS[k], roundi(season_share(sim, c) * 100.0)]
## Each people hears once when its lean season begins.
static func season_news(sim, f):
 if sim.Almanac.season_turn(sim.turn) != 0 or not sim.capital(f.id): return
 var c = sim.capital(f.id)
 if sim.Almanac.season(sim.turn, sim.world.tiles[c.at].p.y) != 3: return
 sim.log_event(f.id, season_words(sim, c) + " for %d turns" % sim.Almanac.SEASON, c.at)
