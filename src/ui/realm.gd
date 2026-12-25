extends RefCounted
## Windows for ruling what you hold: the fate of a fallen city, the question before a war, governors and the world council.

## ---------------------------------------------------------------- a fallen city
const FATE_TEXT = {
"annex": "Yours to rule directly. Its people revolt for %d turns, during which it makes nothing.",
"puppet": "It governs itself as an allied state. You take half its income, and it votes with you in the council.",
"raze": "Burned down over %d turns. Its buildings are stripped for gold and materials and its treasures carried home. A wonder lost here can never be rebuilt."}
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
 ui.txt(d, ("An attack is a declaration of war. It ends %s, and every other people will remember it." % ", ".join(ties)) if ties else "An attack is a declaration of war. Other peoples will remember who struck first.", x, 144, 670 - x, 100, 17, ui.TEXT, false, 0 if pic else 1, true)
 ui.btn(d, "Declare war and attack", 50, 290, 300, 56, app.go_to_war, 5, "", 19)
 ui.btn(d, "Talk to them", 362, 290, 150, 56, app.audience_for.bind(id), 0, "", 17)
 ui.btn(d, "Keep the peace", 524, 290, 150, 56, app.close, 1, "", 17)

## ---------------------------------------------------------------- governors
static func governors(app, d):
 var sim = app.sim
 var ui = app.ui
 var p = sim.p
 var G = sim.Governors
 var list = G.list(p)
 var free = G.vacant(sim, p)
 ui.txt(d, "%d of %d governors   ·   newer governments keep more of them" % [list.size(), G.seats(sim, p)] if G.seats(sim, p) else "Your first government will bring your first governor", 38, 126, 700, 30, 17, ui.MUTED)
 ui.btn(d, "Appoint a governor", 800, 122, 284, 38, recruit.bind(app) if free else Callable(), 1 if free else 0, "%d more can serve" % free if free else "No open office", 16)
 if app.governor_pick < 0 or app.governor_pick >= list.size(): app.governor_pick = 0
 var body = ui.scroll(d, 30, 172, 372, 552, maxi(1, list.size()) * 98)
 for j in list.size():
  var g = list[j]
  var c = sim.city_at(g.city) if g.city >= 0 else null
  var b = ui.btn(body, "", 2, j * 98, 348, 90, func(): app.governor_pick = j; app.rebuild(), 3 if j == app.governor_pick else 0)
  portrait(app, b, g, 6, 6, 78)
  ui.txt(b, g.name, 94, 6, 170, 30, 20, ui.PALE, true)
  ui.txt(b, "%s   ·   level %d" % [G.POOL[g.name][0], G.level(g)], 94, 34, 240, 22, 14, ui.GOLD)
  ui.txt(b, c.name + ("" if G.seated(sim, g) else "   ·   arrives in %d" % (g.ready - sim.turn)) if c else "Waiting for a city", 94, 58, 240, 22, 14, ui.SEA if c else Color("ff9783"))
  if G.due(g) > 0: ui.alert(b, 332, 14)
 if list.is_empty():
  ui.txt(d, "Governors are officials you post to a city. Each one makes its city better at a craft: industry for a powerhouse, walls for a frontier town, trade for a port. They learn more the longer they serve.", 430, 260, 640, 120, 18, ui.TEXT, false, 1, true)
  return
 var g = list[app.governor_pick]
 var x = 420
 portrait(app, d, g, x, 172, 132)
 ui.txt(d, g.name, x + 150, 172, 400, 42, 30, ui.PALE, true)
 ui.txt(d, G.POOL[g.name][1], x + 150, 212, 500, 26, 16, ui.MUTED)
 var goal = G.LEVELS[G.level(g) - 1] if G.level(g) <= G.LEVELS.size() else 0
 ui.txt(d, "Level %d   ·   %s" % [G.level(g), "%d of %d experience" % [g.xp, goal] if goal else "mastered"], x + 150, 240, 480, 24, 15, ui.GOLD)
 if goal: ui.meter(d, x + 150, 272, 480, float(g.xp) / goal)
 var y = 316
 var offers = G.offers(sim, g)
 if offers:
  ui.txt(d, "Choose a promotion" if g.traits else "Choose what %s knows best" % g.name, x, y, 640, 30, 19, ui.PALE, true)
  for j in offers.size():
   var t = offers[j]
   var row = G.trait_row(t)
   var b = ui.btn(d, "", x + j * 220, y + 34, 212, 112, promote.bind(app, g, t), 1)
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
 ui.txt(d, "Post to a city   ·   takes %d turns to settle in" % G.SETTLE, x, y, 640, 28, 18, ui.PALE, true)
 var towns = sim.towns(p.id).filter(func(c): return not sim.Siege.puppet(c) and not c.has("razing"))
 var a = ui.scroll(d, x - 4, y + 34, 672, 734 - y - 48, ceili(towns.size() / 3.0) * 48)
 for j in towns.size():
  var c = towns[j]
  var who = G.of(sim, c)
  var b = ui.btn(a, "", (j % 3) * 216, int(j / 3) * 48, 210, 42, post.bind(app, g, c), 3 if who == g else 0, "Held by %s, who would wait for a new post" % who.name if who and who != g else "")
  ui.txt(b, c.name, 10, 1, 140, 40, 15, ui.PALE)
  ui.txt(b, who.name if who and who != g else "%d" % c.pop, 120, 1, 80, 40, 13, ui.MUTED, false, 2)

