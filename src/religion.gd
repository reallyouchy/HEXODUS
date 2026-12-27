extends RefCounted
## Religions: a symbol and name, one house of worship, one holy unit and up to five beliefs.
## The first prophet founds a faith on a belief of the first tier, and each one after adds a belief of the next.
## A people earns one prophet and one belief in each era from the Copper Age on, and two in the Space Era, so a faith can hold all five.
const LIMIT = 5
const TIERS = ["I", "II", "III", "IV", "V"]
## Default name: [icon, historical]. Invented signs invite the player to write a name of their own.
const MARKS = {
"Christianity": ["cross", true], "Islam": ["crescent", true], "Judaism": ["hexagram", true], "Hinduism": ["om", true], "Buddhism": ["dharma", true],
"Taoism": ["yinyang", true], "Shinto": ["torii", true], "Sikhism": ["khanda", true], "Jainism": ["ahimsa", true], "Zoroastrianism": ["faravahar", true],
"Kemetism": ["ankh", true], "Hellenism": ["bolt", true], "Druidry": ["triskelion", true], "Norse faith": ["hammer", true], "Tengrism": ["tengri", true],
"The Open Eye": ["eye", false], "Children of the Sun": ["sunwheel", false], "Moon Covenant": ["moons", false], "The Eternal Flame": ["flame", false], "The World Tree": ["tree", false],
"The Coiled Serpent": ["serpent", false], "The High Peak": ["peak", false], "The Star Road": ["compass", false], "The Deep Tide": ["tide", false], "The Horned Crown": ["antlers", false]}

