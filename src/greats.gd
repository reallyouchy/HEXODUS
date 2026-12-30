extends RefCounted
## Great people are earned by deeds, all of them at once. When a people enters an age, everyone who belongs to it starts to
## watch: each has three deeds of their own, done in any order and counted from that day. They wait through that age and the
## next, and whoever has seen all three done offers to join. The first people to finish keeps them, or passes them on for gold.
## A relic is still a quest, chosen one at a time, with three steps taken in order.
## A step that a people has no way to take gives way to one that it can (afresh, below).

## name: [the age they belong to, and the three deeds they ask for]. Every one is something to do from that day on, never
## something to know or to have, so nothing can be finished ahead of its turn. A "t" after a number stands for turns: so
## many turns of what the people makes on the day the count begins, which is turned into a plain number then.
const PATH = {
"Imhotep": [3, "acts:lay Quarry:2", "acts:dig Stone:12", "acts:build:12"],
"Enheduanna": [3, "acts:raise Garden:1", "acts:culture:18t", "acts:grow:6"],
"Hatshepsut": [4, "acts:merchants:2", "acts:voyage:10", "acts:trade:5"],
"Abraham": [4, "acts:found:2", "acts:lay Pasture:2", "acts:grow:10"],
"Zoroaster": [4, "acts:raise Temple:2", "acts:lay Farm:4", "acts:culture:20t"],
"Themistocles": [5, "acts:ships:3", "acts:raise Harbor:2", "acts:win:2"],
"Hannibal": [5, "acts:arm Heavy cavalry:3", "acts:win:4", "acts:promote:3"],
"Pythia": [5, "acts:raise Temple:2", "acts:culture:24t", "acts:deal:2"],
"Sappho": [5, "acts:raise Amphitheater:1", "acts:voyage:12", "acts:culture:24t"],
"Laozi": [5, "acts:lay Farm:5", "acts:chart:60", "acts:science:22t"],
"Mahavira": [5, "acts:raise Garden:2", "acts:lay Farm:4", "acts:grow:16"],
"Buddha": [5, "acts:raise Temple:2", "acts:chart:70", "acts:grow:18"],
"Sun Tzu": [5, "acts:raise Barracks:2", "acts:promote:3", "acts:win:3"],
"Herodotus": [5, "acts:chart:90", "acts:deal:2", "acts:raise Library:2"],
"Homer": [5, "acts:voyage:15", "acts:win:2", "acts:culture:24t"],
"Archimedes": [5, "acts:raise Workshop:2", "acts:science:24t", "acts:build:25"],
"Zhang Qian": [5, "acts:chart:100", "acts:route:3", "acts:trade:10"],
"Jesus": [5, "acts:raise Hospital:1", "acts:deal:2", "acts:grow:20"],
"Nagarjuna": [5, "acts:raise Library:2", "acts:science:22t", "acts:culture:20t"],
"Mani": [6, "acts:chart:60", "acts:trade:14", "acts:raise Temple:2"],
"Hypatia": [6, "acts:raise Library:3", "acts:science:28t", "acts:build:30"],
"Muhammad": [6, "acts:trade:16", "acts:win:3", "acts:raise Temple:3"],
"Li Bai": [6, "acts:chart:70", "acts:lay Farm:6", "acts:culture:28t"],
"Khalid ibn al-Walid": [6, "acts:arm Light cavalry:3", "acts:win:6", "acts:promote:5"],
"Adi Shankara": [6, "acts:raise Temple:3", "acts:chart:50", "acts:science:24t"],
"Murasaki Shikibu": [7, "acts:raise Theater:1", "acts:raise Library:2", "acts:culture:30t"],
"Ibn Sina": [7, "acts:raise Hospital:2", "acts:raise Garden:2", "acts:science:30t"],
"Zhang Zeduan": [7, "acts:raise Market:3", "acts:grow:32", "acts:culture:26t"],
"Rumi": [7, "acts:raise Theater:2", "acts:deal:3", "acts:culture:28t"],
"al-Jazari": [7, "acts:raise Watermill:3", "acts:raise Workshop:3", "acts:science:25t"],
"Hildegard of Bingen": [8, "acts:raise Garden:3", "acts:raise Temple:3", "acts:culture:28t"],
"Dante Alighieri": [8, "acts:raise University:1", "acts:win:3", "acts:culture:32t"],
"Marco Polo": [8, "acts:route:4", "acts:trade:24", "acts:chart:80"],
"Ibn Battuta": [8, "acts:chart:120", "acts:deal:3", "acts:trade:20"],
"Zheng He": [8, "acts:ships:5", "acts:voyage:40", "acts:deal:3"],
"Kabir": [8, "acts:trade:20", "acts:lay Farm:7", "acts:culture:28t"],
"Joan of Arc": [8, "acts:win:7", "acts:sack:1", "acts:promote:5"],
"Sandro Botticelli": [8, "acts:raise Manor:2", "acts:earn:25t", "acts:culture:28t"],
"Leonardo da Vinci": [8, "acts:raise Workshop:3", "acts:science:30t", "acts:project:1"],
"Nanak": [8, "acts:chart:80", "acts:raise Hospital:3", "acts:grow:42"],
"Michelangelo": [8, "acts:dig Stone:50", "acts:raise Temple:3", "acts:culture:28t"],
"Yi Sun-sin": [9, "acts:ships:5", "acts:raise Harbor:3", "acts:win:6"],
"Magellan": [9, "acts:ships:4", "acts:voyage:60", "acts:chart:130"],
"Martin Luther": [9, "acts:raise School:3", "acts:raise Temple:2", "acts:culture:28t"],
"Teresa of Ávila": [9, "acts:raise Hospital:3", "acts:raise Garden:3", "acts:culture:26t"],
"Miguel de Cervantes": [9, "acts:win:5", "acts:raise Theater:2", "acts:culture:30t"],
"William Shakespeare": [9, "acts:raise Theater:3", "acts:earn:25t", "acts:culture:34t"],
"Artemisia Gentileschi": [9, "acts:raise Museum:1", "acts:deal:3", "acts:culture:28t"],
"Rembrandt": [9, "acts:raise Museum:1", "acts:trade:26", "acts:earn:28t"],
"Johannes Vermeer": [9, "acts:raise Market:3", "acts:raise Museum:1", "acts:science:26t"],
"Isaac Newton": [9, "acts:raise Observatory:2", "acts:raise University:2", "acts:science:34t"],
"Antonio Vivaldi": [9, "acts:raise Garden:3", "acts:raise Theater:2", "acts:culture:26t"],
"Johann Sebastian Bach": [9, "acts:raise Temple:3", "acts:grow:48", "acts:culture:28t"],
"Wolfgang Amadeus Mozart": [9, "acts:raise Theater:3", "acts:deal:3", "acts:earn:26t"],
"Adam Smith": [10, "acts:raise Bank:3", "acts:trade:34", "acts:earn:34t"],
"James Watt": [10, "acts:lay Mine:4", "acts:raise Workshop:3", "acts:build:60"],
"Horatio Nelson": [10, "acts:ships:6", "acts:raise Harbor:3", "acts:win:8"],
"Katsushika Hokusai": [10, "acts:voyage:50", "acts:lay Fishing boats:3", "acts:culture:30t"],
"Ludwig van Beethoven": [10, "acts:raise Theater:3", "acts:win:5", "acts:culture:34t"],
"Jane Austen": [10, "acts:raise Manor:3", "acts:raise School:3", "acts:culture:30t"],
"Frédéric Chopin": [10, "acts:raise Theater:2", "acts:chart:80", "acts:culture:32t"],
"Sacagawea": [10, "acts:found:2", "acts:chart:140", "acts:deal:3"],
"Ada Lovelace": [10, "acts:raise Factory:1", "acts:science:34t", "acts:project:2"],
"Florence Nightingale": [10, "acts:raise Hospital:4", "acts:win:4", "acts:grow:55"],
"Leo Tolstoy": [10, "acts:win:6", "acts:lay Farm:9", "acts:culture:32t"],
"Claude Monet": [10, "acts:raise Park:2", "acts:raise Museum:2", "acts:culture:30t"],
"Pyotr Ilyich Tchaikovsky": [10, "acts:raise Theater:3", "acts:deal:4", "acts:culture:30t"],
"Vincent van Gogh": [10, "acts:lay Farm:9", "acts:raise Museum:2", "acts:culture:28t"],
"Nikola Tesla": [10, "acts:raise Laboratory:2", "acts:raise Factory:2", "acts:science:32t"],
"Gustav Klimt": [10, "acts:dig Gold:20", "acts:raise Museum:2", "acts:earn:28t"],
"Claude Debussy": [10, "acts:voyage:45", "acts:raise Park:2", "acts:culture:30t"],
"Scott Joplin": [10, "acts:raise Theater:3", "acts:raise Train station:2", "acts:earn:26t"],
"Marie Curie": [11, "acts:raise Laboratory:3", "acts:dig Uranium:10", "acts:science:38t"],
"Mahatma Gandhi": [11, "acts:lay Farm:9", "acts:deal:5", "acts:grow:75"],
"Roald Amundsen": [11, "acts:ships:4", "acts:voyage:60", "acts:chart:120"],
"Frida Kahlo": [11, "acts:raise Museum:3", "acts:raise Hospital:3", "acts:culture:32t"],
"Nelson Mandela": [11, "acts:raise School:4", "acts:deal:5", "acts:grow:80"],
"Katherine Johnson": [11, "acts:raise University:4", "acts:science:36t", "acts:project:2"],
"Yuri Gagarin": [11, "acts:arm Light aircraft:3", "acts:science:32t", "acts:project:2"],
"Valentina Tereshkova": [11, "acts:raise Factory:3", "acts:arm Light aircraft:2", "acts:project:2"],
"Neil Armstrong": [11, "acts:arm Light aircraft:4", "acts:build:70", "acts:project:3"],
"Mae Jemison": [11, "acts:raise Hospital:4", "acts:science:34t", "acts:project:2"],
"Ines Okafor": [12, "acts:sky probed:2", "acts:raise Laboratory:3", "acts:science:36t"],
"Tomas Reyk": [12, "acts:sky places:1", "acts:raise Museum:3", "acts:culture:30t"],
"Suri Vale": [12, "acts:sky folk:3", "acts:raise Theater:3", "acts:culture:32t"],
"Bao Lindqvist": [12, "acts:sky raised:3", "acts:raise Factory:3", "acts:build:80"],
"Mara Adeyemi": [12, "acts:sky lanes:1", "acts:trade:36", "acts:earn:34t"],
"Brother Anselm Oyelaran": [12, "acts:sky places:1", "acts:raise Hospital:3", "acts:grow:80"],
"The Listener of the Belt": [12, "acts:sky probed:3", "acts:science:28t", "acts:culture:28t"],
"Leila Haddad": [12, "acts:sky places:1", "acts:deal:4", "acts:grow:90"],
"Commodore Wren Castellan": [12, "acts:sky fleet:2", "acts:sky raised:1", "acts:win:6"],
"Yuki Marsh": [12, "acts:sky fleet:1", "acts:sky probed:4", "acts:project:2"],
"Oru-of-the-Ninth-Tide": [13, "acts:sky stars:3", "acts:raise Research lab:3", "acts:science:36t"],
"Hask Tel Vennor": [13, "acts:sky folk:5", "acts:deal:4", "acts:culture:34t"],
"Quill": [13, "acts:sky stars:2", "acts:raise Theater:3", "acts:culture:32t"],
"Architect Dorn Uluru": [13, "acts:sky raised:4", "acts:lay Mine:4", "acts:build:100"],
"Zhi Marrow": [13, "acts:sky lanes:1", "acts:trade:40", "acts:earn:38t"],
"Seer Amaranth": [13, "acts:sky places:1", "acts:sky folk:4", "acts:culture:30t"],
"The Pilgrim Ndiaye": [13, "acts:sky stars:3", "acts:sky places:1", "acts:culture:26t"],
"Chancellor Ivo Strand": [13, "acts:sky places:1", "acts:deal:5", "acts:grow:100"],
"Fleetmother Krax": [13, "acts:sky fleet:3", "acts:sky raised:2", "acts:win:8"],
"Pathfinder Senna Moreau": [13, "acts:sky fleet:1", "acts:sky stars:6", "acts:project:2"],
"The Archivist": [14, "acts:sky stars:3", "acts:sky raised:2", "acts:science:40t"],
"Sorrel of Two Suns": [14, "acts:sky places:1", "acts:raise Museum:4", "acts:culture:38t"],
"Echo Nine": [14, "acts:sky folk:6", "acts:raise Broadcast tower:3", "acts:culture:38t"],
"Vast Tamsin": [14, "acts:sky raised:5", "acts:raise Fusion plant:2", "acts:build:120"],
"The House of Osei": [14, "acts:sky lanes:2", "acts:trade:44", "acts:earn:42t"],
"Last Prophet Ilhan": [14, "acts:sky places:2", "acts:culture:32t", "acts:grow:120"],
"The Quiet One": [14, "acts:sky stars:3", "acts:science:30t", "acts:culture:30t"],
"Speaker Amina Rho": [14, "acts:sky folk:6", "acts:deal:6", "acts:culture:32t"],
"Lord Admiral Thessaly": [14, "acts:sky fleet:4", "acts:sky raised:2", "acts:win:10"],
"Wayfarer Juno Bright": [14, "acts:sky fleet:2", "acts:sky stars:8", "acts:project:3"]}

