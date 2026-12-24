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

## ---------------------------------------------------------------- the world council
## The chamber: curved benches rising toward the back, a seat for every people and city state, and the dais in front.
class Chamber extends Control:
 var rows = []
 var spots = []
 var ui
 func _draw():
  var mid = Vector2(size.x / 2.0, size.y + 96.0)
  # A dome of light over tiered stone.
  for j in 24: draw_rect(Rect2(0, size.y * j / 24.0, size.x, size.y / 24.0 + 1), Color("0c2b38").lerp(Color("2b6166"), pow(j / 24.0, 1.4)))
  for j in 13:
   var a = lerpf(PI * 1.08, PI * 1.92, j / 12.0)
   draw_line(mid + Vector2.from_angle(a) * 150, mid + Vector2.from_angle(a) * 720, Color(1, 0.9, 0.65, 0.05), 26.0)
  for tier in [3, 2, 1, 0]:
   var r = 200.0 + tier * 68.0
   draw_arc(mid, r + 16, PI * 1.04, PI * 1.96, 80, Color("3a2b22").lightened(0.05 * tier), 58.0)
   draw_arc(mid, r - 12, PI * 1.04, PI * 1.96, 80, Color("8a6a42").lightened(0.06 * tier), 7.0)
   draw_arc(mid, r - 17, PI * 1.04, PI * 1.96, 80, Color(1, 0.86, 0.55, 0.35), 1.5)
  draw_circle(mid - Vector2(0, 60), 96, Color("1f4a50"))
  draw_arc(mid - Vector2(0, 60), 96, PI, TAU, 60, Color("ecc889"), 2.5, true)
  for s in spots:
   var row = s[1]
   var pt = s[0]
   var tint = Color("8fe0a0") if row.vote == 1 else (Color("ef7c62") if row.vote == 0 else (Color("9fb4c0") if row.vote < 0 else row.color))
   draw_circle(pt + Vector2(0, 3), s[2] + 3, Color(0, 0, 0, 0.4))
   draw_circle(pt, s[2] + 3, tint)
   draw_circle(pt, s[2], Color("174d51"))
   if s[3]:
    var pic = s[3]
    var shape = PackedVector2Array()
    var uv = PackedVector2Array()
    for k in 32:
     var v = Vector2.from_angle(TAU * k / 32.0)
     shape.append(pt + v * s[2])
     uv.append(Vector2(0.5, 0.46) + v * 0.46)
    draw_colored_polygon(shape, Color.WHITE, uv, pic)
   var tag = pt + Vector2(s[2] * 0.72, s[2] * 0.72)
   draw_circle(tag, 9, Color("142133"))
   draw_string(ui.BODY, tag + Vector2(-9, 4), str(row.votes), HORIZONTAL_ALIGNMENT_CENTER, 18, 12, Color("ffe9b6"))

