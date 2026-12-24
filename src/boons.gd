extends RefCounted
## What each wonder does that nothing else in the world does, over and above its yield in rules.gd.
##  text   the words the player reads
##  city   lasting sums in its own city, by the keys governors use, plus food, prod, sci, gold and cult, each also in percent ("sci%")
##  all    the same in every city of its owner
##  per    [what is counted, yield key, amount, most] in its own city
##  rule   lasting sums for the whole people
##  once   gifts on the day it is finished
##  every  [turns, gifts] for as long as it stands
const DATA = {
"Pyramids": {"text": "Farms, mines and roads cost 30% less everywhere, and a great engineer joins you", "rule": {"infra%": 30}, "once": [["great", "Engineer"]]},
"Great Wall": {"text": "Every city holds 25 more armor, and troops defending your land are 4 stronger", "all": {"armor": 25}, "rule": {"home": 4}},
"Colosseum": {"text": "+6 happiness here and +3 in every city, and war weariness fades twice as fast", "city": {"happy": 3}, "all": {"happy": 3}, "rule": {"rest": 1}},
"Hanging Gardens": {"text": "+15% food here and +8 health. Three residents arrive when it opens", "city": {"food%": 15, "health": 8}, "once": [["people", 3]]},
"Great Library": {"text": "Two slots for writing. The scrolls of the world arrive: one great writing, and the discovery you are working on is completed", "once": [["work", "Writing"], ["idea", 1]]},
"Colossus": {"text": "Two more trade routes, and +3 gold for every route you run", "rule": {"routes": 1}, "per": [["routes", "gold", 3, 24]]},
"Great Lighthouse": {"text": "Ships move 2 tiles farther and see 2 tiles farther", "rule": {"sea": 2, "searchlight": 2}},
"Machu Picchu": {"text": "+2 food and +1 industry for each hill and mountain in its city's land", "per": [["heights", "food", 2, 16], ["heights", "prod", 1, 8]]},
"Hagia Sophia": {"text": "Two slots for relics. Your faith gains its next belief, or 25 renown if it is complete", "once": [["belief", 25]]},
"Forbidden City": {"text": "One more policy slot, and 20 legitimacy", "rule": {"policy": 1}, "once": [["legit", 20]]},
"Stonehenge": {"text": "The sky is measured: Astronomy and the discovery you are working on each gain half their work, and a great prophet answers", "once": [["half", "Astronomy"], ["half", ""], ["great", "Prophet"]]},
"Petra": {"text": "+2 food and +2 gold for each desert tile in its city's land", "per": [["desert", "food", 2, 16], ["desert", "gold", 2, 16]]},
"Parthenon": {"text": "One slot for any great work. +2 influence for each great work kept here, and a great artist joins you", "per": [["works", "cult", 2, 12]], "once": [["great", "Artist"]]},
"Angkor Wat": {"text": "+20 health here and +6 in every city. The faithful multiply: +2 religious pressure", "city": {"health": 14, "faith": 2}, "all": {"health": 6}},
"Taj Mahal": {"text": "One slot for any great work. +12 tourism, +8 happiness, and every people thinks better of you", "city": {"tour": 12, "happy": 8}, "once": [["love", 15]]},
"Statue of Liberty": {"text": "Newcomers arrive: one resident in every city now and one here every 8 turns", "once": [["everyone", 1]], "every": [8, [["people", 1]]]},
"Chichen Itza": {"text": "The calendar turns: every 12 turns a festival gives every city 10 loyalty and you 6 renown", "every": [12, [["loyal", 10], ["honor", 6]]]},
"Potala Palace": {"text": "One slot for a relic. One more policy slot, and a great statesman joins you", "rule": {"policy": 1}, "once": [["great", "Statesman"]]},
"Neuschwanstein": {"text": "+3 tourism for each wonder and great work in this city, and a lost painting comes to hang here", "per": [["treasures", "tour", 3, 36]], "once": [["work", "Painting"]]},
"Hoover Dam": {"text": "120 MW of power, +15% industry here, and floods and droughts never reach its city", "city": {"prod%": 15}, "rule": {"calm": 1}},
"Eiffel Tower": {"text": "+5 tourism in every city, and 40 renown from the great exhibition", "all": {"tour": 5}, "once": [["honor", 40]]},
"Apollo Program": {"text": "Space projects take 25% less work, and an astronaut joins you", "rule": {"space%": 25}, "once": [["great", "Astronaut"]]},
"Göbekli Tepe": {"text": "The first gathering: two residents settle here, and the past gives up one artifact", "once": [["people", 2], ["work", "Artifact"]]},
"Oracle of Delphi": {"text": "The oracle speaks every 10 turns: the discovery you are working on gains a third of its work", "every": [10, [["third", ""]]]},
"Temple of Solomon": {"text": "One slot for a relic. The Dead Sea Scrolls are kept here, or another relic if they are taken", "once": [["relic", "Dead Sea Scrolls"]]},
"Church of the Holy Sepulchre": {"text": "One slot for a relic. The Crown of Thorns comes home, and pilgrims bring +3 gold for each relic you hold", "once": [["relic", "Crown of Thorns"]], "per": [["relics", "gold", 3, 18]]},
"Great Mosque of Djenné": {"text": "The market of the Sahel: one more trade route, 120 gold, and +2 gold for each people you trade with", "rule": {"routes": 1}, "once": [["gold", 120]], "per": [["partners", "gold", 2, 12]]},
"Great Mosque of Samarra": {"text": "The call carries far: +3 religious pressure here and +1 in every city", "city": {"faith": 2}, "all": {"faith": 1}},
"Mahabodhi Temple": {"text": "One slot for a relic. The Tooth of the Buddha comes to rest here, and every city is 4 happier", "once": [["relic", "Tooth of the Buddha"]], "all": {"happy": 4}},
"Varanasi ghats": {"text": "The river washes clean: +20 health, half the pollution and 10 less crime here", "city": {"health": 20, "clean": 50, "crime": 10}},
"Ise Grand Shrine": {"text": "Rebuilt every 20 turns: each rebuilding gives 25 renown and 5 legitimacy", "every": [20, [["honor", 25], ["legit", 5]]]},
"Harmandir Sahib": {"text": "The kitchen feeds everyone: no city of yours goes hungry of 2 food, and all are 3 happier", "all": {"food": 2, "happy": 3}},
"Fire Temple of Yazd": {"text": "The flame never dies: troops from every city start with 6 XP, and those trained here with 14", "city": {"xp": 8}, "all": {"xp": 6}},
"Temple of Heaven": {"text": "A prayer for good harvests: +10% food in every city, and drought never comes", "all": {"food%": 10}, "rule": {"rain": 1}},
"Borobudur": {"text": "Five kilometres of carved stories: +1 scholarship and +1 influence for every 3 residents here", "per": [["thirds", "sci", 1, 12], ["thirds", "cult", 1, 12]]},
"Shwedagon Pagoda": {"text": "One slot for a relic. Every pilgrim adds a leaf of gold: 15 gold a turn for each belief you hold", "per": [["beliefs", "gold", 15, 45]]},
"Karnak": {"text": "Each age adds a court: +2 influence and +1 industry here for every age you have reached", "per": [["age", "cult", 2, 30], ["age", "prod", 1, 15]]},
"Newgrange": {"text": "Midwinter light: a great prophet and a relic of the sun, the Trundholm sun chariot", "once": [["great", "Prophet"], ["relic", "Trundholm sun chariot"]]},
"Lalibela": {"text": "Carved in secret: its city has 80 more armor, mends 15 faster, and cannot be stirred to revolt", "city": {"armor": 80, "mend": 15, "loyal": 6}},
"Teotihuacan": {"text": "The city where gods were made: +25% industry here while you are at peace, and +2 power for all troops at war", "city": {"peace_prod%": 25}, "rule": {"war": 2}},
"Uppsala temple": {"text": "The ninth-year feast: every 9 turns a warband joins you, and troops from here start with 8 XP", "city": {"xp": 8}, "every": [9, [["troop", 1]]]},
"Mount Athos": {"text": "One slot for writing. Twenty libraries on one mountain: a great writing, and +3 scholarship for each belief you hold", "once": [["work", "Writing"]], "per": [["beliefs", "sci", 3, 9]]},
"Ellora Caves": {"text": "Three faiths side by side: +4 scholarship and +4 influence for each faith followed in this city", "per": [["faiths", "sci", 4, 16], ["faiths", "cult", 4, 16]]},
"Taputapuātea": {"text": "The canoes set out: every coast within sight of a coastal city is charted, ships move 1 farther, and a great explorer joins you", "rule": {"sea": 1}, "once": [["chart", 7], ["great", "Explorer"]]},
"Christ the Redeemer": {"text": "Open arms: +5 loyalty and +5 happiness in every city, and twice the spread of your faith", "all": {"loyal": 5, "happy": 5, "faith": 2}},
"Angkor Thom": {"text": "The faces watch every road: 25 less crime here and 10 less everywhere, and one more agent", "city": {"crime": 15}, "all": {"crime": 10}, "rule": {"agents": 1}},
"Burj Khalifa": {"text": "+25% gold here, +6 tourism, and buildings cost 15% less in every city", "city": {"gold%": 25, "tour": 6}, "all": {"build%": 15}},
"Pantheon": {"text": "One slot each for a relic and an artwork. Every god has a niche: +3 influence for each belief you hold and +10 legitimacy", "per": [["beliefs", "cult", 3, 9]], "once": [["legit", 10]]},
"Abu Simbel": {"text": "Four giants at the border: +5 power for your troops at home, and 25 renown", "rule": {"home": 5}, "once": [["honor", 25]]},
"Terracotta Army": {"text": "One slot for an artifact. A buried army marches: one free troop for every city, up to five, and the Terracotta army artifact", "once": [["troop", 5], ["artifact", "Terracotta army"]]},
"Prambanan": {"text": "Raised in one night: 200 industry at once toward whatever this city builds next, and wonders cost 10% less", "once": [["work_done", 200]], "rule": {"wonder%": 10}},
"Bagan": {"text": "A plain of ten thousand temples: Temples and houses of worship each give +4 gold and +2 influence in every city", "rule": {"temples": 1}},
"Tikal": {"text": "Towers above the canopy: +2 scholarship and +1 food for each jungle or forest tile in its city's land", "per": [["woods", "sci", 2, 16], ["woods", "food", 1, 8]]},
"Sagrada Família": {"text": "Never finished: it gains 1 influence and 1 tourism every 3 turns, for as long as it stands", "per": [["years", "cult", 1, 30], ["years", "tour", 1, 30]]},
"Mont-Saint-Michel": {"text": "The tide guards it: its city has 100 more armor and 20 more guard strength, and one relic and one writing can be kept", "city": {"armor": 100, "guard": 20}},
"Notre-Dame": {"text": "One slot each for music and a relic. The Shroud of Turin is shown here, or another relic, and a great artist joins you", "once": [["relic", "Shroud of Turin"], ["great", "Artist"]]},
"Saint Basil's Cathedral": {"text": "A victory in brick: +3 power for all troops, and 6 renown and 20 gold every 10 turns", "rule": {"pow": 3}, "every": [10, [["honor", 6], ["gold", 20]]]},
"Meenakshi Temple": {"text": "The divine wedding: every 15 turns two residents join this city and every city gains 8 loyalty", "every": [15, [["people", 2], ["loyal", 8]]]},
"Las Vegas Strip": {"text": "The house wins: every 5 turns it pays 40 to 240 gold. +20 tourism, but 8 more crime here", "city": {"tour": 20, "crime": -8}, "every": [5, [["jackpot", 1]]]},
"Sydney Opera House": {"text": "Three slots for music. A great piece of music premieres now and another every 25 turns", "once": [["work", "Music"]], "every": [25, [["work", "Music"]]]},
"Temple of Artemis": {"text": "Lady of the animals: +2 food and +1 influence for each herd or wild game in its city's land, and +12 health", "city": {"health": 12}, "per": [["beasts", "food", 2, 16], ["beasts", "cult", 1, 8]]},
"Statue of Zeus": {"text": "The thunderer favors you: all your present troops rise a level, and troops cost 15% less in every city", "once": [["drill", 1]], "all": {"army%": 15}},
"Mausoleum at Halicarnassus": {"text": "One slot for any great work. The dead are remembered: +4 influence for each great person who has served you", "per": [["people", "cult", 4, 40]]},
"Alhambra": {"text": "One slot for writing. +15% scholarship and +15% influence here, and 40 more armor", "city": {"sci%": 15, "cult%": 15, "armor": 40}},
"Sigiriya": {"text": "The lion on the rock: its city has 50 more armor and 10 more guard strength, and a great artist comes to paint its gallery", "city": {"armor": 50, "guard": 10}, "once": [["great", "Artist"]]},
"Himeji Castle": {"text": "The white heron: a great general joins you, its city has 60 more armor and 15 more guard strength, and land troops move 1 farther from home soil", "rule": {"march": 1}, "city": {"armor": 60, "guard": 15}, "once": [["great", "General"]]},
"Leaning Tower of Pisa": {"text": "Two weights fall together: a great scientist joins you, and +10% scholarship in every city", "all": {"sci%": 10}, "once": [["great", "Scientist"]]}}

