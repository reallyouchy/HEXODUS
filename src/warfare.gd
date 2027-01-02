extends RefCounted
## What each fighting unit is, what it wears, what it learns, and how ground shapes a battle.

## Fighting arm and armor for every combat unit. Armor turns aside that share of a blow, in percent.
const ARMS = {
"Filament runner": ["Medium space", 18], "Void dreadnought": ["Siege space", 40],
"Composite bowmen": ["Ranged", 4], "Mounted archers": ["Light cavalry", 6], "Greatswordsmen": ["Melee", 22], "Cuirassiers": ["Heavy cavalry", 26], "Armored car": ["Light cavalry", 20], "Mounted scouts": ["Scouts", 0], "Motorized scouts": ["Scouts", 8], "Field cannon": ["Siege", 4],
"Bireme": ["Light naval", 6], "Trireme": ["Heavy naval", 12], "Quinquereme": ["Heavy naval", 16], "Caravel": ["Light naval", 10], "Heavy cruiser": ["Heavy naval", 42], "Hydrofoil corvette": ["Light naval", 24], "Phase cutter": ["Light naval", 32],
"Nuclear submarine": ["Submarine", 20], "Abyss hunter": ["Submarine", 28], "Aircraft carrier": ["Carrier", 20], "Supercarrier": ["Carrier", 26], "Swarm carrier": ["Carrier", 30], "Grav carrier": ["Carrier", 34], "Phase carrier": ["Carrier", 38], "Stealth bomber": ["Heavy aircraft", 16],
"Standard bearers": ["Support", 8], "Field surgeons": ["Support", 2], "Combat medics": ["Support", 6], "Medevac crew": ["Support", 8], "Nanite medics": ["Support", 20], "Star surgeons": ["Support", 24], "Void menders": ["Support", 28],
"Axemen": ["Melee", 6], "Line infantry": ["Melee", 8], "Pike and shot": ["Anti-cavalry", 16], 
"Kinetic lance": ["Weapons", 0], "Plasma torpedo": ["Weapons", 0], "Singularity missile": ["Weapons", 0],
"Explorer": ["Scouts", 0], "Recon drones": ["Scouts", 10], "Carrack": ["Heavy naval", 18], 
"Railgun team": ["Ranged", 24], "Plasma lancers": ["Anti-cavalry", 28], "Hoverbikes": ["Light cavalry", 18], "Nanite tank": ["Heavy cavalry", 46], "Plasma artillery": ["Siege", 16], "Hunter submersible": ["Submarine", 22],
"Arsenal ship": ["Heavy naval", 38], "Swarm fighter": ["Light aircraft", 14], "Stratospheric bomber": ["Heavy aircraft", 18],
"Hunter-gatherer": ["Scouts", 0], "Scout": ["Scouts", 0], "Ranger": ["Scouts", 6],
"Stone warrior": ["Melee", 2], "Spear thrower": ["Ranged", 0], "Spearmen": ["Anti-cavalry", 4], "Impi": ["Anti-cavalry", 4], "Pikemen": ["Anti-cavalry", 14], "Anti-tank gun": ["Anti-cavalry", 10], "Missile team": ["Anti-cavalry", 20],
"Comanche rider": ["Heavy cavalry", 6], "Iron Brigade": ["Ranged", 12], "Sparabara": ["Anti-cavalry", 18], "Qauchin": ["Heavy cavalry", 32], "Grenzer": ["Ranged", 8], "Ashvapati": ["Light cavalry", 22], "Sangara": ["Light naval", 10], "Khevsur": ["Melee", 22], "Winged hussar": ["Heavy cavalry", 28], "Songhai lancer": ["Heavy cavalry", 26], "Hakkapeliitta": ["Heavy cavalry", 14], "Huscarl": ["Melee", 22], "Chang suek": ["Heavy cavalry", 26], "Loricatus": ["Heavy cavalry", 38], "Íjász": ["Light cavalry", 6], "Norman knight": ["Heavy cavalry", 34],
"Continental": ["Ranged", 8], "Paladin": ["Heavy cavalry", 36], "Mamluk": ["Heavy cavalry", 14], "Janissary": ["Ranged", 10], "Mansabdar": ["Heavy cavalry", 28], "Llanero": ["Heavy cavalry", 8], "Cossack": ["Heavy cavalry", 12], "Carbantos": ["Light cavalry", 8], "Hwacha": ["Siege", 4], "Jong": ["Light naval", 18], "Mohawk warrior": ["Melee", 6], "Imbangala": ["Melee", 14], "Bucellarii": ["Light cavalry", 26], "Potsdam Giants": ["Ranged", 12], "Conquistador": ["Heavy cavalry", 24], "Ghulam": ["Light cavalry", 10], "Nim warrior": ["Anti-cavalry", 12], "Siege tower": ["Siege", 10], "War cart": ["Light cavalry", 10], "Kasir guard": ["Melee", 18], "Ballista elephant": ["Light cavalry", 20], "Toa": ["Melee", 6], "Redum": ["Anti-cavalry", 8], "Khepesh chariot": ["Light cavalry", 8], "Paralos": ["Heavy naval", 8], "Spartiate": ["Anti-cavalry", 20], "Terracotta guard": ["Ranged", 10], "Legio X Equestris": ["Melee", 20], "Sarawit": ["Anti-cavalry", 12], "Gibborim": ["Anti-cavalry", 19], "Dragão": ["Heavy cavalry", 12], "Hun raider": ["Light cavalry", 6], "Caravela redonda": ["Light naval", 14], "Watergeus": ["Light naval", 14],
"Camel archer": ["Light cavalry", 6], "Argive hoplite": ["Anti-cavalry", 14], "Gurkha": ["Ranged", 8], "Colorado": ["Ranged", 14], "Saadi arquebusier": ["Ranged", 9],
"Knight Templar": ["Heavy cavalry", 30], "Hospitaller": ["Heavy cavalry", 26], "Warrior monk": ["Melee", 8], "Sōhei": ["Anti-cavalry", 14], "Ghazi": ["Heavy cavalry", 10], "Zealot": ["Melee", 4], "Nihang": ["Melee", 14], "Druid": ["Ranged", 2],
"Medjay": ["Melee", 8], "Eagle warrior": ["Melee", 6], "Holkan": ["Melee", 6], "Immortals": ["Melee", 12], "Samurai": ["Melee", 20], "Swordsmen": ["Melee", 18], "Mercenary": ["Melee", 14], "Soldiers of fortune": ["Ranged", 8], "Privateer": ["Light naval", 8], "Commerce raider": ["Light naval", 20], "Buccaneer sloop": ["Light naval", 8], "Barbary corsair": ["Light naval", 8], "Legion": ["Melee", 20], "Praetorian": ["Melee", 24], "Infantry": ["Melee", 16], "Mech infantry": ["Melee", 34],
"Archers": ["Ranged", 2], "Warak'aq": ["Ranged", 2], "Ta-Seti archers": ["Ranged", 2], "Crossbowmen": ["Ranged", 8], "Musketeers": ["Ranged", 6], "Riflemen": ["Ranged", 8], "Old Guard": ["Ranged", 12],
"Chariot": ["Light cavalry", 6], "Horsemen": ["Heavy cavalry", 6], "Horse Archer": ["Light cavalry", 4], "Keshig": ["Light cavalry", 8], "Mandekalu": ["Heavy cavalry", 10], "Helicopter": ["Light cavalry", 14],
"Companion": ["Heavy cavalry", 18], "War elephant": ["Heavy cavalry", 22], "Cataphract": ["Heavy cavalry", 30], "Knights": ["Heavy cavalry", 34], "Tank": ["Heavy cavalry", 46], "Battle tank": ["Heavy cavalry", 56],
"Catapult": ["Siege", 0], "Trebuchet": ["Siege", 0], "Cannon": ["Siege", 4], "Artillery": ["Siege", 8], "Rocket artillery": ["Siege", 14],
"Galley": ["Light naval", 4], "Wa'a": ["Light naval", 2], "Longship": ["Light naval", 6], "Submarine": ["Submarine", 14], "Frigate": ["Light naval", 12], "Destroyer": ["Light naval", 28],
"Galleon": ["Heavy naval", 16], "Ship of the line": ["Light naval", 20], "Ironclad": ["Heavy naval", 44], "Battleship": ["Heavy naval", 50],
"Air wing": ["Light aircraft", 4], "Jet fighter": ["Light aircraft", 10], "Bomber": ["Heavy aircraft", 14],
"Cruise missile": ["Weapons", 0], "Missile": ["Weapons", 0], "Nuclear missile": ["Weapons", 0], "Atomic bomb": ["Weapons", 0],
"Orbital fleet": ["Heavy space", 34], "Star cruiser": ["Heavy space", 40], 
"Orbital rangers": ["Scouts", 14], "Star marines": ["Melee", 44], "Graviton lancers": ["Anti-cavalry", 34], "Photon riflemen": ["Ranged", 28], "Grav skimmers": ["Light cavalry", 24], "Fusion walker": ["Heavy cavalry", 56], "Antimatter mortar": ["Siege", 20], "Star rangers": ["Scouts", 18], "Grav cutter": ["Light naval", 28], "Fusion dreadnought": ["Heavy naval", 48], "Star fighter": ["Light aircraft", 18], "Antimatter bomber": ["Heavy aircraft", 24], "Void legion": ["Melee", 52], "Singularity lancers": ["Anti-cavalry", 40], "Quasar gunners": ["Ranged", 32], "Phase riders": ["Light cavalry", 30], "Titan": ["Heavy cavalry", 66], "Worldbreaker": ["Siege", 26], "Quantum scouts": ["Scouts", 22], "Phase submersible": ["Submarine", 34], "Leviathan": ["Heavy naval", 58], "Phase fighter": ["Light aircraft", 22], "Eclipse bomber": ["Heavy aircraft", 30],
"Fire raiders": ["Melee", 0], "Ambushers": ["Melee", 0], "Dagger-axemen": ["Anti-cavalry", 10], "Sea reavers": ["Light naval", 6], "Steppe raiders": ["Heavy cavalry", 6], "Heavy slingers": ["Ranged", 4], "Battering ram": ["Siege", 12], "Mounted crossbowmen": ["Light cavalry", 10], "Dragoons": ["Light cavalry", 8], "Machine gun crew": ["Ranged", 10], "Mobile air defense": ["Ranged", 18], "Powered infantry": ["Melee", 38], "Orbital interceptor": ["Medium space", 12], "Escort corvette": ["Medium space", 22], "Siege monitor": ["Siege space", 40], "Phase skirmisher": ["Raider space", 16], "Heavy line ship": ["Heavy space", 62]}

