extends RefCounted
## The intelligence office: every agent in one row, each with a face, a trade and a place, then whoever sits in your cells
## and whoever did not come back. Below stands the chosen one in their own scene, with all that can be asked of them.
const Troupe = preload("res://src/cast.gd")
const Living = preload("res://src/living.gd")
const CARD = 158

static func portrait(app, parent, look, age, x, y, w, strip = null, how = 0):
 var key = app.sim.Agents.key(look, age)
 var pic = app.ui.put(parent, Living.new(), x, y, w, w)
 pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
 if Troupe.portrait(key): pic.texture = load(Troupe.portrait(key))
 if strip and Living.has(key): pic.begin(key, how, strip)
 return pic

## Where an agent is and what they do, in two short lines and a color.
static func state(sim, p, a):
 var A = sim.Agents
 var o = A.task(sim, p, a)
 var here = "At home" if a.host == p.id and a.at < 0 else ("In " + A.name_of(sim, a.host, a.at))
 if o == null: return [here, "Waiting for orders" if a.host == p.id else "In hiding, watching", Color("f0d28a") if a.host == p.id else Color("8fe0c0")]
 var there = A.name_of(sim, o.target, o.at)
 if o.kind == A.HELD: return ["Held in " + there, "%d turns left" % o.left, Color("ff8a70")]
 if o.way > 0: return ["On the road to " + there, "%d %s, then %s" % [o.way, "turn" if o.way == 1 else "turns", o.kind.to_lower()] if o.kind != "Go there" else "Arrives in %d %s" % [o.way, "turn" if o.way == 1 else "turns"], Color("9fc4ff")]
 if o.kind == "Counter-intelligence": return ["In " + there, "Standing guard", Color("8fe0c0")]
 return ["In " + there, "%s, %d %s" % [o.kind, o.left, "turn" if o.left == 1 else "turns"], Color("8fe0c0")]

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var A = sim.Agents
 var d = app.frame("Intelligence", 1060, 690)
 var men = A.roster(sim, p)
 var held = A.cells(p)
 var dead = p.get("fallen_agents", [])
 var due = p.get("agent_due", []).filter(func(t): return t > sim.turn)
 ui.txt(d, "%d %s   ·   %d free   ·   %d in your cells" % [men.size(), "agent" if men.size() == 1 else "agents", A.idle(sim, p, men).size(), held.size()], 38, 80, 984, 26, 16, ui.GOLD, false, 1)
 var row = []
 for a in men: row.append(["agent", a])
 for q in held: row.append(["prisoner", q])
 for t in due: row.append(["due", t])
 for q in dead: row.append(["dead", q])
 if row.is_empty():
  ui.txt(d, "Nobody serves you in secret yet. Discover Writing to win your first agent.", 230, 320, 600, 80, 20, ui.TEXT, true, 1, true)
  return
 if app.spy_who == null or not row.any(func(r): return same(r, app.spy_who)): app.spy_who = row[0]
 var strip = ui.strip(d, 34, 112, 992, 246, row.size() * CARD - 8)
 for j in row.size(): card(app, strip, row[j], j * CARD)
 var chosen = row.filter(func(r): return same(r, app.spy_who))[0]
 var box = ui.panel(d, 34, 366, 992, 306, ui.INK, ui.LINE, 4)
 match chosen[0]:
  "agent": agent(app, box, chosen[1])
  "prisoner": prisoner(app, box, chosen[1])
  _: past(app, box, chosen)

static func same(a, b): return a[0] == b[0] and (is_same(a[1], b[1]) or a[0] == "due" and a[1] == b[1])

