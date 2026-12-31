extends RefCounted
const Gifts = preload("res://src/gifts.gd")
const Sparks = preload("res://src/sparks.gd")
## Discoveries emerge from what a people does, owns and already knows. There is no universal
## science pool: each discovery within reach advances from its own branch's practical activity,
## the institutions that train specialists, and the discovery that belongs to it (sparks.gd).
##
const Data = preload("res://src/discoveries.gd")
var nodes = {}
var reqs = {}
const WAIVE = 24
const FIXED = {"Hunting & Gathering": [], "Stone Tools": [], "Fire": [["a:forage:1"], ["a:kill:1"]], "Language": [["q:2"]]}
var order = []

func _init():
 for row in Data.ROWS:
  var name = row[0]
  var ways = []
  if row[4]:
   for alt in row[4].split("/"):
    ways.append(Array(alt.strip_edges().split(";")))
  var effect = ["", 0]
  if row[5]:
   var parts = row[5].split(":")
   effect = [parts[0], int(parts[1])]
  nodes[name] = {"name": name, "age": row[1], "needs": row[2], "opens": Gifts.plus(row[3], "TECHS", name), "ways": ways, "effect": effect, "icon": row[6]}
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
 Sparks.migrate(f)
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
  "k": return "%d technologies known" % n
 return clause

## Snapshot of what a player can draw on this turn.
func context(sim, f):
 var reach = {}
 for town in sim.towns(f.id):
  for i in sim.territory(town): reach[i] = true
 for u in sim.troops(f.id):
  for j in sim.world.patch(u.at, 1): reach[j] = true
 var towns = sim.towns(f.id)
 var ctx = {"reach": reach, "towns": towns, "pop": 0, "stage": 0, "built": {}, "coast": false, "river": false, "units": {}, "arms": {}, "improved": {}, "res": {}, "terrain": {}, "scholars": 0.0}
 for c in towns:
  ctx.pop += c.pop
  ctx.stage = max(ctx.stage, sim.stage(c))
  for b in c.built: ctx.built[b] = ctx.built.get(b, 0) + 1
  if sim.shore(c) >= 0: ctx.coast = true
  if sim.world.tiles[c.at].river >= 0 or sim.world.tiles[c.at].adj.any(func(a): return sim.world.tiles[a].river == c.at): ctx.river = true
 for u in sim.troops(f.id):
  ctx.units[u.kind] = true
  ctx.units[sim.UNITS[u.kind][7]] = true
  var arm = sim.Warfare.arm(u.kind)
  ctx.arms[arm] = ctx.arms.get(arm, 0) + 1
 for i in reach:
  var t = sim.world.tiles[i]
  if t.res: ctx.res[t.res] = true
  if t.improvement and t.owner == f.id: ctx.improved[t.improvement] = ctx.improved.get(t.improvement, 0) + 1
  for k in sim.Planet.sources(t):ctx.res[k]=true
  for k in [t.kind, t.bio, t.get("form", "")]:
   if k: ctx.terrain[k] = true
  if t.bio in sim.Planet.WETLANDS or t.river >= 0: ctx.terrain["Wetland"] = true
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

## No people runs two ages ahead of itself: a discovery opens only once everything from the age before the last is known.
var gates = {}
## The first age this people has not finished.
func unfinished(f):
 var known = gates.get(f.id)
 if known and known[0] == f.tech.size() and known[1] == (f.tech.back() if f.tech else null): return known[2]
 var left = {}
 for name in order: if name not in f.tech: left[nodes[name].age] = true
 var first = 0
 while first <= nodes[order[-1]].age and not left.has(first): first += 1
 gates[f.id] = [f.tech.size(), f.tech.back() if f.tech else null, first]
 return first
func open(f, name): return nodes[name].age - 2 < unfinished(f)
## The age that has to be finished before this one opens, or -1 for the first two.
func gate_age(name): return nodes[name].age - 2 if nodes[name].age >= 2 else -1

