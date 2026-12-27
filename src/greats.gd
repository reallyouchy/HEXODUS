extends RefCounted
## Great people and relics are quests. A people follows one great person and one relic at a time, both of its own choosing,
## and may choose the next the moment one is done. Each quest has three steps of its own, taken in order:
## the second counts only once the first is done, and the third after the second.
## Great people belong to an age and answer only in the era that age is part of (ERAS in rules.gd). Once all three steps
## are done the people may claim them, or pass them on for gold and leave them to the rest of the world.
## Every step is a deed counted from the day the step before it was finished, and one that a people has no way to take
## gives way to one that it can (plan, below).

## name: [the age they belong to, and the three deeds they ask for]. Every one is something to do from that day on, never
## something to know or to have, so nothing can be finished ahead of its turn. A "t" after a number stands for turns: so
## many turns of what the people makes on the day the step begins.
const PATH = {
"Imhotep": [3, "acts:build:3", "acts:raise Monument:1", "acts:gather:40"], "Enheduanna": [3, "acts:culture:6t", "acts:grow:4", "acts:deal:1"],
"Hatshepsut": [4, "acts:merchants:1", "acts:voyage:4", "acts:trade:3"], "Abraham": [4, "acts:settlers:1", "acts:gather:50", "acts:grow:5"],
"Zoroaster": [4, "acts:raise Temple:1", "acts:farm:3", "acts:culture:6t"], "Themistocles": [5, "acts:ships:2", "acts:voyage:6", "acts:battle:2"],
"Hannibal": [5, "acts:train:3", "acts:win:2", "acts:promote:1"], "Pythia": [5, "acts:raise Temple:1", "acts:culture:8t", "acts:deal:1"],
"Sappho": [5, "acts:voyage:3", "acts:culture:8t", "acts:grow:5"], "Laozi": [5, "acts:farm:4", "acts:chart:12", "acts:science:6t"],
"Mahavira": [5, "acts:raise Garden:1", "acts:farm:3", "acts:grow:6"], "Buddha": [5, "acts:chart:12", "acts:grow:6", "acts:culture:8t"],
"Sun Tzu": [5, "acts:chart:12", "acts:promote:1", "acts:win:2"], "Herodotus": [5, "acts:chart:20", "acts:deal:1", "acts:science:6t"],
"Homer": [5, "acts:voyage:4", "acts:battle:1", "acts:culture:7t"], "Archimedes": [5, "acts:raise Workshop:1", "acts:science:7t", "acts:build:4"],
"Zhang Qian": [5, "acts:chart:25", "acts:deal:1", "acts:route:1"], "Jesus": [5, "acts:raise Hospital:1", "acts:gather:60", "acts:grow:8"],
"Nagarjuna": [5, "acts:raise Library:1", "acts:science:6t", "acts:deal:1"], "Mani": [6, "acts:chart:20", "acts:trade:3", "acts:raise Library:1"],
"Hypatia": [6, "acts:raise Library:1", "acts:science:8t", "acts:build:4"], "Muhammad": [6, "acts:merchants:1", "acts:trade:4", "acts:raise Temple:1"],
"Li Bai": [6, "acts:chart:20", "acts:culture:8t", "acts:farm:4"], "Khalid ibn al-Walid": [6, "acts:train:4", "acts:win:3", "acts:promote:2"],
"Adi Shankara": [6, "acts:raise Temple:1", "acts:chart:18", "acts:science:7t"], "Murasaki Shikibu": [7, "acts:raise Garden:1", "acts:culture:10t", "acts:deal:1"],
"Ibn Sina": [7, "acts:raise Hospital:1", "acts:science:8t", "acts:grow:10"], "Zhang Zeduan": [7, "acts:raise Market:1", "acts:grow:10", "acts:trade:4"],
"Rumi": [7, "acts:raise Theater:1", "acts:deal:2", "acts:culture:8t"], "al-Jazari": [7, "acts:raise Watermill:1", "acts:build:6", "acts:science:7t"],
"Hildegard of Bingen": [8, "acts:raise Garden:1", "acts:culture:9t", "acts:raise Temple:1"], "Dante Alighieri": [8, "acts:science:7t", "acts:deal:1", "acts:culture:10t"],
"Marco Polo": [8, "acts:merchants:2", "acts:route:1", "acts:trade:5"], "Ibn Battuta": [8, "acts:chart:30", "acts:deal:2", "acts:trade:4"],
"Zheng He": [8, "acts:ships:3", "acts:voyage:10", "acts:deal:2"], "Kabir": [8, "acts:farm:5", "acts:trade:4", "acts:culture:8t"],
"Joan of Arc": [8, "acts:train:4", "acts:battle:3", "acts:win:3"], "Sandro Botticelli": [8, "acts:earn:6t", "acts:raise Garden:1", "acts:culture:9t"],
"Leonardo da Vinci": [8, "acts:raise Workshop:1", "acts:science:9t", "acts:project:1"], "Nanak": [8, "acts:chart:20", "acts:farm:6", "acts:grow:12"],
"Michelangelo": [8, "acts:gather:80", "acts:raise Temple:1", "acts:culture:9t"], "Yi Sun-sin": [9, "acts:ships:3", "acts:battle:3", "acts:win:2"],
"Magellan": [9, "acts:ships:2", "acts:voyage:12", "acts:chart:30"], "Martin Luther": [9, "acts:raise School:1", "acts:culture:8t", "acts:build:6"],
"Teresa of Ávila": [9, "acts:raise Hospital:1", "acts:raise Temple:1", "acts:culture:7t"], "Miguel de Cervantes": [9, "acts:battle:1", "acts:voyage:5", "acts:culture:9t"],
"William Shakespeare": [9, "acts:raise Theater:1", "acts:culture:9t", "acts:earn:6t"], "Artemisia Gentileschi": [9, "acts:earn:6t", "acts:culture:8t", "acts:deal:2"],
"Rembrandt": [9, "acts:trade:5", "acts:earn:7t", "acts:culture:9t"], "Johannes Vermeer": [9, "acts:raise Market:1", "acts:science:7t", "acts:culture:7t"],
"Isaac Newton": [9, "acts:raise Observatory:1", "acts:science:10t", "acts:raise University:1"], "Antonio Vivaldi": [9, "acts:raise Garden:1", "acts:farm:6", "acts:culture:8t"],
"Johann Sebastian Bach": [9, "acts:raise Temple:1", "acts:grow:14", "acts:culture:9t"], "Wolfgang Amadeus Mozart": [9, "acts:earn:6t", "acts:raise Theater:1", "acts:culture:8t"],
"Adam Smith": [10, "acts:raise Bank:1", "acts:trade:6", "acts:earn:10t"], "James Watt": [10, "acts:raise Workshop:1", "acts:gather:120", "acts:build:8"],
"Horatio Nelson": [10, "acts:ships:4", "acts:battle:4", "acts:win:3"], "Katsushika Hokusai": [10, "acts:voyage:8", "acts:chart:20", "acts:culture:8t"],
"Ludwig van Beethoven": [10, "acts:raise Theater:1", "acts:battle:1", "acts:culture:10t"], "Jane Austen": [10, "acts:raise School:1", "acts:grow:15", "acts:culture:8t"],
"Frédéric Chopin": [10, "acts:raise Theater:1", "acts:chart:15", "acts:culture:9t"], "Sacagawea": [10, "acts:settlers:2", "acts:chart:30", "acts:deal:2"],
"Ada Lovelace": [10, "acts:raise Factory:1", "acts:science:9t", "acts:project:2"], "Florence Nightingale": [10, "acts:raise Hospital:1", "acts:battle:2", "acts:grow:15"],
"Leo Tolstoy": [10, "acts:battle:2", "acts:farm:8", "acts:culture:9t"], "Claude Monet": [10, "acts:raise Garden:1", "acts:farm:6", "acts:culture:9t"],
"Pyotr Ilyich Tchaikovsky": [10, "acts:raise Theater:1", "acts:grow:15", "acts:culture:8t"], "Vincent van Gogh": [10, "acts:farm:10", "acts:raise Museum:1", "acts:culture:8t"],
"Nikola Tesla": [10, "acts:raise Factory:1", "acts:science:8t", "acts:build:10"], "Gustav Klimt": [10, "acts:earn:8t", "acts:raise Museum:1", "acts:culture:8t"],
"Claude Debussy": [10, "acts:voyage:8", "acts:raise Theater:1", "acts:culture:7t"], "Scott Joplin": [10, "acts:raise Theater:1", "acts:earn:7t", "acts:grow:16"],
"Marie Curie": [11, "acts:raise Laboratory:1", "acts:science:12t", "acts:raise Hospital:1"], "Mahatma Gandhi": [11, "acts:farm:8", "acts:deal:3", "acts:grow:18"],
"Roald Amundsen": [11, "acts:ships:2", "acts:voyage:10", "acts:chart:25"], "Frida Kahlo": [11, "acts:raise Museum:1", "acts:culture:10t", "acts:deal:1"],
"Nelson Mandela": [11, "acts:deal:3", "acts:raise School:1", "acts:grow:20"], "Katherine Johnson": [11, "acts:raise University:1", "acts:science:10t", "acts:project:2"],
"Yuri Gagarin": [11, "acts:train:4", "acts:science:7t", "acts:project:2"], "Valentina Tereshkova": [11, "acts:raise Factory:1", "acts:train:3", "acts:project:2"],
"Neil Armstrong": [11, "acts:science:8t", "acts:build:8", "acts:project:3"], "Mae Jemison": [11, "acts:raise Hospital:1", "acts:science:9t", "acts:project:2"],
"Ines Okafor": [12, "acts:sky probed:2", "acts:raise Laboratory:1", "acts:science:12t"], "Tomas Reyk": [12, "acts:sky places:1", "acts:raise Museum:1", "acts:culture:10t"],
"Suri Vale": [12, "acts:sky folk:3", "acts:raise Theater:1", "acts:culture:10t"], "Bao Lindqvist": [12, "acts:raise Factory:1", "acts:sky raised:3", "acts:build:10"],
"Mara Adeyemi": [12, "acts:sky lanes:1", "acts:trade:8", "acts:earn:12t"], "Brother Anselm Oyelaran": [12, "acts:sky places:1", "acts:grow:15", "acts:culture:9t"],
"The Listener of the Belt": [12, "acts:sky probed:3", "acts:science:8t", "acts:culture:8t"], "Leila Haddad": [12, "acts:sky places:1", "acts:deal:2", "acts:grow:20"],
"Commodore Wren Castellan": [12, "acts:sky fleet:2", "acts:train:4", "acts:sky raised:1"], "Yuki Marsh": [12, "acts:sky fleet:1", "acts:sky probed:4", "acts:project:2"],
"Oru-of-the-Ninth-Tide": [13, "acts:sky stars:3", "acts:raise Research lab:1", "acts:science:12t"], "Hask Tel Vennor": [13, "acts:sky folk:5", "acts:deal:2", "acts:culture:12t"],
"Quill": [13, "acts:sky stars:2", "acts:raise Theater:1", "acts:culture:11t"], "Architect Dorn Uluru": [13, "acts:sky raised:4", "acts:gather:150", "acts:build:12"],
"Zhi Marrow": [13, "acts:sky lanes:1", "acts:trade:10", "acts:earn:14t"], "Seer Amaranth": [13, "acts:sky places:1", "acts:culture:10t", "acts:sky folk:4"],
"The Pilgrim Ndiaye": [13, "acts:sky stars:3", "acts:sky places:1", "acts:culture:9t"], "Chancellor Ivo Strand": [13, "acts:deal:3", "acts:sky places:1", "acts:grow:25"],
"Fleetmother Krax": [13, "acts:sky fleet:3", "acts:train:6", "acts:sky raised:2"], "Pathfinder Senna Moreau": [13, "acts:sky fleet:1", "acts:sky stars:6", "acts:project:2"],
"The Archivist": [14, "acts:sky stars:3", "acts:science:14t", "acts:sky raised:2"], "Sorrel of Two Suns": [14, "acts:sky places:1", "acts:raise Museum:1", "acts:culture:14t"],
"Echo Nine": [14, "acts:sky folk:6", "acts:raise Broadcast tower:1", "acts:culture:14t"], "Vast Tamsin": [14, "acts:sky raised:5", "acts:gather:200", "acts:build:14"],
"The House of Osei": [14, "acts:sky lanes:2", "acts:trade:12", "acts:earn:16t"], "Last Prophet Ilhan": [14, "acts:sky places:2", "acts:culture:11t", "acts:grow:30"],
"The Quiet One": [14, "acts:sky stars:3", "acts:culture:10t", "acts:science:10t"], "Speaker Amina Rho": [14, "acts:deal:4", "acts:sky folk:6", "acts:culture:10t"],
"Lord Admiral Thessaly": [14, "acts:sky fleet:4", "acts:train:8", "acts:sky raised:2"], "Wayfarer Juno Bright": [14, "acts:sky fleet:2", "acts:sky stars:8", "acts:project:3"]}