const Lines = preload("res://src/lines.gd")
static var NOTES = Lines.ROWS.keys().reduce(func(d, k): d[k] = Lines.note(k); return d, {})

## Counsel for the common companies: when to raise one, what beats it, and why its neighbour still earns its keep.
const COUNSEL = {
"Filament runner": ["A raider has to be caught before it is gone.", "Heavy line ships.", "Rift cutters are quicker and cheaper, and hit less hard."],
"Void dreadnought": ["A galaxy is held against you.", "Phase skirmishers that get close.", "Heavy line ships are cheaper and win close in."],
"Composite bowmen": ["Foot comes at you over open ground.", "Chariots and horsemen.", "Archers reach as far with less behind it."],
"Mounted archers": ["You must wear down foot without being caught.", "Spearmen, archers in woods.", "Horsemen hit harder but must close in."],
"Greatswordsmen": ["Pikes stand in the way, or a wall must be taken.", "Musketeers and cannon.", "Pikemen are for cavalry. Greatswordsmen are for everyone else."],
"Cuirassiers": ["Guns and gunners stand in the open.", "Pike and shot.", "Dragoons shoot and ride away. Cuirassiers ride through."],
"Armored car": ["A gap must be filled fast, and the wounded run down.", "Anti-tank guns and tanks.", "Tanks hit harder up close. Armored cars shoot two tiles."],
"Mounted scouts": ["Unknown country lies wider than one pair of legs can walk.", "Anyone who means to fight.", "Scouts are cheaper and slower."],
"Motorized scouts": ["A front is long and you must know where it is thin.", "Armored cars and tanks.", "Rangers hold woods and hills better."],
"Field cannon": ["Guns must keep up with the army.", "Cuirassiers and dragoons.", "Cannon are as good against walls and half as quick."],
"Standard bearers": ["An army marches far from home and has to hold together.", "Anything that reaches it alone.", "It never attacks. Keep it behind the line, with troops on every side."],
"Field surgeons": ["The wounded should fight again next week, not next year.", "Anything that reaches them alone.", "Standard bearers mend less."],
"Combat medics": ["A long front bleeds every turn.", "Bombers, and riders behind the line.", "They never attack."],
"Medevac crew": ["The line is wide and the wounded are far apart.", "Mobile air defense and jet fighters.", "Combat medics mend less and walk."],
"Nanite medics": ["Armor and foot must stay in the fight.", "Hoverbikes.", "Medevac crews are quicker and mend less."],
"Star surgeons": ["You land far from any hospital.", "Grav skimmers.", "Nanite medics cost less and mend less."],
"Void menders": ["Nobody of yours is to be lost.", "Phase riders.", "Star surgeons cost less and mend less."],
"Bireme": ["A coast must be watched and the raiders shot at.", "Triremes.", "Triremes ram harder and take towns."],
"Trireme": ["A rival lives by the sea and his harbors are open.", "Biremes that keep their distance.", "Biremes shoot. Triremes ram and board."],
"Caravel": ["The ocean is wide and unknown.", "Carracks up close.", "Carracks are stronger and slower."],
"Submarine": ["Battleships and carriers own the water.", "Destroyers.", "Destroyers are seen by everyone. A submarine is seen when it is too late."],
"Nuclear submarine": ["The enemy fleet must never know where you are. It can carry a nuclear missile.", "Destroyers and hydrofoil corvettes.", "Submarines burn no uranium."],
"Hunter submersible": ["Arsenal ships and carriers come near your shore.", "Hydrofoil corvettes.", "Nuclear submarines cost less and are slower."],
"Abyss hunter": ["Dreadnoughts cross your waters.", "Grav cutters.", "Hunter submersibles cost less and are slower."],
"Aircraft carrier": ["The war is beyond the reach of your airports.", "Submarines, and anything that comes alongside.", "Battleships win a straight fight and carry nothing."],
"Supercarrier": ["A sky must be won on the far side of an ocean.", "Nuclear submarines.", "Aircraft carriers burn no jet fuel and reach less far."],
"Swarm carrier": ["Three squadrons are needed where you have no land.", "Hunter submersibles.", "Supercarriers hold two aircraft, not three."],
"Grav carrier": ["Star fighters must fly from open water.", "Abyss hunters.", "Swarm carriers cost less and reach less far."],
"Phase carrier": ["A whole coast must be struck before anyone sees you.", "Phase submersibles.", "Grav carriers cost less and reach less far."],
"Heavy cruiser": ["A coast must fall and battleships are not enough.", "Nuclear submarines and stealth bombers.", "Battleships cost less."],
"Hydrofoil corvette": ["Submarines are about.", "Arsenal ships up close.", "Destroyers cost less and run slower."],
"Phase cutter": ["Something hides under the sea and must be found.", "Leviathans up close.", "Grav cutters cost less."],
"Stealth bomber": ["A city is covered by fighters and must be hit all the same.", "Mobile air defense.", "Bombers cost less and are met every time."],
"Axemen": ["You have copper and need foot that wins up close.", "Archers and chariots.", "Spearmen stop riders. Axemen beat spearmen."],
"Line infantry": ["A bayonet charge must carry the field.", "Riflemen and cannon.", "Musketeers shoot from two tiles. Line infantry closes in."],
"Pike and shot": ["Knights and cuirassiers press you and you need muskets among the pikes.", "Greatswordsmen and cannon.", "Pikemen cost less but cannot face cuirassiers."],
"Kinetic lance": ["A fortress must fall from orbit, past every fighter.", "Nothing in the air can meet it.", "Cruise missiles cost less and are shot down."],
"Plasma torpedo": ["A strong unit must be gone in one strike.", "Nothing in the air can meet it.", "It reaches farther than a kinetic lance."],
"Singularity missile": ["Nothing else will do.", "Nothing can meet it.", "It costs as much as a warship and is spent at once."],

"Battering ram": ["Walls stand in the way and you can bring foot along to guard it.", "Anyone who sallies out on foot.", "Catapults strike from three tiles but move one."],
"Mounted crossbowmen": ["You must wear down knights or slow foot without being caught.", "Pikemen, archers in woods, musketeers.", "Mounted archers are cheaper and hit less hard."],


"Dragoons": ["A gap must be filled fast, on any ground.", "Pikemen up close, massed riflemen.", "Horse alone is cheaper and better at riding men down."],
"Machine gun crew": ["Foot and cavalry come at you across open ground.", "Artillery, tanks and bombers.", "Riflemen march faster and hold hills better."],
"Mobile air defense": ["The enemy flies. It meets aircraft and cruise missiles within three tiles.", "Tanks, and any strong foot.", "Jet fighters guard six tiles but must stay in a city."],
"Powered infantry": ["Defended cities must be taken late in the game.", "Missile teams massed, cruise missiles, craft in orbit.", "Mech infantry cost steel instead of aluminium and shoot two tiles."],
"Orbital rangers": ["Unknown ground must be watched, and something must slip away again.", "Hoverbikes and swarm fighters.", "Recon drones cost less and see farther but cannot hold a hill."],
"Star marines": ["A city or a landing must be held against anything.", "Graviton lancers do not stop them. Photon riflemen and Fusion walkers do.", "Powered infantry cost less and come an age sooner."],
"Graviton lancers": ["Walkers and skimmers press you.", "Star marines and Antimatter mortars.", "Plasma lancers cost less and fall to walkers."],
"Photon riflemen": ["Foot comes at you over open ground.", "Grav skimmers and Fusion walkers.", "Railgun teams pierce armor better but shoot slower."],
"Grav skimmers": ["Gunners stand unguarded, or the wounded are getting away.", "Graviton lancers.", "Fusion walkers hit harder and keep half the pace."],
"Fusion walker": ["The line must break on open ground.", "Graviton lancers and Antimatter bombers.", "Nanite tanks mend themselves. Walkers do not need to."],
"Antimatter mortar": ["Walls stand and you can wait six tiles off.", "Anything that reaches it: Grav skimmers first.", "Plasma artillery costs less and must come nearer."],
"Star rangers": ["You land where nobody has a map.", "Grav skimmers.", "Orbital rangers cost less and see less."],
"Grav cutter": ["Ships must be run down before they reach your coast.", "Fusion dreadnoughts up close.", "Abyss hunters hide. Cutters arrive sooner."],
"Fusion dreadnought": ["A coast must fall from the sea.", "Antimatter bombers and Phase submersibles.", "Arsenal ships cost less and burn with ordinary fire."],
"Star fighter": ["The sky is contested.", "Mobile air defense and Phase fighters.", "Swarm fighters cost less and come in fives."],
"Antimatter bomber": ["A city or a walker must be broken from afar.", "Star fighters.", "Stratospheric bombers cost less and carry chemistry."],
"Void legion": ["Ground must be taken and kept against everything.", "Quasar gunners and Titans.", "Star marines cost less and still argue with each other."],
"Singularity lancers": ["Titans walk toward you.", "Void legions and Worldbreakers.", "Graviton lancers cost less and stop anything smaller."],
"Quasar gunners": ["You can hold four tiles between you and the enemy.", "Phase riders and Titans.", "Photon riflemen cost less and shoot one tile shorter."],
"Phase riders": ["Guns and gunners stand behind a line you cannot break.", "Singularity lancers.", "Titans win a straight fight. Riders never offer one."],
"Titan": ["One blow must open the way.", "Singularity lancers and Eclipse bombers.", "Fusion walkers cost less and two may be better than one."],
"Worldbreaker": ["A fortress must fall and nothing may come near it.", "Phase riders and Phase fighters.", "Antimatter mortars cost less and need to stand closer."],
"Quantum scouts": ["Everything must be seen before it moves.", "Phase riders.", "Star rangers cost less and are only ever in one place."],
"Phase submersible": ["Heavy ships hold the water.", "Phase cutters, and aircraft that find it near the surface.", "Phase cutters are easily seen, and hunt it."],
"Leviathan": ["The sea itself must be yours.", "Eclipse bombers, and Phase submersibles in number.", "Fusion dreadnoughts cost less and stay where they are put."],
"Phase fighter": ["The enemy owns the sky.", "Mobile air defense in number.", "Star fighters cost less and fly an ordinary path."],
"Eclipse bomber": ["A capital must fall from across the world.", "Phase fighters.", "Antimatter bombers cost less and carry a smaller night."],
"Orbital interceptor": ["Enemy craft circle over your land.", "Orbital fleets.", "Orbital fleets hit harder and move slower."],
"Escort corvette": ["Heavy ships travel and need a screen.", "Star cruisers, siege monitors.", "Star cruisers strike harder alone."],
"Siege monitor": ["A world or a fortress must be reduced from orbit.", "Void raiders, escort corvettes in number.", "Star cruisers win a straight fight but cannot strike the next star."],
"Phase skirmisher": ["Siege ships and tenders stand without a screen.", "Filament runners, and fleets that keep together.", "Heavy line ships win a straight fight."],
"Heavy line ship": ["One blow must decide a war between worlds.", "Several phase skirmishers, siege monitors at range.", "Void dreadnoughts strike from one galaxy over, but crack up close."]}

