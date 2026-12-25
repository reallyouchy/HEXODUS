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
"Medjay": ["Land melee", 8], "Eagle warrior": ["Land melee", 6], "Holkan": ["Land melee", 6], "Bronze Guard": ["Land melee", 16], "Immortals": ["Land melee", 12], "Samurai": ["Land melee", 20], "Swordsmen": ["Land melee", 18], "Mercenary": ["Land melee", 14], "Soldiers of fortune": ["Land ranged", 8], "Privateer": ["Light naval ranged", 8], "Commerce raider": ["Light naval ranged", 20], "Buccaneer sloop": ["Light naval ranged", 8], "Barbary corsair": ["Light naval melee", 8], "Legion": ["Land melee", 20], "Praetorian": ["Land melee", 24], "Infantry": ["Land melee", 16], "Mech infantry": ["Land melee", 34],
"Archers": ["Land ranged", 2], "Warak'aq": ["Land ranged", 2], "Ta-Seti archers": ["Land ranged", 2], "Crossbowmen": ["Land ranged", 8], "Musketeers": ["Land ranged", 6], "Riflemen": ["Land ranged", 8], "Old Guard": ["Land ranged", 12],
"Chariot": ["Light cavalry", 6], "Horsemen": ["Light cavalry", 6], "Horse Archer": ["Light cavalry", 4], "Keshig": ["Light cavalry", 8], "Mandekalu": ["Light cavalry", 10], "Hussars": ["Light cavalry", 8], "Helicopter": ["Light cavalry", 14],
"Companion": ["Heavy cavalry", 18], "War elephant": ["Heavy cavalry", 22], "Cataphract": ["Heavy cavalry", 30], "Knights": ["Heavy cavalry", 34], "Tank": ["Heavy cavalry", 46], "Battle tank": ["Heavy cavalry", 56],
"Catapult": ["Siege", 0], "Trebuchet": ["Siege", 0], "Cannon": ["Siege", 4], "Artillery": ["Siege", 8], "Rocket artillery": ["Siege", 14],
"Galley": ["Light naval melee", 4], "Wa'a": ["Light naval melee", 2], "Longship": ["Light naval melee", 6], "Submarine": ["Light naval ranged", 20], "Frigate": ["Light naval ranged", 12], "Destroyer": ["Light naval ranged", 28],
"Galleon": ["Heavy naval ranged", 16], "Ship of the line": ["Heavy naval ranged", 20], "Ironclad": ["Heavy naval melee", 44], "Battleship": ["Heavy naval ranged", 50],
"Air wing": ["Light air", 4], "Jet fighter": ["Light air", 10], "Drone swarm": ["Light air", 0], "Bomber": ["Heavy air", 14],
"Cruise missile": ["Ballistic", 0], "Missile": ["Ballistic", 0], "Nuclear missile": ["Ballistic", 0], "Atomic bomb": ["Ballistic", 0],
"Orbital fleet": ["Light space", 18], "Warp frigate": ["Light space", 26], "Star cruiser": ["Heavy space", 40], "Battle station": ["Heavy space", 58],
"Stone throwers": ["Land ranged", 0], "Fire raiders": ["Land melee", 0], "Slingers": ["Land ranged", 0], "Ambushers": ["Land melee", 0], "Shield bearers": ["Land melee", 14], "War canoe": ["Light naval melee", 2], "Axemen": ["Land melee", 6], "Javelin throwers": ["Land ranged", 2], "Dagger-axemen": ["Anti-cavalry", 10], "Boarding galley": ["Light naval melee", 8], "Heavy slingers": ["Land ranged", 4], "Battering ram": ["Siege", 12], "Outriders": ["Light cavalry", 4], "Shieldmen": ["Land melee", 22], "Mounted crossbowmen": ["Light cavalry", 10], "Arbalest crew": ["Land ranged", 12], "Handgunners": ["Land ranged", 8], "Bombard": ["Siege", 2], "Dragoons": ["Light cavalry", 8], "Mortar crew": ["Siege", 4], "Machine gun crew": ["Land ranged", 10], "Torpedo boat": ["Light naval ranged", 6], "Mobile air defense": ["Land ranged", 18], "Marines": ["Land melee", 14], "Powered infantry": ["Land melee", 38], "Orbital interceptor": ["Light space", 12], "Escort corvette": ["Light space", 22], "Siege monitor": ["Heavy space", 40], "Phase skirmisher": ["Light space", 16], "Heavy line ship": ["Heavy space", 62]}

