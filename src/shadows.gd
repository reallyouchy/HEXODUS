extends RefCounted
## Spies among the stars. The same agents who work on the ground take these missions too: against empires, free ports,
## corsairs, and the other players' worlds. Whoever is wronged spies back. A caught agent is held until somebody pays,
## and a spy caught at home can be sent back or questioned.
##
## A space mission is kept beside the others in f.ops, as {kind, left, since, target, folk}. target is the player worked
## against, or -1 when folk names one of the powers.
const TECH = ["Interstellar Propulsion", "Galactic Charter"]
const HELD = "Held prisoner"
const HOLD = 20
const WATCH = 30
const WAIT = 5
const LAPSE = 40
## Mission: [against whom, turns, odds, what it does].
const MISSIONS = {
"Read their charts": [["empire", "port", "corsair", "rival"], 3, 0.85, "Shows every star of theirs, and for %d turns how strong their fleet is and what they plan" % WATCH],
"Steal their science": [["empire", "rival"], 5, 0.5, "Half the work of your next discovery"],
"Wreck a ship in dock": [["empire", "rival"], 4, 0.45, "Their strongest ship is crippled, and their yards stand still"],
"Turn a star against them": [["empire", "rival"], 6, 0.35, "One of their outer stars rises and throws them out"],
"Set them on another": [["empire", "corsair"], 5, 0.4, "Empires go to war with a neighbor. Corsairs go after your strongest rival"],
"Win over the docks": [["port"], 4, 0.6, "Two envoys of yours are welcomed, and one of whoever stands first is sent away"],
"Skim the customs": [["port"], 3, 0.6, "30 to 60 gold"],
"Empty their hold": [["corsair"], 4, 0.5, "Half the gold they have taken"],
"Turn a captain": [["corsair"], 5, 0.4, "One of their ships comes over to you, crew and all"]}
const KEYS = ["denounce", "embargo", "return", "question", "free"]

static func has(kind): return MISSIONS.has(kind) or kind == HELD
static func whom(sim, o): return o.folk if o.get("folk", "") else sim.label(o.target)
static func sort(sim, who): return "rival" if who is int else sim.Starfolk.row(sim, who).kind
static func missions(sim, who): return MISSIONS.keys().filter(func(k): return sort(sim, who) in MISSIONS[k][0])
static func trained(f): return TECH.filter(func(t): return t in f.tech).size()

## Other players who are out here too.
static func rivals(sim, f): return sim.players.filter(func(g): return g.id != f.id and g.has("realm") and sim.Projects.spacefaring(g) and sim.towns(g.id).size()).map(func(g): return g.id)

static func watching(sim, f, who): return f.get("realm", {}).get("watched", {}).get(who, -1) >= sim.turn
static func craft(f): return f.get("spycraft", 0)
static func watch(sim, who):
 if who is int: return 0.18 * sim.statecraft.guard(sim.players[who]) + 0.03 * sim.statecraft.agents(sim, sim.players[who])
 var e = sim.Starfolk.row(sim, who)
 return {"empire": 0.02 * maxi(0, sim.Starfolk.age(sim, who) - 11) + 0.02 * e.stars.size(), "port": 0.0, "corsair": 0.05}[e.kind] + (0.1 if e.get("wary", -1) >= sim.turn else 0.0)
static func odds(sim, f, who, kind): return clampf(MISSIONS[kind][2] + 0.03 * craft(f) + 0.04 * trained(f) - watch(sim, who), 0.08, 0.95)

static func check(sim, f, who, kind):
 if sim.statecraft.free_agents(sim, f) <= 0: return "No free agents"
 if sim.statecraft.ops(f).any(func(o): return whose(o, who) and o.kind == kind): return "An agent is already at work on this"
 if who is int: return stopped(sim, f, who, kind)
 var e = sim.Starfolk.row(sim, who)
 if e == null or e.get("fallen", false): return "They are gone"
 if not sim.Starfolk.known(sim, f, who): return "You have not met them"
 match kind:
  "Turn a star against them": return "" if e.stars else "They hold only their home"
  "Wreck a ship in dock", "Turn a captain": return "" if e.fleet else "They have no ships"
  "Empty their hold": return "" if e.loot >= 10 else "Their hold is empty"
  "Set them on another": return "" if aim(sim, f, who) != null else "There is nobody to set them on"
 return ""

