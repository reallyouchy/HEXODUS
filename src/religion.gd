extends RefCounted
## Religions: a symbol and name, one house of worship, one holy unit and up to three beliefs.
## The first prophet founds a faith. Every later prophet reforms it with one more belief.
const LIMIT = 3
## Default name: [icon, historical]. Invented signs invite the player to write a name of their own.
const MARKS = {
"Christianity": ["cross", true], "Islam": ["crescent", true], "Judaism": ["hexagram", true], "Hinduism": ["om", true], "Buddhism": ["dharma", true],
"Taoism": ["yinyang", true], "Shinto": ["torii", true], "Sikhism": ["khanda", true], "Jainism": ["ahimsa", true], "Zoroastrianism": ["faravahar", true],
"Kemetism": ["ankh", true], "Hellenism": ["bolt", true], "Druidry": ["triskelion", true], "Norse faith": ["hammer", true], "Tengrism": ["tengri", true],
"The Open Eye": ["eye", false], "Children of the Sun": ["sunwheel", false], "Moon Covenant": ["moons", false], "The Eternal Flame": ["flame", false], "The World Tree": ["tree", false],
"The Coiled Serpent": ["serpent", false], "The High Peak": ["peak", false], "The Star Road": ["compass", false], "The Deep Tide": ["tide", false], "The Horned Crown": ["antlers", false]}

## Effects in settlements that follow the faith (or, for sites, that hold the site). Yields are
## [food, industry, gold, scholarship, influence x10%]. Keys: all, coast, river, hills, big (8+ residents),
## war, peace, per ([yield index, residents who follow for each +1]), with ([buildings, yield]).
## Whole-people effects: spread, preach, power, home, heal, price, zeal. Local: housing, health, content.
const BELIEFS = {
"Stewardship": ["+3 food in faithful cities", {"all": [3, 0, 0, 0, 0]}],
"Pilgrimage": ["+4 gold in faithful cities", {"all": [0, 0, 4, 0, 0]}],
"Illumination": ["+1 scholarship per follower at home", {"per": [3, 1]}],
"Ora et labora": ["+4 industry in faithful cities", {"all": [0, 4, 0, 0, 0]}],
"Sacred kingship": ["+30% influence in faithful cities", {"all": [0, 0, 0, 0, 3]}],
"Tithe": ["+1 gold for every 2 followers at home", {"per": [2, 2]}],
"Monastic scriptoria": ["+3 scholarship, +3 more with a Library or School", {"all": [0, 0, 0, 3, 0], "with": [["Library", "School"], [0, 0, 0, 3, 0]]}],
"River blessings": ["+5 food in faithful river cities", {"river": [5, 0, 0, 0, 0]}],
"Lord of the tides": ["+3 food and +3 gold in faithful coastal cities", {"coast": [3, 0, 3, 0, 0]}],
"High places": ["+4 industry and +20% influence beside hills", {"hills": [0, 4, 0, 0, 2]}],
"Ancestor veneration": ["+20% influence, happier residents", {"all": [0, 0, 0, 0, 2], "content": 8}],
"Ahimsa": ["+3 food and +2 scholarship while at peace", {"peace": [3, 0, 0, 2, 0]}],
"Holy war": ["+5 industry at war. Troops gain +3 power", {"war": [0, 5, 0, 0, 0], "power": 3}],
"Defender of the faith": ["Troops gain +8 power on home soil", {"home": 8}],
"Almsgiving": ["+10 health and happier residents", {"health": 10, "content": 6}],
"Ritual purity": ["+15 health and +1 food", {"health": 15, "all": [1, 0, 0, 0, 0]}],
"Caravans of faith": ["Faith spreads faster. +2 gold", {"spread": 1, "all": [0, 0, 2, 0, 0]}],
"Missionary zeal": ["Preachers convert 3 more residents", {"preach": 3}],
"Cathedral builders": ["+3 more housing. +3 gold with a Temple", {"housing": 3, "with": [["Temple"], [0, 0, 3, 0, 0]]}],
"Festival calendar": ["+2 food and +20% influence", {"all": [2, 0, 0, 0, 2]}],
"Divine craftsmen": ["+1 industry for every 2 followers at home", {"per": [1, 2]}],
"Oracles and omens": ["+4 scholarship in faithful cities", {"all": [0, 0, 0, 4, 0]}],
"Warrior saints": ["Holy units cost 30% less and hit harder", {"price": 0.7, "zeal": 5}],
"Healing shrines": ["Troops recover 6 more health each turn", {"heal": 6}],
"Urban ministry": ["+5 gold and +4 scholarship in cities of 8 or more", {"big": [0, 0, 5, 4, 0]}],
"Mystery rites": ["+1 influence step for every 3 followers", {"per": [4, 3]}],
"Sabbath rest": ["+2 housing, happier residents, +2 scholarship", {"housing": 2, "content": 6, "all": [0, 0, 0, 2, 0]}],
"Mandate of Heaven": ["+3 gold, +3 industry in cities of 8 or more", {"big": [0, 3, 3, 0, 0], "content": 3}]}

