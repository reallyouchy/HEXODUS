extends RefCounted
## Great works, relics and artifacts. Artists make great works, faith earns relics, and archeologists and
## paleontologists dig artifacts out of the ground. Each one fills a slot in a city's buildings.

const Collection = preload("res://src/collection.gd")
const ITEMS = Collection.ITEMS
const RELICS = Collection.RELICS
const SONGS = Collection.SONGS
const RUINS = Collection.RUINS
const FOSSILS = Collection.FOSSILS
const OLD = Collection.OLD
const DIGGERS = ["Archeologist", "Paleontologist"]
const ANY = ["Painting", "Writing", "Music", "Artifact", "Relic"]
## Slots by building, listed by what each accepts.
const SLOTS = {
"Museum": [["Painting", "Artifact"], ["Painting", "Artifact"], ["Painting", "Artifact", "Relic"]], "Sacred site": [["Relic"]], "Temple": [["Relic"]],
"Library": [["Writing"]], "University": [["Writing", "Artifact"]], "Theater": [["Music"]], "Amphitheater": [["Writing", "Music"]], "Broadcast tower": [["Music"]], "Palace": [ANY],
"Great Library": [["Writing"], ["Writing"]], "Hagia Sophia": [["Relic"], ["Relic"]], "Parthenon": [ANY], "Taj Mahal": [ANY], "Potala Palace": [["Relic"]], "Forbidden City": [["Painting", "Artifact"]],
"Hermitage": [["Painting", "Artifact"], ["Painting", "Artifact"]], "Salon": [["Painting", "Music"]], "Playhouse": [["Writing", "Music"]], "Odeon": [["Music"]], "Mortuary temple": [["Artifact", "Relic"]], "Royal library": [["Writing"]], "House of Wisdom": [["Writing"]]}

static func kind(name): return ITEMS[name][0] if ITEMS.has(name) else ("Painting" if name.begins_with("Art of") else "Artifact")
static func maker(name): return ITEMS[name][1] if ITEMS.has(name) else name.trim_prefix("Art of ")
static func about(name): return ITEMS[name][2] if ITEMS.has(name) else "Kept from an earlier age"
static func dated(name): return ITEMS[name][3] if ITEMS.has(name) else ""
static func size(name): return ITEMS[name][4] if ITEMS.has(name) else ""
static func words(name): return ITEMS[name][5] if ITEMS.has(name) else ""
static func slug(name):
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
  for c in sim.towns(f.id):
   if place(sim, f, c, w): break

## Relics this people has won.
static func finished(f):
 if not f.has("relics"): f.relics = []
 return f.relics

static func pilgrimage(sim, f, local, buildings):
 if not f.faith: return
 for k in RELICS:
  if sim.legends.has(k): continue
  if sim.Greats.advance(sim, f, "relic_deeds", k, RELICS[k], local, buildings):
   finished(f).append(k)
   acquire(sim, f, k, "Relic earned")

static func acquire(sim, f, w, news):
 f.works.append(w)
 sim.legends[w] = f.id
 for c in sim.towns(f.id):
  if place(sim, f, c, w): break
 sim.log_event(f.id, "%s   ·   %s" % [news, w])
 sim.unveiled.append([f.id, w])

## Places where the past lies close to the surface. They show once a people knows what to look for.
static func site(sim, id):
 var t: Dictionary = sim.world.tiles[id]
 if t.water or t.kind == "Mountains" or t.kind == "Volcano" or t.has("dug") or t.has("natural_id"): return ""
 var h = absi(hash([sim.world.world_seed, id, "dig"])) % 100
 if h < 2 and t.bio not in ["Ice"]: return "Archeologist"
 if h > 95 and (t.kind == "Hills" or t.bio in ["Desert", "Savannah", "Tundra"]): return "Paleontologist"
 return ""

static func sites(sim, f, who = ""):
 var out = []
 var open = DIGGERS.filter(func(k): return sim.has(sim.UNITS[k][0], f) and (who == "" or who == k))
 if open.is_empty(): return out
 for id in f.seen: if site(sim, id) in open: out.append(id)
 return out

static func excavate(sim, u):
 if u.mp <= 0: return "No movement left"
 if site(sim, u.at) != u.kind: return "No %s here. Marked sites show on the map" % ("ruins" if u.kind == "Archeologist" else "fossil beds")
 var f = sim.players[u.owner]
 var t = sim.world.tiles[u.at]
 if t.owner >= 0 and t.owner in f.war: return "Not on enemy ground"
 t.dug = true
 u.mp = 0
 var pool = (RUINS if u.kind == "Archeologist" else FOSSILS).filter(func(k): return not sim.legends.has(k))
 if pool: acquire(sim, f, pool[(u.at + sim.turn) % pool.size()], "Artifact found")
 else:
  sim.honor(f, 4)
  sim.log_event(f.id, "The dig filled in our picture of the past   ·   +4 renown")
 u.finds = u.get("finds", 0) + 1
 if u.finds >= 3:
  sim.units.erase(u)
  sim.log_event(f.id, "The %s retires after a third great find" % u.kind.to_lower())
 return ""