static func card(app, strip, r, x):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var q = r[1]
 var b = ui.btn(strip, "", x, 0, CARD - 8, 228, func(): app.spy_who = r; app.rebuild(), 3 if same(r, app.spy_who) else 0)
 b.mouse_filter = Control.MOUSE_FILTER_PASS
 var w = CARD - 8
 if r[0] == "due":
  ui.icon(b, "Citizen", 47, 48, 56, ui.MUTED)
  ui.txt(b, "In training", 4, 148, w - 8, 24, 16, ui.PALE, true, 1)
  ui.txt(b, "Ready in %d turns" % (q - sim.turn), 4, 176, w - 8, 20, 12, ui.MUTED, false, 1)
  return
 var age = p.age if r[0] == "agent" else (sim.players[q.from].age if r[0] == "prisoner" else p.age)
 var pic = portrait(app, b, q.look, age, 6, 6, w - 12, strip.get_parent(), 0 if app.calm or r[0] == "dead" else int(app.g.visuals.cards))
 var line = ["", "", ui.MUTED]
 match r[0]:
  "agent":
   line = state(sim, p, q)
   if line[0].begins_with("Held"): pic.modulate = Color(0.62, 0.5, 0.5)
  "prisoner": line = ["Your prisoner", "Agent of " + sim.label(q.from), Color("f0b070")]
  "dead":
   pic.modulate = Color(0.42, 0.44, 0.48)
   line = [q.how, "Turn %d" % q.turn, Color("c0a0a0")]
 ui.txt(b, q.name, 4, 146, w - 8, 24, 17, ui.PALE if r[0] != "dead" else ui.MUTED, true, 1)
 ui.fit(ui.txt(b, sim.Agents.LOOKS[q.look][0], 4, 168, w - 8, 18, 12, ui.GOLD, false, 1), w - 12)
 ui.fit(ui.txt(b, line[0], 4, 186, w - 8, 18, 12, line[2], false, 1), w - 12)
 ui.fit(ui.txt(b, line[1], 4, 204, w - 8, 18, 12, ui.TEXT, false, 1), w - 12)

## The scene of whoever is chosen, with name, trade and past.
static func figure(app, box, look, age, name, live = true):
 var ui = app.ui
 var L = app.sim.Agents.LOOKS[look]
 var edge = ui.panel(box, 8, 8, 300, 290, Color.BLACK, ui.LINE, 4)
 edge.clip_contents = true
 var key = app.sim.Agents.key(look, age)
 if live and app.Stages.has(key): app.stage_view(edge, 300, 290, key)
 else: portrait(app, edge, look, age, 0, 0, 300).modulate = Color(0.5, 0.52, 0.56)
 var dim = ui.put(edge, TextureRect.new(), 0, 170, 300, 120)
 dim.texture = GradientTexture2D.new()
 dim.texture.fill_to = Vector2(0, 1)
 dim.texture.gradient = Gradient.new()
 dim.texture.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.05, 0.07, 0.92)])
 dim.texture.gradient.offsets = PackedFloat32Array([0.0, 0.5])
 dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
 ui.txt(edge, "%s   ·   %s" % [name, L[0]], 10, 216, 280, 22, 15, ui.GOLD, true, 1)
 ui.txt(edge, L[1], 10, 236, 280, 52, 12, ui.TEXT, false, 1, true)

