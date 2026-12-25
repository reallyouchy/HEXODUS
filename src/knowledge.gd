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

func migrate(f):
 var known = []
 for old in f.tech:
  var name = Data.LEGACY.get(old, old)
  if nodes.has(name) and name not in known: known.append(name)
	# Restore the primary path so previously learned discoveries remain connected.
 for i in range(order.size() - 1, -1, -1):
  var name = order[i]
  if name in known and nodes[name].needs:
   var parent = nodes[name].needs[0]
   if parent not in known: known.append(parent)
 f.tech = known
 for field in ["wait", "progress", "study"]:
  var values = {}
  for old in f.get(field, {}):
   var key = Data.LEGACY.get(old, old)
   if nodes.has(key) and key not in known:
    values[key] = max(values.get(key, 0), f[field][old])
  f[field] = values
 f.target = Data.LEGACY.get(f.target, f.target)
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
  "a": return {"forage": "Hunt or gather where there is food", "kill": "Bring down a wild animal", "shore": "Hunt or gather by a river, a wetland or the coast", "gather": "Gather", "hunt": "Hunt", "build": "Complete builds", "harvest": "Harvest", "worship": "Worship", "sow": "Sow fields", "farm": "Improve fields", "battle": "Fight battles", "voyage": "Make sea voyages", "trade": "Trade along routes"}.get(p[1], p[1].capitalize()) + (" once" if n == 1 else " %d times" % n)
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
const STEP = [4, 7, 14, 28, 52, 92, 150, 240, 380, 560, 900, 1700, 3000, 4800, 7500]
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

## The whole forest, from the first hunt to the last star. Same-age requirements move the child right,
## while only the primary parent determines its vertical position.
const COLUMN = 184.0
const ROW = 120.0
const GAP = 36.0

func earlier(a, b):
 var x = nodes[a]
 var y = nodes[b]
 if x.branch != y.branch: return x.branch == "Science"
 if x.age != y.age: return x.age < y.age
 return a.naturalnocasecmp_to(b) < 0

## Branches side by side, each moved down until it clears the ones above it in every column they share.
func pack(names, from, kids, column):
 var out = {"rows": {}, "low": {}, "high": {}, "heads": []}
 for name in names:
  var one = pack(kids[name], column[name], kids, column)
  var y = (one.heads[0] + one.heads[-1]) * 0.5 if one.heads else 0.0
  one.rows[name] = y
  # The line that leads to it takes room as well.
  for c in range(from + 1, column[name] + 1):
   one.low[c] = y
   one.high[c] = y
  var shift = 0.0 if out.heads.is_empty() else -INF
  for c in one.low: if out.high.has(c): shift = maxf(shift, out.high[c] + 1.0 - one.low[c])
  if shift == -INF: shift = 0.0
  for n in one.rows: out.rows[n] = one.rows[n] + shift
  for c in one.low:
   out.low[c] = minf(out.low.get(c, INF), one.low[c] + shift)
   out.high[c] = maxf(out.high.get(c, -INF), one.high[c] + shift)
  out.heads.append(y + shift)
 return out

func layout(_known = []):
 var kids = {}
 var roots = []
 var sub = {}
 var widths = {}
 for name in order:
  var n = nodes[name]
  var parent = n.needs[0] if n.needs else ""
  kids[name] = []
  if kids.has(parent): kids[parent].append(name)
  else: roots.append(name)
  var depth = 0
  for dep in n.needs:
   if sub.has(dep) and nodes[dep].age == n.age: depth = maxi(depth, sub[dep] + 1)
  sub[name] = depth
  widths[n.age] = maxi(widths.get(n.age, 0), depth + 1)
 var starts = {}
 var lanes = []
 var x = 0.0
 for age in widths:
  starts[age] = x
  var width = widths[age] * COLUMN + GAP
  lanes.append([age, x, width])
  x += width
 # Every branch is drawn as close to its neighbours as its own outline allows, column by column.
 var first = {}
 var sum = 0
 for age in widths:
  first[age] = sum
  sum += widths[age]
 var column = {}
 for name in sub: column[name] = first[nodes[name].age] + sub[name]
 roots.sort_custom(earlier)
 var forest = pack(roots, -1, kids, column)
 var rows = forest.rows
 var top = rows.values().min()
 for name in rows: rows[name] -= top
 var count = rows.values().max() + 1.0
 var pos = {}
 for name in sub:
  pos[name] = Vector2(starts[nodes[name].age] + GAP / 2.0 + (sub[name] + 0.5) * COLUMN - 32, 52 + ROW * rows[name])
 return {"pos": pos, "lanes": lanes, "size": Vector2(x, 48 + ROW * count)}