## Holy places of the world. Each can be raised once, like any wonder: [effect, details, icon, where].
const HOLY = {
"Göbekli Tepe": ["+3 food and +2 industry", {"all": [3, 2, 0, 0, 0]}, "gobekli", "Anatolia"],
"Oracle of Delphi": ["+5 scholarship", {"all": [0, 0, 0, 5, 0]}, "delphi", "Greece"],
"Temple of Solomon": ["+3 gold and +30% influence", {"all": [0, 0, 3, 0, 3]}, "solomon", "Jerusalem"],
"Church of the Holy Sepulchre": ["+6 gold", {"all": [0, 0, 6, 0, 0]}, "sepulchre", "Jerusalem"],
"Great Mosque of Djenné": ["+3 gold and +3 scholarship", {"all": [0, 0, 3, 3, 0]}, "djenne", "Mali"],
"Great Mosque of Samarra": ["+4 scholarship and +10% influence", {"all": [0, 0, 0, 4, 1]}, "samarra", "Iraq"],
"Mahabodhi Temple": ["+3 scholarship, happier residents", {"all": [0, 0, 0, 3, 0], "content": 8}, "mahabodhi", "Bodh Gaya"],
"Varanasi ghats": ["+3 food and +10 health. +3 gold on a river", {"all": [3, 0, 0, 0, 0], "health": 10, "river": [0, 0, 3, 0, 0]}, "ghats", "India"],
"Ise Grand Shrine": ["+40% influence", {"all": [0, 0, 0, 0, 4]}, "ise", "Japan"],
"Harmandir Sahib": ["+4 food, happier residents", {"all": [4, 0, 0, 0, 0], "content": 6}, "harmandir", "Amritsar"],
"Fire Temple of Yazd": ["+5 industry", {"all": [0, 5, 0, 0, 0]}, "yazd", "Persia"],
"Temple of Heaven": ["+4 food and +2 gold", {"all": [4, 0, 2, 0, 0]}, "heaven", "Beijing"],
"Borobudur": ["+2 food and +30% influence", {"all": [2, 0, 0, 0, 3]}, "borobudur", "Java"],
"Shwedagon Pagoda": ["+4 gold and +10% influence", {"all": [0, 0, 4, 0, 1]}, "shwedagon", "Yangon"],
"Karnak": ["+3 industry and +20% influence", {"all": [0, 3, 0, 0, 2]}, "karnak", "Egypt"],
"Newgrange": ["+4 food and +2 scholarship beside hills, +2 food elsewhere", {"all": [2, 0, 0, 0, 0], "hills": [2, 0, 0, 2, 0]}, "newgrange", "Ireland"],
"Lalibela": ["+4 industry beside hills, +10% influence and +2 gold", {"all": [0, 0, 2, 0, 1], "hills": [0, 4, 0, 0, 0]}, "lalibela", "Ethiopia"],
"Teotihuacan": ["+4 industry and +2 food", {"all": [2, 4, 0, 0, 0]}, "teotihuacan", "Mexico"],
"Uppsala temple": ["+4 industry, troops trained by faith are +2 stronger", {"all": [0, 4, 0, 0, 0], "power": 2}, "uppsala", "Sweden"],
"Mount Athos": ["+3 scholarship and +3 housing", {"all": [0, 0, 0, 3, 0], "housing": 3}, "athos", "Greece"],
"Ellora Caves": ["+3 industry and +3 scholarship", {"all": [0, 3, 0, 3, 0]}, "ellora", "India"],
"Taputapuātea": ["+2 food. +4 food and +2 gold on the coast", {"all": [2, 0, 0, 0, 0], "coast": [4, 0, 2, 0, 0]}, "marae", "Raiatea"]}

