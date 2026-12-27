extends RefCounted
## The people behind the agents of statecraft.gd. Each has a name, a trade and a past, and is always somewhere: at home,
## on the road, hidden in a city, in a cell, or dead. Nobody else sees them on the map. A mission is worked in one city, and
## afterwards the agent stays there, unseen, until sent on.
##
## f.agents: [{id, name, look, wins, at (tile of the city, or -1), host (whose it is)}]
## f.ops: [{agent, target, at, kind, way (turns still on the road), left, since}]
## f.cells: [{name, look, from, at, since}]   agents of others in your prisons
## f.fallen_agents: [{name, look, how, turn}]   f.agent_due: [turn a successor is ready]
const HELD = "Held prisoner"
const TRAIN = 12
## look: [calling, past, the mission they do best, sex]
const LOOKS = {
"Odile": ["The singer", "Sang at every table in the capital, and forgot nothing that was said over the wine.", "Gather intelligence", "f"],
"Renko": ["The lamplighter", "Lit the street of the embassies for nineteen years. Knows every face that came out of the wrong door.", "Counter-intelligence", "m"],
"Tamsin": ["The forger", "Cut seals for three courts before one of them noticed. The work was better than their own.", "Steal knowledge", "f"],
"Idris": ["The smuggler", "Ran a harbor at night without lamps, and never lost a cargo or told whose it was.", "Break out", "m"],
"Vesna": ["The apothecary", "Mixed sleeping draughts for the rich. Some of them slept very well.", "Kill the governor", "f"],
"Kofi": ["The courier", "Carried letters between two kings at war, and read each one twice.", "Gather intelligence", "m"],
"Marisol": ["The actress", "Has been a widow, a colonel and a nun, all in one week. The nun was hardest.", "Stage a coup", "f"],
"Bartek": ["The locksmith", "Built the vault of the royal bank, then walked in one night to see if it was any good.", "Rob the treasury", "m"],
"Nurit": ["The pigeon keeper", "Kept birds on a rooftop, and a cipher nobody has broken.", "Steal knowledge", "f"],
"Hale": ["The deserter", "Blew up a bridge for one army and was hanged for it by the other. The rope broke.", "Sabotage", "m"],
"Yun": ["The stargazer", "Was given a telescope to watch the sky. The windows across the square were more interesting.", "Gather intelligence", "f"],
"Zahir": ["The beggar", "Sat on the palace steps for ten years. Nobody lowers their voice for a beggar.", "Incite unrest", "m"]}
const NAMES = {"f": ["Odile", "Tamsin", "Vesna", "Marisol", "Nurit", "Yun", "Ilse", "Safiya", "Bronwen", "Katya", "Leocadia", "Mirembe", "Petra", "Rania", "Sigrun", "Thandi", "Ulla", "Wanda", "Ximena", "Zofia", "Aiko", "Delphine", "Farida", "Greta", "Hana", "Ines"],
"m": ["Renko", "Idris", "Kofi", "Bartek", "Hale", "Zahir", "Anton", "Boaz", "Casimir", "Dragan", "Emeka", "Florin", "Goran", "Haruki", "Ivo", "Jarek", "Kwesi", "Lorcan", "Milos", "Nadir", "Osric", "Pavel", "Quirin", "Rashid", "Stellan", "Tomas"]}
## What each mission comes to in a city state or a camp of this world.
const SMALL = {"Gather intelligence": "Shows their walls, their land and what they think of you", "Sabotage": "Wrecks their walls and their stores", "Incite unrest": "Turns them against their suzerain, or toward you",
"Rob the treasury": "Carries off what gold they keep", "Stage a coup": "Friends of yours take the palace, and look to you as suzerain", "Break out": "Frees an agent of yours who is held there"}
const FEW = {"Sabotage": "Wrecks their stores and weapons", "Gather intelligence": "Shows their camp and its land", "Rob the treasury": "Carries off part of their loot", "Break out": "Frees an agent of yours who is held there"}

static func roster(sim, f):
 if not f.has("agents"): f.agents = []
 var want = sim.statecraft.agents(sim, f)
 while f.agents.size() < want: enlist(sim, f)
 # Missions from before agents had names are given to whoever is free.
 for o in sim.statecraft.ops(f): if not o.has("agent"):
  var idle_ = idle(sim, f, f.agents)
  if idle_.is_empty(): continue
  o.merge({"agent": idle_[0].id, "way": 0, "at": aim(sim, f, o.target, o.kind)})
 return f.agents