static func whose(o, who): return o.target == who if who is int else o.get("folk", "") == who
static func stopped(sim, f, id, kind):
 var g = sim.players[id]
 if not g.has("realm"): return "They have nothing out here"
 match kind:
  "Wreck a ship in dock": return "" if g.realm.fleet else "They have no ships"
  "Turn a star against them": return "" if outer(sim, g) else "They hold no star that could rise"
  "Steal their science": return "" if g.tech.any(func(t): return t not in f.tech) else "They know nothing you do not"
 return ""

static func outer(sim, g): return g.realm.claims.keys().filter(func(k): return not g.realm.raid.has(k) and not sim.Realms.home(sim, k))

## Whom they could be set on: a neighbor for an empire, a player for corsairs. null when there is nobody.
static func aim(sim, f, name):
 var F = sim.Starfolk
 var e = F.row(sim, name)
 if e.kind == "corsair":
  var list = rivals(sim, f)
  list.sort_custom(func(a, b): return int(a in f.war) * 1e6 + sim.might(a) > int(b in f.war) * 1e6 + sim.might(b))
  return list[0] if list else null
 var near = F.all(sim).keys().filter(func(n): return n != name and F.live(sim, n) and F.row(sim, n).scale == e.scale and F.row(sim, n).kind != "port" and e.get("against", "") != n)
 # Those you are fighting come first, then whoever lives nearest.
 var gx = sim.galaxy
 var far = func(n): return gx.systems[gx.find(F.row(sim, n).seat)].pos.distance_to(gx.systems[gx.find(e.seat)].pos) - (1e7 if F.hostile(sim, f, n) else 0.0)
 near = near.filter(func(n): return gx.find(F.row(sim, n).seat) >= 0)
 near.sort_custom(func(a, b): return far.call(a) < far.call(b))
 return near[0] if near else null

static func send(sim, f, who, kind):
 var why = check(sim, f, who, kind)
 if why: return why
 sim.statecraft.ops(f).append({"kind": kind, "left": MISSIONS[kind][1], "since": sim.turn, "target": who if who is int else -1, "folk": "" if who is int else who})
 return ""

## One mission counts down. Returns whether it is over.
static func step(sim, f, o, rng):
 o.left -= 1
 if o.kind == HELD:
  if o.left > 0: return false
  sim.log_event(f.id, "The %s let your agent go" % whom(sim, o))
  return true
 if o.left > 0: return false
 var who = o.folk if o.get("folk", "") else o.target
 # What it was sent to do may no longer be there to be done.
 var why = (stopped(sim, f, who, o.kind) if who is int else ("" if sim.Starfolk.live(sim, who) else "They are gone"))
 if why == "" and who is String and o.kind in ["Turn a star against them", "Wreck a ship in dock", "Turn a captain", "Set them on another"]:
  var e = sim.Starfolk.row(sim, who)
  if o.kind == "Turn a star against them" and not e.stars or o.kind in ["Wreck a ship in dock", "Turn a captain"] and not e.fleet or o.kind == "Set them on another" and aim(sim, f, who) == null: why = "nothing was left to do"
 if why:
  sim.log_event(f.id, "Your agent comes home from %s   ·   %s" % [whom(sim, o), why.to_lower()])
  return true
 if rng.randf() < odds(sim, f, who, o.kind):
  f.spycraft = mini(8, craft(f) + 1)
  succeed(sim, f, who, o.kind, rng)
  return true
 return not caught(sim, f, who, o)