static func portrait(app, parent, g, x, y, px):
 var edge = app.ui.panel(parent, x, y, px, px, Color("2f9a955c"), app.ui.GOLD, 4, false)
 var path = "res://art/people/governor_%s.webp" % g.name.to_lower()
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

static func post(app, g, c):
 var msg = app.sim.Governors.post(app.sim, app.sim.p, g, c)
 if msg: app.toast(msg)
 app.sfx("select")
 app.rebuild()

## ---------------------------------------------------------------- diplomacy and the world council
## The hall seen from above: two half circles of seats that face each other across the floor, peoples on the left and
## city states on the right, with the president and vice president between them.
class Chamber extends Control:
 var spots = []
 var rings = [[], []]
 var ui
 func _draw():
  var mid = size / 2.0
  var wide = size.x / 2.0 - 4.0
  draw_circle(mid, wide, Color("0c2b38"))
  for j in 12: draw_circle(mid, wide * (1.0 - j / 12.0), Color("0c2b38").lerp(Color("2b6166"), pow((j + 1) / 12.0, 1.5)))
  for side in 2:
   var a0 = PI * 0.5 + 0.1 if side == 0 else -PI * 0.5 + 0.1
   for r in rings[side]:
    draw_arc(mid, r[0], a0, a0 + PI - 0.2, 90, Color("3a2b22"), r[1] * 2.0 + 10.0, true)
    draw_arc(mid, r[0] - r[1] - 6.0, a0, a0 + PI - 0.2, 90, Color("a07c4c"), 4.0, true)
  draw_circle(mid, 92, Color("1f4a50"))
  draw_arc(mid, 92, 0, TAU, 80, Color("ecc889"), 2.5, true)
  draw_arc(mid, wide, 0, TAU, 140, Color("ecc889"), 2.5, true)
  for s in spots:
   var row = s[1]
   var pt = s[0]
   var ring = maxf(3.5, s[2] * 0.13)
   if not row.known:
    # Someone sits here whom you have not met.
    draw_circle(pt, s[2], Color("0f3a42"), true, -1.0, true)
    for k in 14: draw_arc(pt, s[2], TAU * k / 14.0, TAU * (k + 0.6) / 14.0, 6, Color("b9cfc6"), 2.0, true)
    continue
   draw_circle(pt + Vector2(0, 3), s[2] + ring, Color(0, 0, 0, 0.4))
   draw_circle(pt, s[2] + ring, row.tint, true, -1.0, true)
   draw_circle(pt, s[2], Color("174d51"))
   if s[3]:
    var shape = PackedVector2Array()
    var uv = PackedVector2Array()
    for k in 40:
     var v = Vector2.from_angle(TAU * k / 40.0)
     shape.append(pt + v * s[2])
     uv.append(Vector2(0.5, 0.46) + v * 0.46)
    draw_colored_polygon(shape, Color.WHITE, uv, s[3])
   else: draw_string(ui.ROMAN, pt + Vector2(-s[2], s[2] * 0.36), "?", HORIZONTAL_ALIGNMENT_CENTER, s[2] * 2.0, int(s[2]), Color(ui.MUTED, 0.8))
   if row.votes > 0 and row.known:
    var tag = pt + Vector2(s[2] * 0.72, s[2] * 0.72)
    var q = clampf(s[2] * 0.3, 8.0, 12.0)
    draw_circle(tag, q, Color("142133"))
    draw_string(ui.BODY, tag + Vector2(-q, q * 0.45), str(row.votes), HORIZONTAL_ALIGNMENT_CENTER, q * 2.0, int(q * 1.3), Color("ffe9b6"))

