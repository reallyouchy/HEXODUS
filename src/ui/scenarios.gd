extends RefCounted
## The screens of a scenario: the shelf to choose one from, its goals beside the map, and the messages its events bring.
static var tab = 0
static var picked = ""
static var hard = 1
static var at = 0
static var folded = false
static var casting = false
static var who = ""
static var cache = {}
static var history = []

static func whole(app, path):
 var key = [path, FileAccess.get_modified_time(path)]
 if cache.get("key") != key: cache = {"key": key, "data": app.Sim.Scenario.open(path)}
 return cache.data

## The row of a people as a scenario names it.
static func row_of(app, s, id):
 var S = app.Sim.Scenario
 var f = s.peoples[id]
 var row = app.sim.RULERS[maxi(0, S.look_of(app.sim, f))].duplicate()
 row[0] = f.get("name", row[0])
 row[1] = f.get("ruler", row[1])
 row[2] = f.get("capital", row[2])
 if f.get("color", ""): row[7] = f.color
 return row

static func show(app):
 var ui = app.ui
 var S = app.Sim.Scenario
 var d = app.frame("Scenarios", 1250, 740)
 for j in 2: ui.btn(d, ["History", "Yours"][j], 28 + j * 168, 84, 160, 38, func(): tab = j; picked = ""; at = 0; app.rebuild(), 3 if tab == j else 0, ["A real moment for every ruler", "Made in the maker, or opened from a file"][j], 17, true)
 # The built-in ones never change, so they are read once.
 if tab == 0 and history.is_empty(): history = S.shelf(S.DIR)
 var list = history if tab == 0 else S.shelf(S.MINE)
 if not list.any(func(r): return r.path == picked): picked = list[0].path if list else ""
 var tall = 596 if tab == 0 else 546
 var a = ui.scroll(d, 28, 130, 420, tall, list.size() * 62 + 4)
 for j in list.size():
  var r = list[j]
  var look = app.sim.RULERS.filter(func(x): return x[6] == r.look)
  var b = ui.btn(a, "", 0, j * 62, 400, 57, func():
   at = a.get_parent().scroll_vertical
   picked = r.path
   casting = false
   who = ""
   app.rebuild(), 3 if r.path == picked else 0, r.about)
  if look: ui.badge(b, "../civilizations/" + r.look, Color(look[0][7]), Color(app.sim.Heraldry.SECOND[app.sim.RULERS.find(look[0]) % app.sim.Heraldry.SECOND.size()]), 10, 9, 38)
  ui.fit(ui.txt(b, r.name, 60, 4, 330, 28, 18, ui.PALE, true), 330)
  ui.fit(ui.txt(b, "%s   ·   %s" % [S.say({"step": 12}, r.start), look[0][1] if look else r.by], 60, 31, 330, 20, 14, ui.MUTED), 330)
 var sc = a.get_parent()
 (func(): if is_instance_valid(sc): sc.scroll_vertical = at).call_deferred()
 if tab == 1:
  ui.btn(d, "Open a file", 28, 684, 202, 40, app.open_scenario_file, 0, "Add a scenario that someone sent you", 16)
  ui.btn(d, "Scenario maker", 238, 684, 192, 40, app.open_maker.bind(""), 1, "Paint a map, place its peoples and write its story", 16, true)
 if picked == "":
  ui.txt(d, "Nothing here yet. Make a scenario of your own, or open a file from a friend." if tab == 1 else "No scenarios were found", 470, 330, 750, 60, 20, ui.MUTED, true, 1, true)
  return
 var s = whole(app, picked)
 if s == null:
  ui.txt(d, "This file cannot be read", 470, 330, 750, 60, 20, ui.MUTED, true, 1)
  return
 var wrong = S.faults(s, app.sim)
 if casting and wrong.is_empty(): return choose_leader(app, d, s)
 var row = row_of(app, s, s.you) if s.get("peoples", {}).has(s.get("you", "")) else app.sim.RULERS[0]
 var card = ui.panel(d, 460, 84, 762, 642, Color("164447"), ui.LINE)
 var portrait = ui.put(card, Control.new(), 2, 2, 758, 206)
 portrait.clip_contents = true
 app.stage_view(portrait, 758, 206, s.peoples.get(s.you, {}).get("face", row[6]), Color(row[7]))
 var grad = GradientTexture2D.new()
 grad.fill_to = Vector2(0.62, 0.0)
 grad.gradient = Gradient.new()
 grad.gradient.colors = PackedColorArray([Color("23282de6"), Color("23282d00")])
 var veil = ui.put(portrait, TextureRect.new(), 0, 0, 758, 206)
 veil.texture = grad
 ui.txt(portrait, S.say(s, s.get("start", {})).to_upper(), 22, 20, 400, 24, 15, ui.GOLD, true)
 ui.txt(portrait, s.get("name", ""), 21, 44, 440, 84, 30, ui.PALE, true, 0, true)
 ui.txt(portrait, "%s   ·   %s" % [row[1], row[0]], 22, 140, 460, 28, 18, Color.WHITE)
 ui.fit(ui.txt(portrait, s.get("about", ""), 22, 168, 480, 26, 15, ui.TEXT), 480)
 ui.block(card, 2, 208, 758, 2, Color(row[7]))
 var words = ui.scroll(card, 20, 218, 452, 338, 330)
 var brief = ui.txt(words, s.get("brief", s.get("about", "")), 0, 0, 430, 320, 16, ui.TEXT, false, 0, true)
 brief.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 (func(): if is_instance_valid(brief): brief.get_parent().custom_minimum_size.y = brief.get_minimum_size().y + 8).call_deferred()
 var goals = s.get("goals", [])
 var side = ui.panel(card, 484, 220, 262, 334, ui.BLUE, ui.LINE, 5, false)
 ui.txt(side, "GOALS OF THE STORY", 14, 8, 230, 22, 13, ui.GOLD)
 var g = ui.scroll(side, 12, 34, 246, 292, goals.size() * 58)
 var y = 0
 for r in goals:
  ui.diamond(g, 6, y + 12, ui.MUTED if r.get("optional", false) else ui.GOLD, 4.0)
  var t = ui.txt(g, S.words(FakeSim.new(s), r) + ("   ·   if you can" if r.get("optional", false) else ""), 20, y, 204, 54, 14, ui.MUTED if r.get("optional", false) else ui.PALE, false, 0, true)
  t.vertical_alignment = VERTICAL_ALIGNMENT_TOP
  y += 58
 if goals.is_empty(): ui.txt(g, "None. Play it as you like.", 0, 0, 224, 26, 14, ui.MUTED)
 ui.rule(card, 20, 566, 722)
 if wrong:
  var bad = ui.txt(card, "It cannot be played yet: " + "   ·   ".join(wrong.slice(0, 3)), 20, 574, 560, 56, 14, Color("ffb09a"), false, 0, true)
  bad.tooltip_text = "\n".join(wrong)
  if tab == 1: ui.btn(card, "Edit", 600, 582, 146, 46, app.open_maker.bind(picked), 1, "Open it in the maker", 17, true)
  return
 ui.choose(card, 20, 584, 150, 42, app.DIFFICULTY, hard, func(i): hard = i, "How hard the other peoples play")
 ui.btn(card, "Edit" if tab == 1 else "Copy", 180, 584, 90, 42, app.open_maker.bind(picked), 0, "Open it in the maker" if tab == 1 else "Open a copy of it in the maker", 16)
 if tab == 1: ui.btn(card, "Share", 278, 584, 90, 42, app.share_scenario.bind(picked), 0, "Save it as one file to give to others", 16)
 ui.btn(card, "Sandbox", 420, 580, 150, 50, func(): casting = true; app.rebuild(), 0, "The same start with nothing scripted and the usual victories, led by any ruler on this map or by one still to come", 19, true)
 ui.btn(card, "Story", 580, 580, 166, 50, app.play_scenario.bind(picked, "story"), 1, "Goals to meet, and events that follow what you do" if goals else "This scenario has no goals yet", 21, true)