const MOUNTED = ["Light cavalry", "Heavy cavalry"]
const LEVELS = [6, 16, 30, 48, 70, 96]
const WOODS = ["Forest", "Jungle", "Taiga"]

## Promotion: [arms that may take it, what it does]. Three are offered at each new level.
const Gifts = preload("res://src/gifts.gd")

static func arm(kind): return ARMS.get(kind, ["", 0])[0]
static func trait_of(u, k): return k in u.get("traits", [])
static func fights(sim, u): return sim.UNITS[u.kind][2] > 0 and not mends(u.kind)

## ---------------------------------------------------------------- those who mend, and those who hide
static func mends(kind): return arm(kind) == "Support"
## What a unit of this kind gives back each turn to every company beside it: 8 under a standard, 20 from a void mender.
static func care(kind): return 8 + 2 * maxi(0, Lines.ROWS.Support[2].find(kind)) if mends(kind) else 0
static func aid(sim, u):
 if sim.UNITS[u.kind][7] not in ["Land", "Armor", "Siege"] or mends(u.kind): return null
 var best = null
 for v in sim.units:
  if v.owner == u.owner and mends(v.kind) and sim.world.near(v.at, u.at) < 1.5 and (best == null or care(v.kind) > care(best.kind)): best = v
 return best
static func tending(sim, u):
 var v = aid(sim, u)
 return care(v.kind) if v else 0