static func enlist(sim, f):
 var n = f.get("agent_count", 0)
 f.agent_count = n + 1
 var looks = LOOKS.keys()
 # Every people starts at another point of the list, and nobody serves twice in one lifetime.
 var look = looks[(absi(hash([sim.world.world_seed, f.id, "agent"])) + n * 5) % looks.size()]
 var taken = f.agents.map(func(a): return a.name) + f.get("fallen_agents", []).map(func(a): return a.name)
 var names = NAMES[LOOKS[look][3]]
 var name = names[absi(hash([sim.world.world_seed, f.id, n])) % names.size()]
 for k in names.size(): if name in taken: name = names[(names.find(name) + 1) % names.size()]
 f.agents.append({"id": n, "name": name, "look": look, "wins": 0, "at": -1, "host": f.id})
 if n > 0 or f.id < sim.humans: sim.log_event(f.id, "Agent %s, %s, entered your service" % [name, LOOKS[look][0].to_lower()])

static func one(f, id):
 for a in f.get("agents", []): if a.id == id: return a
 return null
static func task(sim, f, a):
 for o in sim.statecraft.ops(f): if o.get("agent", -1) == a.id: return o
 return null
## Whether an agent of theirs is in this place now, free or in a cell.
static func hidden(f, host, at):
 for a in f.get("agents", []): if a.at == at and a.host == host: return true
 return false
static func idle(sim, f, list): return list.filter(func(a): return task(sim, f, a) == null)
static func key(look, age): return "Ag%s%d" % [look, 0 if age < 10 else (1 if age < 12 else 2)]

# ---------------------------------------------------------------- where they can go
static func small(sim, id): return id >= sim.players.size() and id < sim.statecraft.FAR and not sim.posts[id - sim.players.size()].has("star")
static func post(sim, id): return sim.posts[id - sim.players.size()]

## Everywhere an agent of this people could be sent: [whose, tile or -1, name].
static func places(sim, f):
 var out = sim.towns(f.id).map(func(c): return [f.id, c.at, c.name])
 for g in sim.players:
  if g.id == f.id or not sim.met(f, g): continue
  for c in sim.towns(g.id): if f.seen.has(c.at): out.append([g.id, c.at, c.name])
 for q in sim.posts: if not q.has("star") and not q.get("fallen", false) and sim.Clans.found(sim, f, q): out.append([q.id, q.at, q.label])
 for id in sim.Shadows.marks(sim, f): out.append([id, -1, sim.label(id)])
 return out

static func name_of(sim, target, at):
 if at >= 0:
  var c = sim.city_at(at)
  if c: return c.name
  for q in sim.posts: if q.at == at and not q.has("star"): return q.label
 return sim.label(target)

## The city a mission is best worked in, when nobody says which.
static func aim(sim, f, target, kind):
 if target >= sim.players.size(): return post(sim, target).at if small(sim, target) else -1
 var towns = sim.towns(target).duplicate()
 if towns.is_empty(): return -1
 match kind:
  "Incite unrest": towns.sort_custom(func(a, b): return a.get("loyalty", 100.0) < b.get("loyalty", 100.0))
  "Kill the governor": towns.sort_custom(func(a, b): return int(sim.Governors.of(sim, a) != null) > int(sim.Governors.of(sim, b) != null))
  "Break out":
   for o in sim.statecraft.ops(f): if o.kind == HELD and o.target == target: return o.get("at", -1)
  _: towns.sort_custom(func(a, b): return a.pop > b.pop)
 return towns[0].at

## Turns on the road. Roads, rails and rockets make the world smaller.
static func journey(sim, f, a, target, at):
 if a.at == at and a.host == target: return 0
 if at < 0 or a.at < 0 and a.host != f.id: return 2 if sim.Realms.state(f).get("built", {}).size() else 3
 var from = a.at
 if from < 0 or sim.city_at(from) == null:
  var home = sim.capital(f.id)
  if home == null: return 1
  from = home.at
 if from == at: return 0
 var arc = sim.world.tiles[from].p.normalized().angle_to(sim.world.tiles[at].p.normalized())
 return clampi(ceili(arc / (0.22 if f.age < 6 else (0.4 if f.age < 10 else (1.0 if f.age < 12 else 2.0))) - 0.2), 1, 8)

