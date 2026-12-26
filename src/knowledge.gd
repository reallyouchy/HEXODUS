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
## card hangs on its first requirement, so that each branch (medicine, mathematics, art, faith) runs on as a band of its
## own and no two branches cross. A line that only passes a column needs far less height than a card.
const COLUMN = 184.0
const GAP = 36.0
const STACK = 3
const TOP = 52.0
const TALL = 996.0
const LINE = 10.0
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
 for name in order: x_of[column[name]] = (column[name] + 0.5) * COLUMN + GAP * (nodes[name].age + 0.5) - 32
 var bands = branches(column)
 # What stands in each column, from top to bottom: the cards, and the lines on their way to a later column.
 var stacks = []
 for c in wide: stacks.append([])
 for name in bands: for c in range(column[nodes[name].needs[0]] + 1 if nodes[name].needs else 0, column[name] + 1): stacks[c].append(name)
 var bends = fit_bands(bands, stacks, column)
 var level = settle_bands(bands, stacks, column, bends)
 var pos = {}
 var low = 0.0
 for name in order:
  pos[name] = Vector2(x_of[column[name]], TOP + level[name][column[name]])
  low = maxf(low, pos[name].y + bottom(name) + 6)
 chart = {"pos": pos, "lanes": lanes, "paths": paths_of(bands, column, level, x_of), "size": Vector2(lanes[-1][1] + lanes[-1][2], low)}
 return chart

## Gives the discoveries of one age their columns, from "edge" on, those with the longest way still to go first.
## Returns how many columns the age takes.
func stand(age, edge, column):
 var own = order.filter(func(k): return nodes[k].age == age)
 var ahead = {}
 for i in range(own.size() - 1, -1, -1):
  ahead[own[i]] = 0
  for k in own: if own[i] in nodes[k].needs: ahead[own[i]] = maxi(ahead[own[i]], ahead[k] + 1)
 var at = edge
 while own:
  var ready = own.filter(func(k): return nodes[k].needs.all(func(d): return nodes[d].age < age or column.get(d, at) < at))
  ready.sort_custom(func(a, b): return ahead[a] > ahead[b] if ahead[a] != ahead[b] else order.find(a) < order.find(b))
  for k in ready.slice(0, STACK):
   column[k] = at
   own.erase(k)
  at += 1
 return at - edge

## Every discovery in the order in which the branches lie on the page, from top to bottom. The branch that reaches
## furthest goes straight on from its parent; Data.FORKS tells which of the others part from it upward and which downward.
func branches(column):
 var kids = {}
 for name in order: kids[name] = []
 for name in order: if nodes[name].needs: kids[nodes[name].needs[0]].append(name)
 var reach = {}
 var size = {}
 for i in range(order.size() - 1, -1, -1):
  var name = order[i]
  reach[name] = column[name]
  size[name] = 1
  for k in kids[name]:
   reach[name] = maxi(reach[name], reach[k])
   size[name] += size[k]
 var out = []
 var walk = func(name, again):
  var row = Data.FORKS.get(name, []).filter(func(k): return k in kids[name])
  for k in kids[name]: if k not in row: row.append(k)
  var main = 0
  for i in row.size(): if reach[row[i]] > reach[row[main]] or reach[row[i]] == reach[row[main]] and size[row[i]] > size[row[main]]: main = i
  for i in main: again.call(row[i], again)
  out.append(name)
  for i in range(main, row.size()): again.call(row[i], again)
 walk.call(order[0], walk)
 return out

## Where a card with its name ends, measured from its top. A long name takes two lines.
func bottom(name): return 113.0 if name.length() > 23 else 89.0

## How far the level of "b" has to lie below that of "a" where both stand in column c.
func apart(a, b, c, column):
 var from = bottom(a) + 6.0 if column[a] == c else 32.0 + LINE
 return from if column[b] == c else from - 32.0

## The piece of a band that stands in column c. A band is one piece until it bends.
func piece(name, c, bends): return name + "|%d" % bends[name].filter(func(k): return k <= c).size()

## What each piece has to stay below: {piece: {piece above: [distance, column]}}, in order from the top.
func holds(bands, stacks, column, bends):
 var over = {}
 for name in bands: for i in bends[name].size() + 1: over[name + "|%d" % i] = {}
 for c in stacks.size():
  for i in range(1, stacks[c].size()):
   var a = piece(stacks[c][i - 1], c, bends)
   var b = piece(stacks[c][i], c, bends)
   var gap = apart(stacks[c][i - 1], stacks[c][i], c, column)
   if not over[b].has(a) or over[b][a][0] < gap: over[b][a] = [gap, c]
 return over

