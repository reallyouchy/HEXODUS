extends RefCounted
## The audience with a city state or a clan: who they are on the left, what can be done with them along the foot.

const Troupe = preload("res://src/cast.gd")
## Every city and clan has an envoy of its own with words of its own (tools/cast_minors.py).
static func says(app, post, which):
 if post.has("star"): return app.Foreign.says(app.sim, post.name, ["greet", "Pleased", "Angry"][which])
 return app.Stages.line(Troupe.of_post(app.sim, post), ["greet", "Pleased", "Angry"][which])

static func draw(app, d, w, h):
 var sim = app.sim
 var ui = app.ui
 var id = app.partner
 var post = sim.posts[id - sim.players.size()]
 var city = post.type == "Envoy"
 var me = sim.p
 var war = id in me.war
 var row = sim.Clans.row(post)
 var mine = post.get("overlord", -1) == sim.active
 var bond = float(me.opinion[id])
 var side = ui.panel(d, 56, 62, 470, 478, Color(0.03, 0.12, 0.14, 0.86), ui.GOLD if mine else ui.LINE, 6)
 # A city state shows its archetype: the sign and rim in its colour, over the black that all of them share.
 var kind = app.Arms.Archetypes.of(post) if city else ""
 if city: ui.badge(side, app.Arms.Archetypes.sign(kind), app.Arms.main(sim, id), app.Arms.second(sim, id), 20, 12, 50)
 ui.fit(ui.txt(side, sim.label(id).to_upper(), 82 if city else 22, 6 if city else 12, 366 if city else 426, 40 if city else 46, 29 if city else 33, ui.PALE, true, 0), 366 if city else 426)
 if city: ui.txt(side, (kind + " city state").to_upper(), 82, 42, 366, 18, 12, app.Arms.main(sim, id).lightened(0.6), false, 0)
 var rank = sim.Clans.standing(sim, me, post) if city else 0
 var tie = ["At war", Color("f0a48c")] if war else (["You are suzerain", ui.GOLD] if rank == 2 else (["Friend", ui.SEA] if rank == 1 else ["Neutral", ui.MUTED]))
 var land = "" if post.has("star") else sim.Clans.LANDS.get(row[0], [""])[0]
 ui.fit(ui.txt(side, row[1] + ("   ·   " + land if land else ""), 24, 62, 296, 24, 16, ui.GOLD), 296)
 ui.txt(side, tie[0], 250, 62, 198, 24, 16, tie[1], false, 2)
 ui.rule(side, 22, 92, 426)
 var y = 101
 var at = [side, y]
 if city:
  _row(app, at, "Gold", row[2], "All of it for the suzerain, half for a friend at 20 relations" if rank < 2 else "All of it comes to you", ui.GOLD)
  if not post.has("star"): _row(app, at, "Legends", sim.Gifts.title(sim.Gifts.Data.STATES[row[0]]), "Suzerain only   ·   " + sim.Gifts.words("STATES", row[0]), ui.GOLD)
  _row(app, at, row[5], row[5], "Suzerain only   ·   " + row[7], ui.SEA)
  _row(app, at, "Diplomacy", _votes(sim, post), "A suzerain casts them", ui.GOLD)
 else:
  _row(app, at, "Pillage", row[2], "Raids by chance each turn on the settlements they reach", ui.GOLD)
  var truce = post.truce.get(sim.active, -1) - sim.turn
  _row(app, at, "Diplomacy", "Peace with you for %d turns" % truce if truce > 0 else ("Their raiders pass you by" if bond >= row[4] else "They may raid you"), "From %d relations their raiders leave you alone" % row[4], ui.GOLD)
  _row(app, at, "Home", "Can become a city state", "At 50 relations, under your protection", ui.GOLD)
 if post.has("star"): _row(app, at, "Space", "At " + post.star, "%s   ·   %s" % [sim.Starfolk.row(sim, post.name).leader, sim.Shadows.report(sim, id) if sim.Shadows.watching(sim, me, id) else "Send an agent to learn of its fleet"], ui.GOLD)
 _row(app, at, "Fortify", "Defense %d   ·   %d of 100 health" % [roundi(sim.Clans.guard(me, post)), post.hp], "Fields " + sim.Clans.soldier(sim, me, post).to_lower(), ui.GOLD)
 y = at[1]
 ui.rule(side, 22, y + 4, 426)
 ui.txt(side, "Who they lean toward", 24, y + 10, 240, 22, 14, ui.GOLD)
 var goal = sim.Clans.bar(sim, me) if city else int(row[4])
 ui.txt(side, "%s at %d" % ["Suzerain" if city else "No raids", goal], 250, y + 10, 198, 22, 13, ui.MUTED, false, 2)
 y += 36
 var all = sim.players.filter(func(f): return f.id == sim.active or sim.towns(f.id))
 all.sort_custom(func(a, b): return a.opinion[id] > b.opinion[id])
 var show = all.slice(0, 4 if y < 400 else 3)
 if not show.any(func(f): return f.id == sim.active): show[-1] = me
 for f in show:
  var c = sim.hue(f).lightened(0.15)
  var o = float(f.opinion[id])
  ui.txt(side, sim.label(f.id), 24, y, 142, 20, 14, ui.PALE if f.id == sim.active else ui.TEXT)
  if post.get("overlord", -1) == f.id: ui.icon(side, "Government", 168, y, 19, ui.GOLD)
  ui.meter(side, 194, y + 8, 200, clampf(o / 100.0, 0.0, 1.0), c)
  ui.block(side, 194 + int(goal * 2.0), y + 2, 2, 16, ui.GOLD)
  ui.txt(side, "%+d" % int(o), 398, y, 50, 20, 14, ui.MUTED, false, 2)
  y += 25
 side.size.y = y + 12
 # What they say, and what they want done.
 var asked = sim.Clans.quest(post, sim.active)
 var said = app.response if app.response else (asked.said if asked and asked.has("said") and asked.get("fresh", false) else says(app, post, 0))
 ui.txt(d, "“" + said + "”", 60, h - (262 if asked and asked.has("text") else 236), 1320, 40, 24, ui.TEXT, true, 0)
 var favor = sim.Clans.quest(post, sim.active)
 var tall = favor and favor.has("text")
 if tall:
  favor.erase("fresh")
  var card = ui.panel(d, 56, h - 216, 1328, 38, Color("4a3a14e0"), ui.GOLD, 4)
  ui.icon(card, "Legends", 12, 5, 27)
  ui.txt(card, "Favor   ·   " + favor.text, 50, 6, 780, 26, 17, ui.PALE)
  ui.txt(card, "+%d relations%s   ·   %d turns left" % [sim.Clans.love(sim, me, favor), "   ·   " + sim.Gifts.gift_words(sim.Clans.pay(me, favor)) if sim.Clans.pay(me, favor) else "", maxi(0, favor.until - sim.turn)], 850, 7, 462, 24, 15, ui.GOLD, false, 2)
 var icons = {"Offer gift": "Gold", "Exchange maps": "Atlas", "Hire mercenaries": "Military", "Become suzerain": "Government", sim.Clans.JOIN: "Government", "Pay tribute": "Gold", "Incite raid": "Pillage", "Settle the clan": "Home", "Declare war": "Combine", "Make peace": "Diplomacy"}
 var gold = me.stock.Gold
 var asks = []
 if war: asks.append(["Make peace", "12 gold", "" if not sim.has("Currency") or gold >= 12 else "Needs 12 gold", "The fighting ends and their gates open again"])
 else:
  asks.append(["Offer gift", "8 gold   ·   +15 relations", "Needs Currency" if not sim.has("Currency") else (sim.gift_bar(id) if sim.gift_bar(id) else ("" if gold >= 8 else "Needs 8 gold")), "Every gift brings the suzerainty closer"])
  asks.append(["Exchange maps", "Free", "" if bond >= 10 else "Needs 10 relations", "See the lands they know"])
  for a in sim.Clans.choices(sim, me, post):
   var bits = a[1].split("   ·   ")
   asks.append([a[0], bits[0], a[2], bits[1] if bits.size() > 1 else ""])
  asks.append(["Declare war", "Ends the friendship", "", "Other cities will remember it"])
 var each = 1328.0 / maxi(4, asks.size())
 for i in asks.size():
  var a = asks[i]
  var open = a[2] == ""
  var style = 5 if a[0] == "Declare war" else (1 if a[0] in ["Become suzerain", sim.Clans.JOIN] and open else 0)
  var b = ui.btn(d, "", 56 + i * each, h - 168, each - 10, 106, app.negotiate.bind(a[0]) if open else Callable(), style, a[3] if open else a[2])
  b.disabled = not open
  b.modulate.a = 1.0 if open else 0.72
  var ink = Color("17302e") if style == 1 else ui.PALE
  ui.icon(b, icons.get(a[0], "Diplomacy"), 12, 12, 30, ink if style == 1 else (ui.GOLD if open else ui.MUTED))
  ui.txt(b, a[0], 50 if each > 220 else 44, 10, each - (68 if each > 220 else 54), 28, 18 if each > 220 else 15, ink if open else ui.MUTED, false, 0)
  ui.txt(b, a[3], 14, 41, each - 32, 34, 13 if each > 220 else 12, ink if style == 1 else ui.MUTED, false, 0, each <= 220)
  ui.txt(b, a[1] if open else a[2], 14, 72, each - 36, 24, 15, ink if style == 1 else (ui.GOLD if open else Color("f0a48c")), false, 0)
 if sim.has("Currency"): ui.txt(d, "Treasury   %d gold" % gold, w - 460, h - 296, 400, 26, 16, ui.GOLD, false, 2)

static func _votes(sim, post):
 for b in sim.statecraft.benches(sim): if b.get("id", -1) == post.id: return "%d council %s" % [b.votes, "vote" if b.votes == 1 else "votes"]
 return "Votes in the world council"

static func _row(app, at, icon, head, note, color):
 var ui = app.ui
 if ResourceLoader.exists("res://art/icons/%s.svg" % icon): ui.icon(at[0], icon, 24, at[1] + 5, 30, color)
 else: app.emblem(at[0], icon, 24, at[1] + 5, 30)
 var long = 22 if head.length() > 52 else 0
 ui.txt(at[0], head, 66, at[1], 382, 22 + long, 15, ui.PALE, false, 0, long > 0)
 var more = 17 if ui.BODY.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x > 380 else 0
 ui.txt(at[0], note, 66, at[1] + 20 + long, 382, 20 + more, 13, ui.MUTED, false, 0, more > 0)
 at[1] += 45 + long + more
