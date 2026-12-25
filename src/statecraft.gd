extends RefCounted

## Statecraft between peoples: espionage, religious schisms and the World Congress.
##
## Espionage: agents come with literacy and communications. Each agent works one mission
## against one people for a few turns; success depends on the agent's era and the target's
## counter-intelligence. A caught agent costs relations and leaves a grievance.
## Schisms: a faith carried into another people's cities can break away there and become
## that people's own reformed church when relations sour. A people may also reform its own
## faith when a new prophet arises.
## World council: once a people enters the Industrial age, every people and city state takes a seat.
## Votes follow population and standing; a suzerain casts the votes of its city states and puppets.
## Resolutions pass by majority. With more than a third of the votes a people can call a world
## election, and whoever takes more than half of the votes in it wins the game.
const MISSIONS = {
"Gather intelligence": {"turns": 3, "odds": 0.85, "tip": "Reveal their settlements and see their stores and knowledge"},
"Steal knowledge": {"turns": 5, "odds": 0.5, "tip": "Take half the work of a discovery they know and you do not"},
"Sabotage": {"turns": 4, "odds": 0.45, "tip": "Wreck production in their largest settlement"},
"Incite unrest": {"turns": 5, "odds": 0.4, "tip": "Cost their government legitimacy"},
"Counter-intelligence": {"turns": 0, "odds": 1.0, "tip": "Guard your own people: enemy agents fail more often"}}
const AGENT_TECH = ["Writing", "Printing Press", "Telecommunications", "Television", "Computers"]
const RESOLUTIONS = {
"Trade standards": {"tip": "Every trade route earns 2 more gold", "tier": 0},
"Heritage accord":{"tip":"+20% influence in every settlement","tier": 0},
"Freedom of faith": {"tip": "Missionaries spread faith 50% further", "tier": 0},
"Scholars' exchange": {"tip": "Discoveries spread between peoples twice as fast", "tier": 0},
"Arms limitation": {"tip": "Military units cost twice the gold to keep supplied", "tier": 0},
"Embargo": {"tip": "All peoples close their routes with the most powerful people", "tier": 0},
"World's fair": {"tip": "Every people gains 3 tourism each turn", "tier": 0},
"Collective security": {"tip": "An unprovoked declaration of war costs legitimacy and angers every member", "tier": 0},
"Climate pact": {"tip": "Pollution falls by 40% and disasters are rarer", "tier": 0},
"Planetary defense": {"tip": "Disasters strike 30% less often", "tier": 1},
"Orbital commons": {"tip": "Every spacefaring people gains a component each turn", "tier": 1},
"Colonial rights": {"tip": "Chartered and unchartered colonies alike stay loyal", "tier": 2},
"Galactic commons": {"tip": "Warp-capable peoples gain two components each turn", "tier": 3},
"Cosmic heritage":{"tip":"+30% influence in every settlement","tier": 4}}
const COUNCIL_AGE = 10
const TIERS = [["World council", "Steam Engine"], ["Planetary organization", "Rocketry"], ["Interplanetary council", "Reusable Heavy-Lift Spacecraft"], ["Stellar organization", "Interstellar Propulsion"], ["Galactic organization", "Galactic Charter"], ["Intergalactic institution", "Black Hole Singularity"]]

func agents(sim, f):
 var n = sim.Boons.rule(sim, f, "agents")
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
   var weak = sim.towns(t.id)
   weak.sort_custom(func(a, b): return a.get("loyalty", 100.0) < b.get("loyalty", 100.0))
   if weak:
    weak[0].agitated = sim.turn + 6
    weak[0].loyalty = maxf(1.0, weak[0].get("loyalty", 100.0) - 15.0)
    sim.log_event(t.id, "Foreign agents stir %s against you   ·   loyalty falls" % weak[0].name)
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
    for k in ["mark", "site", "holy"]: f[k] = g.get(k, "")
    for c in sim.towns(f.id):
     var n = c.faith.get(g.id, 0)
     c.faith.erase(g.id)
     c.faith[f.id] = c.faith.get(f.id, 0) + n
    f.opinion[g.id] -= 8
    g.opinion[f.id] -= 8
    sim.log_event(f.id, "Schism   ·   your people broke from %s and founded the %s" % [g.faith, f.faith])
    sim.log_event(g.id, "Schism   ·   %s broke from your faith and founded the %s" % [sim.label(f.id), f.faith])
    break