static func age(k): return PATH[k][0] if PATH.has(k) else 0

## They can be earned in their own age and in the one after it. Whoever is not earned by then is not seen again.
static func of_time(_sim, f, k): return age(k) in [f.age, f.age - 1]

static func codes(_sim, k): return PATH.get(k, [0, "acts:grow:4", "acts:build:4", "acts:culture:6t"]).slice(1)

## A deed in words. A number of turns is still open and reads as the thing itself.
static func words(code):
 var part = code.split(":")
 var n = part[2]
 var one = n == "1"
 var key = part[1]
 var many = func(word, more = ""): return "a%s %s" % ["n" if word.left(1).to_lower() in "aeiou" else "", word] if one else "%s %s" % [n, more if more else plural(word)]
 if key.begins_with("sky "): return "%s more" % load("res://src/heavens.gd").deed_words(key.substr(4) + ":" + n)
 var what = key.get_slice(" ", 1) if " " in key else ""
 if what: what = key.substr(key.find(" ") + 1).to_lower()
 match kind(code):
  "reach": return "Reach %s abroad" % (PLACES[what][0] if one else n + " " + PLACES[what][1])
  "store": return "Have %s %s in store" % [n, what]
  "vigil": return "Guard your holy city %s turns" % n
  "peace": return "Keep the peace for %s turns" % n
  "pilgrim": return "Visit %s" % ("a foreign city" if one else n + " foreign cities")
  "flock": return "Lead the faith of %s cities" % n
  "raise": return "Build %s" % many.call(what)
  "lay": return "Lay out %s" % many.call(what)
  "dig": return "Dig %s %s from the ground" % [n, what]
  "arm": return "Raise %s" % many.call({"scouts": "scout company", "melee": "melee company", "ranged": "ranged company", "siege": "siege engine", "light naval": "light warship", "heavy naval": "heavy warship"}.get(what, what if "aircraft" in what else what + " company"), {"light aircraft": n + " light aircraft", "heavy aircraft": n + " heavy aircraft"}.get(what, "").trim_prefix(n + " "))
 if n.ends_with("t"): return {"earn": "Earn gold from taxes and trade", "science": "Add to your people's science", "culture": "Add to your people's culture"}.get(key, key)
 match key:
  "build": return "Finish %s works in your settlements" % n
  "farm": return "Raise %s improvements" % n
  "gather": return "Gather materials %s times" % n
  "battle": return "Fight %s" % many.call("battle")
  "win": return "Win %s" % many.call("battle")
  "sack": return "Capture %s" % many.call("city")
  "camp": return "Break %s" % many.call("barbarian camp")
  "found": return "Found %s" % many.call("new settlement")
  "wonder": return "Finish %s" % many.call("wonder")
  "kill": return "Bring down %s" % many.call("wild animal")
  "hunt": return "Hunt %s times" % n
  "promote": return "Promote your troops %s" % ("once" if one else n + " times")
  "voyage": return "Sail across %s tiles of water" % n
  "trade": return "See merchants home %s" % ("once" if one else n + " times")
  "route": return "Open %s" % many.call("new trade route")
  "deal": return "Strike %s with other peoples" % many.call("bargain")
  "chart": return "Map %s new tiles of the world" % n
  "preach": return "Spread your faith %s" % ("once" if one else n + " times")
  "train": return "Train %s" % many.call("unit")
  "ships": return "Launch %s" % many.call("ship")
  "merchants": return "Train %s" % many.call("merchant")
  "settlers": return "Train %s" % many.call("settler")
  "science": return "Make %s science" % n
  "earn": return "Earn %s gold from taxes and trade" % n
  "culture": return "Make %s culture" % n
  "grow": return "Grow by %s residents" % n
  "project": return "Complete %s" % many.call("project")
 return code

