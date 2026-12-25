extends RefCounted

## Society and environment: jobs, happiness, migration and crime; pollution, a warming climate,
## melting ice and finite deposits. Loyalty, rebels and free cities live in loyalty.gd.
##
## Happiness comes from health, prosperity, pleasures, faith and peace. People drift toward happier places
## along routes and borders. Idle, crowded places breed crime. Industry pollutes; pollution harms health
## locally and warms the planet. Warming melts ice, dries the land and feeds storms.
## Places people go to be glad.
const DELIGHTS = {"Garden": 3, "Amphitheater": 5, "Theater": 5, "Park": 5, "Bathhouse": 4, "Colosseum": 8, "Ballcourt": 4, "Market": 2, "Broadcast tower": 3, "Museum": 3, "Salon": 3, "Playhouse": 3, "Odeon": 3}
const DIRTY = {"Factory": 3, "Foundry": 3, "Refinery": 4, "Electronics plant": 1, "Spaceport": 2}
const FINITE = ["Copper", "Tin", "Iron", "Coal", "Oil", "Gold", "Silver", "Uranium"]

var warming = 0.0  # degrees of global warming
var emissions = 0.0  # this round's total
var changed = []  # tiles flooded or dried since the globe was last drawn

func jobs(sim, c):
 return c.pop - maxi(0, sim.assign(c).idle - 1)

func unemployed(sim, c):
 return max(0, c.pop - jobs(sim, c))

func prosperity(sim, c):
 var f = sim.players[c.owner]
 var towns = max(1, sim.towns(f.id).size())
 return clampi(int(30.0 * f.stock.Gold / max(1.0, towns * c.pop * 6.0)) + int(10 * f.routes.size()), 0, 100)

func crime(sim, c):
 var f = sim.players[c.owner]
 var v = unemployed(sim, c) * 6 + max(0, c.pop - 6) * 2 + int(30.0 * sim.unrest(f)) - 2 * f.age
 if "Government" in f.tech: v -= 8
 if "Laws" in f.tech: v -= 4
 if "Courthouse" in c.built: v -= 14
 if "Barracks" in c.built: v -= 3
 if c.get("agitated", 0) > sim.turn: v += 12
 v += 15 * int(c.get("uneasy", 0) > sim.turn) + 25 * int(sim.Siege.revolting(sim, c)) - sim.Governors.sum(sim, c, "crime")
 return clampi(v, 0, 100)

## Births and deaths per settlement, shown to the player; growth itself uses the food model.
func vital(sim, c):
 return sim.Life.rates(sim, c, sim.income(c)[0])

## Once per round for every settlement.
func play_round(sim, rng):
 sim.snapshot = true
 emissions = 0.0
 var cities = sim.cities
 for f in sim.players: f.carbon = 0.0
 for c in cities:
  if c.owner >= sim.players.size(): continue
  var f = sim.players[c.owner]
  var dirt = 0.0
  for b in c.built: dirt += DIRTY.get(b, 0)
  for i in sim.territory(c): dirt += sim.Works.INFRA.get(sim.world.tiles[i].improvement, {}).get("dirt", 0)
  dirt += sim.Ledger.dirt(sim, f, c)
  if "Fusion Power" in f.tech: dirt *= 0.4
  if "Carbon Capture" in f.tech: dirt *= 0.5
  if "Recycling center" in c.built: dirt *= 0.5
  if "Ecology" in f.tech: dirt *= 0.75
  if sim.statecraft.active(sim, "Climate pact"): dirt *= 0.6
  dirt *= 1.0 - sim.Governors.sum(sim, c, "clean") / 100.0
  c["pollution"] = clamp(c.get("pollution", 0.0) * 0.9 + dirt, 0.0, 60.0)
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
 migrate(sim, rng)
 sim.Loyalty.play_round(sim, rng)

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
func happiness(sim, c):
 var f = sim.players[c.owner]
 var content = 24 + int(sim.health(c) * 0.42) + int(prosperity(sim, c) * 0.22) + int(f.get("legit", 60.0) * 0.12)
 for b in DELIGHTS: if b in c.built: content += DELIGHTS[b]
 content += sim.Faiths.local(sim, c, "content") + 4 * int(sim.follows(c)) + 4 * int(sim.faithful(c)) + 2 * mini(4, c.works.size())
 content -= unemployed(sim, c) * 4 + int(c.get("pollution", 0.0) * 0.4)
 content -= 15 * int(sim.turmoil(f)) + 6 * int(sim.strained(f))
 content -= int(f.get("weariness", 0.0)) + crime(sim, c) / 2 + 6 * f.war.filter(func(w): return w < sim.players.size()).size() + int(maxi(0, 100 - c.hp) * 0.25)
 content += sim.Governors.sum(sim, c, "happy") + sim.Treasures.sum(sim, c, "happy")
 content -= 20 * int(sim.Siege.besieged(sim, c)) + 25 * int(sim.Siege.revolting(sim, c)) + 8 * int(c.get("uneasy", 0) > sim.turn)
 return clampi(content, 0, 100)

