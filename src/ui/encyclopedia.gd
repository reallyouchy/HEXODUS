extends RefCounted
## Everything in the game, one page each: main tabs, sections under them, a list on the left and the page on the right.
const Lore = preload("res://src/lore.gd")
const TABS = ["Guide", "Units", "Structures", "Land", "Resources", "Peoples", "Knowledge", "Faith and culture"]
const LIFE = {
"Deer": "Hunted, painted and eaten since the first caves were lit.", "Reindeer": "Whole peoples of the north still walk where the herds walk.", "Gazelle": "It outruns everything but surprise.", "Wild horses": "On the steppe someone, once, dared to climb on.", "Bison": "Thirty million once darkened the plains.", "Elephants": "They remember water holes for a lifetime, and mourn.", "Mammoths": "The last of them outlived the pyramids' builders, on an island in the Arctic.", "Wolves": "One of them came to the fire and stayed.", "Bears": "In many old tongues its real name was never spoken aloud.", "Lions": "Once the most widespread big animal on Earth after us.", "Tigers": "Striped fire in tall grass."}

static func years(app, k): return app.Legends.years(app.sim, k)

## Until when a structure can be begun, and what takes its place.
static func over(sim, k, facts):
 var till = sim.until(k)
 if till[0]: facts.append(["Can be begun until", till[0].left(1).to_upper() + till[0].substr(1)])
 if till[1]: facts.append(["Replaced by", sim.title(till[1])])

