extends RefCounted
## Loyalty: the share of a city's people who stand by their rulers. It is no store that runs dry: culture, faith, happiness,
## health, crime, buildings, garrisons and foreign agents make it what it is at any moment. The share decides where the city
## stands, from loyal to rebellious, and a city moves one step at a time, only after the share has pointed that way for some
## turns. An unrestful city may raise rebels. One that stays rebellious breaks away as a free city, and stays free until some
## people's influence wins it over.
const STAGES = ["Rebellious", "Unrestful", "Unloyal", "Neutral", "Loyal"]
const MARKS = [0.0, 15.0, 30.0, 45.0, 65.0]
const UNREST = 30.0
const REVOLT = 15.0
## How many turns the share must point another way before a city takes a step, and how long a rebellious one can still be won back.
const STEP = 4
const LAST_WORD = 6
## What the reasons add up to, as a share of the people.
const SHARE = 14.0
## A single deed is forgotten little by little.
const FADE = 0.9
const THRESHOLD = 4.0
const BINDS = 0.65
const TURNS = 1.3
## A free city that nobody has won over by then stands on its own for good, as a city state.
const ALONE = 24
const STEADY = {"Palace": 3.0, "Courthouse": 2.0, "Monument": 0.5, "City walls": 0.5, "Barracks": 0.5, "Amphitheater": 0.5, "Broadcast tower": 1.0, "Sacred site": 0.5}

## Everything loyalty rests on: [[what, how much]], strongest first. One is worth SHARE percent.
static func factors(sim, c):
 var f = sim.players[c.owner]
 var pop = maxf(1.0, c.pop)
 var out = []
 # A handful of colonists can change their ways overnight, so in a young colony it counts for half.
 var calm = 0.5 if sim.Colonies.young(c) else 1.0
 var own = c.culture.get(c.owner, 0) / pop
 var rival = 0.0
 for id in c.culture: if id != c.owner: rival = maxf(rival, c.culture[id] / pop)
 out.append(["Shared culture" if 3.0 * own >= 5.0 * rival * sim.Seasons.nation(sim, f) else "Foreign culture", clampf(3.0 * own - 5.0 * rival * sim.Seasons.nation(sim, f), -4.0 * calm, 3.0)])
 if f.faith or not c.faith.is_empty():
  var ours = c.faith.get(c.owner, 0) / pop if f.faith else 0.0
  var theirs = 0.0
  for id in c.faith: if id != c.owner: theirs = maxf(theirs, c.faith[id] / pop)
  out.append(["Shared faith" if 2.0 * ours >= 2.5 * theirs else "Foreign faith", clampf(2.0 * ours - 2.5 * theirs, -2.5 * calm, 2.0)])
 # Nothing weighs more than whether people are content.
 var glad = sim.society.happiness(sim, c)
 out.append(["Happiness" if glad >= 50 else "Unhappiness", clampf((glad - 50) / (14.0 if glad >= 50 else 6.0), -7.0, 3.0)])
 out.append(["Health", clampf((sim.health(c) - 45) / 30.0, -1.5, 1.5)])
 out.append(["Crime", -clampf(sim.society.crime(sim, c) / 18.0, 0.0, 4.0)])
 var steady = 0.0
 for b in STEADY: if b in c.built: steady += STEADY[b]
 if steady > 0.0: out.append(["Public buildings", minf(steady, 5.0)])
 var guard = sim.unit_at(c.at)
 if guard and guard.owner == c.owner and guard.kind not in sim.CIVIL: out.append(["Garrison", 1.0])
 var far = sim.Colonies.drift(sim, c)
 if far: out.append(["Too far from the capital" if far > 2.0 else "Distance from the capital", -far])
 var thin = sim.stretch(f)
 if thin and not sim.is_capital(c): out.append(["More settlements than you can govern", -minf(12.0, sim.STRETCH_LOYALTY * thin) * grip(sim, f, c)])
 if sim.Colonies.young(c): out.append(["Hardship of a new land", -2.6])
 if sim.Colonies.young(c) and sim.Colonies.supplied(sim, c): out.append(["Route home", 3.0])
 var levy = sim.Taxes.grudge(sim, c)
 if levy: out.append(["Colonial tax" if levy < 0.0 else "Lightly taxed", levy])
 var law = sim.rule_bonus(f, "loyal")
 if law: out.append(["Policy", float(law)])
 var chief = sim.Governors.sum(sim, c, "loyal")
 # The more a city has been given, the less one gift more is worth to it.
 if chief: out.append(["Governor, laws and customs", float(chief) if chief <= 2 else 2.0 + (chief - 2) * 0.35])
 if not sim.is_capital(c): out.append(["Wish for a say of its own", -(0.05 * c.pop + 0.01 * f.tech.size() + 0.12 * maxi(0, sim.governed(f) - 5))])
 if sim.Siege.besieged(sim, c): out.append(["Under siege", -3.0])
 if c.get("agitated", 0) > sim.turn: out.append(["Foreign agents", -5.0])
 # A grievance that a scenario gives a city, for as long as those it is held against rule there.
 if c.has("anger") and c.anger[0] == c.owner: out.append([c.anger[2], -float(c.anger[1])])
 if sim.turmoil(f): out.append(["Turmoil", -4.0])
 elif sim.strained(f): out.append(["Strained rule", -1.5])
 if f.get("weariness", 0.0) > 8.0: out.append(["War weariness", -minf(2.0, f.weariness / 25.0)])
 if c.get("taken", -99) + 12 > sim.turn: out.append(["Conquered lately", -2.5])
 if c.get("food", 0) < 0: out.append(["Hunger", -1.5])
 # What binds a city to its rulers is slow to build, and what turns it against them is quick to work.
 for r in out: r[1] *= BINDS if r[1] > 0.0 else TURNS
 out = out.filter(func(r): return absf(r[1]) >= 0.05)
 out.sort_custom(func(a, b): return absf(a[1]) > absf(b[1]))
 return out