const YIELD = {"food": 0, "prod": 1, "sci": 2, "gold": 3, "cult": 4}
static var kept = {}
static var stamp = []

## [the bonus, its city] for every wonder a people holds. A captured wonder serves its new masters.
static func held(sim, id):
 var now = [sim.get_instance_id(), sim.turn, sim.wonders.size(), sim.cities.size(), sim.active]
 if now != stamp:
  stamp = now
  kept.clear()
 if not kept.has(id):
  var out = []
  for c in sim.cities:
   if c.owner == id: for k in c.built: if DATA.has(k): out.append([DATA[k], c, k])
  kept[id] = out
 return kept[id]
static func forget(): stamp = []

static func text(k): return DATA[k].text if DATA.has(k) else ""

static func sum(sim, c, key):
 var n = 0
 for row in held(sim, c.owner):
  n += row[0].get("all", {}).get(key, 0)
  if row[1] == c:
   n += row[0].get("city", {}).get(key, 0)
   for p in row[0].get("per", []): if p[1] == key and not YIELD.has(key): n += mini(p[3], count(sim, c, p[0], row[2]) * p[2])
 return n

static func rule(sim, f, key):
 var n = 0
 for row in held(sim, f.id): n += row[0].get("rule", {}).get(key, 0)
 return n

