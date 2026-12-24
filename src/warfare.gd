extends RefCounted
## What each fighting unit is, what it wears, what it learns, and how ground shapes a battle.

## Fighting arm and armor for every combat unit. Armor turns aside that share of a blow, in percent.
const ARMS = {
"Hunter-gatherer": ["Recon", 0], "Scout": ["Recon", 0], "Ranger": ["Recon", 6],
"Stone warrior": ["Land melee", 2], "Wood spearman": ["Land ranged", 0], "Spearmen": ["Anti-cavalry", 4], "Impi": ["Anti-cavalry", 4], "Pikemen": ["Anti-cavalry", 14], "Anti-tank gun": ["Anti-cavalry", 10], "Missile team": ["Anti-cavalry", 20],
"Comanche rider": ["Light cavalry", 6], "Iron Brigade": ["Land ranged", 12], "Sparabara": ["Anti-cavalry", 18], "Qauchin": ["Heavy cavalry", 32], "Grenzer": ["Land ranged", 8], "Ashvapati": ["Heavy cavalry", 22], "Sangara": ["Light naval ranged", 10], "Khevsur": ["Land melee", 22], "Winged hussar": ["Heavy cavalry", 28], "Songhai lancer": ["Heavy cavalry", 26], "Hakkapeliitta": ["Light cavalry", 14], "Huscarl": ["Land melee", 22], "Chang suek": ["Heavy cavalry", 26], "Loricatus": ["Heavy cavalry", 38], "Íjász": ["Light cavalry", 6], "Norman knight": ["Heavy cavalry", 34],
"Continental": ["Land ranged", 8], "Paladin": ["Heavy cavalry", 36], "Mamluk": ["Light cavalry", 14], "Janissary": ["Land ranged", 10], "Mansabdar": ["Heavy cavalry", 28], "Llanero": ["Light cavalry", 8], "Cossack": ["Light cavalry", 12], "Carbantos": ["Light cavalry", 8], "Hwacha": ["Siege", 4], "Jong": ["Heavy naval ranged", 18], "Mohawk warrior": ["Land melee", 6], "Imbangala": ["Land melee", 14], "Bucellarii": ["Heavy cavalry", 26], "Potsdam Giants": ["Land ranged", 12], "Conquistador": ["Heavy cavalry", 24], "Ghulam": ["Light cavalry", 10], "Nim warrior": ["Land melee", 12], "Siege tower": ["Siege", 10], "War cart": ["Heavy cavalry", 10], "Kasir guard": ["Land melee", 18], "Ballista elephant": ["Heavy cavalry", 20], "Toa": ["Land melee", 6], "Redum": ["Anti-cavalry", 8], "Khepesh chariot": ["Light cavalry", 8], "Trireme": ["Light naval melee", 8], "Spartiate": ["Land melee", 20], "Terracotta guard": ["Land ranged", 10], "Legio X Equestris": ["Land melee", 20], "Sarawit": ["Anti-cavalry", 12], "Sacred Band": ["Land melee", 18], "Gibborim": ["Land melee", 19], "Dragão": ["Light cavalry", 12], "Hun raider": ["Light cavalry", 6], "Caravel": ["Light naval ranged", 14], "Watergeus": ["Light naval ranged", 14],
"Camel archer": ["Light cavalry", 6], "Argive hoplite": ["Anti-cavalry", 14], "Gurkha": ["Land ranged", 8], "Colorado": ["Land ranged", 14], "Saadi arquebusier": ["Land ranged", 9],
"Knight Templar": ["Heavy cavalry", 30], "Hospitaller": ["Heavy cavalry", 26], "Warrior monk": ["Land melee", 8], "Sōhei": ["Anti-cavalry", 14], "Ghazi": ["Light cavalry", 10], "Zealot": ["Land melee", 4], "Nihang": ["Land melee", 14], "Druid": ["Land ranged", 2],
"Medjay": ["Land melee", 8], "Eagle warrior": ["Land melee", 6], "Holkan": ["Land melee", 6], "Bronze Guard": ["Land melee", 16], "Immortals": ["Land melee", 12], "Samurai": ["Land melee", 20], "Legion": ["Land melee", 20], "Praetorian": ["Land melee", 24], "Infantry": ["Land melee", 16], "Mech infantry": ["Land melee", 34],
"Archers": ["Land ranged", 2], "Warak'aq": ["Land ranged", 2], "Ta-Seti archers": ["Land ranged", 2], "Crossbowmen": ["Land ranged", 8], "Musketeers": ["Land ranged", 6], "Riflemen": ["Land ranged", 8], "Old Guard": ["Land ranged", 12],
"Chariot": ["Light cavalry", 6], "Horsemen": ["Light cavalry", 6], "Horse Archer": ["Light cavalry", 4], "Keshig": ["Light cavalry", 8], "Mandekalu": ["Light cavalry", 10], "Hussars": ["Light cavalry", 8], "Helicopter": ["Light cavalry", 14],
"Companion": ["Heavy cavalry", 18], "War elephant": ["Heavy cavalry", 22], "Cataphract": ["Heavy cavalry", 30], "Knights": ["Heavy cavalry", 34], "Tank": ["Heavy cavalry", 46], "Battle tank": ["Heavy cavalry", 56],
"Catapult": ["Siege", 0], "Trebuchet": ["Siege", 0], "Cannon": ["Siege", 4], "Artillery": ["Siege", 8], "Rocket artillery": ["Siege", 14],
"Galley": ["Light naval melee", 4], "Wa'a": ["Light naval melee", 2], "Longship": ["Light naval melee", 6], "Submarine": ["Light naval ranged", 20], "Frigate": ["Light naval ranged", 12], "Destroyer": ["Light naval ranged", 28],
"Galleon": ["Heavy naval ranged", 16], "Ship of the line": ["Heavy naval ranged", 20], "Ironclad": ["Heavy naval melee", 44], "Battleship": ["Heavy naval ranged", 50],
"Air wing": ["Light air", 4], "Jet fighter": ["Light air", 10], "Drone swarm": ["Light air", 0], "Bomber": ["Heavy air", 14],
"Cruise missile": ["Ballistic", 0], "Missile": ["Ballistic", 0], "Nuclear missile": ["Ballistic", 0], "Atomic bomb": ["Ballistic", 0],
"Orbital fleet": ["Light space", 18], "Warp frigate": ["Light space", 26], "Star cruiser": ["Heavy space", 40], "Battle station": ["Heavy space", 58]}