## A ruler who holds too much loses the far edge of the realm first: towns near the capital feel little of it.
static func grip(sim, f, c):
 var seat = sim.capital(f.id)
 if not seat: return 1.0
 var p = sim.world.tiles[c.at].p
 var home = sim.world.tiles[seat.at].p
 var d = p.dot(home)
 var nearer = sim.towns(f.id).filter(func(o): return sim.world.tiles[o.at].p.dot(home) > d).size()
 return 1.0 if nearer >= sim.reach_of_rule(f) else 0.3

static func change(sim, c): return clampf(factors(sim, c).reduce(func(s, r): return s + r[1], 0.0), -8.0, 6.0)

static func rank(l):
 var n = 0
 for k in MARKS.size(): if l >= MARKS[k]: n = k
 return n
static func mood(l): return STAGES[rank(l)]
## The share that the reasons alone would give.
static func rests(sum): return clampf(50.0 + SHARE * sum, 0.0, 100.0)
## The share as it is, for a place whose people were never asked before: what the reasons alone would give, with nothing added.
static func plain(sim, c): return rests(change(sim, c))
static func share(sim, c): return float(c.loyalty) if c.has("loyalty") else plain(sim, c)

## A turn for one place. `st` remembers where it stands: {who, rank, wait, since, base, last}. Whatever else moved the share since
## then (a festival, foreign agents, a hard decision) stays as a shock that fades. Returns [the share now, the step taken].
static func weigh(st, who, now, sum, turn):
 var base = rests(sum)
 if st.get("who", -1) != who:
  st.clear()
  st.merge({"who": who, "rank": rank(now), "wait": 0, "since": turn, "shock": now - base, "last": now})
 st.shock = (st.shock + now - st.last) * FADE
 if absf(st.shock) < 0.5: st.shock = 0.0
 var l = clampf(base + st.shock, 0.0, 100.0)
 st.last = l
 var way = signi(rank(l) - st.rank)
 st.wait = 0 if way == 0 else (st.wait + way if signi(st.wait) != -way else way)
 if absi(st.wait) < STEP: return [l, 0]
 st.rank += way
 st.wait = 0
 st.since = turn
 return [l, way]

