extends RefCounted
## The discovery in hand at the top left, and the menu that unfolds from it: every discovery open to study now,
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
  var b = ui.btn(app.hud, "", 18, 116, 266, 44, flip, 0, "Choose what to study")
  ui.txt(b, "%d discover%s to choose from" % [ready.size(), "y" if ready.size() == 1 else "ies"], 12, 7, 210, 30, 15, ui.GOLD)
  ui.txt(b, "▾", 236, 5, 24, 32, 18, ui.GOLD, false, 1)
  ui.alert(app.hud, 282, 119)
  return
 var n = lore.nodes[k]
 var met = k in ready
 var going = lore.begun(sim.p, k)
 var lines = [] if going else lore.explain(sim, sim.p, k, lore.context(sim, sim.p))
 var h = 72 + lines.size() * 22 + (38 if met and not going else 0)
 var b = ui.panel(app.hud, 18, 116, 266, h, Color("1d585bf2") if met and not going else ui.INK, ui.GOLD if met and not going else ui.LINE, 4)
 b.name = "Research"
 ui.icon(b, "../knowledge/" + n.icon, 9, 8, 30, Color(lore.BRANCHES[n.branch]))
 ui.btn(b, "", 4, 3, 222, 64, func(): app.tree_sel = k; app.tree_pan = null; app.open("Knowledge"), 2, "Open the knowledge tree")
 var turns = lore.turns(sim, sim.p, k)
 ui.fit(ui.txt(b, k, 46, 4, 180, 28, 17 if k.length() < 17 else 14, ui.PALE, true), 180)
 ui.txt(b, "%d%%   ·   %+.0f%% a turn   ·   %d turn%s" % [int(lore.done(sim.p, k) * 100.0), minf(100.0, lore.share_of(sim, sim.p, k)), turns, "" if turns == 1 else "s"], 46, 31, 184, 20, 12, ui.SEA)
 ui.meter(b, 10, 58, 246, lore.done(sim.p, k), ui.SEA)
 if lore.contact(sim.p, k) > 0.0: ui.meter(b, 10, 65, 246, lore.contact(sim.p, k), ui.GOLD)
 var arrow = ui.btn(b, "▾", 230, 5, 31, 44, flip, 0, "Show every discovery you could study", 18)
 arrow.name = "StudyArrow"
 for j in lines.size():
  var good = lines[j][0]
  var row = ui.txt(b, ("✓  " if good else "·   ") + lines[j][1], 10, 70 + j * 22, 248, 22, 13, ui.SEA if good else ui.TEXT)
  row.mouse_filter = Control.MOUSE_FILTER_STOP
  row.tooltip_text = lines[j][1]
 if met and not going:
  ui.btn(b, "Study", 10, h - 36, 246, 30, app.learn_tech.bind(k), 1, "Your cities' science goes into it each turn", 15)
  ui.alert(app.hud, 282, 119)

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
  ui.icon(d, "../knowledge/" + n.icon, 14, 13, 36, Color(lore.BRANCHES[n.branch]))
  ui.fit(ui.txt(d, k, 60, 5, 236, 30, 19, ui.PALE, true), 236)
  var left = lore.turns(sim, p, k)
  ui.txt(d, "%d of %d science   ·   %+.0f%% a turn   ·   %d turn%s" % [roundi(lore.done(p, k) * lore.price(k)), lore.price(k), minf(100.0, lore.share_of(sim, p, k)), left, "" if left == 1 else "s"], 60, 36, 270, 22, 13, ui.SEA)
  ui.meter(d, 14, 66, 312, lore.done(p, k), ui.SEA)
 else:
  ui.icon(d, "Knowledge", 14, 13, 36)
  ui.txt(d, "Choose a discovery", 60, 5, 236, 30, 19, ui.PALE, true)
  ui.txt(d, "Nothing is being studied", 60, 36, 270, 22, 13, ui.GOLD)
 ui.btn(d, "▴", 300, 5, 34, 34, shut, 0, "Fold this menu away", 18).name = "StudyArrow"
 ui.txt(d, "Science %+d a turn" % roundi(out), 16, 92, 170, 24, 14, ui.PALE)
 ui.btn(d, "Knowledge tree", 196, 90, 130, 28, app.open.bind("Knowledge"), 0, "See how every discovery leads to the next", 13)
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
 var a = ui.scroll(d, 8, 124, 328, tall - 132, (32 + ready.size() * 58 if ready else 0) + (32 + waits.size() * 58 if waits else 0) + 8)
 var y = 0
 for grp in [["Ready to study", ready], ["Waiting on a requirement", waits]]:
  if not grp[1]: continue
  ui.txt(a, grp[0].to_upper(), 8, y + 6, 290, 22, 13, ui.GOLD)
  y += 32
  for name in grp[1]:
   var n = lore.nodes[name]
   var can = grp[1] == ready
   var opens = lore.unlocks(sim, name)
   var needs = lore.explain(sim, p, name, ctx).filter(func(l): return not l[0]).map(func(l): return l[1])
   var tip = "%s   ·   %s, %s Age\n%s" % [name, n.branch, sim.AGES[n.age], n.opens]
   if opens: tip += "\nOpens " + ", ".join(opens)
   if lore.contact(p, name) > 0.0: tip += "\nContact with others   ·   %d%% of the way to a gift of this discovery" % int(lore.contact(p, name) * 100.0)
   if needs: tip += "\nStill needs: " + ", ".join(needs)
   var act = app.learn_tech.bind(name) if can else app.pick_tech.bind(name)
   var b = ui.btn(a, "", 2, y, 304, 54, act, 3 if name == k else 0, tip)
   ui.icon(b, "../knowledge/" + n.icon, 8, 11, 30, Color(lore.BRANCHES[n.branch]) if can else ui.MUTED)
   ui.fit(ui.txt(b, name, 46, 3, 172, 24, 15, ui.PALE if can else ui.TEXT), 172)
   var turns = lore.turns(sim, p, name)
   ui.txt(b, "%d turn%s" % [turns, "" if turns == 1 else "s"], 218, 3, 80, 24, 13, ui.SEA if can else ui.MUTED, false, 2)
   ui.fit(ui.txt(b, ", ".join(opens) if can and opens else (needs[0] if needs else n.opens), 46, 27, 178, 20, 11, ui.MUTED if can else Color("e9a9a0")), 178)
   ui.txt(b, "%d science" % lore.price(name), 218, 27, 80, 20, 11, ui.TEXT, false, 2)
   var done = lore.done(p, name)
   if done > 0.0 and can: ui.meter(b, 46, 48, 250, done, ui.SEA)
   if lore.contact(p, name) > 0.0: ui.meter(b, 46, 52, 250, lore.contact(p, name), ui.GOLD)
   y += 58
 var sc = a.get_parent()
 sc.get_v_scroll_bar().value_changed.connect(func(x): app.study_scroll = x)
 (func(): if is_instance_valid(sc): sc.scroll_vertical = app.study_scroll).call_deferred()
