extends RefCounted
## With true-time starts a people that comes late first watches the ages pass: the whole world lies open,
## the turns run by themselves, and the game hands over the moment its hour strikes.
const RATES = [1.0, 2.5, 6.0]

static func show(m):
 var sim = m.sim
 var ui = m.ui
 var p = sim.p
 var row = sim.CIVS[p.civ]
 var free = sim.options.get("observe", false)
 var left = 0 if free else maxi(0, p.dormant - sim.turn)
 var top = ui.panel(m.hud, 0, 0, 1440, 54, ui.INK, ui.LINE, 0)
 # Someone may be waiting for the year in which they take over a people of the map.
 var hour = sim.options.crown if sim.options.has("crown") else sim.options.scenario.await if sim.Scenario.on(sim) and sim.options.scenario.has("await") else {}
 var waits = ""
 if hour:
  var who = sim.RULERS[hour.civ] if hour.has("civ") else sim.RULERS.filter(func(r): return r[6] == hour.key)[0]
  waits = "%s takes over in %d turns" % [who[1], maxi(0, hour.turn - sim.turn)]
 if not free: ui.icon(top, "../civilizations/" + row[6], 14, 9, 36, Color(row[7]))
 else: ui.icon(top, "../production/eye", 16, 11, 32)
 ui.txt(top, sim.date(), 420, 4, 600, 30, 24, ui.PALE, true, 1)
 ui.txt(top, "%s Age   ·   Turn %d" % [sim.AGES[sim.age_at(sim.turn)], sim.turn], 420, 31, 600, 20, 14, ui.GOLD, false, 1)
 ui.txt(top, "You are watching history", 62, 5, 340, 26, 18, ui.PALE, true)
 ui.txt(top, waits if waits else "Observer mode" if free else "%s enters it in %d turn%s" % [row[0], left, "" if left == 1 else "s"], 62, 29, 340, 20, 14, ui.MUTED)
 ui.glyph(top, "Menu", 1386, 4, 48, 46, m.open.bind("Menu"), "Game menu   ·   Esc", 0, 26)
 # The peoples of the age, largest first.
 var folk = sim.players.filter(func(f): return not f.has("dormant") and sim.towns(f.id).size() + sim.troops(f.id).size() > 0)
 folk.sort_custom(func(a, b): return sim.towns(a.id).size() > sim.towns(b.id).size())
 # The list ends above the small map, and rolls when the world is crowded.
 var room = 546 if not m.mini_shut else 672
 var side = ui.panel(m.hud, 18, 72, 256, mini(room, 44 + 34 * folk.size()), ui.INK, ui.LINE)
 ui.txt(side, "Peoples of the world", 12, 6, 228, 26, 16, ui.GOLD, true)
 ui.txt(side, str(folk.size()), 180, 6, 62, 26, 15, ui.MUTED, false, 2)
 var list = ui.scroll(side, 4, 36, 250, mini(room, 44 + 34 * folk.size()) - 42, 34 * folk.size())
 for j in folk.size():
  var f = folk[j]
  var c = sim.CIVS[f.civ]
  var towns = sim.towns(f.id)
  var b = ui.btn(list, "", 2, j * 34, 234, 31, m.look.bind(towns[0].at if towns else f.home), 2, "Go to %s" % c[0])
  ui.icon(b, "../civilizations/" + c[6], 6, 4, 22, Color(c[7]))
  ui.txt(b, c[0], 36, 1, 140, 28, 15, ui.TEXT)
  ui.txt(b, "%d" % towns.size(), 176, 1, 48, 28, 15, ui.MUTED, false, 2)
 var n = m.headlines.size()
 if n:
  var feed = ui.panel(m.hud, 1082, 72, 340, 18 + 26 * n, ui.INK, ui.LINE)
  for j in n:
   var h = m.headlines[n - 1 - j]
   ui.txt(feed, h[0], 12, 8 + j * 26, 74, 24, 13, ui.GOLD)
   ui.txt(feed, h[1], 88, 8 + j * 26, 244, 24, 13, ui.PALE if j == 0 else ui.TEXT)
 m.mini_panel()
 var dock = ui.panel(m.hud, 410, 722, 620, 70, ui.INK, ui.LINE)
 if not free: ui.meter(dock, 12, 8, 596, clampf(1.0 - left / maxf(1.0, p.dormant - m.watch_from), 0.0, 1.0), Color(row[7]))
 if m.skipping:
  ui.txt(dock, "The ages pass   ·   %d turns to go" % left, 12, 20, 596, 42, 19, ui.PALE, true, 1)
  return
 var y = 14 if free else 20
 ui.btn(dock, "Pause" if m.watch_on else "Play", 12, y, 92, 42, m.watch_pause, 3 if m.watch_on else 0, "Let the turns run by themselves, or hold them", 17)
 for j in 3:
  ui.btn(dock, ["Slow", "Fast", "Faster"][j], 112 + j * 76, y, 72, 42, m.watch_pace.bind(j), 3 if m.watch_on and m.watch_rate == j else 0, "How quickly the years go by", 15)
 ui.btn(dock, "Next turn", 348, y, 260 if free else 112, 42, m.watch_once, 1, "Play a single turn, then wait", 17)
 if not free: ui.btn(dock, "Go to my people", 468, y, 140, 42, m.watch_skip, 0, "Pass over the years that remain", 15)
