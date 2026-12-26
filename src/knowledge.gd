extends RefCounted
const Gifts = preload("res://src/gifts.gd")
## Discoveries emerge from what a people does, owns and already knows. There is no universal
## science pool: each discovery within reach advances from its own branch's practical activity,
## the institutions that train specialists, and contact with peoples who already know it.
##
const Data = preload("res://src/discoveries.gd")
const BRANCHES = {"Science": "79d5cb", "Culture": "edbf78"}
var nodes = {}
var reqs = {}
const WAIVE = 24
const FIXED = {"Hunting & Gathering": [], "Stone Tools": [], "Fire": [["a:forage:1"], ["a:kill:1"]], "Language": [["q:2"]]}
var order = []

func _init():
 for row in Data.ROWS:
  var name = row[0]
  var ways = []
  if row[5]:
   for alt in row[5].split("/"):
    ways.append(Array(alt.strip_edges().split(";")))
  var effect = ["", 0]
  if row[6]:
   var parts = row[6].split(":")
   effect = [parts[0], int(parts[1])]
  nodes[name] = {"name": name, "age": row[1], "branch": row[2], "needs": row[3], "opens": Gifts.plus(row[4], "TECHS", name), "ways": ways, "effect": effect, "icon": row[7]}
  order.append(name)
 plan()

## What a discovery is called now, whether it was renamed or became part of a neighbour.
static func now_called(old):
 var name = Data.LEGACY.get(old, old)
 return Data.MERGED.get(name, name)

func migrate(f):
 var known = []
 var joined = []
 for old in f.tech:
  var name = Data.LEGACY.get(old, old)
  if Data.MERGED.has(name): joined.append(Data.MERGED[name])
  elif nodes.has(name) and name not in known: known.append(name)
	# Restore the primary path so previously learned discoveries remain connected.
 for i in range(order.size() - 1, -1, -1):
  var name = order[i]
  if name in known and nodes[name].needs:
   var parent = nodes[name].needs[0]
   if parent not in known: known.append(parent)
 # A discovery that took in one already known is known too, or half learned while it still asks for others.
 var half = []
 for name in order:
  if name not in joined or name in known: continue
  if nodes[name].needs.all(func(k): return k in known): known.append(name)
  else: half.append(name)
 f.tech = known
 for field in ["wait", "progress", "study"]:
  var values = {}
  for old in f.get(field, {}):
   var key = now_called(old)
   if nodes.has(key) and key not in known:
    values[key] = max(values.get(key, 0), f[field][old])
  f[field] = values
 for name in half: f.progress[name] = maxf(3.0, f.progress.get(name, 0.0))
 f.target = now_called(f.target)
 if not nodes.has(f.target) or f.target in known or not nodes[f.target].needs.all(func(k): return k in known):
  f.target = order.filter(func(k): return k not in known and nodes[k].needs.all(func(v): return v in known)).front() if known.size() < order.size() else ""

## Practice asked before a discovery can be studied. Stores of goods are never asked for.
func plan():
 # Earlier discoveries are all that a new one asks for.
 for name in order: reqs[name] = []

func work(name):
 var a = nodes[name].age
 return roundi((3 + 4.5 * a + 1.9 * a * a) * (1.0 + 0.085 * a))

## Only movement and power still come as plain sums. Yields are part of the lines in gifts_data.gd.
var effects = {}
func bonus(f, key):
 var item = effects.get(f.id)
 if not item or item[0] != f.tech:
  var totals = {}
  for k in f.tech:
   if nodes.has(k):
    var e = nodes[k].effect
    if e[0] in ["food", "prod", "gold", "cult", "sch"]: continue
    totals[e[0]] = totals.get(e[0], 0) + e[1]
  item = [f.tech.duplicate(), totals]
  effects[f.id] = item
 return item[1].get(key, 0)