## The house of worship a faith builds. Every faithful settlement may raise one: [effect, details, model, icon, what it is].
const SITES = {
"Church": ["+2 influence steps and +2 gold", {"all": [0, 0, 2, 0, 2]}, "Church", "cross", "A cross-shaped hall under a bell tower"],
"Mosque": ["+3 scholarship and +1 food", {"all": [1, 0, 0, 3, 0]}, "Mosque", "crescent", "A courtyard, a dome and a tower to call from"],
"Synagogue": ["+3 scholarship and happier residents", {"all": [0, 0, 0, 3, 0], "content": 4}, "Synagogue", "hexagram", "A house of assembly and of study"],
"Mandir": ["+3 food and +10% influence", {"all": [3, 0, 0, 0, 1]}, "Mandir", "om", "A carved tower above a small dark chamber"],
"Vihara": ["+2 scholarship and happier residents", {"all": [0, 0, 0, 2, 0], "content": 6}, "Vihara", "dharma", "Cells for monks around a white stupa"],
"Pagoda": ["+2 food and +2 gold", {"all": [2, 0, 2, 0, 0]}, "Pagoda", "yinyang", "Roof upon roof, each a little smaller"],
"Shinto shrine": ["+30% influence", {"all": [0, 0, 0, 0, 3]}, "Shinto shrine", "torii", "A red gate, then trees, then silence"],
"Gurdwara": ["+4 food", {"all": [4, 0, 0, 0, 0]}, "Gurdwara", "khanda", "An open kitchen that feeds whoever comes"],
"Derasar": ["+3 gold and +5 health", {"all": [0, 0, 3, 0, 0], "health": 5}, "Derasar", "ahimsa", "White marble, swept before each step"],
"Fire temple": ["+3 industry", {"all": [0, 3, 0, 0, 0]}, "Fire temple", "faravahar", "A flame no one alive has seen lit"],
"Pylon temple": ["+2 industry and +10% influence", {"all": [0, 2, 0, 0, 1]}, "Pylon temple", "ankh", "Two sloping towers and a court of columns"],
"Peripteral temple": ["+3 scholarship", {"all": [0, 0, 0, 3, 0]}, "Peripteral temple", "bolt", "Columns on every side and a god within"],
"Sacred grove": ["+2 food and +2 scholarship", {"all": [2, 0, 0, 2, 0]}, "Sacred grove", "triskelion", "Old trees that no axe has touched"],
"Hof": ["+2 industry, and holy troops are +2 stronger", {"all": [0, 2, 0, 0, 0], "power": 2}, "Hof", "hammer", "A tall timber hall with dragons on its gables"],
"Ovoo": ["+2 food and +2 industry", {"all": [2, 2, 0, 0, 0]}, "Ovoo", "tengri", "A cairn on the open steppe, tied with blue cloth"],
"Step shrine": ["+3 industry and +1 food", {"all": [1, 3, 0, 0, 0]}, "Step shrine", "sunwheel", "Steep stairs toward the sun"],
"Ahu": ["+2 food. +3 food and +1 gold on the coast", {"all": [2, 0, 0, 0, 0], "coast": [3, 0, 1, 0, 0]}, "Ahu", "tide", "A stone platform that faces the sea"],
"Stone circle": ["+3 food beside hills, +2 food elsewhere", {"all": [2, 0, 0, 0, 0], "hills": [1, 0, 0, 0, 0]}, "Stone circle", "peak", "Standing stones set to the turning year"]}
## Holy places that older campaigns built as houses of worship.
const FORMER = {"Göbekli Tepe": "Ovoo", "Oracle of Delphi": "Peripteral temple", "Temple of Solomon": "Synagogue", "Church of the Holy Sepulchre": "Church", "Great Mosque of Djenné": "Mosque", "Great Mosque of Samarra": "Mosque", "Mahabodhi Temple": "Vihara", "Varanasi ghats": "Mandir", "Ise Grand Shrine": "Shinto shrine", "Harmandir Sahib": "Gurdwara", "Fire Temple of Yazd": "Fire temple", "Temple of Heaven": "Pagoda", "Borobudur": "Vihara", "Shwedagon Pagoda": "Vihara", "Karnak": "Pylon temple", "Newgrange": "Stone circle", "Lalibela": "Church", "Teotihuacan": "Step shrine", "Uppsala temple": "Hof", "Mount Athos": "Church", "Ellora Caves": "Derasar", "Taputapuātea": "Ahu"}

