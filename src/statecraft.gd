extends RefCounted
const sim_gifts = preload("res://src/gifts.gd")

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
## Each session two different peoples lay a resolution of their choice before the hall, and both are voted on when
## it next meets. Some bind at once, others after a few turns, and each lapses after some sessions. One of them may
## be a world election: if it passes the next session holds it, and more than half of the votes in it wins the game.
## The presidency passes from people to people every two sessions, by way of the vice presidency.
const MISSIONS = {
"Gather intelligence": {"turns": 3, "odds": 0.85, "tip": "Reveal their settlements and see their stores and knowledge"},
"Steal knowledge": {"turns": 5, "odds": 0.5, "tip": "Take half the work of a discovery they know and you do not"},
"Sabotage": {"turns": 4, "odds": 0.45, "tip": "Wreck production in their largest settlement"},
"Incite unrest": {"turns": 5, "odds": 0.4, "tip": "Cost their government legitimacy"},
"Counter-intelligence": {"turns": 0, "odds": 1.0, "tip": "Guard your own people: enemy agents fail more often"}}
const AGENT_TECH = ["Writing", "Printing Press", "Telecommunications", "Television", "Computers"]
const RESOLUTIONS = {
"Trade standards": {"tip": "Every trade route earns 2 more gold", "wait": 0, "tier": 0},
"Heritage accord":{"tip":"+20% influence in every settlement","wait": 3, "tier": 0},
"Freedom of faith": {"tip": "Missionaries spread faith 50% further", "wait": 0, "tier": 0},
"Scholars' exchange": {"tip": "Discoveries spread between peoples twice as fast", "wait": 4, "tier": 0},
"Arms limitation": {"tip": "Military units cost twice the gold to keep supplied", "wait": 5, "tier": 0},
"Embargo": {"tip": "All peoples close their routes with the most powerful people", "wait": 0, "tier": 0},
"World's fair": {"tip": "Every people gains 3 tourism each turn", "wait": 4, "tier": 0},
"Collective security": {"tip": "An unprovoked declaration of war costs legitimacy and angers every member", "wait": 0, "tier": 0},
"Climate pact": {"tip": "Pollution falls by 40% and disasters are rarer", "wait": 6, "tier": 0},
"Planetary defense": {"tip": "Disasters strike 30% less often", "wait": 5, "tier": 1},
"Orbital commons": {"tip": "Every spacefaring people gains a component each turn", "wait": 3, "tier": 1},
"Colonial rights": {"tip": "Chartered and unchartered colonies alike stay loyal", "wait": 0, "tier": 2},
"Galactic commons": {"tip": "Warp-capable peoples gain two components each turn", "wait": 3, "tier": 3},
"Cosmic heritage":{"tip":"+30% influence in every settlement","wait": 3, "tier": 4}}
const ELECTION = "World election"
const ELECTION_TIP = "The next session elects a leader of the world. More than half of the votes wins the game"
## Sessions a resolution stays in force, and those a president serves.
const TERM = 5
const OFFICE = 2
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
 if sim.congress.is_empty(): sim.congress = {"active": [], "next": 0, "history": [], "target": -1}
 var c = sim.congress
 if not c.has("slots"):
  # A council from before each session had two resolutions.
  c.merge({"slots": [], "session": 0, "waiting": [], "until": {}, "election": {}})
 if not c.has("drafts"):
  c.drafts = []
  for k in ["proposal", "votes", "motion"]: c.erase(k)
  if c.next:
   seat_officers(sim, c, false)
   draft(sim, c)
 return c

func tip(k): return ELECTION_TIP if k == ELECTION else sim_gifts.plus(RESOLUTIONS[k].tip, "RESOLUTIONS", k)

## When a resolution would bind, in words.
func timing(k):
 if k == ELECTION: return "Held at the next session"
 return "In force at once" if RESOLUTIONS[k].wait == 0 else "In force %d turns after it passes" % RESOLUTIONS[k].wait