func describe(clause):
 var p = clause.split(":")
 var n = int(p[2]) if p.size() > 2 else (int(p[1]) if p.size() > 1 and p[1].is_valid_int() else 1)
 match p[0]:
  "s": return "Hold %d %s" % [n, p[1]]
  "r": return p[1] + " within reach"
  "t": return p[1] + " within reach"
  "a": return {"forage": "Hunt or gather where there is food", "kill": "Bring down a wild animal", "shore": "Hunt or gather by a river, a wetland or the coast", "gather": "Gather", "hunt": "Hunt", "build": "Complete builds", "worship": "Worship", "farm": "Improve fields", "battle": "Fight battles", "voyage": "Make sea voyages", "trade": "Trade along routes"}.get(p[1], p[1].capitalize()) + (" once" if n == 1 else " %d times" % n)
  "p": return "1 resident" if n == 1 else "%d residents" % n
  "n": return "%d settlement%s" % [n, "" if n == 1 else "s"]
  "g": return "A settlement of stage %d" % n
  "q": return "A settlement of more than %d resident%s" % [n - 1, "" if n == 2 else "s"]
  "b": return "A " + p[1]
  "c": return "A coastal settlement"
  "v": return "A river settlement"
  "o": return "A trade route"
  "u": return ("A " + p[1].to_lower() + " unit") if p[1] in ["Land", "Sea", "Air", "Space"] else ("A " + p[1])
  "j": return "Complete " + p[1]
  "k": return "%d discoveries known" % n
 return clause

## Snapshot of what a player can draw on this turn.
func context(sim, f):
 var reach = {}
 for town in sim.towns(f.id):
  for i in sim.territory(town): reach[i] = true
 for u in sim.troops(f.id):
  for j in sim.world.patch(u.at, 1): reach[j] = true
 var towns = sim.towns(f.id)
 var ctx = {"reach": reach, "towns": towns, "pop": 0, "stage": 0, "built": {}, "coast": false, "river": false, "units": {}, "res": {}, "terrain": {}, "scholars": 0.0}
 for c in towns:
  ctx.pop += c.pop
  ctx.stage = max(ctx.stage, sim.stage(c))
  for b in c.built: ctx.built[b] = ctx.built.get(b, 0) + 1
  if sim.shore(c) >= 0: ctx.coast = true
  if sim.world.tiles[c.at].river >= 0 or sim.world.tiles[c.at].adj.any(func(a): return sim.world.tiles[a].river == c.at): ctx.river = true
 for u in sim.troops(f.id):
  ctx.units[u.kind] = true
  ctx.units[sim.UNITS[u.kind][7]] = true
 for i in reach:
  var t = sim.world.tiles[i]
  if t.res: ctx.res[t.res] = true
  for k in sim.Planet.sources(t):ctx.res[k]=true
  for k in [t.kind, t.bio, t.get("form", "")]:
   if k: ctx.terrain[k] = true
  if t.bio in sim.Planet.WETLANDS or t.get("floodplain", false): ctx.terrain["Wetland"] = true
  if t.river >= 0: ctx.river_seen = true
  if t.water and t.kind != "Lake": ctx.terrain["Coast"] = true
 return ctx

## Materials count wherever they lie: a people's settlements pool what a discovery asks for.
var keeper
func held(f, k):
 var sim = keeper.get_ref() if keeper else null
 return sim.held(f, k) if sim else f.stock.get(k, 0)

func clause_met(sim, f, ctx, clause):
 var p = clause.split(":")
 match p[0]:
  "s": return held(f, p[1]) >= (int(p[2]) if p.size() > 2 else 1)
  "r": return ctx.res.has(p[1]) or held(f, p[1]) > 0
  "t": return ctx.terrain.has(p[1])
  "a": return f.get("acts", {}).get(p[1], 0) >= (int(p[2]) if p.size() > 2 else 1)
  "p": return ctx.pop >= int(p[1])
  "n": return ctx.towns.size() >= int(p[1])
  "g": return ctx.stage >= int(p[1])
  "q": return ctx.towns.any(func(c): return c.pop >= int(p[1]))
  "b": return ctx.built.has(p[1])
  "c": return ctx.coast
  "v": return ctx.river or ctx.has("river_seen")
  "o": return f.routes.size() > 0
  "u": return ctx.units.has(p[1])
  "j": return p[1] in f.projects
  "k": return f.tech.size() >= int(p[1])
 return false