static func agent(app, box, a):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var A = sim.Agents
 var o = A.task(sim, p, a)
 figure(app, box, a.look, p.age, a.name)
 var line = state(sim, p, a)
 var best = A.LOOKS[a.look][2]
 ui.txt(box, "%s   ·   %s" % [line[0], line[1]], 322, 8, 656, 26, 17, line[2])
 ui.txt(box, "Best at: %s   ·   %s" % [best.to_lower(), "no missions yet" if a.wins == 0 else "%d done, +%d%% to every mission" % [a.wins, 3 * mini(5, a.wins)]], 322, 32, 656, 22, 13, ui.MUTED)
 if o and o.kind == A.HELD: return captive(app, box, a, o)
 if o:
  if o.kind != "Counter-intelligence" and o.kind != "Go there":
   var risk = A.danger(sim, p, o.target)
   var win = A.odds(sim, p, o.target, o.kind, o.at, a)
   chances(app, box, win, risk, 90)
  ui.txt(box, sim.statecraft.MISSIONS[o.kind].tip if o.target < sim.players.size() else A.tip(sim, p, o.target, o.kind), 322, 180, 656, 24, 15, ui.TEXT)
  ui.btn(box, "Call off", 322, 240, 160, 44, func(): sim.statecraft.recall(p, sim.statecraft.ops(p).find(o)); app.rebuild(), 0, "Stop this and wait for orders")
  return
 var spots = A.places(sim, p)
 if spots.is_empty(): return
 # Another window may have asked for a people or a city.
 var now = -1
 for j in spots.size(): if spots[j][0] == app.spy_target and spots[j][1] == app.spy_place: now = j
 if now < 0: for j in spots.size(): if now < 0 and spots[j][0] == app.spy_target: now = j
 if now < 0: for j in spots.size(): if now < 0 and spots[j][0] != p.id: now = j
 now = maxi(0, now)
 var t = spots[now]
 app.spy_target = t[0]
 app.spy_place = t[1]
 ui.txt(box, "Send to", 322, 62, 70, 30, 15, ui.PALE)
 ui.choose(box, 392, 58, 340, 34, spots.map(func(s): return "%s   ·   %s" % [s[2], whose(sim, p, s[0])]), now, func(j): app.spy_target = spots[j][0]; app.spy_place = spots[j][1]; app.rebuild(), "Every city, city state and clan you know")
 var way = A.journey(sim, p, a, t[0], t[1])
 ui.txt(box, "Already there" if way == 0 else "%d %s on the road" % [way, "turn" if way == 1 else "turns"], 744, 62, 234, 28, 14, ui.SEA)
 var kinds = A.kinds(sim, p, t[0])
 var each = 220
 for j in kinds.size():
  var k = kinds[j]
  var why = A.check(sim, p, t[0], t[1], k)
  if k == "Go there" and way == 0: why = "%s is there already" % a.name
  var b = ui.btn(box, "", 322 + (j % 3) * each, 102 + int(j / 3) * 66, each - 6, 60, send.bind(app, a, k, t) if why == "" else Callable(), 0, why if why else A.tip(sim, p, t[0], k))
  b.modulate.a = 1.0 if why == "" else 0.6
  ui.txt(b, k, 10, 3, each - 72, 24, 15, ui.PALE if k != best else Color("ffe09a"))
  if k not in ["Go there", "Counter-intelligence"]: ui.txt(b, "%d%%" % roundi(100.0 * A.odds(sim, p, t[0], k, t[1], a)), each - 64, 3, 50, 24, 15, ui.SEA, false, 2)
  ui.txt(b, why if why else A.tip(sim, p, t[0], k), 10, 25, each - 24, 34, 11, Color("f0a48c") if why else ui.MUTED, false, 0, true)

static func whose(sim, p, id):
 if id == p.id: return "yours"
 if id < sim.players.size(): return sim.label(id)
 if sim.Agents.small(sim, id): return "city state" if sim.Agents.post(sim, id).type == "Envoy" else "barbarian clan"
 return {"empire": "alien empire", "port": "city state", "corsair": "barbarian clan"}[sim.Starfolk.row(sim, sim.label(id)).kind]

## How a mission may end, as one bar in four colors.
static func chances(app, box, win, risk, y):
 var ui = app.ui
 var x = 322.0
 var parts = [["Succeeds", win, Color("6fd0a0")], ["Gets away", (1.0 - win) * risk[0], Color("d8c070")], ["Caught", (1.0 - win) * risk[1], Color("e89058")], ["Killed", (1.0 - win) * risk[2], Color("d05048")]]
 for q in parts:
  ui.block(box, x, y, 650 * q[1] - 2, 14, q[2])
  x += 650 * q[1]
 for j in 4:
  ui.block(box, 322 + j * 164, y + 30, 10, 10, parts[j][2])
  ui.txt(box, "%s %d%%" % [parts[j][0], roundi(100.0 * parts[j][1])], 338 + j * 164, y + 22, 146, 26, 14, ui.TEXT)