const NOTES = {
"Recon": "Slips past enemy lines", "Land melee": "Holds ground and takes cities", "Land ranged": "Strikes without a counterblow at distance", "Light cavalry": "Ignores zones of control. Best on open ground",
"Heavy cavalry": "Heavy armor and a crushing charge on open ground", "Anti-cavalry": "+60% against cavalry and pierces armor", "Siege": "Triple damage to cities. Weak up close",
"Light naval melee": "Fast coastal raiders", "Light naval ranged": "Quick guns that hunt lone ships", "Heavy naval melee": "Armored rams", "Heavy naval ranged": "Slow, armored, and heavy against the shore",
"Light air": "Wins the sky and intercepts", "Heavy air": "Heavy payload against cities and armor", "Ballistic": "One strike, then it is spent", "Light space": "Fast orbital patrol", "Heavy space": "An armored fortress in orbit"}

const MOUNTED = ["Light cavalry", "Heavy cavalry"]
const LEVELS = [6, 16, 30, 48, 70, 96]
const WOODS = ["Forest", "Jungle", "Taiga"]

## Promotion: [arms that may take it, what it does]. Three are offered at each new level.
const TRAITS = {
"Shock": [["Land melee", "Light cavalry", "Heavy cavalry"], "+15% attack on open ground"],
"Woodcraft": [["Land melee", "Land ranged", "Recon", "Anti-cavalry"], "+20% in woods and wetlands"],
"Mountaineer": [["Land melee", "Land ranged", "Recon", "Anti-cavalry", "Siege"], "+20% fighting on or into hills"],
"Shield wall": [["Land melee", "Anti-cavalry"], "+12 armor"],
"Stormers": [["Land melee", "Siege", "Heavy naval ranged", "Heavy air"], "+25% against cities"],
"Volley": [["Land ranged", "Light naval ranged", "Heavy naval ranged", "Siege"], "+15% ranged attack"],
"Skirmishers": [["Land ranged", "Light cavalry", "Recon"], "+1 movement"],
"Longshot": [["Siege", "Land ranged"], "+1 range"],
"Barding": [["Heavy cavalry"], "+12 armor"],
"Pursuit": [["Light cavalry", "Light air", "Light naval ranged"], "+25% against the wounded"],
"Braced": [["Anti-cavalry"], "+20% defense, doubled against cavalry"],
"Boarders": [["Light naval melee", "Heavy naval melee"], "+20% attack at sea"],
"Hull plates": [["Heavy naval melee", "Heavy naval ranged", "Light naval ranged"], "+12 armor"],
"Pathfinders": [["Light naval melee", "Light naval ranged"], "+1 movement"],
"Aces": [["Light air"], "+20% against aircraft"],
"Bomb sights": [["Heavy air"], "+20% attack"],
"Drop troops": [["Light space", "Heavy space"], "+15% against ground forces"],
"Field medics": [["Recon", "Land melee", "Land ranged", "Light cavalry", "Heavy cavalry", "Anti-cavalry", "Siege", "Light naval melee", "Light naval ranged", "Heavy naval melee", "Heavy naval ranged", "Light air", "Heavy air", "Light space", "Heavy space"], "+7 healing each turn"],
"Foragers": [["Recon", "Land melee", "Land ranged", "Light cavalry", "Heavy cavalry", "Anti-cavalry", "Siege"], "Half losses without supply"]}

