extends RefCounted

## Statecraft between peoples: espionage, religious schisms and the World Congress.
##
## Espionage: agents come with literacy and communications. Each agent works one mission
## against one people for a few turns; success depends on the agent's era and the target's
## counter-intelligence. A caught agent costs relations and leaves a grievance.
## Schisms: a faith carried into another people's cities can break away there and become
## that people's own reformed church when relations sour. A people may also reform its own
## faith, trading legitimacy for a new tenet.
## World Congress: once someone has Printing, the peoples meet every ten turns and vote on a
## resolution. Votes follow relations, interests and temperament; passed resolutions stay in
## force and change the world economy, culture, science and war.
const MISSIONS = {
"Gather intelligence": {"turns": 3, "odds": 0.85, "tip": "Reveal their settlements and see their stores and knowledge"},
"Steal knowledge": {"turns": 5, "odds": 0.5, "tip": "Take half the work of a discovery they know and you do not"},
"Sabotage": {"turns": 4, "odds": 0.45, "tip": "Wreck production in their largest settlement"},
"Incite unrest": {"turns": 5, "odds": 0.4, "tip": "Cost their government legitimacy"},
"Counter-intelligence": {"turns": 0, "odds": 1.0, "tip": "Guard your own people: enemy agents fail more often"}}
const AGENT_TECH = ["Writing", "Printing Press", "Telecommunications", "Television", "Computers"]
const RESOLUTIONS = {
"Trade standards": {"tip": "Every trade route earns 2 more gold", "tier": 0},
"Heritage accord":{"tip":"+20% influence in every settlement","tier":0},
"Freedom of faith": {"tip": "Missionaries spread faith 50% further", "tier": 0},
"Scholars' exchange": {"tip": "Discoveries spread between peoples twice as fast", "tier": 1},
"Arms limitation": {"tip": "Military units cost twice the gold to keep supplied", "tier": 1},
"Embargo": {"tip": "All peoples close their routes with the most powerful people", "tier": 1},
"World's fair": {"tip": "Every people gains 3 tourism each turn", "tier": 2},
"Collective security": {"tip": "An unprovoked declaration of war costs legitimacy and angers every member", "tier": 2},
"Climate pact": {"tip": "Pollution falls by 40% and disasters are rarer", "tier": 2},
"Planetary defense": {"tip": "Disasters strike 30% less often", "tier": 3},
"Orbital commons": {"tip": "Every spacefaring people gains a component each turn", "tier": 3},
"Colonial rights": {"tip": "Chartered and unchartered colonies alike stay loyal", "tier": 4},
"Galactic commons": {"tip": "Warp-capable peoples gain two components each turn", "tier": 5},
"Cosmic heritage":{"tip":"+30% influence in every settlement","tier":6}}
const TIERS = [["Regional council", "Writing"], ["International congress", "Printing Press"], ["World council", "Telecommunications"], ["Planetary organization", "Rocketry"], ["Interplanetary council", "Reusable Heavy-Lift Spacecraft"], ["Stellar organization", "Interstellar Propulsion"], ["Galactic organization", "Galactic Charter"], ["Intergalactic institution", "Black Hole Singularity"]]

func agents(sim, f):
 var n = 0
 for t in AGENT_TECH:
  if t in f.tech: n += 1
 return n

func ops(f):
 if not f.has("ops"): f.ops = []
 return f.ops

func free_agents(sim, f):
 return agents(sim, f) - ops(f).size()

func assign(sim, f, target, kind):
 if free_agents(sim, f) <= 0: return "No free agents"
 if target == f.id and kind != "Counter-intelligence": return "Choose another people"
 ops(f).append({"target": target, "kind": kind, "left": MISSIONS[kind].turns, "since": sim.turn})
 return ""

func recall(f, i):
 if i >= 0 and i < ops(f).size(): ops(f).remove_at(i)

func guard(f):
 return ops(f).filter(func(o): return o.kind == "Counter-intelligence").size()

## Run a people's missions at the end of their turn.
func run(sim, f, rng):
 var done = []
 for o in ops(f):
  if o.kind == "Counter-intelligence": continue
  o.left -= 1
  if o.left > 0: continue
  done.append(o)
  var t = sim.players[o.target]
  var era = float(agents(sim, f)) / AGENT_TECH.size()
  var odds = MISSIONS[o.kind].odds + 0.15 * era - 0.18 * guard(t) - 0.06 * agents(sim, t) / 2.0
  if rng.randf() < clamp(odds, 0.08, 0.95): succeed(sim, f, t, o)
  else: caught(sim, f, t, o)
 for o in done: ops(f).erase(o)

