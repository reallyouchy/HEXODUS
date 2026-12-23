extends RefCounted
## With true-time starts a people that comes late first watches the ages pass: the whole world lies open,
## the turns run by themselves, and the game hands over the moment its hour strikes.
const RATES = [1.0, 2.5, 6.0]

static func show(m):
 var sim = m.sim
 var ui = m.ui
 var p = sim.p
 var row = sim.CIVS[p.civ]
 var left = maxi(0, p.dormant - sim.turn)
 var top = ui.panel(m.hud, 0, 0, 1440, 54, ui.INK, ui.LINE, 0)
 ui.icon(top, "../civilizations/" + row[6], 14, 9, 36, Color(row[7]))
 ui.txt(top, sim.date(), 420, 4, 600, 30, 24, ui.PALE, true, 1)
 ui.txt(top, "%s Age   ·   Turn %d" % [sim.AGES[sim.age_at(sim.turn)], sim.turn], 420, 31, 600, 20, 14, ui.GOLD, false, 1)
 ui.txt(top, "You are watching history", 62, 5, 340, 26, 18, ui.PALE, true)
 ui.txt(top, "%s enters it in %d turn%s" % [row[0], left, "" if left == 1 else "s"], 62, 29, 340, 20, 14, ui.MUTED)
 ui.glyph(top, "Menu", 1386, 4, 48, 46, m.open.bind("Menu"), "Game menu   ·   Esc", 0, 26)
 # The peoples of the age, largest first.
 var folk = sim.players.filter(func(f): return not f.has("dormant") and sim.towns(f.id).size() + sim.troops(f.id).size() > 0)
 folk.sort_custom(func(a, b): return sim.towns(a.id).size() > sim.towns(b.id).size())
 var side = ui.panel(m.hud, 18, 72, 252, 40 + 34 * folk.size(), ui.INK, ui.LINE)
 ui.txt(side, "Peoples of the world", 12, 6, 228, 26, 16, ui.GOLD, true)
 for j in folk.size():
  var f = folk[j]
  var c = sim.CIVS[f.civ]
  var towns = sim.towns(f.id)
  var b = ui.btn(side, "", 6, 36 + j * 34, 240, 31, m.look.bind(towns[0].at if towns else f.home), 2, "Go to %s" % c[0])
  ui.icon(b, "../civilizations/" + c[6], 6, 4, 22, Color(c[7]))
  ui.txt(b, c[0], 36, 1, 140, 28, 15, ui.TEXT)
  ui.txt(b, "%d" % towns.size(), 180, 1, 50, 28, 15, ui.MUTED, false, 2)
 var n = m.headlines.size()
 if n:
  var feed = ui.panel(m.hud, 1082, 72, 340, 18 + 26 * n, ui.INK, ui.LINE)
  for j in n:
   var h = m.headlines[n - 1 - j]
   ui.txt(feed, h[0], 12, 8 + j * 26, 74, 24, 13, ui.GOLD)
   ui.txt(feed, h[1], 88, 8 + j * 26, 244, 24, 13, ui.PALE if j == 0 else ui.TEXT)
 var dock = ui.panel(m.hud, 410, 722, 620, 70, ui.INK, ui.LINE)
 ui.meter(dock, 12, 8, 596, clampf(1.0 - left / maxf(1.0, p.dormant - m.watch_from), 0.0, 1.0), Color(row[7]))
 if m.skipping:
  ui.txt(dock, "The ages pass   ·   %d turns to go" % left, 12, 20, 596, 42, 19, ui.PALE, true, 1)
  return
 ui.btn(dock, "Pause" if m.watch_on else "Resume", 12, 20, 128, 42, m.watch_pause, 3 if not m.watch_on else 0, "Space", 17)
 for j in 3:
  ui.btn(dock, ["Slow", "Fast", "Faster"][j], 150 + j * 82, 20, 76, 42, m.watch_pace.bind(j), 3 if m.watch_rate == j else 0, "How quickly the years go by", 15)
 ui.btn(dock, "Go to my people  ›", 404, 20, 204, 42, m.watch_skip, 1, "Pass over the years that remain", 17)