## A submarine is known only to its own people and their friends, until one of f's stands beside it or it has just struck.
static func unseen(sim, f, v):
 if arm(v.kind) != "Submarine" or v.owner == f.id or v.owner in f.allies or sim.turn - v.get("struck_at", -9) <= 1: return false
 for u in sim.units: if u.owner == f.id and sim.world.near(u.at, v.at) < 1.5 and not sim.Strike.flies(sim, u): return false
 return not sim.cities.any(func(c): return c.owner == f.id and sim.world.near(c.at, v.at) < 1.5)
static func armor(u):
 var a = ARMS.get(u.kind, ["", 0])[1]
 return a
## Land troops out in boats. Those who shoot cannot fight from there, and the rest fight at half strength.
static func embarked(sim, u): return sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and sim.world.waterway(u.at) and sim.city_at(u.at) == null
static func boatbound(sim, u): return sim.UNITS[u.kind][3] > 1 and embarked(sim, u)
const BOATBOUND = "Ranged troops cannot attack from boats. Land them first"
static func footing(sim, u): return 0.5 if embarked(sim, u) else 1.0
static func reach(sim, u): return 0 if boatbound(sim, u) else sim.UNITS[u.kind][3] + Gifts.trained(u, "range")

## Share of a blow that lands after armor. Anti-cavalry, siege guns and bombs pierce most of it.
static func pierce(a, d):
 var bite = {"Anti-cavalry": 0.35, "Siege": 0.6, "Heavy aircraft": 0.5, "Weapons": 0.2, "Heavy naval": 0.6, "Heavy space": 0.5, "Siege space": 0.5}.get(arm(a.kind), 1.0)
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