## One holy unit per faith. Fighters grow with the ages; preachers replace the missionary.
const UNITS = {
"Knight Templar": ["+8 power beyond your borders", "templar"],
"Hospitaller": ["Heals nearby troops 12 a turn", "hospitaller"],
"Warrior monk": ["+35% power on hills and in woods", "monk"],
"Sōhei": ["+45% power within 2 tiles of your settlements", "sohei"],
"Ghazi": ["Each victory carries your faith to the nearest settlement", "ghazi"],
"Zealot": ["+50% power on home soil", "zealot"],
"Nihang": ["Recovers 15 extra health a turn, anywhere", "nihang"],
"Druid": ["Strikes at 2 tiles. +30% in woods. Heals nearby troops 6", "druid"],
"Dervish": ["Preacher. Moves 5 and converts 2 more residents", "dervish"],
"Bhikkhu": ["Preacher. Can preach three times", "bhikkhu"],
"Jesuit": ["Preacher. Each conversion advances your chosen discovery", "jesuit"],
"Inquisitor": ["Preacher. Drives out rival faiths before converting", "inquisitor"],
"Magus": ["Preacher. Each conversion earns 12 renown", "magus"],
"Palmer": ["Preacher. Each conversion earns 25 gold, or 5 food before coinage", "palmer"]}
const PREACHERS = ["Missionary", "Dervish", "Bhikkhu", "Jesuit", "Inquisitor", "Magus", "Palmer"]

