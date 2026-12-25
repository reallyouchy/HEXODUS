extends RefCounted
## The audience with a city state or a clan: who they are on the left, what can be done with them along the foot.

## Each city meets visitors under its own sky, with its own welcome: [greeting, pleased, angry, zenith, middle, horizon, sun bearing, sun height, sun colour].
const VOICES = {
"Tyre": ["Purple is dear, stranger, and so is my time. Which are you buying?", "Load your ships. The dye will not wash out, and neither will this.", "Alexander needed seven months and a causeway. How is your patience?", "2478b8", "8ccce0", "faf0d4", -54, 40, "fff4d8"],
"Byblos": ["We gave the book its name. Shall we write something in it?", "It is written, sealed and copied twice.", "I will leave a blank page where your friendship was.", "3a6ab0", "a4c4d8", "ffe8c4", -62, 26, "ffe8c0"],
"Palmyra": ["Caravans bring silk, pepper and kings. You arrive without the silk.", "Then the wells are open to you, and the shade.", "A queen here once told Rome no. I keep her portrait.", "4a5aa0", "d89878", "ffc078", 62, 12, "ffc47c"],
"Argos": ["Speak standing. Our benches are bronze and our tempers short.", "Good. The young men were growing bored.", "Every boy here has a shield older than your city.", "2c62ac", "94bce0", "f4ecd8", 48, 44, "fff4e0"],
"Dodona": ["Hush. The oaks were in the middle of a sentence.", "The leaves agree. It is rarer than you think.", "The leaves have a word for you. I shall not repeat it.", "4c7478", "a8c4b0", "f0f0cc", -48, 32, "f0f4c8"],
"Bukhara": ["Have tea first. Only thieves talk business on an empty cup.", "Wrapped in silk, as all good promises are.", "The road goes around you as easily as through you.", "2f68b4", "9cc4dc", "ffe0a8", 56, 24, "ffe0a4"],
"Kish": ["After the flood, kingship came down here first. Mind the step.", "The barley has heard. It will be a fat year.", "We outlived the flood. You are not the flood.", "5a80a8", "d0c4a8", "ffdc9c", -66, 20, "ffdc9c"],
"Great Zimbabwe": ["No mortar holds these walls. Only stones that agree. Shall we?", "One more course on the wall, then, laid by two hands.", "Lean on the wall as hard as you like. Many have.", "3c78bc", "b0c8d4", "ffe4b4", 44, 38, "fff0cc"],
"Rapa Nui": ["You crossed all that water to see faces. Here is a living one.", "The old ones look a little less stern this evening.", "They have their backs to the sea. They were not expecting you.", "1c5cac", "64acdc", "e8f4f4", -40, 34, "fff8e4"],
"Nan Madol": ["The tide lets us in and out by its own law. You came at a good hour.", "Then the canals are open to your boats.", "The reef remembers every keel. It keeps most of them.", "1f6c9c", "78c4cc", "f0f4dc", 58, 48, "fffae4"],
"Ragusa": ["Liberty is not sold for all the gold in the world. Everything else has a price.", "Signed, stamped, insured. Welcome to the republic.", "We have paid larger men than you to go away.", "2f70bc", "94c4e4", "ffe8d0", -58, 28, "fff0d8"],
"Kathmandu": ["Sit, breathe. The air is thin and so should be our speeches.", "The prayer flags will carry it over the pass.", "Better to die than be a coward. It is a saying here. Test it if you wish.", "2050a0", "84b4e4", "f4f4f4", 40, 36, "fffaf0"],
"Hattusa": ["Hear the thousand gods. They are witnesses to all we sign.", "Struck in iron, then. Bronze is for lesser friends.", "The storm god keeps two bulls. I shall not tell you what we feed them.", "4c6484", "a4acb4", "e8dcc8", -52, 22, "f4e4c8"],
"Caral": ["No walls, no spears. You will find it unsettling at first.", "Then come and hear the flutes. There is room in the plaza.", "We have managed without war for a thousand years. Please do not be interesting.", "5c84a8", "ccc8b8", "f8e4bc", 52, 30, "ffecc4"],
"Cahokia": ["Climb up. From the top you may see everyone who eats our corn.", "The sun saw it. That is the only witness we need.", "There is a great deal of earth here. Some of it moves when we ask.", "3c74b0", "b4ccd4", "ffdca4", 66, 18, "ffd898"],
"Armagh": ["You find us at our vellum. The calf gave its skin, you may give an hour.", "I shall draw you in the margin. As a heron, I think.", "I have a curse of forty verses, and the ink is wet.", "50708c", "a4b8b8", "e4e8d4", -44, 24, "f0ecd0"],
"Beirut": ["Seven times rebuilt, my friend, and the coffee survived each one. Sit.", "It goes to press tonight. By morning the whole coast will know.", "We print what we like. You will not enjoy tomorrow.", "2a64b4", "e0a890", "ffc49c", -70, 14, "ffcca0"],
"Doha": ["My grandfather held his breath for pearls. I hold mine for offers.", "Done. The dhows sail at first light, singing.", "I have sat under the sea longer than you will sit in that chair.", "2f74bc", "b0d4dc", "ffecc8", 46, 52, "fffae8"],
"Durban": ["Shoes off, the sand is warm. Now, what has the tide brought in?", "Lekker. You will stay for the curry. That is not a question.", "The current here goes one way, and you are swimming the other.", "0f5cb4", "58b0e8", "ecf8f8", -46, 46, "fffcf0"],
"Havana": ["You are early. Nothing honest happens before the music starts.", "¡Eso! Then dance, and let the clerks find us in the morning.", "Our fort fires a gun at nine each night. Tonight we may aim it.", "3c5cb0", "e48c7c", "ffb870", 60, 10, "ffb478"],
"Kuala Lumpur": ["Two muddy rivers met here, and now everyone does. Eat something first.", "Wonderful. I will have it on the wall by lunch, in four languages.", "It will rain at four. I suggest you are gone by three.", "4c7c98", "a4c4c0", "f0ecc8", -56, 38, "f8f8d8"],
"La Paz": ["Slowly up the stairs. The mountain takes a tax on breath.", "Pachamama has had her drop, now you may have yours.", "You are already out of breath, and you have only spoken.", "1848a4", "6ca4e4", "f8f0ec", 42, 42, "fffaf4"]}

