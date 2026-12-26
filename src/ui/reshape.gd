extends RefCounted
## Before a whole world is remade: what will change, and which settlements may not live through it.
static func show(app):
 var ui = app.ui
 var sim = app.sim
 var T = sim.Terraform
 var ask = app.reshaping
 if ask.is_empty(): return app.close()
 var place = ask[0]
 var row = sim.ENGINES[ask[1]]
 var toll = T.toll(sim, place, ask[1], ask[2])
 var tall = 300 + 40 * clampi(toll.size(), 1, 6)
 var d = app.frame("Remake " + place, 700, tall)
 ui.icon(d, row[5], 34, 88, 40, ui.GOLD)
 ui.txt(d, app.RealmUI.named(ask[1], ask[2], false), 86, 84, 580, 28, 20, ui.PALE, true)
 ui.txt(d, "%d components, %d electricity   ·   done in %d turns" % [row[2], row[3], row[4]], 86, 112, 580, 24, 14, ui.MUTED)
 var y = 150
 ui.txt(d, "%d settlement%s may be destroyed. Sky domes turn away three losses in four." % [toll.size(), "" if toll.size() == 1 else "s"] if toll else "No settlement stands in danger.", 34, y, 632, 26, 15, Color("ff9783") if toll else ui.SEA)
 y += 34
 var a = ui.scroll(d, 30, y, 640, 40 * clampi(toll.size(), 1, 6), 40 * maxi(1, toll.size()))
 for j in toll.size():
  var e = toll[j]
  var b = ui.panel(a, 4, 40 * j, 620, 36, ui.BLUE, ui.LINE)
  var tone = Color(sim.tone(e.owner)) if e.owner < sim.players.size() else ui.MUTED
  ui.block(b, 1, 1, 5, 34, tone)
  ui.fit(ui.txt(b, e.name + ("" if e.owner == sim.p.id else "   ·   " + sim.label(e.owner)), 16, 6, 250, 24, 15, ui.PALE), 248)
  ui.txt(b, ("Under a sky dome" if e.domed else "Could be %s" % T.FATES[e.fate][1]), 270, 7, 240, 24, 13, ui.SEA if e.domed else ui.MUTED)
  ui.txt(b, "%d%% risk" % maxi(1, roundi(e.chance * 100)), 500, 6, 106, 24, 15, Color("ff796d") if e.chance >= 0.3 else (ui.GOLD if e.chance >= 0.1 else ui.SEA), false, 2)
 ui.btn(d, "Leave it as it is", 34, tall - 66, 230, 44, app.close)
 var why = T.global_check(sim, sim.p, place, ask[1], ask[2])
 ui.btn(d, "Begin", 436, tall - 66, 230, 44, app.engineer_now if why == "" else Callable(), 1, why, 20, true)