## Places that a relic's story leads to, always outside one's own borders: [one, many].
const PLACES = {"bog": ["a wetland", "wetlands"], "desert": ["a desert", "deserts"], "peak": ["the foot of a mountain", "mountains"], "snow": ["snow or tundra", "snowfields"], "forest": ["a forest", "forests"], "jungle": ["a jungle", "jungle tiles"],
"river": ["a river bank", "river banks"], "island": ["a small island", "small islands"], "oasis": ["an oasis", "oases"]}
static func spots(sim, i):
 var t = sim.world.tiles[i]
 if t.water: return []
 var out = []
 if t.bio in sim.Planet.WETLANDS: out.append("bog")
 if t.bio == "Desert": out.append("desert")
 if t.bio in ["Ice", "Tundra"]: out.append("snow")
 if t.bio in ["Forest", "Taiga"]: out.append("forest")
 if t.bio == "Jungle": out.append("jungle")
 if t.river >= 0: out.append("river")
 if t.get("oasis", false): out.append("oasis")
 if t.adj.any(func(j): return sim.world.tiles[j].kind == "Mountains"): out.append("peak")
 if t.adj.filter(func(j): return not sim.world.tiles[j].water).size() <= 2: out.append("island")
 return out

## Which of those places a people knows of beyond its borders, and how many of each. Looked up once a turn.
static var charts = {}
static func charted(sim, f):
 var key = [sim.get_instance_id(), sim.turn, f.id]
 if charts.get("key") != key:
  var n = {}
  for i in f.seen: if sim.world.tiles[i].owner != f.id: for k in spots(sim, i): n[k] = n.get(k, 0) + 1
  charts = {"key": key, "n": n}
 return charts.n