## What may still be laid before the hall by this people.
func open_list(sim, f):
 var c = state(sim)
 var taken = c.active + c.waiting.map(func(w): return w.kind) + (c.slots + c.drafts).map(func(x): return x.kind)
 var out = RESOLUTIONS.keys().filter(func(k): return k not in taken and RESOLUTIONS[k].tier <= tier(sim))
 if ELECTION not in taken and election_check(sim) == "": out.append(ELECTION)
 return out

func election_check(sim):
 var c = state(sim)
 if "Diplomatic" not in sim.options.get("victories", ["Diplomatic"]): return "Diplomatic victory is off in this game"
 if c.election: return "An election is already set for turn %d" % c.next
 if sim.turn < c.get("calm", 0): return "The council will hear no new call for one before turn %d" % c.calm
 return ""

## While one session's resolutions are before the hall, the president and the vice president each choose one for the
## session after it.
func draft(sim, c):
 c.drafts = []
 for id in [c.get("president", -1), c.get("vice", -1)]:
  if id < 0: continue
  c.drafts.append({"by": id, "kind": "", "votes": {}, "target": -1})
  lay(sim, c.drafts.size() - 1, wish(sim, sim.players[id]))
  if id < sim.humans: sim.log_event(id, "Council   ·   you choose a resolution for the following session, before turn %d" % c.next)

## Choose what an officer puts to the next session.
func lay(sim, n, k):
 var c = state(sim)
 c.drafts[n].kind = ""
 if k not in open_list(sim, sim.players[c.drafts[n].by]): return
 c.drafts[n].merge({"kind": k, "votes": {}, "target": strongest(sim, c.drafts[n].by) if k == "Embargo" else -1}, true)

## The president in whose chair a session sat may strike down one thing it passed, until the next one sits.
func veto_list(sim, id):
 var c = state(sim)
 var r = c.get("results", {})
 if r.get("chair", -1) != id or r.get("vetoed", ""): return []
 return r.passed.filter(func(k): return k in c.active or c.waiting.any(func(w): return w.kind == k) or k == ELECTION and not c.election.is_empty())

func veto(sim, id, k):
 if k not in veto_list(sim, id): return "Nothing there to veto"
 var c = state(sim)
 c.results.vetoed = k
 if k == ELECTION: c.election = {}
 c.active.erase(k)
 c.until.erase(k)
 c.waiting = c.waiting.filter(func(w): return w.kind != k)
 if not c.has("lost"): c.lost = {}
 c.lost[k] = c.session
 note(sim, c, "Council   ·   President %s vetoed %s" % [sim.CIVS[sim.players[id].civ][1], k])
 return ""

func strongest(sim, by):
 var field = sim.players.filter(func(f): return f.id != by and f.id not in sim.players[by].allies and not f.has("dormant") and sim.towns(f.id))
 if not field: return -1
 field.sort_custom(func(a, b): return sim.might(a.id) + a.stock.Gold > sim.might(b.id) + b.stock.Gold)
 return field[0].id

## What a ruler would most like to see passed.
const DREAMS = {"Conqueror": ["Colonial rights"], "Raider": ["Embargo"], "Schemer": ["Embargo", "Trade standards"], "Opportunist": ["Embargo", "World's fair"], "Merchant": ["Trade standards", "Galactic commons", "Orbital commons"], "Builder": ["World's fair", "Heritage accord", "Cosmic heritage"], "Scholar": ["Scholars' exchange", "Climate pact"], "Zealot": ["Freedom of faith", "Heritage accord"], "Guardian": ["Collective security", "Planetary defense"], "Diplomat": ["Heritage accord", "Trade standards", "Climate pact"], "Peacemaker": ["Arms limitation", "Collective security", "Climate pact"], "Isolationist": ["Planetary defense", "Arms limitation"]}
func wish(sim, f):
 var open = open_list(sim, f)
 if not open: return ""
 if ELECTION in open and f.age >= 11 and support(sim, f) > 0.42: return ELECTION
 open.erase(ELECTION)
 # What the hall has just thrown out is not brought straight back.
 var fresh = open.filter(func(k): return state(sim).session - state(sim).get("lost", {}).get(k, -9) > 3)
 if fresh: open = fresh
 for k in DREAMS[sim.Temperament.kind(f)]: if k in open: return k
 var liked = open.filter(func(k): return ai_vote(sim, f, {"kind": k, "by": f.id, "target": strongest(sim, f.id)}) == 1)
 if liked: open = liked
 return open[absi(hash([sim.turn, f.id, "wish"])) % open.size()] if open else ""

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
  var n = 2 + int(8.0 * mine / maxf(1.0, total)) + int(f.get("legit", 60.0) > 70.0) + int(f.allies.any(func(i): return i < sim.players.size())) + puppets + 2 * int(sim.congress.get("president", -1) == f.id) + int(sim.congress.get("vice", -1) == f.id) + sim.Gifts.rule(sim, f, "votes")
  out.append({"id": f.id, "name": sim.CIVS[f.civ][0], "votes": n, "voice": f.id, "state": false})
 for q in sim.posts:
  if q.type != "Envoy" or q.get("fallen", false): continue
  var patron = q.get("overlord", -1)
  out.append({"id": q.id, "name": q.label, "votes": 1 + int(sim.players[patron].age >= 12 if patron >= 0 else false), "voice": patron if patron >= 0 and patron < sim.players.size() else -1, "state": true})
 return out