## Effects in settlements that follow the faith (or, for sites, that hold the site). Yields are
## [food, industry, gold, science, influence x10%]. Keys: all, coast, river, hills, big (8+ residents),
## war, peace, per ([yield index, residents who follow for each +1]), with ([buildings, yield]).
## Whole-people effects: spread, preach, power, home, heal, price, zeal. Local: health, content.
const BELIEFS = {
"Stewardship": ["+2 food in faithful cities", {"all": [2, 0, 0, 0, 0]}, 1, "wheat"],
"Pilgrimage": ["+3 gold in faithful cities", {"all": [0, 0, 3, 0, 0]}, 1, "palmer"],
"Ora et labora": ["+3 industry in faithful cities", {"all": [0, 3, 0, 0, 0]}, 1, "pray"],
"River blessings": ["+4 food in faithful river cities", {"river": [4, 0, 0, 0, 0]}, 1, "canal"],
"Lord of the tides": ["+2 food and +2 gold in faithful coastal cities", {"coast": [2, 0, 2, 0, 0]}, 1, "tide"],
"High places": ["+3 industry and +10% influence beside hills", {"hills": [0, 3, 0, 0, 1]}, 1, "peak"],
"Ancestor veneration": ["+10% influence, happier residents", {"all": [0, 0, 0, 0, 1], "content": 6}, 1, "candles"],
"Ahimsa": ["+2 food and +2 science while at peace", {"peace": [2, 0, 0, 2, 0]}, 1, "ahimsa"],
"Ritual purity": ["+12 health", {"health": 12}, 1, "lotus"],
"Caravans of faith": ["Faith spreads faster. +1 gold", {"spread": 1, "all": [0, 0, 1, 0, 0]}, 1, "wagons"],
"Festival calendar": ["+1 food and +10% influence", {"all": [1, 0, 0, 0, 1]}, 1, "feast"],
"Almsgiving": ["+6 health and happier residents", {"health": 6, "content": 5}, 1, "alms"],
"Illumination": ["+1 science per follower at home", {"per": [3, 1]}, 2, "lamp"],
"Tithe": ["+1 gold for every follower at home", {"per": [2, 1]}, 2, "tithe"],
"Monastic scriptoria": ["+5 science, +4 more with a Library or School", {"all": [0, 0, 0, 5, 0], "with": [["Library", "School"], [0, 0, 0, 4, 0]]}, 2, "scrolls"],
"Divine craftsmen": ["+1 industry for every follower at home", {"per": [1, 1]}, 2, "forge"],
"Oracles and omens": ["+7 science in faithful cities", {"all": [0, 0, 0, 7, 0]}, 2, "eye"],
"Healing shrines": ["Troops recover 10 more health each turn. +8 health", {"heal": 10, "health": 8}, 2, "heal"],
"Defender of the faith": ["Troops gain +12 power on home soil", {"home": 12}, 2, "shield"],
"Missionary zeal": ["Every spread of the faith converts 3 more residents", {"preach": 3, "spread": 1}, 2, "horn"],
"Cathedral builders": ["+3 gold and +20% influence. +5 gold more with a Temple", {"all": [0, 0, 3, 0, 2], "with": [["Temple"], [0, 0, 5, 0, 0]]}, 2, "basilica"],
"Sabbath rest": ["Much happier residents, +4 science and +6 health", {"health": 6, "content": 10, "all": [0, 0, 0, 4, 0]}, 2, "moons"],
"Sacred kingship": ["+80% influence and +4 gold in faithful cities", {"all": [0, 0, 4, 0, 8]}, 3, "crown"],
"Holy war": ["+12 industry at war. Troops gain +8 power", {"war": [0, 12, 0, 0, 0], "power": 8}, 3, "sword"],
"Warrior saints": ["Holy units cost 40% less and hit much harder", {"price": 0.6, "zeal": 14, "power": 3}, 3, "halo"],
"Urban ministry": ["+12 gold and +10 science in cities of 8 or more", {"big": [0, 0, 12, 10, 0]}, 3, "forum"],
"Mystery rites": ["+10% influence for every follower at home, happier residents", {"per": [4, 1], "content": 6}, 3, "masks"],
"Mandate of Heaven": ["+6 of every yield in cities of 8 or more, and steadier rule", {"big": [6, 6, 6, 6, 2], "content": 6}, 3, "heaven"],
"Promised land": ["+8 food and +6 industry in faithful cities", {"all": [8, 6, 0, 0, 0]}, 3, "zion"],
"Pilgrim roads": ["+14 gold in faithful cities", {"all": [0, 0, 14, 0, 0]}, 4, "palmer"],
"Sacred harvest": ["+12 food in faithful cities", {"all": [12, 0, 0, 0, 0]}, 4, "wheat"],
"House of wisdom": ["+18 science with a University", {"with": [["University"], [0, 0, 0, 18, 0]]}, 4, "scrolls"],
"House of mercy": ["+20 health. Troops recover 12 more", {"health": 20, "heal": 12}, 4, "heal"],
"Soldiers of light": ["Troops gain +14 power", {"power": 14}, 4, "sword"],
"Great awakening": ["Every spread converts 8 more residents", {"preach": 8}, 4, "horn"],
"World church": ["+150% influence in faithful cities", {"all": [0, 0, 0, 0, 15]}, 5, "crown"],
"Kingdom of plenty": ["+12 food and +12 industry", {"all": [12, 12, 0, 0, 0]}, 5, "zion"],
"Cosmic order": ["+28 science in cities of 8 or more", {"big": [0, 0, 0, 28, 0]}, 5, "heaven"],
"Universal kinship": ["+20 gold, happier residents", {"all": [0, 0, 20, 0, 0], "content": 8}, 5, "alms"],
"Last crusade": ["Troops gain +20 power. Holy units cost half", {"power": 20, "price": 0.5}, 5, "halo"],
"Eternal peace": ["+12 food and +18 science while at peace", {"peace": [12, 0, 0, 18, 0]}, 5, "ahimsa"]}
## Each prophet opens the next tier.
static func tier(k): return BELIEFS[k][2] if BELIEFS.has(k) else 1
static func next_tier(f): return clampi(f.get("belief", []).size() + 1, 1, LIMIT) if f.get("faith", "") else 1
static func open_beliefs(f): return BELIEFS.keys().filter(func(k): return tier(k) == next_tier(f) and k not in f.get("belief", []))
static func complete(f): return f.get("faith", "") != "" and f.belief.size() >= LIMIT
## Nobody great is born in the Stone Age, so the last era makes up for it with a second prophet.
static func quota(sim, f): return 2 if sim.era_of(f.age) == sim.ERAS.size() - 1 else 1
## Has this era already brought its belief?
static func settled(sim, f): return f.get("belief_era", -1) == sim.era_of(f.age) and f.get("belief_now", 1) >= quota(sim, f)
## Why no prophet can add a belief now, or "".
static func closed(sim, f):
 if not f.get("faith", ""): return ""
 if complete(f): return "Your faith holds all five beliefs"
 if not settled(sim, f): return ""
 if quota(sim, f) > 1: return "This era has brought its two beliefs"
 return "This era has brought its belief. The next can come in the %s Era" % sim.ERAS[sim.era_of(f.age) + 1][0]