static func abroad(sim, f): return sim.cities.filter(func(c): return c.owner != f.id and c.owner not in f.war and f.seen.has(c.at)).map(func(c): return c.at) + sim.posts.filter(func(q): return q.type == "Envoy" and q.at >= 0 and q.id not in f.war and f.seen.has(q.at)).map(func(q): return q.at)

## Steps that are walked or waited out are looked at once a turn, while they are the open step of a quest.
static func witness(sim, f, q, code):
 var key = code.get_slice(":", 1)
 var n = 0
 if not q.has("been"): q.been = []
 var folk = sim.troops(f.id)
 match kind(code):
  "reach": for u in folk:
   if u.at in q.been or sim.world.tiles[u.at].owner == f.id or key.substr(6) not in spots(sim, u.at): continue
   q.been.append(u.at)
   n += 1
  "pilgrim": for at in abroad(sim, f):
   if at in q.been or not folk.any(func(u): return u.at == at or u.at in sim.world.tiles[at].adj): continue
   q.been.append(at)
   n += 1
  "vigil":
   var seat = sim.holy_city(f.id)
   n = int(seat != null and folk.any(func(u): return u.at == seat.at and sim.Warfare.fights(sim, u)))
  "peace":
   n = int(f.war.is_empty())
  _: return
 # Rivals do not plan their walks around a relic, so theirs come about in time.
 if n == 0 and f.id >= sim.humans and kind(code) != "peace" and (sim.turn + f.id) % 5 == 0: n = 1
 if n and not f.has("acts"): f.acts = {}
 if n: f.acts[key] = f.acts.get(key, 0) + n

static func plural(word):
 if word.ends_with("y") and not word.right(2).left(1) in "aeiou": return word.left(-1) + "ies"
 if word.ends_with("boats") or word.ends_with("walls") or word.ends_with("aircraft"): return word
 return word + ("es" if word.right(1) in "sx" or word.right(2) in ["ch", "sh"] else "s")

## Which steps a people has finished. A finished step is kept even if its cause is later lost.
static func progress(f, group, k):
 if not f.has(group): f[group] = {}
 if not f[group].has(k): f[group][k] = [false, false, false]
 return f[group][k]

static func peek(f, group, k): return f.get(group, {}).get(k, [false, false, false])

# ---- quests

const NAMES = {"deeds": "great person", "relic_deeds": "relic"}

## What a people has done so far, of everything a step can count.
static func done(sim, f, key):
 if key == "camp": return f.get("camps", 0)
 if key.begins_with("sky "): return sim.Heavens.measure(sim, f, key.substr(4) + ":0")
 if key.begins_with("store "): return int(f.stock.get(key.substr(6), 0))
 if key == "flock": return sim.cities.filter(func(c): return c.owner < sim.players.size() and c.faith.get(f.id, 0) * 2 >= c.pop).size()
 match key:
  "win": return f.victories
  "chart": return f.seen.size()
  "culture": return int(f.get("heritage", 0.0))
  "grow": return sim.towns(f.id).reduce(func(s, c): return s + c.pop, 0)
 return int(f.get("acts", {}).get(key, 0))