## The discovery a card points on to: one that grows straight from it when there is one, otherwise any that asks for it.
func onward(name):
 for k in order: if nodes[k].needs and nodes[k].needs[0] == name: return k
 var next = leads_to(name)
 return next[0] if next else ""

## One age by itself: columns by what builds on what, no more than five discoveries tall. Where the first
## requirement or the one it leads to has no line on the page, "near" names it: [name, place, card, onward?].
const TIER = 142.0
func page(age):
 var sub = {}
 var columns = {}
 for name in order:
  if nodes[name].age != age: continue
  var depth = 0
  for dep in nodes[name].needs: if sub.has(dep): depth = maxi(depth, sub[dep] + 1)
  sub[name] = depth
  if not columns.has(depth): columns[depth] = []
  columns[depth].append(name)
 var pos = {}
 var at = {}
 var x = 0
 var most = 1
 for depth in columns: most = maxi(most, mini(5, columns[depth].size()))
 for depth in columns.size():
  var list = columns[depth]
  # Each stands as near as it can to what it grew from.
  var pull = {}
  for i in list.size():
   var from = nodes[list[i]].needs.filter(func(k): return at.has(k)).map(func(k): return at[k])
   pull[list[i]] = from.reduce(func(a, b): return a + b, 0.0) / from.size() if from else i * most / float(list.size())
  var files = ceili(list.size() / 5.0)
  var tall = ceili(list.size() / float(files))
  # Whatever has a line back stands to the left of its column and whatever has a line on to the right, so lines run clear.
  var lean = {}
  for name in list: lean[name] = int(columns.has(depth + 1) and columns[depth + 1].any(func(o): return nodes[o].needs[0] == name)) - int(nodes[name].needs.size() > 0 and at.has(nodes[name].needs[0]))
  list.sort_custom(func(a, b): return lean[a] < lean[b] or lean[a] == lean[b] and pull[a] < pull[b])
  var shelves = []
  for i in files:
   var shelf = list.slice(i * tall, (i + 1) * tall)
   shelf.sort_custom(func(a, b): return pull[a] < pull[b])
   shelves.append_array(shelf)
  list = shelves
  for i in list.size():
   var row = i % tall + (most - tall) * 0.5
   at[list[i]] = row
   pos[list[i]] = Vector2(GAP / 2.0 + (x + int(i / float(tall)) + 0.5) * COLUMN - 32, 62 + TIER * row)
  x += files
 var near = []
 for name in pos:
  var from = nodes[name].needs[0] if nodes[name].needs else ""
  if from and not pos.has(from): near.append([from, pos[name], name, false])
  var next = onward(name)
  if next and not pos.keys().any(func(o): return nodes[o].needs and nodes[o].needs[0] == name): near.append([next, pos[name], name, true])
 return {"pos": pos, "near": near, "lanes": [[age, 0.0, x * COLUMN + GAP]], "size": Vector2(x * COLUMN + GAP, 56 + TIER * most)}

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

## The age a people has reached: its keystone discovery plus most of the knowledge before it.
func age_of(sim, f):
 var age = 0
 for a in range(1, sim.SPINE.size()):
  if sim.SPINE[a] not in f.tech: break
  var total = 0
  var known = 0
  for k in order:
   if nodes[k].age < a:
    total += 1
    if k in f.tech: known += 1
  if known < total * 0.6: break
  age = a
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