static func picture(app, id):
 var sim = app.sim
 var key = sim.CIVS[sim.players[id].civ][6] if id < sim.players.size() else sim.Clans.guise(sim.posts[id - sim.players.size()])
 var path = "res://art/faces/%s.webp" % key.to_lower()
 return load(path) if ResourceLoader.exists(path) else null

static func council(app):
 var sim = app.sim
 var ui = app.ui
 var sc = sim.statecraft
 var open = sc.congress_open(sim)
 var c = sc.state(sim) if open else {}
 var p = sim.p
 var frame = app.frame("Diplomacy" + ("   ·   " + sc.title(sim) if open else ""), 1280, 784)
 var benches = sc.benches(sim)
 var all = benches.reduce(func(a, b): return a + b.votes, 0)
 var met = known_ids(app).size()
 var lines = maxi(1, maxi(c.active.size(), c.history.size())) if open else 0
 var tall = 640 + (330 + lines * 24 if open else 110) + 40 + maxi(1, ceili(met / 2.0)) * 40 + 20
 # The hall in the middle, and everything about the council below it.
 var d = ui.scroll(frame, 24, 72, 1240, 700, tall)
 app.keep_scroll(d)
 var hall = ui.put(d, Chamber.new(), 305, 4, 620, 620)
 hall.ui = ui
 seat_all(app, hall, benches, c, open)
 ui.txt(d, "PEOPLES", 170, 12, 200, 26, 15, ui.GOLD, false, 1)
 ui.txt(d, "CITY STATES", 860, 12, 200, 26, 15, ui.GOLD, false, 1)
 ui.txt(d, "Click a face to speak.\nAn empty circle is someone you have not met.", 8, 560, 280, 60, 14, ui.MUTED, false, 0, true)
 ui.btn(d, "Intelligence   ·   %d agents" % sc.agents(sim, p), 950, 580, 266, 38, app.open.bind("Intelligence"), 0)
 for k in 5:
  ui.txt(d, "●", 990, 440 + k * 25, 20, 24, 18, TIES[k][1])
  ui.txt(d, TIES[k][0], 1014, 440 + k * 25, 160, 24, 15, ui.TEXT)
 var y = 640
 if not open:
  ui.txt(d, "The council is not yet in session", 8, y, 1208, 40, 26, ui.PALE, true, 1)
  ui.txt(d, "When a people enters the Industrial age, everyone here takes a seat and the votes begin. Until then, click a face to talk, trade or make treaties.", 200, y + 42, 824, 56, 17, ui.TEXT, false, 1, true)
  standings(app, d, 8, y + 110, 1208)
  return
 ui.txt(d, "Next session on turn %d   ·   %d votes in the hall   ·   you cast %d" % [c.next, all, sc.votes_of(sim, p.id)], 8, y, 1208, 28, 17, ui.PALE, false, 1)
 resolution(app, ui.panel(d, 8, y + 36, 598, 146, ui.BLUE, ui.GOLD), c)
 election(app, ui.panel(d, 618, y + 36, 598, 146, ui.BLUE, ui.SEA if c.get("election", {}) or c.get("motion", {}) else ui.LINE), c, benches, all)
 y += 200
 for side in 2:
  var x = 8 + 610 * side
  ui.txt(d, ["In force", "Past sessions"][side], x, y, 590, 30, 18, ui.PALE, true)
  var list = c.active if side == 0 else c.history
  for j in list.size():
   ui.fit(ui.txt(d, list[j] + ("   ·   " + sc.RESOLUTIONS[list[j]].tip if side == 0 else ""), x, y + 34 + j * 24, 590, 24, 14, ui.TEXT), 590)
  if list.is_empty(): ui.txt(d, "No resolutions yet" if side == 0 else "The council has not met", x, y + 34, 590, 24, 14, ui.MUTED)
 standings(app, d, 8, y + 60 + lines * 24, 1208)