## How often each kind of preacher can spread the faith before its work is done.
const CHARGES = {"Missionary": 2, "Dervish": 3, "Bhikkhu": 5, "Jesuit": 3, "Inquisitor": 3, "Magus": 3, "Palmer": 3, "Prophet": 4}
static func preacher(sim, u): return u.kind == "Missionary" or UNITS.has(u.kind) or prophetic(sim, u)
static func prophetic(sim, u): return u.has("person") and sim.PEOPLE.get(u.person, [""])[0] == "Prophet"
static func charges(sim, u): return u.get("charges", CHARGES.Prophet if prophetic(sim, u) else CHARGES.get(u.kind, 1))
static func strength(sim, u, f):
 var n = 3 + wide(f, "preach") + 2 * int(u.kind == "Dervish") + sim.Gifts.rule(sim, f, "zeal")
 return n * 2 + 4 + f.age if prophetic(sim, u) else n

## Holy places of the world. Each can be raised once, like any wonder: [effect, details, icon, where].
const HOLY = {
"Göbekli Tepe": ["+3 food and +2 industry", {"all": [3, 2, 0, 0, 0]}, "gobekli", "Anatolia"],
"Oracle of Delphi": ["+5 science", {"all": [0, 0, 0, 5, 0]}, "delphi", "Greece"],
"Temple of Solomon": ["+3 gold and +30% influence", {"all": [0, 0, 3, 0, 3]}, "solomon", "Jerusalem"],
"Church of the Holy Sepulchre": ["+6 gold", {"all": [0, 0, 6, 0, 0]}, "sepulchre", "Jerusalem"],
"Great Mosque of Djenné": ["+3 gold and +3 science", {"all": [0, 0, 3, 3, 0]}, "djenne", "Mali"],
"Great Mosque of Samarra": ["+4 science and +10% influence", {"all": [0, 0, 0, 4, 1]}, "samarra", "Iraq"],
"Mahabodhi Temple": ["+3 science, happier residents", {"all": [0, 0, 0, 3, 0], "content": 8}, "mahabodhi", "Bodh Gaya"],
"Varanasi ghats": ["+3 food and +10 health. +3 gold on a river", {"all": [3, 0, 0, 0, 0], "health": 10, "river": [0, 0, 3, 0, 0]}, "ghats", "India"],
"Ise Grand Shrine": ["+40% influence", {"all": [0, 0, 0, 0, 4]}, "ise", "Japan"],
"Harmandir Sahib": ["+4 food, happier residents", {"all": [4, 0, 0, 0, 0], "content": 6}, "harmandir", "Amritsar"],
"Fire Temple of Yazd": ["+5 industry", {"all": [0, 5, 0, 0, 0]}, "yazd", "Persia"],
"Temple of Heaven": ["+4 food and +2 gold", {"all": [4, 0, 2, 0, 0]}, "heaven", "Beijing"],
"Borobudur": ["+2 food and +30% influence", {"all": [2, 0, 0, 0, 3]}, "borobudur", "Java"],
"Shwedagon Pagoda": ["+4 gold and +10% influence", {"all": [0, 0, 4, 0, 1]}, "shwedagon", "Yangon"],
"Karnak": ["+3 industry and +20% influence", {"all": [0, 3, 0, 0, 2]}, "karnak", "Egypt"],
"Newgrange": ["+4 food and +2 science beside hills, +2 food elsewhere", {"all": [2, 0, 0, 0, 0], "hills": [2, 0, 0, 2, 0]}, "newgrange", "Ireland"],
"Lalibela": ["+4 industry beside hills, +10% influence and +2 gold", {"all": [0, 0, 2, 0, 1], "hills": [0, 4, 0, 0, 0]}, "lalibela", "Ethiopia"],
"Teotihuacan": ["+4 industry and +2 food", {"all": [2, 4, 0, 0, 0]}, "teotihuacan", "Mexico"],
"Uppsala temple": ["+4 industry, troops trained by faith are +2 stronger", {"all": [0, 4, 0, 0, 0], "power": 2}, "uppsala", "Sweden"],
"Mount Athos": ["+3 science and +9 health", {"all": [0, 0, 0, 3, 0], "health": 9}, "athos", "Greece"],
"Ellora Caves": ["+3 industry and +3 science", {"all": [0, 3, 0, 3, 0]}, "ellora", "India"],
"Taputapuātea": ["+2 food. +4 food and +2 gold on the coast", {"all": [2, 0, 0, 0, 0], "coast": [4, 0, 2, 0, 0]}, "marae", "Raiatea"]}

