extends RefCounted
## Great people and relics are quests. A people follows one great person and one relic at a time, both of its own choosing,
## and may choose the next the moment one is done. Each quest has three steps of its own, taken in order:
## the second counts only once the first is done, and the third after the second.
## Great people belong to an age and answer only in the era that age is part of (ERAS in rules.gd). Once all three steps
## are done the people may claim them, or pass them on for gold and leave them to the rest of the world.
## Every step is still to do when its turn comes. Whatever a people has done already gives way to more of the same kind
## (plan, below), and steps that begin with "acts" count from the day the step before them was finished.

## name: [the age they belong to, second deed, third deed]. The first deed is written in rules.gd.
const PATH = {
"Themistocles": [5, "coast:1", "acts:battle:2"], "Hannibal": [5, "army:5", "acts:win:3"], "Khalid ibn al-Walid": [6, "tech:Stirrup", "acts:win:4"], "al-Jazari": [7, "tech:Compass", "acts:build:5"],
"Marco Polo": [8, "met:4", "acts:route:2"], "Yi Sun-sin": [9, "coast:2", "acts:voyage:8"], "James Watt": [10, "build:Workshop", "acts:build:6"], "Horatio Nelson": [10, "win:6", "acts:battle:5"],
"Sacagawea": [10, "seen:45", "acts:chart:60"], "Roald Amundsen": [11, "seen:70", "acts:chart:90"], "Nelson Mandela": [11, "peace:1", "acts:deal:3"], "Neil Armstrong": [11, "tech:Rocketry", "acts:project:2"], "Mae Jemison": [11, "project:Spacewalk", "acts:learn:3"],
"Imhotep": [3, "build:Workshop", "acts:build:4"], "Enheduanna": [3, "acts:worship:1", "influence:12"], "Hatshepsut": [4, "gold:40", "acts:voyage:4"], "Abraham": [4, "tech:Laws", "acts:gather:12"],
"Zoroaster": [4, "tech:Hierarchy", "acts:worship:2"], "Pythia": [5, "tech:Drama", "acts:worship:3"], "Sappho": [5, "tech:Literature", "acts:culture:15"],
"Laozi": [5, "tech:Writing", "acts:farm:4"], "Mahavira": [5, "build:Garden", "acts:grow:6"], "Buddha": [5, "tech:Philosophy", "acts:preach:1"], "Sun Tzu": [5, "army:4", "acts:train:3"],
"Herodotus": [5, "met:3", "acts:battle:2"], "Homer": [5, "win:1", "acts:voyage:3"], "Archimedes": [5, "coast:1", "acts:learn:2"], "Zhang Qian": [5, "seen:12", "acts:chart:40"],
"Jesus": [5, "towns:4", "acts:grow:8"], "Nagarjuna": [5, "tech:Philosophy", "acts:learn:3"], "Mani": [6, "met:3", "acts:trade:2"], "Hypatia": [6, "tech:Algebra", "acts:learn:2"],
"Muhammad": [6, "tech:Theology", "acts:trade:3"], "Li Bai": [6, "tech:Paper", "acts:culture:30"], "Adi Shankara": [6, "build:Temple", "acts:preach:2"], "Murasaki Shikibu": [7, "tech:Paper", "acts:culture:40"],
"Ibn Sina": [7, "tech:Alchemy", "acts:grow:10"], "Zhang Zeduan": [7, "tech:Paper", "acts:build:4"], "Hildegard of Bingen": [8, "build:Temple", "acts:worship:4"], "Rumi": [7, "tech:Paper", "acts:deal:2"], "Dante Alighieri": [8, "tech:Banking", "acts:culture:50"],
"Ibn Battuta": [8, "met:4", "acts:chart:50"], "Zheng He": [8, "tech:Compass", "acts:voyage:10"], "Kabir": [8, "tech:Printing Press", "acts:trade:4"], "Joan of Arc": [8, "army:6", "acts:win:3"],
"Sandro Botticelli": [8, "gold:150", "acts:culture:60"], "Leonardo da Vinci": [8, "tech:Anatomy", "acts:learn:3"], "Nanak": [8, "towns:5", "acts:farm:6"], "Michelangelo": [8, "build:Temple", "acts:build:5"],
"Magellan": [9, "coast:2", "acts:voyage:12"], "Martin Luther": [9, "build:Temple", "acts:preach:3"], "Teresa of Ávila": [9, "build:Temple", "acts:worship:4"], "Miguel de Cervantes": [9, "acts:win:2", "acts:battle:4"],
"William Shakespeare": [9, "acts:deal:3", "acts:culture:80"], "Artemisia Gentileschi": [9, "acts:win:3", "acts:culture:70"], "Rembrandt": [9, "gold:250", "acts:trade:5"], "Johannes Vermeer": [9, "tech:Classical Physics", "acts:learn:2"],
"Isaac Newton": [9, "build:University", "acts:learn:3"], "Antonio Vivaldi": [9, "acts:culture:75", "acts:farm:6"], "Johann Sebastian Bach": [9, "build:Temple", "acts:worship:5"], "Adam Smith": [10, "route:4", "acts:route:3"],
"Wolfgang Amadeus Mozart": [9, "build:Theater", "acts:culture:90"], "Katsushika Hokusai": [10, "coast:2", "acts:voyage:8"], "Ludwig van Beethoven": [10, "build:Theater", "acts:win:3"], "Jane Austen": [10, "tech:Newspapers", "acts:grow:12"],
"Frédéric Chopin": [10, "build:Theater", "acts:culture:100"], "Ada Lovelace": [10, "build:University", "acts:learn:3"], "Florence Nightingale": [10, "build:Hospital", "acts:battle:3"], "Leo Tolstoy": [10, "win:4", "acts:battle:6"],
"Claude Monet": [10, "build:Garden", "acts:farm:8"], "Pyotr Ilyich Tchaikovsky": [10, "build:Theater", "acts:worship:5"], "Vincent van Gogh": [10, "build:Museum", "acts:farm:12"], "Nikola Tesla": [10, "build:Factory", "acts:build:8"],
"Gustav Klimt": [10, "gold:600", "acts:trade:6"], "Claude Debussy": [10, "coast:2", "acts:voyage:6"], "Scott Joplin": [10, "build:Theater", "acts:grow:15"], "Marie Curie": [11, "build:Laboratory", "acts:learn:4"],
"Mahatma Gandhi": [11, "peace:1", "acts:farm:8"], "Frida Kahlo": [11, "tech:Television", "acts:culture:140"], "Katherine Johnson": [11, "build:University", "acts:project:1"], "Yuri Gagarin": [11, "tech:Rocketry", "acts:train:4"],
"Valentina Tereshkova": [11, "project:Spacewalk", "acts:learn:2"],
# From here on, deeds that begin with "sky" are counted beyond the home world, in heavens.gd.
"Ines Okafor": [12, "tech:Engineered Biospheres", "acts:learn:3"],
"Tomas Reyk": [12, "sky:folk:4", "acts:culture:160"],
"Suri Vale": [12, "influence:300", "acts:culture:180"],
"Bao Lindqvist": [12, "sky:kind:Orbital shipyard", "acts:build:8"],
"Mara Adeyemi": [12, "gold:600", "acts:trade:8"],
"Brother Anselm Oyelaran": [12, "sky:raised:3", "acts:preach:3"],
"The Listener of the Belt": [12, "sky:kind:Orbital sanctum", "acts:worship:6"],
"Leila Haddad": [12, "sky:places:3", "acts:grow:20"],
"Commodore Wren Castellan": [12, "sky:kind:Orbital battery", "acts:train:5"],
"Yuki Marsh": [12, "sky:fleet:2", "acts:project:2"],
"Oru-of-the-Ninth-Tide": [13, "sky:contacts:1", "acts:learn:3"],
"Hask Tel Vennor": [13, "sky:works:10", "acts:culture:220"],
"Quill": [13, "sky:folk:20", "acts:worship:6"],
"Architect Dorn Uluru": [13, "sky:kind:Relay", "acts:build:10"],
"Zhi Marrow": [13, "gold:1500", "acts:deal:4"],
"Seer Amaranth": [13, "beliefs:1", "acts:worship:5"],
"The Pilgrim Ndiaye": [13, "sky:stars:20", "acts:preach:4"],
"Chancellor Ivo Strand": [13, "sky:claims:4", "acts:deal:3"],
"Fleetmother Krax": [13, "sky:claims:4", "acts:train:6"],
"Pathfinder Senna Moreau": [13, "sky:kind:Relay", "acts:project:2"],
"The Archivist": [14, "sky:kind:Filament gate", "acts:learn:3"],
"Sorrel of Two Suns": [14, "sky:charted:2", "acts:culture:300"],
"Echo Nine": [14, "sky:sway:60", "acts:culture:350"],
"Vast Tamsin": [14, "sky:kind:Filament gate", "acts:build:12"],
"The House of Osei": [14, "gold:4000", "acts:trade:10"],
"Last Prophet Ilhan": [14, "sky:souls:8", "acts:preach:4"],
"The Quiet One": [14, "sky:charted:2", "acts:worship:8"],
"Speaker Amina Rho": [14, "sky:sway:80", "acts:deal:5"],
"Lord Admiral Thessaly": [14, "sky:kind:Galactic shipyard", "acts:train:8"],
"Wayfarer Juno Bright": [14, "sky:stars:40", "acts:project:3"]}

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
  "beliefs": return "Hold %s belief%s" % [n, "" if n == "1" else "s"]
  "acts":
   var one = n == "1"
   match part[1]:
    "build": return "Finish %s works" % n
    "farm": return "Raise %s improvements" % n
    "gather": return "Gather materials %s times" % n
    "hunt": return "Bring home game %s times" % n
    "battle": return "Fight %s battles" % n
    "win": return "Win %s battles" % n
    "voyage": return "Make %s voyages" % n
    "worship": return "Hold %s ceremon%s" % [n, "y" if one else "ies"]
    "trade": return "Bring %s merchants home" % n
    "route": return "Open %s new trade routes" % n
    "deal": return "Strike %s bargains with other peoples" % n
    "learn": return "Make %s discoveries" % n
    "chart": return "Chart %s new tiles" % n
    "preach": return "Spread your faith %s" % ("once" if one else n + " times")
    "train": return "Train %s units" % n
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
 match key:
  "win": return f.victories
  "learn": return f.tech.size()
  "chart": return f.seen.size()
  "culture": return int(f.get("heritage", 0.0))
  "grow": return sim.towns(f.id).reduce(func(s, c): return s + c.pop, 0)
 return f.get("acts", {}).get(key, 0)

