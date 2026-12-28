extends RefCounted
const Gifts = preload("res://src/gifts.gd")
## Great works, relics and artifacts. Artists make great works, faith earns relics, and archeologists and
## paleontologists dig artifacts out of the ground. Each one fills a slot in a city's buildings.

const Collection = preload("res://src/collection.gd")
const ITEMS = Collection.ITEMS
const RELICS = Collection.RELICS
const LATER = Collection.LATER
const SONGS = Collection.SONGS
const RUINS = Collection.RUINS
const ERA = Collection.ERA
const FOSSILS = Collection.FOSSILS
const STONE_AGE = Collection.STONE_AGE
const OLD = Collection.OLD
## What each one gives the city that keeps it. Shares of influence count in steps of 10%.
const GIFT_WORDS = {"food": "+%d food", "prod": "+%d industry", "sci": "+%d science", "gold": "+%d gold", "cult": "+%d0%% influence", "tour": "+%d tourism", "faith": "+%d religious pressure", "happy": "+%d happiness", "health": "+%d health"}
static func bonus(name):
 if finds.has(name): return finds[name].gives
 if Gifts.Data.WORKS.has(name): return {}
 var pool = {"Writing": [{"sci": 3}, {"cult": 2, "sci": 1}, {"happy": 5}], "Painting": [{"tour": 4}, {"cult": 2, "tour": 1}, {"gold": 2, "tour": 2}], "Music": [{"happy": 6}, {"cult": 2, "happy": 2}],
  "Relic": [{"faith": 2, "cult": 1}, {"faith": 1, "happy": 4}, {"faith": 1, "gold": 3}], "Artifact": [{"sci": 3}, {"gold": 3, "tour": 1}, {"sci": 2, "tour": 2}]}[kind(name)]
 return pool[absi(hash(name)) % pool.size()]
static func gives(name): return Gifts.words("WORKS", name) if Gifts.Data.WORKS.has(name) else " and ".join(bonus(name).keys().map(func(k): return GIFT_WORDS[k] % bonus(name)[k]))
static func sum(_sim, c, key):
 var n = 0
 for w in c.works: n += bonus(w).get(key, 0)
 return n

const DIGGERS = ["Archeologist", "Paleontologist"]
const ANY = ["Painting", "Writing", "Music", "Artifact", "Relic"]
## Slots by building, listed by what each accepts.
const SLOTS = {
"World academy": [["Writing", "Artifact"]], "Gallery of worlds": [["Painting", "Artifact"], ["Painting", "Artifact"], ["Painting", "Artifact", "Relic"]], "Orbital sanctum": [["Relic"]], "Orbital habitat": [ANY], "Moon ring": [ANY, ANY], "Planet ring": [ANY, ANY], "Ringworld": [ANY, ANY, ANY],
"Star cathedral": [["Relic"], ["Music", "Relic"]], "Stellar university": [["Writing", "Artifact"], ["Writing", "Artifact"]], "Star theater": [["Music"], ["Music"], ["Writing", "Music"]], "Void temple": [ANY, ANY], "Galactic memory": [ANY, ANY, ANY, ANY, ANY],
"Museum": [["Painting", "Artifact"], ["Painting", "Artifact"], ["Painting", "Artifact", "Relic"]], "Sacred site": [["Relic"]], "Temple": [["Relic"]],
"Library": [["Writing"]], "University": [["Writing", "Artifact"]], "Theater": [["Music"]], "Amphitheater": [["Writing", "Music"]], "Broadcast tower": [["Music"]], "Palace": [ANY],
"Temple of Solomon": [["Relic"]], "Church of the Holy Sepulchre": [["Relic"]], "Mahabodhi Temple": [["Relic"]], "Shwedagon Pagoda": [["Relic"]], "Mount Athos": [["Writing"]], "Pantheon": [["Relic"], ["Painting", "Artifact"]], "Terracotta Army": [["Artifact"]], "Mont-Saint-Michel": [["Relic"], ["Writing"]], "Notre-Dame": [["Music"], ["Relic"]], "Sydney Opera House": [["Music"], ["Music"], ["Music"]], "Mausoleum at Halicarnassus": [ANY], "Alhambra": [["Writing"]], "Neuschwanstein": [["Painting"]], "Göbekli Tepe": [["Artifact"]], "Newgrange": [["Relic"]],
"Great Library": [["Writing"], ["Writing"]], "Hagia Sophia": [["Relic"], ["Relic"]], "Parthenon": [ANY], "Taj Mahal": [ANY], "Potala Palace": [["Relic"]], "Forbidden City": [["Painting", "Artifact"]],
"Hermitage": [["Painting", "Artifact"], ["Painting", "Artifact"]], "Salon": [["Painting", "Music"]], "Playhouse": [["Writing", "Music"]], "Odeon": [["Music"]], "Mortuary temple": [["Artifact", "Relic"]], "Royal library": [["Writing"]], "House of Wisdom": [["Writing"]]}