## Everything still to learn on the way to a discovery, itself last, in an order that can be followed: its requirements,
## and all of the older ages that have to be finished before its own opens.
## Of those that could be begun next, the cheapest always comes first.
func road_to(f, name, out = []):
 var left = {}
 gather_road(f, name, out, left)
 while left:
  var low = left.keys().reduce(func(a, k): return mini(a, nodes[k].age), 99)
  var next = ""
  for k in left:
   if gate_age(k) >= low or nodes[k].needs.any(func(d): return left.has(d)): continue
   if next == "" or price(k) < price(next) or price(k) == price(next) and order.find(k) < order.find(next): next = k
  if next == "": next = left.keys()[0]
  left.erase(next)
  out.append(next)
 return out
func gather_road(f, name, done_, left):
 if name in f.tech or name in done_ or left.has(name) or not nodes.has(name): return
 left[name] = true
 for k in nodes[name].needs: gather_road(f, k, done_, left)
 var gate = gate_age(name)
 if gate >= unfinished(f): for k in order: if nodes[k].age <= gate: gather_road(f, k, done_, left)
## The same for everything a people has queued, one after the other.
func itinerary(f):
 var out = []
 for name in f.get("ahead", []): road_to(f, name, out)
 return out
## The next step on that road: the first that can be studied now, or else the first that only waits for its requirement.
func next_step(sim, f):
 var ctx = context(sim, f)
 var wait = ""
 for name in itinerary(f):
  var st = status(sim, f, name, ctx)
  if st[0]: return name
  if st[1] and wait == "": wait = name
 return wait

## [known, all] of an age.
func tally(f, age):
 var all = order.filter(func(k): return nodes[k].age == age)
 return [all.filter(func(k): return k in f.tech).size(), all.size()]

## [ready to learn, prerequisites met and the age open, requirement met]
func status(sim, f, name, ctx):
 var pre = open(f, name) and nodes[name].needs.all(func(x): return x in f.tech)
 var req = requirement_met(sim, f, ctx, name)
 return [pre and req and name not in f.tech, pre, req]

func requirement_met(sim, f, ctx, name):
 if reqs[name].is_empty(): return true
 if f.get("wait", {}).get(name, 0) >= WAIVE: return true
 for way in reqs[name]:
  if way.all(func(c): return clause_met(sim, f, ctx, c)): return true
 return false

func cost_text(name): return "%d science" % price(name)

## What a discovery costs in science, and nothing else. A capable people spends most of an age's years on that age.
const EARLY = {"Hunting & Gathering": 3, "Stone Tools": 6, "Fire": 8}
const STEP = [12, 26, 60, 130, 230, 1400, 3000, 4600, 5200, 5400, 5600, 5800, 6000, 8000, 10000]
## However rich in schools a people is, a discovery of each age takes at least this many turns.
const LEAST = [5, 7, 9, 5, 3.5, 4.5, 6, 7, 4.5, 4, 2.3, 2.6, 2.2, 4.5, 8]
## The stories of the scenarios keep a quicker pace of their own, so that their quests can be met in their time.
const STORY = {"early": {"Hunting & Gathering": 3, "Stone Tools": 4, "Fire": 5},
 "step": [7, 15, 27, 48, 130, 330, 700, 1100, 1500, 2400, 3600, 6000, 9000, 14000, 24000], "least": [2, 3, 4, 4, 4, 5, 5, 6, 5, 5, 4, 4, 4, 5, 6]}
## The numbers are for a game of 600 turns, 40 to an age: a people that learns as fast as it can fills nine tenths of them. A shorter or longer one keeps the same share of its turns for every age.
func least(sim, name): return maxf(1.0, (STORY.least if sim.told() else LEAST)[clampi(nodes[name].age, 0, LEAST.size() - 1)] * sim.breadth() / float(sim.speed) * haste(sim, name)) if not EARLY.has(name) else 1.0