## Who leads the sandbox: everyone on the map at that date, and those whose hour has not come.
static func choose_leader(app, d, s):
 var ui = app.ui
 var S = app.Sim.Scenario
 var sim = app.sim
 var card = ui.panel(d, 460, 84, 762, 642, Color("164447"), ui.LINE)
 if who == "": who = s.you
 ui.txt(card, "Whom will you lead?", 20, 10, 460, 40, 26, ui.PALE, true)
 ui.txt(card, S.say(s, s.get("start", {})), 500, 16, 242, 30, 18, ui.GOLD, true, 2)
 var here = S.seats(s).filter(func(id): return s.peoples[id].get("arrives") == null and s.peoples[id].get("cities", []))
 here = [s.you] + here.filter(func(id): return id != s.you)
 var later = S.coming(sim, s)
 var put = func(list, x, head, rows):
  ui.txt(card, "%s   ·   %d" % [head, rows.size()], x, 54, 350, 24, 13, ui.GOLD)
  var a = ui.scroll(card, x, 80, 354, 470, rows.size() * 50 + 4)
  for j in rows.size():
   var r = rows[j]
   var b = ui.btn(a, "", 0, j * 50, 334, 45, func(): who = r.id; keep[list] = a.get_parent().scroll_vertical; app.rebuild(), 3 if r.id == who else 0, r.tip)
   ui.badge(b, "../civilizations/" + r.look, Color(r.hue), Color(sim.Heraldry.SECOND[j % sim.Heraldry.SECOND.size()]), 6, 5, 34)
   ui.fit(ui.txt(b, r.name, 48, 1, 276, 24, 16, ui.PALE, true), 276)
   ui.fit(ui.txt(b, r.note, 48, 23, 276, 18, 13, ui.MUTED), 276)
  var sc = a.get_parent()
  (func(): if is_instance_valid(sc): sc.scroll_vertical = keep.get(list, 0)).call_deferred()
 put.call("here", 20, "ON THE MAP", here.map(func(id):
  var row = row_of(app, s, id)
  var n = s.peoples[id].cities.size()
  return {"id": id, "look": s.peoples[id].get("face", row[6]), "hue": row[7], "name": row[0], "note": "%s   ·   %s%s" % [row[1], row[2], "" if n < 2 else " and %d more" % (n - 1)], "tip": row[3]}))
 put.call("later", 388, "STILL TO COME", later.map(func(r):
  var row = sim.RULERS.filter(func(x): return x[6] == r.key)[0]
  var land = s.peoples[r.host].get("name", "") if r.host else ""
  return {"id": "later:" + r.key, "look": r.key, "hue": row[7], "name": "%s of %s" % [row[1], row[0]], "note": "%s   ·   %s" % [S.say({"step": 12}, {"year": r.year}), "finds a place of their own" if not land else ("will lead %s" if land == row[0] else "takes over %s") % land],
   "tip": "The world goes on by itself until %s. Then you take over%s" % [S.say({"step": 12}, {"year": r.year}), " %s" % land if land else ", on the right spot or another that people truly held"]}))
 ui.rule(card, 20, 560, 722)
 ui.btn(card, "Back", 20, 580, 120, 46, func(): casting = false; app.rebuild(), 0, "", 17)
 var wait = who.begins_with("later:")
 ui.txt(card, "You look on until their time comes, as fast as you like." if wait else "Nothing is scripted. History is yours.", 156, 580, 380, 46, 15, ui.MUTED, false, 0, true)
 ui.btn(card, "Begin", 580, 578, 166, 50, app.play_scenario.bind(picked, "sandbox", false, who), 1, "", 21, true)