## Where a city stands, 0 for rebellious to 4 for loyal.
static func standing(c): return c.stand.rank if c.has("stand") and c.stand.who == c.owner else rank(c.get("loyalty", 100.0))
## Where it stands in words, and what comes next.
static func words(st, now, turn):
 var n = st.rank if st.has("rank") else rank(now)
 var way = signi(rank(now) - n)
 if way: return [STAGES[n], "%s to %s in %d turn%s" % ["Rises" if way > 0 else "Falls", STAGES[n + way].to_lower(), STEP - (absi(st.get("wait", 0)) if signi(st.get("wait", 0)) == way else 0), "" if STEP - (absi(st.get("wait", 0)) if signi(st.get("wait", 0)) == way else 0) == 1 else "s"]]
 if n == 0: return [STAGES[n], "Breaks away in %d turns unless it calms" % maxi(1, LAST_WORD - (turn - st.get("since", turn)))]
 return [STAGES[n], "Steady"]
static func outlook(sim, c): return words(c.stand if c.has("stand") and c.stand.who == c.owner else {}, c.get("loyalty", 100.0), sim.turn)

static func rebels(sim, c):
 for q in sim.posts: if q.get("rebel", -1) == c.at and not q.get("fallen", false): return q
 return null

static func play_round(sim, rng):
 for c in sim.cities.duplicate():
  if c.owner >= sim.players.size() or c.get("planetary", false): continue
  if sim.breath.is_valid(): await sim.breathe()
  # A camp or a first village has no one to rebel against, but its people think what they think.
  if (sim.turn < c.get("born", 0) + 10 or c.pop < 2) and not sim.Colonies.young(c):
   c.loyalty = plain(sim, c)
   c.erase("stand")
   continue
  var was = share(sim, c)
  if not c.has("stand"): c.stand = {}
  var got = weigh(c.stand, c.owner, was, change(sim, c), sim.turn)
  c.loyalty = got[0]
  # A colony that turns against home is simply left when its time is up.
  if sim.Colonies.young(c): continue
  var n = c.stand.rank
  if got[1] < 0 and n < 3: sim.log_event(c.owner, "%s is %s now%s" % [c.name, STAGES[n].to_lower(), ["   ·   it breaks away in %d turns unless loyalty rises" % LAST_WORD, "   ·   rebels may rise", ""][n]], c.at)
  elif got[1] > 0: sim.log_event(c.owner, "%s is %s again" % [c.name, STAGES[n].to_lower()], c.at)
  var last = sim.towns(c.owner).size() < 2
  if n <= 1 and c.pop >= 3 and rebels(sim, c) == null and rng.randf() < [0.16, 0.07][n]: rise(sim, c, rng)
  var gang = rebels(sim, c)
  var held = sim.troops(c.owner).any(func(u): return u.at == c.at and sim.UNITS[u.kind][2] > 0 and u.kind not in sim.CIVIL)
  if n == 0 and (sim.turn - c.stand.since >= LAST_WORD or gang and not held and rng.randf() < 0.2) and not last and not sim.is_capital(c): secede(sim, c)
 for q in sim.posts.duplicate():
  if q.type == "Free" and not q.get("fallen", false): free_turn(sim, q)
  elif q.has("rebel") and not q.get("fallen", false): rebel_turn(sim, q, rng)

