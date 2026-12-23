extends RefCounted
## Great works, relics and artifacts. Artists make great works, faith earns relics, and archeologists and
## paleontologists dig artifacts out of the ground. Each one fills a slot in a city's buildings.

## name: [kind, maker or origin, one line about it]
const ITEMS = {
"Ode to Aphrodite": ["Writing", "Sappho", "A song of longing, set down on papyrus"],
"The Histories": ["Writing", "Herodotus", "The first inquiry into why peoples go to war"],
"The Tale of Genji": ["Writing", "Murasaki Shikibu", "Court life and impermanence in fifty-four chapters"],
"Hamlet": ["Writing", "William Shakespeare", "A prince, a ghost and a question"],
"The Great Wave": ["Painting", "Katsushika Hokusai", "Three boats, one mountain and the sea"],
"The Starry Night": ["Painting", "Vincent van Gogh", "The village sleeps while the sky turns"],
"The Two Selves": ["Painting", "Frida Kahlo", "Two figures who share one heart"],
"O Vis Aeternitatis": ["Music", "Hildegard of Bingen", "A chant for the power of eternity"],
"Prelude in C": ["Music", "Johann Sebastian Bach", "Broken chords, one after another, like light through glass"],
"Ode to Joy": ["Music", "Ludwig van Beethoven", "All people become brothers"],
"Maple Leaf Rag": ["Music", "Scott Joplin", "Ragtime steps out into the world"],
"Stone mask": ["Artifact", "Ruins", "A face carved before there were cities"],
"Painted amphora": ["Artifact", "Ruins", "Runners circle a wine jar without end"],
"Bronze cauldron": ["Artifact", "Ruins", "Beast masks watch from its sides"],
"Clay tablet": ["Artifact", "Ruins", "A complaint about poor copper"],
"Gold burial mask": ["Artifact", "Ruins", "A ruler's face, kept for the next world"],
"Jade figurine": ["Artifact", "Ruins", "Small enough to hold in a closed hand"],
"Tyrant skull": ["Artifact", "Fossil beds", "Sixty teeth and an empty stare"],
"Three-horned skull": ["Artifact", "Fossil beds", "Its frill still bears the scars of a fight"],
"Giant ammonite": ["Artifact", "Fossil beds", "A spiral from a vanished sea"],
"Mammoth tusk": ["Artifact", "Fossil beds", "Curved like a new moon"],
"Trilobite": ["Artifact", "Fossil beds", "One of the first creatures with eyes"],
"Dinosaur nest": ["Artifact", "Fossil beds", "Eggs that waited ninety million years"],
"Votive sun": ["Relic", "The first shrine", "Beaten gold that catches the dawn"],
"Founder's reliquary": ["Relic", "The faithful cities", "A house of silver for a single thread"],
"Prayer wheel": ["Relic", "The temple towns", "Each turn sends the words out again"],
"Pilgrim's staff": ["Relic", "The holy roads", "Worn smooth by ten thousand miles"],
"Holy chalice": ["Relic", "The great dome", "Raised once a year before the crowd"],
"Scroll of the covenant": ["Relic", "The scholars of the faith", "Its words are read but never touched"]}
## The path of a faith, one task after another. Only the current task counts, and the first people to finish a
## task keeps its relic. Whoever finishes it later still moves on to the next.
const RELICS = {
"Votive sun": ["Five believers in a city with a sacred site", "devout:5"],
"Founder's reliquary": ["Three cities that share your faith", "faithful:3"],
"Prayer wheel": ["Four temples and sacred sites", "temples:4"],
"Scroll of the covenant": ["Discover Theology", "tech:Theology"],
"Pilgrim's staff": ["Your faith leads in two foreign cities", "converts:2"],
"Holy chalice": ["Build Hagia Sophia", "build:Hagia Sophia"]}
const SONGS = {"O Vis Aeternitatis": "work_vis", "Prelude in C": "work_prelude", "Ode to Joy": "work_joy", "Maple Leaf Rag": "work_rag"}
const DIGGERS = ["Archeologist", "Paleontologist"]
const RUINS = ["Stone mask", "Painted amphora", "Bronze cauldron", "Clay tablet", "Gold burial mask", "Jade figurine"]
const FOSSILS = ["Tyrant skull", "Three-horned skull", "Giant ammonite", "Mammoth tusk", "Trilobite", "Dinosaur nest"]
const ANY = ["Painting", "Writing", "Music", "Artifact", "Relic"]
## Slots by building, listed by what each accepts.
const SLOTS = {
"Museum": [["Painting", "Artifact"], ["Painting", "Artifact"], ["Painting", "Artifact", "Relic"]], "Sacred site": [["Relic"]], "Temple": [["Relic"]],
"Library": [["Writing"]], "University": [["Writing", "Artifact"]], "Theater": [["Music"]], "Amphitheater": [["Writing", "Music"]], "Broadcast tower": [["Music"]], "Monument": [["Artifact"]],
"Great Library": [["Writing"], ["Writing"]], "Hagia Sophia": [["Relic"], ["Relic"]], "Parthenon": [ANY], "Taj Mahal": [ANY], "Potala Palace": [["Relic"]], "Forbidden City": [["Painting", "Artifact"]],
"Hermitage": [["Painting", "Artifact"], ["Painting", "Artifact"]], "Salon": [["Painting", "Music"]], "Playhouse": [["Writing", "Music"]], "Odeon": [["Music"]], "Mortuary temple": [["Artifact", "Relic"]], "Royal library": [["Writing"]], "House of Wisdom": [["Writing"]]}

static func kind(name): return ITEMS[name][0] if ITEMS.has(name) else ("Painting" if name.begins_with("Art of") else "Artifact")
static func maker(name): return ITEMS[name][1] if ITEMS.has(name) else name.trim_prefix("Art of ")
static func about(name): return ITEMS[name][2] if ITEMS.has(name) else "Kept from an earlier age"
static func picture(name): return "res://art/works/%s.png" % name.to_lower().replace(" ", "_").replace("'", "")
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

## The relic whose task a people is working on, or "" before it has a faith and after the last one.
static func quest(f): return RELICS.keys()[f.get("pilgrimage", 0)] if f.faith and f.get("pilgrimage", 0) < RELICS.size() else ""

## At most one task a turn.
static func pilgrimage(sim, f, local, buildings):
 var k = quest(f)
 if k == "" or not (sim.legends.get(k, -1) == f.id or sim.earned(RELICS[k][1], local, buildings)): return
 f.pilgrimage = f.get("pilgrimage", 0) + 1
 if not sim.legends.has(k): acquire(sim, f, k, "Relic earned")
 elif sim.legends[k] != f.id: sim.log_event(f.id, "The faithful finished a task   ·   %s holds the %s" % [sim.label(sim.legends[k]), k])

static func acquire(sim, f, w, news):
 f.works.append(w)
 sim.legends[w] = f.id
 for c in sim.towns(f.id):
  if place(sim, f, c, w): break
 sim.log_event(f.id, "%s   ·   %s" % [news, w])
 sim.unveiled.append([f.id, w])

## Places where the past lies close to the surface. They show once a people knows what to look for.
static func site(sim, id):
 var t = sim.world.tiles[id]
 if t.water or t.has("dug") or t.kind in ["Mountains", "Volcano"] or t.has("natural_id"): return ""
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
