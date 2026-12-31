extends RefCounted

## Society and environment: jobs, happiness, migration and crime; pollution, a warming climate,
## melting ice and finite deposits. Loyalty, rebels and free cities live in loyalty.gd.
##
## Happiness comes from health, pleasures, faith and peace. People drift toward happier places
## along routes and borders. Idle, crowded places breed crime. Industry pollutes; pollution harms health
## locally and warms the planet. Warming melts ice, dries the land and feeds storms.
## Places people go to be glad.
const DELIGHTS = {"Garden": 3, "Amphitheater": 5, "Theater": 5, "Park": 5, "Bathhouse": 4, "Colosseum": 8, "Ballcourt": 4, "Market": 2, "Broadcast tower": 3, "Museum": 3, "Salon": 3, "Playhouse": 3, "Odeon": 3}
const DIRTY = {"Factory": 3, "Foundry": 3, "Refinery": 4, "Electronics plant": 1, "Spaceport": 2}
const FINITE = ["Copper", "Iron", "Coal", "Oil", "Gold", "Silver", "Uranium"]

var warming = 0.0  # degrees of global warming
var emissions = 0.0  # this round's total
var changed = []  # tiles flooded or dried since the globe was last drawn

func jobs(sim, c):
 return c.pop - maxi(0, sim.assign(c).idle - 1)

func unemployed(sim, c):
 return max(0, c.pop - jobs(sim, c))

func crime(sim, c):
 var f = sim.players[c.owner]
 var v = unemployed(sim, c) * 6 + max(0, c.pop - 6) * 2 + int(30.0 * sim.unrest(f)) - 2 * f.age
 if "Government" in f.tech: v -= 8
 if "Laws" in f.tech: v -= 4
 if "Courthouse" in c.built: v -= 14
 if "Barracks" in c.built: v -= 3
 if c.get("agitated", 0) > sim.turn: v += 12
 v += 15 * int(c.get("uneasy", 0) > sim.turn) + 25 * int(sim.Siege.revolting(sim, c)) - sim.Governors.sum(sim, c, "crime") + sim.Taxes.crime(sim, c)
 return clampi(v, 0, 100)

## Births and deaths of a settlement, in percent of its people a turn.
func vital(sim, c):
 return sim.Life.rates(sim, c, sim.income(c)[0])

## A pause for the next picture while the others move. What was worked out for this round is put aside meanwhile, so that nothing
## drawn in between can read it or add to it.
func pause(sim):
 if not sim.breath.is_valid() or Time.get_ticks_msec() - sim.breathed < sim.BITE: return
 var kept = [sim.snapshot, sim.work_cache]
 sim.snapshot = false
 sim.work_cache = {}
 await sim.breathe()
 sim.snapshot = kept[0]
 sim.work_cache = kept[1]

## Once per round for every settlement.
func play_round(sim, rng):
 sim.snapshot = true
 emissions = 0.0
 var cities = sim.cities
 for f in sim.players: f.carbon = 0.0
 for c in cities:
  if c.owner >= sim.players.size(): continue
  if sim.breath.is_valid(): await pause(sim)
  var f = sim.players[c.owner]
  var dirt = 0.0
  for b in c.built: dirt += DIRTY.get(b, 0)
  for i in sim.territory(c): dirt += sim.Works.INFRA.get(sim.world.tiles[i].improvement, {}).get("dirt", 0)
  dirt += sim.Ledger.dirt(sim, f, c)
  if "Fusion Power" in f.tech: dirt *= 0.4
  if "Renewble Energy" in f.tech: dirt *= 0.5
  if "Recycling center" in c.built: dirt *= 0.5
  if "Ecology" in f.tech: dirt *= 0.75
  if sim.statecraft.active(sim, "Climate pact"): dirt *= 0.6
  dirt *= maxf(0.0, 1.0 - sim.Governors.sum(sim, c, "clean") / 100.0)
  # The air under a sky dome is filtered: none of it gathers there, and what hung over the city clears in a few turns. What is
  # made still goes out into the world and warms it.
  if sim.world.tiles[c.at].get("domed", false): c["pollution"] = maxf(0.0, c.get("pollution", 0.0) * 0.6 - 1.0)
  else: c["pollution"] = clamp(c.get("pollution", 0.0) * 0.9 + dirt, 0.0, 60.0)
  emissions += dirt
  f.carbon += dirt
  f.carbon_sum = f.get("carbon_sum", 0.0) + dirt
		# Crime skims the treasury.
  var cr = crime(sim, c)
  if cr > 40:
   var loss = int(cr / 20)
   f.stock.Gold = max(0, f.stock.Gold - loss)
   if rng.randf() < 0.04: sim.log_event(f.id, "Crime spreads in %s   ·   %d gold lost" % [c.name, loss])
 warming = clamp(warming + emissions * 0.00025 - 0.004, 0.0, 6.0)
 if warming > 0.5: melt(sim, rng)
 sim.Climate.play_round(sim)
 if sim.breath.is_valid(): await pause(sim)
 await migrate(sim, rng)
 if sim.breath.is_valid(): await pause(sim)
 await sim.Loyalty.play_round(sim, rng)