## Straight bands push one another down like stairs. While that makes the page too tall, the band that links two such
## steps over the widest stretch gets a bend. Returns the columns where each band changes its level.
func fit_bands(bands, stacks, column):
 var bends = {}
 for name in bands: bends[name] = []
 for turn in 200:
  var over = holds(bands, stacks, column, bends)
  var high = {}
  var deepest = ""
  for q in over:
   high[q] = 0.0
   for a in over[q]: high[q] = maxf(high[q], high[a] + over[q][a][0])
   if deepest == "" or high[q] + bottom(q.get_slice("|", 0)) > high[deepest] + bottom(deepest.get_slice("|", 0)): deepest = q
  if TOP + high[deepest] + bottom(deepest.get_slice("|", 0)) + 6 <= TALL: break
  var best = []
  var below = -1
  var q = deepest
  while over[q]:
   var next = ""
   for a in over[q]: if high[a] + over[q][a][0] == high[q]: next = a
   var above = over[q][next][1]
   if below >= 0 and above != below and (best.is_empty() or absi(above - below) > best[0]): best = [absi(above - below), q.get_slice("|", 0), (above + below + 1) / 2]
   below = above
   q = next
  if best.is_empty(): break
  bends[best[1]].append(best[2])
  bends[best[1]].sort()
 return bends

## The level of every band in every column. Each piece moves toward the one before it and the one after it until the
## lines run as straight as their neighbours allow.
func settle_bands(bands, stacks, column, bends):
 var over = holds(bands, stacks, column, bends)
 var under = {}
 for q in over: under[q] = {}
 for q in over: for a in over[q]: under[a][q] = over[q][a][0]
 var names = over.keys()
 var y = {}
 for q in names:
  y[q] = 0.0
  for a in over[q]: y[q] = maxf(y[q], y[a] + over[q][a][0])
 var before = {}
 var after = {}
 for name in bands:
  for i in range(1, bends[name].size() + 1): before[name + "|%d" % i] = name + "|%d" % (i - 1)
  if nodes[name].needs: before[name + "|0"] = piece(nodes[name].needs[0], column[nodes[name].needs[0]], bends)
 for q in before: after.get_or_add(before[q], []).append(q)
 var floor_ = TALL - TOP - 6
 var move = func(q, want):
  var least = 0.0
  var most = floor_ - bottom(q.get_slice("|", 0))
  for a in over[q]: least = maxf(least, y[a] + over[q][a][0])
  for b in under[q]: most = minf(most, y[b] - under[q][b])
  y[q] = clampf(want, least, maxf(least, most))
 var back = names.duplicate()
 back.reverse()
 for q in back: move.call(q, (y[q] + floor_) * 0.5)
 for turn in 40:
  for way in [names, back]:
   for q in way:
    var near = after.get(q, []).map(func(k): return y[k])
    near.sort()
    var ahead = (near[(near.size() - 1) / 2] + near[near.size() / 2]) * 0.5 if near else y[q]
    # First the page finds its shape, then lines are drawn straight from the left.
    if before.has(q): move.call(q, y[before[q]] if turn > 25 else (y[before[q]] + ahead) * 0.5)
    else: move.call(q, ahead)
 var level = {}
 for name in bands:
  level[name] = {}
  for c in range(column[nodes[name].needs[0]] + 1 if nodes[name].needs else 0, column[name] + 1): level[name][c] = y[piece(name, c, bends)]
 return level

## The line that leads to each card, corner by corner. Lines that turn in the same gap turn side by side.
func paths_of(bands, column, level, x_of):
 var gaps = {}
 for name in bands:
  if nodes[name].needs.is_empty(): continue
  var parent = nodes[name].needs[0]
  var y = level[parent][column[parent]]
  for c in range(column[parent] + 1, column[name] + 1):
   var to = level[name][c]
   if absf(to - y) > 0.5:
    var key = [parent if c == column[parent] + 1 else name, signf(to - y)]
    var run = gaps.get_or_add(c, {}).get_or_add(key, [y, y, y])
    run[1] = minf(run[1], to)
    run[2] = maxf(run[2], to)
   y = to
 # Of two lines that both go down, the lower one turns first. Of two that go up, the upper one does.
 var turns_at = {}
 for c in gaps:
  var keys = gaps[c].keys()
  var rank = {}
  for a in keys:
   rank[a] = 0
   for b in keys:
    if a[0] == b[0] or gaps[c][a][1] > gaps[c][b][2] + 4 or gaps[c][b][1] > gaps[c][a][2] + 4: continue
    if gaps[c][b][0] > gaps[c][a][0] if a[1] > 0 else gaps[c][b][0] < gaps[c][a][0]: rank[a] += 1
  var most = rank.values().max()
  # Both ways out of one card start at the same corner.
  for a in keys: turns_at[[c, a[0]]] = maxf(turns_at.get([c, a[0]], -INF), x_of[c] - 60.0 + (rank[a] - most * 0.5) * 11.0)
 var out = {}
 for name in bands:
  if nodes[name].needs.is_empty(): continue
  var parent = nodes[name].needs[0]
  var y = level[parent][column[parent]]
  var line = PackedVector2Array([Vector2(x_of[column[parent]] + 64, TOP + y + 32)])
  for c in range(column[parent] + 1, column[name] + 1):
   var to = level[name][c]
   if absf(to - y) > 0.5:
    var x = turns_at[[c, parent if c == column[parent] + 1 else name]]
    line.append_array([Vector2(x, TOP + y + 32), Vector2(x, TOP + to + 32)])
   y = to
  line.append(Vector2(x_of[column[name]], TOP + y + 32))
  out[name] = line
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
