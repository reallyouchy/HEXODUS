extends RefCounted

## Society and environment: education, jobs, living standards, migration, crime, revolts and
## secession; pollution, a warming climate, melting ice and finite deposits.
##
## Each settlement tracks education (from institutions), jobs (worked land plus staffed
## buildings) and a living standard built from health, housing room, wealth and education.
## People drift toward better living standards along routes and borders. Idle, poor, crowded
## places breed crime. Where legitimacy is low and the people do not share their rulers'
## culture, settlements revolt or secede to the people whose culture they share.
## Industry pollutes; pollution harms health locally and warms the planet. Warming melts ice,
## dries the land and feeds storms. Mines and wells deplete.
const SCHOOLS = {"School": 10, "University": 15, "Library": 10, "Imperial academy": 15, "Basilikoi": 10, "Museum": 5, "Electronics plant": 5}
const EDU_TECH = [["Writing", 8], ["Scholasticism", 20], ["Printing Press", 8], ["Scientific Method", 8], ["Computers", 10], ["Internet", 10], ["Artificial Intelligence", 10]]
const DIRTY = {"Factory": 3, "Foundry": 3, "Refinery": 4, "Electronics plant": 1, "Spaceport": 2}
const FINITE = ["Copper", "Tin", "Iron", "Coal", "Oil", "Gold", "Silver", "Gems", "Uranium"]

var warming = 0.0  # degrees of global warming
var emissions = 0.0  # this round's total

func education(sim, c):
 var f = sim.players[c.owner]
 var v = 5
 for b in c.built: v += SCHOOLS.get(b, 0)
 for k in EDU_TECH:
  if k[0] in f.tech: v += k[1]
 return clampi(v, 0, 100)

func jobs(sim, c):
 return c.pop - maxi(0, sim.assign(c).idle - 1)

func unemployed(sim, c):
 return max(0, c.pop - jobs(sim, c))

func wealth(sim, c):
 var f = sim.players[c.owner]
 var towns = max(1, sim.towns(f.id).size())
 return clampi(int(30.0 * f.stock.Gold / max(1.0, towns * c.pop * 6.0)) + int(10 * f.routes.size()), 0, 100)

## Living standard 0-100 from health, room to live, wealth, education and work.
func living(sim, c):
 var room = clamp((sim.housing(c) - c.pop + 2) * 8, 0, 30)
 var idle = unemployed(sim, c) * 6
 return clampi(int(sim.health(c) * 0.35 + room + wealth(sim, c) * 0.2 + education(sim, c) * 0.25 - idle - c.get("pollution", 0.0) * 0.5), 0, 100)

func crime(sim, c):
 var f = sim.players[c.owner]
 var v = unemployed(sim, c) * 6 + max(0, c.pop - 6) * 2 + int(30.0 * sim.unrest(f)) - education(sim, c) / 5
 if "Government" in f.tech: v -= 8
 if "Courthouse" in c.built: v -= 10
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
 for c in cities:
  if c.owner >= sim.players.size(): continue
  var f = sim.players[c.owner]
  var dirt = 0.0
  for b in c.built: dirt += DIRTY.get(b, 0)
  for i in sim.territory(c): dirt += sim.Works.INFRA.get(sim.world.tiles[i].improvement, {}).get("dirt", 0)
  if "Fusion Power" in f.tech: dirt *= 0.4
  if "Recycling center" in c.built: dirt *= 0.5
  if "Ecology" in f.tech: dirt *= 0.75
  if sim.statecraft.active(sim, "Climate pact"): dirt *= 0.6
  dirt *= 1.0 - sim.Governors.sum(sim, c, "clean") / 100.0
  c["pollution"] = clamp(c.get("pollution", 0.0) * 0.9 + dirt, 0.0, 60.0)
  emissions += dirt
		# Crime skims the treasury.
  var cr = crime(sim, c)
  if cr > 40:
   var loss = int(cr / 20)
   f.stock.Gold = max(0, f.stock.Gold - loss)
   if rng.randf() < 0.04: sim.log_event(f.id, "Crime spreads in %s   ·   %d gold lost" % [c.name, loss])
 warming = clamp(warming + emissions * 0.0004 - 0.004, 0.0, 6.0)
 if warming > 0.5: melt(sim, rng)
 migrate(sim, rng)
 revolts(sim, rng)
 loyalty(sim)