static func steps(sim, group, k): return codes(sim, k) if group == "deeds" else sim.Treasures.RELICS[k]
static func quest(f, group): return f.get("quest", {}).get(group, {}).get("k", "")

## Can this quest be chosen? The reason why not, or "".
static func refuse(sim, f, group, k):
 if sim.legends.has(k): return "%s belongs to %s" % [k, sim.label(sim.legends[k])] if sim.legends[k] >= 0 else "No longer to be had"
 if group == "relic_deeds":
  if not f.get("faith", ""): return "Found a religion first"
  var seat = sim.holy_city(f.id)
  return "" if seat != null and seat.owner == f.id else "Hold your holy city first"
 if not of_time(sim, f, k): return "They belong to the %s Era" % sim.ERAS[sim.era_of(age(k))][0]
 if k in f.get("passed", []): return "You let them go"
 return ("Only one prophet an era" if sim.Faiths.quota(sim, f) == 1 else "No more than two prophets in this era") if sim.Faiths.sated(sim, f, k) else ""

static func choices(sim, f, group):
 return (sim.PEOPLE if group == "deeds" else sim.Treasures.RELICS).keys().filter(func(k): return refuse(sim, f, group, k) == "")

## What stands in for a step that is done before its turn: more of the same kind, counted from now.
const INSTEAD = {"tech": "learn:2", "build": "build:2", "unit": "train:2", "route": "route:1", "influence": "culture:30", "win": "win:2", "pop": "grow:5", "towns": "grow:7", "people": "grow:8",
"gold": "trade:2", "army": "train:3", "met": "deal:2", "coast": "voyage:4", "seen": "chart:25", "wonders": "build:4", "peace": "deal:1", "govern": "learn:1", "health": "build:3", "holy": "worship:1",
"beliefs": "worship:2", "devout": "preach:2", "faithful": "preach:3", "temples": "worship:3", "converts": "preach:4", "lanes": "route:2", "project": "project:1", "sky": "learn:3"}
const SPARE = ["learn:2", "gather:6", "grow:4", "farm:3", "build:3", "train:2", "trade:2"]