## Every city, and every place in space with halls to keep a work in.
static func homes(sim, f): return sim.towns(f.id) + sim.Heavens.halls(sim, f)

## What this campaign's own digs have turned up: {name: {from, about, date, gives, model, age}}. Saved with the game.
static var finds = {}
static func fossil(name): return name in FOSSILS or finds.has(name) and finds[name].has("fossil")
static func kind(name): return ITEMS[name][0] if ITEMS.has(name) else ("Painting" if name.begins_with("Art of") else "Artifact")
static func maker(name): return ITEMS[name][1] if ITEMS.has(name) else finds[name].from if finds.has(name) else name.trim_prefix("Art of ")
static func about(name): return ITEMS[name][2] if ITEMS.has(name) else finds[name].about if finds.has(name) else "Kept from an earlier age"
static func dated(name): return ITEMS[name][3] if ITEMS.has(name) else finds[name].date if finds.has(name) else ""
static func size(name): return ITEMS[name][4] if ITEMS.has(name) else ""
static func words(name): return ITEMS[name][5] if ITEMS.has(name) else ""
static func slug(name):
 if finds.has(name): return finds[name].model
 var out = ""
 for ch in name.to_lower().replace("ā", "a").replace("ṣ", "s").replace("ü", "u").replace("é", "e"):
  if ch == " " or ch == "-": out += "_"
  elif ch >= "a" and ch <= "z" or ch >= "0" and ch <= "9": out += ch
 return out
static func picture(name): return "res://art/works/%s.webp" % slug(name)
## The picture to show, or a plain stand-in while one is missing.
static func shown(name): return picture(name) if ResourceLoader.exists(picture(name)) else "res://art/works/mask_of_pakal.webp"
static func works_of(person): return ITEMS.keys().filter(func(k): return ITEMS[k][1] == person)

## Campaigns from before 0.32 kept invented pieces. Each becomes a real one.
static func migrate(list):
 for i in list.size(): if OLD.has(list[i]): list[i] = OLD[list[i]]
static func by(person):
 for k in ITEMS: if ITEMS[k][1] == person: return k
 return "Art of " + person

## Every slot in a city: [{building, takes, item}], filled in the order the works came in.
static func slots(c):
 var out = []
 for b in c.built: for row in SLOTS.get(b, []): out.append({"building": b, "takes": row, "item": ""})
 # Works that fit fewest slots choose first.
 var rows = c.works.duplicate()
 rows.sort_custom(func(a, b): return room(out, a) < room(out, b))
 for w in rows:
  var best = null
  for s in out:
   if s.item == "" and kind(w) in s.takes and (best == null or s.takes.size() < best.takes.size()): best = s
  if best: best.item = w
 return out

static func room(rows, w): return rows.filter(func(s): return kind(w) in s.takes).size()
static func fits(c, w): return slots(c).any(func(s): return s.item == "" and kind(w) in s.takes)

static func place(sim, f, c, w):
 if w not in f.works or c.owner != f.id or not fits(c, w): return false
 f.works.erase(w)
 c.works.append(w)
 return true