## Peoples in contact through routes or alliances who already know a discovery.
func teachers(sim, f, name):
 var out = []
 for id in f.routes + f.allies:
  if id < sim.players.size() and name in sim.players[id].tech: out.append(id)
 return out

## [ready to learn, prerequisites met, requirement met]
func status(sim, f, name, ctx):
 var pre = nodes[name].needs.all(func(x): return x in f.tech)
 var req = requirement_met(sim, f, ctx, name)
 return [pre and req and name not in f.tech, pre, req]

func requirement_met(sim, f, ctx, name):
 if reqs[name].is_empty(): return true
 if f.get("wait", {}).get(name, 0) >= WAIVE: return true
 for way in reqs[name]:
  if way.all(func(c): return clause_met(sim, f, ctx, c)): return true
 return false

func cost_text(name): return "%d science" % price(name)

## What a discovery costs in science, and nothing else. Early ones take a small band a turn or two; the last
## ones ask a great nation's whole output for several turns.
const EARLY = {"Hunting & Gathering": 2, "Stone Tools": 3, "Fire": 4}
const STEP = [4, 7, 14, 28, 65, 92, 150, 240, 480, 560, 1600, 2540, 4530, 4800, 7600]
func price(name):
 if EARLY.has(name): return EARLY[name]
 var n = nodes[name]
 return roundi(STEP[clampi(n.age, 0, STEP.size() - 1)] * (1.0 + 0.06 * maxi(0, n.needs.size() - 1)))

## Science a people makes each turn: one for every resident, and more from schools, specialists, gifts and trade.
func output(sim, f):
 var total = 0.0
 for c in sim.towns(f.id): total += maxf(0.0, sim.income(c)[2])
 if "Lunar port" in f.projects: total += 15
 if "Technological Singularity" in f.tech: total += 25
 # A band without a home still learns something every season.
 return maxf(1.0, total) * sim.speed

## How much of it is done, from 0 to 1. What neighbours teach counts too.
func done(f, name): return clampf(f.get("study", {}).get(name, 0.0) / price(name) + f.get("progress", {}).get(name, 0.0) / 6.0, 0.0, 1.0)
func begun(f, name): return f.get("study", {}).has(name)
func turns(sim, f, name): return maxi(1, ceili((1.0 - done(f, name)) * price(name) / output(sim, f) - 0.001))

## Open the books on a discovery. What has been learned of it is kept, however often the goal changes.
func begin(_sim, f, name):
 if begun(f, name): return
 if not f.has("study"): f.study = {}
 f.study[name] = 0.0

## Contact with a people who know a discovery adds up out of sight until there is enough of it. Then it is given at
## once: half the price from a people not far ahead, or the whole of it from one far ahead.
const LEAP = 8
const FULL = 6.0
func share(f, name, n, teacher):
 for k in ["progress", "contact", "taught"]: if not f.has(k): f[k] = {}
 var gift = 6.0 if teacher.tech.size() - f.tech.size() >= LEAP else 3.0
 var had = f.taught.get(name, 0.0)
 if had >= gift: return
 f.contact[name] = f.contact.get(name, 0.0) + n
 # Half once given becomes the whole as soon as the gap has grown.
 if f.contact[name] < FULL and had == 0.0: return
 f.contact.erase(name)
 f.taught[name] = gift
 f.progress[name] = minf(6.0, f.progress.get(name, 0.0) + gift - had)
 var sim = keeper.get_ref() if keeper else null
 if sim: sim.log_event(f.id, "%s learned from %s   ·   %d%%" % [name, sim.label(teacher.id), 50 if gift < 6.0 else 100])

## How near the next gift is, from 0 to 1.
func contact(f, name): return clampf(f.get("contact", {}).get(name, 0.0) / FULL, 0.0, 1.0)
func share_of(sim, f, name): return output(sim, f) / price(name) * 100.0