## What a people makes in one turn of the things a step can ask for in turns.
static func rate(sim, f, key):
 match key:
  "science": return sim.lore.output(sim, f)
  "culture": return f.get("influence", 0.0)
  # Taxes after upkeep, and what merchants bring home.
  "earn": return maxf(0.0, sim.Money.flow(sim, f)) + 4.0 * sim.Trade.running(sim, f).size() if sim.has("Currency", f) else 0.0
 return 0.0

static func steps(sim, group, k): return codes(sim, k) if group == "deeds" else sim.Treasures.RELICS[k]
static func quest(f, group): return f.get("quest", {}).get(group, {}).get("k", "")

## Can this quest be chosen? The reason why not, or "".
static func refuse(sim, f, group, k):
 if sim.legends.has(k): return "%s belongs to %s" % [k, sim.label(sim.legends[k])] if sim.legends[k] >= 0 else ("Comes only with " + sim.Boons.OWN[k] if sim.legends[k] == -2 and sim.Boons.OWN.has(k) else "Not to be won by deeds" if sim.legends[k] == -2 else "No longer to be had")
 if group == "relic_deeds":
  if f.age < sim.Treasures.LATER.get(k, 0): return "Comes with the %s Era" % sim.ERAS[sim.era_of(sim.Treasures.LATER[k])][0]
  if not f.get("faith", ""): return "Found a religion first"
  var seat = sim.holy_city(f.id)
  return "" if seat != null and seat.owner == f.id else "Hold your holy city first"
 if not of_time(sim, f, k): return ("Waits for the %s Age" if age(k) > f.age else "The %s Age is over") % sim.AGES[age(k)]
 if k in f.get("passed", []): return "You let them go"
 return "Only one prophet an era" if sim.Faiths.sated(sim, f, k) else ""

static func choices(sim, f, group):
 return (sim.PEOPLE if group == "deeds" else sim.Treasures.RELICS).keys().filter(func(k): return refuse(sim, f, group, k) == "")

## What stands in for a step that this people has no way to take: with no coast there is no voyage, with nobody met no
## bargain. Each leads on to the next until one is found that can be done.
const INSTEAD = {"reach": "chart:15", "pilgrim": "chart:15", "store": "build:4", "flock": "preach:2", "vigil": "build:4", "peace": "grow:5", "raise": "build:4", "project": "build:5", "ships": "train:3", "settlers": "grow:5", "voyage": "chart:15", "chart": "science:6t", "battle": "train:3", "win": "train:4", "promote": "train:3",
"deal": "culture:6t", "merchants": "earn:6t", "trade": "earn:6t", "route": "earn:6t", "preach": "culture:6t", "sky": "science:8t", "earn": "gather:40", "science": "build:4", "culture": "grow:5", "farm": "grow:5", "grow": "gather:40", "gather": "build:4", "dig": "build:4", "lay": "farm:3", "arm": "train:3", "found": "grow:5", "sack": "win:2", "camp": "train:3", "wonder": "build:4", "kill": "chart:15"}
## A relic keeps to its own kind of story where it can: each way tries these first, starting at another place for each relic.
const PATHS = {"dig": ["store Stone:14", "lay Quarry:1", "lay Mine:1", "reach peak:1"], "store": ["store Stone:14", "store Wood:16", "raise Market:1"], "reach": ["pilgrim:1", "chart:15", "reach forest:1", "reach river:1"],
"raise": ["raise Monument:1", "raise Garden:1", "vigil:6"], "lay": ["lay Farm:2", "lay Pasture:1", "lay Quarry:1"], "arm": ["promote:1", "train:2", "vigil:6"], "win": ["vigil:8", "train:3"], "camp": ["kill:2", "vigil:6"],
"voyage": ["reach river:1", "pilgrim:1", "chart:15"], "pilgrim": ["chart:15", "reach forest:1", "peace:8"], "route": ["merchants:1", "trade:2"], "trade": ["merchants:1", "peace:8"], "deal": ["pilgrim:1", "peace:8"], "project": ["raise Observatory:1", "science:8t"], "found": ["settlers:1", "grow:6"]}
const SPARE = ["culture:6t", "science:6t", "grow:5", "gather:40", "build:4", "train:3"]

static func kind(code): return code.get_slice(":", 1).get_slice(" ", 0)