static func book(app):
 var sim = app.sim
 var out = []
 var G = sim.Gifts
 var add = func(tab, sub, k, facts, body, lore = "", art = []): out.append({"tab": tab, "sub": sub, "k": k, "facts": facts, "body": body, "lore": lore, "art": art})
 for e in app.GUIDE: add.call(0, "How to play", e[0], [], e[1])
 # Units
 var own = {}
 for row in sim.CIVS:
  own[row[4]] = "%s of %s" % [row[1], row[0]]
  own[row[5]] = own[row[4]]
 for k in sim.NATIONAL: own[k] = sim.NATIONAL[k]
 for row in sim.Clans.STATES: if not own.has(row[5]): own[row[5]] = "the suzerain of " + row[0]
 for k in sim.UNITS:
  var as_ = sim.Instead.stand_in(sim, k, sim.p)
  var u = sim.UNITS[as_]
  var holy = sim.Faiths.UNITS.has(k)
  var where = sim.Lines.of(sim, k) if sim.Lines.of(sim, k) else "Civilians"
  if k in sim.CIVIL: where = "Civilians"
  if own.has(k): where = "Unique units"
  if holy: where = "Religious"
  if k == "Great person": continue
  var facts = [["Technology", u[0]], ["Cost", "%d industry" % sim.item_cost(k)], ["Movement", str(u[4])]]
  if u[2] > 0: facts += [["Strength", str(u[2])], ["Range", str(u[3]) if u[3] > 1 else "Melee"]]
  if str(u[5]) != "" and sim.Works.RES.has(u[5]): facts.append(["Needs", u[5]])
  if own.has(k): facts.append(["Belongs to", own[k]])
  var body = sim.Faiths.UNITS[k][0] if holy else ("Soldiers hold the hexes around them. They cannot share a hex with other soldiers, but one civilian may travel with them. Two of a kind join into a larger unit, up to three times." if u[2] > 0 and k not in sim.CIVIL else "Hunters with spears and 150 health. They hunt animals and fight other units, but storm no settlement. They share a hex with a merchant, another civilian or soldiers. As long as one is left who can found a settlement, a people is not lost." if k == "Hunter-gatherer" else "A civilian. It may share a hex with one combat unit, and can be linked to it so that both move together. It never shares one with another civilian.")
  if G.Data.UNITS.has(k): body = "%s: %s.\n%s" % [G.title(G.Data.UNITS[k]), G.words("UNITS", k), body]
  if sim.Warfare.ARMS.has(k) and u[2] > 0: facts += [["Arm", sim.Warfare.arm(k)], ["Armor", "%d%%" % sim.Warfare.ARMS[as_][1]]]
  if as_ != k: facts.append(["Fights as", as_])
  if sim.successor(k)[1] != "" and k not in sim.CIVIL: facts.append(["Retrains as", sim.successor(k)[1]])
  if sim.Warfare.COUNSEL.has(k):
   var say = sim.Warfare.COUNSEL[k]
   body += "\nWhen to raise it: %s\nWhat beats it: %s\nBeside its neighbours: %s" % say
  add.call(1, where, k, facts, body, Lore.UNITS.get(k, ""), ["unit", k])
 for k in sim.PEOPLE:
  var e = sim.PEOPLE[k]
  add.call(1, "Great people", k, [["Calling", e[0]], ["Lived", years(app, k)], ["Earned by", "   ·   ".join(sim.Greats.codes(sim, k).map(func(c): return sim.Greats.words(c)))]], "%s. While they wait: %s. Once they have served: %s." % [sim.Greats.gives(sim, k), sim.Patrons.passive(sim, k), sim.Gifts.words("PEOPLE", k)], "", ["pic", app.Legends.portrait(k)])
 for k in G.Data.PROMOTIONS: add.call(1, "Promotions", k, [["For", ", ".join(G.Data.PROMOTIONS[k][0].map(func(x): return "everyone" if x == "any" else G.GROUPS.get(x, x)))]], G.say(G.Data.PROMOTIONS[k][1]) + ".")
 # Structures
 for i in sim.CITIES.size(): add.call(2, "Settlements", sim.CITIES[i], [["Stage", "%d of %d" % [i + 1, sim.CITIES.size()]]], "A settlement grows from one stage to the next as its people increase. Each stage works more land.", ["A ring of hides round a fire.", "Fields, a well and a few dozen roofs.", "Streets, trades and a market day.", "Walls, quarters, law and strangers.", "A million lives and never quite asleep.", "Ten million people under one name.", "Cities that have grown into each other until no one can say where one ends.", "A whole world paved, lit and lived in."][i])
 for k in sim.BUILD:
  var b = sim.BUILD[k]
  var wonder = k in sim.WONDERS
  var facts = [["Technology", b[0]], ["Cost", "%d industry" % sim.item_cost(k)]]
  if own.has(k): facts.append(["Belongs to", own[k]])
  if wonder and sim.Works.SITES.has(k): facts.append(["Stands on", sim.Works.demand(k)])
  over(sim, k, facts)
  add.call(2, "Wonders" if wonder else ("Unique buildings" if own.has(k) else "Buildings"), k, facts, sim.about(k) + ("\nOnly one can ever stand in the world. If it is razed, it is gone for good." if wonder else ""), Lore.BUILD.get(k, ""), ["mesh", k])
 for k in sim.Works.INFRA:
  if sim.BUILD.has(k): continue
  var e = sim.Works.INFRA[k]
  var facts = [["Technology", e.tech]]
  if e.has("kinds"): facts.append(["Ground", ", ".join(e.kinds)])
  if own.has(k): facts.append(["Belongs to", own[k]])
  over(sim, k, facts)
  if sim.keeps(k): facts.append(["Keeps a camp", sim.keep_words(k).capitalize()])
  add.call(2, "Infrastructure", k, facts, e.note + ".\nChoose the hex it stands on when you order it.", Lore.INFRA.get(k, ""), ["mesh", k])
 for k in sim.Faiths.SITES:
  var e = sim.Faiths.SITES[k]
  var by = sim.Faiths.MARKS.keys().filter(func(f): return sim.Faiths.MARKS[f][0] == e[3])
  add.call(2, "Houses of worship", k, [["Faith", ", ".join(by) if by else "Chosen by its founder"]], e[0] + " in every city that builds one", e[4] + ".", ["mesh", e[2]])
 for k in sim.Projects.ROWS:
  var e = sim.Projects.ROWS[k]
  var facts = [["Technology", e[0]], ["Cost", "%d industry" % sim.Projects.price(k)]]
  if e[4]: facts.append(["After", e[4]])
  if e[5]: facts.append(["Needs", "A launch pad"])
  if e[3]: facts.append(["Materials", ", ".join(e[3].keys().map(func(m): return "%d %s" % [e[3][m], m.to_lower()]))])
  add.call(2, "Projects", k, facts, e[2] + "." + ("
Each people can do this once." if k in sim.Projects.ONCE else "
A city can do this again and again."), "", ["mesh", k])
 # Land
 for k in ["Plains", "Hills", "Mountains", "Volcano", "River"]: add.call(3, "Terrain", k, [["Food", {"Plains": "As its biome", "Hills": "1 less than its biome", "Mountains": "None", "Volcano": "None", "River": "+2   ·   +1 on land beside a navigable river"}[k]]], {"Plains": "Easy to cross and to build on.", "Hills": "Slower to climb. Troops here defend better.", "Mountains": "Impassable to armies on foot. Mines and steep wonders can use the slopes.", "Volcano": "Impassable. It may erupt, burn what stands near.", "River": "Fresh water for farms and mills. Navigable rivers carry ships, and give fresh water and more food to every tile beside them."}[k], Lore.LAND[k], ["pic", land(k)])
 for k in Lore.LAND:
  if k in ["Plains", "Hills", "Mountains", "Volcano", "River"]: continue
  var wild = sim.Wildlife.KINDS.keys().filter(func(a): return k in sim.Wildlife.KINDS[a][7])
  var facts = [["Animals", ", ".join(wild)]] if wild else []
  if sim.Planet.FOOD.has(k): facts.push_front(["Food", str(sim.Planet.FOOD[k]) + ("   ·   +1 on desert beside it" if k == "Lake" else "   ·   +1 beside a lake" if k == "Desert" else "")])
  add.call(3, "Biomes", k, facts, "Part of the living map. Its food, industry and gold show on each hex.", Lore.LAND[k], ["pic", land(k), sim.Planet.PALETTE.get(k, "3c5a5e")])
 for j in sim.Planet.NATURALS.size():
  var e = sim.Planet.NATURALS[j]
  add.call(3, "Natural wonders", e[1], [["Size", "%d hex%s" % [e[0], "" if e[0] == 1 else "es"]], ["Found in", sim.Planet.HABITAT[j]], ["Yield", "+%d food, +%d industry" % [e[4], e[5]]], ["Influence", "+%d%%" % (e[6] * 10)]], G.plus("", "NATURALS", e[1]) + ".\nEvery settlement that holds part of it gains its yield and influence. Residents can work its tiles for food. Nothing can be built on it" + (", and nobody can cross it." if j in sim.Planet.CLOSED_NATURALS else "."), Lore.NATURALS.get(e[1], ""), ["pic", land(e[1])])
 for k in G.Data.SKY: add.call(3, "Natural wonders", k, [["Seen", "Once a year"], ["Lasts", "%d turns" % sim.OMEN]], "%s: %s.\nEvery people that has a city stands under it." % [G.title(G.Data.SKY[k]), G.words("SKY", k)], "The moon crosses the sun and noon goes dark, with a ring of fire where the day was." if k == "Solar eclipse" else "The shadow of the world crosses the full moon and turns it the color of copper.")
 for k in sim.Wildlife.KINDS:
  var e = sim.Wildlife.KINDS[k]
  if e[7].is_empty():
   add.call(5, "Barbarians", k, [["Strength", str(e[0])], ["Health", str(e[1])]], "Camps appear in open country that no people can see, grow from huts to a stronghold and send out bands. Bands rob, burn farms, take gold and may break their word. A town they storm is razed, though a people's last town is only sacked.", "", ["pic", "../production/rebel"])
   continue
  add.call(3, "Wild animals", k, [["Strength", str(e[0])], ["Health", str(e[1])], ["Food", str(e[2])], ["Lives in", ", ".join(e[7])]], "Flees from people." if e[5] == "flee" else ("Dangerous when it is near." + (" A beast of the ice age: it dies out as the stone ages end." if k in sim.Wildlife.ICE_AGE else "")), LIFE.get(k, ""), ["mesh", "~" + k])
 var all_ = sim.hazards.catalog()
 for k in all_:
  var e = all_[k]
  add.call(3, "Disasters", k, [["Strikes", e.note], ["Softened by", e.guard]], "Harm: %s.\nGift: %s." % [e.harm, e.gift])
 # Resources
 for k in sim.Works.RES:
  if k in sim.Works.WILD: continue
  var e = sim.Works.RES[k]
  var got = []
  for j in 5: if e[j + 1]: got.append("+%d %s" % [e[j + 1], ["food", "industry", "gold", "science", "culture"][j]])
  var sort = {"Plant": "Plants", "Material": "Materials"}.get(e[0], "Materials")
  if e[0] == "Animal": sort = "Luxuries from animals" if e[7] else ("Sea food" if e[6] == "Fishing boats" else "Herds and food animals")
  elif e[0] == "Plant": sort = "Cash crops" if e[7] else "Food crops"
  elif e[7]: sort = "Gems and luxuries"
  if k == "Horses": sort = "Materials"
  var facts = [["Kind", "Luxury   ·   never spent, gladdens cities and enriches trade" if e[7] else ("Food" if e[0] != "Material" and k != "Horses" else "Quantity resource   ·   kept in each city's stores")], ["Worked by", e[6]]]
  if got: facts.append(["Yield", ", ".join(got)])
  var used = sim.UNITS.keys().filter(func(u): return str(sim.UNITS[u][5]) == k)
  if used: facts.append(["Needed for", ", ".join(used.slice(0, 7))])
  add.call(4, sort, k, facts, "It adds to the hex it lies on once the hex is improved.", Lore.RES.get(k, ""), ["mesh", k])
 # Peoples
 for row in sim.CIVS: add.call(5, "Civilizations", "%s   ·   %s" % [row[0], row[1]], [["Capital", row[2]], ["Unique unit", row[4]], ["Unique building", row[5]]], sim.Civics.STYLES[sim.CIVS.find(row)] + ".\n" + row[3] + ".", sim.Civics.TITLES[sim.CIVS.find(row)] + ".", ["pic", "res://art/faces/%s.webp" % row[6].to_lower()])
 for row in sim.Clans.STATES: add.call(5, "City states", row[0], [["Archetype", sim.Heraldry.Archetypes.named(row[0])], ["Character", row[1]], ["Suzerain gains", sim.Clans.words(row)], ["Friends gain", "Nothing until suzerain" if sim.Clans.friendly(row) == "Suzerain only" else ("Half of it, but no gold" if row[3].has("gold") else "Half of it")], ["Suzerain may " + ("train" if row[6] == "unit" else "build"), row[5]]], row[7] + ".\n" + G.words("STATES", row[0]) + ".\nIts favor: " + G.Data.FAVORS[row[0]][2] + ".\nThe suzerain also speaks for its votes in the world council.", "", ["pic", "res://art/faces/state_%s.webp" % row[0].to_snake_case()])
 for row in sim.Clans.CLANS: add.call(5, "Clans", row[0], [["Character", row[1]], ["Fights with", row[5]]], row[2] + ".", "", ["unit", row[5]])
 for k in sim.Governors.POOL: add.call(5, "Governors", k, [["Title", sim.Governors.POOL[k][0]]], sim.Governors.POOL[k][1] + ".\n" + G.title(G.Data.GOVERNORS[k]) + ": " + G.words("GOVERNORS", k) + ".\nAssign governors under Government. They settle in for a few turns, then their promotions help that city.")
 for k in sim.Governors.LINES: add.call(5, "Promotions", k, sim.Governors.LINES[k][1].map(func(e): return [e[0], e[1]]), "One line of promotions. Each step needs the one before it.")
 # Knowledge
 for k in sim.lore.order:
  var n = sim.lore.nodes[k]
  add.call(6, sim.AGES[n.age], k, [["Needs", ", ".join(n.get("needs", [])) if n.get("needs", []) else "Nothing"]] + ([["Discovery", sim.Sparks.words(sim, k)]] if sim.Sparks.ROWS.has(k) else []), G.plus(n.opens, "TECHS", k), n.get("text", ""))
 for k in sim.GOVS: add.call(6, "Governments", k, [["Technology", sim.GOVS[k][0]], ["Policies", str(sim.GOVS[k][1])]], G.plus(sim.GOVS[k][2], "GOVS", k))
 for k in sim.POLICIES: add.call(6, "Policies", k, [["Technology", sim.POLICIES[k][0]]], G.plus(sim.POLICIES[k][1], "POLICIES", k))
 for k in sim.statecraft.RESOLUTIONS: add.call(6, "Resolutions", k, [["Voted by", sim.statecraft.TIERS[sim.statecraft.RESOLUTIONS[k].tier][0]], ["Takes effect", sim.statecraft.timing(k)]], G.plus(sim.statecraft.RESOLUTIONS[k].tip, "RESOLUTIONS", k))
 for k in sim.ties.PROPOSALS: add.call(6, "Resolutions", k, [["Voted by", "Interstellar council"]], sim.ties.PROPOSALS[k].tip)
 for k in sim.statecraft.MISSIONS: if k != "Go there": add.call(6, "Agent missions", k, [["Takes", "%d turns" % sim.statecraft.MISSIONS[k].turns], ["Success", "%d%%" % (sim.statecraft.MISSIONS[k].odds * 100)]], sim.statecraft.MISSIONS[k].tip)
 # Faith and culture
 for k in sim.Faiths.MARKS:
  var site = sim.Faiths.SITES.keys().filter(func(s): return sim.Faiths.SITES[s][3] == sim.Faiths.MARKS[k][0])
  add.call(7, "Religions", k, [["House of worship", ", ".join(site)]] if site else [], "A great prophet founds it. It spreads by preachers, trade and great temples.", "", ["mesh", sim.Faiths.SITES[site[0]][2]] if site else [])
 for k in sim.Faiths.BELIEFS: add.call(7, "Beliefs", k, [["Tier", str(sim.Faiths.BELIEFS[k][2])]], G.plus(sim.Faiths.BELIEFS[k][0], "BELIEFS", k))
 for k in sim.Treasures.ITEMS: add.call(7, "Great works", k, [["Kind", sim.Treasures.ITEMS[k][0]], ["Maker", sim.Treasures.ITEMS[k][1]], ["Date", sim.Treasures.dated(k)], ["Gives", sim.Treasures.gives(k)]], "Its gift goes to the city that keeps it.", sim.Treasures.ITEMS[k][2] + ".", ["pic", sim.Treasures.shown(k)])
 for k in sim.Treasures.RELICS: add.call(7, "Relics", k, [["Earned by", "   ·   ".join(sim.Treasures.RELICS[k].map(func(c): return sim.Greats.words(c)))], ["Gives", sim.Treasures.gives(k)]], "Its gift goes to the city that keeps it.", "", ["pic", sim.Treasures.shown(k)])
 return out

static func land(k): return "res://art/atlas/%s.webp" % k.to_snake_case().validate_filename().replace("'", "").replace(" ", "_")

## Open at one entry, from anywhere in the game.
static func seek(app, k):
 if app.book.is_empty(): app.book = book(app)
 for e in app.book: if e.k == k:
  app.guide_tab = e.tab
  app.guide_sub = e.sub
  app.guide_pick = k
  app.guide_query = ""
  return true
 return false

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var d = app.frame("Encyclopedia", 1240, 730)
 if app.book.is_empty(): app.book = book(app)
 var all = app.book
 var x = 34
 for j in TABS.size():
  var w = 42 + TABS[j].length() * 9
  ui.btn(d, TABS[j], x, 82, w, 36, func():
   app.guide_tab = j
   app.guide_sub = ""
   app.guide_pick = ""
   app.guide_query = ""
   app.rebuild(), 3 if app.guide_tab == j and not app.guide_query else 0, "", 16)
  x += w + 6
 var field = LineEdit.new()
 field.text = app.guide_query
 field.placeholder_text = "Search everything"
 field.add_theme_font_size_override("font_size", 16)
 ui.put(d, field, x + 4, 82, 1206 - x - 4, 36, true)
 field.text_submitted.connect(func(t):
  app.guide_query = t.strip_edges()
  app.guide_pick = ""
  app.rebuild())
 var list = []
 var q = app.guide_query.to_lower()
 if q:
  list = all.filter(func(e): return q in e.k.to_lower())
  list += all.filter(func(e): return q not in e.k.to_lower() and (q in e.body.to_lower() or e.facts.any(func(f): return q in str(f[1]).to_lower())))
  list = list.slice(0, 120)
  ui.txt(d, "%d found for “%s”" % [list.size(), app.guide_query], 38, 130, 800, 30, 16, ui.MUTED)
 else:
  var subs = []
  for e in all: if e.tab == app.guide_tab and e.sub not in subs: subs.append(e.sub)
  if app.guide_sub not in subs: app.guide_sub = subs[0]
  var total = 0
  for s in subs: total += 30 + int(s.length() * 7.6) + 6
  var row = ui.strip(d, 34, 126, 1172, 44, maxi(total, 1160))
  var at = 0
  for s in subs:
   var w = 30 + int(s.length() * 7.6)
   ui.btn(row, s, at, 0, w, 32, func():
    app.guide_sub = s
    app.guide_pick = ""
    app.rebuild(), 3 if s == app.guide_sub else 2, "", 14)
   at += w + 6
  list = all.filter(func(e): return e.tab == app.guide_tab and e.sub == app.guide_sub)
 var pick = null
 for e in list: if e.k == app.guide_pick: pick = e
 if pick == null and list: pick = list[0]
 var body = ui.scroll(d, 34, 176, 318, 532, maxi(520, list.size() * 38))
 for j in list.size():
  var e = list[j]
  var b = ui.btn(body, "", 0, j * 38, 296, 34, func():
   app.guide_pick = e.k
   app.rebuild(), 3 if e == pick else 2)
  var icon = e.tab in [1, 2] and e.sub not in ["Great people", "Settlements"]
  if icon and app.Emblems.ICONS.has(sim.title(e.k)): app.emblem(b, e.k, 8, 6, 22)
  ui.txt(b, e.k, 38 if icon else 12, 4, 250, 26, 15 if e.k.length() < 29 else 13, ui.PALE)
  if e == pick: body.get_parent().set_deferred("scroll_vertical", maxi(0, j * 38 - 220))
 if pick == null:
  ui.txt(d, "Nothing matches.", 370, 300, 836, 30, 17, ui.MUTED, false, 1)
  return
 page(app, d, pick)

static func page(app, d, e):
 var ui = app.ui
 var p = ui.panel(d, 366, 176, 840, 532, Color(ui.INK, 0.6), ui.LINE, 3, true)
 var seen = picture(app, p, e)
 var wide = 400 if seen else 792
 ui.txt(p, e.k, 24, 16, wide, 40, 27 if e.k.length() < 26 else 20, ui.GOLD, true)
 ui.txt(p, "%s   ·   %s" % [TABS[e.tab], e.sub], 24, 56, wide, 24, 14, ui.SEA)
 ui.rule(p, 24, 88, wide)
 var box = ui.scroll(p, 24, 100, wide + 10, 416, 10)
 var y = 0
 for f in e.facts:
  ui.txt(box, f[0], 0, y, 122, 24, 15, ui.MUTED, false, 0, true)
  var tall = 22 * lines(str(f[1]), (wide - 146) / 7.6)
  ui.txt(box, str(f[1]), 128, y, wide - 140, tall + 4, 15, ui.PALE, false, 0, true)
  y += maxi(tall, 22 * lines(str(f[0]), 15)) + 6
 if e.facts: y += 10
 var tall = 24 * lines(e.body, (wide - 14) / 7.9)
 ui.txt(box, e.body, 0, y, wide - 12, tall + 8, 16, ui.TEXT, false, 0, true)
 y += tall + 18
 if e.lore:
  ui.txt(box, "History" if e.tab != 0 else "", 0, y, wide - 12, 26, 17, ui.GOLD, true)
  tall = 24 * lines(e.lore, (wide - 14) / 7.9)
  ui.txt(box, e.lore, 0, y + 30, wide - 12, tall + 8, 16, ui.TEXT, false, 0, true)
  y += tall + 46
 box.custom_minimum_size.y = y

static func lines(text, across):
 var n = 0
 for part in text.split("\n"): n += maxi(1, ceili(part.length() / across))
 return n

## A painting where there is one, otherwise the model itself, slowly turning.
static func picture(app, p, e):
 if e.art.is_empty(): return false
 var ui = app.ui
 var back = ui.panel(p, 440, 18, 382, 382, Color("16343a"), ui.LINE, 3)
 if e.art[0] == "pic":
  if ResourceLoader.exists(e.art[1]):
   var pic = ui.put(back, TextureRect.new(), 3, 3, 376, 376)
   pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
   pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
   pic.texture = load(e.art[1])
   var A = app.Arms.Archetypes
   if e.sub == "City states": ui.badge(back, A.icon(e.k), A.hue(A.named(e.k)), app.Arms.BLACK, 12, 12, 64)
   return true
  if e.art.size() > 2:
   ui.panel(back, 3, 3, 376, 376, Color(e.art[2]), Color(e.art[2]), 2)
   return true
  back.queue_free()
  return false
 var troops = app.g.troops
 var scape = app.g.scape
 var key = e.art[1]
 var mesh = null
 var person = false
 if e.art[0] == "unit":
  if troops.ENGINES.has(key): mesh = troops.meshes.get(troops.ENGINES[key][0])
  elif troops.meshes.has(key): mesh = troops.meshes[key]
  elif troops.RIDERS.has(key): mesh = troops.meshes.get(troops.RIDERS[key])
  elif troops.CAST.has(key): mesh = troops.meshes.get(troops.CAST[key][0][0])
  elif troops.LOOKS.has(key): mesh = troops.meshes.get(troops.LOOKS[key])
  person = mesh != null and not troops.ENGINES.has(key)
 else: mesh = scape.meshes.get(scape.model_for(key))
 if mesh == null:
  var sign = "res://art/signature/%s.webp" % key.to_snake_case()
  if app.Emblems.ICONS.has(app.sim.title(key)):
   app.emblem(back, key, 111, 111, 160)
   return true
  back.queue_free()
  return false
 var hold = ui.put(back, SubViewportContainer.new(), 3, 3, 376, 376)
 hold.stretch = true
 var vp = SubViewport.new()
 vp.own_world_3d = true
 vp.msaa_3d = Viewport.MSAA_4X
 vp.size = Vector2i(376, 376)
 hold.add_child(vp)
 for l in [[Vector3(-0.75, -0.75, 0), "fff0d8", 1.3], [Vector3(-0.2, 1.0, 0), "a8c4f0", 0.35], [Vector3(-0.5, 2.7, 0), "ffe2b0", 0.6]]:
  var sun = DirectionalLight3D.new()
  vp.add_child(sun)
  sun.rotation = l[0]
  sun.light_color = Color(l[1])
  sun.light_energy = l[2]
 var world = WorldEnvironment.new()
 world.environment = Environment.new()
 world.environment.background_mode = Environment.BG_COLOR
 world.environment.background_color = Color("2a4b50")
 world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 world.environment.ambient_light_color = Color("c8d2e4")
 world.environment.ambient_light_energy = 0.5
 vp.add_child(world)
 var figure = MeshInstance3D.new()
 figure.mesh = mesh
 figure.material_override = scape.lone_mat
 var box = mesh.get_aabb()
 # Spear points may leave the frame; the soldier fills it.
 if person: box.size.y = minf(box.size.y, 0.075 - box.position.y)
 var spin = Node3D.new()
 vp.add_child(spin)
 spin.add_child(figure)
 var mid = box.get_center()
 figure.position = Vector3(-mid.x, -mid.y, -mid.z)
 var cam = Camera3D.new()
 vp.add_child(cam)
 cam.fov = 24
 cam.near = 0.003
 var round = Vector2(box.size.x, box.size.z).length() * 0.5
 var far = maxf(box.size.y * 0.5 + round * 0.25, round) / tan(deg_to_rad(12.0)) * 1.08 + round * 0.4
 var dir = (Vector3(0, 0.2, 1) if person else Vector3(0, 0.5, 1)).normalized()
 cam.look_at_from_position(dir * far, Vector3.ZERO)
 spin.rotation.y = -0.5
 spin.create_tween().set_loops().tween_property(spin, "rotation:y", TAU, 16.0).as_relative()
 return true
