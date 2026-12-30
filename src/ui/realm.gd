extends RefCounted
## Windows for ruling what you hold: the fate of a fallen city, the question before a war, governors and the world council.

## ---------------------------------------------------------------- a fallen city
const FATE_TEXT = {
"annex": "Yours to rule directly. Its people revolt for %d turns, during which it makes nothing.",
"puppet": "It governs itself as an allied state. You take half its income, and it votes with you in the council.",
"raze": "Burned down over %d turns. Its buildings are stripped for gold and materials and its treasures carried home. Wonders stay standing, for whoever holds the land they are on."}
const FATE_COST = {"annex": "Weariness and distrust, and some of its people flee", "puppet": "Little weariness, little distrust", "raze": "Heavy weariness, refugees, crime and lasting hatred"}
static func verdict(app):
 var sim = app.sim
 var ui = app.ui
 var list = sim.Siege.awaiting(sim, sim.p)
 if list.is_empty():
  app.close.call_deferred()
  return
 var c = list[0]
 var d = app.frame("%s has fallen" % c.name, 980, 560)
 ui.txt(d, "%d residents   ·   %d buildings%s%s" % [c.pop, c.built.size(), "   ·   " + ", ".join(c.built.filter(func(k): return k in sim.WONDERS)) if c.built.any(func(k): return k in sim.WONDERS) else "", "   ·   %d treasures" % c.works.size() if c.works else ""], 40, 86, 900, 30, 18, ui.GOLD, false, 1)
 var j = 0
 for k in FATE_TEXT:
  var no = "The capital and your holy city cannot be razed" if k == "raze" and (sim.is_capital(c) or c.get("holy", -1) == sim.p.id) else ""
  var card = ui.panel(d, 40 + j * 304, 134, 292, 350, ui.BLUE, Color("e8604c") if k == "raze" else ui.LINE)
  ui.icon(card, {"annex": "Government", "puppet": "Diplomacy", "raze": "Pillage"}[k], 116, 18, 60, Color("ef967e") if k == "raze" else ui.GOLD)
  ui.txt(card, sim.Siege.FATE[k], 10, 88, 272, 36, 24, ui.PALE, true, 1)
  var n = sim.Siege.revolt_turns(c) if k == "annex" else int(ceil(c.pop / maxf(1.0, ceil(c.pop / (2.0 + c.pop / 5.0)))))
  ui.txt(card, FATE_TEXT[k] % n if "%d" in FATE_TEXT[k] else FATE_TEXT[k], 18, 132, 256, 104, 15, ui.TEXT, false, 1, true)
  ui.txt(card, FATE_COST[k], 18, 240, 256, 44, 14, ui.MUTED, false, 1, true)
  ui.btn(card, sim.Siege.FATE[k], 26, 292, 240, 44, decide.bind(app, c, k) if not no else Callable(), 5 if k == "raze" else 1, no)
  j += 1
 ui.txt(d, "Undecided cities are annexed when the turn ends.", 40, 500, 900, 26, 14, ui.MUTED, false, 1)

static func decide(app, c, k):
 var msg = app.sim.Siege.decide(app.sim, c, k)
 if msg:
  app.toast(msg)
  return
 app.sfx("gavel" if k != "raze" else "battle")
 app.toast(str(app.sim.p.events[0]))
 if app.sim.Siege.awaiting(app.sim, app.sim.p).is_empty(): app.modal = ""
 app.update_map(true)

## ---------------------------------------------------------------- before a war
static func war_prompt(app):
 var sim = app.sim
 var ui = app.ui
 var id = app.war_on[0]
 var post = sim.posts[id - sim.players.size()] if id >= sim.players.size() else null
 var name = sim.label(id)
 var d = app.frame("Declare war?", 720, 400)
 var pic = app.face(d, sim.CIVS[sim.players[id].civ][6], 40, 100, 150) if post == null else null
 var x = 210 if pic else 50
 ui.txt(d, "You are at peace with %s." % name, x, 98, 670 - x, 40, 24, ui.PALE, true, 0 if pic else 1)
 var ties = []
 if id in sim.p.allies: ties.append("your alliance")
 if post == null: ties.append_array(sim.accords(sim.p).get(id, []).map(func(k): return "the " + k.to_lower()))
 elif post.get("overlord", -1) >= 0 and post.overlord != sim.p.id: ties.append("peace with its suzerain, %s" % sim.label(post.overlord))
 var word = "Other peoples will remember who struck first."
 if post == null:
  var plan = sim.Intrigue.outlook(sim, sim.players[id])
  word = "%s. %s" % [plan[0], plan[4]]
 ui.txt(d, ("An attack is a declaration of war. It ends %s. " % ", ".join(ties) if ties else "An attack is a declaration of war. ") + word, x, 144, 670 - x, 130, 16, ui.TEXT, false, 0 if pic else 1, true)
 ui.btn(d, "Declare war and attack", 50, 290, 300, 56, app.go_to_war, 5, "", 19)
 ui.btn(d, "Talk to them", 362, 290, 150, 56, app.audience_for.bind(id), 0, "", 17)
 ui.btn(d, "Keep the peace", 524, 290, 150, 56, app.close, 1, "", 17)

## ---------------------------------------------------------------- governors
const Troupe = preload("res://src/cast.gd")
static func governors(app, d):
 var sim = app.sim
 var ui = app.ui
 var p = sim.p
 var G = sim.Governors
 var list = G.list(p)
 var free = G.vacant(sim, p)
 ui.txt(d, "%d of %d governors   ·   newer governments keep more of them" % [list.size(), G.seats(sim, p)] if G.seats(sim, p) else sim.Governors.none(sim, p), 38, 126, 700, 30, 17, ui.MUTED)
 ui.btn(d, "Appoint a governor", 800, 122, 284, 38, recruit.bind(app) if free else Callable(), 1 if free else 0, "%d more can serve" % free if free else "No open office", 16)
 if app.governor_pick < 0 or app.governor_pick >= list.size(): app.governor_pick = 0
 var body = ui.scroll(d, 30, 172, 372, 552, maxi(1, list.size()) * 98)
 for j in list.size():
  var g = list[j]
  var b = ui.btn(body, "", 2, j * 98, 348, 90, func(): app.governor_pick = j; app.rebuild(), 3 if j == app.governor_pick else 0)
  portrait(app, b, g, 6, 6, 78)
  ui.txt(b, g.name, 94, 6, 170, 30, 20, ui.PALE, true)
  ui.txt(b, "%s   ·   level %d" % [G.POOL[g.name][0], G.level(g)], 94, 34, 240, 22, 14, ui.GOLD)
  var post_ = G.post_name(sim, g)
  ui.txt(b, post_ + ("" if G.seated(sim, g) else "   ·   arrives in %d" % (g.ready - sim.turn)) if post_ else "Waiting for a post", 94, 58, 240, 22, 14, ui.SEA if post_ else Color("ff9783"))
  if G.due(g) > 0: ui.alert(b, 332, 14)
 if list.is_empty(): return
 var g = list[app.governor_pick]
 var x = 420
 # The governor themself, at work in the owner's present age, with room beside them for what they know.
 var key = Troupe.of_governor(g.name, p.age)
 if sim.Heavens.KIN.has(g.name): key = app.Xeno.cast(g.name, sim.Heavens.look(g.name), sim.Heavens.lines(g.name))
 var live = app.Stages.has(key)
 var edge = ui.panel(d, x, 172, 664, 240, Color.BLACK, ui.LINE, 4)
 edge.clip_contents = true
 if live:
  app.stage_view(edge, 664, 240, key)
  var dim = ui.put(edge, TextureRect.new(), 250, 0, 414, 240)
  dim.texture = GradientTexture2D.new()
  dim.texture.gradient = Gradient.new()
  dim.texture.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.07, 0.08, 0.86)])
  dim.texture.gradient.offsets = PackedFloat32Array([0.0, 0.42])
  dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
 else: portrait(app, edge, g, 14, 14, 210)
 # The scene fills its frame, so the outline is laid over it.
 var line = ui.put(edge, Panel.new(), 0, 0, 664, 240)
 var rim = StyleBoxFlat.new()
 rim.draw_center = false
 rim.border_color = ui.GOLD
 rim.set_border_width_all(2)
 rim.set_corner_radius_all(4)
 line.add_theme_stylebox_override("panel", rim)
 var seat = G.post_name(sim, g)
 ui.txt(edge, g.name, 356, 12, 290, 42, 30, ui.PALE, true)
 ui.txt(edge, G.POOL[g.name][1], 356, 52, 296, 22, 14, ui.GOLD)
 ui.txt(edge, sim.Gifts.words("GOVERNORS", g.name), 356, 74, 296, 38, 12, ui.TEXT, false, 0, true)
 ui.txt(edge, (("At work in " if G.seated(sim, g) else "On the road to ") + seat) if seat else "Waiting for a post", 356, 130, 296, 22, 14, ui.SEA if seat else Color("ff9783"))
 if live: ui.txt(edge, "“" + app.Stages.line(key, "greet") + "”", 356, 190, 296, 44, 13, ui.TEXT, false, 0, true)
 var S = sim.Stewards
 # What they are told to aim for, and which cities they run. Worlds and stars are looked after by their crafts alone.
 if not g.has("place") or S.worldly(sim, g):
  var runs = S.cities(sim, p, g).map(func(c): return c.name)
  ui.fit(ui.txt(edge, ("Runs all %d   ·   %s" % [runs.size(), ", ".join(runs)] if S.worldly(sim, g) else "Runs %d of %d   ·   %s" % [runs.size(), S.reach(sim, g), ", ".join(runs)]) if runs else ("Runs no city yet" if not seat or not G.seated(sim, g) else "You run this city yourself"), 356, 112, 296, 20, 13, ui.PALE), 296)
 var goal = G.LEVELS[G.level(g) - 1] if G.level(g) <= G.LEVELS.size() else 0
 ui.txt(d, "Level %d   ·   %s" % [G.level(g), "%d of %d experience" % [g.xp, goal] if goal else "mastered"], x + 356, 324, 296, 24, 14, ui.GOLD)
 if goal: ui.meter(d, x + 356, 350, 280, float(g.xp) / goal)
 var y = 422
 var offers = G.offers(sim, g)
 if offers:
  ui.txt(d, "Choose a promotion" if g.traits else "Choose what %s knows best" % g.name, x, y, 640, 30, 19, ui.PALE, true)
  for j in offers.size():
   var t = offers[j]
   var row = G.trait_row(t)
   var b = ui.btn(d, "", x + j * 220, y + 34, 212, 112, promote.bind(app, g, t), 3)
   ui.icon(b, "../production/" + G.LINES[t[0]][0], 10, 10, 30, ui.PALE)
   ui.txt(b, row[0], 46, 10, 160, 30, 16, ui.PALE, true)
   ui.txt(b, row[1], 10, 44, 192, 42, 14, ui.TEXT, false, 0, true)
   ui.txt(b, "%s   ·   step %d of 3" % [t[0], t[1] + 1], 10, 86, 192, 20, 12, ui.GOLD)
  y += 160
 else:
  ui.txt(d, "Known crafts", x, y, 640, 30, 19, ui.PALE, true)
  for j in g.traits.size():
   var row = G.trait_row(g.traits[j])
   var e = ui.panel(d, x + (j % 3) * 220, y + 34 + int(j / 3) * 62, 212, 56, ui.BLUE, ui.LINE)
   ui.icon(e, "../production/" + G.LINES[g.traits[j][0]][0], 8, 12, 30, ui.GOLD)
   ui.txt(e, row[0], 44, 4, 164, 24, 14, ui.PALE, true)
   ui.txt(e, row[1], 44, 26, 164, 26, 12, ui.TEXT, false, 0, true)
  y += 160
 if true:
  var aim = g.get("focus", "Balanced")
  ui.txt(d, "Aim   ·   " + aim, x, y, 170, 34, 15, ui.GOLD)
  preload("res://src/ui/steward.gd").aims(app, d, x + 170, y, 330, aim, func(k):
   g.focus = k
   for c in S.cities(sim, p, g): S.land(sim, c)
   app.sfx("select")
   app.rebuild())
  ui.btn(d, "May buy" if not p.get("thrift", false) else "May not buy", x + 510, y, 140, 34, func(): p.thrift = not p.get("thrift", false); app.rebuild(), 3 if not p.get("thrift", false) else 0, "Whether governors may pay to finish work, at most a tenth of the treasury and one purchase a turn", 14)
  y += 44
 # Cities are chosen on the map itself. Worlds, which the map does not show, are listed here.
 ui.txt(d, "Takes %d turns to settle in, then runs everything there. In a city, each level adds one more joined to it by road or trade" % G.SETTLE, x + 330, y, 330, 42, 13, ui.MUTED, false, 0, true)
 var towns = app.seat_towns(g)
 var pick = ui.btn(d, "Choose a city on the map", x, y, 310, 42, app.pick_seat.bind(g) if towns else Callable(), 1 if towns and not seat else 0, "" if towns else "No city can take a governor", 17)
 pick.name = "PickCity"
 var far = G.posts(sim, p)
 if far.is_empty(): return
 far.sort_custom(func(m, n): return G.folk(sim, p, m) > G.folk(sim, p, n))
 var a = ui.scroll(d, x - 4, y + 52, 672, 734 - y - 66, ceili(far.size() / 3.0) * 48)
 for j in far.size():
  var place = far[j]
  var who = G.of_place(p, place)
  var b = ui.btn(a, "", (j % 3) * 216, int(j / 3) * 48, 210, 42, post_far.bind(app, g, place), 3 if who == g else 0, "%s\nTakes office in %d turns%s" % [G.post_label(sim, p, place), G.SETTLE if place == G.world(sim) else G.away(sim, place), ".  Held by %s, who would wait for a new post" % who.name if who and who != g else ""])
  ui.fit(ui.txt(b, "All cities of " + place if place == G.world(sim) else place, 10, 1, 128, 40, 15, ui.PALE), 126)
  ui.fit(ui.txt(b, who.name if who and who != g else ("station" if G.folk(sim, p, place) < 1 else "%d" % G.folk(sim, p, place)), 140, 1, 62, 40, 13, ui.MUTED, false, 2), 60)

