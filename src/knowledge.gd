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
const STEP = [4, 7, 14, 28, 65, 92, 150, 240, 470, 560, 1600, 2540, 4440, 4800, 7600]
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

## The whole tree on one page. Every age is a lane, every requirement of the same age moves a card right, and no
## column holds more rows than the height of the window shows.
const COLUMN = 184.0
const ROW = 112.0
const GAP = 36.0
const ROWS = 8
const STACK = 5
var chart = {}

func layout():
 if chart: return chart
 var column = {}
 var lanes = []
 var edge = 0
 for age in nodes[order[-1]].age + 1:
  var width = stand(age, edge, column)
  lanes.append([age, edge * COLUMN + GAP * age, width * COLUMN + GAP])
  edge += width
 var stem = stems(column, edge)
 var row = settle_rows(column, stem, edge)
 var pos = {}
 for name in order: pos[name] = Vector2((column[name] + 0.5) * COLUMN + GAP * (nodes[name].age + 0.5) - 32, 52 + ROW * row[name])
 chart = {"pos": pos, "lanes": lanes, "stem": stem, "turn": turns_of(pos, stem), "size": Vector2(lanes[-1][1] + lanes[-1][2], 48 + ROW * ROWS)}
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

## The last column that the line out of each discovery has to reach.
func reach(column, stem):
 var far = {}
 for name in stem: far[stem[name]] = maxi(far.get(stem[name], 0), column[name])
 return far

func crowd(column, far, wide):
 var full = []
 full.resize(wide)
 full.fill(0)
 for name in column:
  full[column[name]] += 1
  for c in range(column[name] + 1, far.get(name, 0)): full[c] += 1
 return full

## The one requirement each card is joined to by a drawn line: the nearest, unless another keeps the columns emptier.
## Where lines and cards together still outgrow the rows, the longest line is left out. Its card names the requirement.
func stems(column, wide):
 var stem = {}
 for name in order:
  for d in nodes[name].needs: if not stem.has(name) or column[d] > column[stem[name]]: stem[name] = d
 var weigh = func():
  var sum = 0.0
  for n in crowd(column, reach(column, stem), wide): sum += pow(n, 4)
  for name in stem: sum += 0.01 * (column[name] - column[stem[name]]) + 3.0 * nodes[name].needs.find(stem[name])
  return sum
 var best = weigh.call()
 for sweep in 3:
  var before = best
  for name in stem:
   for d in nodes[name].needs:
    var old = stem[name]
    if d == old: continue
    stem[name] = d
    var sum = weigh.call()
    if sum < best - 0.000001: best = sum
    else: stem[name] = old
  if best == before: break
 while true:
  var far = reach(column, stem)
  var full = crowd(column, far, wide)
  var c = full.find_custom(func(n): return n > ROWS)
  if c < 0: return stem
  var longest = ""
  for p in far: if column[p] < c and far[p] > c and (longest == "" or far[p] - column[p] > far[longest] - column[longest]): longest = p
  if longest == "": return stem
  for name in stem.keys(): if stem[name] == longest and column[name] == far[longest]: stem.erase(name)

## Rows for the cards. A card and the line that runs on from it hold one row, which nothing else enters. Starting next
## to their requirements, cards trade places for as long as that makes the lines shorter or keeps them apart.
func settle_rows(column, stem, wide):
 var far = reach(column, stem)
 var cards = []
 var lines = []
 for c in wide:
  cards.append(order.filter(func(k): return column[k] == c))
  lines.append(order.filter(func(k): return column[k] < c and far.get(k, 0) > c))
 var row = {}
 for c in wide:
  var used = lines[c].map(func(k): return row[k])
  for name in cards[c]:
   var want = row[stem[name]] if stem.has(name) else ROWS / 2
   var best = -1
   for r in maxi(ROWS, used.size() + 1): if r not in used and (best < 0 or absi(r - want) < absi(best - want)): best = r
   row[name] = best
   used.append(best)
 var last = {}
 for name in order: last[name] = maxi(column[name], far.get(name, 0) - 1)
 # What the lines between one column and the next cost: their length, and every place where two of them meet.
 var tangle = func(c):
  var cost = 0.0
  var spans = {}
  for name in cards[c]:
   if not stem.has(name): continue
   var a = row[stem[name]]
   var b = row[name]
   if a != b: cost += 1.0 + 0.8 * absi(a - b)
   var span = spans.get_or_add(stem[name], [a, a])
   span[0] = mini(span[0], b)
   span[1] = maxi(span[1], b)
  var from = spans.keys()
  for i in from.size():
   var a = spans[from[i]]
   for j in range(i + 1, from.size()): if a[0] <= spans[from[j]][1] and spans[from[j]][0] <= a[1]: cost += 5.0
   for k in lines[c]: if k != from[i] and a[0] < row[k] and row[k] < a[1]: cost += 1.5
  return cost
 var touched = func(name, into):
  for c in range(column[name], mini(last[name] + 2, wide)): into[c] = true
 var holders = func(r, name): return order.filter(func(k): return k != name and row[k] == r and last[k] >= column[name] and column[k] <= last[name])
 for sweep in 12:
  var moved = false
  for name in order:
   for r in ROWS:
    var old = row[name]
    if r == old: continue
    var there = holders.call(r, name)
    if there.size() > 1 or there and holders.call(old, there[0]) != [name]: continue
    var spots = {}
    touched.call(name, spots)
    if there: touched.call(there[0], spots)
    var before = 0.0
    for c in spots: before += tangle.call(c)
    row[name] = r
    if there: row[there[0]] = old
    var after = 0.0
    for c in spots: after += tangle.call(c)
    if after < before - 0.000001: moved = true
    else:
     row[name] = old
     if there: row[there[0]] = r
  if not moved: break
 return row

## Where the line to each card turns up or down. Lines from different cards turn side by side, never on one another.
func turns_of(pos, stem):
 var gaps = {}
 for name in stem:
  var from = gaps.get_or_add(pos[name].x, [])
  if stem[name] not in from: from.append(stem[name])
 var turn = {}
 for name in stem:
  var from = gaps[pos[name].x]
  from.sort_custom(func(a, b): return pos[a].y < pos[b].y)
  turn[name] = pos[name].x - 60.0 + (from.find(stem[name]) - (from.size() - 1) * 0.5) * 11.0
 return turn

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
