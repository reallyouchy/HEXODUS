extends RefCounted
## What each leader's own unit and own building stand in for, the companies only barbarian camps can lend, and what is
## broken and waits for repair.

## A leader's own unit takes the place of the common one as soon as both could be raised.
const UNITS = {
"Medjay": "Axemen", "Immortals": "Axemen", "Nim warrior": "Spearmen", "Redum": "Spearmen", "Spartiate": "Spearmen", "Sacred Band": "Spearmen", "Gibborim": "Spearmen", "Sparabara": "Spearmen", "Impi": "Spearmen", "Sarawit": "Spearmen", "Argive hoplite": "Spearmen",
"Eagle warrior": "Stone warrior", "Holkan": "Stone warrior", "Toa": "Stone warrior", "Mohawk warrior": "Stone warrior",
"Warak'aq": "Archers", "Ta-Seti archers": "Archers", "Terracotta guard": "Archers", "Crossbowmen": "Longbowmen",
"Companion": "Horsemen", "Horse Archer": "Chariot", "Hun raider": "Chariot",
"Carbantos": "Chariot", "War cart": "Chariot", "Khepesh chariot": "Chariot",
"War elephant": "Horsemen", "Ballista elephant": "Chariot", "Ashvapati": "Chariot", "Cataphract": "Horsemen",
"Samurai": "Swordsmen", "Praetorian": "Swordsmen", "Imbangala": "Swordsmen", "Kasir guard": "Swordsmen", "Legio X Equestris": "Swordsmen", "Khevsur": "Swordsmen", "Huscarl": "Swordsmen", "Legion": "Swordsmen",
"Mandekalu": "Knights", "Paladin": "Knights", "Mamluk": "Knights", "Mansabdar": "Knights", "Bucellarii": "Mounted crossbowmen", "Conquistador": "Knights", "Qauchin": "Knights", "Winged hussar": "Knights", "Songhai lancer": "Knights", "Chang suek": "Knights", "Loricatus": "Knights", "Norman knight": "Knights",
"Keshig": "Mounted crossbowmen", "Ghulam": "Mounted crossbowmen", "Íjász": "Mounted crossbowmen",
"Llanero": "Hussars", "Cossack": "Hussars", "Dragão": "Hussars", "Comanche rider": "Hussars", "Hakkapeliitta": "Hussars",
"Janissary": "Musketeers", "Continental": "Musketeers", "Old Guard": "Musketeers", "Potsdam Giants": "Musketeers", "Grenzer": "Musketeers", "Saadi arquebusier": "Musketeers",
"Iron Brigade": "Riflemen", "Siege tower": "Battering ram", "Hwacha": "Cannon",
"Wa'a": "Galley", "Longship": "Galley", "Sangara": "Galley", "Trireme": "War galley",
"Ship of the line": "Frigate", "Jong": "Frigate", "Caravel": "Frigate", "Watergeus": "Frigate"}

## The same for buildings. The leader's own one does all that the common one does, and its own work on top.
const WORKS = {
"Nilometer": "Granary", "Terrace farm": "Granary", "Chinampa": "Granary", "Longhouse": "Granary", "Wagon ring": "Granary",
"Basilikoi": "Barracks", "Mead hall": "Barracks", "Ikanda": "Barracks", "Kilombo": "Barracks", "Exerzierhaus": "Barracks", "Syssitia": "Barracks", "Trelleborg": "Barracks",
"Caravanserai": "Market", "Forum": "Market", "Feitoria": "Market", "Registan": "Market", "Sukiennice": "Bank", "Coffee house": "Stock exchange",
"Kurgan": "Monument", "Nemeton": "Monument", "Marae": "Monument", "Sun lodge": "Monument", "Stele field": "Monument", "Candi bentar": "Monument",
"Imperial academy": "School", "Palatine school": "School", "Madrasa": "School", "Mahavihara": "School", "Hall of Worthies": "University", "Sankore hall": "University", "Land-grant college": "University",
"House of Wisdom": "Library", "Tablet house": "Library", "Royal library": "Library", "Edubba": "Library", "Imperial observatory": "Observatory",
"Heiau": "Temple", "Stupa": "Temple", "Ziggurat": "Temple", "Mortuary temple": "Temple", "Basilica": "Temple", "Misión": "Temple", "Ibadat Khana": "Temple", "Gopuram": "Temple", "Wat": "Temple",
"Pairidaeza": "Garden", "Riad": "Garden", "Külliye": "Bathhouse", "Arogyasala": "Hospital",
"Tenshu": "City walls", "Processional way": "City walls", "City of David": "City walls", "Svan tower": "City walls", "Ispán castle": "City walls", "Motte and bailey": "City walls",
"Iron forge": "Workshop", "Bruk": "Workshop", "Straight road": "Workshop", "Ger camp": "Stable", "Cothon": "Harbor", "Polder mill": "Watermill",
"Playhouse": "Theater", "Salon": "Theater", "Ballcourt": "Amphitheater", "Odeon": "Amphitheater",
"Meeting house": "Courthouse", "Rostra": "Courthouse", "Apadana": "Courthouse", "Kaiserpfalz": "Courthouse", "Hacienda": "Manor", "Hermitage": "Museum"}