## Nobody outruns their time by much. A discovery of an age that the calendar has not come to takes longer the further off that
## age still is: LEAD turns ahead cost nothing, and every SLOW turns beyond that add the usual time once more.
const LEAD = 10.0
const SLOW = 5.0
## The turn on which the calendar comes to the age of a discovery, or 0 where the world keeps another calendar.
func due(sim, name): return 0 if sim.Scenario.on(sim) else sim.age_opens(nodes[name].age)
func haste(sim, name, at = -1):
 var scale = sim.breadth() / float(sim.speed)
 return 1.0 + maxf(0.0, due(sim, name) - (sim.turn if at < 0 else at) - LEAD * scale) / (SLOW * scale)
## A flash of insight, from a great scientist or a lucky find, finishes what lies nearest in its own time. Of a discovery whose
## time has not come it can only give half. Returns whether it is finished.
func inspire(sim, f, name):
 var whole = haste(sim, name) <= 1.5
 f.progress[name] = 6.0 if whole else minf(6.0, f.progress.get(name, 0.0) + 3.0)
 return whole
func nearest(sim, f):
 var aim = f.get("target", "")
 return aim if aim and aim not in f.tech and haste(sim, aim) <= 1.5 else suggest(sim, f)
## Ideas from others alone, a find and a theft say, can add up to a whole technology. It then waits until its time is near.
func early(sim, f, name): return f.get("progress", {}).get(name, 0.0) >= 5.99 and haste(sim, name) > 1.5
func ripe(sim, name): return ceili(due(sim, name) - (LEAD + 0.5 * SLOW) * sim.breadth() / float(sim.speed))
## What the menus say of it, or "" when its time has come.
func early_words(sim, name):
 var n = haste(sim, name)
 if name not in sim.p.tech and early(sim, sim.p, name): return "Worked out, but ahead of its time   ·   in use from turn %d" % ripe(sim, name)
 return "" if n <= 1.01 or name in sim.p.tech else "Ahead of its time   ·   takes %.1f times as long, less each turn until turn %d" % [n, due(sim, name) - LEAD * sim.breadth() / float(sim.speed)]
func price(name):
 var sim = keeper.get_ref() if keeper else null
 var told = sim != null and sim.told()
 if EARLY.has(name): return (STORY.early if told else EARLY)[name]
 var n = nodes[name]
 # A shorter or longer game asks for less or more, so that every age keeps its share of the turns.
 var long = sim.breadth() if sim and sim.options.get("even", false) and not told else 1.0
 return roundi((STORY.step if told else STEP)[clampi(n.age, 0, STEP.size() - 1)] * long * (1.0 + 0.06 * maxi(0, n.needs.size() - 1)))

## Science a people makes each turn: one for every resident, and more from schools, specialists, gifts and trade.
func output(sim, f):
 var total = 0.0
 for c in sim.towns(f.id): total += maxf(0.0, sim.income(c)[2])
 if "Lunar port" in f.projects: total += 15
 if "Technological Singularity" in f.tech: total += 25
 # A band without a home still learns something every season.
 return maxf(1.0, total) * sim.speed

## How much of it is done, from 0 to 1. Half of it can come from the discovery that belongs to it.
func done(f, name): return clampf(f.get("study", {}).get(name, 0.0) / price(name) + f.get("progress", {}).get(name, 0.0) / 6.0, 0.0, 1.0)
func begun(f, name): return f.get("study", {}).has(name)
func turns(sim, f, name):
 if early(sim, f, name): return maxi(1, ripe(sim, name) - sim.turn)
 if haste(sim, name) <= 1.0: return maxi(1, ceili((1.0 - done(f, name)) * price(name) / pace(sim, f, name) - 0.001))
 # Each turn that passes brings its time nearer, so the days are counted one by one.
 var left = (1.0 - done(f, name)) * price(name)
 var made = output(sim, f)
 var usual = price(name) / least(sim, name) * haste(sim, name)
 var n = 0
 while left > 0.001 and n < 480:
  left -= minf(made, usual / haste(sim, name, sim.turn + n)) * sim.Creeds.learns(sim, f, name)
  n += 1
 return maxi(1, n)