## Whether a people could take this step from where it stands today.
static func open(sim, f, code):
 var key = code.get_slice(":", 1)
 var n = int(code.get_slice(":", 2))
 if code.ends_with("t"): return rate(sim, f, key) >= 1.0
 var local = sim.towns(f.id)
 match kind(code):
  "raise":
   var k = key.substr(6)
   var need = sim.BUILD[k][0]
   if sim.obsolete(k, f) or not sim.has(need, f) and sim.lore.nodes[need].age > f.age + 1: return false
   return local.filter(func(c): return k not in c.built and sim.Works.building_check(sim, c, k) == "").size() >= n
  "lay":
   var k = key.substr(4)
   var need = sim.Works.INFRA[k].tech
   if sim.obsolete(k, f) or not sim.has(need, f) and sim.lore.nodes[need].age > f.age + 1: return false
   if k == "Farm": return local.size() > 0
   if k == "Fishing boats": return local.any(func(c): return sim.shore(c) >= 0)
   return local.reduce(func(s, c): return s + sim.territory(c).filter(func(i): return sim.world.tiles[i].improvement != k and sim.Works.improve_check(sim, i, k) == "").size(), 0) >= n
  "dig":
   var ore = key.substr(4)
   return local.any(func(c): return sim.territory(c).any(func(i): return sim.shown_res(sim.world.tiles[i]) == ore or ore == "Stone" and sim.world.tiles[i].improvement == "Quarry"))
  "arm":
   var line = key.substr(4)
   if "naval" in line and not local.any(func(c): return sim.shore(c) >= 0): return false
   return sim.UNITS.keys().any(func(k): return sim.Warfare.arm(k) == line and sim.lore.nodes.has(sim.UNITS[k][0]) and sim.lore.nodes[sim.UNITS[k][0]].age <= f.age)
  "found": return local.size() > 0 and sim.stretch(f) == 0
  "reach": return charted(sim, f).get(key.substr(6), 0) >= n
  "pilgrim": return abroad(sim, f).size() >= n
  "vigil", "peace": return true
  "flock": return f.get("faith", "") != "" and sim.cities.size() >= n + 1
  "store":
   var good = key.substr(6)
   if good == "Gold": return sim.has("Currency", f)
   return good in ["Wood", "Stone"] or sim.has(good, f) and f.stock.get(good, 0) > 0
  "sack": return f.war.size() > 0
  "camp": return sim.beasts.any(func(b): return b.kind == sim.Hordes.CAMP and b.at in f.seen)
  "ships", "voyage": return local.any(func(c): return sim.shore(c) >= 0)
  "settlers": return local.any(func(c): return sim.stage(c) > 0)
  "merchants": return local.size() > 0
  "trade", "route":
   var known = sim.cities.filter(func(c): return c.owner != f.id and c.owner not in f.war and c.at in f.seen).size() + sim.posts.filter(func(q): return q.at in f.seen).size() + local.size() - 1
   return known >= 1 if key == "trade" else known - f.get("roads_open", {}).size() >= n
  "deal": return sim.players.any(func(o): return o.id != f.id and sim.towns(o.id) and sim.met(o, f))
  "battle", "win", "promote": return f.war.size() > 0 or sim.players.any(func(o): return o.id != f.id and sim.towns(o.id) and sim.met(o, f)) or sim.posts.any(func(q): return q.at in f.seen)
  "chart": return sim.world.tiles.size() - f.seen.size() >= n * 3
  "preach": return f.get("faith", "") != ""
  "project": return local.any(func(c): return sim.Projects.ROWS.keys().any(func(k): return k not in sim.Projects.STEADY and sim.Projects.check(sim, f, c, k) == ""))
  "sky":
   if not sim.Heavens.away(sim, f): return f.age >= 11
   match key:
    "sky probed": return sim.system.bodies.reduce(func(s, b): return s + 1 + b.moons.size(), 0) - f.space.get("probed", {}).size() >= n
    "sky stars": return sim.galaxy.systems.size() - f.stars.get("probed", {}).size() >= n
 return true

## The three steps as this people would have to take them from today, the finished ones left as they were.
static func plan(sim, f, group, k):
 var now = f.get("quest", {}).get(group, {})
 var list = Array(now.steps if now.get("k", "") == k and now.has("steps") else steps(sim, group, k)).duplicate()
 if sim.legends.has(k): return list
 var got = peek(f, group, k)
 for i in range(maxi(0, got.find(false)) if false in got else 3, 3): list[i] = afresh(sim, f, list, i)
 return list

## How much a great person of an age asks for when a deed has to stand in for another.
static func ask(way, a):
 var n = {"build": str(5 * a), "culture": "24t", "science": "24t", "earn": "24t", "grow": str(3 * a), "gather": str(30 * a), "chart": str(10 * a), "train": str(3 + int(a / 2.0)), "farm": str(2 + a), "win": str(2 + int(a / 2.0)), "trade": str(2 * a)}
 return way + ":" + n[way] if n.has(way) else ""

## A relic can be waited for, so its own steps stand wherever a people could yet come to do them. Only what this world or
## this age will not allow gives way to something else.
static var world_has = {}
static func patient(sim, f, code):
 var key = code.get_slice(":", 1)
 var what = key.substr(kind(code).length() + 1)
 var near = func(tech): return tech == "" or not sim.lore.nodes.has(tech) or sim.lore.nodes[tech].age <= f.age + 2
 match kind(code):
  "reach":
   if world_has.get("sim") != sim.get_instance_id():
    world_has = {"sim": sim.get_instance_id()}
    for i in sim.world.tiles.size(): for k in spots(sim, i): world_has[k] = world_has.get(k, 0) + 1
   return world_has.get(what, 0) >= 3 * int(code.get_slice(":", 2))
  "pilgrim", "deal", "route", "trade": return sim.players.size() > 1 or not sim.posts.is_empty()
  "win", "preach", "flock": return true
  "store": return near.call(what if sim.lore.nodes.has(what) else sim.REVEAL.get(what, "")) if what != "Gold" else near.call("Currency")
  "raise": return near.call(sim.BUILD[what][0]) and not sim.obsolete(what, f) and sim.towns(f.id).any(func(c): return what not in c.built)
  "lay": return near.call(sim.Works.INFRA[what].tech) and not sim.obsolete(what, f) and (what != "Fishing boats" or sim.towns(f.id).any(func(c): return sim.shore(c) >= 0))
 return false