func grant(f, name):
 if name in f.tech: return
 f.tech.append(name)
 for field in ["progress", "wait", "study", "contact", "taught"]: f.get(field, {}).erase(name)

## One turn of learning. Each people studies one discovery at a time, with all the science its cities make. Rivals
## choose for themselves; a human's goal begins by itself once its requirement is met. Returns names learned this turn.
func advance(sim, f):
 var ctx = context(sim, f)
 if not f.has("progress"): f.progress = {}
 if not f.has("wait"): f.wait = {}
 if not f.has("study"): f.study = {}
 var found = []
 for k in f.progress.keys():
  if k not in f.tech and f.progress[k] >= 6.0 and nodes.has(k) and nodes[k].needs.all(func(x): return x in f.tech):
   grant(f, k)
   found.append(k)
 for name in order:
  if name in f.tech or begun(f, name): continue
  if nodes[name].needs.all(func(x): return x in f.tech) and not requirement_met(sim, f, ctx, name): f.wait[name] = f.wait.get(name, 0) + 1
 var goal = f.get("target", "")
 if f.id >= sim.humans and not (begun(f, goal) and goal not in f.tech):
  goal = ""
  var best = INF
  for name in order:
   if name in f.tech or not status(sim, f, name, ctx)[0]: continue
   var s = price(name) * (1.0 - done(f, name)) * (0.7 if name in sim.SPINE else 1.0)
   if s < best:
    best = s
    goal = name
  if goal: f.target = goal
 if not nodes.has(goal) or goal in f.tech: return found
 if not begun(f, goal):
  if not status(sim, f, goal, ctx)[0]: return found
  begin(sim, f, goal)
 # Science left over from one discovery goes to the next.
 f.study[goal] += output(sim, f) + f.get("knowledge", 0.0)
 f.knowledge = 0.0
 if done(f, goal) >= 0.999:
  f.knowledge = minf(output(sim, f), maxf(0.0, f.study[goal] + f.get("progress", {}).get(goal, 0.0) / 6.0 * price(goal) - price(goal)))
  grant(f, goal)
  found.append(goal)
 return found

## The whole tree on one page. Every age is a lane, every requirement of the same age moves a card right, and every
## card hangs on its first requirement. A branch is one straight line of cards from where it parts to its end. The only
## turn a line makes is where a new branch parts, no two lines cross, and all of them keep to the same even rows.
const CARD = 48.0
const COLUMN = 184.0
const GAP = 36.0
const TOP = 42.0
const ROW = 52.0
const ROWS = 19
var chart = {}

func layout():
 if chart: return chart
 var column = {}
 var lanes = []
 var wide = 0
 for age in nodes[order[-1]].age + 1:
  var width = stand(age, wide, column)
  lanes.append([age, wide * COLUMN + GAP * age, width * COLUMN + GAP])
  wide += width
 var x_of = {}
 for name in order: x_of[name] = (column[name] + 0.5) * COLUMN + GAP * (nodes[name].age + 0.5) - CARD * 0.5
 var kids = {}
 for name in order: kids[name] = []
 for name in order: if nodes[name].needs: kids[nodes[name].needs[0]].append(name)
 var forks = {}
 for name in order: forks[name] = fork(name, kids, column)
 # Each branch goes by the name of its first card.
 var branch = {}
 for name in order:
  branch.get_or_add(name, name)
  if forks[name][1]: branch[forks[name][1]] = branch[name]
 var level = settle(holds(rows(forks), branch, column), branch)
 var pos = {}
 var low = 0.0
 for name in order:
  pos[name] = Vector2(x_of[name], TOP + level[branch[name]] * ROW)
  low = maxf(low, pos[name].y + bottom(name) + 4)
 chart = {"pos": pos, "lanes": lanes, "paths": paths_of(column, pos), "size": Vector2(lanes[-1][1] + lanes[-1][2], low)}
 return chart

## Gives the discoveries of one age their columns, from "edge" on. Returns how many columns the age takes.
func stand(age, edge, column):
 var last = edge
 for name in order:
  if nodes[name].age != age: continue
  column[name] = edge
  for d in nodes[name].needs: if nodes[d].age == age: column[name] = maxi(column[name], column[d] + 1)
  column[name] += Data.LATER.get(name, 0)
  last = maxi(last, column[name])
 return last - edge + 1

