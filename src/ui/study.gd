extends RefCounted
## The discovery in hand at the top left, and the menu that unfolds from it: every discovery open to research now,
## what it costs in science, what it opens and how long it would take.

const WIDE = 340
static func depth(app): return (746 if app.mini_shut else 620) - 116

## The box itself. The arrow on its right unfolds the menu.
static func box(app, ready):
 # Out of the way while a city's panel is open.
 if app.settle and app.actor == null:
  app.study_open = false
  return
 if app.study_open:
  menu(app)
  return
 var ui = app.ui
 var sim = app.sim
 var lore = sim.lore
 var k = goal(sim)
 var flip = func(): app.study_open = true; app.rebuild()
 if k == "":
  if not ready: return
  var b = ui.btn(app.hud, "", 18, 116, 266, 44, flip, 0, "Choose what to research")
  ui.txt(b, "%d technolog%s to choose from" % [ready.size(), "y" if ready.size() == 1 else "ies"], 12, 7, 210, 30, 15, ui.GOLD)
  ui.txt(b, "▾", 230, 7, 30, 30, 18, ui.GOLD, false, 1)
  ui.alert(app.hud, 282, 119)
  return
 var n = lore.nodes[k]
 var met = k in ready
 var going = lore.begun(sim.p, k)
 var lines = [] if going else lore.explain(sim, sim.p, k, lore.context(sim, sim.p))
 var h = 72 + lines.size() * 22 + (38 if met and not going else 0)
 # The discovery of what is in hand, and how far it has come.
 var clue = spark(sim, k, lore.context(sim, sim.p)) if sim.Sparks.ROWS.has(k) else ""
 var top = 70 + (26 if clue else 0)
 if clue: h += 26
 var road = lore.itinerary(sim.p).filter(func(x): return x != k)
 if road: h += 24
 var b = ui.panel(app.hud, 18, 116, 266, h, Color("1d585bf2") if met and not going else ui.INK, ui.GOLD if met and not going else ui.LINE, 4)
 b.name = "Research"
 ui.ring(b, 35, 36, 25, lore.done(sim.p, k), ui.SEA, 4.5, lore.contact(sim.p, k))
 ui.icon(b, "../knowledge/" + n.icon, 20, 21, 30, ui.SEA)
 ui.btn(b, "", 4, 3, 218, 66, func(): app.tree_sel = k; app.tree_pan = null; app.open("Knowledge"), 2, "Open the knowledge tree")
 var turns = lore.turns(sim, sim.p, k)
 ui.fit(ui.txt(b, k, 70, 8, 152, 28, 17 if k.length() < 15 else 14, ui.PALE, true), 152)
 ui.txt(b, "%d%%   ·   %d turn%s" % [int(lore.done(sim.p, k) * 100.0), turns, "" if turns == 1 else "s"], 70, 36, 152, 20, 13, ui.SEA)
 var arrow = ui.btn(b, "▾", 226, 6, 34, 34, flip, 0, "Show every technology you could research", 18)
 arrow.name = "StudyArrow"
 if clue:
  var made = sim.Sparks.made(sim.p, k)
  if made: ui.icon(b, "Idea", 9, 70, 20, ui.GOLD)
  var from = 33 if made else 11
  var said = ui.txt(b, clue.trim_prefix("Discovery: "), from, 69, 258 - from, 22, 13, ui.GOLD if made else ui.TEXT)
  ui.fit(said, 258 - from)
  said.mouse_filter = Control.MOUSE_FILTER_STOP
  said.tooltip_text = "%s\nIt pays half of the cost of %s%s" % [sim.Sparks.words(sim, k), k, "" if made else "\nTransmission   ·   %d%%" % int(lore.contact(sim.p, k) * 100.0)]
 for j in lines.size():
  var good = lines[j][0]
  var row = ui.txt(b, ("✓  " if good else "·   ") + lines[j][1], 10, top + j * 22, 248, 22, 13, ui.SEA if good else ui.TEXT)
  row.mouse_filter = Control.MOUSE_FILTER_STOP
  row.tooltip_text = lines[j][1]
 if road:
  var then = ui.txt(b, "Then  %s%s" % [road[0], "" if road.size() == 1 else "   ·   %d queued" % road.size()], 10, top + lines.size() * 22, 248, 22, 13, ui.GOLD)
  ui.fit(then, 248)
  then.mouse_filter = Control.MOUSE_FILTER_STOP
  then.tooltip_text = "On the way to %s:\n%s" % [", ".join(sim.p.ahead), "  ›  ".join(road.slice(0, 14))]
 if met and not going:
  ui.btn(b, "Research", 10, h - 36, 246, 30, app.learn_tech.bind(k), 1, "Your cities' science goes into it each turn", 15)
  ui.alert(app.hud, 282, 119)

## The discovery that belongs to a technology, in one line.
static func spark(sim, k, ctx):
 var S = sim.Sparks
 if S.made(sim.p, k): return "Discovery: %s   ·   made %s" % [S.words(sim, k), "by transmission" if sim.p.found[k].get("via", "") else "by your people"]
 var c = S.count(sim, sim.p, k, ctx)
 return "Discovery: %s%s" % [S.words(sim, k), "   ·   %d of %d" % [c[0], c[1]] if c[1] > 1 else ""]

static func goal(sim):
 var k = sim.p.target
 return "" if not k or k in sim.p.tech else k