static func known_ids(app):
 var sim = app.sim
 return range(sim.players.size() + sim.posts.size()).filter(func(i): return i != sim.active and app.met(i) and (not sim.players[i].has("dormant") and sim.met(sim.p, sim.players[i]) if i < sim.players.size() else not sim.posts[i - sim.players.size()].get("fallen", false)))

## Everyone you have met, one line each, and how you stand with them.
static func standings(app, d, x, y, w):
 var ui = app.ui
 var sim = app.sim
 var ids = known_ids(app)
 ui.txt(d, "WHERE YOU STAND", x, y, 300, 22, 13, ui.GOLD)
 if ids.is_empty(): ui.txt(d, "You have met nobody yet. Explore to find other peoples.", x, y + 30, w - 20, 26, 15, ui.MUTED)
 for j in ids.size():
  var id = ids[j]
  var lord = sim.players[id].get("overlord", -1) if id < sim.players.size() else sim.posts[id - sim.players.size()].get("overlord", -1)
  var wide = w / 2.0 - 6
  var b = ui.btn(d, "", x + j % 2 * (wide + 12), y + 30 + int(j / 2.0) * 40, wide, 36, app.audience_for.bind(id))
  b.name = "Leader%d" % id
  app.face(b, sim.CIVS[sim.players[id].civ][6] if id < sim.players.size() else sim.Clans.guise(sim.posts[id - sim.players.size()]), 3, 3, 30)
  ui.fit(ui.txt(b, sim.label(id), 42, 4, 210, 28, 15, ui.PALE), 210)
  app.standing_line(b, id, app.treaty_with(id, lord == sim.p.id), 262, 8, wide - 300)
  if app.ask_of(id) or id >= sim.players.size() and sim.Clans.waiting(sim.posts[id - sim.players.size()], sim.active): ui.alert(b, wide - 12, 8)

static func resolution(app, box, c):
 var ui = app.ui
 var sim = app.sim
 var sc = sim.statecraft
 ui.txt(box, "RESOLUTION", 16, 8, 300, 20, 12, ui.GOLD)
 if not c.proposal:
  ui.txt(box, "No resolution is before the hall. One is drawn when the council next meets on turn %d." % c.next, 16, 40, 560, 60, 16, ui.MUTED, false, 0, true)
  return
 ui.txt(box, sc.label(sim, c), 16, 26, 560, 34, 23, ui.PALE, true)
 ui.fit(ui.txt(box, sc.RESOLUTIONS[c.proposal].tip, 16, 60, 560, 26, 15, ui.TEXT), 560)
 var v = c.votes.get(sim.p.id, -1)
 ui.btn(box, "Vote yes", 16, 96, 180, 38, app.vote.bind(1), 3 if v == 1 else 0)
 ui.btn(box, "Vote no", 204, 96, 180, 38, app.vote.bind(0), 3 if v == 0 else 0)
 ui.txt(box, "%d votes each way" % sc.votes_of(sim, sim.p.id), 396, 96, 182, 38, 14, ui.MUTED, false, 2)