# ---------------------------------------------------------------- what they can do there
static func kinds(sim, f, target):
 if target == f.id: return ["Counter-intelligence", "Go there"]
 if target < sim.players.size(): return ["Go there", "Gather intelligence", "Steal knowledge", "Rob the treasury", "Sabotage", "Incite unrest", "Kill the governor", "Break out"]
 if small(sim, target): return ["Go there"] + (SMALL if post(sim, target).type == "Envoy" else FEW).keys()
 return ["Gather intelligence", "Steal knowledge", "Sabotage", "Incite unrest", "Break out"]

static func tip(sim, f, target, kind):
 if kind == "Break out": return SMALL[kind]
 if target >= sim.players.size() and kind != "Go there": return (SMALL if post(sim, target).type == "Envoy" else FEW).get(kind, "") if small(sim, target) else sim.Shadows.tip(sim, target, kind)
 return sim.statecraft.MISSIONS[kind].tip

static func check(sim, f, target, at, kind):
 if kind in ["Go there", "Counter-intelligence"]: return ""
 if kind == "Break out": return "" if sim.statecraft.ops(f).any(func(o): return o.kind == HELD and o.target == target and (at < 0 or o.get("at", -1) == at)) else "Nobody of yours is held here"
 if kind == "Rob the treasury" and not sim.has("Currency", f): return "Requires Currency"
 if target < sim.players.size():
  var c = sim.city_at(at)
  if c == null or c.owner != target: return "The city is no longer theirs"
  if kind == "Kill the governor" and sim.Governors.of(sim, c) == null: return "No governor sits here"
  if kind == "Rob the treasury" and sim.players[target].stock.get("Gold", 0) < 10: return "Their coffers are empty"
  return ""
 if small(sim, target):
  var q = post(sim, target)
  if q.get("fallen", false): return "They are gone"
  if kind == "Stage a coup" and q.get("overlord", -1) == f.id: return "You are their suzerain already"
  return ""
 return sim.Shadows.check(sim, f, target, kind)

static func odds(sim, f, target, kind, at = -1, a = null):
 var M = sim.statecraft.MISSIONS
 if kind in ["Go there", "Counter-intelligence"]: return 1.0
 var n = M[kind].odds + 0.15 * float(sim.statecraft.agents(sim, f)) / sim.statecraft.AGENT_TECH.size()
 if a: n += 0.12 * int(LOOKS[a.look][2] == kind) + 0.03 * mini(5, a.wins)
 if small(sim, target): n += 0.08
 elif target >= sim.players.size(): n -= sim.Shadows.watch(sim, target)
 else:
  var g = sim.players[target]
  # A guard in the same city is worth much more than one at the other end of the realm.
  n -= 0.03 * sim.statecraft.agents(sim, g)
  for o in sim.statecraft.ops(g): if o.kind == "Counter-intelligence" and o.get("way", 0) <= 0: n -= 0.3 if at >= 0 and o.get("at", -1) == at else 0.12
 return clampf(n, 0.08, 0.95)

## What becomes of an agent who fails: [slips away, cell, death].
static func danger(sim, f, target):
 var n = [0.35, 0.47, 0.18]
 if target in f.war: n = [0.25, 0.35, 0.4]
 elif target >= sim.players.size() and not small(sim, target) and sim.Starfolk.row(sim, sim.label(target)).kind == "corsair": n = [0.3, 0.35, 0.35]
 return n

static func assign(sim, f, target, kind, at = -1, id = -1):
 var free = idle(sim, f, roster(sim, f))
 if id >= 0: free = free.filter(func(a): return a.id == id)
 if free.is_empty(): return "No free agents"
 if kind == "Counter-intelligence": target = f.id
 elif target == f.id and kind != "Go there": return "Choose another people"
 if at < 0: at = aim(sim, f, target, kind)
 var why = check(sim, f, target, at, kind)
 if why: return why
 if id < 0: free.sort_custom(func(x, y): return odds(sim, f, target, kind, at, x) - 0.02 * journey(sim, f, x, target, at) > odds(sim, f, target, kind, at, y) - 0.02 * journey(sim, f, y, target, at))
 var a = free[0]
 var way = journey(sim, f, a, target, at)
 if kind == "Go there" and way == 0: return "%s is there already" % a.name
 sim.statecraft.ops(f).append({"agent": a.id, "target": target, "at": at, "kind": kind, "way": way, "left": sim.statecraft.MISSIONS[kind].turns, "since": sim.turn})
 return ""

