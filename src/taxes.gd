extends RefCounted
## Taxes on trade. A market tax falls on a people's own merchants when they come home; customs fall on foreign merchants
## when they unload in its cities, at a rate for each people. Both bring gold. High ones cost goodwill, content and trade.
const NEED = "Currency"
## Market tax: [name, share of a trip's profit the treasury gets against the usual, happiness in cities with routes, crime, words].
const MARKET = [
 ["No tax", 0.6, 5, 0, "Merchants keep what they earn. Their cities are happier and draw people"],
 ["Light, 10%", 1.0, 0, 0, "The usual share, and nobody complains"],
 ["Firm, 20%", 1.3, -4, 2, "More for the treasury. Trading cities grumble"],
 ["Heavy, 35%", 1.6, -9, 7, "The most a merchant will bear. Cities are unhappy and smugglers thrive"]]
## Customs: [name, share of a foreign merchant's profit, relations with each visit, words].
const CUSTOMS = [
 ["Free", 0.0, 3, "Their merchants pay nothing, come more readily and think well of you"],
 ["10%", 0.1, 2, "The usual rate among neighbours"],
 ["20%", 0.2, 0, "A visit no longer brings goodwill, and some merchants turn elsewhere"],
 ["35%", 0.35, -2, "Every visit costs you goodwill, and most merchants stay away"]]

static func open(sim, f): return sim.has(NEED, f)
static func market(f): return clampi(int(f.get("market_tax", 1)), 0, MARKET.size() - 1)

## The rate f asks of the merchants of another people. A trade pact holds it at a tenth at most.
static func customs(sim, f, id):
 if not open(sim, f): return 0
 var k = clampi(int(f.get("customs", {}).get(id, 1)), 0, CUSTOMS.size() - 1)
 return mini(k, 1) if sim.has_accord(f.id, id, "Trade pact") else k

static func set_market(f, k): f.market_tax = k

static func set_customs(sim, f, id, k):
 var was = customs(sim, f, id)
 if not f.has("customs"): f.customs = {}
 f.customs[id] = k
 var now = customs(sim, f, id)
 if now == was or id >= sim.players.size(): return
 var them = sim.players[id]
 them.opinion[f.id] += 4 * (was - now)
 if sim.p == f: sim.log_event(id, "%s %s the customs on your merchants   ·   %s" % [sim.label(f.id), "lowered" if now < was else "raised", CUSTOMS[now][0].to_lower()])

## What the treasury of f keeps of a trip worth `gold` to a people's city.
static func kept(sim, f, id, gold):
 if not open(sim, f): return gold
 var toll = CUSTOMS[customs(sim, sim.players[id], f.id)][1] if id != f.id and id < sim.players.size() else 0.0
 return maxi(1, roundi(gold * (1.0 - toll) * MARKET[market(f)][1]))
## What the other side takes at its gates.
static func toll(sim, f, id, gold): return roundi(gold * CUSTOMS[customs(sim, sim.players[id], f.id)][1]) if id != f.id and id < sim.players.size() else 0
static func welcome(sim, host, id): return CUSTOMS[customs(sim, host, id)][2]

## Coins taken this turn, for the books: "market" is what the tax adds or leaves with the merchants, "customs" the duty.
static func note(f, k, n):
 if not f.has("tax_book"): f.tax_book = []
 f.tax_book.append([k, n, 0])
static func close(f):
 for e in f.get("tax_book", []): e[2] += 1
 f.tax_book = f.get("tax_book", []).filter(func(e): return e[2] < 20)
static func taken(f, k): return f.get("tax_book", []).reduce(func(s, e): return s + (e[1] if e[0] == k else 0), 0)

static func mood(sim, c):
 var f = sim.players[c.owner]
 if not open(sim, f) or market(f) == 1: return 0
 return MARKET[market(f)][2] if sim.units.any(func(u): return u.has("trade") and u.owner == c.owner and c.at in [u.trade.from, u.trade.to]) else 0
static func smuggling(sim, c): return MARKET[market(sim.players[c.owner])][3] if mood(sim, c) < 0 else 0

## Rulers set their rates by how they feel about a people, and answer a high duty with one of their own.
static func ai(sim, f):
 if not open(sim, f) or (sim.turn + f.id) % 8: return
 set_market(f, 2 if f.stock.Gold < 20 and f.age > 4 else (0 if f.stock.Gold > 400 else 1))
 for g in sim.players:
  if g == f or g.has("dormant"): continue
  var likes = f.opinion[g.id]
  var k = 0 if likes > 35 else (1 if likes > -12 else (2 if likes > -40 else 3))
  if open(sim, g): k = maxi(k, customs(sim, g, f.id) if customs(sim, g, f.id) > 1 else k)
  if k != customs(sim, f, g.id): set_customs(sim, f, g.id, k)