## What parts from a card upward, what goes straight on ("" at the end of a branch) and what parts downward. Where
## Data.FORKS does not tell, the one that comes last in time goes straight on and the others part downward.
func fork(name, kids, column):
 var set_ = Data.FORKS.get(name, [[], "", []])
 var rest = kids[name].filter(func(k): return k not in set_[0] and k != set_[1] and k not in set_[2])
 var on = set_[1]
 if on == "" and rest:
  on = rest.reduce(func(a, b): return b if column[b] > column[a] else a)
  rest.erase(on)
 return [set_[0], on, set_[2] + rest]

## Every discovery in the order in which it lies on the page, from top to bottom.
func rows(forks):
 var out = []
 var walk = func(name, again):
  for k in forks[name][0]: again.call(k, again)
  out.append(name)
  if forks[name][1]: again.call(forks[name][1], again)
  for k in forks[name][2]: again.call(k, again)
 walk.call(order[0], walk)
 return out

## Where a card with its name ends, measured from its top. A long name takes two lines.
func bottom(name): return CARD + (49.0 if name.length() > 23 else 25.0)

## How many rows each branch has to lie below the others: {branch: {branch above: distance}}, in order from the top.
func holds(bands, branch, column):
 var over = {}
 var above = {}
 for name in bands:
  over.get_or_add(branch[name], {})
  for c in range(column[nodes[name].needs[0]] + 1 if nodes[name].needs else 0, column[name] + 1):
   if above.has(c) and branch[above[c]] != branch[name]:
    var up = above[c]
    # A card right below another card needs a free row for the name between them, and so does a name of two lines.
    var room = 2 if column[up] == c and (column[name] == c or bottom(up) > CARD + 25) else 1
    over[branch[name]][branch[up]] = maxi(over[branch[name]].get(branch[up], 0), room)
   above[c] = name
 return over

## The row of every branch: as near to the card it parts from, and to those that part from it, as its neighbours allow.
func settle(over, branch):
 var names = []
 var place = func(q, again):
  if q in names: return
  for a in over[q]: again.call(a, again)
  names.append(q)
 for q in over: place.call(q, place)
 var under = {}
 var near = {}
 for q in names:
  under[q] = {}
  near[q] = []
 for name in order:
  if branch[name] == name and nodes[name].needs:
   var from = branch[nodes[name].needs[0]]
   near[name].append(from)
   near[from].append(name)
 for q in over: for a in over[q]: under[a][q] = over[q][a]
 var y = {}
 for q in names:
  y[q] = 0
  for a in over[q]: y[q] = maxi(y[q], y[a] + over[q][a])
 var back = names.duplicate()
 back.reverse()
 for turn in 40:
  for way in [back, names]:
   for q in way:
    var least = 0
    var most = ROWS - 1
    for a in over[q]: least = maxi(least, y[a] + over[q][a])
    for b in under[q]: most = mini(most, y[b] - under[q][b])
    var want = 0.0
    for k in near[q]: want += float(y[k]) / near[q].size()
    y[q] = clampi(roundi(want), least, maxi(least, most))
 return y