static var keep = {}

## Enough of a game to put a goal in words before there is one.
class FakeSim extends RefCounted:
 var options = {}
 func _init(s): options.scenario = s

# ---- during play
static func box(app):
 var sim = app.sim
 var S = sim.Scenario
 if not S.story(sim) or app.modal or app.settle and app.actor == null: return
 var ui = app.ui
 var goals = sim.options.scenario.get("goals", [])
 if goals.is_empty(): return
 var tall = 34 if folded else 38 + goals.size() * 44
 var b = ui.panel(app.hud, 1146, 122, 276, tall, ui.INK, ui.LINE, 5)
 b.name = "Goals"
 ui.txt(b, "GOALS", 14, 6, 120, 22, 13, ui.GOLD, true)
 ui.btn(b, "Show" if folded else "Hide", 206, 4, 62, 26, func(): folded = not folded; app.rebuild(), 0, "", 13)
 if folded: return
 for j in goals.size():
  var r = goals[j]
  var how = S.standing(sim, r)
  var y = 36 + j * 44
  var c = {"met": Color("67d87a"), "lost": Color("e2574c")}.get(how[0], ui.MUTED if r.get("optional", false) else ui.GOLD)
  ui.diamond(b, 18, y + 12, c, 5.0)
  var words = S.words(sim, r)
  var t = ui.txt(b, words, 32, y - 2, 236 - (0 if how[1] == "" else 44), 40, 13, ui.MUTED if how[0] != "open" or r.get("optional", false) else ui.PALE, false, 0, true)
  t.vertical_alignment = VERTICAL_ALIGNMENT_TOP
  t.tooltip_text = words + ("\nNot needed to win" if r.get("optional", false) else "")
  if how[1] and how[0] == "open": ui.txt(b, how[1], 206, y - 2, 60, 20, 13, ui.GOLD, false, 2)

static func dispatch(app):
 var sim = app.sim
 var ui = app.ui
 var mail = sim.options.scenario.get("mail", [])
 if mail.is_empty():
  app.modal = ""
  return
 var m = mail[0]
 var who = int(m.who)
 var d = app.frame(m.title, 760, 470)
 var y = 84
 var row = sim.CIVS[sim.players[who].civ] if who >= 0 else null
 var pic = ui.put(d, Control.new(), 24, 84, 712, 170)
 pic.clip_contents = true
 if row: app.stage_view(pic, 712, 170, row[6], Color(row[7]))
 else: ui.panel(pic, 0, 0, 712, 170, ui.BLUE, ui.LINE, 5, false)
 ui.txt(pic if row == null else d, sim.date(), 0 if row == null else 24, 66 if row == null else 262, 712, 36, 22 if row == null else 15, ui.GOLD, true, 1 if row == null else 0)
 if row: ui.txt(d, "%s   ·   %s" % [row[1], row[0]], 300, 262, 436, 24, 15, ui.MUTED, false, 2)
 var t = ui.txt(d, m.text, 24, 292, 712, 104, 18, ui.TEXT, false, 0, true)
 t.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 ui.btn(d, "Continue" if mail.size() < 2 else "Next   ·   %d more" % (mail.size() - 1), 270, 408, 220, 46, func():
  mail.pop_front()
  if mail.is_empty(): app.close()
  else: app.rebuild(), 1, "", 19, true)