static func portrait(app, parent, g, x, y, px):
 var edge = app.ui.panel(parent, x, y, px, px, Color("2f9a955c"), app.ui.GOLD, 4, false)
 var path = Troupe.portrait(Troupe.of_governor(g.name, app.sim.p.age))
 if path == "": path = "res://art/people/governor_%s.webp" % g.name.to_lower().replace(" ", "_")
 if ResourceLoader.exists(path):
  var pic = app.ui.put(edge, TextureRect.new(), 2, 2, px - 4, px - 4)
  pic.texture = load(path)
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 else: app.ui.icon(edge, "Citizen", px * 0.15, px * 0.15, px * 0.7, app.ui.PALE)

static func recruit(app):
 var msg = app.sim.Governors.recruit(app.sim, app.sim.p)
 if msg: app.toast(msg)
 else: app.governor_pick = app.sim.p.governors.size() - 1
 app.sfx("discover")
 app.rebuild()

static func promote(app, g, t):
 var msg = app.sim.Governors.promote(app.sim, g, t)
 if msg: app.toast(msg)
 app.sfx("discover")
 app.rebuild()

static func post_far(app, g, place):
 var msg = app.sim.Governors.post_far(app.sim, app.sim.p, g, place)
 if msg: app.toast(msg)
 app.sfx("select")
 posted(app, msg)

## Done once everyone who can serve has a post, in a city or far from home.
static func posted(app, msg):
 if not msg and app.sim.p.governors.all(func(x): return x.city >= 0 or x.get("place", "")): app.decided()
 else: app.to_government("Governors")

static func post(app, g, c):
 var msg = app.sim.Governors.post(app.sim, app.sim.p, g, c)
 if msg: app.toast(msg)
 app.sfx("select")
 if g.city >= 0: posted(app, msg)
 else: app.rebuild()

