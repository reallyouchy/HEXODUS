extends RefCounted
## What the agents of statecraft.gd do once there are peoples among the stars. The missions, the odds and the agents are
## the same everywhere; this file says what each mission comes to against an empire, a free port or a corsair clan, and
## against the ships and stars of another player. Whoever is wronged out there spies back.
const TECH = ["Interstellar Propulsion", "Galactic Charter"]
const HELD = "Held prisoner"
const HOLD = 20
const WATCH = 30

static func trained(f): return TECH.filter(func(t): return t in f.tech).size()
static func far(sim, id): return id >= sim.players.size()
static func who(sim, id): return sim.Starfolk.called(sim, id)
static func price(sim, f): return sim.Money.dear(f, 30)
static func watching(sim, f, id): return f.get("realm", {}).get("watched", {}).get(id, -1) >= sim.turn

## Everyone among the powers of space an agent could be sent to.
static func marks(sim, f):
 var F = sim.Starfolk
 return F.all(sim).keys().filter(func(n): return F.live(sim, n) and F.known(sim, f, n)).map(func(n): return F.id_of(sim, n)) if f.has("realm") else []

## How well they watch their own house, in the terms of statecraft.run.
static func watch(sim, id):
 var e = sim.Starfolk.row(sim, who(sim, id))
 return {"empire": 0.02 * maxi(0, sim.Starfolk.age(sim, who(sim, id)) - 11) + 0.02 * e.stars.size(), "port": 0.0, "corsair": 0.05}[e.kind] + (0.1 if e.get("wary", -1) >= sim.turn else 0.0)

static func check(sim, f, id, kind):
 var e = sim.Starfolk.row(sim, who(sim, id))
 if e == null or e.get("fallen", false): return "They are gone"
 if not sim.Starfolk.known(sim, f, who(sim, id)): return "You have not met them"
 match kind:
  "Steal knowledge": return "" if e.kind == "empire" and sim.Starfolk.age(sim, who(sim, id)) >= f.age - 1 else "They know nothing you do not"
  "Sabotage": return "" if e.kind != "empire" or e.fleet else "They have no ships to wreck"
  "Incite unrest": return "Nobody rules them" if e.kind == "port" and sim.posts[id - sim.players.size()].get("overlord", -1) in [-1, f.id] else ("" if e.kind != "corsair" or e.fleet else "They have no ships")
 return ""

## What a mission would do to them, in one line.
static func tip(sim, id, kind):
 var e = sim.Starfolk.row(sim, who(sim, id))
 match kind:
  "Gather intelligence": return "Shows every star of theirs, and for %d turns their fleet and their plans" % WATCH
  "Steal knowledge": return "The discovery behind the technology you are researching, or half its work if you have made that"
  "Sabotage": return {"empire": "Cripples their strongest ship and stops their yards", "port": "Empties the customs house, and its guns fall silent", "corsair": "Carries off half the gold in their hold"}[e.kind]
  "Incite unrest": return {"empire": "One of their outer stars throws them out, or a neighbor is set against them", "port": "Turns the city against its suzerain", "corsair": "A captain brings a ship over to you"}[e.kind]
 return ""

static func succeed(sim, f, id, kind, rng):
 var F = sim.Starfolk
 var name = who(sim, id)
 var e = F.row(sim, name)
 var why = check(sim, f, id, kind)
 if why: return sim.log_event(f.id, "Your agent comes home from %s   ·   %s" % [name, why.to_lower()])
 match kind:
  "Gather intelligence": survey(sim, f, id)
  "Steal knowledge":
   var k = f.get("target", "")
   if not sim.lore.nodes.has(k) or k in f.tech: k = sim.lore.suggest(sim, f)
   if k == "": return sim.log_event(f.id, "Agents found nothing new in " + name)
   # What they bring first is the discovery behind it. Whoever has made that gets half the work itself.
   if sim.Sparks.make(sim, f, k, "theft", sim.Sparks.VIA.theft % name): return
   if not f.has("progress"): f.progress = {}
   f.progress[k] = minf(6.0, f.progress.get(k, 0.0) + 3.0)
   sim.log_event(f.id, "Agents brought back the secrets of %s from %s" % [k, name])
  "Sabotage":
   if e.kind == "empire":
    var list = e.fleet.duplicate()
    list.sort_custom(func(a, b): return F.power(sim, a) > F.power(sim, b))
    list[0].unit.hp = maxi(5, list[0].unit.hp - 70)
    e.wealth = -9.0
    sim.log_event(f.id, "Saboteurs struck a %s of the %s in its dock" % [list[0].unit.kind.to_lower(), name])
   else:
    var n = int(e.loot / 2.0) if e.kind == "corsair" else rng.randi_range(25, 45)
    if e.kind == "corsair": e.loot -= n
    else: e.hp = maxf(20.0, e.hp - 30.0)
    f.stock.Gold += n
    sim.log_event(f.id, "Saboteurs struck %s, and came away with %d gold" % [name, n])
  "Incite unrest":
   if e.kind == "corsair": defect(sim, f, name)
   elif e.kind == "port":
    var q = F.post(sim, name)
    var lord = sim.players[q.overlord]
    lord.opinion[id] -= 20
    if lord.opinion[id] < 15: sim.Clans.release(sim, q)
    sim.log_event(f.id, "Agitators turned %s against %s" % [name, sim.label(lord.id)])
    sim.log_event(lord.id, "Foreign agents stir %s against you" % name)
   elif e.stars: sim.log_event(f.id, "%s throws out the %s and answers to nobody" % [e.stars.pop_at(rng.randi() % e.stars.size()), name])
   else:
    var foe = neighbor(sim, f, name)
    if foe == "": return sim.log_event(f.id, "Agitators stirred unrest in " + name)
    e.against = foe
    if F.row(sim, foe).kind == "empire": F.row(sim, foe).against = name
    sim.log_event(f.id, "The %s and the %s are at war, and neither knows why" % [name, foe])