static func succeed(sim, f, who, kind, rng):
 var F = sim.Starfolk
 var name = sim.label(who) if who is int else who
 var g = sim.players[who] if who is int else null
 var e = F.row(sim, who) if g == null else null
 match kind:
  "Read their charts":
   var stars = g.realm.claims.keys() + g.stars.colonies.keys() if g else [e.seat] + e.stars
   for k in stars:
    f.stars.probed[k] = true
    if sim.system.find(k): f.space.probed[k] = true
   var r = sim.Realms.state(f)
   if not r.has("watched"): r.watched = {}
   r.watched[who] = sim.turn + WATCH
   sim.log_event(f.id, "Charts of %s   ·   %d stars and worlds, %s" % [name, stars.size(), report(sim, who)])
  "Steal their science":
   var k = f.get("target", "")
   if not sim.lore.nodes.has(k) or k in f.tech: k = sim.lore.suggest(sim, f)
   if g: k = learn(sim, f, g, k)
   if k == "":
    f.stock.Gold += 40
    sim.log_event(f.id, "Your agent found nothing new among the %s, and sold what they had for 40 gold" % name)
    return
   if not f.has("progress"): f.progress = {}
   f.progress[k] = minf(6.0, f.progress.get(k, 0.0) + 3.0)
   sim.log_event(f.id, "Your agent brought half the work of %s back from %s" % [k, name])
  "Wreck a ship in dock":
   if g:
    var list = g.realm.fleet.duplicate()
    list.sort_custom(func(a, b): return sim.Realms.power(sim, a) > sim.Realms.power(sim, b))
    list[0].unit.hp = maxi(5, list[0].unit.hp - 70)
    sim.log_event(g.id, "Saboteurs crippled %s at %s" % [sim.unit_name(list[0].unit), list[0].at])
   else:
    var list = e.fleet.duplicate()
    list.sort_custom(func(a, b): return F.power(sim, a) > F.power(sim, b))
    list[0].unit.hp = maxi(5, list[0].unit.hp - 70)
    e.wealth = -9.0
   sim.log_event(f.id, "A ship of %s burns in its dock" % name)
  "Turn a star against them":
   if g:
    var k = outer(sim, g)[rng.randi() % outer(sim, g).size()]
    rebel(sim, g, k)
    sim.log_event(f.id, "%s rises against %s" % [k, name])
   else: sim.log_event(f.id, "%s throws out the %s and answers to nobody" % [e.stars.pop_at(rng.randi() % e.stars.size()), name])
  "Set them on another":
   var foe = aim(sim, f, who)
   if e.kind == "corsair":
    e.prey = foe
    sim.log_event(f.id, "The %s set out against %s" % [name, sim.label(foe)])
   else:
    e.against = foe
    if F.row(sim, foe).kind == "empire": F.row(sim, foe).against = name
    sim.log_event(f.id, "The %s and the %s are at war, and neither knows why" % [name, foe])
  "Win over the docks":
   var lord = F.patron(sim, who)
   if lord >= 0 and lord != f.id: e.envoys[lord] -= 1
   e.envoys[f.id] = e.envoys.get(f.id, 0) + 2
   sim.log_event(f.id, "Two more envoys of yours are welcomed at " + name)
   if F.patron(sim, who) == f.id and lord != f.id: sim.log_event(f.id, "You are patron of %s   ·   %s" % [name, F.PORTS[e.trade][1]])
  "Skim the customs":
   var n = rng.randi_range(30, 60)
   f.stock.Gold += n
   sim.log_event(f.id, "%d gold went missing from the customs house of %s" % [n, name])
  "Empty their hold":
   var n = int(e.loot / 2.0)
   e.loot -= n
   f.stock.Gold += n
   sim.log_event(f.id, "Your agent leaves the %s with %d of their gold" % [name, n])
  "Turn a captain":
   var x = e.fleet.pop_back()
   # They come in at the nearest place of yours on that map.
   var spots = [sim.system.bodies[2].name] if e.scale == "planetary" else [sim.galaxy.systems[sim.galaxy.home].name]
   if e.scale != "planetary" and f.stars.colonies: spots = f.stars.colonies.keys()
   x.unit.owner = f.id
   x.erase("folk")
   x.merge({"at": spots[0], "to": "", "path": [], "tank": 3}, true)
   sim.Realms.state(f).fleet.append(x)
   sim.log_event(f.id, "A captain of the %s brings their %s over to you at %s" % [name, sim.unit_name(x.unit), spots[0]])

static func learn(sim, f, g, k):
 if k and k in g.tech: return k
 var ready = g.tech.filter(func(t): return t not in f.tech and sim.lore.nodes.has(t) and sim.lore.nodes[t].needs.all(func(n): return n in f.tech))
 return ready[0] if ready else ""

static func rebel(sim, g, place):
 g.realm.raid[place] = 40.0
 if not g.realm.has("raid_by"): g.realm.raid_by = {}
 g.realm.raid_by[place] = ["Rebels", sim.turn]
 sim.log_event(g.id, "%s rises against you   ·   foreign agents are behind it. Send a fleet" % place)

## Where the fleet stands and what it is for, in a few words.
static func report(sim, who):
 if who is int:
  var fleet = sim.players[who].realm.fleet.filter(func(s): return sim.Armada.warship(sim, s))
  return "%d warships, strength %d" % [fleet.size(), fleet.reduce(func(n, s): return n + sim.Realms.power(sim, s), 0.0)]
 var e = sim.Starfolk.row(sim, who)
 var plan = ""
 if e.has("against"): plan = ", at war with the " + e.against
 elif e.get("prey", -1) >= 0: plan = ", hunting " + sim.label(e.prey)
 elif e.war: plan = ", at war with " + sim.label(e.war.keys()[0])
 return "%d ship%s, strength %d%s" % [e.fleet.size(), "" if e.fleet.size() == 1 else "s", sim.Starfolk.force(sim, who), plan]