static func menu(app):
 var ui = app.ui
 var sim = app.sim
 var lore = sim.lore
 var p = sim.p
 var tall = depth(app)
 var d = ui.panel(app.hud, 18, 116, WIDE, tall, ui.INK, ui.LINE, 4)
 d.name = "StudyMenu"
 ui.block(d, 1, 1, WIDE - 2, 84, Color("2f9a955c"))
 var shut = func(): app.study_open = false; app.rebuild()
 var k = goal(sim)
 var out = lore.output(sim, p)
 if k:
  var n = lore.nodes[k]
  ui.ring(d, 38, 42, 28, lore.done(p, k), ui.SEA, 5.0, lore.contact(p, k))
  ui.icon(d, "../knowledge/" + n.icon, 21, 25, 34, ui.SEA)
  ui.fit(ui.txt(d, k, 78, 10, 216, 30, 19, ui.PALE, true), 216)
  var left = lore.turns(sim, p, k)
  ui.txt(d, "%d of %d science   ·   %+.0f%% a turn   ·   %d turn%s" % [roundi(lore.done(p, k) * lore.price(k)), lore.price(k), minf(100.0, lore.share_of(sim, p, k)), left, "" if left == 1 else "s"], 78, 44, 256, 22, 12, ui.SEA)
 else:
  ui.icon(d, "Knowledge", 14, 13, 36)
  ui.txt(d, "Choose a technology", 60, 5, 236, 30, 19, ui.PALE, true)
  ui.txt(d, "Nothing is being researched", 60, 36, 270, 22, 13, ui.GOLD)
 ui.btn(d, "▴", 300, 5, 34, 34, shut, 0, "Fold this menu away", 18).name = "StudyArrow"
 ui.txt(d, "Science %+d a turn" % roundi(out), 16, 92, 170, 24, 14, ui.PALE)
 ui.btn(d, "Knowledge tree", 196, 90, 130, 28, app.open.bind("Knowledge"), 0, "See how every technology leads to the next", 13)
 var ctx = lore.context(sim, p)
 var ready = []
 var waits = []
 for name in lore.order:
  if name in p.tech: continue
  var st = lore.status(sim, p, name, ctx)
  if st[0] or lore.begun(p, name): ready.append(name)
  elif st[1]: waits.append(name)
 var cheap = func(a, b): return lore.price(a) * (1.0 - lore.done(p, a)) < lore.price(b) * (1.0 - lore.done(p, b))
 ready.sort_custom(cheap)
 waits.sort_custom(cheap)
 var a = ui.scroll(d, 8, 124, 328, tall - 132, (32 + ready.size() * 70 if ready else 0) + (32 + waits.size() * 70 if waits else 0) + 8)
 var y = 0
 for grp in [["Ready to research", ready], ["After an earlier technology", waits]]:
  if not grp[1]: continue
  ui.txt(a, grp[0].to_upper(), 8, y + 6, 290, 22, 13, ui.GOLD)
  y += 32
  for name in grp[1]:
   var n = lore.nodes[name]
   var can = grp[1] == ready
   var opens = lore.unlocks(sim, name)
   var needs = lore.explain(sim, p, name, ctx).filter(func(l): return not l[0]).map(func(l): return l[1])
   var tip = "%s   ·   %s Age\n%s" % [name, sim.AGES[n.age], n.opens]
   if opens: tip += "\nUnlocks " + ", ".join(opens)
   if sim.ends(name): tip += "\nGo out of use: " + ", ".join(sim.ends(name))
   if lore.leads_to(name): tip += "\nLeads to " + ", ".join(lore.leads_to(name))
   tip += "\n" + spark(sim, name, ctx)
   if not sim.Sparks.made(p, name): tip += "\nTransmission   ·   %d%%" % int(lore.contact(p, name) * 100.0)
   if lore.early_words(sim, name): tip += "\n" + lore.early_words(sim, name)
   if needs: tip += "\nStill needs: " + ", ".join(needs)
   var done = lore.done(p, name)
   var act = func():
    app.study_open = false
    if can: app.learn_tech(name)
    else: app.pick_tech(name)
   var b = ui.btn(a, "", 2, y, 304, 66, act, 3 if name == k else 0, tip)
   if done > 0.0 or lore.contact(p, name) > 0.0: ui.ring(b, 25, 33, 19, done, ui.SEA, 3.0, lore.contact(p, name))
   ui.icon(b, "../knowledge/" + n.icon, 12, 20, 26, ui.SEA)
   if sim.Sparks.made(p, name): ui.icon(b, "Idea", 3, 3, 14, ui.GOLD)
   var turns = lore.turns(sim, p, name)
   var cost = "%d science / %d turn%s" % [lore.price(name), turns, "" if turns == 1 else "s"]
   var room = ceilf(ui.BODY.get_string_size(cost, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x) + 4
   ui.txt(b, cost, 298 - room, 4, room, 24, 12, ui.GOLD if can and lore.haste(sim, name) > 1.01 else (ui.SEA if can else ui.MUTED), false, 2)
   ui.fit(ui.txt(b, name, 46, 3, 246 - room, 24, 15, ui.PALE if can else ui.TEXT), 246 - room)
   var next = lore.leads_to(name)
   ui.fit(ui.txt(b, "Unlocks  " + ", ".join(opens) if opens else n.opens, 46, 27, 250, 20, 11, ui.GOLD if opens else ui.MUTED), 250)
   ui.fit(ui.txt(b, "Leads to  " + ", ".join(next) if next else "The end of its line", 46, 45, 250, 20, 11, ui.SEA if next else ui.MUTED), 250)
   y += 70
 var sc = a.get_parent()
 sc.get_v_scroll_bar().value_changed.connect(func(x): app.study_scroll = x)
 (func(): if is_instance_valid(sc): sc.scroll_vertical = app.study_scroll).call_deferred()