static func neighbor(sim, f, name):
 var F = sim.Starfolk
 var gx = sim.galaxy
 var home = gx.systems[gx.find(F.row(sim, name).seat)].pos
 var near = F.all(sim).keys().filter(func(n): return n != name and F.live(sim, n) and F.row(sim, n).kind != "port" and gx.find(F.row(sim, n).seat) >= 0)
 var far_ = func(n): return gx.systems[gx.find(F.row(sim, n).seat)].pos.distance_to(home) - (1e7 if F.hostile(sim, f, n) else 0.0)
 near.sort_custom(func(a, b): return far_.call(a) < far_.call(b))
 return near[0] if near else ""

static func defect(sim, f, name):
 var x = sim.Starfolk.row(sim, name).fleet.pop_back()
 x.unit.owner = f.id
 x.erase("folk")
 x.merge({"at": sim.Starfolk.berth(sim, f, x.scale), "to": "", "path": [], "tank": 3}, true)
 sim.Realms.state(f).fleet.append(x)
 sim.log_event(f.id, "A captain of the %s brings a %s over to you at %s" % [name, sim.unit_name(x.unit).to_lower(), x.at])

## Every star of theirs, and for a while whatever they do.
static func survey(sim, f, id):
 var stars = []
 if far(sim, id):
  var e = sim.Starfolk.row(sim, who(sim, id))
  stars = [e.seat] + e.stars
 else: stars = sim.players[id].realm.claims.keys() + sim.players[id].stars.colonies.keys()
 for k in stars:
  f.stars.probed[k] = true
  if sim.system.find(k): f.space.probed[k] = true
 var r = sim.Realms.state(f)
 if not r.has("watched"): r.watched = {}
 r.watched[id] = sim.turn + WATCH
 sim.log_event(f.id, "Agents report on %s   ·   %s" % [sim.label(id), report(sim, id)])

static func report(sim, id):
 if not far(sim, id):
  var fleet = sim.players[id].realm.fleet.filter(func(s): return sim.Armada.warship(sim, s))
  return "%d warships in space, strength %d" % [fleet.size(), sim.Starfolk.mine(sim, sim.players[id])]
 var e = sim.Starfolk.row(sim, who(sim, id))
 var plan = ""
 if e.has("against"): plan = "   ·   at war with the " + e.against
 elif e.get("prey", -1) >= 0: plan = "   ·   hunting " + sim.label(e.prey)
 return "%d star%s   ·   %d ship%s, strength %d%s" % [e.stars.size() + 1, "s" if e.stars else "", e.fleet.size(), "" if e.fleet.size() == 1 else "s", sim.Starfolk.force(sim, who(sim, id)), plan]

## The part of a mission against another player that reaches their ships and stars.
static func beyond(sim, f, t, kind, rng):
 if not t.has("realm"): return false
 match kind:
  "Gather intelligence": survey(sim, f, t.id)
  "Sabotage":
   var list = t.realm.fleet.filter(func(s): return sim.Armada.warship(sim, s) and not s.to)
   if list.is_empty() or rng.randf() < 0.5: return false
   list.sort_custom(func(a, b): return sim.Realms.power(sim, a) > sim.Realms.power(sim, b))
   list[0].unit.hp = maxi(5, list[0].unit.hp - 70)
   sim.log_event(f.id, "Saboteurs struck a ship of %s at %s" % [sim.label(t.id), list[0].at])
   sim.log_event(t.id, "Saboteurs crippled %s at %s" % [sim.unit_name(list[0].unit), list[0].at])
   return true
  "Incite unrest":
   var list = outer(sim, t)
   if list.is_empty() or rng.randf() < 0.5: return false
   var k = list[rng.randi() % list.size()]
   rebel(sim, t, k)
   sim.log_event(f.id, "%s rises against %s" % [k, sim.label(t.id)])
   return true
 return false