# ---------------------------------------------------------------- turn by turn
static func run(sim, f, rng):
 roster(sim, f)
 var ops = sim.statecraft.ops(f)
 for o in ops.duplicate():
  var a = one(f, o.get("agent", -1))
  if a == null:
   ops.erase(o)
   continue
  if o.kind == HELD:
   captive(sim, f, o, a, rng)
   continue
  # The city may have changed hands, or be gone, since the agent set out.
  if o.at >= 0 and o.target < sim.players.size():
   var c = sim.city_at(o.at)
   if c == null or (c.owner == f.id) != (o.target == f.id):
    ops.erase(o)
    home(a, f)
    sim.log_event(f.id, "Agent %s is home   ·   the city is %s" % [a.name, "gone" if c == null else "in other hands"])
    continue
   o.target = c.owner
  if small(sim, o.target) and post(sim, o.target).get("fallen", false):
   ops.erase(o)
   home(a, f)
   sim.log_event(f.id, "Agent %s is home   ·   nobody is left in %s" % [a.name, post(sim, o.target).label])
   continue
  if o.way > 0:
   o.way -= 1
   if o.way > 0: continue
   a.at = o.at
   a.host = o.target
   if o.kind == "Counter-intelligence": continue
   if o.kind == "Go there":
    ops.erase(o)
    sim.log_event(f.id, "Agent %s is in %s" % [a.name, name_of(sim, a.host, a.at)])
   continue
  if o.kind == "Counter-intelligence": continue
  o.left -= 1
  if o.left > 0: continue
  if rng.randf() < odds(sim, f, o.target, o.kind, o.at, a):
   ops.erase(o)
   a.wins += 1
   done(sim, f, o, a, rng)
  else: fail(sim, f, o, a, rng)
 # Whoever waits unseen in a foreign city sees what goes on there, and is found now and then.
 for a in idle(sim, f, f.agents):
  if a.host == f.id or a.at < 0: continue
  if sim.city_at(a.at) == null and not small(sim, a.host):
   home(a, f)
   continue
  for i in [a.at] + sim.world.tiles[a.at].adj: f.seen[i] = true
  if a.host < sim.players.size() and sim.city_at(a.at).owner == f.id: a.host = f.id
  elif rng.randf() < 0.015 + (0.05 if a.host < sim.players.size() and sim.statecraft.ops(sim.players[a.host]).any(func(o): return o.kind == "Counter-intelligence" and o.get("at", -1) == a.at) else 0.0):
   var o = {"agent": a.id, "target": a.host, "at": a.at, "kind": "Lying low", "way": 0, "left": 0, "since": sim.turn}
   ops.append(o)
   fail(sim, f, o, a, rng)

static func home(a, f):
 a.at = -1
 a.host = f.id

static func done(sim, f, o, a, rng):
 var where = name_of(sim, o.target, o.at)
 if o.kind == "Break out":
  for x in sim.statecraft.ops(f).duplicate(): if x.kind == HELD and x.target == o.target and (o.at < 0 or x.get("at", -1) == o.at):
   var b = one(f, x.agent)
   set_free(sim, f, x)
   sim.log_event(f.id, "Agent %s brought %s out of a cell in %s" % [a.name, b.name, where])
   break
  return
 if small(sim, o.target): return petty(sim, f, o, a, rng)
 if o.target >= sim.players.size(): return sim.Shadows.succeed(sim, f, o.target, o.kind, rng)
 sim.statecraft.succeed(sim, f, sim.players[o.target], o, rng)