## A slot in the list of small powers, reused once its last holder is gone.
static func post(sim, row):
 for q in sim.posts:
  if q.get("fallen", false) and q.get("spare", false):
   var id = q.id
   q.clear()
   q.merge(row)
   q.id = id
   for f in sim.players:
    f.opinion[id] = 0
    f.war.erase(id)
   return q
 if sim.players.size() + sim.posts.size() >= sim.players[0].opinion.size():
  for f in sim.players: f.opinion.append(0)
 row.id = sim.players.size() + sim.posts.size()
 sim.posts.append(row)
 return row

static func rise(sim, c, rng):
 var w = sim.world
 var spots = w.tiles[c.at].adj.filter(func(i):
  var t = w.tiles[i]
  return not w.waterway(i) and t.kind not in ["Mountains", "Volcano"] and not t.has("urban") and not t.get("wonder", "") and not w.hallowed(i) and sim.unit_at(i) == null and sim.post_at(i) == null)
 if spots.is_empty(): return
 var at = spots[rng.randi() % spots.size()]
 var f = sim.players[c.owner]
 var q = post(sim, {"at": at, "type": "Warden", "label": "Rebels of " + c.name, "trait": 5, "overlord": -1, "hp": 45 + 6 * mini(8, c.pop), "truce": {}, "hired": -99, "target": -1, "rebel": c.at, "until": sim.turn + 24})
 if q.id not in f.war: f.war.append(q.id)
 f.opinion[q.id] = -60
 f.seen[at] = true
 sim.log_event(c.owner, "Rebels have risen beside %s" % c.name, at)

static func rebel_turn(sim, q, rng):
 var c = sim.city_at(q.rebel)
 if c == null or sim.turn > q.until or standing(c) >= 3:
  if c: sim.log_event(c.owner, "The %s laid down their arms" % q.label.to_lower().replace("rebels", "rebels"))
  end(sim, q)
  return
 if rng.randf() > 0.4: return
 var guards = sim.troops(c.owner).filter(func(u): return sim.UNITS[u.kind][2] > 0 and u.kind not in sim.CIVIL and u.at == c.at)
 if guards:
  c.hp = maxi(15, c.hp - 4)
  q.hp -= 15
  if q.hp <= 0:
   sim.log_event(c.owner, "The garrison of %s put down the rebels" % c.name)
   c.loyalty = minf(100.0, c.loyalty + 12.0)
   end(sim, q)
 else:
  c.hp = maxi(15, c.hp - 14)
  c.prod = int(c.prod * 0.8)
  c.loyalty = maxf(0.0, c.get("loyalty", 100.0) - 3.0)
  sim.log_event(c.owner, "Rebels fought in the streets of %s" % c.name)

static func end(sim, q):
 for f in sim.players:
  f.war.erase(q.id)
  f.allies.erase(q.id)
  f.routes.erase(q.id)
 q.fallen = true
 q.spare = true
 q.hp = 0
 q.at = -1
 q.erase("city")
 q.erase("rebel")

## What lets a people set one of its settlements free, [[the reason, whether it holds]]. One is enough.
static func grounds(sim, c):
 var own = c.culture.get(c.owner, 0)
 var others = 0
 for k in c.culture: if k != c.owner: others += c.culture[k]
 return [["Most of its people follow another culture", others > own],
  ["You annexed it, took it or won it over", c.get("roots", c.get("bound", c.owner)) != c.owner or c.get("taken", -1) > 0],
  ["Its people are unloyal or worse", standing(c) <= 2]]

## Why a settlement cannot be set free now, or "".
static func bars(sim, c):
 if sim.stage(c) < 1 or c.get("planetary", false): return "Only a village, town or city can be set free"
 if sim.is_capital(c): return "The capital cannot be set free"
 if sim.towns(c.owner).size() < 2: return "Your last settlement cannot be set free"
 if sim.Colonies.young(c): return "A young colony cannot stand alone yet"
 if c.has("fell") or c.has("razing"): return "Decide its fate first"
 if sim.Siege.besieged(sim, c): return "Not while it is under siege"
 if not grounds(sim, c).any(func(r): return r[1]): return "One of these is needed"
 return ""