## Warming turns the coldest land and sea ice into tundra and open water, a few cells a round.
func melt(sim, rng):
 var w = sim.world
 var line = 0.02 + 0.035 * warming
 for k in int(warming * 2):
  var i = rng.randi() % w.tiles.size()
  var t = w.tiles[i]
  if t.heat < line:
   if t.bio == "Sea ice":
    t.bio = t.kind
    sim.lane_cache.clear()
    sim.lane_trees.clear()
    sim.lane_ground.clear()
    t.heat += 0.03
   elif t.bio == "Ice":
    t.bio = "Tundra"
    t.heat += 0.03

## Compare food security and opportunities once per round, before any family moves.
const FINE = 2  # what each different luxury adds
const BASE = 24
## Governors, laws and gifts please people too, but each one more a little less.
func treats(sim, c):
 var n = sim.Governors.sum(sim, c, "happy")
 return n if n <= 5 else 5 + roundi((n - 5) * 0.4)
## What luxuries add. A few mines and vineyards can please a few towns; among many the same goods are spread thin.
const SHARED = 7.0
func finery(sim, c): return roundi(FINE * mini(10, sim.Trade.fineries(sim, c).size()) * minf(1.0, SHARED / maxf(1.0, sim.towns(c.owner).size())))
## People come to expect more the more they know of, and in every larger town: better goods, games and gardens.
func wants(sim, c): return roundi(0.24 * sim.players[c.owner].tech.size() + 0.9 * maxi(0, c.pop - 3)) if c.owner < sim.players.size() else 0
func happiness(sim, c):
 var f = sim.players[c.owner]
 var content = BASE + int(sim.health(c) * 0.38) - wants(sim, c)
 for b in DELIGHTS: if b in c.built: content += DELIGHTS[b]
 content += finery(sim, c) - 2 * mini(8, sim.stretch(f))
 content += sim.Faiths.local(sim, c, "content") + 4 * int(sim.follows(c)) + 4 * int(sim.faithful(c)) + 2 * mini(4, c.works.size())
 # Goods from other worlds are like nothing at home.
 if f.has("stars"): content += mini(10, sim.Aliens.exotics(sim, f).size())
 content -= unemployed(sim, c) * 4 + int(c.get("pollution", 0.0) * 0.4)
 content -= 15 * int(sim.turmoil(f)) + 6 * int(sim.strained(f))
 content -= int(f.get("weariness", 0.0) * 0.6) + crime(sim, c) / 2 + 6 * f.war.filter(func(w): return w < sim.players.size()).size() + int(maxi(0, 100 - c.hp) * 0.25)
 if c.has("cheer") and c.cheer[1] > sim.turn: content += c.cheer[0]
 content += treats(sim, c) + sim.Taxes.mood(sim, c)
 content -= 20 * int(sim.Siege.besieged(sim, c)) + 25 * int(sim.Siege.revolting(sim, c)) + 8 * int(c.get("uneasy", 0) > sim.turn)
 return clampi(content, 0, 100)