## Missions in the city states and camps of this world.
static func petty(sim, f, o, a, rng):
 var q = post(sim, o.target)
 match o.kind:
  "Gather intelligence":
   for i in [q.at] + sim.world.tiles[q.at].adj:
    f.seen[i] = true
    for j in sim.world.tiles[i].adj: f.seen[j] = true
   var lord = q.get("overlord", -1)
   sim.log_event(f.id, "Agents report on %s   ·   defense %d   ·   %s" % [q.label, roundi(sim.Clans.guard(f, q)), "answers to nobody" if lord < 0 else "answers to " + sim.label(lord)])
  "Sabotage":
   q.hp = maxi(15, q.hp - 35)
   sim.log_event(f.id, "Saboteurs struck " + q.label)
  "Rob the treasury":
   var n = rng.randi_range(12, 22) + 3 * f.age
   f.stock.Gold += n
   sim.log_event(f.id, "Agent %s came out of %s with %d gold" % [a.name, q.label, n])
  "Incite unrest":
   var lord = q.get("overlord", -1)
   if lord >= 0 and lord != f.id:
    sim.players[lord].opinion[q.id] -= 25
    if sim.players[lord].opinion[q.id] < 15: sim.Clans.release(sim, q)
    sim.log_event(lord, "Foreign agents stir %s against you" % q.label)
    sim.log_event(f.id, "Agitators turned %s against %s" % [q.label, sim.label(lord)])
   else:
    f.opinion[q.id] += 20
    sim.log_event(f.id, "The streets of %s speak well of you   ·   +20 relations" % q.label)
  "Stage a coup":
   var lord = q.get("overlord", -1)
   if lord >= 0: sim.log_event(lord, "A coup in %s   ·   it no longer answers to you" % q.label)
   f.opinion[q.id] = maxi(f.opinion[q.id], 45)
   sim.Clans.swear(sim, f, q)

## A mission that failed: the agent slips away, sits in a cell, or dies.
static func fail(sim, f, o, a, rng):
 var risk = danger(sim, f, o.target)
 var roll = rng.randf()
 var where = name_of(sim, o.target, o.at)
 var ops = sim.statecraft.ops(f)
 if roll < risk[0]:
  ops.erase(o)
  if o.kind == "Lying low": home(a, f)
  sim.log_event(f.id, "Agent %s failed in %s, but got away unseen" % [a.name, where])
  return
 var dead = roll > 1.0 - risk[2]
 if o.target < sim.players.size(): sim.statecraft.caught(sim, f, sim.players[o.target], o, a, dead)
 elif small(sim, o.target): f.opinion[o.target] -= 12
 elif not dead:
  # Among the stars the captors name their price at once.
  if sim.Shadows.caught(sim, f, o): return
  ops.erase(o)
  home(a, f)
  return
 else: sim.Starfolk.shift(sim, f, sim.label(o.target), -12)
 if dead:
  bury(sim, f, a, "Killed in " + where)
  return
 o.kind = HELD
 o.left = sim.Shadows.HOLD
 a.at = o.at
 a.host = o.target
 if o.target < sim.players.size(): cells(sim.players[o.target]).append({"name": a.name, "look": a.look, "from": f.id, "at": o.at, "since": sim.turn, "id": a.id})
 sim.log_event(f.id, "Agent %s was caught in %s and sits in a cell there   ·   relations fell" % [a.name, where])

static func bury(sim, f, a, how):
 for o in sim.statecraft.ops(f).duplicate(): if o.get("agent", -1) == a.id: uncell(sim, f, o); sim.statecraft.ops(f).erase(o)
 f.agents.erase(a)
 if not f.has("fallen_agents"): f.fallen_agents = []
 f.fallen_agents.push_front({"name": a.name, "look": a.look, "how": how, "turn": sim.turn})
 if not f.has("agent_due"): f.agent_due = []
 f.agent_due.append(sim.turn + TRAIN)
 sim.log_event(f.id, "Agent %s is dead   ·   %s   ·   a successor is ready in %d turns" % [a.name, how.to_lower().left(1) + how.substr(1), TRAIN])

# ---------------------------------------------------------------- prisoners
static func cells(f):
 if not f.has("cells"): f.cells = []
 return f.cells
static func uncell(sim, f, o):
 if o.kind == HELD and o.target < sim.players.size(): for q in cells(sim.players[o.target]).duplicate(): if q.from == f.id and q.id == o.agent: cells(sim.players[o.target]).erase(q)
static func set_free(sim, f, o):
 uncell(sim, f, o)
 sim.statecraft.ops(f).erase(o)
 var a = one(f, o.agent)
 if a: home(a, f)