## What computer-led peoples lean toward: [symbol, site, unit].
const HOMES = {
"Egypt": ["Kemetism", "Pylon temple", "Magus"], "Ramesside Egypt": ["Kemetism", "Pylon temple", "Magus"], "Kush": ["Kemetism", "Pylon temple", "Zealot"], "Macedon": ["Hellenism", "Peripteral temple", "Magus"],
"Athens": ["Hellenism", "Peripteral temple", "Magus"], "Sparta": ["Hellenism", "Peripteral temple", "Zealot"], "Rome": ["Hellenism", "Peripteral temple", "Palmer"], "Roman Republic": ["Hellenism", "Peripteral temple", "Palmer"],
"Mali": ["Islam", "Mosque", "Dervish"], "Ayyubids": ["Islam", "Mosque", "Ghazi"], "Ottomans": ["Islam", "Mosque", "Ghazi"], "Abbasids": ["Islam", "Mosque", "Dervish"], "Mughals": ["Islam", "Mosque", "Dervish"],
"Scythia": ["Tengrism", "Ovoo", "Magus"], "Mongolia": ["Tengrism", "Ovoo", "Magus"], "Huns": ["Tengrism", "Ovoo", "Zealot"],
"Tang": ["Taoism", "Pagoda", "Warrior monk"], "Qin": ["Taoism", "Pagoda", "Warrior monk"], "Korea": ["Buddhism", "Pagoda", "Bhikkhu"], "Japan": ["Shinto", "Shinto shrine", "Sōhei"],
"Persia": ["Zoroastrianism", "Fire temple", "Magus"], "Maurya": ["Buddhism", "Vihara", "Bhikkhu"], "Khmer": ["Hinduism", "Mandir", "Bhikkhu"], "Majapahit": ["Hinduism", "Vihara", "Bhikkhu"],
"Norse": ["Norse faith", "Hof", "Zealot"], "Iceni": ["Druidry", "Stone circle", "Druid"], "Israel": ["Judaism", "Synagogue", "Palmer"], "Aksum": ["Christianity", "Church", "Palmer"], "Byzantium": ["Christianity", "Church", "Hospitaller"],
"Franks": ["Christianity", "Church", "Knight Templar"], "France": ["Christianity", "Church", "Knight Templar"], "England": ["Christianity", "Church", "Hospitaller"],
"Castile": ["Christianity", "Church", "Inquisitor"], "Portugal": ["Christianity", "Church", "Jesuit"], "Russia": ["Christianity", "Church", "Palmer"],
"Aztec": ["Children of the Sun", "Step shrine", "Zealot"], "Maya": ["The Coiled Serpent", "Step shrine", "Magus"], "Inca": ["Children of the Sun", "Step shrine", "Palmer"],
"Hawaii": ["The Deep Tide", "Ahu", "Palmer"], "Māori": ["The Deep Tide", "Ahu", "Zealot"], "Haudenosaunee": ["The World Tree", "Sacred grove", "Palmer"],
"Comanche": ["The Star Road", "Sacred grove", "Zealot"],
"United States": ["Christianity", "Church", "Palmer"],
"Timurids": ["Islam", "Mosque", "Ghazi"],
"Austria": ["Christianity", "Church", "Jesuit"],
"Gupta": ["Hinduism", "Mandir", "Bhikkhu"],
"Chola": ["Hinduism", "Mandir", "Palmer"],
"Georgia": ["Christianity", "Church", "Hospitaller"],
"Poland": ["Christianity", "Church", "Hospitaller"],
"Songhai": ["Islam", "Mosque", "Dervish"],
"Sweden": ["Christianity", "Church", "Palmer"],
"Denmark": ["Norse faith", "Hof", "Zealot"],
"Siam": ["Buddhism", "Vihara", "Bhikkhu"],
"Holy Roman Empire": ["Christianity", "Church", "Knight Templar"],
"Hungary": ["Christianity", "Church", "Palmer"],
"Normans": ["Christianity", "Church", "Knight Templar"], "Morocco": ["Islam", "Mosque", "Ghazi"]}

static func prophet(sim, f):
 for k in f.people: if sim.PEOPLE[k][0] == "Prophet": return k
 return ""

static func holder(sim, mark):
 for f in sim.players: if f.get("faith", "") and f.get("mark", "") == mark: return f.id
 return -1

## Why a religion cannot be founded this way, or "".
static func check(sim, f, rite):
 if f.faith: return "Your people already keep a faith"
 if not MARKS.has(rite.get("mark", "")): return "Choose a symbol"
 if holder(sim, rite.mark) >= 0: return "Another people carries that symbol"
 if not str(rite.get("name", "")).strip_edges(): return "Name your religion"
 if not BELIEFS.has(rite.get("belief", "")): return "Choose a belief"
 if not SITES.has(rite.get("site", "")): return "Choose a house of worship"
 if not UNITS.has(rite.get("unit", "")): return "Choose a holy unit"
 return ""