## Food, industry, scholarship, gold and influence with the wonders counted in.
static func yields(sim, c, v):
 var rows = held(sim, c.owner)
 if rows.is_empty(): return v
 var out = v.duplicate()
 var rate = [0, 0, 0, 0, 0]
 for row in rows:
  for where in ["all", "city"]:
   if where == "city" and row[1] != c: continue
   var gifts = row[0].get(where, {})
   for key in YIELD:
    out[YIELD[key]] += gifts.get(key, 0)
    rate[YIELD[key]] += gifts.get(key + "%", 0)
   if gifts.has("peace_prod%") and not sim.players[c.owner].war: rate[1] += gifts["peace_prod%"]
  if row[1] == c: for p in row[0].get("per", []): if YIELD.has(p[1]): out[YIELD[p[1]]] += mini(p[3], count(sim, c, p[0], row[2]) * p[2])
  if row[0].get("rule", {}).has("temples"):
   var n = int("Temple" in c.built) + int("Sacred site" in c.built)
   out[3] += 4 * n
   out[4] += 2 * n
 for i in 5: out[i] += int(maxi(0, out[i]) * rate[i] / 100.0)
 return out

static func count(sim, c, what, k = ""):
 var f = sim.players[c.owner]
 var land = func(ok): return sim.territory(c).filter(func(i): return ok.call(sim.world.tiles[i])).size()
 match what:
  "routes": return f.get("lanes", []).size()
  "partners": return f.get("routes", []).size()
  "heights": return land.call(func(t): return t.kind in ["Hills", "Mountains", "Volcano"])
  "desert": return land.call(func(t): return not t.water and t.bio == "Desert")
  "woods": return land.call(func(t): return not t.water and t.bio in ["Jungle", "Forest", "Taiga"])
  "beasts": return land.call(func(t): return t.res in sim.Planet.ANIMALS or t.res in ["Cattle", "Sheep", "Horses", "Furs", "Meat"])
  "works": return c.works.size()
  "treasures": return c.works.size() + c.built.filter(func(b): return b in sim.WONDERS).size()
  "relics":
   var n = 0
   for o in sim.towns(f.id): n += o.works.filter(func(w): return sim.Treasures.kind(w) == "Relic").size()
   return n
  "beliefs": return f.get("belief", []).size()
  "faiths": return c.faith.keys().filter(func(i): return c.faith[i] > 0).size()
  "thirds": return int(c.pop / 3.0)
  "age": return f.age
  "people": return f.get("served", 0) + f.get("people", []).size()
  "years": return int((sim.turn - c.get("raised", {}).get(k, sim.turn)) / 3.0)
 return 0