## A promotion takes the rest of the turn.
static func promote(sim, u, k):
 if not ready(sim, u): return "Needs %d XP" % next_level(u)
 if u.mp <= 0: return "No movement left. Promote it next turn"
 if k not in offers(sim, u): return "Not offered"
 u.traits = u.get("traits", []) + [k]
 u.rank += 1
 u.hp = mini(sim.full_hp(u), u.hp + 25)
 u.mp = 0
 var f = sim.players[u.owner]
 f.acts.promote = f.acts.get("promote", 0) + 1
 return ""

## Enemies whose zone of control covers a tile. Land holds land and ships hold the sea.
static func zone(sim, u, id):
 var f = sim.players[u.owner]
 var wet = sim.world.waterway(id)
 for v in sim.units:
  if v.owner == u.owner or v.owner not in f.war or not sim.Siege.grips(sim, v) or unseen(sim, f, v): continue
  if (v.at == id or v.at in sim.world.tiles[id].adj) and sim.world.waterway(v.at) == wet: return true
 return not wet and sim.cities.any(func(c): return c.owner in f.war and id in sim.world.tiles[c.at].adj)

## Stepping into ground the enemy controls ends the march, except for scouts and riders, who slip past.
static func held(sim, u, _from, b):
 if arm(u.kind) in ["Light cavalry", "Scouts", "Light aircraft", "Heavy aircraft", "Medium space", "Heavy space", "Raider space", "Siege space"]: return false
 return sim.players[u.owner].war.size() > 0 and zone(sim, u, b)