static func outer(sim, g): return g.realm.claims.keys().filter(func(k): return not g.realm.raid.has(k) and not sim.Realms.home(sim, k))
static func rebel(sim, g, place):
 g.realm.raid[place] = 40.0
 if not g.realm.has("raid_by"): g.realm.raid_by = {}
 g.realm.raid_by[place] = ["Rebels", sim.turn]
 sim.log_event(g.id, "Foreign agents stir %s against you   ·   rebels hold it. Send a fleet" % place)

## Returns whether the agent is held, and so still counts among yours.
static func caught(sim, f, o):
 var name = who(sim, o.target)
 var e = sim.Starfolk.row(sim, name)
 var a = sim.Agents.one(f, o.agent)
 if e == null or e.get("fallen", false): return false
 e.wary = sim.turn + 15
 sim.Starfolk.shift(sim, f, name, -12)
 o.kind = HELD
 o.left = HOLD
 a.host = o.target
 a.at = -1
 sim.log_event(f.id, "Agent %s was caught by the %s   ·   relations fell, and they ask %d gold to let your agent go" % [a.name, name, price(sim, f)])
 return true
static func ransom(sim, f, name):
 for o in sim.statecraft.ops(f).duplicate(): if o.kind == HELD and o.target == sim.Starfolk.id_of(sim, name): sim.Agents.ransom(sim, f, o)

## Powers that wish you ill try their luck now and then. Counter-intelligence at home catches more of them.
static func round_(sim, rng):
 for f in sim.players:
  if not f.has("realm") or not sim.towns(f.id): continue
  for name in sim.Starfolk.all(sim):
   var e = sim.Starfolk.row(sim, name)
   if e.get("fallen", false) or e.kind == "port" or not sim.Starfolk.known(sim, f, name): continue
   if e.kind == "empire" and not sim.Aliens.starfaring(sim, sim.galaxy.polity(name)): continue
   if (sim.Starfolk.hostile(sim, f, name) or sim.Starfolk.rel(sim, f, name) <= -20) and rng.randf() < 0.012: strike(sim, f, name, rng)

static func strike(sim, f, name, rng):
 if rng.randf() < 0.35 + 0.18 * sim.statecraft.guard(f) + 0.03 * sim.statecraft.agents(sim, f):
  var r = sim.Realms.state(f)
  if not r.has("captives"): r.captives = []
  if name not in r.captives and sim.Starfolk.row(sim, name).kind == "empire": r.captives.append(name)
  sim.log_event(f.id, "Caught an agent of the %s%s" % [name, "   ·   speak to them about it" if name in r.captives else ""])
  return false
 var ships = f.realm.fleet.filter(func(s): return not s.to and s.unit.hp > 40)
 var stars = outer(sim, f)
 match rng.randi() % 4:
  0 when ships:
   var s = ships[rng.randi() % ships.size()]
   s.unit.hp -= 35
   sim.log_event(f.id, "Saboteurs struck %s at %s   ·   the %s are suspected" % [sim.unit_name(s.unit), s.at, name])
  1 when stars and sim.statecraft.guard(f) == 0:
   rebel(sim, f, stars[rng.randi() % stars.size()])
  _:
   var n = mini(int(f.stock.get("Gold", 0)), 15 + rng.randi() % 20)
   f.stock.Gold -= n
   sim.log_event(f.id, "%d gold is missing   ·   the trail leads to the %s" % [n, name])
 return true

## Whom a computer ruler would send an agent to out here: [id, mission], or [].
static func think(sim, f, rng):
 var F = sim.Starfolk
 var picks = []
 for id in marks(sim, f):
  var name = who(sim, id)
  match F.row(sim, name).kind:
   "empire": picks.append([id, ["Sabotage", "Incite unrest"][rng.randi() % 2] if F.hostile(sim, f, name) else "Steal knowledge"])
   _: picks.append([id, ["Sabotage", "Incite unrest"][rng.randi() % 2]])
 picks = picks.filter(func(e): return check(sim, f, e[0], e[1]) == "")
 return picks[rng.randi() % picks.size()] if picks else []
