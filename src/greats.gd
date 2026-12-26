extends RefCounted
## Great people. Each belongs to an age and can be earned only in the era that age is part of (ERAS in rules.gd). Each asks
## for three deeds, finished in any order while that era lasts. Once all three are
## done the people may claim them, or pass them on for gold and leave them to the rest of the world.

## name: [the age they belong to, second deed, third deed]. The first deed is written in rules.gd.
const PATH = {
"Themistocles": [5, "coast:1", "tech:Masonry"], "Hannibal": [5, "army:5", "met:2"], "Khalid ibn al-Walid": [6, "tech:Horseriding", "army:6"], "al-Jazari": [7, "tech:Geometry", "build:Workshop"],
"Marco Polo": [8, "met:4", "gold:200"], "Yi Sun-sin": [9, "coast:2", "tech:Gunpowder"], "James Watt": [10, "build:Workshop", "build:University"], "Horatio Nelson": [10, "win:6", "coast:3"],
"Sacagawea": [10, "seen:45", "peace:1"], "Roald Amundsen": [11, "seen:70", "coast:2"], "Nelson Mandela": [11, "peace:1", "influence:220"], "Neil Armstrong": [11, "tech:Rocketry", "build:Laboratory"], "Mae Jemison": [11, "project:Spacewalk", "build:Hospital"],
"Imhotep": [3, "build:Workshop", "acts:build:4"], "Enheduanna": [3, "acts:worship:1", "influence:12"], "Hatshepsut": [4, "gold:40", "people:10"], "Abraham": [4, "tech:Animal Husbandry", "acts:gather:12"],
"Zoroaster": [4, "tech:Hierarchy", "influence:15"], "Pythia": [5, "tech:Calendar", "influence:20"], "Sappho": [5, "tech:Literature", "tech:Music"],
"Laozi": [5, "tech:Writing", "peace:1"], "Mahavira": [5, "build:Garden", "peace:1"], "Buddha": [5, "tech:Philosophy", "health:60"], "Sun Tzu": [5, "army:4", "tech:Writing"],
"Herodotus": [5, "met:3", "acts:battle:2"], "Homer": [5, "acts:voyage:3", "win:1"], "Archimedes": [5, "coast:1", "build:Library"], "Zhang Qian": [5, "seen:12", "tech:Horseriding"],
"Jesus": [5, "towns:4", "build:Temple"], "Nagarjuna": [5, "tech:Philosophy", "build:Library"], "Mani": [6, "met:3", "tech:Paper"], "Hypatia": [6, "tech:Geometry", "tech:Philosophy"],
"Muhammad": [6, "tech:Trade", "towns:4"], "Li Bai": [6, "tech:Literature", "influence:60"], "Adi Shankara": [6, "build:Temple", "towns:5"], "Murasaki Shikibu": [7, "tech:Writing", "build:Palace"],
"Ibn Sina": [7, "tech:Medicine", "build:Library"], "Zhang Zeduan": [7, "tech:Paper", "people:40"], "Hildegard of Bingen": [8, "build:Temple", "tech:Music"], "Rumi": [7, "tech:Literature", "build:Temple"], "Dante Alighieri": [8, "tech:Theology", "tech:Literature"],
"Ibn Battuta": [8, "met:4", "seen:30"], "Zheng He": [8, "tech:Compass", "coast:2"], "Kabir": [8, "tech:Literature", "build:Market"], "Joan of Arc": [8, "army:6", "build:City walls"],
"Sandro Botticelli": [8, "gold:150", "influence:110"], "Leonardo da Vinci": [8, "tech:Anatomy", "build:Workshop"], "Nanak": [8, "towns:5", "peace:1"], "Michelangelo": [8, "build:Temple", "wonders:1"],
"Magellan": [9, "coast:2", "seen:45"], "Martin Luther": [9, "build:Temple", "build:Library"], "Teresa of Ávila": [9, "build:Temple", "tech:Philosophy"], "Miguel de Cervantes": [9, "tech:Printing Press", "win:3"],
"William Shakespeare": [9, "tech:Printing Press", "influence:150"], "Artemisia Gentileschi": [9, "tech:Painting", "influence:150"], "Rembrandt": [9, "gold:250", "build:Market"], "Johannes Vermeer": [9, "tech:Astronomy", "coast:1"],
"Isaac Newton": [9, "build:University", "build:Observatory"], "Antonio Vivaldi": [9, "tech:Music", "coast:1"], "Johann Sebastian Bach": [9, "build:Temple", "tech:Music"], "Adam Smith": [10, "route:4", "gold:500"],
"Wolfgang Amadeus Mozart": [9, "build:Theater", "build:Palace"], "Katsushika Hokusai": [10, "coast:2", "tech:Printing Press"], "Ludwig van Beethoven": [10, "build:Theater", "govern:1"], "Jane Austen": [10, "tech:Printing Press", "peace:1"],
"Frédéric Chopin": [10, "build:Theater", "influence:180"], "Ada Lovelace": [10, "build:University", "tech:Scientific Method"], "Florence Nightingale": [10, "build:Hospital", "health:70"], "Leo Tolstoy": [10, "win:4", "people:90"],
"Claude Monet": [10, "build:Garden", "build:Museum"], "Pyotr Ilyich Tchaikovsky": [10, "build:Theater", "influence:220"], "Vincent van Gogh": [10, "build:Museum", "acts:farm:12"], "Nikola Tesla": [10, "build:Factory", "build:University"],
"Gustav Klimt": [10, "gold:600", "build:Museum"], "Claude Debussy": [10, "coast:2", "build:Theater"], "Scott Joplin": [10, "build:Theater", "tech:Mechanization"], "Marie Curie": [11, "build:Laboratory", "build:University"],
"Mahatma Gandhi": [11, "peace:1", "influence:220"], "Frida Kahlo": [11, "tech:Photography", "influence:260"], "Katherine Johnson": [11, "build:University", "tech:Computers"], "Yuri Gagarin": [11, "tech:Rocketry", "tech:Aviation"],
"Valentina Tereshkova": [11, "project:Spacewalk", "tech:Aviation"],
# From here on, deeds that begin with "sky" are counted beyond the home world, in heavens.gd.
"Ines Okafor": [12, "tech:Engineered Biospheres", "build:Research lab"],
"Tomas Reyk": [12, "sky:folk:4", "wonders:3"],
"Suri Vale": [12, "influence:300", "sky:works:6"],
"Bao Lindqvist": [12, "sky:kind:Orbital shipyard", "sky:energy:40"],
"Mara Adeyemi": [12, "gold:600", "met:5"],
"Brother Anselm Oyelaran": [12, "sky:raised:3", "peace:1"],
"The Listener of the Belt": [12, "sky:kind:Orbital sanctum", "sky:folk:8"],
"Leila Haddad": [12, "sky:places:3", "towns:8"],
"Commodore Wren Castellan": [12, "sky:kind:Orbital battery", "army:8"],
"Yuki Marsh": [12, "sky:fleet:2", "sky:energy:30"],
"Oru-of-the-Ninth-Tide": [13, "sky:contacts:1", "build:Quantum lab"],
"Hask Tel Vennor": [13, "sky:works:10", "sky:claims:2"],
"Quill": [13, "sky:folk:20", "influence:600"],
"Architect Dorn Uluru": [13, "sky:kind:Relay", "sky:claims:3"],
"Zhi Marrow": [13, "gold:1500", "sky:contacts:1"],
"Seer Amaranth": [13, "beliefs:1", "sky:claims:2"],
"The Pilgrim Ndiaye": [13, "sky:stars:20", "sky:souls:3"],
"Chancellor Ivo Strand": [13, "sky:claims:4", "influence:700"],
"Fleetmother Krax": [13, "sky:claims:4", "sky:kind:Stellar shipyard"],
"Pathfinder Senna Moreau": [13, "sky:kind:Relay", "sky:fleet:4"],
"The Archivist": [14, "sky:kind:Filament gate", "sky:works:20"],
"Sorrel of Two Suns": [14, "sky:charted:2", "sky:places:12"],
"Echo Nine": [14, "sky:sway:60", "influence:1200"],
"Vast Tamsin": [14, "sky:kind:Filament gate", "sky:claims:6"],
"The House of Osei": [14, "gold:4000", "sky:charted:2"],
"Last Prophet Ilhan": [14, "sky:souls:8", "sky:charted:1"],
"The Quiet One": [14, "sky:charted:2", "sky:souls:6"],
"Speaker Amina Rho": [14, "sky:sway:80", "sky:places:12"],
"Lord Admiral Thessaly": [14, "sky:kind:Galactic shipyard", "sky:charted:2"],
"Wayfarer Juno Bright": [14, "sky:stars:40", "sky:fleet:6"]}