static func found(sim, f, rite):
 var why = check(sim, f, rite)
 if why: return why
 f.faith = str(rite.name).strip_edges().left(28)
 f.mark = rite.mark
 f.site = rite.site
 f.holy = rite.unit
 f.belief = [rite.belief]
 # The founders' own settlements are the first to listen.
 for c in sim.towns(f.id): sim.spread(c, "faith", f.id, 2)
 sim.consecrate(f)
 for other in sim.players: sim.log_event(other.id, "%s founded %s" % [sim.label(f.id), f.faith])
 return ""

## A later prophet adds a belief. Past the third, the new belief takes the place of the oldest.
static func reform(sim, f, belief):
 if not f.faith: return "Found a faith first"
 if not BELIEFS.has(belief): return "Choose a belief"
 if belief in f.belief: return "That belief is already held"
 if f.belief.size() >= LIMIT: f.belief.remove_at(0)
 f.belief.append(belief)
 sim.log_event(f.id, "Reformation   ·   %s now holds %s" % [f.faith, belief])
 return ""

static func pick_belief(sim, f):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, f.id, f.belief.size(), "belief"])
 var free = BELIEFS.keys().filter(func(k): return k not in f.belief)
 return free[rng.randi() % free.size()]

static func default_rite(sim, f, belief = ""):
 var home = HOMES.get(sim.CIVS[f.civ][0], ["", "", ""])
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, f.id, "faith"])
 var mark = home[0]
 if not MARKS.has(mark) or holder(sim, mark) >= 0:
  var free = MARKS.keys().filter(func(k): return not MARKS[k][1] and holder(sim, k) < 0)
  if free.is_empty(): free = MARKS.keys().filter(func(k): return holder(sim, k) < 0)
  mark = free[rng.randi() % free.size()]
 return {"mark": mark, "name": mark, "belief": belief if belief else pick_belief(sim, f), "site": home[1] if home[1] else SITES.keys()[rng.randi() % SITES.size()], "unit": home[2] if home[2] else UNITS.keys()[rng.randi() % UNITS.size()]}

## Fill in what campaigns from before 0.17 never recorded.
static func migrate(sim, f):
 if f.get("site", "") in FORMER: f.site = FORMER[f.site]
 if f.has("mark"): return
 f.mark = ""
 f.site = ""
 f.holy = ""
 if not f.faith: return
 f.belief = f.belief.slice(0, LIMIT)
 var rite = default_rite(sim, f, "Stewardship")
 f.mark = rite.mark
 f.site = rite.site
 f.holy = rite.unit

## ---------------------------------------------------------------- effects
## Rules that apply in this settlement: the beliefs of its people's faith, its house of worship and any holy place.
static func rules(sim, c):
 if c.owner >= sim.players.size(): return []
 var f = sim.players[c.owner]
 var out = []
 if f.belief and sim.faithful(c): for k in f.belief: if BELIEFS.has(k): out.append(BELIEFS[k][1])
 if "Sacred site" in c.built and SITES.has(f.get("site", "")): out.append(SITES[f.site][1])
 for k in c.built: if HOLY.has(k): out.append(HOLY[k][1])
 return out

static func yields(sim, c):
 var out = [0, 0, 0, 0, 0]
 var f = sim.players[c.owner]
 for rule in rules(sim, c):
  for k in rule:
   var row = null
   match k:
    "all": row = rule[k]
    "coast": if sim.shore(c) >= 0: row = rule[k]
    "river": if sim.world.tiles[c.at].river >= 0: row = rule[k]
    "hills": if ([c.at] + sim.world.tiles[c.at].adj).any(func(i): return sim.world.tiles[i].kind in ["Hills", "Mountains"]): row = rule[k]
    "big": if c.pop >= 8: row = rule[k]
    "war": if f.war: row = rule[k]
    "peace": if not f.war: row = rule[k]
    "with": if rule[k][0].any(func(b): return b in c.built): row = rule[k][1]
    "per": out[rule[k][0]] += int(c.faith.get(f.id, 0) / rule[k][1])
   if row != null: for i in 5: out[i] += row[i]
 return out