## The science that can go into it in one turn.
func pace(sim, f, name): return minf(output(sim, f), price(name) / least(sim, name)) * sim.Creeds.learns(sim, f, name)

## Open the books on a discovery. What has been learned of it is kept, however often the goal changes.
func begin(_sim, f, name):
 if begun(f, name): return
 if not f.has("study"): f.study = {}
 f.study[name] = 0.0

## Projects, preachers and hard lessons help the scholars along, counted in the six parts of a technology. The help waits its
## turn: it speeds a technology up by half at most, however many cities send it.
const HELP = 6.0
func help(f, n): f.aid = minf(HELP, f.get("aid", 0.0) + n)
func helped(sim, f, name):
 var n = minf(f.get("aid", 0.0), 3.0 / least(sim, name))
 if n <= 0.0: return
 f.aid -= n
 f.progress[name] = minf(6.0, f.progress.get(name, 0.0) + n)

## How near the word of its discovery is, from peoples who know it already, from 0 to 1.
func contact(f, name): return 0.0 if Sparks.made(f, name) else clampf(f.get("contact", {}).get(name, 0.0) / Sparks.FULL, 0.0, 1.0)
func share_of(sim, f, name): return pace(sim, f, name) / price(name) * 100.0

func grant(f, name):
 if name in f.tech: return
 f.tech.append(name)
 for field in ["progress", "wait", "study", "contact"]: f.get(field, {}).erase(name)

## One turn of learning. Each people studies one discovery at a time, with all the science its cities make. Rivals
## choose for themselves; a human's goal begins by itself once its requirement is met. Returns names learned this turn.
func advance(sim, f):
 var ctx = context(sim, f)
 if not f.has("progress"): f.progress = {}
 if not f.has("wait"): f.wait = {}
 if not f.has("study"): f.study = {}
 var found = []
 for k in f.progress.keys():
  if k not in f.tech and nodes.has(k) and done(f, k) >= 0.999 and not early(sim, f, k) and open(f, k) and nodes[k].needs.all(func(x): return x in f.tech):
   grant(f, k)
   found.append(k)
 for name in order:
  if name in f.tech or begun(f, name): continue
  if nodes[name].needs.all(func(x): return x in f.tech) and not requirement_met(sim, f, ctx, name): f.wait[name] = f.wait.get(name, 0) + 1
 var goal = f.get("target", "")
 # A campaign from before the ages had gates may be in the middle of something that is closed now. It waits its turn.
 # Neither do scholars wait idly for one that is worked out before its time.
 if nodes.has(goal) and goal not in f.tech and (not open(f, goal) and begun(f, goal) or early(sim, f, goal)):
  goal = suggest(sim, f)
  f.target = goal
 if f.id >= sim.humans and not (begun(f, goal) and goal not in f.tech):
  goal = ""
  var best = INF
  for name in order:
   if name in f.tech or early(sim, f, name) or not status(sim, f, name, ctx)[0]: continue
   var s = price(name) * (1.0 - done(f, name)) * haste(sim, name) * (0.7 if name in sim.SPINE else 1.0)
   if s < best:
    best = s
    goal = name
  if goal: f.target = goal
 if not nodes.has(goal) or goal in f.tech: return found
 if not begun(f, goal):
  if not status(sim, f, goal, ctx)[0]: return found
  begin(sim, f, goal)
 # What scholars cannot use at once goes over to the next turn, up to a turn's worth.
 var pool = output(sim, f) + f.get("knowledge", 0.0)
 var used = minf(pool, price(goal) / least(sim, goal))
 f.study[goal] += used * sim.Creeds.learns(sim, f, goal)
 helped(sim, f, goal)
 f.knowledge = minf(output(sim, f), pool - used)
 if done(f, goal) >= 0.999:
  grant(f, goal)
  found.append(goal)
 return found

## The whole tree on one page, as a dendrogram. Every card hangs on its first requirement. Each branch that ends has a
## row of its own, a card that several branches part from stands in the middle of them, and rows and columns are evenly
## spaced. So a line is straight until branches part, and no two lines cross.
const CARD = 52.0
const COLUMN = 184.0
const ROW = 90.0
const TOP = 26.0
var chart = {}