## Put the city's own sky and light on the shared stage. True when the stage has to be built again.
static func dress(stages, post):
 var v = VOICES.get(post.label, [])
 var look = {} if post.type != "Envoy" or v.is_empty() else {"sky": [v[3], v[4], v[5], "ffffff", Color(v[4]).darkened(0.25).to_html(false), 0.2 + absf(v[6]) * 0.005, 0.0, 1.2], "sun": [v[6], v[7], v[8], 1.65, 0.0 if v[7] > 20 else 0.024], "fog": [Color(v[5]).lerp(Color(v[4]), 0.4).to_html(false), 0.0055]}
 if stages.flavor == look: return false
 stages.flavor = look
 return true

static func says(post, which):
 var v = VOICES.get(post.label, [])
 return v[which] if v and post.type == "Envoy" else ""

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
 ui.txt(side, sim.label(id).to_upper(), 22, 12, 426, 46, 33, ui.PALE, true, 0)
 var rank = sim.Clans.standing(sim, me, post) if city else 0
 var tie = ["At war", Color("f0a48c")] if war else (["You are suzerain", ui.GOLD] if rank == 2 else (["Friend", ui.SEA] if rank == 1 else ["Neutral", ui.MUTED]))
 ui.txt(side, row[1], 24, 58, 250, 24, 16, ui.GOLD)
 ui.txt(side, tie[0], 250, 58, 198, 24, 16, tie[1], false, 2)
 ui.rule(side, 22, 88, 426)
 var y = 98
 var at = [side, y]
 if city:
  _row(app, at, "Gold", row[2], "All of it for the suzerain, half for a friend at 20 relations" if rank < 2 else "All of it comes to you", ui.GOLD)
  _row(app, at, "Legends", sim.Gifts.title(sim.Gifts.Data.STATES[row[0]]), "Suzerain only   ·   " + sim.Gifts.words("STATES", row[0]), ui.GOLD)
  _row(app, at, row[5], row[5], "Suzerain only   ·   " + row[7], ui.SEA)
  _row(app, at, "Diplomacy", _votes(sim, post), "A suzerain casts them", ui.GOLD)
 else:
  _row(app, at, "Pillage", row[2], "Raids by chance each turn on the settlements they reach", ui.GOLD)
  var truce = post.truce.get(sim.active, -1) - sim.turn
  _row(app, at, "Diplomacy", "Peace with you for %d turns" % truce if truce > 0 else ("Their raiders pass you by" if bond >= row[4] else "They may raid you"), "From %d relations their raiders leave you alone" % row[4], ui.GOLD)
  _row(app, at, "Home", "Can become a city state", "At 50 relations, under your protection", ui.GOLD)
 _row(app, at, "Fortify", "Defense %d   ·   %d of 100 health" % [roundi(sim.Clans.guard(me, post)), post.hp], "Fields " + sim.Clans.soldier(sim, me, post).to_lower(), ui.GOLD)
 y = at[1]
 ui.rule(side, 22, y + 4, 426)
 ui.txt(side, "Who they lean toward", 24, y + 10, 240, 22, 14, ui.GOLD)
 var goal = sim.Clans.bar(sim, me) if city else int(row[4])
 ui.txt(side, "%s at %d" % ["Suzerain" if city else "No raids", goal], 250, y + 10, 198, 22, 13, ui.MUTED, false, 2)
 y += 36
 var all = sim.players.filter(func(f): return f.id == sim.active or sim.towns(f.id))
 all.sort_custom(func(a, b): return a.opinion[id] > b.opinion[id])
 var show = all.slice(0, 4)
 if not show.any(func(f): return f.id == sim.active): show[-1] = me
 for f in show:
  var c = Color(sim.CIVS[f.civ][7]).lightened(0.15)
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
 var said = app.response if app.response else (asked.said if asked and asked.has("said") and asked.get("fresh", false) else says(post, 0))
 if said == "": said = app.Stages.line(post.type, "greet")
 ui.txt(d, "“" + said + "”", 60, h - 262, 1320, 40, 24, ui.TEXT, true, 0)
 var favor = sim.Clans.quest(post, sim.active)
 var tall = favor and favor.has("text")
 if tall:
  favor.erase("fresh")
  var card = ui.panel(d, 56, h - 216, 1328, 38, Color("4a3a14e0"), ui.GOLD, 4)
  ui.icon(card, "Legends", 12, 5, 27)
  ui.txt(card, "Favor   ·   " + favor.text, 50, 6, 780, 26, 17, ui.PALE)
  ui.txt(card, "+%d relations%s   ·   %d turns left" % [sim.Clans.love(sim, me, favor), "   ·   " + sim.Gifts.gift_words(sim.Clans.pay(me, favor)) if sim.Clans.pay(me, favor) else "", maxi(0, favor.until - sim.turn)], 850, 7, 462, 24, 15, ui.GOLD, false, 2)
 var icons = {"Offer gift": "Gold", "Exchange maps": "Atlas", "Hire mercenaries": "Military", "Become suzerain": "Government", "Pay tribute": "Gold", "Incite raid": "Pillage", "Settle the clan": "Home", "Declare war": "Combine", "Make peace": "Diplomacy"}
 var gold = me.stock.Gold
 var asks = []
 if war: asks.append(["Make peace", "12 gold", "" if not sim.has("Currency") or gold >= 12 else "Needs 12 gold", "The fighting ends and their gates open again"])
 else:
  asks.append(["Offer gift", "8 gold   ·   +15 relations", "Needs Currency" if not sim.has("Currency") else ("" if gold >= 8 else "Needs 8 gold"), "Every gift brings the suzerainty closer"])
  asks.append(["Exchange maps", "Free", "" if bond >= 10 else "Needs 10 relations", "See the lands they know"])
  for a in sim.Clans.choices(sim, me, post):
   var bits = a[1].split("   ·   ")
   asks.append([a[0], bits[0], a[2], bits[1] if bits.size() > 1 else ""])
  asks.append(["Declare war", "Ends the friendship", "", "Other cities will remember it"])
 var each = 1328.0 / maxi(4, asks.size())
 for i in asks.size():
  var a = asks[i]
  var open = a[2] == ""
  var style = 5 if a[0] == "Declare war" else (1 if a[0] == "Become suzerain" and open else 0)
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
 ui.txt(at[0], note, 66, at[1] + 20 + long, 382, 20, 13, ui.MUTED)
 at[1] += 45 + long