static func arm(kind): return ARMS.get(kind, ["", 0])[0]
static func trait_of(u, k): return k in u.get("traits", [])
static func fights(sim, u): return sim.UNITS[u.kind][2] > 0
static func armor(u):
 var a = ARMS.get(u.kind, ["", 0])[1]
 for k in ["Shield wall", "Barding", "Hull plates"]: a += 12 * int(trait_of(u, k))
 return a
static func reach(sim, u): return sim.UNITS[u.kind][3] + int(trait_of(u, "Longshot"))

## Share of a blow that lands after armor. Anti-cavalry, siege guns and bombs pierce most of it.
static func pierce(a, d):
 var bite = {"Anti-cavalry": 0.35, "Siege": 0.6, "Heavy air": 0.5, "Ballistic": 0.2, "Heavy naval ranged": 0.6, "Heavy space": 0.5}.get(arm(a.kind), 1.0)
 return 1.0 - minf(70.0, armor(d) * bite) / 100.0

## Experience needed for the next level.
static func next_level(u): return LEVELS[mini(u.rank, LEVELS.size() - 1)] + 30 * maxi(0, u.rank - LEVELS.size() + 1)
static func ready(sim, u): return fights(sim, u) and sim.UNITS[u.kind][7] != "Missile" and u.xp >= next_level(u) and offers(u) != []

static func offers(u):
 var mine = arm(u.kind)
 var list = TRAITS.keys().filter(func(k): return mine in TRAITS[k][0] and not trait_of(u, k))
 var out = []
 for n in mini(3, list.size()):
  var i = (u.uid * 7 + u.rank * 5 + n * 3) % list.size()
  out.append(list[i])
  list.remove_at(i)
 return out

static func promote(sim, u, k):
 if not ready(sim, u): return "Needs %d XP" % next_level(u)
 if k not in offers(u): return "Not offered"
 u.traits = u.get("traits", []) + [k]
 u.rank += 1
 u.hp = mini(100, u.hp + 25)
 return ""

## Enemies whose zone of control covers a tile. Land holds land and ships hold the sea.
static func zone(sim, u, id):
 var f = sim.players[u.owner]
 var wet = sim.world.waterway(id)
 for v in sim.units:
  if v.owner == u.owner or v.owner not in f.war or not sim.Siege.grips(sim, v): continue
  if (v.at == id or v.at in sim.world.tiles[id].adj) and sim.world.waterway(v.at) == wet: return true
 return not wet and sim.cities.any(func(c): return c.owner in f.war and id in sim.world.tiles[c.at].adj)

## Stepping into ground the enemy controls ends the march, except for scouts and riders, who slip past.
static func held(sim, u, _from, b):
 if arm(u.kind) in ["Light cavalry", "Recon", "Light air", "Heavy air", "Light space", "Heavy space"]: return false
 return sim.players[u.owner].war.size() > 0 and zone(sim, u, b)

## Power as it stands today: wounded units hit and hold less well.
static func strength(sim, u): return sim.power(u) * (0.7 + 0.3 * clampf(u.hp, 0, 100) / 100.0)