## The three steps as this people would have to take them from today, the finished ones left as they were.
static func plan(sim, f, group, k):
 var now = f.get("quest", {}).get(group, {})
 var list = Array(now.steps if now.get("k", "") == k and now.has("steps") else steps(sim, group, k)).duplicate()
 if not is_same(f, sim.p) or sim.legends.has(k): return list
 var got = peek(f, group, k)
 var local = sim.towns(f.id)
 var buildings = []
 for c in local: buildings.append_array(c.built)
 for i in range(maxi(0, got.find(false)) if false in got else 3, 3): list[i] = afresh(sim, list, i, local, buildings)
 return list

static func afresh(sim, list, i, local, buildings):
 var code = list[i]
 if code.begins_with("acts:") or not sim.earned(code, local, buildings): return code
 var others = list.filter(func(c): return c != code).map(func(c): return c.get_slice(":", 1) if c.begins_with("acts:") else "")
 for way in [INSTEAD.get(code.get_slice(":", 0), "learn:2")] + SPARE: if way.get_slice(":", 0) not in others: return "acts:" + way
 return code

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

## The next step starts to count today.
static func begin(sim, f, group):
 var q = f.quest[group]
 var i = progress(f, group, q.k).find(false)
 q.base = {}
 if i < 0: return
 if is_same(f, sim.p): q.steps = plan(sim, f, group, q.k)
 var code = q.steps[i]
 if code.begins_with("acts:"): q.base[code.get_slice(":", 1)] = done(sim, f, code.get_slice(":", 1))