## Its rulers open the gates themselves. The city remembers it kindly, and so does whoever its people look to.
static func set_free(sim, c):
 if c.owner != sim.active or c not in sim.cities: return "Not your settlement"
 var no = bars(sim, c)
 if no: return no
 secede(sim, c, true)
 return ""

## The city shuts its gates to its rulers and governs itself.
static func secede(sim, c, freed = false):
 var old = c.owner
 var f = sim.players[old]
 var gang = rebels(sim, c)
 if gang: end(sim, gang)
 sim.cities.erase(c)
 for g in f.get("governors", []): if g.city == c.at: g.city = -1
 for k in ["puppet", "razing", "fell", "revolt", "colony", "stand"]: c.erase(k)
 for u in sim.units:
  if u.supply == c.at: u.supply = -1
  if u.has("trade") and u.trade.get("from", -1) == c.at: sim.Trade.cancel(sim, u, "the city broke away")
 # Troops caught inside are put out of the gates.
 for u in sim.units:
  if u.at != c.at: continue
  var out = sim.world.tiles[c.at].adj.filter(func(i): return not sim.world.waterway(i) and sim.world.tiles[i].kind not in ["Mountains", "Volcano"] and sim.unit_at(i) == null)
  if out: u.at = out[0]
 c.job = ""
 c.queue = []
 c.erase("paid")
 var q = post(sim, {"at": c.at, "type": "Free", "label": c.name, "trait": 3, "overlord": -1, "hp": maxi(50, c.hp), "truce": {}, "hired": -99, "target": -1, "city": c, "from": old, "since": sim.turn, "pull": {}, "gift": {}, "suitor": -1})
 for other in sim.players: other.opinion[q.id] = (40 if freed else -20) if other.id == old else 0
 sim.claim_land()
 sim.work_cache.clear()
 sim.shifts.clear()
 sim.redraw_borders()
 sim.seat()
 if freed:
  sim.log_event(old, "You set %s free   ·   it is a free city and thinks well of you" % c.name, c.at)
  for other in sim.players:
   if other.id == old: continue
   if c.culture.get(other.id, 0) > c.culture.get(old, 0): sim.remember(other, old, 8.0, "%s set %s free" % [sim.label(old), c.name])
   sim.log_event(other.id, "%s set %s free   ·   win it over with influence" % [sim.label(old), c.name], c.at)
  sim.refresh_vision(f)
  return
 sim.log_event(old, "%s has broken away and is now a free city" % c.name, c.at)
 for other in sim.players: if other.id != old: sim.log_event(other.id, "%s broke away from %s   ·   win it over with influence" % [c.name, sim.label(old)], c.at)
 sim.refresh_vision(f)

## How strongly one people draws a free city.
static func pull(sim, f, q):
 var c = q.city
 var mine = sim.towns(f.id)
 if mine.is_empty() or q.id in f.war: return 0.0
 var near = INF
 for t in mine: near = minf(near, sim.world.near(t.at, q.at))
 var reach = 1.6 if near < 5.0 else (1.0 if near < 9.0 else (0.5 if near < 14.0 else 0.15))
 var v = reach * (0.4 + clampf(sim.influence(f) / (30.0 + 25.0 * f.age), 0.0, 3.0))
 v += 2.5 * c.culture.get(f.id, 0) / maxf(1.0, c.pop)
 if f.faith: v += 1.5 * c.faith.get(f.id, 0) / maxf(1.0, c.pop)
 if q.id in f.routes: v += 0.8
 v += clampf(f.opinion[q.id] / 40.0, -1.0, 1.5) + q.get("gift", {}).get(f.id, 0.0)
 # A people that already holds more than it can govern has little to offer.
 v *= maxf(0.0, 1.0 - 0.3 * sim.stretch(f))
 if q.from == f.id: v *= 0.5 if sim.turn - q.since < 12 else 0.85
 return maxf(0.0, v)