## What draws people to a place and what drives them off, strongest first: [[what, how much]].
func draws(sim, c):
 var f = sim.players[c.owner]
 var out = [["Happy streets" if happiness(sim, c) >= 50 else "Unhappy streets", (happiness(sim, c) - 50) * 0.8]]
 var food = sim.income(c)[0]
 out.append(["Food to spare" if food >= 0 else "Hunger", clampi(food, -5, 4) * (4.0 if food >= 0 else 7.0)])
 var roles = sim.assign(c)
 var places = 0
 for k in c.built: if sim.desk(k) and c.pop > 1: places += sim.places(c, k) - roles.desks.get(k, 0)
 var idle = unemployed(sim, c)
 out.append(["Work to be had" if idle == 0 else "No work", minf(places, 5) * 3.0 if idle == 0 else -7.0 * minf(idle, 5)])
 out.append(["Crime", -crime(sim, c) / 3.0])
 out.append(["Crowding", -minf(26.0, c.pop * 0.6)])
 if c.pop <= 4 and food >= 0: out.append(["Land for the taking", 12.0 - 2.0 * c.pop])
 var mills = sim.Life.FACTORIES.keys().filter(func(k): return k in c.built).size()
 if mills: out.append(["Factory wages", 9.0 * mills])
 if f.age >= 10: out.append(["City lights", minf(16.0, c.built.size() * 1.2)])
 if c.get("shock_end", 0) > sim.turn: out.append(["Fear after the " + str(c.get("shock", "disaster")).to_lower(), -10.0 * (c.shock_end - sim.turn)])
 if c.get("drought", 0) > 0: out.append(["Drought", -14.0])
 if c.get("plague", 0) > sim.turn: out.append(["Plague", -25.0])
 if sim.Siege.besieged(sim, c): out.append(["Siege", -45.0])
 if c.get("taken", -99) + 10 > sim.turn: out.append(["Conquest", -18.0])
 if sim.is_capital(c): out.append(["The capital", 5.0])
 # War, revolt, bad air and rulers nobody trusts empty a town long before it falls.
 var foes = f.war.filter(func(w): return w < sim.players.size() and sim.towns(w).size() > 0).size()
 if foes: out.append(["War", -minf(12.0, 4.0 * foes)])
 if beset(sim, c) and not sim.Siege.besieged(sim, c): out.append(["Enemies at the gates", -20.0])
 out.append(["Foul air", -0.3 * c.get("pollution", 0.0)])
 var trust = c.get("loyalty", 100.0)
 if trust < 50.0 and not sim.Colonies.young(c): out.append(["No trust in the rulers", (trust - 50.0) * 0.4])
 if sim.Siege.revolting(sim, c): out.append(["Revolt", -25.0])
 if sim.Loyalty.rebels(sim, c): out.append(["Rebels nearby", -12.0])
 if sim.turmoil(f): out.append(["Turmoil", -10.0])
 if sim.Colonies.young(c): out.append(["A new land", 22.0])
 elif sim.Colonies.overseas(c) and c.pop < 8: out.append(["Room in the colonies", 9.0])
 out.append(["Government and laws", float(sim.Governors.sum(sim, c, "draw"))])
 out = out.filter(func(r): return absf(r[1]) >= 0.5)
 out.sort_custom(func(x, y): return absf(x[1]) > absf(y[1]))
 return out

## Whether soldiers of an enemy, or rebels in arms, stand within three tiles.
func beset(sim, c):
 var f = sim.players[c.owner]
 if f.war.is_empty(): return false
 return sim.units.any(func(u): return u.owner in f.war and u.kind not in sim.CIVIL and sim.world.near(u.at, c.at) < 3.2)

## Whether people here run for their lives. They cross any border that is not shut, within a journey of FLIGHT tiles.
const FLIGHT = 14.0
func fleeing(sim, c): return beset(sim, c) or sim.Siege.besieged(sim, c) or sim.Siege.revolting(sim, c) or c.get("shock_end", 0) > sim.turn or c.get("plague", 0) > sim.turn or c.get("loyalty", 100.0) < 25.0

func attraction(sim, c): return draws(sim, c).reduce(func(s, r): return s + r[1], 0.0)

func transfer(low, high, aspect):
 var key = -1
 var largest = 0
 for id in low[aspect]:
  if low[aspect][id] > largest:
   key = id
   largest = low[aspect][id]
 if key >= 0: low[aspect][key] -= 1
 elif aspect == "culture": key = low.owner
 if key >= 0: high[aspect][key] = high[aspect].get(key, 0) + 1

## The pairs of settlements that merchants walk between this turn, by land or sea, so that others can walk along.
func ways(sim):
 var out = {}
 for u in sim.units:
  if not u.has("trade") or u.trade.held: continue
  out[Vector2i(u.trade.from, u.trade.to)] = true
  out[Vector2i(u.trade.to, u.trade.from)] = true
 return out