static func council(app):
 var sim = app.sim
 var ui = app.ui
 var sc = sim.statecraft
 var c = sc.state(sim)
 var p = sim.p
 var d = app.frame(sc.title(sim), 1240, 770)
 var benches = sc.benches(sim)
 var all = benches.reduce(func(a, b): return a + b.votes, 0)
 var mine = sc.votes_of(sim, p.id)
 var hall = ui.put(d, Chamber.new(), 28, 82, 1184, 344)
 hall.clip_contents = true
 hall.ui = ui
 seat_all(app, hall, benches, c)
 ui.txt(d, "Session on turn %d   ·   %d votes in the hall   ·   you cast %d" % [c.next, all, mine], 300, 88, 640, 26, 16, ui.PALE, false, 1)
 # What is before the council.
 var y = 440
 var box = ui.panel(d, 28, y, 584, 150, ui.BLUE, ui.GOLD)
 if c.proposal:
  ui.txt(box, "RESOLUTION", 16, 8, 300, 20, 12, ui.GOLD)
  ui.txt(box, sc.label(sim, c), 16, 26, 552, 34, 24, ui.PALE, true)
  ui.txt(box, sc.RESOLUTIONS[c.proposal].tip, 16, 62, 552, 26, 16, ui.TEXT)
  var v = c.votes.get(p.id, -1)
  ui.btn(box, "Vote yes", 16, 98, 180, 40, app.vote.bind(1), 3 if v == 1 else 0)
  ui.btn(box, "Vote no", 204, 98, 180, 40, app.vote.bind(0), 3 if v == 0 else 0)
  ui.txt(box, "%d votes each way" % mine, 396, 98, 172, 40, 14, ui.MUTED, false, 2)
 else:
  ui.txt(box, "RESOLUTION", 16, 8, 300, 20, 12, ui.GOLD)
  ui.txt(box, "No resolution is before the hall. One is drawn when the council next meets on turn %d." % c.next, 16, 40, 552, 60, 17, ui.MUTED, false, 0, true)
 var elect = ui.panel(d, 628, y, 584, 150, ui.BLUE, ui.SEA if c.get("election", {}) or c.get("motion", {}) else ui.LINE)
 if c.get("election", {}):
  ui.txt(elect, "WORLD ELECTION   ·   MORE THAN HALF OF %d VOTES WINS" % all, 16, 8, 552, 20, 12, ui.GOLD)
  var choice = c.election.votes.get(p.id, p.id if p.id in c.election.field else -1)
  for j in c.election.field.size():
   var id = c.election.field[j]
   var back = benches.reduce(func(a, b): return a + (b.votes if sc.election_vote(sim, b, c) == id else 0), 0)
   var b = ui.btn(elect, "", 12 + j * 187, 34, 180, 104, app.ballot.bind(id), 3 if choice == id else 0, "Give your votes to " + sim.label(id))
   app.face(b, sim.CIVS[sim.players[id].civ][6], 8, 10, 60)
   ui.txt(b, sim.CIVS[sim.players[id].civ][1], 74, 8, 102, 44, 14, ui.PALE, true, 0, true)
   ui.txt(b, "~%d votes" % back, 74, 54, 102, 22, 14, ui.SEA if back * 2 > all else ui.TEXT)
   ui.meter(b, 10, 84, 160, float(back) / maxf(1.0, all))
 elif c.get("motion", {}):
  var yes = benches.reduce(func(a, b): return a + b.votes * sc.motion_vote(sim, b, c), 0)
  ui.txt(elect, "MOTION FOR A WORLD ELECTION   ·   MORE THAN A THIRD NEEDED", 16, 8, 552, 20, 12, ui.GOLD)
  ui.txt(elect, "Called by " + sim.label(c.motion.by), 16, 28, 552, 32, 21, ui.PALE, true)
  ui.txt(elect, "About %d of %d votes in favor" % [yes, all], 16, 60, 552, 26, 16, ui.SEA if yes * 3 > all else ui.TEXT)
  var v = c.motion.votes.get(p.id, 1 if c.motion.by == p.id else -1)
  ui.btn(elect, "Support it", 16, 98, 180, 40, app.motion.bind(1), 3 if v == 1 else 0)
  ui.btn(elect, "Oppose it", 204, 98, 180, 40, app.motion.bind(0), 3 if v == 0 else 0)
 else:
  var why = sc.motion_check(sim, p)
  ui.txt(elect, "WORLD ELECTION", 16, 8, 552, 20, 12, ui.GOLD)
  ui.txt(elect, "More than a third of the votes calls an election. Whoever wins more than half of the votes in it leads the world to a diplomatic victory. About %d%% of the hall would back you today." % int(sc.support(sim, p) * 100), 16, 28, 552, 66, 15, ui.TEXT, false, 0, true)
  ui.btn(elect, "Call for a world election", 16, 98, 300, 40, app.call_vote if not why else Callable(), 1, why)
 ui.txt(d, "In force", 32, 600, 300, 28, 18, ui.PALE, true)
 var body = ui.scroll(d, 28, 630, 584, 122, maxi(1, c.active.size()) * 24)
 for j in c.active.size(): ui.txt(body, c.active[j] + "   ·   " + sc.RESOLUTIONS[c.active[j]].tip, 8, j * 24, 550, 24, 14, ui.TEXT)
 if c.active.is_empty(): ui.txt(body, "No resolutions yet.", 8, 0, 550, 24, 14, ui.MUTED)
 ui.txt(d, "Past sessions", 632, 600, 300, 28, 18, ui.PALE, true)
 var past = ui.scroll(d, 628, 630, 584, 122, maxi(1, c.history.size()) * 24)
 for j in c.history.size(): ui.txt(past, c.history[j], 8, j * 24, 550, 24, 13, ui.MUTED)

## Peoples take the lower benches with the largest in the middle; city states sit behind them beside their suzerain.
static func seat_all(app, hall, benches, c):
 var sim = app.sim
 var sc = sim.statecraft
 var mid = Vector2(hall.size.x / 2.0, hall.size.y + 96.0)
 var civs = benches.filter(func(b): return not b.state)
 var states = benches.filter(func(b): return b.state)
 civs.sort_custom(func(a, b): return a.votes > b.votes)
 states.sort_custom(func(a, b): return a.voice < b.voice)
 var tiers = [[], [], [], []]
 var room = [8, 11, 15, 19]
 var t = 0
 for b in civs:
  while tiers[t].size() >= room[t] and t < 3: t += 1
  tiers[t].append(b)
 t = mini(3, t + int(not tiers[t].is_empty()))
 for b in states:
  while tiers[t].size() >= room[t] and t < 3: t += 1
  tiers[t].append(b)
 for k in 4:
  var n = tiers[k].size()
  for j in n:
   # The first of a row sits in the middle and the rest spread to either side.
   var b = tiers[k][j]
   var side = (int((j + 1) / 2.0) * (1 if j % 2 else -1)) + (0.5 if n % 2 == 0 else 0.0)
   if n % 2 == 0: side = -side if j == 0 else side
   var step = minf(0.34, 2.5 / maxf(1.0, n))
   var a = PI * 1.5 + (j - (n - 1) / 2.0) * step
   var pt = mid + Vector2.from_angle(a) * (212.0 + k * 68.0)
   var px = 25.0 if not b.state else 19.0
   var pic = null
   var color = Color("cfe0e4")
   if not b.state:
    var row = sim.CIVS[sim.players[b.id].civ]
    color = Color(row[7])
    var path = "res://art/faces/%s.webp" % row[6].to_lower()
    if ResourceLoader.exists(path): pic = load(path)
   else:
    var path = "res://art/faces/state_%s.webp" % b.name.to_snake_case()
    if ResourceLoader.exists(path): pic = load(path)
   var vote = 2
   if b.voice == sim.p.id and c.proposal: vote = c.votes.get(sim.p.id, -1)
   hall.spots.append([pt, {"vote": vote, "votes": b.votes, "color": color}, px, pic])
   var hit = app.ui.put(hall, Control.new(), pt.x - px, pt.y - px, px * 2, px * 2, true)
   hit.tooltip_text = "%s   ·   %d vote%s%s" % [b.name, b.votes, "" if b.votes == 1 else "s", ("\nSpoken for by " + sim.label(b.voice) if b.voice >= 0 else "\nSpeaks for itself") if b.state else ""]
   if not b.state or not pic: app.ui.txt(hall, b.name, pt.x - 50, pt.y + px + 1, 100, 18, 11, app.ui.PALE, false, 1)