## ---------------------------------------------------------------- gifts
static func finish(sim, c, k):
 forget()
 if not DATA.has(k): return
 if not c.has("raised"): c.raised = {}
 c.raised[k] = sim.turn
 var got = []
 for gift in DATA[k].get("once", []):
  var line = give(sim, sim.players[c.owner], c, gift, k)
  if line: got.append(line)
 if got: sim.log_event(c.owner, "%s   ·   %s" % [k, ", ".join(got)], c.at)

static func turn(sim, f):
 for row in held(sim, f.id):
  if not row[0].has("every"): continue
  var c = row[1]
  if not c.has("raised"): c.raised = {}
  if not c.raised.has(row[2]): c.raised[row[2]] = sim.turn
  var age = sim.turn - c.raised[row[2]]
  if age <= 0 or age % row[0].every[0]: continue
  var got = []
  for gift in row[0].every[1]:
   var line = give(sim, f, c, gift, row[2])
   if line: got.append(line)
  if got: sim.log_event(f.id, "%s   ·   %s" % [row[2], ", ".join(got)], c.at)

## Hands over one gift and says what it was. Whatever is already taken in the world is replaced by something of its kind.
static func give(sim, f, c, gift, k):
 var n = gift[1]
 var T = sim.Treasures
 match gift[0]:
  "relic", "artifact":
   var w = n
   if sim.legends.has(w):
    var left = (T.RELICS.keys() if gift[0] == "relic" else T.RUINS + T.STONE_AGE).filter(func(x): return not sim.legends.has(x))
    if left.is_empty():
     sim.honor(f, 15)
     return "+15 renown"
    w = left[absi(hash([k, sim.turn])) % left.size()]
   return hang(sim, f, c, w, k)
  "work":
   var left = T.RUINS + T.STONE_AGE + T.FOSSILS if n == "Artifact" else T.ITEMS.keys().filter(func(x): return T.kind(x) == n)
   left = left.filter(func(x): return not sim.legends.has(x))
   if left.is_empty():
    sim.honor(f, 15)
    return "+15 renown"
   # The oldest that nobody has made yet, so that a bronze age temple does not receive a modern canvas.
   return hang(sim, f, c, left[0] if n != "Artifact" else left[absi(hash([k, sim.turn])) % left.size()], k)
  "great":
   var left = sim.PEOPLE.keys().filter(func(x): return sim.PEOPLE[x][0] == n and not sim.legends.has(x))
   # The first whose time has come, or the earliest of all.
   var ripe = left.filter(func(x): return sim.Greats.age(x) <= f.age)
   var who = (ripe if ripe else left).front() if left else null
   if who == null:
    sim.honor(f, 20)
    return "+20 renown"
   sim.Greats.claim(sim, f, who)
   return ""
  "gold":
   if not sim.has("Currency", f):
    sim.gain(f, "Stone", 6)
    return "6 stone"
   f.stock.Gold += n
   return "+%d gold" % n
  "jackpot":
   var win = 40 + 20 * (absi(hash([sim.world.world_seed, sim.turn, c.at])) % 11)
   f.stock.Gold += win
   return "the tables pay %d gold" % win
  "people":
   c.pop += n
   return "%d new resident%s in %s" % [n, "" if n == 1 else "s", c.name]
  "everyone":
   for o in sim.towns(f.id): o.pop += n
   return "newcomers arrive in every city"
  "idea":
   for i in n:
    var aim = f.target if f.get("target", "") and f.target not in f.tech else sim.lore.suggest(sim, f)
    if aim:
     f.progress[aim] = 6.0
     return "%s is worked out" % aim
  "half", "third":
   var aim = n if n else f.get("target", "")
   if not aim or aim in f.tech or not sim.lore.nodes.has(aim): return ""
   f.progress[aim] = minf(6.0, f.progress.get(aim, 0.0) + (3.0 if gift[0] == "half" else 2.0))
   return "%s comes closer" % aim
  "belief":
   var pick = sim.Faiths.pick_belief(sim, f) if f.get("faith", "") and not sim.Faiths.complete(f) else ""
   if pick and sim.Faiths.reform(sim, f, pick) == "": return ""
   sim.honor(f, n)
   return "+%d renown" % n
  "honor":
   sim.honor(f, n)
   return "+%d renown" % n
  "legit":
   f.legit = minf(100.0, f.get("legit", 60.0) + n)
   return "+%d legitimacy" % n
  "loyal":
   for o in sim.towns(f.id): o.loyalty = minf(100.0, o.get("loyalty", 100.0) + n)
   return "+%d loyalty everywhere" % n
  "love":
   for o in sim.players: if o.id != f.id and f.opinion.size() > o.id: f.opinion[o.id] += n
   return "every people thinks better of you"
  "chart":
   for o in sim.towns(f.id): if sim.shore(o) >= 0: sim.see(f, o.at, n)
   return "the coasts are charted"
  "troop":
   var best = ""
   for u in sim.UNITS:
    var row = sim.UNITS[u]
    if row[2] <= 0 or row[7] != "Land" or not sim.has(row[0], f) or sim.obsolete(u) or sim.Faiths.UNITS.has(u) or sim.CIVS.any(func(x): return x[4] == u) or sim.Clans.teacher(u) >= 0: continue
    if best == "" or row[2] > sim.UNITS[best][2]: best = u
   if best == "": return ""
   var m = mini(n, sim.towns(f.id).size())
   for o in sim.towns(f.id).slice(0, m): sim.spawn(f.id, best, sim.Siege.berth(sim, f.id, best, o.at))
   return "%d × %s" % [m, best]
  "drill":
   for u in sim.troops(f.id): if sim.Warfare.fights(sim, u): u.xp = maxi(u.xp, sim.Warfare.next_level(u))
   return "your troops rise a level"
  "work_done":
   c.boost = c.get("boost", 0) + n
   return "%d industry waits for the next work" % n
 return ""

static func hang(sim, f, c, w, k):
 f.works.append(w)
 sim.legends[w] = f.id
 if not sim.Treasures.place(sim, f, c, w): sim.Treasures.house_all(sim, f)
 sim.unveiled.append([f.id, w])
 return w