func succeed(sim, f, t, o):
 var name = sim.label(t.id)
 match o.kind:
  "Gather intelligence":
   for c in sim.towns(t.id):
    for i in [c.at] + sim.world.tiles[c.at].adj: f.seen[i] = true
   f["intel"] = f.get("intel", {})
   f.intel[t.id] = sim.turn
   sim.log_event(f.id, "Agents report on %s   ·   %d gold, %d discoveries, %d settlements" % [name, t.stock.Gold, t.tech.size(), sim.towns(t.id).size()])
  "Steal knowledge":
   var known = t.tech.filter(func(k): return k not in f.tech and sim.lore.nodes.has(k))
   if known.is_empty():
    sim.log_event(f.id, "Agents found nothing new in " + name)
    return
   known.sort_custom(func(a, b): return sim.lore.nodes[a].age < sim.lore.nodes[b].age)
   var k = known[0]
   if not f.has("progress"): f.progress = {}
   f.progress[k] = f.progress.get(k, 0.0) + sim.lore.work(k) * 0.5
   sim.log_event(f.id, "Agents brought back the secrets of %s from %s" % [k, name])
  "Sabotage":
   var towns = sim.towns(t.id)
   if towns.is_empty(): return
   towns.sort_custom(func(a, b): return a.pop > b.pop)
   var c = towns[0]
   c.prod = 0
   c.hp = max(20, c.hp - 20)
   sim.log_event(f.id, "Saboteurs struck " + c.name)
   sim.log_event(t.id, "Saboteurs wrecked the workshops of " + c.name)
  "Incite unrest":
   t.legit = max(0.0, t.get("legit", 60.0) - 15.0)
   sim.log_event(f.id, "Agitators stirred unrest in " + name)
   sim.log_event(t.id, "Agitators stirred unrest against the " + (t.gov if t.gov else "elders"))

func caught(sim, f, t, o):
 t.opinion[f.id] -= 12
 f.opinion[t.id] -= 12
 sim.remember(t, f.id, 8.0, "Caught an agent of " + sim.label(f.id))
 sim.log_event(f.id, "An agent was caught in %s   ·   relations fell" % sim.label(t.id))
 sim.log_event(t.id, "Caught an agent of %s attempting %s" % [sim.label(f.id), o.kind.to_lower()])

## AI peoples use their agents on rivals and guard themselves.
func ai_spy(sim, f, rng):
 if free_agents(sim, f) <= 0: return
 if guard(f) == 0 and agents(sim, f) >= 2:
  assign(sim, f, f.id, "Counter-intelligence")
  return
 var rivals = []
 for i in sim.players.size():
  if i != f.id and sim.towns(i).size(): rivals.append(i)
 if rivals.is_empty(): return
 rivals.sort_custom(func(a, b): return sim.players[a].tech.size() > sim.players[b].tech.size())
 var target = rivals[0] if rng.randf() < 0.6 else rivals[rng.randi() % rivals.size()]
 var hostile = target in f.war or f.opinion[target] < -15
 var kind = "Steal knowledge" if sim.players[target].tech.size() > f.tech.size() else "Gather intelligence"
 if hostile: kind = ["Sabotage", "Incite unrest", "Steal knowledge"][rng.randi() % 3]
 assign(sim, f, target, kind)

## ---------------------------------------------------------------- schisms and reformation
func schisms(sim):
 for f in sim.players:
  if f.faith: continue
  for g in sim.players:
   if g.id == f.id or not g.faith: continue
   var held = sim.towns(f.id).filter(func(c): return c.faith.get(g.id, 0) * 2 >= c.pop)
   var cold = f.opinion[g.id] < 0 or g.id in f.war or f.get("grudges", {}).get(g.id, 0.0) >= 8.0
   if held.size() >= 2 and cold:
    f.faith = "Reformed " + g.faith.trim_prefix("Reformed ")
    f.belief = g.belief.duplicate()
    for c in sim.towns(f.id):
     var n = c.faith.get(g.id, 0)
     c.faith.erase(g.id)
     c.faith[f.id] = c.faith.get(f.id, 0) + n
    f.opinion[g.id] -= 8
    g.opinion[f.id] -= 8
    sim.log_event(f.id, "Schism   ·   your people broke from %s and founded the %s" % [g.faith, f.faith])
    sim.log_event(g.id, "Schism   ·   %s broke from your faith and founded the %s" % [sim.label(f.id), f.faith])
    break

## A people reforms its own faith: a new tenet replaces the oldest, at a cost in legitimacy.
func reform(sim, f, belief):
 if not f.faith: return "Found a faith first"
 if belief in f.belief: return "That tenet is already held"
 if f.get("reformed", -99) > sim.turn - 25: return "Your faith was reformed recently"
 if f.belief.size(): f.belief.remove_at(0)
 f.belief.append(belief)
 f.reformed = sim.turn
 if f.gov: f.legit = max(0.0, f.get("legit", 60.0) - 12.0)
 if not f.faith.begins_with("Reformed "): f.faith = "Reformed " + f.faith
 sim.log_event(f.id, "Reformation   ·   the %s now holds %s" % [f.faith, belief])
 return ""