static func election(app, elect, c, benches, all):
 var ui = app.ui
 var sim = app.sim
 var sc = sim.statecraft
 var p = sim.p
 if c.get("election", {}):
  ui.txt(elect, "WORLD ELECTION   ·   MORE THAN HALF OF %d VOTES WINS" % all, 16, 8, 560, 20, 12, ui.GOLD)
  var choice = c.election.votes.get(p.id, p.id if p.id in c.election.field else -1)
  for j in c.election.field.size():
   var id = c.election.field[j]
   var back = benches.reduce(func(a, b): return a + (b.votes if sc.election_vote(sim, b, c) == id else 0), 0)
   var b = ui.btn(elect, "", 12 + j * 191, 32, 184, 104, app.ballot.bind(id), 3 if choice == id else 0, "Give your votes to " + sim.label(id))
   app.face(b, sim.CIVS[sim.players[id].civ][6], 8, 10, 60)
   ui.txt(b, sim.CIVS[sim.players[id].civ][1], 74, 8, 106, 44, 14, ui.PALE, true, 0, true)
   ui.txt(b, "~%d votes" % back, 74, 54, 102, 22, 14, ui.SEA if back * 2 > all else ui.TEXT)
   ui.meter(b, 10, 84, 164, float(back) / maxf(1.0, all))
 elif c.get("motion", {}):
  var yes = benches.reduce(func(a, b): return a + b.votes * sc.motion_vote(sim, b, c), 0)
  ui.txt(elect, "MOTION FOR A WORLD ELECTION   ·   MORE THAN A THIRD NEEDED", 16, 8, 560, 20, 12, ui.GOLD)
  ui.txt(elect, "Called by " + sim.label(c.motion.by), 16, 28, 560, 32, 21, ui.PALE, true)
  ui.txt(elect, "About %d of %d votes in favor" % [yes, all], 16, 60, 560, 26, 16, ui.SEA if yes * 3 > all else ui.TEXT)
  var v = c.motion.votes.get(p.id, 1 if c.motion.by == p.id else -1)
  ui.btn(elect, "Support it", 16, 96, 180, 38, app.motion.bind(1), 3 if v == 1 else 0)
  ui.btn(elect, "Oppose it", 204, 96, 180, 38, app.motion.bind(0), 3 if v == 0 else 0)
 else:
  var why = sc.motion_check(sim, p)
  ui.txt(elect, "WORLD ELECTION", 16, 8, 560, 20, 12, ui.GOLD)
  ui.txt(elect, "More than a third of the votes calls an election. Whoever wins more than half of the votes in it leads the world to a diplomatic victory. About %d%% of the hall would back you today." % int(sc.support(sim, p) * 100), 16, 28, 560, 66, 15, ui.TEXT, false, 0, true)
  ui.btn(elect, "Call for a world election", 16, 98, 300, 38, app.call_vote if not why else Callable(), 1, why)

## As few rows as will hold everyone, with faces as large as the row allows.
static func rows_for(n, outer):
 for px in range(46, 11, -1):
  var rings = []
  var left = n
  var r = outer - px - 8.0
  while left > 0 and r - px > 104.0:
   var fit = maxi(1, int((PI - 0.36) * r / (px * 2.0 + 12.0)))
   rings.append([r, float(px), mini(fit, left)])
   left -= mini(fit, left)
   r -= px * 2.0 + 18.0
  if left <= 0: return rings
 return [[outer - 24.0, 11.0, n]]

## How a people stands with you, as the colour of the ring around its face.
const TIES = [["War", Color("e2322b")], ["Hostile", Color("f08a2c")], ["Neutral", Color("f3d447")], ["Friendly", Color("52c96a")], ["Ally", Color("3f8dff")]]
static func tie(app, id):
 var sim = app.sim
 var p = sim.p
 var civ = id < sim.players.size()
 var lord = sim.players[id].get("overlord", -1) if civ else sim.posts[id - sim.players.size()].get("overlord", -1)
 if id in p.war: return 0
 if id in p.allies or lord == p.id: return 4
 return 1 if p.opinion[id] <= -10 else (3 if p.opinion[id] >= 15 else 2)