## ---------------------------------------------------------------- World council
func congress_open(sim):
 return sim.players.any(func(f): return f.age >= COUNCIL_AGE)

## The assembly grows with the most advanced people: from world council to intergalactic institution.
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

## The benches: [{id, name, votes, voice, state}]. A people speaks for itself; a city state with a suzerain
## speaks with the suzerain's voice, and one without speaks for itself.
func benches(sim):
 var out = []
 var total = 0.0
 for x in sim.cities: total += x.pop
 for f in sim.players:
  if f.has("dormant") or not sim.towns(f.id): continue
  var mine = 0.0
  var puppets = 0
  for x in sim.towns(f.id):
   mine += x.pop
   puppets += int(sim.Siege.puppet(x))
  var n = 2 + int(8.0 * mine / maxf(1.0, total)) + int(f.get("legit", 60.0) > 70.0) + int(f.allies.any(func(i): return i < sim.players.size())) + puppets + 2 * int(sim.congress.get("president", -1) == f.id) + int(sim.congress.get("vice", -1) == f.id)
  out.append({"id": f.id, "name": sim.CIVS[f.civ][0], "votes": n, "voice": f.id, "state": false})
 for q in sim.posts:
  if q.type != "Envoy" or q.get("fallen", false): continue
  var patron = q.get("overlord", -1)
  out.append({"id": q.id, "name": q.label, "votes": 1 + int(sim.players[patron].age >= 12 if patron >= 0 else false), "voice": patron if patron >= 0 and patron < sim.players.size() else -1, "state": true})
 return out

## Each session seats a president and a vice president: the two peoples with the most of the hall behind them.
## The president casts two extra votes and the vice president one.
func seat_officers(sim, c, rows):
 var field = rows.filter(func(b): return not b.state).map(func(b): return b.id)
 var tally = {}
 for id in field: tally[id] = 0.0
 for b in rows:
  var v = favorite(sim, b, field)
  if v >= 0: tally[v] += b.votes
 # Warm feelings among the peoples break the tie between equals.
 for id in field: for o in field: if o != id: tally[id] += clampf(sim.players[o].opinion[id] / 50.0, -1.0, 1.0)
 field.sort_custom(func(a, b): return tally[a] > tally[b])
 var before = c.get("president", -1)
 c.president = field[0] if field else -1
 c.vice = field[1] if field.size() > 1 else -1
 if c.president != before and c.president >= 0: note(sim, c, "Council   ·   %s takes the president's chair" % sim.label(c.president))

func total_votes(sim): return benches(sim).reduce(func(a, b): return a + b.votes, 0)
func votes_of(sim, id): return benches(sim).reduce(func(a, b): return a + (b.votes if b.voice == id else 0), 0)

## Whom a voice would want to lead the world, among the candidates, or -1 for nobody.
func favorite(sim, bench, field):
 if bench.voice >= 0:
  if bench.voice in field: return bench.voice
  var f = sim.players[bench.voice]
  var best = -1
  var top = 4.0
  for id in field:
   var warmth = f.opinion[id] + 25 * int(id in f.allies) + 30 * int(f.get("overlord", -1) == id) - 60 * int(id in f.war) - f.get("grudges", {}).get(id, 0.0)
   if warmth > top:
    top = warmth
    best = id
  return best
 var best = -1
 var top = 9
 for id in field:
  if bench.id < sim.players[id].opinion.size() and sim.players[id].opinion[bench.id] > top:
   top = sim.players[id].opinion[bench.id]
   best = id
 return best

## The share of all votes that would back a people today, 0 to 1.
func support(sim, f):
 var rows = benches(sim)
 var mine = 0
 var all = 0
 for b in rows:
  all += b.votes
  if favorite(sim, b, [f.id]) == f.id: mine += b.votes
 return mine / maxf(1.0, all)

## A people asks the council to hold a world election. It goes to a vote at the next session.
func motion_check(sim, f):
 var c = state(sim)
 if not congress_open(sim): return "The council first meets in the Industrial age"
 if "Diplomatic" not in sim.options.get("victories", ["Diplomatic"]): return "Diplomatic victory is off in this game"
 if c.get("election", {}): return "An election is already set for turn %d" % c.next
 if c.get("motion", {}): return "A motion is already before the council"
 if sim.turn < c.get("calm", 0): return "The council will hear no new motion before turn %d" % c.calm
 return ""