static func age(k): return PATH[k][0] if PATH.has(k) else 0

## Is this the era they live in? Whoever is not earned before it ends is not seen again.
static func of_time(sim, f, k): return sim.era_of(age(k)) == sim.era_of(f.age)

static func codes(sim, k): return [sim.PEOPLE[k][3]] + PATH.get(k, [0, "pop:4", "towns:2"]).slice(1)

## A deed in words.
static func words(code):
 if code.begins_with("sky:"): return load("res://src/heavens.gd").deed_words(code.substr(4))
 var part = code.split(":")
 var n = part[-1]
 match part[0]:
  "tech": return "Discover " + part[1]
  "build": return ("Build the " if part[1] in load("res://src/rules.gd").WONDERS else ("Raise a " if part[1] == "Palace" else "Build a ")) + part[1]
  "route": return "Run %s trade route%s" % [n, "" if n == "1" else "s"]
  "influence": return "Reach %s influence" % n
  "win": return "Win %s battle%s" % [n, "" if n == "1" else "s"]
  "pop": return "Grow a city to %s residents" % n
  "people": return "Lead %s residents" % n
  "unit": return "Train a " + part[1]
  "towns": return "Hold %s settlements" % n
  "project": return "Complete the %s project" % part[1]
  "devout": return "%s believers in a city with a house of worship" % n
  "faithful": return "%s cities that share your faith" % n
  "temples": return "%s temples and houses of worship" % n
  "converts": return "Your faith leads in %s foreign cit%s" % [n, "y" if n == "1" else "ies"]
  "lanes": return "Trade with %s peoples" % n
  "gold": return "Hold %s gold" % n
  "army": return "Field %s troops" % n
  "met": return "Know %s other peoples or cities" % n
  "coast": return "Hold %s coastal cit%s" % [n, "y" if n == "1" else "ies"]
  "seen": return "Chart %s%% of the world" % n
  "wonders": return "Own %s wonder%s" % [n, "" if n == "1" else "s"]
  "peace": return "Be at peace with every people"
  "govern": return "Form a government"
  "health": return "A city with %s health" % n
  "holy": return "Hold your holy city"
  "charges": return "Spread the faith %s times" % n
  "beliefs": return "Hold %s belief%s" % [n, "" if n == "1" else "s"]
  "acts":
   var deed = {"build": "Finish %s works", "farm": "Raise %s improvements", "gather": "Gather materials %s times", "hunt": "Bring home game %s times", "battle": "Fight %s battles", "voyage": "Make %s voyages", "worship": "Hold %s act of worship", "trade": "Close %s trades"}
   return deed.get(part[1], "%s deeds") % n
 return code