static func seat_all(app, hall, benches, c, open):
 var sim = app.sim
 var ui = app.ui
 var mid = hall.size / 2.0
 var civs = range(sim.players.size()).filter(func(i): return not sim.players[i].has("dormant") and not sim.eliminated(sim.players[i]))
 var states = range(sim.posts.size()).filter(func(i): return not sim.posts[i].get("fallen", false)).map(func(i): return sim.players.size() + i)
 var vote_of = {}
 for b in benches: vote_of[b.id] = b
 var known = func(id): return id == sim.active or (sim.met(sim.p, sim.players[id]) if id < sim.players.size() else app.met(id))
 states.sort_custom(func(a, b): return int(known.call(a)) > int(known.call(b)) or int(known.call(a)) == int(known.call(b)) and a < b)
 var officers = [c.get("president", -1), c.get("vice", -1)] if open else [-1, -1]
 var place = func(id, pt, px):
  var b = vote_of.get(id, {})
  var yes = known.call(id)
  var tint = Color("4a5f63") if not yes else (Color("fff3d6") if id == sim.active else TIES[tie(app, id)][1])
  hall.spots.append([pt, {"tint": tint, "votes": b.get("votes", 0) if open else 0, "known": yes}, px, picture(app, id) if yes else null])
  var tip = "Not met yet"
  if yes:
   tip = "%s%s" % ["%s of %s" % [sim.CIVS[sim.players[id].civ][1], sim.CIVS[sim.players[id].civ][0]] if id < sim.players.size() else sim.label(id), "" if id == sim.active else "   ·   %s   ·   relations %+d" % [TIES[tie(app, id)][0].to_lower(), sim.p.opinion[id]]]
   if open and b: tip += "\n%d vote%s%s" % [b.votes, "" if b.votes == 1 else "s", ("   ·   spoken for by " + sim.label(b.voice) if b.voice >= 0 else "   ·   speaks for itself") if b.state else ""]
  var hit = ui.btn(hall, "", pt.x - px, pt.y - px, px * 2, px * 2, app.open.bind("Self") if id == sim.active else (app.audience_for.bind(id) if yes else Callable()), 2, tip)
  hit.modulate = Color(1, 1, 1, 0.55)
  for look in ["normal", "disabled", "hover", "pressed"]: hit.add_theme_stylebox_override(look, StyleBoxEmpty.new())
  if yes and id != sim.active and (app.ask_of(id) or id >= sim.players.size() and sim.Clans.waiting(sim.posts[id - sim.players.size()], sim.active)): ui.alert(hall, pt.x + px * 0.75, pt.y - px * 0.75)
 for side in 2:
  var who = (civs if side == 0 else states).filter(func(i): return i not in officers)
  hall.rings[side] = rows_for(maxi(1, who.size()), hall.size.x / 2.0 - 8.0)
  var n = 0
  for ring in hall.rings[side]:
   for j in mini(ring[2], who.size() - n):
    var a = (j + 0.5) / ring[2] * (PI - 0.3) + 0.15 + PI * (0.5 if side == 0 else -0.5)
    # Read from the top down on both sides.
    if side == 0: a = TAU - a
    place.call(who[n], mid + Vector2.from_angle(a) * ring[0], ring[1])
    n += 1
 for j in 2:
  var pt = mid + Vector2(0, -44 + 84 * j)
  if officers[j] >= 0 and officers[j] < sim.players.size(): place.call(officers[j], pt, 30.0 if j == 0 else 24.0)
  else: hall.spots.append([pt, {"tint": Color("7d7253"), "votes": 0, "known": false}, 30.0 if j == 0 else 24.0, null])
  ui.txt(hall, ["President", "Vice president"][j], mid.x - 80, pt.y + (31 if j == 0 else 25), 160, 20, 12, ui.PALE, false, 1)