## The presidency goes round. A president serves two sessions, then the vice president takes the chair and the next
## people in turn becomes vice president. The president casts two extra votes and the vice president one.
func after(sim, id):
 var n = sim.players.size()
 for k in range(1, n + 1):
  var f = sim.players[posmod(id + k, n)]
  if not f.has("dormant") and sim.towns(f.id): return f.id
 return -1

func seat_officers(sim, c, turn_over):
 var fit = func(i): return i >= 0 and i < sim.players.size() and not sim.players[i].has("dormant") and not sim.towns(i).is_empty()
 var was = c.get("president", -1)
 var vice = c.get("vice", -1)
 if was < 0:
  # Whoever takes the first turn is the luck of the draw.
  vice = after(sim, absi(hash([sim.world.world_seed, "chair"])) % sim.players.size())
 elif not turn_over and fit.call(was):
  if not fit.call(vice): c.vice = heir(sim, was)
  return
 c.president = vice if fit.call(vice) else after(sim, maxi(was, vice))
 c.vice = heir(sim, c.president)
 if c.president >= 0 and c.president != was: note(sim, c, "Council   ·   %s takes the presidency%s" % [sim.label(c.president), ", %s is vice president and next in turn" % sim.label(c.vice) if c.vice >= 0 else ""])

func heir(sim, id):
 var next = after(sim, id)
 return next if next != id else -1

## Sessions the president still has in the chair, the coming one included.
func term_left(c): return OFFICE - posmod(c.session, OFFICE)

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

func election_vote(sim, bench, c):
 if bench.voice >= 0 and bench.voice < sim.humans: return c.election.votes.get(bench.voice, bench.voice if bench.voice in c.election.field else -1)
 return favorite(sim, bench, c.election.field)