static func afresh(sim, f, list, i, a = 0, tired = false):
 if open(sim, f, list[i]) or a == 0 and not tired and patient(sim, f, list[i]): return list[i]
 # Where every town but a few has such a building already, those few are asked for.
 if kind(list[i]) in ["raise", "lay"]:
  for n in range(int(list[i].get_slice(":", 2)) - 1, 0, -1):
   var less = list[i].get_slice(":", 0) + ":" + list[i].get_slice(":", 1) + ":%d" % n
   if open(sim, f, less): return less
 var others = []
 for j in 3: if j != i: others.append(kind(list[j]))
 var ways = []
 var way = kind(list[i])
 if a == 0 and PATHS.has(way):
  var turn_ = absi(hash(list[0] + list[1] + list[2])) % PATHS[way].size()
  for j in PATHS[way].size(): ways.append(PATHS[way][(turn_ + j) % PATHS[way].size()])
 while INSTEAD.has(way) and INSTEAD[way] not in ways:
  ways.append(INSTEAD[way])
  way = INSTEAD[way].get_slice(":", 0)
 for w in ways + SPARE:
  if a and ask(w.get_slice(":", 0), a): w = ask(w.get_slice(":", 0), a)
  if (kind("acts:" + w) not in others if a == 0 else w.get_slice(":", 0) not in others) and "acts:" + w not in list and open(sim, f, "acts:" + w): return "acts:" + w
 return "acts:build:%d" % (5 * a if a else 4)

# ---- great people, all of them at once

## Everything a people has done up to today, as the deeds of an age count from it.
static func tally(sim, f, a):
 var out = f.get("acts", {}).duplicate()
 for key in ["win", "chart", "culture", "grow", "camp"]: out[key] = done(sim, f, key)
 for k in PATH: if age(k) == a: for code in codes(sim, k): if ":sky " in code: out[code.get_slice(":", 1)] = done(sim, f, code.get_slice(":", 1))
 return out

## The deeds one great person asks of this people, in plain numbers. They are settled when the age opens, and one that
## cannot be done any longer gives way to another.
static func path(sim, f, k):
 if not f.has("paths"): f.paths = {}
 if not f.paths.has(k):
  var list = Array(codes(sim, k)).duplicate()
  for i in 3: list[i] = plain(sim, f, afresh(sim, f, list, i, age(k)))
  f.paths[k] = list
 return f.paths[k]

static func plain(sim, f, code):
 var part = code.split(":")
 if not part[2].ends_with("t"): return code
 # A little is asked for growth: what a people makes rises through the age.
 part[2] = str(maxi(10 * age_floor(f), snappedi(int(rate(sim, f, part[1]) * int(part[2]) * 2.5), 10)))
 return ":".join(part)
static func age_floor(f): return maxi(3, f.age)

## The deeds as they stand today. Everyone of an age who has already joined makes the others of it ask for a quarter more,
## so that no one people collects them all. Small counts, such as buildings, stay as they are.
static func asked(sim, f, k):
 var mine = PATH.keys().filter(func(x): return age(x) == age(k) and sim.legends.get(x, -1) == f.id).size()
 return path(sim, f, k).map(func(code):
  var n = int(code.get_slice(":", 2))
  return code if n < 10 or not mine else ":".join([code.get_slice(":", 0), code.get_slice(":", 1), str(snappedi(ceili(n * (1.0 + 0.25 * mine)), 10 if n >= 100 else 1))]))

## How far each of the three deeds has come: [[done, asked for], ...].
static func standing(sim, f, k):
 var mark = f.get("marks", {}).get(str(age(k)), {})
 var got = peek(f, "deeds", k)
 var out = []
 var list = asked(sim, f, k)
 for i in 3:
  var code = list[i]
  var n = int(code.get_slice(":", 2))
  var key = code.get_slice(":", 1)
  out.append([n if got[i] else (clampi(int(done(sim, f, key)) - int(mark.get(key, 0)), 0, n) if f.get("marks", {}).has(str(age(k))) else 0), n])
 return out

## Everyone who may still be earned by this people today.
static func watching(sim, f): return PATH.keys().filter(func(k): return of_time(sim, f, k) and not sim.legends.has(k) and k not in f.get("passed", []))

## Once a turn: see whose three deeds are done. Returns their names.
static func watch(sim, f):
 if not f.has("marks"): f.marks = {}
 # A campaign from before great people were earned side by side.
 f.get("quest", {}).erase("deeds")
 for a in [f.age - 1, f.age]: if a > 2 and not f.marks.has(str(a)): f.marks[str(a)] = tally(sim, f, a)
 var out = []
 for k in watching(sim, f):
  var list = path(sim, f, k)
  var got = progress(f, "deeds", k)
  var far = standing(sim, f, k)
  for i in 3:
   if got[i]: continue
   if far[i][0] >= far[i][1]:
    got[i] = true
    if got.count(true) == 2: sim.log_event(f.id, "%s asks for one more deed   ·   %s" % [k, words(asked(sim, f, k)[got.find(false)])])
   elif (sim.turn + i + absi(hash(k))) % 5 == 0 and far[i][0] == 0 and not open(sim, f, list[i]): list[i] = plain(sim, f, afresh(sim, f, list, i, age(k)))
  if false not in got and not sim.Faiths.sated(sim, f, k): out.append(k)
 return out

## What a great person does when they act, in full.
static func gives(sim, k):
 var n = sim.PEOPLE[k][2]
 match sim.PEOPLE[k][0]:
  "Prophet": return "Founds your religion at any city, which becomes holy, or adds a belief to it. At a city that follows your faith a later prophet makes that one holy too, up to three. If it is complete, wins a settlement over to your faith"
  "Merchant": return "Brings %d gold, or 8 wood before you have coins" % n
  "Statesman": return "+%d culture, +10 loyalty in every settlement and +10 relations with every people" % n
  "Explorer": return ("Maps the %d nearest stars and the next galaxy" if age(k) >= 12 else "Maps the land within %d tiles of every settlement in the world") % n
  "Astronaut": return "Brings %d components for your space projects" % n
  "General": return "Every fighting unit gains the XP for its next promotion"
  "Admiral": return "+25 sea power for every ship you have and will have"
  "Engineer": return "+%d industry for what your capital is building" % (2 * n)
  "Scientist": return "Completes the technology you are studying" + (" and %s more" % ["one", "two", "three", "four"][n - 2] if n > 1 else "")
 var works = sim.Treasures.works_of(k)
 return "Creates %s" % " and ".join(works) if works else "Creates a great work of art"