static func age(k): return PATH[k][0] if PATH.has(k) else 0

## Is this the era they live in? Whoever is not earned before it ends is not seen again.
static func of_time(sim, f, k): return sim.era_of(age(k)) == sim.era_of(f.age)

static func codes(_sim, k): return PATH.get(k, [0, "acts:grow:4", "acts:build:4", "acts:culture:6t"]).slice(1)

## A deed in words.
static func words(code):
 var part = code.split(":")
 var n = part[2]
 var one = n == "1"
 var key = part[1]
 if key.begins_with("sky "): return "%s more" % load("res://src/heavens.gd").deed_words(key.substr(4) + ":" + n)
 if key.begins_with("raise "): return "Build a%s %s" % ["n" if key.substr(6).left(1) in "AEIOU" else "", key.substr(6).to_lower()]
 if n.ends_with("t"): return "Gain %s turns of %s" % [n.trim_suffix("t"), {"earn": "gold"}.get(key, key)]
 match key:
  "build": return "Finish %s works" % n
  "farm": return "Raise %s improvements" % n
  "gather": return "Gather materials %s times" % n
  "battle": return "Fight %s battle%s" % [n, "" if one else "s"]
  "win": return "Win %s battle%s" % [n, "" if one else "s"]
  "promote": return "Promote %s unit%s" % [n, "" if one else "s"]
  "voyage": return "Make %s voyages" % n
  "trade": return "Bring %s merchants home" % n
  "route": return "Open %s new trade route%s" % [n, "" if one else "s"]
  "deal": return "Strike %s bargain%s" % [n, "" if one else "s"]
  "chart": return "Chart %s new tiles" % n
  "preach": return "Spread your faith %s" % ("once" if one else n + " times")
  "train": return "Train %s units" % n
  "ships": return "Launch %s ships" % n
  "merchants": return "Train %s merchant%s" % [n, "" if one else "s"]
  "settlers": return "Train %s settler%s" % [n, "" if one else "s"]
  "science": return "Gain %s science" % n
  "earn": return "Put by %s gold" % n
  "culture": return "Gain %s culture" % n
  "grow": return "Gain %s residents" % n
  "project": return "Complete %s project%s" % [n, "" if one else "s"]
 return code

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
 if key.begins_with("sky "): return sim.Heavens.measure(sim, f, key.substr(4) + ":0")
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
 if sim.legends.has(k): return "%s belongs to %s" % [k, sim.label(sim.legends[k])] if sim.legends[k] >= 0 else "No longer to be had"
 if group == "relic_deeds":
  if f.age < sim.Treasures.LATER.get(k, 0): return "Comes with the %s Era" % sim.ERAS[sim.era_of(sim.Treasures.LATER[k])][0]
  if not f.get("faith", ""): return "Found a religion first"
  var seat = sim.holy_city(f.id)
  return "" if seat != null and seat.owner == f.id else "Hold your holy city first"
 if not of_time(sim, f, k): return "They belong to the %s Era" % sim.ERAS[sim.era_of(age(k))][0]
 if k in f.get("passed", []): return "You let them go"
 return "Only one prophet an era" if sim.Faiths.sated(sim, f, k) else ""