## Loyalty drifts down where another people's culture holds two thirds of a settlement and outshines
## its rulers; at zero the settlement joins that people without a fight. Garrisons and courts slow it.
func loyalty(sim):
 for c in sim.cities.duplicate():
  if c.owner >= sim.players.size(): continue
  var best = -1
  var top = 0
  for id in c.culture:
   if id != c.owner and id < sim.players.size() and c.culture[id] > top:
    top = c.culture[id]
    best = id
  var l=c.get("loyalty",100.)
  if sim.turmoil(sim.players[c.owner]):l=maxf(5.,l-6.)
  if best < 0 or top * 3 < c.pop * 2 or c.pop < 3 or best in sim.players[c.owner].war:
   c["loyalty"] = min(100.0, l + 4.0)
   continue
  var rival = sim.players[best]
  var ruler = sim.players[c.owner]
  var near = sim.towns(best).any(func(x): return sim.world.near(x.at, c.at) < 7)
  var pull=(sim.influence(rival)+rival.tourism*.2)/max(1.,sim.influence(ruler)+ruler.tourism*.2)
  if not near or pull < 1.3:
   c["loyalty"] = min(100.0, l + 2.0)
   continue
  var drop = clamp(pull * 2.0, 2.0, 8.0)
  if "Courthouse" in c.built: drop *= 0.6
  if sim.unit_at(c.at) and sim.unit_at(c.at).owner == c.owner: drop *= 0.7
  c["loyalty"] = l - drop
  if l >= 50.0 and c.loyalty < 50.0: sim.log_event(c.owner, "%s is drawn to %s culture   ·   loyalty falling" % [c.name, sim.CIVS[rival.civ][0]])
  if c.loyalty <= 0.0 and sim.towns(c.owner).size() > 1:
   var old = c.owner
   c.owner = best
   sim.claim_land()
   c.job = ""
   c.locked.clear()
   c["loyalty"] = 60.0
   sim.log_event(old, "%s chose to join %s" % [c.name, sim.label(best)])
   sim.log_event(best, "%s left %s and joined you, drawn by your culture" % [c.name, sim.label(old)])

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
 var content = living(sim, c) + 12 + int(f.get("legit", 60.0) * 0.12)
 content += sim.Faiths.local(sim, c, "content") + 4 * int(sim.follows(c)) + 4 * int(sim.faithful(c)) + 3 * mini(5, sim.Works.luxuries(sim, c))
 content -= 15 * int(sim.turmoil(f)) + 6 * int(sim.strained(f))
 content -= int(f.get("weariness", 0.0)) + crime(sim, c) / 2 + 6 * f.war.filter(func(w): return w < sim.players.size()).size() + int(maxi(0, 100 - c.hp) * 0.25)
 content += sim.Governors.sum(sim, c, "happy") + sim.Treasures.sum(sim, c, "happy")
 content -= 20 * int(sim.Siege.besieged(sim, c)) + 25 * int(sim.Siege.revolting(sim, c)) + 8 * int(c.get("uneasy", 0) > sim.turn)
 return clampi(content, 0, 100)

func attraction(sim, c):
 var food = sim.income(c)[0]
 var room = sim.housing(c) - c.pop
 var hazard = maxi(0, c.get("shock_end", 0) - sim.turn)
 var work = clampi(jobs(sim, c) - c.pop, -4, 3)
 return happiness(sim, c) + clampi(food, -4, 4) * 5 + clampi(room, -8, 4) * 3 + work * 4 - crime(sim, c) / 3 - 10 * hazard - 14 * int(c.get("drought", 0) > 0) - int(c.pop * 0.8)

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
  var reason = "food, work and housing"
  if low.get("shock_end", 0) > sim.turn: reason = "safety after " + low.get("shock", "disaster")
  elif f.war: reason = "shelter from war"
  elif crime(sim, low) > 30: reason = "safety from crime"
  var msg = "One household moved from %s to %s for %s" % [low.name, target.name, reason]
  sim.log_event(low.owner, msg)
  if low.owner != target.owner:
   sim.log_event(target.owner, msg)
   target.newcomers = low.owner
   target.contact_end = sim.turn + 6

## Revolt where rulers are illegitimate and foreign; secede to the people whose culture holds.
func revolts(sim, rng):
 for c in sim.cities.duplicate():
  if c.owner >= sim.players.size(): continue
  var f = sim.players[c.owner]
  var u = sim.unrest(f)
  var own = c.culture.get(c.owner, 0) * 2 >= c.pop
  if u < 0.4 or own or c.pop < 3: continue
  if rng.randf() > 0.06 * u: continue
  var best = -1
  var top = 0
  for id in c.culture:
   if id != c.owner and id < sim.players.size() and c.culture[id] > top:
    top = c.culture[id]
    best = id
  if best >= 0 and top * 2 >= c.pop and sim.towns(c.owner).size() > 1:
   var old = c.owner
   c.owner = best
   sim.claim_land()
   c.job = ""
   c.locked.clear()
   sim.log_event(old, "%s seceded and joined %s" % [c.name, sim.label(best)])
   sim.log_event(best, "%s seceded from %s and joined you" % [c.name, sim.label(old)])
  else:
   c.prod = 0
   c.hp = max(30, c.hp - 25)
   c.pop = max(1, c.pop - 1)
   sim.log_event(c.owner, "Revolt in %s   ·   work stopped" % c.name)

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
