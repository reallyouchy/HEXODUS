extends RefCounted
## What the figures of the top bar are made of, for the hover box (card.gd): {title, icon, rows: [[label, words, colour]]}.
const Arms = preload("res://src/heraldry.gd")
const GOOD = Color("a6e88a")
const BAD = Color("ff9f85")

static func signed(n, tail = ""): return ("%+d" % roundi(n) if absf(n) >= 10.0 or is_equal_approx(n, roundf(n)) else "%+.1f" % n) + tail
static func tone(n): return GOOD if n > 0.0 else (BAD if n < 0.0 else null)

## The largest few of a list of [name, number], one to a line, and the rest in one sum.
static func top(list, word, most = 4, plus = true):
 list = list.filter(func(r): return absf(r[1]) >= 0.05)
 list.sort_custom(func(a, b): return absf(a[1]) > absf(b[1]))
 var say = func(n): return signed(n) if plus else str(roundi(n))
 var lines = list.slice(0, most).map(func(r): return "%s  %s" % [say.call(r[1]), r[0]])
 var rest = list.slice(most)
 if rest: lines.append("%s  %d more" % [say.call(rest.reduce(func(s, r): return s + r[1], 0.0)), rest.size()])
 return [[word, "\n".join(lines), null]] if lines else []

static func card(app, k, sums, yields):
 var sim = app.sim
 var p = sim.p
 var rows = []
 var each = func(j): return yields.map(func(y): return [y[0].name, y[1][j]])
 match k:
  "Gold":
   rows = [["In store", sim.Money.sum(p, p.stock.Gold), null], ["Each turn", signed(sums[0]), tone(sums[0])]] + top(each.call(3), "Cities")
   var flow = sim.Money.flow(sim, p)
   if flow: rows.append(["Currencies", signed(flow) + "  from whose money cities use", tone(flow)])
   var made = yields.reduce(func(s, y): return s + y[1][3], 0) + flow
   var due = sim.Economy.Bank.due(p, made)
   if due: rows.append(["Bank", signed(-due) + "  owed on loans", tone(-due)])
   if sim.Money.issued(p): rows.append(["Exchange rate", "%.2f" % p.coin.rate, null])
   rows.append(["Used for", "Buying units, buildings and land, upkeep and trade deals", app.ui.MUTED])
  "Knowledge":
   var pace = sim.speed
   rows = [["Each turn", signed(sums[1]), tone(sums[1])]] + top(yields.map(func(y): return [y[0].name, maxf(0.0, y[1][2]) * pace]), "Cities")
   var extra = 15 * int("Lunar port" in p.projects) + 25 * int("Technological Singularity" in p.tech)
   if extra: rows.append(["Projects", signed(extra * pace), GOOD])
   var goal = app.Study.goal(sim)
   var turns = sim.lore.turns(sim, p, goal) if goal else 0
   rows.append(["Learning", "%s  ·  %d turn%s" % [goal, turns, "" if turns == 1 else "s"] if goal else "Nothing. Choose a technology", app.ui.GOLD if goal else BAD])
   rows.append(["Comes from", "Every resident, libraries, schools, specialists and trade", app.ui.MUTED])
  "Culture":
   var lead = sim.influence_lead(p)
   rows = [["Your share", app.culture_words(sums[7]) + " of the world's residents follow your culture", null],
    ["Influence", "%d a turn  ·  %+d%% against the average people" % [roundi(sums[3]), lead], tone(lead)]]
   rows += top(yields.map(func(y): return [y[0].name, sim.city_influence(y[0], y[1])]), "Cities")
   rows.append(["Victory", "+%d%% influence and the lead in most settlements" % sim.Life.DATA.influence_lead, app.ui.GOLD])
   rows.append(["Comes from", "Residents, monuments, theaters, wonders and great works", app.ui.MUTED])
  "Religion":
   if p.faith:
    var flock = sim.cities.map(func(c): return [c.name, float(c.faith.get(p.id, 0))])
    rows = [["Faith", p.faith, null], ["Followers", str(int(sums[4])), null], ["It leads in", "%d of %d settlements" % [sums[2], sim.cities.size()], null]] + top(flock, "Most in", 4, false)
    rows.append(["Victory", "Lead in most settlements of several peoples", app.ui.GOLD])
   else: rows = [["Faith", "None of yours yet. A great prophet founds one", null]]
  "Diplomacy":
   var mine = sim.statecraft.benches(sim).filter(func(b): return b.voice == p.id)
   rows = [["Your votes", "%d of %d in the %s" % [sums[5], sums[6], sim.statecraft.title(sim).to_lower()], null]]
   rows += top(mine.map(func(b): return [b.name, float(b.votes)]), "Cast by", 5, false)
   rows.append(["Victory", "Become suzerain of enough city states" if sim.win_age() < sim.Statecraft.COUNCIL_AGE and not sim.Scenario.on(sim) else "More than half in a world election", app.ui.GOLD])
  "Military":
   var kinds = {}
   var troops = sim.troops(p.id)
   for u in troops:
    var n = sim.power(u)
    if n > 0: kinds[u.kind] = kinds.get(u.kind, [0, 0.0])
    if n > 0: kinds[u.kind] = [kinds[u.kind][0] + 1, kinds[u.kind][1] + n]
   var rank = sim.players.filter(func(f): return f.id != p.id and not f.has("dormant") and sim.towns(f.id) and sim.met(p, f) and sim.might(f.id) > sim.might(p.id)).size()
   rows = [["Strength", str(roundi(sim.might(p.id))), null]] + top(kinds.keys().map(func(q): return ["%d × %s" % [kinds[q][0], sim.title(q)], kinds[q][1]]), "Troops", 5, false)
   rows.append(["Rank", "%s among the peoples you know" % ["Strongest", "Second", "Third"][rank] if rank < 3 else "%d peoples you know are stronger" % rank, null])
   rows.append(["Victory", "Take the capitals of your rivals", app.ui.GOLD])
 return {"title": {"Knowledge": "Science", "Diplomacy": "World council", "Military": "Army"}.get(k, k), "icon": k, "tone": app.ui.ROADS.get(k, app.ui.GOLD), "rows": rows}