## Returns whether the agent is held, and so still counts among yours.
static func caught(sim, f, who, o):
 if who is int:
  sim.statecraft.caught(sim, f, sim.players[who], o)
  return false
 var e = sim.Starfolk.row(sim, who)
 var c = contact(sim, f, who)
 e.wary = sim.turn + 15
 if e.kind == "corsair":
  sim.log_event(f.id, "Your agent among the %s was found out and put out of an airlock" % who)
  return false
 c.rel = maxi(-60, c.rel - (12 if e.kind == "empire" else 8))
 o.kind = HELD
 o.left = HOLD
 sim.log_event(f.id, "Your agent was caught by the %s   ·   relations fell, and they ask %d gold to let them go" % [who, price(sim, f)])
 return true

static func contact(sim, f, name):
 var c = sim.ties.contacts(f)
 if not c.has(name): c[name] = {"met": sim.turn, "rel": 0, "treaties": [], "pending": [], "temper": 0}
 return c[name]
static func price(sim, f): return sim.Money.dear(f, 30)

# ---- what can be said in the open: denounce, close trade, and deal over prisoners

static func since(sim, f, key, name): return sim.turn - f.get("realm", {}).get(key, {}).get(name, -999)
static func mark(sim, f, key, name):
 var r = sim.Realms.state(f)
 if not r.has(key): r[key] = {}
 r[key][name] = sim.turn

static func acts(sim, f, name):
 var e = sim.Starfolk.row(sim, name)
 var out = []
 if e == null or e.get("fallen", false): return out
 var gold = f.stock.get("Gold", 0)
 if sim.statecraft.ops(f).any(func(o): return o.kind == HELD and o.folk == name): out.append(["free", "Free your agent   ·   %d gold" % price(sim, f), "They hold an agent of yours, who is otherwise let go in time", "" if gold >= price(sim, f) else "Needs %d gold" % price(sim, f)])
 if name in f.get("realm", {}).get("captives", []):
  out.append(["return", "Send their spy home", "+12 relations", ""])
  out.append(["question", "Question their spy", "Shows their charts and their plans. -8 relations", ""])
 if e.kind == "corsair" or e.war.has(f.id): return out
 out.append(["denounce", "Denounce", "Tell everyone what they are. A war declared %d turns later costs you nothing with the others" % WAIT, "Denounced %d turns ago" % since(sim, f, "cried", name) if since(sim, f, "cried", name) < 20 else ""])
 if e.kind == "empire":
  var on = f.realm.get("embargo", {}).has(name)
  out.append(["embargo", "Lift the embargo" if on else "Embargo", "Trade with them opens again. +5 relations" if on else "Their trade treaty ends, and they earn half as much for as long as it lasts", ""])
 return out

static func act(sim, f, name, key):
 var c = contact(sim, f, name)
 var r = sim.Realms.state(f)
 for a in acts(sim, f, name): if a[0] == key and a[3]: return a[3]
 match key:
  "free":
   f.stock.Gold -= price(sim, f)
   var ops = sim.statecraft.ops(f)
   ops.erase(ops.filter(func(o): return o.kind == HELD and o.folk == name)[0])
   sim.log_event(f.id, "Your agent is home from the " + name)
  "return":
   r.captives.erase(name)
   c.rel = mini(80, c.rel + 12)
  "question":
   r.captives.erase(name)
   c.rel = maxi(-60, c.rel - 8)
   succeed(sim, f, name, "Read their charts", null)
  "denounce":
   mark(sim, f, "cried", name)
   c.rel = maxi(-60, c.rel - 12)
   for n in sim.ties.contacts(f):
    var o = sim.Starfolk.row(sim, n)
    if o and n != name and o.get("against", "") == name: sim.ties.contacts(f)[n].rel = mini(80, sim.ties.contacts(f)[n].rel + 6)
  "embargo":
   if r.get("embargo", {}).has(name):
    r.embargo.erase(name)
    c.rel = mini(80, c.rel + 5)
   else:
    mark(sim, f, "embargo", name)
    c.treaties.erase("Trade compact")
    c.rel = maxi(-60, c.rel - 10)
 return ""

