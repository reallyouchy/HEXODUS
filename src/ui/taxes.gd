extends RefCounted
## Taxes on trade: one rate for your own merchants, one for each people's, and what they bring.

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var T = sim.Taxes
 var d = app.frame("Trade taxes", 1160, 664)
 if not T.open(sim, p):
  ui.txt(d, "Discover Currency to tax trade", 40, 290, 1080, 40, 24, ui.PALE, true, 1)
  ui.txt(d, "Until then merchants carry goods for goods, and there is no coin to take a share of.", 40, 334, 1080, 30, 16, ui.MUTED, false, 1)
  return
 var again = func():
  app.sfx("gavel")
  sim.Trade.sync(sim)
  app.rebuild()
 # Your own merchants.
 var left = ui.panel(d, 24, 84, 452, 556, ui.BLUE, ui.LINE, 5, false)
 ui.txt(left, "MARKET TAX   ·   ON YOUR OWN MERCHANTS", 16, 8, 420, 22, 13, ui.GOLD)
 for j in T.MARKET.size():
  var row = T.MARKET[j]
  var on = T.market(p) == j
  var b = ui.btn(left, "", 16, 36 + j * 74, 420, 68, func(): T.set_market(p, j); again.call(), 3 if on else 0, "")
  ui.txt(b, row[0], 14, 4, 180, 26, 18, ui.PALE, true)
  ui.txt(b, "%d%% of a trip's profit" % roundi(row[1] * 100), 190, 6, 216, 22, 14, ui.GOLD, false, 2)
  ui.txt(b, row[4], 14, 30, 394, 36, 13, ui.TEXT if on else ui.MUTED, false, 0, true)
 ui.rule(left, 16, 342, 420)
 ui.txt(left, "WHAT IT BRINGS", 16, 352, 300, 22, 13, ui.GOLD)
 var lanes = p.get("lanes", [])
 var a_turn = 0.0
 for u in sim.Trade.running(sim, p):
  for l in lanes: if l.uid == u.uid: a_turn += l.gold / float(maxi(1, 2 * ceili((l.path.size() - 1) / maxf(1.0, sim.pace(u)))))
 var rows = [["Routes on the road", "%d of %d" % [sim.Trade.running(sim, p).size(), sim.Trade.capacity(sim, p)]], ["Your merchants bring home", "about %d gold a turn" % roundi(a_turn)], ["Customs from foreign merchants", "%d gold in 20 turns" % T.taken(p, "customs")], ["Taken from you at foreign gates", "%d gold in 20 turns" % T.taken(p, "abroad")]]
 for j in rows.size():
  ui.txt(left, rows[j][0], 16, 380 + j * 28, 250, 24, 15, ui.TEXT)
  ui.txt(left, rows[j][1], 236, 380 + j * 28, 200, 24, 15, ui.PALE, false, 2)
 var hit = sim.towns(p.id).filter(func(c): return T.mood(sim, c) != 0)
 ui.txt(left, "Happiness %+d in %d trading cit%s" % [T.MARKET[T.market(p)][2], hit.size(), "y" if hit.size() == 1 else "ies"] if hit else "No city minds the tax as it stands.", 16, 504, 420, 24, 14, ui.MUTED)
 # Everybody else's.
 var right = ui.panel(d, 488, 84, 648, 556, ui.BLUE, ui.LINE, 5, false)
 ui.txt(right, "CUSTOMS   ·   ON FOREIGN MERCHANTS IN YOUR CITIES", 16, 8, 500, 22, 13, ui.GOLD)
 var known = sim.players.filter(func(f): return f != p and not f.has("dormant") and app.met(f.id))
 if not known: ui.txt(right, "You have met no other people yet.", 16, 40, 600, 26, 15, ui.MUTED)
 var s = ui.scroll(right, 10, 36, 628, 452, known.size() * 84)
 for j in known.size():
  var f = known[j]
  var b = ui.panel(s, 4, j * 84, 602, 78, Color(ui.BLUE, 0.6), ui.LINE, 4, false)
  var tone = app.Arms.main(sim, f.id)
  ui.icon(b, app.Arms.crest(sim, f.id), 12, 10, 34, tone.lightened(0.25))
  ui.fit(ui.txt(b, sim.label(f.id), 56, 6, 170, 26, 17, ui.PALE, true), 168)
  var theirs = T.customs(sim, f, p.id)
  var pact = sim.has_accord(p.id, f.id, "Trade pact")
  ui.txt(b, ("At war. No merchant passes" if f.id in p.war else "They ask %s of yours%s" % [T.CUSTOMS[theirs][0].to_lower() if theirs else "nothing", "   ·   Trade pact" if pact else ""]) if T.open(sim, f) else "They have no coin yet", 56, 32, 220, 22, 12, ui.MUTED)
  ui.txt(b, "Relations %+d" % p.opinion[f.id] if p.opinion.size() > f.id else "", 56, 50, 200, 22, 12, ui.MUTED)
  for k in T.CUSTOMS.size():
   var can = not (pact and k > 1)
   ui.btn(b, T.CUSTOMS[k][0], 288 + k * 77, 20, 72, 38, (func(): T.set_customs(sim, p, f.id, k); again.call()) if can else Callable(), 3 if T.customs(sim, p, f.id) == k else 0, T.CUSTOMS[k][3] if can else "Your trade pact holds customs at 10% at most", 15)
 ui.txt(right, "Rulers answer a high duty with one of their own. A rate you change moves relations at once, and each visit moves them again.", 16, 500, 616, 46, 13, ui.MUTED, false, 0, true)