static func captive(app, box, a, o):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var A = sim.Agents
 var who = sim.label(o.target)
 ui.txt(box, "%s has %s in a cell. Pay for them, trade them, or send another agent to open the door. If you do nothing they may let your agent go in %d turns%s." % [who, a.name, o.left, ", or execute them while you are at war" if o.target in p.war else ""], 322, 64, 650, 66, 16, ui.TEXT, false, 0, true)
 var bar = A.ransom_check(sim, p, o)
 offer(app, box, 322, "Pay %d gold" % A.price(sim, p), "Home at once", bar, func(): return A.ransom(sim, p, o), true)
 var other = A.swap_for(sim, p, o)
 offer(app, box, 542, "Exchange", "For agent %s in your cells" % other.name if other else "For one of theirs", "" if other else "You hold nobody of theirs", func(): return A.swap(sim, p, o))
 var free = A.idle(sim, p, p.agents)
 free.sort_custom(func(x, y): return A.odds(sim, p, o.target, "Break out", o.at, x) > A.odds(sim, p, o.target, "Break out", o.at, y))
 offer(app, box, 762, "Break out", "%s goes, %d%%" % [free[0].name, roundi(100.0 * A.odds(sim, p, o.target, "Break out", o.at, free[0]))] if free else "Send another agent", "" if free else "No free agent", func(): return A.assign(sim, p, o.target, "Break out", o.at, free[0].id))

static func offer(app, box, x, head, note, bar, act, main = false):
 var ui = app.ui
 var go = func():
  var why = act.call()
  if why: app.toast(why)
  app.rebuild()
 var b = ui.btn(box, "", x, 160, 210, 76, go if bar == "" else Callable(), 1 if main and bar == "" else 0, bar if bar else note)
 b.modulate.a = 1.0 if bar == "" else 0.6
 var dark = main and bar == ""
 ui.txt(b, head, 8, 10, 194, 28, 18, ui.DARK if dark else ui.PALE, false, 1)
 ui.fit(ui.txt(b, bar if bar else note, 8, 40, 194, 24, 13, ui.DARK if dark else (Color("f0a48c") if bar else ui.MUTED), false, 1), 190)

static func prisoner(app, box, q):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var A = sim.Agents
 figure(app, box, q.look, sim.players[q.from].age, q.name)
 var who = sim.label(q.from)
 ui.txt(box, "Agent of %s, caught in %s" % [who, sim.label_city(q.at)], 322, 8, 656, 26, 17, Color("f0b070"))
 ui.txt(box, "Whoever sent them wants them back. They can also be traded for an agent of yours whom %s holds." % who, 322, 64, 650, 60, 16, ui.TEXT, false, 0, true)
 offer(app, box, 322, "Send home", "+10 relations with " + who, "", func(): return A.judge(sim, p, q, "Release"), true)
 offer(app, box, 542, "Question", "Their gold, land and agents. -4 relations", "There is nothing more to learn" if q.get("asked", false) else "", func(): return A.judge(sim, p, q, "Question"))
 offer(app, box, 762, "Execute", "-18 relations, and a grievance", "", func(): return A.judge(sim, p, q, "Execute"))

static func past(app, box, r):
 var ui = app.ui
 var sim = app.sim
 if r[0] == "due":
  ui.icon(box, "Citizen", 110, 90, 96, ui.MUTED)
  ui.txt(box, "Someone new is learning the trade and enters your service in %d turns." % (r[1] - sim.turn), 322, 110, 650, 60, 18, ui.TEXT, false, 0, true)
  return
 var q = r[1]
 figure(app, box, q.look, sim.p.age, q.name, false)
 ui.txt(box, "%s   ·   turn %d" % [q.how, q.turn], 322, 8, 656, 26, 17, Color("c0a0a0"))
 ui.txt(box, "%s did not come back. No name was carved in stone, as the trade demands, but your people remember." % q.name, 322, 64, 650, 60, 16, ui.TEXT, false, 0, true)

static func send(app, a, k, t):
 var msg = app.sim.Agents.assign(app.sim, app.sim.p, t[0], k, t[1], a.id)
 app.toast(msg if msg else ("%s sets out for %s" % [a.name, t[2]] if k == "Go there" else "%s   ·   %s" % [a.name, k.to_lower()]))
 # With nobody left to send, that was the last choice here.
 if not msg and app.sim.statecraft.free_agents(app.sim, app.sim.p) <= 0: app.decided()
 else: app.rebuild()