const NOTES = {
"Recon": "Slips past enemy lines", "Land melee": "Holds ground and takes cities", "Land ranged": "Strikes without a counterblow at distance", "Light cavalry": "Ignores zones of control. Best on open ground",
"Heavy cavalry": "Heavy armor and a crushing charge on open ground", "Anti-cavalry": "+60% against cavalry and pierces armor", "Siege": "Triple damage to cities. Weak up close",
"Light naval melee": "Fast coastal raiders", "Light naval ranged": "Quick guns that hunt lone ships", "Heavy naval melee": "Armored rams", "Heavy naval ranged": "Slow, armored, and heavy against the shore",
"Light air": "Wins the sky and intercepts", "Heavy air": "Heavy payload against cities and armor", "Ballistic": "One strike, then it is spent", "Light space": "Fast orbital patrol", "Heavy space": "An armored fortress in orbit"}

## Counsel for the common companies: when to raise one, what beats it, and why its neighbour still earns its keep.
const COUNSEL = {
"Stone throwers": ["You need cheap cover in the first turns, before anyone can shape a spear.", "Anything that reaches them: spearmen, warriors, wolves.", "Wood spearmen throw harder but need Stone Tools."],
"Fire raiders": ["A camp or village must fall quickly, above all at midnight.", "Spearmen, and archers who see them coming.", "Spearmen hold ground better. Raiders are for settlements."],
"Slingers": ["The land is open and wood is scarce.", "Horsemen, and anyone who catches them in close.", "Archers reach three tiles, and cost more."],
"Ambushers": ["The fighting is among trees, or a neighbour's road runs through them.", "Shield bearers and archers on open ground.", "Spearmen are steadier in the open and stop riders."],
"Shield bearers": ["Archers and slingers are thinning your line.", "Axemen, chariots and siege engines.", "Spearmen are cheaper and better against riders."],
"War canoe": ["You want the coast before anyone can sail.", "Archers on shore, and galleys.", "Galleys come later, hit harder and shoot."],
"Axemen": ["The enemy hides behind shields.", "Dagger-axemen by reach, archers at a distance, horsemen on open ground.", "Ambushers are cheaper, need no copper and win in woods."],
"Javelin throwers": ["Chariots, riders or elephants are coming.", "Shield bearers and archers.", "Slingers do better against foot on open ground."],
"Dagger-axemen": ["Chariots and horsemen rule the plain.", "Bronze Guard and archers.", "Bronze Guard are stronger against foot. Spearmen cost no bronze."],
"Boarding galley": ["Enemy ships must be taken, not only harassed.", "Archers and catapults ashore, and ships that keep their distance.", "Galleys shoot two tiles and cost less."],
"Heavy slingers": ["Armored foot or heavy riders lead the enemy line.", "Horsemen, and any foot that closes.", "Archers reach farther and do better against the unarmored."],
"Battering ram": ["Walls stand in the way and you can bring foot along to guard it.", "Anyone who sallies out on foot.", "Catapults strike from three tiles but move one."],
"Outriders": ["You need eyes, and something fast enough to finish the wounded.", "Pikemen, dagger-axemen, mounted crossbowmen.", "Knights hit far harder and cost iron."],
"Shieldmen": ["A pass, a bridge or a city must be held.", "Heavy slingers, crossbows and siege engines.", "Pikemen stop riders. Shieldmen stop arrows and swords."],
"Mounted crossbowmen": ["You must wear down knights or slow foot without being caught.", "Pikemen, archers in woods, musketeers.", "Outriders are cheaper and faster but must close in."],
"Arbalest crew": ["A city or a crossing needs a steady guard with reach.", "Cavalry, and trebuchets.", "Trebuchets break walls. Arbalests break men."],
"Handgunners": ["You have no iron to spare for muskets, and armor to stop.", "Hussars, and cannon.", "Musketeers are stronger and quicker but cost iron and more work."],
"Bombard": ["Great walls must come down and you can afford it.", "Cavalry, and any foot that reaches it.", "Cannon cost less and serve better in the field."],
"Dragoons": ["A gap must be filled fast, on any ground.", "Pikemen up close, massed riflemen.", "Horse alone is cheaper and better at riding men down."],
"Mortar crew": ["The enemy has dug in, or sits in a fort.", "Dragoons, hussars and ironclads.", "Bombards are better against bare walls, cannon cost less."],
"Machine gun crew": ["Foot and cavalry come at you across open ground.", "Artillery, tanks and bombers.", "Riflemen march faster and hold hills better."],
"Torpedo boat": ["Ironclads or battleships hold the sea.", "Destroyers, aircraft, and guns ashore.", "Ironclads take a beating. Torpedo boats give one."],
"Mobile air defense": ["The enemy flies. It meets aircraft and cruise missiles within three tiles.", "Tanks, and any strong foot.", "Jet fighters guard six tiles but must stay in a city."],
"Marines": ["A coast or river line must be forced.", "Tanks, and machine guns inland.", "Infantry shoot two tiles and hold home ground better."],
"Powered infantry": ["Defended cities must be taken late in the game.", "Missile teams massed, cruise missiles, craft in orbit.", "Mech infantry cost steel instead of components and shoot two tiles."],
"Orbital interceptor": ["Enemy craft circle over your land.", "Star cruisers and battle stations.", "Orbital fleets are older, a little weaker, and strike from farther."],
"Escort corvette": ["Heavy ships travel and need a screen.", "Star cruisers, siege monitors.", "Warp frigates strike harder alone."],
"Siege monitor": ["A world or a fortress must be reduced from orbit.", "Phase skirmishers, escort corvettes in number.", "Battle stations are stronger all round and cost far more."],
"Phase skirmisher": ["Slow heavy ships must be picked apart.", "Battle stations, and fleets that keep together.", "Heavy line ships win a straight fight."],
"Heavy line ship": ["One blow must decide a war between worlds.", "Several phase skirmishers, siege monitors at range.", "Battle stations reach farther and cost less, but hardly move."]}