## Which deeds a people has finished. A finished deed is kept even if its cause is later lost.
static func progress(f, group, k):
 if not f.has(group): f[group] = {}
 if not f[group].has(k): f[group][k] = [false, false, false]
 return f[group][k]

static func advance(sim, f, group, k, codes_, local, buildings):
 var done = progress(f, group, k)
 for i in 3: if not done[i] and sim.earned(codes_[i], local, buildings): done[i] = true
 return done.count(true) == 3

static func peek(f, group, k): return f.get(group, {}).get(k, [false, false, false])

static func gift(f): return 40 + 25 * f.age

## Once a turn: count deeds, and offer whoever has been earned.
static func turn(sim, f, local, buildings):
 for k in sim.PEOPLE:
  if sim.legends.has(k) or k in f.get("passed", []) or not of_time(sim, f, k): continue
  var ready = advance(sim, f, "deeds", k, codes(sim, k), local, buildings)
  if not ready or sim.Faiths.sated(sim, f, k): continue
  sim.legends[k] = f.id
  if f.id < sim.humans:
   if not f.has("claims"): f.claims = []
   f.claims.append(k)
   sim.log_event(f.id, "%s would join your people   ·   claim or pass" % k)
  else: claim(sim, f, k)

static func claim(sim, f, k):
 f.get("claims", []).erase(k)
 sim.legends[k] = f.id
 if k in f.people: return
 f.people.append(k)
 sim.Gifts.event(sim, f, "great")
 var mine = sim.towns(f.id)
 var seat = sim.capital(f.id).at if mine else (sim.troops(f.id)[0].at if sim.troops(f.id) else -1)
 if seat >= 0:
  var gp = sim.spawn(f.id, "Great person", sim.Siege.berth(sim, f.id, "Great person", seat))
  gp.person = k
  sim.arrivals.append(gp.uid)
 sim.log_event(f.id, k + " joins your people")
 for other in sim.players: if other.id != f.id: sim.log_event(other.id, "%s welcomes %s, %s" % [sim.label(f.id), k, sim.PEOPLE[k][0].to_lower()])

## Let them go. They return to the world and any other people may earn them.
static func pass_on(sim, f, k):
 if k not in f.get("claims", []): return 0
 f.claims.erase(k)
 sim.legends.erase(k)
 if not f.has("passed"): f.passed = []
 f.passed.append(k)
 var gold = gift(f) if sim.has("Currency", f) else 0
 f.stock.Gold += gold
 sim.log_event(f.id, "%s goes on their way%s" % [k, "   ·   +%d gold" % gold if gold else ""])
 return gold