static func choose(sim, f, group, k):
 var why = refuse(sim, f, group, k)
 if why: return why
 if quest(f, group) == k: return ""
 if not f.has("quest"): f.quest = {}
 f.get("unsought", {}).erase(group)
 f.quest[group] = {"k": k, "turn": sim.turn, "base": {}, "steps": steps(sim, group, k)}
 f.quest[group].steps = plan(sim, f, group, k)
 # Only what was finished in order still counts when a quest is taken up again.
 var got = progress(f, group, k)
 for i in range(1, 3): if not got[i - 1]: got[i] = false
 begin(sim, f, group)
 return ""

## Nobody has to follow a quest. Steps already done are kept for the day it is taken up again.
static func drop(sim, f, group):
 var k = quest(f, group)
 if not k: return ""
 f.quest.erase(group)
 if not f.has("unsought"): f.unsought = {}
 f.unsought[group] = sim.era_of(f.age)
 sim.log_event(f.id, "The quest for %s is given up" % k)
 return k

## Whether a people without a quest should still be reminded of it: not in the era in which it gave one up.
static func wanted(sim, f, group): return not quest(f, group) and f.get("unsought", {}).get(group, -1) != sim.era_of(f.age)

## The next step starts to count today. What it asks for in turns becomes a number.
static func begin(sim, f, group):
 var q = f.quest[group]
 var i = progress(f, group, q.k).find(false)
 q.base = {}
 q.been = []
 q.since = sim.turn
 if i < 0: return
 q.steps = plan(sim, f, group, q.k)
 var part = q.steps[i].split(":")
 if part[2].ends_with("t"):
  part[2] = str(maxi(5, snappedi(int(rate(sim, f, part[1]) * int(part[2])), 5)))
  q.steps[i] = ":".join(part)
 q.base[part[1]] = done(sim, f, part[1])

## How far the open step has come: [done, asked for].
static func count(sim, f, group, code):
 var key = code.get_slice(":", 1)
 var n = int(code.get_slice(":", 2))
 var base = f.quest[group].base
 # What lies in store or already follows is counted as it stands.
 if kind(code) in ["store", "flock"]: return [clampi(done(sim, f, key), 0, n), n]
 return [clampi(done(sim, f, key) - base[key], 0, n) if base.has(key) else 0, n]

## Follow the chosen quest for one turn. Returns its name when all three steps are done.
static func follow(sim, f, group):
 var k = quest(f, group)
 if not k: return ""
 var why = refuse(sim, f, group, k)
 if why:
  if group == "relic_deeds" and not sim.legends.has(k): return ""
  f.quest.erase(group)
  sim.log_event(f.id, "The quest for %s is over   ·   %s" % [k, why])
  return ""
 var got = progress(f, group, k)
 # A quest from an older save, whose steps could be things to know or to have, starts its open step now.
 var q = f.quest[group]
 if not q.has("steps") or q.steps.any(func(c): return not c.begins_with("acts:") or kind(c) in ["learn", "worship", "hunt"]):
  q.steps = Array(steps(sim, group, k)).duplicate()
  for i in range(1, 3): if not got[i - 1]: got[i] = false
  begin(sim, f, group)
 var i = got.find(false)
 if i >= 0:
  # Nobody waits forever for a step that has stayed out of reach: after a while another takes its place.
  if sim.turn - q.get("since", sim.turn) >= 25 and count(sim, f, group, q.steps[i])[0] == 0 and not open(sim, f, q.steps[i]):
   q.steps[i] = afresh(sim, f, q.steps, i, 0, true)
   begin(sim, f, group)
   sim.log_event(f.id, "The quest for %s takes another way   ·   %s" % [k, words(q.steps[i])])
  witness(sim, f, q, q.steps[i])
  var c = count(sim, f, group, q.steps[i])
  if c[0] < c[1]:
   # A way that has closed since, such as a last coast lost, opens another.
   if not open(sim, f, q.steps[i]): begin(sim, f, group)
   return ""
  got[i] = true
  if i < 2:
   sim.log_event(f.id, "%s   ·   step %d of 3 done" % [k, i + 1])
   begin(sim, f, group)
   return ""
 f.quest.erase(group)
 return k

## Computer-led peoples choose the relic they are nearest to.
static func choose_for(sim, f, group):
 var now = f.get("quest", {}).get(group, {})
 if now and sim.turn - now.turn < 30: return
 var best = ""
 var top = -1.0
 for k in choices(sim, f, group):
  if now and k == now.k: continue
  var v = absi(hash([f.id, k, sim.turn])) % 100 / 100.0
  for code in steps(sim, group, k):
   # A people that has done a thing before is likely to do it again.
   if open(sim, f, code): v += 0.4 + 0.6 * int(done(sim, f, code.get_slice(":", 1)) > 0)
  if v > top:
   top = v
   best = k
 if best: choose(sim, f, group, best)

static func gift(f): return 40 + 25 * f.age

## Once a turn: everyone whose three deeds are done offers to join.
static func turn(sim, f):
 for k in watch(sim, f):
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