## Power as it stands today: wounded units hit and hold less well.
static func strength(sim, u): return sim.power(u) * (0.7 + 0.3 * clampf(u.hp, 0, 100) / 100.0)

## Damage from one strength against another. Equals take 30; twice the strength does about 70, half about 13.
static func blow(a, d): return clampi(int(30.0 * pow(maxf(a, 1.0) / maxf(d, 1.0), 1.2)), 3, 100)

## Whoever fights from a distance is never hurt by their own attack.
static func exposed(sim, u): return sim.UNITS[u.kind][3] <= 1 and sim.UNITS[u.kind][7] not in ["Air", "Missile"]

## What the defender gives back to a unit that comes close.
static func answer(sim, u, target, is_city, ours, theirs):
 if is_city: return sim.wound(u, int(blow(theirs, ours) * 0.5))
 if sim.UNITS[target.kind][2] <= 0: return 0
 return sim.wound(u, int(blow(theirs, ours) * 0.75 * pierce(target, u)))

## Matchups, ground and promotions: [attack multiplier, defense multiplier, notes].
static func matchup(sim, u, target, is_city):
 var att = 1.0
 var dfn = 1.0
 var notes = []
 # Of those, the ones that speak for the defender.
 var held = []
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
  held.append(notes.back())
 if mine in MOUNTED and foe in ["Ranged", "Siege"]:
  att *= 1.25
  notes.append("runs down %s +25%%" % foe.to_lower())
 if mine == "Melee" and foe == "Anti-cavalry":
  att *= 1.25
  notes.append("melee against spears +25%")
 if mine == "Ranged" and foe == "Melee":
  att *= 1.2
  notes.append("ranged against melee +20%")
 if mine == "Siege" and not is_city: att *= 0.85
 if mine == "Light aircraft" and foe in ["Light aircraft", "Heavy aircraft"]: att *= 1.25
 if u.kind in sim.Strike.FLAK and not is_city and (target.kind == "Helicopter" or sim.UNITS[target.kind][7] == "Air"):
  att *= 1.6
  notes.append("air defense +60%")
 if mine == "Heavy aircraft" and (is_city or foe in ["Heavy cavalry", "Heavy naval", "Carrier"]):
  att *= 1.35
  notes.append("heavy payload +35%")
 if mine == "Heavy naval" and is_city:
  att *= 1.3
  notes.append("shore bombardment +30%")
 if mine == "Submarine" and foe in ["Heavy naval", "Carrier"]:
  att *= 1.4
  notes.append("from below +40%")
 if mine == "Light naval" and foe == "Submarine":
  att *= 1.5
  notes.append("hunts submarines +50%")
 if foe == "Carrier" and sim.world.near(u.at, target.at) < 1.5:
  att *= 1.4
  notes.append("carrier caught up close +40%")
 if aid(sim, u):
  att *= 1.1
  notes.append("support beside it +10%")
 if not is_city and aid(sim, target):
  dfn *= 1.1
  notes.append("support beside them +10%")
  held.append(notes.back())
 att *= sim.Descent.odds(sim, u, target, is_city, notes)
 return [att, dfn, notes, held]