## Each round: found the council, let what was passed take effect, sit when the day comes and count the votes.
func congress_round(sim, _rng):
 if not congress_open(sim): return
 var c = state(sim)
 if c.next == 0:
  c.next = sim.turn + 3
  seat_officers(sim, c, false)
  draft(sim, c)
  c.tier = tier(sim)
  for f in sim.players: sim.log_event(f.id, "The %s was founded   ·   first session on turn %d" % [title(sim), c.next])
  return
 if tier(sim) > c.get("tier", 0):
  c.tier = tier(sim)
  for f in sim.players: sim.log_event(f.id, "The assembly grew into the " + title(sim))
 for w in c.waiting.duplicate():
  if sim.turn >= w.turn:
   c.waiting.erase(w)
   enact(sim, c, w)
 if sim.turn < c.next: return
 for k in c.active.duplicate():
  if c.until.get(k, 9999) <= c.session:
   c.active.erase(k)
   c.until.erase(k)
   note(sim, c, "Council   ·   %s has lapsed" % k)
 var rows = benches(sim)
 if c.election: elect(sim, c, rows)
 c.results = {"chair": c.get("president", -1), "passed": [], "vetoed": ""}
 for x in c.slots:
  if not x.kind: continue
  var yes = 0
  var no = 0
  for b in rows:
   var v = bench_vote(sim, b, x)
   if v == 1: yes += b.votes
   elif v == 0: no += b.votes
  var passed = yes > no
  note(sim, c, "Council   ·   %s %s, %d to %d%s" % [label(sim, x), "passed" if passed else "failed", yes, no, "   ·   " + timing(x.kind).to_lower() if passed else ""])
  if passed: c.results.passed.append(x.kind)
  if x.kind == ELECTION:
   if passed: call_world(sim, c, x.by)
   else: c.calm = sim.turn + 15
  elif not passed:
   if not c.has("lost"): c.lost = {}
   c.lost[x.kind] = c.session
  else:
   var w = {"kind": x.kind, "target": x.target, "turn": sim.turn + RESOLUTIONS[x.kind].wait}
   if RESOLUTIONS[x.kind].wait: c.waiting.append(w)
   else: enact(sim, c, w)
 # A computer president strikes down what it voted against. A person is asked, and has until the next session.
 var chair = c.results.chair
 if chair >= sim.humans:
  for x in c.slots.filter(func(x): return x.kind in c.results.passed):
   if ai_vote(sim, sim.players[chair], x) == 0:
    veto(sim, chair, x.kind)
    break
 elif chair >= 0 and veto_list(sim, chair): sim.log_event(chair, "Council   ·   you may veto one result of this session, before turn %d" % (sim.turn + max(6, 11 - tier(sim))))
 c.session += 1
 c.next = sim.turn + max(6, 11 - tier(sim))
 c.slots = c.drafts.filter(func(x): return x.kind and x.kind not in c.active and not c.waiting.any(func(w): return w.kind == x.kind))
 seat_officers(sim, c, c.session % OFFICE == 0)
 draft(sim, c)

func enact(sim, c, w):
 if w.kind not in c.active: c.active.append(w.kind)
 c.until[w.kind] = c.session + TERM
 if w.kind == "Embargo":
  c.target = w.target
  if w.target >= 0: sim.Trade.sever(sim, w.target, -1)
 if RESOLUTIONS[w.kind].wait: note(sim, c, "Council   ·   %s is now in force" % label(sim, w))

func bench_vote(sim, b, x):
 if b.voice >= 0:
  var v = x.votes.get(b.voice, -1) if b.voice < sim.humans else -1
  return v if v >= 0 else ai_vote(sim, sim.players[b.voice], x)
 # A city state on its own listens to whoever has been good to it.
 if x.kind == ELECTION: return int(favorite(sim, b, [x.by]) == x.by)
 return int(hash([b.name, x.kind]) % 3 != 0 or sim.players[x.by].opinion[b.id] >= 20)

func note(sim, c, line):
 c.history.push_front("Turn %d   ·   %s" % [sim.turn, line.trim_prefix("Council   ·   ")])
 if c.history.size() > 24: c.history.pop_back()
 for f in sim.players: sim.log_event(f.id, line)

## The one who asked for it stands against the two best supported rivals.
func call_world(sim, c, by):
 var field = sim.players.filter(func(f): return f.id != by and sim.towns(f.id)).map(func(f): return f.id)
 field.sort_custom(func(a, b): return support(sim, sim.players[a]) > support(sim, sim.players[b]))
 c.election = {"field": [by] + field.slice(0, 2), "votes": {}}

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

func label(sim, x):
 return "Embargo on " + sim.label(x.target) if x.kind == "Embargo" and x.get("target", -1) >= 0 else x.kind

func ai_vote(sim, f, c):
 var k = c.kind
 # A ruler stands by what they laid on the table, and spites those they cannot bear.
 if c.by == f.id: return 1
 if k == ELECTION: return int(f.opinion[c.by] + 25 * int(c.by in f.allies) - f.get("grudges", {}).get(c.by, 0.0) > 12.0 and support(sim, f) < 0.45)
 if sim.Parley.mood(sim, f, sim.players[c.by]) < -25.0: return 0
 var temper = sim.Temperament.warmth(sim, f)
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