func call_election(sim, f):
 var why = motion_check(sim, f)
 if why: return why
 state(sim).motion = {"by": f.id, "votes": {}}
 for other in sim.players: sim.log_event(other.id, "%s asked the council for a world election   ·   voted on in turn %d" % [sim.label(f.id), state(sim).next])
 return ""

## How each bench votes on the motion for an election: 1, 0.
func motion_vote(sim, bench, c):
 var by = c.motion.by
 if bench.voice >= 0 and bench.voice < sim.humans and c.motion.votes.has(bench.voice): return c.motion.votes[bench.voice]
 return int(favorite(sim, bench, [by]) == by)

func election_vote(sim, bench, c):
 if bench.voice >= 0 and bench.voice < sim.humans: return c.election.votes.get(bench.voice, bench.voice if bench.voice in c.election.field else -1)
 return favorite(sim, bench, c.election.field)

## Each round: found the council, sit every few turns, tally the votes.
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
 if sim.turn < c.next: return
 var rows = benches(sim)
 seat_officers(sim, c, rows)
 if c.get("election", {}): elect(sim, c, rows)
 elif c.get("motion", {}): weigh_motion(sim, c, rows)
 if c.proposal:
  var yes = 0
  var no = 0
  for b in rows:
   var v = -1
   if b.voice >= 0:
    v = c.votes.get(b.voice, -1)
    if b.voice >= sim.humans or v == -1: v = ai_vote(sim, sim.players[b.voice], c)
   else: v = int(hash([b.name, c.proposal]) % 3 != 0)
   if v == 1: yes += b.votes
   elif v == 0: no += b.votes
  var passed = yes > no
  var line = "Council   ·   %s %s, %d to %d" % [label(sim, c), "passed" if passed else "failed", yes, no]
  if passed:
   c.active.append(c.proposal)
   if c.proposal == "Embargo": sim.Trade.sever(sim, c.target, -1)
  note(sim, c, line)
 c.next = sim.turn + max(6, 11 - tier(sim))
 c.proposal = ""
 propose(sim, rng)
 # A computer ruler who counts enough friends asks for the election itself.
 if not c.get("motion", {}) and not c.get("election", {}):
  for f in sim.players:
   if f.id >= sim.humans and sim.towns(f.id) and f.age >= 11 and support(sim, f) > 0.45 and motion_check(sim, f) == "":
    call_election(sim, f)
    break

func note(sim, c, line):
 c.history.push_front("Turn %d   ·   %s" % [sim.turn, line.trim_prefix("Council   ·   ")])
 if c.history.size() > 24: c.history.pop_back()
 for f in sim.players: sim.log_event(f.id, line)

func weigh_motion(sim, c, rows):
 var all = 0
 var yes = 0
 for b in rows:
  all += b.votes
  yes += b.votes * motion_vote(sim, b, c)
 var by = c.motion.by
 c.motion = {}
 if yes * 3 <= all:
  c.calm = sim.turn + 15
  note(sim, c, "Council   ·   No world election: %d of %d votes, more than a third needed" % [yes, all])
  return
 # The caller stands against the two best supported rivals.
 var field = sim.players.filter(func(f): return f.id != by and sim.towns(f.id)).map(func(f): return f.id)
 field.sort_custom(func(a, b): return support(sim, sim.players[a]) > support(sim, sim.players[b]))
 c.election = {"field": [by] + field.slice(0, 2), "votes": {}}
 note(sim, c, "Council   ·   World election called by %s, %d of %d votes" % [sim.label(by), yes, all])

func elect(sim, c, rows):
 var tally = {}
 var all = 0
 for b in rows:
  all += b.votes
  var v = election_vote(sim, b, c)
  if v >= 0: tally[v] = tally.get(v, 0) + b.votes
 var best = -1
 for id in tally: if best < 0 or tally[id] > tally[best]: best = id
 c.election = {}
 c.calm = sim.turn + 20
 if best >= 0 and tally[best] * 2 > all:
  sim.players[best].elected = true
  note(sim, c, "Council   ·   %s won the world election with %d of %d votes" % [sim.label(best), tally[best], all])
 else: note(sim, c, "Council   ·   The world election chose no one%s" % ("" if best < 0 else ": %s led with %d of %d" % [sim.label(best), tally[best], all]))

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