## Expected result of an attack without fighting it: [damage dealt, damage taken, notes].
static func forecast(sim, u, target, is_city):
 var mods = sim.combat_mods(u, target, is_city)
 var ours = strength(sim, u) * mods[0]
 var theirs = (sim.Siege.strength(sim, target, u.kind) if is_city else strength(sim, target)) * mods[1]
 var dealt = float(blow(ours, theirs))
 if is_city:
  var hit = sim.Siege.batter(sim, target, int(dealt), u.kind)
  dealt = hit[0] + hit[1]
 else: dealt = float(sim.wound(target, maxi(1, int(dealt * pierce(u, target)))))
 var taken = 0
 if sim.world.near(u.at, target.at) < 1.5 and exposed(sim, u): taken = answer(sim, u, target, is_city, ours, theirs)
 return [int(dealt), int(taken), mods[2]]

## How a strength comes about, for the box over a fight: the bare strength first, then every effect with what it adds or
## takes, in points that sum to the whole. bare is a list of [name, points]; mod is what combat_mods made of it all.
static func ledger(bare, notes, mod):
 var rows = bare.map(func(r): return [r[0], roundi(r[1])]).filter(func(r): return r[1] != 0 or r[0] == "Base")
 var sum = 0.0
 for r in bare: sum += r[1]
 var whole = sum * mod
 var run = sum
 var said = [rows.reduce(func(n, r): return n + r[1], 0)]
 var add = func(name, now):
  var n = roundi(now) - said[0]
  if n: rows.append([name, n])
  said[0] += n
 # Percentages work on one another, so each is counted from where the last one left off.
 var steps = notes.map(func(k): return [k.rsplit(" ", true, 1 + int(k.ends_with("defense")))[0].capitalize(), 1.0 + find_percent(k) / 100.0])
 for s in steps:
  run *= s[1]
  add.call(s[0], run)
 add.call("Other", whole)
 return rows

static func find_percent(text):
 for word in text.split(" "): if word.ends_with("%"): return float(word.replace("\u2212", "-"))
 return 0.0

static func bare(sim, u):
 var whole = sim.power(u) / (1.0 if sim.fed(u) else sim.UNSUPPLIED)
 return [["Base", whole], ["Out of supply", sim.power(u) - whole], ["Wounds", strength(sim, u) - sim.power(u)]]

## The same for a city: its people, its walls and whoever stands on them.
static func manned(sim, c, by):
 var g = sim.Siege.garrison(sim, c)
 var all = sim.Siege.strength(sim, c, by)
 var guard = 0.6 * strength(sim, g) if g else 0.0
 var wall = sim.Siege.defence(sim, c, by)
 return [["Base", all - guard - wall], ["Walls", wall], ["Garrison", guard]]

## The line a fight gets when either side has run out of supply.
static func starved(sim, u, foe = null):
 var out = []
 if not sim.fed(u): out.append("Out of supply: %d%% weaker, hurt %d%% more" % [roundi(100 - 100 * sim.UNSUPPLIED), roundi(100 * sim.EXPOSED - 100)])
 if foe and not sim.civilian(foe) and not sim.fed(foe): out.append("They are out of supply: %d%% weaker, hurt %d%% more" % [roundi(100 - 100 * sim.UNSUPPLIED), roundi(100 * sim.EXPOSED - 100)])
 return out