## The line that leads to each card, corner by corner. It turns right behind the card it comes from, or not at all.
func paths_of(column, pos):
 # The ways out of each column that turn: {column: {[card, up or down]: [level of the card, highest, lowest]}}
 var turns = {}
 for name in order:
  if nodes[name].needs.is_empty(): continue
  var from = nodes[name].needs[0]
  var y = pos[from].y
  var to = pos[name].y
  if absf(to - y) < 0.5: continue
  var run = turns.get_or_add(column[from], {}).get_or_add([from, signf(to - y)], [y, y, y])
  run[1] = minf(run[1], to)
  run[2] = maxf(run[2], to)
 # Lines that turn in the same gap turn side by side. Of two that go down, the lower one turns first. Of two that go up,
 # the upper one does.
 var bend = {}
 for c in turns:
  var rank = {}
  for a in turns[c]:
   rank[a] = 0
   for b in turns[c]:
    var one = turns[c][a]
    var two = turns[c][b]
    if a[0] == b[0] or one[1] > two[2] + 4 or two[1] > one[2] + 4: continue
    if two[0] > one[0] if a[1] > 0 else two[0] < one[0]: rank[a] += 1
  var most = rank.values().max()
  # Both ways out of one card start at the same corner.
  for a in rank: bend[a[0]] = maxf(bend.get(a[0], -INF), pos[a[0]].x + (CARD + COLUMN) * 0.5 + (rank[a] - most * 0.5) * 9.0)
 var out = {}
 for name in order:
  if nodes[name].needs.is_empty(): continue
  var from = nodes[name].needs[0]
  var a = pos[from] + Vector2(CARD, CARD * 0.5)
  var b = pos[name] + Vector2(0, CARD * 0.5)
  out[name] = PackedVector2Array([a, b]) if absf(a.y - b.y) < 0.5 else PackedVector2Array([a, Vector2(bend[from], a.y), Vector2(bend[from], b.y), b])
 return out

func suggest(sim, f):
 var ctx = context(sim, f)
 var best = ""
 var score = INF
 for name in order:
  if name in f.tech: continue
  var st = status(sim, f, name, ctx)
  if not st[1]: continue
  var s = price(name) * (1.0 - done(f, name)) + (0.0 if st[2] else 9000.0)
  if name in sim.SPINE: s *= 0.6
  if s < score:
   score = s
   best = name
 return best

## Read unlocks from the same rules that gate production and missions.
func unlocks(sim, name):
 var out = []
 for table in [sim.UNITS,sim.BUILD,sim.RURAL,sim.GOVS,sim.POLICIES,sim.Projects.ROWS,sim.StarSystem.MISSIONS,sim.Galaxy.VOYAGES]:
  for item in table:
   if table[item][0] == name and not sim.Faiths.UNITS.has(item) and sim.Clans.teacher(item) < 0 and item != "Palace": out.append(item)
 for item in sim.REVEAL:
  if sim.REVEAL[item] == name: out.append(item)
 for table in [sim.Realms.STRUCTURES, sim.Realms.PROJECTS, sim.Doom.ARMS]:
  for item in table:
   if table[item][1] == name and item not in out: out.append(item)
 for item in sim.Armada.CRAFT: if sim.Armada.CRAFT[item][0] == name and item not in out: out.append(item)
 for item in sim.Works.INFRA:
  if sim.Works.INFRA[item].get("tech", "") == name and item not in out: out.append(item)
 if name == "Currency": out.append_array(["Treasury", "Buy production", "Buy territory"])
 if name == "Fiat Currency": out.push_front("National currency")
 if name == "Cryptocurrency": out.push_front("World coin")
 if name == "Fire": out.push_front("Camp")
 if name == "Language": out.push_front("Traditions")
 if name == "Agriculture": out.push_front("Village")
 return out

## Discoveries that list this one as a prerequisite.
func leads_to(name):
 return order.filter(func(k): return name in nodes[k].needs)

## The age a people has reached: that of its furthest discovery. The first one learned from an age opens it.
func age_of(_sim, f):
 var age = 0
 for k in f.tech: if nodes.has(k): age = maxi(age, nodes[k].age)
 return age

func explain(sim, f, name, ctx):
 var n = nodes[name]
 var lines = []
 for x in n.needs: lines.append([x in f.tech, "Know " + x])
 for i in reqs[name].size():
  var parts = []
  var ok = true
  for c in reqs[name][i]:
   ok = ok and clause_met(sim, f, ctx, c)
   parts.append(describe(c))
  lines.append([ok, ("" if i == 0 else "Or: ") + ", ".join(parts)])
 var w = f.get("wait", {}).get(name, 0)
 if not reqs[name].is_empty() and w > 0 and not requirement_met(sim, f, ctx, name): lines.append([false, "Substitutes found in %d turns" % (WAIVE - w)])
 return lines