## One company for each kind of barbarian camp, in the order of Clans.CLANS. Nobody trains them: camps lend them for gold.
const CAMPS = ["Ambushers", "Dagger-axemen", "Sea reavers", "Steppe raiders", "Heavy slingers", "Fire raiders", "Ambushers", "Ambushers", "Heavy slingers", "Sea reavers", "Dagger-axemen", "Sea reavers", "Sea reavers", "Steppe raiders"]
static func camp_unit(k): return k in CAMPS
static func of_camp(trait_): return CAMPS[posmod(trait_, CAMPS.size())]

## Raised by gold alone, and in no need of materials.
static func for_hire(sim, k): return k in sim.Intrigue.FLAGLESS

static func own(sim, f): return sim.CIVS[f.civ][4]
## Units that belong to one people, one faith, one city state or one camp, or to whoever pays.
static func common(sim, k): return not sim.unique_unit(k) and not sim.Faiths.UNITS.has(k) and sim.Clans.teacher(k) < 0 and not for_hire(sim, k) and not camp_unit(k)

## Whether this people raises something of its own in place of a common unit or building.
static func replaced(sim, f, k):
 var mine = own(sim, f)
 if sim.NATIONAL.has(k): return UNITS.get(k, "") != "" and UNITS.get(k) == UNITS.get(mine, "-")
 if UNITS.get(mine, "") == k: return sim.has(sim.UNITS[mine][0], f) and not sim.obsolete(mine, f)
 for n in sim.NATIONAL:
  if sim.NATIONAL[n] == sim.RULERS[sim.root(f.civ)][0] and UNITS.get(n, "") == k and UNITS.get(mine, "") != k: return sim.has(sim.UNITS[n][0], f) and not sim.obsolete(n, f)
 var work = sim.CIVS[f.civ][5]
 return WORKS.get(work, "") == k and sim.has(sim.BUILD[work][0], f)

static func stands_for(k): return UNITS.get(k, WORKS.get(k, ""))
## A common building that is part of a leader's own one here, so it is neither listed nor drawn.
static func within(c, k):
 for w in c.built: if WORKS.get(w, "") == k: return true
 return false

## Hired from a camp, a company fights as well as the times allow.
static func seasoned(sim, u, f):
 var top = sim.UNITS[u.kind][2]
 for k in sim.UNITS:
  var row = sim.UNITS[k]
  if row[7] == sim.UNITS[u.kind][7] and row[2] > top and common(sim, k) and sim.has(row[0], f): top = row[2]
 u.might = top
 return u

## ---------------------------------------------------------------- broken things
## A broken building does nothing and stands in ruins. Mending it costs half its price.
static func broken(c): return c.get("broken", [])
static func damage(sim, c, k):
 if k not in c.built or k == "Palace" or k in sim.WONDERS: return ""
 c.built.erase(k)
 c.get("desks", {}).erase(k)
 if not c.has("broken"): c.broken = []
 if k not in c.broken: c.broken.append(k)
 # What the leader's own building stood in for goes with it, and comes back with it.
 if WORKS.has(k) and WORKS[k] in c.built and not within(c, WORKS[k]): c.built.erase(WORKS[k])
 var at = c.get("sites", {}).get(k, -1)
 if at >= 0: sim.world.tiles[at].ruined = true
 sim.work_cache.clear()
 sim.shifts.clear()
 return k

## Something in this city that a blow could break: nothing holy, no wonder, and never the seat of power.
static func frail(sim, c): return c.built.filter(func(k): return k not in sim.WONDERS and k != "Palace" and not within(c, k))

static func mended(sim, c, k):
 broken(c).erase(k)
 if c.get("broken", null) == []: c.erase("broken")
 var at = c.get("sites", {}).get(k, -1)
 if at >= 0: sim.world.tiles[at].erase("ruined")

## An improvement in ruins gives nothing until it is mended.
static func wreck(sim, id):
 var t = sim.world.tiles[id]
 var k = t.improvement
 if not k: return ""
 t.improvement = ""
 t.broken = k
 sim.work_cache.clear()
 sim.shifts.clear()
 return k

## Whether this order mends something that stands broken.
static func repairs(sim, c, k):
 if "@" in k: return sim.world.tiles[sim.order_site(k)].get("broken", "") == sim.order_name(k)
 return k in broken(c)