## War on a power without a word of warning is held against you by the others you have met.
static func fair(sim, f, name): return since(sim, f, "cried", name) >= WAIT and since(sim, f, "cried", name) <= LAPSE
static func judge(sim, f, name):
 if fair(sim, f, name) or sim.Starfolk.row(sim, name).kind == "corsair": return
 var heard = 0
 for n in sim.ties.contacts(f):
  var e = sim.Starfolk.row(sim, n)
  if n == name or e == null or e.kind == "corsair" or e.get("against", "") == name: continue
  sim.ties.contacts(f)[n].rel = maxi(-60, sim.ties.contacts(f)[n].rel - 5)
  heard += 1
 if heard: sim.log_event(f.id, "The others hear that you struck the %s without warning   ·   -5 relations" % name)

static func embargoed(sim, name): return sim.players.any(func(f): return f.get("realm", {}).get("embargo", {}).has(name))

# ---- those who spy on you

## Powers that wish you ill try their luck now and then. Agents on guard at home catch more of them.
static func round_(sim, rng):
 for f in sim.players:
  if not f.has("realm") or not sim.towns(f.id): continue
  for name in f.realm.get("embargo", {}).keys(): if "Trade compact" in sim.ties.contacts(f).get(name, {"treaties": []}).treaties: f.realm.embargo.erase(name)
  for name in sim.Starfolk.all(sim):
   var e = sim.Starfolk.row(sim, name)
   if e.get("fallen", false) or not sim.Starfolk.known(sim, f, name) or e.kind == "port": continue
   if e.kind == "empire" and not sim.Aliens.starfaring(sim, sim.galaxy.polity(name)): continue
   var foul = sim.Starfolk.hostile(sim, f, name) or sim.Starfolk.rel(sim, f, name) <= -20
   if foul and rng.randf() < 0.012: strike(sim, f, name, rng)

static func strike(sim, f, name, rng):
 if rng.randf() < 0.35 + 0.18 * sim.statecraft.guard(f) + 0.03 * sim.statecraft.agents(sim, f):
  var r = sim.Realms.state(f)
  if not r.has("captives"): r.captives = []
  if name not in r.captives and sim.Starfolk.row(sim, name).kind == "empire": r.captives.append(name)
  sim.log_event(f.id, "A spy of the %s was caught in your yards%s" % [name, "   ·   send them home or question them" if name in r.captives else ""])
  return false
 var ships = f.realm.fleet.filter(func(s): return not s.to and s.unit.hp > 40)
 var stars = outer(sim, f)
 match rng.randi() % 4:
  0 when ships:
   var s = ships[rng.randi() % ships.size()]
   s.unit.hp -= 35
   sim.log_event(f.id, "A bomb aboard %s at %s   ·   the %s are suspected" % [sim.unit_name(s.unit), s.at, name])
  1 when stars and sim.statecraft.guard(f) == 0:
   rebel(sim, f, stars[rng.randi() % stars.size()])
  _:
   var n = mini(int(f.stock.get("Gold", 0)), 15 + rng.randi() % 20)
   f.stock.Gold -= n
   sim.log_event(f.id, "%d gold is missing   ·   the trail leads to the %s" % [n, name])
 return true

## How a computer ruler uses a free agent out here. Returns whether one was sent.
static func think(sim, f, rng):
 if not f.has("realm") or not sim.Projects.spacefaring(f): return false
 var F = sim.Starfolk
 var picks = []
 for name in F.all(sim):
  if not F.live(sim, name) or not F.known(sim, f, name): continue
  match F.row(sim, name).kind:
   "port": picks.append([name, "Win over the docks" if F.patron(sim, name) != f.id else "Skim the customs"])
   "corsair": picks.append([name, "Turn a captain"])
   "empire": picks.append([name, ["Wreck a ship in dock", "Turn a star against them", "Set them on another"][rng.randi() % 3] if F.hostile(sim, f, name) else "Steal their science"])
 for id in rivals(sim, f): if id in f.war or f.opinion[id] < -15: picks.append([id, ["Wreck a ship in dock", "Turn a star against them", "Read their charts"][rng.randi() % 3]])
 picks = picks.filter(func(e): return check(sim, f, e[0], e[1]) == "")
 if picks.is_empty(): return false
 var e = picks[rng.randi() % picks.size()]
 return send(sim, f, e[0], e[1]) == ""