## The house of worship a faith builds. Every faithful settlement may raise one: [effect, details, model, icon, what it is].
const SITES = {
"Church": ["+2 influence steps and +2 gold", {"all": [0, 0, 2, 0, 2]}, "Church", "cross", "A cross-shaped hall under a bell tower"],
"Mosque": ["+3 science and +1 food", {"all": [1, 0, 0, 3, 0]}, "Mosque", "crescent", "A courtyard, a dome and a tower to call from"],
"Synagogue": ["+3 science and happier residents", {"all": [0, 0, 0, 3, 0], "content": 4}, "Synagogue", "hexagram", "A house of assembly and of study"],
"Mandir": ["+3 food and +10% influence", {"all": [3, 0, 0, 0, 1]}, "Mandir", "om", "A carved tower above a small dark chamber"],
"Vihara": ["+2 science and happier residents", {"all": [0, 0, 0, 2, 0], "content": 6}, "Vihara", "dharma", "Cells for monks around a white stupa"],
"Pagoda": ["+2 food and +2 gold", {"all": [2, 0, 2, 0, 0]}, "Pagoda", "yinyang", "Roof upon roof, each a little smaller"],
"Shinto shrine": ["+30% influence", {"all": [0, 0, 0, 0, 3]}, "Shinto shrine", "torii", "A red gate, then trees, then silence"],
"Gurdwara": ["+4 food", {"all": [4, 0, 0, 0, 0]}, "Gurdwara", "khanda", "An open kitchen that feeds whoever comes"],
"Derasar": ["+3 gold and +5 health", {"all": [0, 0, 3, 0, 0], "health": 5}, "Derasar", "ahimsa", "White marble, swept before each step"],
"Fire temple": ["+3 industry", {"all": [0, 3, 0, 0, 0]}, "Fire temple", "faravahar", "A flame no one alive has seen lit"],
"Pylon temple": ["+2 industry and +10% influence", {"all": [0, 2, 0, 0, 1]}, "Pylon temple", "ankh", "Two sloping towers and a court of columns"],
"Peripteral temple": ["+3 science", {"all": [0, 0, 0, 3, 0]}, "Peripteral temple", "bolt", "Columns on every side and a god within"],
"Sacred grove": ["+2 food and +2 science", {"all": [2, 0, 0, 2, 0]}, "Sacred grove", "triskelion", "Old trees that no axe has touched"],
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
"Dervish": ["Preacher. Moves 5, spreads 3 times and converts 2 more residents", "dervish"],
"Bhikkhu": ["Preacher. Spreads the faith 5 times", "bhikkhu"],
"Jesuit": ["Preacher. Spreads 3 times. Each advances your chosen discovery", "jesuit"],
"Inquisitor": ["Preacher. Spreads 3 times and drives out rival faiths", "inquisitor"],
"Magus": ["Preacher. Spreads 3 times. Each earns 12 culture", "magus"],
"Palmer": ["Preacher. Spreads 3 times. Each earns 25 gold, or 5 wood before coinage", "palmer"]}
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