static func take_down(f, c, w):
 if w not in c.works: return
 c.works.erase(w)
 f.works.append(w)

static func house_all(sim, f):
 for w in f.works.duplicate():
  for c in homes(sim, f):
   if place(sim, f, c, w): break

## Relics this people has won.
static func finished(f):
 if not f.has("relics"): f.relics = []
 return f.relics

static func pilgrimage(sim, f):
 if not f.faith: return
 if f.id >= sim.humans: sim.Greats.choose_for(sim, f, "relic_deeds")
 var k = sim.Greats.follow(sim, f, "relic_deeds")
 if not k: return
 acquire(sim, f, k, "Relic earned")

static func acquire(sim, f, w, news):
 if RELICS.has(w) and w not in finished(f): f.relics.append(w)
 f.works.append(w)
 sim.legends[w] = f.id
 for c in homes(sim, f):
  if place(sim, f, c, w): break
 sim.log_event(f.id, "%s   ·   %s" % [news, w])
 sim.unveiled.append([f.id, w])
 Gifts.event(sim, f, "work")

## What the ancients raised on purpose can be dug around while it still stands: mounds, tombs, standing stones and old wonders.
static func ancient(what): return what in ["Standing stone", "Stone alignment", "Stone circle", "Earth mound", "Earth tomb", "Platform mound", "Moai"] or load("res://src/rules.gd").WONDERS.has(what)
static func ground(): return load("res://src/strata.gd")

## Bones lie under any country at all, and nothing on the map gives them away.
static func bones(sim, id):
 var t: Dictionary = sim.world.tiles[id]
 var open = t.kind == "Hills" or t.bio in ["Desert", "Savannah", "Tundra"]
 return absi(hash([sim.world.world_seed, id, "bones"])) % 100 < (24 if open else 12)

## Why this scholar cannot dig here, or "".
static func dig_check(sim, u):
 var t: Dictionary = sim.world.tiles[u.at]
 if u.kind == "Archeologist": return ground().check(sim, sim.players[u.owner], u.at)
 if t.water or t.kind == "Volcano" or t.has("urban") or sim.city_at(u.at): return "Fossils need open ground"
 return "This ground has been searched" if t.has("searched") else ""

static func sites(sim, f, who = ""):
 var out = []
 if who == "Paleontologist" or not sim.has("Archeology", f): return out
 for id in f.seen: if (sim.world.tiles[id].has("strata") or sim.world.tiles[id].has("stood")) and ground().check(sim, f, id) == "": out.append(id)
 return out

## Every scholar can make three finds.
static func digs(_kind): return 3
static func excavate(sim, u):
 if u.mp <= 0: return "No movement left"
 var why = dig_check(sim, u)
 if why: return why
 var f = sim.players[u.owner]
 var t = sim.world.tiles[u.at]
 if t.owner >= 0 and t.owner in f.war: return "Not on enemy ground"
 u.mp = 0
 if u.kind == "Archeologist": ground().dig(sim, f, u.at)
 else:
  t.searched = true
  if t.has("fossil") and sim.legends.get(t.fossil, -2) < 0: acquire(sim, f, t.fossil, "Fossil found")
  elif not bones(sim, u.at):
   sim.log_event(f.id, "Only rock and roots here   ·   the search goes on")
   return ""
  var left = [] if t.has("fossil") else FOSSILS.filter(func(k): return not sim.legends.has(k))
  if t.has("fossil"): t.erase("fossil")
  elif left: acquire(sim, f, left[(u.at + sim.turn) % left.size()], "Fossil found")
  else:
   sim.honor(f, 4)
   sim.log_event(f.id, "The dig filled in our picture of the past   ·   +4 culture")
 u.finds = u.get("finds", 0) + 1
 if u.finds >= digs(u.kind):
  sim.units.erase(u)
  sim.log_event(f.id, "The %s retires with a great name" % u.kind.to_lower())
 return ""
