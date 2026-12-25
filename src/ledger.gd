extends RefCounted
## The world coin. Once Cryptocurrency is known, one people may start a coin that belongs to no country. There is only
## ever one. Everyone with the Internet can use it: merchants pay no exchange, savings are bought and sold at one price
## for the whole world, and machines can mine it at a cost in carbon. Its price climbs with use and never sits still.
const NEED = "Cryptocurrency"
const JOIN = "Internet"
const NAMES = ["Hexcoin", "Unicoin", "Orbit", "Commons", "Meridian", "Aether"]

static func coin(sim): return sim.options.get("crypto", {})
static func live(sim): return not coin(sim).is_empty()
static func member(sim, f): return live(sim) and sim.has(JOIN, f)
static func members(sim): return sim.players.filter(func(f): return member(sim, f) and sim.towns(f.id))
static func ready(sim, f): return not live(sim) and sim.has(NEED, f)
static func held(f): return int(f.get("coins", 0))
static func price(sim): return maxi(1, roundi(coin(sim).get("price", 0.0)))

static func launch(sim, f, name):
 if live(sim): return "The world already has its coin"
 if not sim.has(NEED, f): return "Discover " + NEED
 name = name.strip_edges().left(14)
 if not name: return "Name it first"
 sim.options.crypto = {"name": name, "founder": f.id, "since": sim.turn, "price": 10.0, "past": [10.0]}
 f.coins = held(f) + 20
 for o in sim.players: sim.log_event(o.id, "%s has launched %s, a coin for the whole world" % [sim.label(f.id), name])
 return ""

## Buy with a positive number, sell with a negative one. Large orders move the price.
static func trade(sim, f, n):
 if not member(sim, f): return "Discover %s to use it" % JOIN
 var cost = price(sim) * absi(n)
 if n > 0 and f.stock.Gold < cost: return "Needs %d gold" % cost
 if n < 0 and held(f) < -n: return "You hold %d" % held(f)
 f.stock.Gold += cost * (-1 if n > 0 else 1)
 f.coins = held(f) + n
 coin(sim).price = clampf(coin(sim).price * (1.0 + 0.002 * n), 2.0, 400.0)
 return ""

static func rigs(sim, f): return sim.towns(f.id).filter(func(c): return c.pop >= 6).size()
static func mining(sim, f): return f.get("mining", false) and member(sim, f)
## Smoke from the plants that feed the machines, for one city.
static func dirt(sim, f, c): return 3.0 if mining(sim, f) and c.pop >= 6 else 0.0
## What the founder earns from every payment made in it.
static func fees(sim, f):
 if not live(sim) or coin(sim).founder != f.id: return 0
 var n = 0
 for o in members(sim): if o.id != f.id: n += sim.towns(o.id).size()
 return int(n / 2.0)

## Once for each people, each turn.
static func turn(sim, f):
 var bot = f.id >= sim.humans
 if bot and ready(sim, f) and (sim.turn + f.id) % 4 == 0: launch(sim, f, NAMES[(f.civ + sim.world.world_seed) % NAMES.size()])
 if not member(sim, f): return
 if bot:
  f.mining = sim.society.warming < 1.0
  if (sim.turn + f.id) % 5 == 0:
   if held(f) >= 5 and price(sim) > 60: trade(sim, f, -5)
   elif f.stock.Gold > 300 and price(sim) < 40: trade(sim, f, 5)
 if mining(sim, f): f.coins = held(f) + maxi(1, int(rigs(sim, f) / 2.0))
 f.stock.Gold += fees(sim, f)

## Once a round: use lifts the price, and the crowd throws it about.
static func round_(sim, rng):
 if not live(sim): return
 var c = coin(sim)
 var goal = 8.0 + 60.0 * members(sim).size() / maxf(1.0, sim.players.size()) + 0.25 * (sim.turn - c.since)
 c.price = lerpf(c.price, goal, 0.08) * (1.0 + rng.randf_range(-0.1, 0.1))
 var crash = rng.randf() < 0.025
 var rush = not crash and rng.randf() < 0.025
 if crash or rush:
  c.price *= 0.55 if crash else 1.6
  for f in members(sim): sim.log_event(f.id, "%s %s   ·   now %d gold" % [c.name, "has crashed" if crash else "is soaring", maxi(1, roundi(c.price))])
 c.price = snappedf(clampf(c.price, 2.0, 400.0), 0.01)
 c.past.append(c.price)
 if c.past.size() > 40: c.past.pop_front()