## A people earns one prophet in each era and two in the last, those waiting to be claimed among them.
static func sated(sim, f, k):
 if sim.PEOPLE[k][0] != "Prophet": return false
 if complete(f): return true
 return sim.legends.keys().filter(func(o): return sim.legends[o] == f.id and sim.PEOPLE.get(o, [""])[0] == "Prophet" and sim.era_of(sim.Greats.age(o)) == sim.era_of(f.age)).size() >= quota(sim, f)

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
 if tier(rite.belief) != 1: return "A new faith begins with a belief of the first tier"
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
 f.belief_now = f.get("belief_now", 1) + 1 if f.get("belief_era", -1) == sim.era_of(f.age) else 1
 f.belief_era = sim.era_of(f.age)
 # The founders' own settlements are the first to listen.
 for c in sim.towns(f.id): sim.spread(c, "faith", f.id, 2)
 sim.consecrate(f)
 for other in sim.players: sim.log_event(other.id, "%s founded %s" % [sim.label(f.id), f.faith])
 return ""

## Every later prophet adds a belief of the next tier.
static func reform(sim, f, belief):
 if not f.faith: return "Found a faith first"
 if closed(sim, f): return closed(sim, f)
 if not BELIEFS.has(belief): return "Choose a belief"
 if belief in f.belief: return "That belief is already held"
 if tier(belief) != next_tier(f): return "Choose a belief of tier %d" % next_tier(f)
 f.belief.append(belief)
 f.belief_now = f.get("belief_now", 1) + 1 if f.get("belief_era", -1) == sim.era_of(f.age) else 1
 f.belief_era = sim.era_of(f.age)
 sim.log_event(f.id, "%s now holds %s" % [f.faith, belief])
 return ""

static func pick_belief(sim, f):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, f.id, f.belief.size(), "belief"])
 var free = open_beliefs(f)
 return free[rng.randi() % free.size()] if free else ""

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
 var saint = prophetic(sim, u)
 if u.kind == "Inquisitor" or saint:
  for id in target.faith.keys(): if id != f.id: target.faith.erase(id)
 var left = charges(sim, u) - 1
 sim.spread(target, "faith", f.id, strength(sim, u, f) + int("Sacred site" in target.built))
 if saint:
  # A prophet's words travel on to the cities around.
  for o in sim.cities:
   if o != target and o.owner not in f.war and sim.world.near(o.at, target.at) < 5.5: sim.spread(o, "faith", f.id, 2)
 match u.kind:
  "Jesuit": if f.target and f.target not in f.tech: f.progress[f.target] = f.progress.get(f.target, 0.0) + 2.0
  "Magus": sim.honor(f, 12)
  "Palmer":
   if sim.has("Currency", f): f.stock.Gold += 25
   else: sim.gain(f, "Wood", 5)
 u.charges = left
 u.mp = 0
 sim.Gifts.event(sim, f, "convert", target)
 f.acts.preach = f.acts.get("preach", 0) + 1
 return left <= 0
