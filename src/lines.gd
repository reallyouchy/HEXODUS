extends RefCounted
## The fourteen lines every fighting unit belongs to. A line does one job from its first age to its last, and each unit in
## it is retrained as the next. What belongs to one leader, faith or camp joins the line of the common unit it stands for.
const ROWS = {
"Melee": ["Swordsmen", "Holds ground and takes cities. Beats anti-cavalry", ["Stone warrior", "Axemen", "Swordsmen", "Halberdiers", "Line infantry", "Infantry", "Mech infantry", "Powered infantry", "Star marines", "Void legion"]],
"Anti-cavalry": ["Pikemen", "Beats all cavalry and pierces armor", ["Spearmen", "Pikemen", "Pike and shot", "Anti-tank gun", "Missile team", "Plasma lancers", "Graviton lancers", "Singularity lancers"]],
"Ranged": ["Archers", "Takes no damage when it attacks. Beats melee", ["Spear thrower", "Archers", "Longbowmen", "Musketeers", "Riflemen", "Machine gun crew", "Mobile air defense", "Railgun team", "Photon riflemen", "Quasar gunners"]],
"Light cavalry": ["Mounted crossbowmen", "Shoots and rides away. Ignores zones of control", ["Chariot", "Outriders", "Mounted crossbowmen", "Dragoons", "Helicopter", "Hoverbikes", "Grav skimmers", "Phase riders"]],
"Heavy cavalry": ["Knights", "Armored charge on open ground. Beats ranged and siege", ["Horsemen", "Knights", "Hussars", "Tank", "Battle tank", "Nanite tank", "Fusion walker", "Titan"]],
"Siege": ["Catapult", "Breaks walls. Weak up close", ["Battering ram", "Catapult", "Trebuchet", "Cannon", "Artillery", "Rocket artillery", "Plasma artillery", "Antimatter mortar", "Worldbreaker"]],
"Scouts": ["Scout", "Sees far and slips past enemy lines", ["Scout", "Explorer", "Ranger", "Recon drones", "Orbital rangers", "Star rangers", "Quantum scouts"]],
"Light naval": ["Galley", "Shoots from afar and takes no damage when it attacks", ["Galley", "Frigate", "Destroyer", "Submarine", "Hunter submersible", "Grav cutter", "Phase submersible"]],
"Heavy naval": ["Ironclad", "Armored, fights side to side and takes coastal cities", ["War galley", "Carrack", "Galleon", "Ironclad", "Battleship", "Arsenal ship", "Fusion dreadnought", "Leviathan"]],
"Light aircraft": ["Jet fighter", "Fighters. Win the sky and intercept", ["Air wing", "Jet fighter", "Swarm fighter", "Star fighter", "Phase fighter"]],
"Heavy aircraft": ["Bomber", "Bombers. Heavy payload against cities and armor", ["Bomber", "Stratospheric bomber", "Antimatter bomber", "Eclipse bomber"]],
"Light space": ["Orbital fleet", "Fast patrol and escort", ["Orbital fleet", "Orbital interceptor", "Escort corvette", "Warp frigate", "Phase skirmisher"]],
"Heavy space": ["Star cruiser", "An armored fortress in orbit", ["Star cruiser", "Siege monitor", "Battle station", "Heavy line ship"]],
"Weapons": ["Missile", "One strike, then it is spent", ["Missile", "Cruise missile", "Kinetic lance", "Plasma torpedo", "Singularity missile", "Atomic bomb", "Nuclear missile"]]}
## The last of its kind, though others stand after it in the row.
const LAST = ["Singularity missile"]

## Units that left the lines, and what they serve as now.
const GONE = {"Heavy chariot": "Horsemen", "Arbalest crew": "Longbowmen", "Handgunners": "Musketeers", "Bombard": "Cannon", "Mortar crew": "Cannon", "War canoe": "Galley",
"Boarding galley": "War galley", "Torpedo boat": "Destroyer", "Fast attack craft": "Destroyer", "Drone swarm": "Jet fighter", "Marines": "Infantry"}

static func of(sim, k): return sim.Warfare.arm(k)
static func note(line): return ROWS[line][1] if ROWS.has(line) else ""
static func icon(line): return ROWS[line][0] if ROWS.has(line) else "Military"

## What this unit is retrained as in time, or "".
static func next(sim, k):
 var line = of(sim, k)
 if not ROWS.has(line): return ""
 var list = ROWS[line][2]
 var at = list.find(k)
 if at >= 0: return "" if k in LAST else (list[at + 1] if at + 1 < list.size() else "")
 # Anything out of the common serves until its line has something stronger to offer.
 at = list.find(sim.Instead.UNITS.get(k, ""))
 for i in range(at + 1, list.size()): if sim.UNITS[list[i]][2] > sim.UNITS[k][2]: return list[i]
 return ""