## How freely people pass from one place to another: within a country, under an accord, along trade, or over a near border.
## Laws at either end can throw the gates open or shut them, and hard rulers let few go.
const HOLD_BACK = {"Fascism": 0.4, "Communism": 0.5, "Autocracy": 0.7}
func openness(sim, low, high, d, linked = false, flight = false):
 if high.owner == low.owner: return 1.5 if linked else 1.0
 var f = sim.players[low.owner]
 var host = sim.players[high.owner]
 if high.owner in f.war: return 0.0
 if f.policies.any(func(k): return k in sim.SHUT_GATES) or host.policies.any(func(k): return k in sim.SHUT_GATES): return 0.0
 var free = 0.3 if d <= 7.0 else 0.0
 if flight and d <= FLIGHT: free = 0.5
 if sim.has_accord(low.owner, high.owner, "Open borders"): free = maxf(free, 0.45)
 if high.owner in f.routes or high.owner in f.allies: free = maxf(free, 0.6)
 if linked: free = maxf(free, 0.85)
 if sim.has_accord(low.owner, high.owner, "Migration accord"): free = maxf(free, 1.0)
 if host.policies.any(func(k): return k in sim.OPEN_GATES): free *= 2.0
 return free * (1.0 if flight else HOLD_BACK.get(f.gov, 1.0))

## Weighed against the gain of a move: every tile of the way, which roads, rails and wings make shorter with each age.
const WAY = [2.4, 2.2, 1.9, 1.7, 1.5, 1.3, 1.25, 1.2, 1.1, 1.0, 0.6, 0.35, 0.3, 0.25, 0.25]
const STAY = 8.0  # what it takes before anybody packs
const FLOW = 0.0007
const TURN_BACK = 0.03
const HASTE = 0.1  # how much more freely people move with every age

## Every round people lean towards the places that would suit them better. The larger the gap and the town, the more of
## them go, until the gap closes. What is less than a household adds up from turn to turn. Whoever arrives has left somewhere
## else: moving never adds anybody to the world, and nobody leaves a place with one resident.
func migrate(sim, _rng):
 var ranked = []
 var scores = {}
 for c in sim.cities:
  if c.owner >= sim.players.size() or c.get("planetary", false): continue
  if sim.breath.is_valid(): await pause(sim)
  c.migration = 0
  c.flow = 0.0
  scores[c.at] = attraction(sim, c)
  ranked.append(c)
 sim.snapshot = false
 sim.work_cache.clear()
 sim.shifts.clear()
 var roads = ways(sim)
 ranked.sort_custom(func(a, b): return scores[a.at] < scores[b.at] if scores[a.at] != scores[b.at] else a.at < b.at)
 var by = {}
 for c in ranked: by[c.at] = c
 for c in ranked:
  if not sim.Colonies.young(c): continue
  var home = sim.Colonies.homeland(sim, c)
  if home == null: continue
  var n = minf(sim.Colonies.ARRIVALS, sim.Life.folk(home) + home.flow - 1.0)
  if n <= 0.0: continue
  if not home.has("drift"): home.drift = {}
  home.drift[c.at] = home.drift.get(c.at, 0.0) + n
  leave(sim, home, c, n, "Ships to the colony")
 for low in ranked:
  var drift = low.get("drift", {})
  for k in drift.keys(): if not by.has(k): drift.erase(k)
  if low.pop <= 1:
   low.drift = drift
   continue
  if sim.breath.is_valid(): await pause(sim)
  var f = sim.players[low.owner]
  var flight = fleeing(sim, low)
  var goals = []
  for high in ranked:
   # A colony is where people of its homeland mean to go: they set out sooner, and count fewer of the miles.
   var bound = high.owner == low.owner and sim.Colonies.overseas(high) and high.pop < 8
   var stay = STAY * (0.5 if bound else 1.0)
   if high == low or scores[high.at] - scores[low.at] <= stay: continue
   var d = sim.world.near(low.at, high.at)
   var linked = roads.has(Vector2i(low.at, high.at))
   var free = openness(sim, low, high, d, linked, flight)
   if free <= 0.0: continue
   var gain = scores[high.at] - scores[low.at] - d * WAY[clampi(f.age, 0, WAY.size() - 1)] * (0.4 if linked else 1.0) * (0.5 if bound else 1.0) - stay
   # Kin and temples make a strange town less strange.
   if high.owner != low.owner: gain += 5 * int(high.culture.get(low.owner, 0) > 0) + 6 * int(f.faith != "" and high.faith.get(low.owner, 0) > 0)
   if gain > 0.0: goals.append([gain * free, high])
  goals.sort_custom(func(a, b): return a[0] > b[0])
  var room = minf(maxf(0.3, low.pop * 0.045), sim.Life.folk(low) + low.flow - 1.0)
  for e in goals.slice(0, 3):
   var n = minf(room, maxf(0.05, low.pop * FLOW * (1.0 + HASTE * f.age) * e[0]))
   room -= n
   # A few always turn back or never leave. The others are gone at once; their culture and faith follow by the household.
   n -= TURN_BACK
   if n > 0.0:
    drift[e[1].at] = drift.get(e[1].at, 0.0) + n
    leave(sim, low, e[1], n, reason_to_move(sim, low, e[1]))
   if room <= 0.0: break
  low.drift = drift
  for k in drift.keys():
   var n = mini(int(drift[k]), low.pop - 1)
   if n <= 0: continue
   drift[k] -= n
   move(sim, low, by[k], n)
 for c in ranked: if absf(c.flow) > 0.0001: sim.Life.count(c, sim.Life.folk(c) + c.flow)