static func local(sim, c, key):
 var n = 0
 for rule in rules(sim, c): n += rule.get(key, 0)
 return n

static func wide(f, key):
 var n = 0
 for k in f.get("belief", []): if BELIEFS.has(k): n += BELIEFS[k][1].get(key, 0)
 return n

static func price(f, k):
 if not UNITS.has(k): return 1.0
 var rate = 1.0 + 0.22 * f.age
 for b in f.belief: rate *= BELIEFS.get(b, ["", {}])[1].get("price", 1.0)
 return rate

## Holy fighters are taught anew in every age.
static func growth(f, k): return 4 * f.age if UNITS.has(k) and k not in PREACHERS else 0

static func power(sim, u, v):
 var f = sim.players[u.owner]
 if sim.UNITS[u.kind][2] <= 0: return v
 var t = sim.world.tiles[u.at]
 var home = t.owner == u.owner
 v += growth(f, u.kind)
 if f.belief:
  v += wide(f, "power")
  if home: v += wide(f, "home")
  if UNITS.has(u.kind): v += wide(f, "zeal")
 if SITES.has(f.get("site", "")): v += SITES[f.site][1].get("power", 0) * int(UNITS.has(u.kind))
 var woods = t.bio in sim.Warfare.WOODS
 match u.kind:
  "Knight Templar": if not home: v += 8
  "Warrior monk": if woods or t.kind == "Hills": v *= 1.35
  "Zealot": if home: v *= 1.5
  "Druid": if woods: v *= 1.3
  "Sōhei": if sim.towns(u.owner).any(func(c): return sim.world.near(c.at, u.at) < 2.2): v *= 1.45
 return v

static func victory(sim, u):
 if u.kind != "Ghazi" or not sim.players[u.owner].faith: return
 var best = null
 for c in sim.cities:
  if sim.world.near(c.at, u.at) < 5.0 and (best == null or sim.world.near(c.at, u.at) < sim.world.near(best.at, u.at)): best = c
 if best: sim.spread(best, "faith", u.owner, 3)

## Start of turn: healers, hardy orders and healing shrines.
static func mend(sim, f):
 var troops = sim.troops(f.id)
 var extra = wide(f, "heal")
 var healers = troops.filter(func(u): return u.kind in ["Hospitaller", "Druid"])
 if not extra and not healers and f.get("holy", "") != "Nihang": return
 for u in troops:
  if u.hp <= 0 or u.hp >= 100: continue
  var n = extra + 15 * int(u.kind == "Nihang")
  for h in healers:
   if sim.world.near(h.at, u.at) < 1.6: n += 12 if h.kind == "Hospitaller" else 6
  u.hp = mini(100, u.hp + n)

## What a preacher does on reaching a settlement. Returns whether the unit is spent.
static func convert(sim, u, target):
 var f = sim.players[u.owner]
 if u.kind == "Inquisitor":
  for id in target.faith.keys(): if id != f.id: target.faith.erase(id)
 sim.spread(target, "faith", f.id, 3 + int("Sacred site" in target.built) + wide(f, "preach") + 2 * int(u.kind == "Dervish"))
 match u.kind:
  "Jesuit": if f.target and f.target not in f.tech: f.progress[f.target] = f.progress.get(f.target, 0.0) + 2.0
  "Magus": sim.honor(f, 12)
  "Palmer":
   if sim.has("Currency", f): f.stock.Gold += 25
   else: f.stock.Wood += 5
 u.charges = u.get("charges", 3 if u.kind == "Bhikkhu" else 1) - 1
 u.mp = 0
 return u.charges <= 0