func layout():
 if chart: return chart
 var column = {}
 var lanes = []
 var wide = 0
 for age in nodes[order[-1]].age + 1:
  var last = wide
  for name in order:
   if nodes[name].age != age: continue
   # Every requirement of the same age moves a card right.
   column[name] = wide
   for d in nodes[name].needs: if nodes[d].age == age: column[name] = maxi(column[name], column[d] + 1)
   last = maxi(last, column[name])
  lanes.append([age, wide * COLUMN, (last - wide + 1) * COLUMN])
  wide = last + 1
 var row = {}
 var ends = rows(order[0], row, 0)
 var pos = {}
 for name in order: pos[name] = Vector2((column[name] + 0.5) * COLUMN - CARD * 0.5, TOP + row[name] * ROW)
 var paths = {}
 for name in order:
  if nodes[name].needs.is_empty(): continue
  var from = pos[nodes[name].needs[0]] + Vector2(CARD, CARD * 0.5)
  var to = pos[name] + Vector2(0, CARD * 0.5)
  # Branches part halfway to the next column.
  var x = from.x + (COLUMN - CARD) * 0.5
  paths[name] = PackedVector2Array([from, to]) if is_equal_approx(from.y, to.y) else PackedVector2Array([from, Vector2(x, from.y), Vector2(x, to.y), to])
 chart = {"pos": pos, "lanes": lanes, "paths": paths, "size": Vector2(wide * COLUMN, TOP + ends * ROW)}
 return chart

## The straight way between two cards, from edge to edge.
func straight(src, name):
 var half = Vector2.ONE * CARD * 0.5
 var from = chart.pos[src] + half
 var to = chart.pos[name] + half
 var way = (to - from).normalized() * CARD * 0.5 / maxf(absf((to - from).normalized().x), absf((to - from).normalized().y))
 return dots([from + way, to - way])

## A line as short dashes, two points for each.
func dots(way):
 var out = PackedVector2Array()
 for i in way.size() - 1:
  var far = way[i].distance_to(way[i + 1])
  var n = roundi(far / 9.0)
  for j in n:
   out.append(way[i].lerp(way[i + 1], float(j) / n))
   out.append(way[i].lerp(way[i + 1], (j + 0.45) / n))
 return out

## Gives "name" and all that grows from it their rows, from "next" on. Returns the first row that is still free.
func rows(name, row, next):
 var kids = Data.FORKS.get(name, []).duplicate()
 for k in order: if k not in kids and nodes[k].needs and nodes[k].needs[0] == name: kids.append(k)
 if kids.is_empty():
  row[name] = float(next)
  return next + 1
 for k in kids: next = rows(k, row, next)
 row[name] = (row[kids[0]] + row[kids[-1]]) * 0.5
 # With a branch about in the middle, the card stands level with it.
 for k in kids: if absf(row[k] - row[name]) <= 0.5 and kids.size() > 2: row[name] = row[k]
 return next

## Where a card with its name ends, measured from its top. A long name takes two lines.
func bottom(name): return CARD + (49.0 if name.length() > 23 else 25.0)

func suggest(sim, f):
 var ctx = context(sim, f)
 var best = ""
 var score = INF
 for name in order:
  if name in f.tech or early(sim, f, name): continue
  var st = status(sim, f, name, ctx)
  if not st[1]: continue
  var s = price(name) * (1.0 - done(f, name)) * haste(sim, name) + (0.0 if st[2] else 9000.0)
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
 if name == sim.Siege.DRILL: out.push_front("Unit divisions")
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
 var gate = gate_age(name)
 if gate >= 0:
  var have = tally(f, gate)
  lines.append([open(f, name), "The whole %s Age known" % sim.AGES[gate] if have[0] == have[1] else "Know the whole %s Age   ·   %d of %d" % [sim.AGES[gate], have[0], have[1]]])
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