## How far a counted step has come: [done, asked for], or nothing for a step that is simply true or not.
static func count(sim, f, group, code):
 if not code.begins_with("acts:"): return []
 var key = code.get_slice(":", 1)
 var n = int(code.get_slice(":", 2))
 var base = f.quest[group].base
 return [clampi(done(sim, f, key) - base[key], 0, n) if base.has(key) else 0, n]

## Follow the chosen quest for one turn. Returns its name when all three steps are done.
static func follow(sim, f, group, local, buildings):
 var k = quest(f, group)
 if not k: return ""
 var why = refuse(sim, f, group, k)
 if why:
  if group == "relic_deeds" and not sim.legends.has(k): return ""
  f.quest.erase(group)
  sim.log_event(f.id, "The quest for %s is over   ·   %s" % [k, why])
  return ""
 var got = progress(f, group, k)
 # A quest from an older save starts its open step now.
 if not f.quest[group].has("steps"):
  f.quest[group].steps = Array(steps(sim, group, k)).duplicate()
  for i in range(1, 3): if not got[i - 1]: got[i] = false
  begin(sim, f, group)
 var i = got.find(false)
 if i >= 0:
  var code = f.quest[group].steps[i]
  var c = count(sim, f, group, code)
  if c[0] < c[1] if c else not sim.earned(code, local, buildings): return ""
  got[i] = true
  if i < 2:
   sim.log_event(f.id, "%s   ·   step %d of 3 done" % [k, i + 1])
   begin(sim, f, group)
   return ""
 f.quest.erase(group)
 return k

## Computer-led peoples choose what they are nearest to, prophets first while their faith has room.
static func choose_for(sim, f, group, local, buildings):
 var now = f.get("quest", {}).get(group, {})
 if now and sim.turn - now.turn < 30: return
 var best = ""
 var top = -1.0
 for k in choices(sim, f, group):
  if now and k == now.k: continue
  var v = absi(hash([f.id, k, sim.turn])) % 100 / 100.0
  for code in steps(sim, group, k):
   # A people that has done a thing before is likely to do it again.
   if code.begins_with("acts:"): v += 0.8 * int(f.get("acts", {}).get(code.get_slice(":", 1), int(code.get_slice(":", 1) in ["win", "learn", "chart", "culture", "grow"])) > 0)
   elif sim.earned(code, local, buildings): v += 1.0
  if group == "deeds" and sim.PEOPLE[k][0] == "Prophet": v += 1.0
  if v > top:
   top = v
   best = k
 if best: choose(sim, f, group, best)

static func gift(f): return 40 + 25 * f.age

## Once a turn: follow the great person this people has chosen.
static func turn(sim, f, local, buildings):
 if f.id >= sim.humans: choose_for(sim, f, "deeds", local, buildings)
 var k = follow(sim, f, "deeds", local, buildings)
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