static func captive(sim, f, o, a, rng):
 o.left -= 1
 # Whoever takes the city opens its cells.
 var c = sim.city_at(o.get("at", -1)) if o.get("at", -1) >= 0 else null
 if c and c.owner == f.id:
  set_free(sim, f, o)
  return sim.log_event(f.id, "Agent %s walked free when %s fell to you" % [a.name, c.name])
 if o.left <= 0:
  set_free(sim, f, o)
  return sim.log_event(f.id, "%s let agent %s go" % [sim.label(o.target), a.name])
 var ruled = o.target < sim.humans
 if not ruled and o.target in f.war and rng.randf() < 0.03: return bury(sim, f, a, "Executed by " + sim.label(o.target))
 # A computer ruler buys its people back when it can.
 if f.id >= sim.humans and f.stock.get("Gold", 0) > 2 * price(sim, f) and rng.randf() < 0.12: ransom(sim, f, o)

static func price(sim, f): return sim.Money.dear(f, 30)
static func ransom_check(sim, f, o):
 if o.target < sim.players.size() and o.target in f.war: return "They will not bargain during a war"
 return "" if f.stock.get("Gold", 0) >= price(sim, f) else "Needs %d gold" % price(sim, f)
static func ransom(sim, f, o):
 var why = ransom_check(sim, f, o)
 if why: return why
 var n = price(sim, f)
 f.stock.Gold -= n
 if o.target < sim.players.size():
  sim.players[o.target].stock.Gold += n
  sim.log_event(o.target, "%s paid %d gold for an agent in your cells" % [sim.label(f.id), n])
 var a = one(f, o.agent)
 set_free(sim, f, o)
 sim.log_event(f.id, "Agent %s is home   ·   %d gold paid to %s" % [a.name, n, sim.label(o.target)])
 return ""

## Someone of theirs in your cells, whom they would trade for yours.
static func swap_for(sim, f, o):
 if o.target >= sim.players.size(): return null
 for q in cells(f): if q.from == o.target: return q
 return null
static func swap(sim, f, o):
 var q = swap_for(sim, f, o)
 if q == null: return "You hold nobody of theirs"
 var a = one(f, o.agent)
 judge(sim, f, q, "")
 set_free(sim, f, o)
 sim.log_event(f.id, "Exchanged   ·   agent %s for agent %s" % [a.name, q.name])
 sim.log_event(q.from, "Exchanged   ·   agent %s for agent %s" % [q.name, a.name])
 return ""

## What to do with a prisoner: Release, Question or Execute.
static func judge(sim, f, q, how):
 var g = sim.players[q.from]
 var a = one(g, q.id)
 var o = task(sim, g, a) if a else null
 match how:
  "Release":
   f.opinion[g.id] += 10
   g.opinion[f.id] += 10
   sim.log_event(g.id, "%s sent agent %s home   ·   +10 relations" % [sim.label(f.id), q.name])
  "Question":
   if q.get("asked", false): return "There is nothing more to learn"
   q.asked = true
   f.opinion[g.id] -= 4
   g.opinion[f.id] -= 4
   for x in sim.statecraft.ops(g): if x.target == f.id and x.kind != HELD: sim.log_event(f.id, "The prisoner talks   ·   another agent of %s %s %s" % [sim.label(g.id), "is on the way to" if x.get("way", 0) > 0 else "is in", name_of(sim, f.id, x.get("at", -1))])
   for c in sim.towns(g.id): for i in [c.at] + sim.world.tiles[c.at].adj: f.seen[i] = true
   sim.log_event(f.id, "The prisoner talks   ·   %s has %d gold and %d agents" % [sim.label(g.id), g.stock.get("Gold", 0), sim.statecraft.agents(sim, g)])
   return ""
  "Execute":
   f.opinion[g.id] -= 18
   g.opinion[f.id] -= 18
   sim.remember(g, f.id, 10.0, "%s executed our agent %s" % [sim.label(f.id), q.name])
   cells(f).erase(q)
   if a: bury(sim, g, a, "Executed by " + sim.label(f.id))
   sim.log_event(f.id, "Agent %s of %s was executed   ·   -18 relations" % [q.name, sim.label(g.id)])
   return ""
 cells(f).erase(q)
 if o: set_free(sim, g, o)
 return ""