## So many leave one place for another. Both keep the number in their books for ten turns.
func leave(sim, low, high, n, why):
 low.flow -= n
 high.flow += n
 for m in [[low, high.at, -n], [high, low.at, n]]:
  m[0].moves = m[0].get("moves", []).filter(func(x): return x[2] > sim.turn - 10) + [[m[1], m[2], sim.turn, why]]

## One resident from the largest city abroad comes to live here. Returns whether anybody did.
func beckon(sim, c):
 var from = null
 for x in sim.cities: if x.owner != c.owner and x.owner < sim.players.size() and x.pop > 1 and not x.get("planetary", false) and (from == null or x.pop > from.pop): from = x
 if from == null: return false
 from.pop -= 1
 c.pop += 1
 move(sim, from, c, 1)
 for m in [[from, c.at, -1.0], [c, from.at, 1.0]]:
  m[0].moves = m[0].get("moves", []).filter(func(x): return x[2] > sim.turn - 10) + [[m[1], m[2], sim.turn, "A new life"]]
 return true

## One resident of a camp that is no more comes to live here and brings their culture and faith along.
func arrive(sim, from, c, whole = true):
 if whole:
  from.pop -= 1
  c.pop += 1
 for k in ["culture", "faith"]: transfer(from, c, k)
 c.migration = c.get("migration", 0) + 1
 if from.owner != c.owner:
  c.newcomers = from.owner
  c.contact_end = sim.turn + 6

## What weighs most with those who go from one place to another: the worst of the old home or the best of the new.
var pulls = {}
func reason_to_move(sim, low, target):
 if pulls.get("turn", -1) != sim.turn: pulls = {"turn": sim.turn}
 for c in [low, target]: if not pulls.has(c.at): pulls[c.at] = draws(sim, c)
 var why = pulls[low.at].filter(func(r): return r[1] < 0.0)
 var lure = pulls[target.at].filter(func(r): return r[1] > 0.0)
 var worst = why[0] if why else ["", 0.0]
 var best = lure[0] if lure else ["", 0.0]
 return worst[0] if -worst[1] > best[1] else best[0]

## Whole households take their culture and faith along.
func move(sim, low, target, n):
 for j in n:
  transfer(low, target, "culture")
  transfer(low, target, "faith")
 low.migration = low.get("migration", 0) - n
 target.migration = target.get("migration", 0) + n
 var reason = reason_to_move(sim, low, target)
 # Only what stands out is news: people from abroad, a crowd, or the first in a while.
 var msg = "%d household%s moved from %s to %s   ·   %s" % [n, "" if n == 1 else "s", low.name, target.name, reason.to_lower()]
 if n >= 4 or low.owner != target.owner or low.get("told", -99) < sim.turn - 12:
  low.told = sim.turn
  sim.log_event(low.owner, msg)
  if low.owner != target.owner: sim.log_event(target.owner, msg)
 if low.owner != target.owner:
  target.newcomers = low.owner
  target.contact_end = sim.turn + 6

## Who came and went over the last ten turns: [[city, net thousands, why]], the largest first.
func traffic(sim, c):
 var sums = {}
 for m in c.get("moves", []):
  if m[2] <= sim.turn - 10: continue
  if not sums.has(m[0]): sums[m[0]] = [0.0, m[3]]
  sums[m[0]][0] += m[1]
  sums[m[0]][1] = m[3]
 var out = []
 for at in sums:
  var o = sim.city_at(at)
  if o and absf(sums[at][0]) >= 0.05: out.append([o, sums[at][0], sums[at][1]])
 out.sort_custom(func(a, b): return absf(a[1]) > absf(b[1]))
 return out

## Deposits run out as they are worked.
func deplete(sim, t):
 if t.res not in FINITE: return
 if not t.has("reserve"): t.reserve = 120 + int(abs(hash(t.p)) % 140)
 t.reserve -= 1
 if t.reserve <= 0:
  var owner = t.owner
  var gone = t.res
  t.res = ""
  t.erase("reserve")
  if owner >= 0 and owner < sim.players.size(): sim.log_event(owner, "The %s deposit is exhausted" % gone.to_lower())