## What an order to attack this tile would bring, in words: [lines, whether the unit would fall], or [] when there is
## nobody there to fight. A unit that has to walk first is judged from where it would stand.
static func outlook(sim, u, id, from = -1):
 if sim.UNITS[u.kind][2] <= 0 and u.kind not in sim.Strike.NUKES or mends(u.kind): return []
 var f = sim.players[u.owner]
 var peace = func(who): return ["An act of war against " + " and ".join(who.map(func(k): return sim.label(k)))] if who else []
 var new_war = sim.Strike.wronged(sim, u, id)
 if u.kind in sim.Strike.NUKES: return [["Levels this tile and all around it"] + peace.call(new_war), false]
 var me = u
 if from >= 0 and from != u.at:
  me = u.duplicate()
  me.at = from
 var seen = f.vision.has(id)
 if boatbound(sim, me): return [[BOATBOUND], false]
 var c = sim.city_at(id)
 var q = sim.post_at(id)
 var foe = null
 if u.kind in sim.CIVIL and (c or q): return []
 if seen and c == null:
  for v in sim.units:
   if v.at != id or v.owner == u.owner or v.get("aboard", -1) >= 0 or sim.Strike.flies(sim, v) or unseen(sim, f, v): continue
   if foe == null or sim.civilian(foe) and not sim.civilian(v): foe = v
 var close = sim.world.near(me.at, id) < 1.5 and sim.UNITS[u.kind][7] not in ["Air", "Missile"]
 var health = func(name, was, now): return "%s %d → %s" % [name, was, "%d HP" % now if now > 0 else "destroyed"]
 if foe and sim.civilian(u): return []
 if foe and sim.civilian(foe) and not fights(sim, foe) and close: return [["Captures the " + sim.unit_name(foe)] + peace.call([] if sim.Intrigue.fair(sim, u, foe) else [foe.owner]), false]
 if c and c.owner != u.owner or foe:
  var target = foe if foe else c
  var town = foe == null
  var r = forecast(sim, me, target, town)
  var dealt = r[0]
  var left = target.hp - dealt
  var walls = []
  var result
  if town:
   # The walls take their share first.
   var mods = sim.combat_mods(me, target, true)
   var hit = sim.Siege.batter(sim, target, blow(strength(sim, me) * mods[0], sim.Siege.strength(sim, target, u.kind) * mods[1]), u.kind)
   left = target.hp - hit[1]
   result = "Takes the city" if left <= 0 and close and sim.storms(u.kind) else "%s %d → %d HP" % [target.name, target.hp, maxi(1, left)]
   if hit[0]: result += "   ·   walls −%d" % hit[0]
   walls = [sim.armor_of(target), sim.armor_of(target) - hit[0], sim.armor_max(target)]
  else: result = "Captures the " + sim.unit_name(target) if left <= 0 and close and sim.civilian(target) else health.call(sim.unit_name(target), target.hp, left)
  var lines = ["Deals %d   ·   %s" % [dealt, result], "Takes %d   ·   %s" % [r[1], health.call("yours", u.hp, u.hp - r[1])] if r[1] else "Takes no damage"]
  if r[2]: lines.append("   ·   ".join(r[2].slice(0, 3)))
  lines.append_array(starved(sim, me, null if town else foe))
  if not new_war and target.owner not in f.war and not (foe and sim.Intrigue.fair(sim, u, foe)): new_war = [target.owner]
  var share = sim.combat_mods(me, target, town)
  var mine = [sim.unit_name(u), sim.title(u.kind), u.hp, maxi(0, u.hp - r[1]), sim.full_hp(u), [], roundi(strength(sim, me) * share[0]), ledger(bare(sim, me), share[2].filter(func(k): return k not in share[3]), share[0])]
  var theirs = [target.name if town else sim.unit_name(target), "" if town else sim.title(target.kind), target.hp, maxi(0, left), sim.city_max(target) if town else sim.full_hp(target), walls, roundi((sim.Siege.strength(sim, target, u.kind) if town else strength(sim, target)) * share[1]), ledger(manned(sim, target, u.kind) if town else bare(sim, target), share[3], share[1])]
  return [lines + peace.call(new_war), u.hp - r[1] <= 0, [mine, theirs]]
 if q and not q.get("fallen", false):
  var r = sim.Clans.brunt(sim, me, q)
  var lines = ["Deals %d   ·   %s" % [r[0], "%s %d → %d HP" % [q.label, q.hp, maxi(0, q.hp - r[0])]], "Takes %d   ·   %s" % [r[1], health.call("yours", u.hp, u.hp - r[1])] if r[1] else "Takes no damage"] + starved(sim, me)
  return [lines + peace.call([] if q.id in f.war else [q.id]), u.hp - r[1] <= 0, [[sim.unit_name(u), sim.title(u.kind), u.hp, maxi(0, u.hp - r[1]), sim.full_hp(u), [], roundi(strength(sim, me)), ledger(bare(sim, me), [], 1.0)], [q.label, "", q.hp, maxi(0, q.hp - r[0]), 100, [], roundi(sim.Clans.guard(f, q)), ledger([["Base", sim.Clans.guard(f, q) - 0.1 * q.hp], ["Health", 0.1 * q.hp]], [], 1.0)]]]
 var b = sim.beast_at(id) if seen else null
 if b:
  # Beasts and raiders are never quite predictable, so both ends are given.
  var r = sim.Wildlife.brunt(sim, me, b)
  var lines = ["Deals %d to %d   ·   %s" % [r[0], r[1], "destroyed" if b.hp <= r[0] else ("may be destroyed" if b.hp <= r[1] else "%d of %d left" % [b.hp - r[0], sim.Wildlife.full(b)])]]
  if b.hp > r[0]: lines.append("Takes %d to %d if it survives" % [r[2], r[3]] if r[3] else "Takes no damage")
  lines.append_array(starved(sim, me))
  return [lines, b.hp > r[0] and u.hp <= r[3], [[sim.unit_name(u), sim.title(u.kind), u.hp, u.hp if b.hp <= r[0] else maxi(0, u.hp - (r[2] + r[3]) / 2), sim.full_hp(u), [], roundi(strength(sim, me)), ledger(bare(sim, me), [], 1.0)], [sim.Hordes.title(b), b.get("unit", ""), b.hp, maxi(0, b.hp - (r[0] + r[1]) / 2), sim.Wildlife.full(b), [], roundi(sim.Wildlife.might(b)), ledger([["Base", sim.Wildlife.might(b)]], [], 1.0)]]]
 return [peace.call(new_war), false] if new_war else []

## The same for a city that fires on troops near it.
static func town_outlook(sim, c, id):
 for v in sim.units:
  if v.at == id and not sim.civilian(v) and (v.owner in sim.players[c.owner].war or sim.Intrigue.outlaw(sim, sim.players[c.owner], v)):
   var n = sim.town_blow(c, v)
   return [["Deals %d   ·   %s %d → %s" % [n, sim.unit_name(v), v.hp, "%d HP" % (v.hp - n) if v.hp > n else "destroyed"], "Takes no damage"], false]
 return []