## ---------------------------------------------------------------- World Congress
func congress_open(sim):
 return sim.players.any(func(f): return "Writing" in f.tech)

## The assembly grows with the most advanced people: from regional council to intergalactic institution.
func tier(sim):
 var t = 0
 for k in TIERS.size():
  if sim.players.any(func(f): return TIERS[k][1] in f.tech): t = k
 return t

func title(sim):
 return TIERS[tier(sim)][0]

func state(sim):
 if sim.congress.is_empty(): sim.congress = {"active": [], "next": 0, "proposal": "", "votes": {}, "history": [], "target": -1}
 return sim.congress

func propose(sim, rng):
 var c = state(sim)
 var top = tier(sim)
 var open = RESOLUTIONS.keys().filter(func(k): return k not in c.active and RESOLUTIONS[k].tier <= top)
 if open.is_empty(): return
 c.proposal = open[rng.randi() % open.size()]
 c.votes = {}
 if c.proposal == "Embargo":
  var best = 0
  for i in sim.players.size():
   if sim.might(i) + sim.players[i].stock.Gold > sim.might(best) + sim.players[best].stock.Gold: best = i
  c.target = best

## Each round: found the Congress, open sessions every ten turns, tally the votes.
func congress_round(sim, rng):
 if not congress_open(sim): return
 var c = state(sim)
 if c.next == 0:
  c.next = sim.turn + 3
  propose(sim, rng)
  c.tier = tier(sim)
  for f in sim.players: sim.log_event(f.id, "The %s was founded   ·   first session on turn %d" % [title(sim), c.next])
  return
 if tier(sim) > c.get("tier", 0):
  c.tier = tier(sim)
  for f in sim.players: sim.log_event(f.id, "The assembly grew into the " + title(sim))
 if sim.turn < c.next or not c.proposal: return
 var yes = 0
 var no = 0
 for f in sim.players:
  if not sim.towns(f.id): continue
  var v = c.votes.get(f.id, -1)
  if f.id >= sim.humans or v == -1: v = ai_vote(sim, f, c)
  var share = 0.0
  var total = 0.0
  for x in sim.cities:
   total += x.pop
   if x.owner == f.id: share += x.pop
  var weight = 1 + f.allies.size() / 2 + int(f.get("legit", 60.0) > 70.0) + int(3.0 * share / max(1.0, total)) + f.get("accords", {}).size() / 3
  if v == 1: yes += weight
  elif v == 0: no += weight
 var passed = yes > no
 var line = "Congress   ·   %s %s, %d to %d" % [label(sim, c), "passed" if passed else "failed", yes, no]
 if passed:
  c.active.append(c.proposal)
  if c.proposal == "Embargo":
   var t = c.target
   for f in sim.players:
    f.routes.erase(t)
   sim.players[t].routes.clear()
 c.history.push_front("Turn %d   ·   %s" % [sim.turn, line.trim_prefix("Congress   ·   ")])
 for f in sim.players: sim.log_event(f.id, line)
 c.next = sim.turn + max(6, 12 - tier(sim))
 propose(sim, rng)

func label(sim, c):
 if c.proposal == "Embargo" and c.target >= 0: return "Embargo on " + sim.label(c.target)
 return c.proposal

func ai_vote(sim, f, c):
 var k = c.proposal
 var temper = sim.TEMPER[f.civ]
 match k:
  "Embargo":
   if c.target == f.id: return 0
   return 1 if f.opinion[c.target] < 5 or c.target in f.war else 0
  "Arms limitation":
   return 1 if temper > 0 or sim.might(f.id) < sim.might(sim.p.id) else 0
  "Trade standards": return 1 if f.routes.size() >= 1 else 0
  "Heritage accord":return 1 if sim.influence(f)>=sim.players.map(func(x):return sim.influence(x)).max()*.6 else 0
  "Scholars' exchange": return 1 if f.tech.size() < sim.players.map(func(x): return x.tech.size()).max() else 0
  "Freedom of faith": return 1 if f.faith else 0
  "Climate pact": return 1 if temper >= 0 else 0
  "Collective security": return 1 if sim.might(f.id) < sim.might(sim.p.id) or temper > 0 else 0
  "World's fair", "Planetary defense", "Orbital commons", "Colonial rights", "Galactic commons", "Cosmic heritage": return 1
 return 1

func active(sim, k):
 return k in sim.congress.get("active", [])