static func choices(sim, f, group):
 return (sim.PEOPLE if group == "deeds" else sim.Treasures.RELICS).keys().filter(func(k): return refuse(sim, f, group, k) == "")

## What stands in for a step that this people has no way to take: with no coast there is no voyage, with nobody met no
## bargain. Each leads on to the next until one is found that can be done.
const INSTEAD = {"raise": "build:4", "project": "build:5", "ships": "train:3", "settlers": "grow:5", "voyage": "chart:15", "chart": "science:6t", "battle": "train:3", "win": "train:4", "promote": "train:3",
"deal": "culture:6t", "merchants": "earn:6t", "trade": "earn:6t", "route": "earn:6t", "preach": "culture:6t", "sky": "science:8t", "earn": "gather:40", "science": "build:4", "culture": "grow:5", "farm": "grow:5", "grow": "gather:40", "gather": "build:4"}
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
   if not sim.has(need, f) and sim.lore.nodes[need].age > f.age + 1: return false
   return local.any(func(c): return k not in c.built and sim.Works.building_check(sim, c, k) == "")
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

static func afresh(sim, f, list, i):
 if open(sim, f, list[i]): return list[i]
 var others = []
 for j in 3: if j != i: others.append(kind(list[j]))
 var ways = []
 var way = kind(list[i])
 while INSTEAD.has(way) and INSTEAD[way] not in ways:
  ways.append(INSTEAD[way])
  way = INSTEAD[way].get_slice(":", 0)
 for w in ways + SPARE: if w.get_slice(":", 0) not in others and open(sim, f, "acts:" + w): return "acts:" + w
 return "acts:build:4"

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

## Computer-led peoples choose what they are nearest to, prophets first while their faith has room.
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
  if group == "deeds" and sim.PEOPLE[k][0] == "Prophet": v += 1.0
  if v > top:
   top = v
   best = k
 if best: choose(sim, f, group, best)

static func gift(f): return 40 + 25 * f.age

## Once a turn: follow the great person this people has chosen.
static func turn(sim, f):
 if f.id >= sim.humans: choose_for(sim, f, "deeds")
 var k = follow(sim, f, "deeds")
 if not k: return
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