const MOUNTED = ["Light cavalry", "Heavy cavalry"]
const LEVELS = [6, 16, 30, 48, 70, 96]
const WOODS = ["Forest", "Jungle", "Taiga"]

## Promotion: [arms that may take it, what it does]. Three are offered at each new level.
const Gifts = preload("res://src/gifts.gd")

static func arm(kind): return ARMS.get(kind, ["", 0])[0]
static func trait_of(u, k): return k in u.get("traits", [])
static func fights(sim, u): return sim.UNITS[u.kind][2] > 0
static func armor(u):
 var a = ARMS.get(u.kind, ["", 0])[1]
 return a
static func reach(sim, u): return sim.UNITS[u.kind][3] + Gifts.trained(u, "range")

## Share of a blow that lands after armor. Anti-cavalry, siege guns and bombs pierce most of it.
static func pierce(a, d):
 var bite = {"Anti-cavalry": 0.35, "Siege": 0.6, "Heavy air": 0.5, "Ballistic": 0.2, "Heavy naval ranged": 0.6, "Heavy space": 0.5}.get(arm(a.kind), 1.0)
 return 1.0 - minf(70.0, armor(d) * bite) / 100.0

## Experience needed for the next level.
static func next_level(u): return LEVELS[mini(u.rank, LEVELS.size() - 1)] + 30 * maxi(0, u.rank - LEVELS.size() + 1)
static func ready(sim, u): return fights(sim, u) and sim.UNITS[u.kind][7] != "Missile" and u.xp >= next_level(u) and offers(sim, u) != []

static func offers(sim, u):
 var all = Gifts.Data.PROMOTIONS
 var list = all.keys().filter(func(k): return all[k][0].any(func(g): return Gifts.group(sim, u.kind, "all" if g == "any" else g)) and not trait_of(u, k))
 var out = []
 for n in mini(3, list.size()):
  var i = (u.uid * 7 + u.rank * 5 + n * 3) % list.size()
  out.append(list[i])
  list.remove_at(i)
 return out

static func promote(sim, u, k):
 if not ready(sim, u): return "Needs %d XP" % next_level(u)
 if k not in offers(sim, u): return "Not offered"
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
  dfn *= 1.4
  notes.append("braced spears +40%")
 if mine in MOUNTED and foe in ["Land ranged", "Siege"]:
  att *= 1.25
  notes.append("runs down %s +25%%" % foe.to_lower())
 if mine == "Siege" and not is_city: att *= 0.85
 if mine == "Light air" and foe in ["Light air", "Heavy air"]: att *= 1.25
 if u.kind in sim.Strike.FLAK and not is_city and (target.kind == "Helicopter" or sim.UNITS[target.kind][7] == "Air"):
  att *= 1.6
  notes.append("air defense +60%")
 if mine == "Heavy air" and (is_city or foe in ["Heavy cavalry", "Heavy naval ranged", "Heavy naval melee"]):
  att *= 1.35
  notes.append("heavy payload +35%")
 if mine == "Heavy naval ranged" and is_city:
  att *= 1.3
  notes.append("shore bombardment +30%")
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
