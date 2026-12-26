extends RefCounted
## Agents on the menus of space: who is at work where, and what one could be sent to do.

static func turns(n): return "%d turn%s" % [n, "" if n == 1 else "s"]

## Your agents, whoever guards home, and the other players who can be spied on out here.
static func panel(app, a, y):
 var ui = app.ui
 var sim = app.sim
 var S = sim.Shadows
 var sc = sim.statecraft
 var f = sim.p
 var ops = sc.ops(f)
 var free = sc.free_agents(sim, f)
 ui.txt(a, "AGENTS", 8, y, 100, 24, 13, ui.GOLD)
 ui.txt(a, "%d in all   ·   %d free" % [sc.agents(sim, f), free], 100, y, 196, 24, 13, ui.MUTED, false, 2)
 y += 28
 for j in ops.size():
  var o = ops[j]
  var row = ui.panel(a, 4, y, 304, 46, Color("12202e"), ui.LINE, 3)
  ui.icon(row, "../production/masks" if o.kind != "Counter-intelligence" else "../production/eye", 9, 11, 24, ui.SEA)
  ui.fit(ui.txt(row, "On guard at home" if o.kind == "Counter-intelligence" else o.kind, 42, 3, 180, 22, 14, ui.PALE), 178)
  ui.fit(ui.txt(row, "Catches those who spy on you" if o.kind == "Counter-intelligence" else "%s   ·   %s" % [S.whom(sim, o), turns(o.left)], 42, 23, 180, 20, 12, ui.SEA), 178)
  if o.kind != S.HELD: ui.btn(row, "Recall", 230, 7, 66, 32, func(): sc.recall(f, j); app.rebuild(), 0, "", 12)
  y += 50
 var b = ui.btn(a, "Post an agent on guard", 4, y, 304, 32, app.spy_send.bind(f.id, "Counter-intelligence") if free > 0 else Callable(), 0, "Enemy agents fail more often, at home and at your stars" if free > 0 else "No free agents", 13)
 b.name = "SpyGuard"
 y += 40
 for id in S.rivals(sim, f):
  ui.fit(ui.txt(a, sim.label(id), 8, y, 180, 24, 15, ui.PALE, true), 178)
  ui.txt(a, "At war" if id in f.war else "%+d" % f.opinion[id], 190, y + 2, 106, 22, 12, Color("ff796d") if id in f.war else ui.MUTED, false, 2)
  y += 26
  y = missions(app, a, y, id)
 return y + 8

## One button that opens the missions against somebody, with the odds of each.
static func missions(app, a, y, who):
 var ui = app.ui
 var sim = app.sim
 var S = sim.Shadows
 var f = sim.p
 if S.watching(sim, f, who):
  var said = "Your charts   ·   " + S.report(sim, who)
  var h = 17 * ceili(said.length() / 46.0) + 3
  ui.txt(a, said, 6, y, 296, h, 12, ui.SEA, false, 0, true)
  y += h + 2
 var open = typeof(app.spy_on) == typeof(who) and app.spy_on == who
 ui.btn(a, "Send an agent   " + ("▴" if open else "▾"), 4, y, 291, 30, func(): app.spy_on = null if open else who; app.rebuild(), 3 if open else 0, "Spying works as on the ground. A caught agent costs relations, and may be held", 13)
 y += 36
 if not open: return y
 for k in S.missions(sim, who):
  var bar = S.check(sim, f, who, k)
  var b = ui.btn(a, "", 12, y, 283, 40, app.spy_send.bind(who, k) if bar == "" else Callable(), 0, bar if bar else S.MISSIONS[k][3])
  ui.fit(ui.txt(b, k, 10, 1, 200, 22, 13, ui.PALE if bar == "" else ui.MUTED), 198)
  ui.fit(ui.txt(b, bar if bar else S.MISSIONS[k][3], 10, 20, 264, 18, 11, ui.MUTED), 262)
  ui.txt(b, "%d%%   ·   %s" % [roundi(100.0 * S.odds(sim, f, who, k)), turns(S.MISSIONS[k][1])], 150, 2, 124, 20, 12, ui.GOLD, false, 2)
  y += 44
 return y + 4