## Damage from one strength against another. Equals take 30; twice the strength does about 70, half about 13.
static func blow(a, d): return clampi(int(30.0 * pow(maxf(a, 1.0) / maxf(d, 1.0), 1.2)), 3, 100)

## What the defender gives back to a unit that comes close.
static func answer(sim, u, target, is_city, ours, theirs):
 if is_city: return int(blow(theirs, ours) * 0.5)
 if sim.UNITS[target.kind][2] <= 0: return 0
 return int(blow(theirs, ours) * 0.75 * pierce(target, u))

## Matchups, ground and promotions: [attack multiplier, defense multiplier, notes].
static func matchup(sim, u, target, is_city):
 var att = 1.0
 var dfn = 1.0
 var notes = []
 var mine = arm(u.kind)
 var there = sim.world.tiles[target.at]
 var open = there.kind == "Plains" and there.bio not in WOODS and there.bio not in sim.Planet.WETLANDS
 var foe = "" if is_city else arm(target.kind)
 if mine in MOUNTED and not is_city:
  if open:
   att *= 1.2
   notes.append("open ground charge +20%")
  elif there.bio in WOODS or there.bio in sim.Planet.WETLANDS or there.kind == "Hills":
   att *= 0.8
   notes.append("broken ground -20%")
 if mine in MOUNTED and is_city:
  att *= 0.75
  notes.append("cavalry against walls -25%")
 if mine == "Anti-cavalry" and foe in MOUNTED:
  att *= 1.6
  notes.append("anti-cavalry +60%")
 if foe == "Anti-cavalry" and mine in MOUNTED:
  dfn *= 1.4 + 0.2 * int(trait_of(target, "Braced"))
  notes.append("braced spears +40%")
 if mine in MOUNTED and foe in ["Land ranged", "Siege"]:
  att *= 1.25
  notes.append("runs down %s +25%%" % foe.to_lower())
 if mine == "Siege" and not is_city: att *= 0.85
 if mine == "Light air" and foe in ["Light air", "Heavy air"]: att *= 1.25
 if mine == "Heavy air" and (is_city or foe in ["Heavy cavalry", "Heavy naval ranged", "Heavy naval melee"]):
  att *= 1.35
  notes.append("heavy payload +35%")
 if mine == "Heavy naval ranged" and is_city:
  att *= 1.3
  notes.append("shore bombardment +30%")
 if trait_of(u, "Shock") and open: att *= 1.15
 if trait_of(u, "Woodcraft") and (there.bio in WOODS or there.bio in sim.Planet.WETLANDS): att *= 1.2
 if trait_of(u, "Mountaineer") and there.kind == "Hills": att *= 1.2
 if trait_of(u, "Stormers") and is_city: att *= 1.25
 if trait_of(u, "Volley"): att *= 1.15
 if trait_of(u, "Boarders"): att *= 1.2
 if trait_of(u, "Bomb sights"): att *= 1.2
 if trait_of(u, "Aces") and foe in ["Light air", "Heavy air"]: att *= 1.2
 if trait_of(u, "Drop troops") and foe not in ["Light space", "Heavy space"]: att *= 1.15
 if trait_of(u, "Pursuit") and target.hp < 60: att *= 1.25
 if not is_city:
  if trait_of(target, "Braced"): dfn *= 1.2
  if trait_of(target, "Woodcraft") and there.bio in WOODS: dfn *= 1.2
  if trait_of(target, "Mountaineer") and there.kind == "Hills": dfn *= 1.2
 return [att, dfn, notes]

## Expected result of an attack without fighting it: [damage dealt, damage taken, notes].
static func forecast(sim, u, target, is_city):
 var mods = sim.combat_mods(u, target, is_city)
 var ours = strength(sim, u) * mods[0]
 var theirs = (sim.Siege.strength(sim, target) if is_city else strength(sim, target)) * mods[1]
 var dealt = float(blow(ours, theirs))
 if is_city:
  var hit = sim.Siege.batter(sim, target, int(dealt), sim.UNITS[u.kind][7])
  dealt = hit[0] + hit[1]
 else: dealt = maxf(1.0, dealt * pierce(u, target))
 var taken = 0
 if sim.world.near(u.at, target.at) < 1.5 and sim.UNITS[u.kind][7] not in ["Missile", "Air"]: taken = answer(sim, u, target, is_city, ours, theirs)
 return [int(dealt), int(taken), mods[2]]