static func free_turn(sim, q):
 var c = q.city
 q.hp = mini(100, q.hp + 3)
 var best = -1
 q.pull = {}
 for f in sim.players:
  if f.has("dormant"): continue
  var v = pull(sim, f, q)
  if v > 0.3: q.pull[f.id] = v
  if v > q.pull.get(best, 0.0): best = f.id
  if q.get("gift", {}).has(f.id): q.gift[f.id] = maxf(0.0, q.gift[f.id] - 0.05)
 if best >= 0 and q.pull[best] > 1.0 and (sim.turn + q.id) % 3 == 0: sim.spread(c, "culture", best, 1)
 if best < 0 or q.pull[best] < THRESHOLD or sim.turn - q.since < 5:
  q.suitor = -1
  q.alone = int(q.get("alone", 0)) + 1
  if q.alone >= roundi(ALONE * sim.breadth()): stand(sim, q)
  return
 q.alone = 0
 # The stronger the influence, the sooner the gates open.
 var wait = clampi(roundi(44.0 / q.pull[best]), 3, 12)
 if q.suitor != best:
  q.suitor = best
  q.joins = sim.turn + wait
  sim.log_event(best, "%s is won over by your influence   ·   joins in %d turns" % [q.label, wait], q.at)
  return
 q.joins = mini(q.joins, sim.turn + wait)
 if sim.turn >= q.joins: join(sim, q, best)

## Nobody's city takes its place among the city states, under its own name, with the walls, people and works it has.
static func stand(sim, q):
 var used = sim.posts.filter(func(x): return x.type == "Envoy" and not x.has("star") and not x.get("fallen", false)).map(func(x): return x.get("trait", 0))
 var open = range(sim.Clans.STATES.size()).filter(func(j): return j not in used)
 if open.is_empty(): return
 var c = q.city
 q.type = "Envoy"
 # Its calling is one that no other city state follows. Which one belongs to the place.
 q.trait = open[absi(hash([sim.world.world_seed, q.at])) % open.size()]
 q.was_free = true
 for k in ["pull", "gift", "suitor", "joins", "alone", "since"]: q.erase(k)
 c.owner = q.id
 c.merge({"people": float(c.pop), "census": c.pop, "desks": {}, "urban": [], "born": sim.turn, "locked": []})
 c.loyalty = 100.0
 c.land = c.get("land", Array(sim.world.patch(c.at, 1)))
 sim.claim_land()
 sim.redraw_borders()
 for f in sim.players: if q.at in f.seen: sim.log_event(f.id, "%s has stood alone long enough   ·   it is a city state now" % q.label, q.at)

static func join(sim, q, id, taken = false):
 var c = q.city
 var f = sim.players[id]
 c.owner = id
 sim.recount()
 c.hp = 60 if taken else 100
 c.loyalty = 50.0 if taken else 75.0
 if taken: c.taken = sim.turn
 c.locked = []
 c.desks = {}
 c.born = mini(c.get("born", 0), sim.turn - 20)
 c.land = c.get("land", [c.at]).filter(func(i): return sim.world.tiles[i].owner in [-1, q.id] or i == c.at)
 for i in sim.world.patch(c.at, 1): if i not in c.land and sim.world.tiles[i].owner < 0: c.land.append(i)
 end(sim, q)
 sim.cities.append(c)
 sim.claim_land()
 sim.work_cache.clear()
 sim.shifts.clear()
 sim.redraw_borders()
 sim.see_town(f, c)
 sim.seat()
 for other in sim.players: sim.log_event(other.id, ("%s took the free city of %s" if taken else "%s has joined %s of its own will") % ([sim.label(id), c.name] if taken else [c.name, sim.label(id)]), c.at)