func attraction(sim, c):
 var food = sim.income(c)[0]
 var hazard = maxi(0, c.get("shock_end", 0) - sim.turn)
 var work = clampi(jobs(sim, c) - c.pop, -4, 3)
 return happiness(sim, c) + clampi(food, -4, 4) * 5 + work * 4 - crime(sim, c) / 3 - 10 * hazard - 14 * int(c.get("drought", 0) > 0) - int(c.pop * 0.8)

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

func migrate(sim, rng):
 var ranked = []
 var scores = {}
 for c in sim.cities:
  if c.owner >= sim.players.size(): continue
  c.migration = 0
  scores[c.at] = attraction(sim, c)
  ranked.append(c)
 sim.snapshot = false
 sim.work_cache.clear()
 sim.shifts.clear()
 ranked.sort_custom(func(a, b): return scores[a.at] < scores[b.at] if scores[a.at] != scores[b.at] else a.at < b.at)
 for low in ranked:
  if low.pop <= 1 or low.migration or sim.turn < low.get("move_after", 0): continue
  var f = sim.players[low.owner]
  var best = 20.0
  var target = null
  for high in ranked:
   if high.at == low.at or high.migration or high.owner in f.war: continue
   if high.get("shock_end", 0) > sim.turn: continue
   var d = sim.world.near(low.at, high.at)
   var treaty = sim.has_accord(low.owner, high.owner, "Migration accord")
   var linked = high.owner in f.routes or high.owner in f.allies or treaty
   if high.owner != low.owner and not linked and d > 5.0: continue
   var pull = scores[high.at] - scores[low.at] - d * (0.65 if linked else 1.65)
   pull += 6 * int(treaty) + 4 * int(linked) + 5 * int(high.culture.get(low.owner, 0) > 0)
   pull += 7 * int(f.faith != "" and high.faith.get(low.owner, 0) > 0)
   if pull > best:
    best = pull
    target = high
  if target == null or rng.randf() > clampf((best - 12.0) * 0.012, 0.12, 0.9): continue
  transfer(low, target, "culture")
  transfer(low, target, "faith")
  low.pop -= 1
  target.pop += 1
  low.migration = -1
  target.migration = 1
  low.move_after = sim.turn + 4
  target.move_after = sim.turn + 4
  var reason = "food, work and a better life"
  if low.get("shock_end", 0) > sim.turn: reason = "safety after " + low.get("shock", "disaster")
  elif f.war: reason = "shelter from war"
  elif crime(sim, low) > 30: reason = "safety from crime"
  var msg = "One household moved from %s to %s for %s" % [low.name, target.name, reason]
  sim.log_event(low.owner, msg)
  if low.owner != target.owner:
   sim.log_event(target.owner, msg)
   target.newcomers = low.owner
   target.contact_end = sim.turn + 6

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