## ---------------------------------------------------------------- diplomacy and the world council
## The hall seen from above: one half circle of seats parted down the middle, peoples on the left and city states on
## the right, with the president and vice president between them.
class Chamber extends Control:
 ## The hall seen from its gallery: tiers of desks in two facing halves, stepped aisles between them, and the dais.
 var spots = []
 var rings = [[], []]
 var ui
 const GAP = 0.11
 const WOOD = Color("6b4527")
 const DARK = Color("3b2414")
 const GOLD = Color("d9b36c")
 ## In the three space ages the hall is a station of its own: two banks of floating platforms round the sun, the galaxy or the cosmic web.
 var space:
  get: return age >= LOOKS.size()
 ## One half circle, parted down the middle: peoples fill the left of it, city states the right.
 ## Every tier runs from the aisle all the way down to the floor: where it begins and where it ends.
 const SWEEP = PI * 0.5 - GAP
 static func ends(side): return [PI, PI + SWEEP] if side == 0 else [TAU - SWEEP, TAU]
 func heart(): return Vector2(size.x / 2.0, size.y - 128.0)
 func half(mid, r, c):
  var shape = PackedVector2Array()
  for k in 97: shape.append(mid + Vector2.from_angle(PI + PI * k / 96.0) * r)
  draw_colored_polygon(shape, c)
 func _draw():
  var mid = heart()
  var wide = size.x / 2.0 - 4.0
  if space:
   station(mid, wide)
   for s in spots: seat(s, mid)
   # A dark plate under the title of each officer, so that it reads over whatever shines there.
   for s in spots: if s.size() > 4:
    var first = s[2] >= 30.0
    var wide_ = 58.0 if first else 88.0
    draw_style_box(ui.box(Color("0a1226d8"), Color(beam(0), 0.55), 5, 1), Rect2(s[0].x - wide_ / 2, s[0].y + (33 if first else 27), wide_, 17))
   for s in spots: if s[1].known: plates(s)
   return
  var k = LOOKS[clampi(age, 0, LOOKS.size() - 1)]
  look = k
  # The outer wall.
  half(mid, wide, k.dark)
  draw_arc(mid, wide - 7, PI, TAU, 160, k.wall, 11.0, true)
  half(mid, wide - 14, k.pit)
  wall(mid, wide)
  for side in 2:
   var a0 = ends(side)[0]
   var a1 = ends(side)[1]
   var n = rings[side].size()
   for j in n: tier(mid, rings[side][j][0], rings[side][j][1], a0, a1, float(n - j) / n, side)
  # The floor boards, over the feet of the tiers.
  draw_line(mid - Vector2(wide, 0), mid + Vector2(wide, 0), k.wall, 9.0, true)
  draw_line(mid - Vector2(wide, -5), mid + Vector2(wide, 5), Color(k.line, 0.7), 1.5, true)
  aisle(mid, wide)
  dais(mid)
  for s in spots: seat(s, mid)
  # Names and votes last, so that no neighbour covers them.
  for s in spots: if s[1].known: plates(s)

 ## The council meets as its age meets: round a fire, among standing stones, in marble, under vaults, in walnut and brass, before
 ## screens. Colours of the wall and what is behind it, of the lowest and the highest tier, of desk and edge, stairs and dais.
 var age = 9
 var look = {}
 const LOOKS = [
  {"kind": "fire", "wall": Color("3a2c20"), "dark": Color("0d0b0c"), "pit": Color("17120f"), "low": Color("2c2119"), "high": Color("4a3828"), "desk": Color("6b4a2c"), "edge": Color("9a7146"), "line": Color("d98a3c"), "stairs": Color("3a2b1f"), "dais": Color("2a1d15"), "chair": Color("6e5a45")},
  {"kind": "tents", "wall": Color("6e5338"), "dark": Color("11140f"), "pit": Color("1d2418"), "low": Color("2c3522"), "high": Color("4c5a36"), "desk": Color("7a5a38"), "edge": Color("b08a5a"), "line": Color("e0b070"), "stairs": Color("5a4630"), "dais": Color("3a3020"), "chair": Color("8a6a48")},
  {"kind": "stones", "wall": Color("5c6b45"), "dark": Color("141a12"), "pit": Color("2b3a22"), "low": Color("3c4d2c"), "high": Color("63753f"), "desk": Color("8b8a80"), "edge": Color("bdbbae"), "line": Color("d8d2ba"), "stairs": Color("7d6c4c"), "dais": Color("56643c"), "chair": Color("8d8674")},
  {"kind": "brick", "wall": Color("a5714a"), "dark": Color("3a2416"), "pit": Color("5a3b25"), "low": Color("7d5535"), "high": Color("b98555"), "desk": Color("8f5c38"), "edge": Color("dba878"), "line": Color("e58b4a"), "stairs": Color("8c3f2a"), "dais": Color("6e4429"), "chair": Color("7a4a2c")},
  {"kind": "glaze", "wall": Color("1f4f86"), "dark": Color("0c1d36"), "pit": Color("12305a"), "low": Color("7a5f3c"), "high": Color("c19d63"), "desk": Color("8e6b3e"), "edge": Color("e8c98a"), "line": Color("f0c25a"), "stairs": Color("1c4c84"), "dais": Color("173c6c"), "chair": Color("6d4b26")},
  {"kind": "marble", "wall": Color("cfc6b4"), "dark": Color("6d6455"), "pit": Color("857b69"), "low": Color("a89d88"), "high": Color("e6decd"), "desk": Color("d8cfbd"), "edge": Color("fffaf0"), "line": Color("b8453a"), "stairs": Color("9d2f2a"), "dais": Color("c4b9a4"), "chair": Color("8c7a5e")},
  {"kind": "shields", "wall": Color("5a3a20"), "dark": Color("20140b"), "pit": Color("2e2013"), "low": Color("3e2c1a"), "high": Color("6a4a2a"), "desk": Color("5c3a1e"), "edge": Color("a87844"), "line": Color("c9a052"), "stairs": Color("5e6f3a"), "dais": Color("4a3018"), "chair": Color("3f2a17")},
  {"kind": "vault", "wall": Color("8a8a92"), "dark": Color("23232c"), "pit": Color("35353f"), "low": Color("45444f"), "high": Color("77757f"), "desk": Color("4a2f1c"), "edge": Color("94683c"), "line": Color("d8b660"), "stairs": Color("27407e"), "dais": Color("2a2f58"), "chair": Color("3a2416")},
  {"kind": "chequer", "wall": Color("7a4a26"), "dark": Color("2b170c"), "pit": Color("3b2a22"), "low": Color("5a2320"), "high": Color("8f3a33"), "desk": Color("6a3c1c"), "edge": Color("c08a4a"), "line": Color("edc65f"), "stairs": Color("d9d0bd"), "dais": Color("57201d"), "chair": Color("4c2812")},
  {"kind": "panel", "wall": WOOD, "dark": DARK, "pit": Color("06281e"), "low": Color("0e3a2c"), "high": Color("1f5e48"), "desk": WOOD, "edge": Color("a9794a"), "line": GOLD, "stairs": Color("6d2a2a"), "dais": Color("6d2a2a"), "chair": Color("4a2118")},
  {"kind": "iron", "wall": Color("33383f"), "dark": Color("14171b"), "pit": Color("23201f"), "low": Color("4a1c1f"), "high": Color("7b2c2e"), "desk": Color("2c2f35"), "edge": Color("8a919a"), "line": Color("d9a04c"), "stairs": Color("3a3f46"), "dais": Color("2a2d33"), "chair": Color("511d1e")},
  {"kind": "screens", "wall": Color("c9b79a"), "dark": Color("3a4652"), "pit": Color("22384f"), "low": Color("2b4d70"), "high": Color("5386b5"), "desk": Color("d8c6a6"), "edge": Color("f7ecd6"), "line": Color("7fc6f2"), "stairs": Color("2a5f92"), "dais": Color("23486e"), "chair": Color("2f4256")}]
 const FLAGS = [Color("b23a3a"), Color("2f6fb0"), Color("d8a93a"), Color("3f8a55"), Color("7a4a9a"), Color("d77a35")]

 func fan(mid, r0, r1, a0, a1, c):
  draw_colored_polygon(PackedVector2Array([mid + Vector2.from_angle(a0) * r0, mid + Vector2.from_angle(a0) * r1, mid + Vector2.from_angle(a1) * r1, mid + Vector2.from_angle(a1) * r0]), c)

 ## What stands along the wall.
 func wall(mid, wide):
  var line = look.line
  var post = func(n, step, fine, broad):
   for j in n + 1:
    var u = Vector2.from_angle(PI + PI * j / float(n))
    draw_line(mid + u * (wide - 13), mid + u * (wide - 2), Color(line, 0.55) if j % step == 0 else look.dark, broad if j % step == 0 else fine, true)
  match look.kind:
   "fire":
    # Tree trunks and the dark between them, lit from the fire.
    for j in 70:
     var h = absf(sin(j * 12.9898) * 43758.5453)
     draw_circle(mid + Vector2.from_angle(PI + PI * (j + 0.5) / 70.0) * (wide - 9 + 5.0 * (h - floorf(h))), 5.0 + 4.0 * fposmod(h * 7.0, 1.0), Color("2b2018").lerp(Color("5a4028"), fposmod(h * 3.0, 1.0)), true, -1.0, true)
    for j in 14: draw_circle(mid, 130.0 + j * 26.0, Color(1.0, 0.5, 0.15, 0.022), true, -1.0, true)
   "tents":
    for j in 22:
     var a = PI + PI * (j + 0.5) / 22.0
     var u = Vector2.from_angle(a)
     var over = u.orthogonal()
     draw_colored_polygon(PackedVector2Array([mid + u * (wide - 24) , mid + u * (wide - 2) + over * 17, mid + u * (wide - 2) - over * 17]), Color("a67c4e") if j % 2 else Color("8a6238"))
     draw_line(mid + u * (wide - 24), mid + u * (wide - 2), Color("4b3420"), 2.0, true)
    for j in 12: draw_circle(mid, 130.0 + j * 26.0, Color(1.0, 0.6, 0.25, 0.014), true, -1.0, true)
   "stones":
    for j in 26:
     var a = PI + PI * (j + 0.5) / 26.0
     fan(mid, wide - 22, wide - 3, a - 0.026, a + 0.026, Color("9a988c") if j % 3 else Color("b3b0a2"))
     if j % 2 == 0: fan(mid, wide - 16, wide - 8, a - 0.026, a + 0.147, Color("7f7d72"))
   "brick":
    for r in 3: for j in 80: if (j + r) % 2: fan(mid, wide - 13 + r * 4, wide - 10 + r * 4, PI + PI * j / 80.0, PI + PI * (j + 0.9) / 80.0, Color("c78f60"))
    for j in 21: draw_circle(mid + Vector2.from_angle(PI + PI * j / 20.0) * (wide - 18), 3.2, line, true, -1.0, true)
   "glaze":
    for j in 60: fan(mid, wide - 13, wide - 2 if j % 2 else wide - 7, PI + PI * j / 60.0, PI + PI * (j + 1) / 60.0, Color("2f74b8") if j % 2 else Color("173e6e"))
    for j in 30: draw_circle(mid + Vector2.from_angle(PI + PI * (j + 0.5) / 30.0) * (wide - 20), 3.4, line, true, -1.0, true)
   "marble":
    for j in 41:
     var at = mid + Vector2.from_angle(PI + PI * j / 40.0) * (wide - 11)
     draw_circle(at, 7.0, Color("8d8371"), true, -1.0, true)
     draw_circle(at, 5.6, Color("fbf6ea"), true, -1.0, true)
     draw_circle(at, 3.4, Color("e2d9c6"), true, -1.0, true)
   "shields":
    post.call(48, 4, 1.5, 3.0)
    for j in 20:
     var at = mid + Vector2.from_angle(PI + PI * (j + 0.5) / 20.0) * (wide - 13)
     var c = FLAGS[j % FLAGS.size()]
     draw_circle(at, 10.0, Color("2a1a0e"), true, -1.0, true)
     draw_circle(at, 8.6, c, true, -1.0, true)
     draw_line(at - Vector2(8, 0), at + Vector2(8, 0), c.lightened(0.45), 2.0, true)
     draw_circle(at, 2.8, line, true, -1.0, true)
   "vault":
    # Stained glass between the ribs, and its colours on the floor.
    for j in 24:
     var a = PI + PI * (j + 0.5) / 24.0
     var c = FLAGS[j % FLAGS.size()].lightened(0.15)
     fan(mid, wide - 40, wide - 14, a - 0.03, a + 0.03, Color(c, 0.13))
     fan(mid, wide - 13, wide - 3, a - 0.042, a + 0.042, c)
     draw_line(mid + Vector2.from_angle(a) * (wide - 13), mid + Vector2.from_angle(a) * (wide - 3), Color("23232c"), 1.5, true)
    for j in 25: draw_line(mid + Vector2.from_angle(PI + PI * j / 24.0) * (wide - 24), mid + Vector2.from_angle(PI + PI * j / 24.0) * wide, Color("b8b8c0"), 4.0, true)
   "chequer":
    post.call(60, 5, 1.5, 4.0)
    for j in 12:
     var a = PI + PI * (j + 0.5) / 12.0
     fan(mid, wide - 17, wide - 4, a - 0.035, a + 0.035, line)
     fan(mid, wide - 15, wide - 6, a - 0.029, a + 0.029, [Color("3e5c4a"), Color("55412f"), Color("35506c")][j % 3])
   "iron":
    for j in 49:
     var u = Vector2.from_angle(PI + PI * j / 48.0)
     draw_line(mid + u * (wide - 13), mid + u * (wide - 2), Color("747c86") if j % 4 == 0 else Color("1b1f24"), 3.0 if j % 4 == 0 else 1.5, true)
     if j % 4 == 2:
      draw_circle(mid + u * (wide - 17), 9.0, Color(1.0, 0.78, 0.4, 0.14), true, -1.0, true)
      draw_circle(mid + u * (wide - 13), 3.4, Color("ffdc9a"), true, -1.0, true)
   "screens":
    for j in 9:
     var a = PI + PI * (j + 0.5) / 9.0
     fan(mid, wide - 17, wide - 3, a - 0.1, a + 0.1, Color("101a26"))
     fan(mid, wide - 15, wide - 5, a - 0.095, a + 0.095, [Color("2f8fd0"), Color("3aa6a0"), Color("5a7fd6")][j % 3])
     for x in 3: fan(mid, wide - 13, wide - 11 + x * 2, a - 0.07 + x * 0.045, a - 0.045 + x * 0.045, Color(1, 1, 1, 0.65))
   _: post.call(48, 4, 1.5, 3.0)

 ## One tier of seats. Each is a step higher than the one before it, so it catches more light and drops a shadow inward.
 func tier(mid, r, px, a0, a1, up, side):
  draw_arc(mid, r, a0, a1, 120, look.low.lerp(look.high, up), px * 2.0 + 26.0, true)
  draw_arc(mid, r - px - 19.0, a0, a1, 120, Color(0, 0, 0, 0.34), 7.0, true)
  if look.kind in ["fire", "tents", "stones"]:
   # Nobody has a desk yet: they sit behind logs, hides or boulders.
   var n = maxi(3, int((a1 - a0) * r / (34.0 if look.kind == "stones" else 74.0)))
   for j in n:
    var b0 = lerpf(a0, a1, (j + 0.08) / n)
    var b1 = lerpf(a0, a1, (j + 0.92) / n)
    draw_arc(mid, r - px - 10.0, b0, b1, 12, look.dark, 11.0, true)
    draw_arc(mid, r - px - 10.0, b0, b1, 12, look.desk.lightened(0.09 * (j % 3)), 8.0, true)
    draw_arc(mid, r - px - 7.5, b0, b1, 12, Color(look.edge, 0.7), 1.5, true)
  else:
   # One long desk, curving with the tier.
   draw_arc(mid, r - px - 13.0, a0, a1, 120, look.dark, 7.0, true)
   draw_arc(mid, r - px - 7.0, a0, a1, 120, look.desk, 11.0, true)
   draw_arc(mid, r - px - 2.0, a0, a1, 120, look.edge, 1.5, true)
   draw_arc(mid, r - px - 12.0, a0, a1, 120, Color(look.line, 0.6), 1.2, true)
   if look.kind == "marble": for g in 2: draw_arc(mid, r + px * (0.3 + 0.5 * g), a0, a1, 120, Color(1, 1, 1, 0.28), 1.5, true)
   if look.kind == "glaze": for j in 40: if j % 2: draw_arc(mid, r - px - 7.0, lerpf(a0, a1, j / 40.0), lerpf(a0, a1, (j + 1) / 40.0), 6, Color("2f74b8"), 6.0, true)
   if look.kind == "screens": draw_arc(mid, r - px - 15.0, a0, a1, 120, Color(look.line, 0.45), 2.4, true)
   var u = Vector2.from_angle(a1 if side == 0 else a0)
   draw_line(mid + u * (r - px - 16), mid + u * (r - px - 1), look.edge.darkened(0.15), 5.0, true)

 ## The way down between the two halves.
 func aisle(mid, wide):
  var u = Vector2.from_angle(PI * 1.5)
  var over = u.orthogonal()
  if look.kind in ["fire", "tents", "stones"]:
   # Trodden ground, and flat stones once somebody has laid them.
   draw_line(mid + u * 104, mid + u * (wide - 14), look.stairs, 24.0, true)
   for j in range(112, int(wide) - 18, 15): draw_circle(mid + u * j + over * (6.0 if j % 2 else -6.0), 5.0 if look.kind == "stones" else 2.4, Color(look.edge, 0.55), true, -1.0, true)
   return
  draw_line(mid + u * 104, mid + u * (wide - 14), look.stairs, 26.0, true)
  if look.kind == "chequer":
   for j in range(104, int(wide) - 18, 13): for x in 2: if (int(j / 13.0) + x) % 2: draw_rect(Rect2(mid + u * j + Vector2(-13 + x * 13, -13), Vector2(13, 13)), Color("3a3230"))
  else: for j in range(108, int(wide) - 16, 11): draw_line(mid + u * j - over * 13, mid + u * j + over * 13, Color(0, 0, 0, 0.28), 2.0, true)
  for x in [-14, 14]: draw_line(mid + u * 104 + over * x, mid + u * (wide - 14) + over * x, Color(look.line, 0.8), 1.5, true)

 ## Where the officers sit.
 func dais(mid):
  draw_circle(mid, 116, Color(0, 0, 0, 0.3), true, -1.0, true)
  match look.kind:
   "fire", "tents":
    for j in 9: draw_circle(mid, 170.0 - j * 9.0, Color(1.0, 0.45, 0.1, 0.035), true, -1.0, true)
    draw_circle(mid, 108, look.dais, true, -1.0, true)
    # Embers under and around them, and tongues of flame at the rim.
    for j in 7: draw_circle(mid, 96.0 - j * 11.0, Color(1.0, 0.35 + 0.07 * j, 0.08, 0.16), true, -1.0, true)
    for j in 30:
     var u = Vector2.from_angle(TAU * j / 30.0)
     var tall = 12.0 + 9.0 * absf(sin(j * 2.7))
     draw_colored_polygon(PackedVector2Array([mid + u * 78 + u.orthogonal() * 5, mid + u * (78 + tall), mid + u * 78 - u.orthogonal() * 5]), Color(1.0, 0.62, 0.18, 0.75))
    for j in 26: draw_circle(mid + Vector2.from_angle(TAU * j / 26.0) * 105, 9.5, Color("5d564c").lightened(0.12 * (j % 3)), true, -1.0, true)
    return
   "stones":
    draw_circle(mid, 110, look.dais, true, -1.0, true)
    for j in 3: draw_arc(mid, 98 - j * 22, 0, TAU, 80, Color(look.edge, 0.35), 3.0, true)
    for j in 18: draw_circle(mid + Vector2.from_angle(TAU * j / 18.0) * 105, 10.0, Color("99968a").lightened(0.1 * (j % 2)), true, -1.0, true)
    return
  draw_circle(mid, 110, look.wall, true, -1.0, true)
  draw_circle(mid, 105, look.stairs, true, -1.0, true)
  draw_arc(mid, 99, 0, TAU, 90, look.line, 1.5, true)
  draw_circle(mid, 94, look.pit, true, -1.0, true)
  if look.kind in ["glaze", "brick"]:
   # A star of eight points, as on the gates of the old cities.
   for j in 8:
    var u = Vector2.from_angle(TAU * j / 8.0)
    draw_colored_polygon(PackedVector2Array([mid + u.orthogonal() * 16, mid + u * 88, mid - u.orthogonal() * 16]), Color(look.line, 0.3))
  elif look.kind == "vault":
   for j in 12:
    draw_arc(mid + Vector2.from_angle(TAU * j / 12.0) * 62, 22, 0, TAU, 40, Color(look.line, 0.4), 1.5, true)
  elif look.kind == "chequer":
   for j in 24: fan(mid, 66, 90, TAU * j / 24.0, TAU * (j + 1) / 24.0, Color("d9d0bd", 0.55) if j % 2 else Color("2b211f", 0.8))
  elif look.kind == "iron":
   for j in 32: fan(mid, 84, 92, TAU * j / 32.0, TAU * (j + 0.5) / 32.0, Color(look.line, 0.7))
  else:
   if look.kind == "screens":
    # The globe on the emblem of the nations.
    for j in 3: draw_arc(mid, 24 + j * 22, 0, TAU, 70, Color(look.line, 0.35), 1.2, true)
    for j in 4: draw_line(mid - Vector2.from_angle(PI * j / 4.0) * 68, mid + Vector2.from_angle(PI * j / 4.0) * 68, Color(look.line, 0.35), 1.2, true)
   for side in [-1, 1]:
    # Laurel to either side of the officers.
    for j in 9:
     var u = Vector2.from_angle(PI * 0.5 + side * (0.62 + j * 0.23))
     for x in [-1, 1]:
      var leaf = u.rotated(PI * 0.5 * side + x * 0.65)
      draw_line(mid + u * 82, mid + u * 82 + leaf * 11, Color(look.line, 0.55), 3.5, true)

 ## Three stations: the first ring over the home world, the hall of the stars, and the hall of the galaxy.
 const BEAMS = [[Color("66e6ff"), Color("c79bff"), Color("060a18"), Color("2b3550")], [Color("ffd27a"), Color("7ff0c0"), Color("140b1c"), Color("4a3a52")], [Color("ff9df0"), Color("9ab8ff"), Color("04040a"), Color("e8e6f4")]]
 func beam(j): return BEAMS[clampi(age - 12, 0, 2)][j]
 func station(mid, wide):
  var glow = beam(0)
  half(mid, wide, beam(2))
  draw_line(mid - Vector2(wide, 0), mid + Vector2(wide, 0), Color("8fa3c8"), 2.0, true)
  # Stars through the glass floor.
  var rng = RandomNumberGenerator.new()
  rng.seed = 7
  for k in 260:
   var at = mid + Vector2.from_angle(PI + rng.randf() * PI) * sqrt(rng.randf()) * (wide - 16)
   draw_circle(at, rng.randf_range(0.4, 1.5), Color(Color("cfe4ff").lerp(Color("ffdcb0"), rng.randf()), rng.randf_range(0.25, 0.9)))
  if age <= 12: orbits(mid, wide, glow)
  elif age >= 14: web(mid, 124.0, wide - 22.0, PI + 0.03, TAU - 0.03, 95, rng, 1.0)
  # The hull: plated metal with lamps set in it.
  draw_arc(mid, wide - 7, PI, TAU, 180, beam(3), 14.0, true)
  draw_arc(mid, wide - 1, PI, TAU, 180, Color("8fa3c8"), 1.5, true)
  draw_arc(mid, wide - 14, PI, TAU, 180, Color(glow, 0.8), 1.5, true)
  for k in 61:
   var u = Vector2.from_angle(PI + PI * k / 60.0)
   if k % 5: draw_line(mid + u * (wide - 12), mid + u * (wide - 3), Color("10172a"), 1.5, true)
   else: draw_circle(mid + u * (wide - 7), 2.6, glow, true, -1.0, true)
  for side in 2:
   var a0 = ends(side)[0]
   var a1 = ends(side)[1]
   var tone = beam(side)
   for ring in rings[side]:
    var r = ring[0]
    var px = ring[1]
    # A bank of platforms: glass deck, lit edge, and the shadow of the gulf under it.
    draw_arc(mid, r, a0, a1, 120, Color("1a2645d8"), px * 2.0 + 18.0, true)
    draw_arc(mid, r + px + 9.0, a0, a1, 120, Color(tone, 0.35), 1.2, true)
    draw_arc(mid, r - px - 9.0, a0, a1, 120, Color(tone, 0.95), 2.4, true)
    draw_arc(mid, r - px - 13.0, a0, a1, 120, Color(tone, 0.16), 7.0, true)
    for e in [a1 if side == 0 else a0]:
     var u = Vector2.from_angle(e)
     draw_line(mid + u * (r - px - 9), mid + u * (r + px + 9), Color(tone, 0.8), 2.0, true)
  if age == 13:
   # Ribs of a dome of glass, closed over the seats.
   for j in 13: draw_line(mid + Vector2.from_angle(PI + PI * j / 12.0) * 120, mid + Vector2.from_angle(PI + PI * j / 12.0) * (wide - 14), Color(glow, 0.13), 1.5, true)
   for j in 4: draw_arc(mid, lerpf(170.0, wide - 60.0, j / 3.0), PI, TAU, 90, Color(glow, 0.1), 1.2, true)
   # Arms of the galaxy sweep over the whole hall.
   for j in 1800:
    var f = pow(rng.randf(), 0.6)
    var a = f * 4.4 + PI * (j % 2) + rng.randfn(0.0, 0.2)
    var at = mid + Vector2.from_angle(a) * f * (wide - 20)
    if at.y < mid.y - 2: draw_circle(at, rng.randf_range(0.5, 1.7), Color(Color("ffe6bd").lerp(tone_of(f), f), 0.5))
  draw_line(mid - Vector2(wide, 0), mid + Vector2(wide, 0), Color("8fa3c8"), 2.0, true)
  # Bridges of light cross the gulf between the two banks.
  for e in [PI * 1.5]:
   var u = Vector2.from_angle(e)
   var over = u.orthogonal()
   draw_line(mid + u * 112, mid + u * (wide - 15), Color(glow, 0.13), 24.0, true)
   for x in [-12, 12]: draw_line(mid + u * 112 + over * x, mid + u * (wide - 15) + over * x, Color(glow, 0.75), 1.4, true)
   for k in range(122, int(wide) - 18, 16): draw_line(mid + u * k - over * 8, mid + u * k + over * 8, Color(glow, 0.3), 1.4, true)
  # Under the officers: the sun, the galaxy, or the web of all galaxies, as far as the age reaches.
  draw_circle(mid, 114, Color("0b1228"), true, -1.0, true)
  if age <= 12: sun(mid)
  elif age >= 14: web(mid, 4.0, 102.0, 0.0, TAU, 44, rng, 0.62)
  else:
   for k in 5: draw_circle(mid, 100 - k * 18, Color(0.35, 0.55, 1.0, 0.05 + 0.02 * k), true, -1.0, true)
   for k in 90:
    var f = k / 90.0
    for side in 2: draw_circle(mid + Vector2.from_angle(f * 5.2 + PI * side) * f * 96.0, 15.0 - 7.0 * f, Color(Color("ffd9b0").lerp(Color("a06cff"), f), 0.07), true, -1.0, true)
   for k in 900:
    var f = pow(rng.randf(), 0.7)
    var a = f * 5.2 + PI * (k % 2) + rng.randfn(0.0, 0.2)
    draw_circle(mid + Vector2.from_angle(a) * f * 100.0, rng.randf_range(0.5, 1.6), Color(Color("ffe6bd").lerp(Color("ff9df0") if k % 5 == 0 else Color("8fbcff"), f), 0.85))
   for k in 8: draw_circle(mid, 26 - k * 3.0, Color(1.0, 0.92, 0.75, 0.12), true, -1.0, true)
  draw_arc(mid, 112, 0, TAU, 110, glow, 2.0, true)
  for k in 36:
   var u = Vector2.from_angle(TAU * k / 36.0)
   draw_line(mid + u * 104, mid + u * (108 if k % 3 else 100), Color(glow, 0.7), 1.2, true)

 ## The planetary hall lies in the plane of the home system: its planets go round the sun in the middle.
 const PLANETS = [[Color("b9a58e"), 6.0, 1.86, false], [Color("e6c07a"), 9.0, 1.3, false], [Color("4f9be0"), 10.0, 1.62, false], [Color("d2694a"), 8.0, 1.2, false], [Color("d9a878"), 19.0, 1.38, false], [Color("e8d3a0"), 15.0, 1.74, true], [Color("8fd8e0"), 12.0, 1.13, false]]
 func orbits(mid, wide, glow):
  for j in PLANETS.size():
   var row = PLANETS[j]
   var r = lerpf(138.0, wide - 42.0, j / float(PLANETS.size() - 1))
   draw_arc(mid, r, PI, TAU, 140, Color(glow, 0.26), 1.2, true)
   var at = mid + Vector2.from_angle(PI * row[2]) * r
   # The trail it leaves along its way.
   for k in 14: draw_arc(mid, r, PI * row[2] - 0.03 * (k + 1), PI * row[2] - 0.03 * k, 4, Color(row[0], 0.6 * (1.0 - k / 14.0)), 2.0, true)
   draw_circle(at, row[1] + 3.0, Color(row[0], 0.16), true, -1.0, true)
   draw_circle(at, row[1], row[0].darkened(0.45), true, -1.0, true)
   # Its day side faces the sun.
   for k in 5: draw_circle(at + (mid - at).normalized() * row[1] * 0.07 * (k + 1), row[1] * (0.92 - 0.08 * k), row[0].darkened(0.3 - 0.07 * k), true, -1.0, true)
   if row[3]:
    draw_set_transform(at, 0.45, Vector2(1.0, 0.34))
    for x in 2: draw_arc(Vector2.ZERO, row[1] * (1.55 + 0.3 * x), 0, TAU, 50, Color("f2e2b8", 0.75), 2.4, true)
    draw_set_transform(Vector2.ZERO)

 ## The cosmic web: threads of galaxies between the knots where clusters gather, and the dark voids they leave.
 func web(mid, inner, outer, a0, a1, n, rng, size_):
  var knots = []
  # In the half circle of the hall nothing hangs below the floor line.
  var floor_ = mid.y - 6.0 if a0 > 0.0 else INF
  var kept = func(q): return Vector2(q.x, minf(q.y, floor_))
  # The knots keep their distance from each other, which is what opens the voids.
  for k in n * 14:
   var at = Vector2.from_angle(rng.randf_range(a0, a1)) * sqrt(rng.randf_range(inner * inner, outer * outer))
   if knots.all(func(q): return q.distance_to(at) > outer * 1.15 / sqrt(n)): knots.append(at)
   if knots.size() >= n: break
  var done = {}
  for j in knots.size():
   var near = range(knots.size())
   near.sort_custom(func(a, b): return knots[a].distance_squared_to(knots[j]) < knots[b].distance_squared_to(knots[j]))
   for i in near.slice(1, 4):
    var key = Vector2i(mini(i, j), maxi(i, j))
    if done.has(key): continue
    done[key] = true
    var a = knots[j]
    var b = knots[i]
    var bend = (b - a).orthogonal() * rng.randf_range(-0.16, 0.16)
    var line = PackedVector2Array()
    for k in 13:
     var f = k / 12.0
     line.append(kept.call(mid + a.lerp(b, f) + bend * sin(f * PI)))
    draw_polyline(line, Color("8a5cff", 0.1), 9.0 * size_, true)
    draw_polyline(line, Color("c79bff", 0.2), 3.5 * size_, true)
    draw_polyline(line, Color("ffc9f4", 0.42), 1.1, true)
    for k in int(a.distance_to(b) / 3.4):
     var f = rng.randf()
     draw_circle(kept.call(mid + a.lerp(b, f) + bend * sin(f * PI) + Vector2(rng.randfn(), rng.randfn()) * 2.2 * size_), rng.randf_range(0.5, 1.3), Color(Color("ffd9f6") if k % 3 else Color("9ab8ff"), 0.8), true, -1.0, true)
  for j in knots.size():
   var r = rng.randf_range(2.0, 4.6) * size_
   for k in 4: draw_circle(mid + knots[j], r * (3.6 - 0.7 * k), Color(Color("ff9df0").lerp(Color("fff0d0"), k / 3.0), 0.13), true, -1.0, true)
   draw_circle(mid + knots[j], r, Color("fff4e2"), true, -1.0, true)

 ## A sun with its flares, and planets on their way round it.
 func sun(mid):
  for k in 10: draw_circle(mid, 100 - k * 5.0, Color(1.0, 0.5 + 0.03 * k, 0.12, 0.07), true, -1.0, true)
  for k in 28:
   var u = Vector2.from_angle(TAU * k / 28.0)
   var tall = 64.0 + 14.0 * absf(sin(k * 2.3)) + (10.0 if k % 4 == 0 else 0.0)
   draw_colored_polygon(PackedVector2Array([mid + u.rotated(-0.09) * 54, mid + u * tall, mid + u.rotated(0.09) * 54]), Color(1.0, 0.62, 0.2, 0.7))
  for k in 12: draw_circle(mid, 60 - k * 4.0, Color("f0701c").lerp(Color("fff3c4"), k / 11.0), true, -1.0, true)
  for k in 4:
   var r = 82.0 + k * 7.5
   var at = mid + Vector2.from_angle(0.7 + k * 1.75) * r
   draw_arc(mid, r, 0, TAU, 90, Color("ffd27a", 0.3), 1.0, true)
   draw_circle(at, [3.0, 4.2, 5.2, 3.6][k], [Color("c9a27a"), Color("6fb4e8"), Color("e0b070"), Color("8fe0d0")][k], true, -1.0, true)

 func tone_of(f): return beam(1).lerp(beam(0), f)

 func seat(s, mid):
  var pt = s[0]
  var row = s[1]
  var px = s[2]
  var officer = s.size() > 4
  var out = Vector2.UP if officer else (pt - mid).normalized()
  var over = out.orthogonal()
  # The chair, seen from straight above: an even rim round whoever sits in it, on the very same centre.
  var rim = px + maxf(4.0, px * 0.12)
  if space:
   var tone = Color("ffd98a") if officer else (beam(0) if pt.x < mid.x else beam(1))
   var hex = PackedVector2Array()
   for k in 7: hex.append(pt + Vector2.from_angle(TAU * k / 6.0 + out.angle()) * (rim + 5.0))
   draw_colored_polygon(hex.slice(0, 6), Color("22304f") if row.known else Color("161d30"))
   draw_polyline(hex, Color(tone, 0.95 if row.known else 0.35), 1.8, true)
  else: draw_circle(pt, rim, look.chair if officer or row.known else Color("2a2f33"), true, -1.0, true)
  if not space: draw_arc(pt, rim, 0, TAU, 64, Color(look.line, 0.75) if officer else look.chair.lightened(0.22) if row.known else Color("4b555a"), 1.5, true)
  # Tablets of clay from the first cities on, then parchment, paper, and screens at last.
  if not officer and not space and age >= 3:
   var desk = pt - out * (px + 8.0)
   var u = clampf(px / 30.0, 0.45, 1.0)
   for x in [-1, 1]: draw_colored_polygon(PackedVector2Array([desk + over * x * px * 0.62 - over * 5 * u - out * 3.5 * u, desk + over * x * px * 0.62 + over * 5 * u - out * 3.5 * u, desk + over * x * px * 0.62 + over * 4 * u + out * 3.5 * u, desk + over * x * px * 0.62 - over * 4 * u + out * 3.5 * u]), Color("e9e2cf") if row.known else Color("8d8f88"))
  if not row.known:
   # Someone sits here whom you have not met.
   draw_circle(pt, px, Color("0d1a3c") if space else look.pit.darkened(0.2), true, -1.0, true)
   for k in 14: draw_arc(pt, px, TAU * k / 14.0, TAU * (k + 0.6) / 14.0, 6, Color("b9cfc6"), 1.5, true)
  else:
   draw_circle(pt, px + maxf(1.6, px * 0.055), row.tint, true, -1.0, true)
   draw_circle(pt, px, Color("172c5c") if space else look.pit.lightened(0.08), true, -1.0, true)
   if s[3]:
    var shape = PackedVector2Array()
    var uv = PackedVector2Array()
    for k in 48:
     var v = Vector2.from_angle(TAU * k / 48.0)
     shape.append(pt + v * px)
     uv.append((FACE + v * SPAN) if not s[3] is ViewportTexture else Vector2(0.5, 0.5) + v * 0.48)
    draw_colored_polygon(shape, Color.WHITE, uv, s[3])
   else: draw_string(ui.ROMAN, pt + Vector2(-px, px * 0.36), "?", HORIZONTAL_ALIGNMENT_CENTER, px * 2.0, int(px), Color(ui.MUTED, 0.8))

 func plates(s):
  var pt = s[0]
  var row = s[1]
  var px = s[2]
  # A nameplate stands on the desk, wherever there is room to read it.
  if s.size() < 5 and px >= 25.0 and row.get("name", ""):
   var f = 11 if px >= 32.0 else 10
   # A long name is written smaller rather than cut short.
   while f > 6 and ui.BODY.get_string_size(row.name, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + 6 > px * 2.3: f -= 1
   var w = minf(px * 2.3, ui.BODY.get_string_size(row.name, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + 10)
   var at = pt + Vector2(0, px - 3)
   draw_rect(Rect2(at - Vector2(w / 2, 0), Vector2(w, f + 5)), Color("f0e6cd"))
   draw_rect(Rect2(at - Vector2(w / 2, 0), Vector2(w, f + 5)), Color("8a5d36"), false, 1.0)
   draw_string(ui.BODY, at + Vector2(-w / 2, f + 1), row.name, HORIZONTAL_ALIGNMENT_CENTER, w, f, Color("2a1a10"))
  if row.votes > 0:
   var tag = pt + Vector2(px * 0.76, -px * 0.7)
   var q = clampf(px * 0.3, 7.0, 11.0)
   draw_circle(tag, q, Color("142133"), true, -1.0, true)
   draw_string(ui.BODY, tag + Vector2(-q, q * 0.45), str(row.votes), HORIZONTAL_ALIGNMENT_CENTER, q * 2.0, int(q * 1.3), Color("ffe9b6"))

## Where the face lies in a ruler's picture, and how much of the picture a round frame shows.
const FACE = Vector2(0.5, 0.51)
const SPAN = 0.42

## The face of someone from another world, taken from the figure itself.
static func bust(app, hall, id):
 var sim = app.sim
 var vp = SubViewport.new()
 vp.own_world_3d = true
 vp.size = Vector2i(160, 160)
 vp.msaa_3d = Viewport.MSAA_4X
 vp.render_target_update_mode = SubViewport.UPDATE_ONCE
 hall.add_child(vp)
 var sun = DirectionalLight3D.new()
 sun.rotation = Vector3(-0.6, 0.5, 0)
 sun.light_energy = 1.3
 vp.add_child(sun)
 var world = WorldEnvironment.new()
 world.environment = Environment.new()
 world.environment.background_mode = Environment.BG_COLOR
 world.environment.background_color = Color(sim.Starfolk.row(sim, sim.Starfolk.called(sim, id)).color).darkened(0.72)
 world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 world.environment.ambient_light_color = Color("c8d2e4")
 world.environment.ambient_light_energy = 0.55
 vp.add_child(world)
 var body = sim.Aliens.figure(sim.Starfolk.body(sim, sim.Starfolk.called(sim, id)))
 vp.add_child(body)
 body.rotation.y = -0.3
 var cam = Camera3D.new()
 vp.add_child(cam)
 cam.fov = 30
 cam.look_at_from_position(Vector3(0, 0.62, 2.35), Vector3(0, 0.5, 0))
 return vp.get_texture()

static func picture(app, id):
 var sim = app.sim
 var key = sim.CIVS[sim.players[id].civ][6] if id < sim.players.size() else Troupe.of_post(sim, sim.posts[id - sim.players.size()])
 var path = "res://art/faces/%s.webp" % key.to_lower()
 return load(path) if ResourceLoader.exists(path) else null

## The council hall and the intelligence office share one window.
static func tabs(app, d, now):
 for j in 2: app.ui.btn(d, ["World council", "Intelligence"][j], 28 + j * 142, 18, 136, 34, app.open.bind(["Diplomacy", "Intelligence"][j]), 3 if j == now else 0, "", 15)

static func council(app):
 var sim = app.sim
 var ui = app.ui
 var sc = sim.statecraft
 var open = sc.congress_open(sim)
 var c = sc.state(sim) if open else {}
 var p = sim.p
 var frame = app.frame(sc.title(sim) if open else "Diplomacy", 1280, 784)
 tabs(app, frame, 0)
 var benches = sc.benches(sim)
 var all = benches.reduce(func(a, b): return a + b.votes, 0)
 var lines = maxi(1, maxi(c.active.size() + c.waiting.size(), c.history.size())) if open else 0
 var poll_open = open and not c.election.is_empty()
 # A larger world meets in a larger hall.
 var hw = hall_size(sim.players.size())
 var wide = hw / 2 + 132
 var tall = wide + 20 + (416 + 72 * int(not sc.veto_list(sim, p.id).is_empty()) + 180 * int(poll_open) + lines * 24 + 72 + 66 * c.get("motions", []).size() if open else 0)
 # The hall in the middle, and everything about the council below it.
 var d = ui.scroll(frame, 24, 72, 1240, 700, tall)
 app.keep_scroll(d)
 # With nothing below it the hall takes the middle of the window.
 var hall = ui.put(d, Chamber.new(), 616 - hw / 2, 4 if open else maxi(4, (700 - wide) / 2), hw, wide)
 hall.ui = ui
 seat_all(app, hall, benches, c, open)
 var stars = open and sc.in_space(sim)
 ui.txt(d, "SPACE CIVILIZATIONS" if stars else "PEOPLES", 8, 12, 300, 26, 15, ui.GOLD)
 ui.txt(d, "STAR STATES" if stars else "CITY STATES", 916, 12, 300, 26, 15, ui.GOLD, false, 2)
 for k in 5:
  ui.txt(d, "●", 1100, 62 + k * 23, 20, 24, 18, TIES[k][1])
  ui.txt(d, TIES[k][0], 1122, 62 + k * 23, 100, 24, 14, ui.TEXT)
 var y = wide + 20
 if not open: return
 ui.txt(d, "Next session on turn %d   ·   %d votes in the hall   ·   you cast %d%s" % [c.next, all, sc.votes_of(sim, p.id), rota(app, c)], 8, y, 1208, 28, 17, ui.PALE, false, 1)
 y = membership(app, d, c, y + 34, benches) - 36
 for n in 2: resolution(app, ui.panel(d, 8 + 610 * n, y + 36, 598, 166, ui.BLUE, ui.GOLD), c, n, benches)
 y += 216
 # What the president and the vice president put to the session after this one.
 ui.txt(d, "For the following session", 8, y - 6, 590, 30, 18, ui.PALE, true)
 for n in 2: drafted(app, ui.panel(d, 8 + 610 * n, y + 26, 598, 84, ui.BLUE, ui.SEA), c, n)
 y += 126
 var strike = sc.veto_list(sim, p.id)
 if strike:
  var bar = ui.panel(d, 8, y, 1208, 58, ui.BLUE, ui.GOLD)
  ui.txt(bar, "You presided over the last session. Veto one result:", 16, 16, 460, 26, 16, ui.PALE)
  for j in strike.size(): ui.btn(bar, "Veto   ·   " + strike[j], 480 + j * 360, 9, 350, 40, app.veto.bind(strike[j]), 0, "Strike it down. You may do this once for each session, until the next one sits")
  y += 72
 # A world election takes a place of its own below, when there is one.
 if poll_open:
  poll(app, ui.panel(d, 8, y, 1208, 166, ui.BLUE, ui.GOLD), "WORLD ELECTION   ·   MORE THAN HALF OF %d VOTES WINS THE GAME" % all, c.election, func(b): return sc.election_vote(sim, b, c), app.ballot, benches, all)
  y += 180
 var force = c.active.map(func(k): return "%s   ·   %s   ·   %d more session%s" % [sc.label(sim, {"kind": k, "target": c.target}), sc.tip(k), maxi(1, c.until.get(k, c.session + 1) - c.session), "" if c.until.get(k, 0) - c.session <= 1 else "s"])
 force += c.waiting.map(func(w): return "%s   ·   takes effect on turn %d" % [sc.label(sim, w), w.turn])
 for side in 2:
  var x = 8 + 610 * side
  ui.txt(d, ["In force", "Past sessions"][side], x, y, 590, 30, 18, ui.PALE, true)
  var list = force if side == 0 else c.history
  for j in list.size(): ui.fit(ui.txt(d, list[j], x, y + 34 + j * 24, 590, 24, 14, ui.TEXT), 590)
  if list.is_empty(): ui.txt(d, "None yet", x, y + 34, 590, 24, 14, ui.MUTED)

## Your own seat, and whose seat is in doubt.
static func membership(app, d, c, y, benches):
 var ui = app.ui
 var sim = app.sim
 var sc = sim.statecraft
 var me = sim.p.id
 var bar = ui.panel(d, 8, y, 1208, 62, ui.BLUE, ui.SEA if sc.sits(sim, me) else Color("ff8a70"))
 if sc.sits(sim, me):
  ui.txt(bar, "You are a member", 16, 18, 420, 26, 17, ui.PALE, true)
  var foes = benches.filter(func(b): return b.voice == b.id and b.id != me and b.id < sim.players.size() and sim.met(sim.p, sim.players[b.id]) and sc.accuse_check(sim, me, b.id) == "")
  if foes: ui.choose(bar, 640, 14, 290, 34, ["Call for an expulsion"] + foes.map(func(b): return b.name), 0, func(j): if j: app.council_accuse.call_deferred(foes[j - 1].id), "The hall votes at the next session. Whoever you name will resent it")
  ui.btn(bar, "Press again to leave" if app.walking_out else "Leave the council", 944, 11, 250, 40, app.council_leave, 5 if app.walking_out else 0, "You lose your votes and any office, and cannot win a world election.\nNo resolution binds you or helps you, but an embargo still reaches you.\nEvery member thinks less of you, and trade with them earns a quarter less")
 else:
  var e = sc.standing(sim, me)
  var why = sc.return_check(sim, me)
  ui.txt(bar, "You were thrown out on turn %d" % e.turn if e.why == "Expelled" else "You left on turn %d" % e.turn, 16, 6, 480, 26, 17, Color("ff9d86"), true)
  ui.txt(bar, "No votes, no resolutions for or against you, and trade with members earns %s less" % ("half" if e.why == "Expelled" else "a quarter"), 16, 33, 760, 22, 13, ui.MUTED)
  ui.btn(bar, "Ask for a seat", 944, 11, 250, 40, app.council_return if why == "" else Callable(), 1 if why == "" else 4, why if why else "The hall votes on it at the next session")
 y += 70
 var list = c.get("motions", [])
 for n in list.size():
  var m = list[n]
  var about = sc.tally(sim, m, benches)
  var row = ui.panel(d, 8, y, 1208, 58, ui.BLUE, Color("ff8a70") if m.kind == "Expel" else ui.GOLD)
  var name = "you" if m.who == me else sim.label(m.who)
  ui.fit(ui.txt(row, "Throw %s out" % name if m.kind == "Expel" else "Give %s a seat again" % name, 16, 6, 560, 26, 17, ui.PALE, true), 556)
  ui.txt(row, "Asked by %s   ·   about %d for, %d against" % ["you" if m.by == me else sim.label(m.by), about[0], about[1]], 16, 32, 640, 22, 13, ui.SEA if about[0] > about[1] else ui.MUTED)
  if m.who == me: ui.txt(row, "You have no vote in this", 850, 18, 340, 24, 14, ui.MUTED, false, 2)
  elif sc.sits(sim, me):
   var v = m.votes.get(me, -1)
   ui.btn(row, "Vote yes", 850, 9, 170, 40, app.council_motion.bind(n, 1), 3 if v == 1 else 0)
   ui.btn(row, "Vote no", 1026, 9, 170, 40, app.council_motion.bind(n, 0), 3 if v == 0 else 0)
  y += 66
 return y

## Who takes the chair next, and when.
static func rota(app, c):
 var sim = app.sim
 var id = c.get("vice", -1)
 if id < 0: return ""
 var who = "you take the presidency" if id == sim.p.id else "%s the presidency" % ((sim.CIVS[sim.players[id].civ][0] + " takes") if sim.met(sim.p, sim.players[id]) else "a people you have not met takes")
 var left = sim.statecraft.term_left(c)
 return "   ·   %s after %s" % [who, "this session" if left == 1 else "%d sessions" % left]

static func known_ids(app):
 var sim = app.sim
 return range(sim.players.size() + sim.posts.size()).filter(func(i): return i != sim.active and app.met(i) and (not sim.players[i].has("dormant") and sim.met(sim.p, sim.players[i]) if i < sim.players.size() else not sim.posts[i - sim.players.size()].get("fallen", false)))

## The choice of the president (0) or the vice president (1) for the next session.
static func drafted(app, box, c, n):
 var ui = app.ui
 var sim = app.sim
 var sc = sim.statecraft
 var role = ["PRESIDENT", "VICE PRESIDENT"][n]
 if n >= c.drafts.size():
  ui.txt(box, "No " + role.to_lower(), 16, 28, 560, 30, 16, ui.MUTED, false, 1)
  return
 var x = c.drafts[n]
 var by = sim.players[x.by]
 var mine = x.by == sim.p.id
 var known = mine or sim.met(sim.p, by)
 if known: app.face(box, sim.CIVS[by.civ][6], 14, 20, 44)
 ui.txt(box, "%s   ·   %s" % [role, "YOU CHOOSE" if mine else (sim.label(x.by).to_upper() if known else "NOT MET")], 70, 8, 516, 20, 12, ui.GOLD)
 if not mine:
  ui.fit(ui.txt(box, sc.label(sim, x) if x.kind else "Nothing proposed", 70, 28, 512, 34, 20, ui.PALE, true), 512)
  return
 var list = sc.open_list(sim, by)
 if x.kind and x.kind not in list: list.push_front(x.kind)
 ui.choose(box, 70, 34, 512, 34, list if list else ["Nothing left to propose"], maxi(0, list.find(x.kind)), func(j): if list: app.lay.call_deferred(n, list[j]), "Choose what the hall votes on next", list.map(func(k): return "%s. %s" % [sc.tip(k), sc.timing(k)]))

## One of the two resolutions before the hall, on which everyone votes.
static func resolution(app, box, c, n, benches):
 var ui = app.ui
 var sim = app.sim
 var sc = sim.statecraft
 if n >= c.slots.size():
  ui.txt(box, "Nothing before the hall" if not c.slots else "Only one resolution this session", 16, 60, 560, 40, 16, ui.MUTED, false, 1)
  return
 var x = c.slots[n]
 var by = sim.players[x.by]
 var mine = x.by == sim.p.id
 var known = mine or sim.met(sim.p, by)
 if known: app.face(box, sim.CIVS[by.civ][6], 14, 12, 44)
 ui.txt(box, "%s%s" % ["YOUR RESOLUTION" if mine else "PROPOSED BY " + (sim.label(x.by).to_upper() if known else "A PEOPLE YOU HAVE NOT MET"), "   ·   " + sc.timing(x.kind).to_upper() if x.kind else ""], 70, 8, 516, 20, 12, ui.GOLD)
 ui.fit(ui.txt(box, sc.label(sim, x) if x.kind else "Nothing proposed", 70, 28, 512, 34, 22, ui.PALE, true), 512)
 if not x.kind: return
 ui.fit(ui.txt(box, sc.tip(x.kind), 16, 72, 566, 26, 15, ui.TEXT), 566)
 var v = x.votes.get(sim.p.id, -1)
 var yes = 0
 var no = 0
 for b in benches:
  if sc.bench_vote(sim, b, x): yes += b.votes
  else: no += b.votes
 var seated = sc.sits(sim, sim.p.id)
 ui.btn(box, "Vote yes", 16, 112, 170, 40, app.vote.bind(n, 1) if seated else Callable(), 3 if v == 1 else 0)
 ui.btn(box, "Vote no", 194, 112, 170, 40, app.vote.bind(n, 0) if seated else Callable(), 3 if v == 0 else 0)
 ui.txt(box, "About %d for, %d against\nYou cast %d" % [yes, no, sc.votes_of(sim, sim.p.id)], 376, 110, 206, 44, 14, ui.SEA if yes > no else ui.MUTED, false, 2)

## An election before the hall: a face and a tally for each who stands.
static func poll(app, box, title, e, how, act, benches, all):
 var ui = app.ui
 var sim = app.sim
 ui.fit(ui.txt(box, title, 16, 8, box.size.x - 32, 20, 12, ui.GOLD), box.size.x - 32)
 var tally = {}
 for b in benches: tally[how.call(b)] = tally.get(how.call(b), 0) + b.votes
 var choice = how.call({"voice": sim.p.id, "id": sim.p.id})
 var wide = (box.size.x - 24.0) / maxi(1, e.field.size())
 for j in e.field.size():
  var id = e.field[j]
  var back = tally.get(id, 0)
  var known = id == sim.p.id or sim.met(sim.p, sim.players[id])
  var b = ui.btn(box, "", 12 + j * wide, 34, wide - 8, 120, act.bind(id), 3 if choice == id else 0, "Give your votes to " + (sim.label(id) if known else "someone you have not met"))
  var px = 60 if wide > 170 else 40
  if known: app.face(b, sim.CIVS[sim.players[id].civ][6], 8, 10, px)
  ui.txt(b, sim.CIVS[sim.players[id].civ][1] if known else "Not met", px + 16, 8, wide - px - 30, 46, 14 if wide > 170 else 12, ui.PALE, true, 0, true)
  ui.txt(b, "~%d votes" % back, px + 16, 58, wide - px - 30, 22, 14, ui.SEA if back * 2 > all else ui.TEXT)
  ui.meter(b, 10, 96, wide - 28, float(back) / maxf(1.0, all))

## How wide the hall is: it holds a dozen peoples in one row, and grows with the assembly up to the width of the window.
static func hall_size(n): return clampi(900 + (n - 12) * 8, 900, 1180)

static func far(sim, id): return sim.galaxy.polities[id - sim.statecraft.FAR] if id >= sim.statecraft.FAR else null
static func plate(sim, id):
 if id >= sim.statecraft.FAR: return far(sim, id).name.to_upper()
 return sim.CIVS[sim.players[id].civ][0].to_upper() if id < sim.players.size() else sim.label(id).to_upper()

## The rows that let everyone sit with the largest faces: [[radius, half a face, seats]], outermost first. Each row
## holds its share by length, so none is left half empty.
static func rows_for(n, outer, arc, most = 44):
 for px in range(most, 8, -1):
  var step = px * 2.0 + 28.0
  var radii = []
  var room = 0
  var r = outer - px - 6.0
  while r - px - 20.0 > 118.0:
   radii.append(r)
   room += maxi(1, int(arc * r / (px * 2.0 + 18.0)))
   if room >= n: break
   r -= step
  if room < n: continue
  var length = radii.reduce(func(a, b): return a + b, 0.0)
  var out = []
  var left = n
  for k in radii.size():
   var here = left if k == radii.size() - 1 else mini(left, roundi(n * radii[k] / length))
   out.append([radii[k], float(px), maxi(1, here)])
   left -= here
  return out
 return [[outer - 24.0, 9.0, n]]

## How a people stands with you, as the colour of the ring around its face.
const TIES = [["War", Color("e2322b")], ["Hostile", Color("f08a2c")], ["Neutral", Color("f3d447")], ["Friendly", Color("52c96a")], ["Ally", Color("3f8dff")]]
static func tie(app, id):
 var sim = app.sim
 var p = sim.p
 if id >= sim.statecraft.FAR:
  var rel = sim.ties.contacts(p).get(far(sim, id).name, {"rel": 0}).rel
  return 0 if rel <= -40 else (1 if rel <= -10 else (3 if rel >= 15 else 2))
 var civ = id < sim.players.size()
 var lord = sim.players[id].get("overlord", -1) if civ else sim.posts[id - sim.players.size()].get("overlord", -1)
 if id in p.war: return 0
 if id in p.allies or lord == p.id: return 4
 return 1 if p.opinion[id] <= -10 else (3 if p.opinion[id] >= 15 else 2)

static func seat_all(app, hall, benches, c, open):
 var sim = app.sim
 var ui = app.ui
 var mid = hall.heart()
 hall.age = sim.p.age
 var civs = range(sim.players.size()).filter(func(i): return not sim.players[i].has("dormant") and not sim.eliminated(sim.players[i]))
 var states = range(sim.posts.size()).filter(func(i): return sim.posts[i].type == "Envoy" and not sim.posts[i].has("star") and not sim.posts[i].get("fallen", false)).map(func(i): return sim.players.size() + i)
 var vote_of = {}
 for b in benches: vote_of[b.id] = b
 var known = func(id): return id == sim.active or (sim.ties.contacts(sim.p).has(far(sim, id).name) if id >= sim.statecraft.FAR else (sim.met(sim.p, sim.players[id]) if id < sim.players.size() else app.met(id)))
 if open and sim.statecraft.in_space(sim):
  # Peoples of many stars on one side, and those who hold a single star on the other.
  civs = benches.filter(func(b): return not b.state).map(func(b): return b.id)
  states = benches.filter(func(b): return b.state).map(func(b): return b.id)
 elif open: civs = civs.filter(func(i): return sim.statecraft.sits(sim, i))
 states.sort_custom(func(a, b): return int(known.call(a)) > int(known.call(b)) or int(known.call(a)) == int(known.call(b)) and a < b)
 var officers = [c.get("president", -1), c.get("vice", -1)] if open else [-1, -1]
 var place = func(id, pt, px):
  var b = vote_of.get(id, {})
  var yes = known.call(id)
  var tint = Color("4a5f63") if not yes else (Color("fff3d6") if id == sim.active else TIES[tie(app, id)][1])
  hall.spots.append([pt, {"tint": tint, "votes": b.get("votes", 0) if open else 0, "known": yes, "name": plate(sim, id)}, px, (bust(app, hall, id) if sim.Starfolk.called(sim, id) else picture(app, id)) if yes else null] + ([true] if id in officers else []))
  var tip = "Not met yet"
  if yes and id >= sim.statecraft.FAR:
   var q = far(sim, id)
   tip = "%s   ·   %s Age   ·   relations %+d\n%d vote%s   ·   %s" % [q.name, sim.AGES[sim.Aliens.age(sim, q)], sim.ties.contacts(sim.p)[q.name].rel, b.votes, "" if b.votes == 1 else "s", "holds one star" if b.state else "holds many stars"]
  elif yes:
   tip = "%s%s" % ["%s of %s" % [sim.CIVS[sim.players[id].civ][1], sim.CIVS[sim.players[id].civ][0]] if id < sim.players.size() else sim.label(id), "" if id == sim.active else "   ·   %s   ·   relations %+d" % [TIES[tie(app, id)][0].to_lower(), sim.p.opinion[id]]]
   if open and b: tip += "\n%d vote%s%s" % [b.votes, "" if b.votes == 1 else "s", ("   ·   spoken for by " + sim.label(b.voice) if b.voice >= 0 else "   ·   speaks for itself") if b.state else ""]
  # A little inside the round face, so that the corners of neighbours never cross.
  var hit = ui.btn(hall, "", pt.x - px * 0.9, pt.y - px * 0.9, px * 1.8, px * 1.8, app.open.bind("Self") if id == sim.active else (Callable() if not yes else app.audience_for.bind(id)), 2, tip)
  hit.modulate = Color(1, 1, 1, 0.55)
  for look in ["normal", "disabled", "hover", "pressed"]: hit.add_theme_stylebox_override(look, StyleBoxEmpty.new())
  if yes and id != sim.active and id < sim.statecraft.FAR and (app.ask_of(id) or id >= sim.players.size() and sim.Clans.waiting(sim.posts[id - sim.players.size()], sim.active)): ui.alert(hall, pt.x + px * 0.75, pt.y - px * 0.75)
 var sides = [civs, states].map(func(w): return w.filter(func(i): return i not in officers))
 # The aisle always runs down the middle, however many sit on either side.
 var arc = hall.SWEEP - 0.045
 var rows = func(side, most): return rows_for(maxi(1, sides[side].size()), hall.size.x / 2.0 - 20.0, arc, most)
 # Both halves seat faces of one size, so that their tiers meet across the aisle, unless one side is so much fuller
 # that the other would stand half empty.
 var one = int(minf(rows.call(0, 44)[0][1], rows.call(1, 44)[0][1]))
 for side in 2:
  var who = sides[side]
  hall.rings[side] = rows.call(side, one if rows.call(side, 44)[0][1] < one * 1.5 else 44)
  var n = 0
  for ring in hall.rings[side]:
   for j in mini(ring[2], who.size() - n):
    # Read from the wall toward the middle aisle on the left, and on from it on the right.
    var a = hall.ends(side)[0] + (0.015 if side == 0 else 0.03) + (j + 0.5) / ring[2] * arc
    place.call(who[n], mid + Vector2.from_angle(a) * ring[0], ring[1])
    n += 1
 for j in 2:
  var pt = mid + Vector2(0, -44 + 84 * j)
  if officers[j] >= 0 and officers[j] < sim.players.size(): place.call(officers[j], pt, 30.0 if j == 0 else 24.0)
  else: hall.spots.append([pt, {"tint": Color("7d7253"), "votes": 0, "known": false}, 30.0 if j == 0 else 24.0, null, true])
  ui.txt(hall, ["President", "Vice president"][j], mid.x - 80, pt.y + (31 if j == 0 else 25), 160, 20, 12, ui.GOLD, false, 1)
