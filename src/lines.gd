extends RefCounted
## The lines every fighting unit belongs to. A line does one job from its first age to its last, and each unit in
## it is retrained as the next. What belongs to one leader, faith or camp joins the line of the common unit it stands for.
const ROWS = {
"Melee": ["Swordsmen", "Holds ground and takes cities. Beats anti-cavalry", ["Stone warrior", "Axemen", "Swordsmen", "Greatswordsmen", "Line infantry", "Infantry", "Mech infantry", "Powered infantry", "Star marines", "Void legion"]],
"Anti-cavalry": ["Pikemen", "Beats all cavalry and pierces armor", ["Spearmen", "Pikemen", "Pike and shot", "Anti-tank gun", "Missile team", "Plasma lancers", "Graviton lancers", "Singularity lancers"]],
"Ranged": ["Archers", "Takes no damage when it attacks. Beats melee", ["Spear thrower", "Archers", "Composite bowmen", "Musketeers", "Riflemen", "Machine gun crew", "Mobile air defense", "Railgun team", "Photon riflemen", "Quasar gunners"]],
"Light cavalry": ["Mounted crossbowmen", "Shoots and rides away. Ignores zones of control", ["Chariot", "Mounted archers", "Mounted crossbowmen", "Dragoons", "Armored car", "Helicopter", "Hoverbikes", "Grav skimmers", "Phase riders"]],
"Heavy cavalry": ["Knights", "Armored charge on open ground. Beats ranged and siege", ["Horsemen", "Knights", "Cuirassiers", "Tank", "Battle tank", "Nanite tank", "Fusion walker", "Titan"]],
"Siege": ["Catapult", "Breaks walls. Weak up close", ["Battering ram", "Catapult", "Trebuchet", "Cannon", "Field cannon", "Artillery", "Rocket artillery", "Plasma artillery", "Antimatter mortar", "Worldbreaker"]],
"Scouts": ["Scout", "Sees far and slips past enemy lines", ["Scout", "Mounted scouts", "Explorer", "Ranger", "Motorized scouts", "Recon drones", "Orbital rangers", "Star rangers", "Quantum scouts"]],
"Support": ["Combat medics", "Never attacks. Mends the land troops beside it every turn and lends them strength", ["Standard bearers", "Field surgeons", "Combat medics", "Medevac crew", "Nanite medics", "Star surgeons", "Void menders"]],
"Light naval": ["Galley", "Shoots from afar and takes no damage when it attacks. Hunts submarines", ["Galley", "Bireme", "Caravel", "Frigate", "Destroyer", "Hydrofoil corvette", "Grav cutter", "Phase cutter"]],
"Heavy naval": ["Ironclad", "Armored, fights side to side and takes coastal cities", ["Trireme", "Carrack", "Galleon", "Ironclad", "Battleship", "Heavy cruiser", "Arsenal ship", "Fusion dreadnought", "Leviathan"]],
"Submarine": ["Submarine", "Unseen until an enemy is beside it or it strikes. Beats heavy ships and carriers", ["Submarine", "Nuclear submarine", "Hunter submersible", "Abyss hunter", "Phase submersible"]],
"Carrier": ["Aircraft carrier", "Carries aircraft, and its own wing strikes from afar. Weak when enemies reach it", ["Aircraft carrier", "Supercarrier", "Swarm carrier", "Grav carrier", "Phase carrier"]],
"Light aircraft": ["Jet fighter", "Fighters. Win the sky and intercept", ["Air wing", "Jet fighter", "Swarm fighter", "Star fighter", "Phase fighter"]],
"Heavy aircraft": ["Bomber", "Bombers. Heavy payload against cities and armor", ["Bomber", "Stealth bomber", "Stratospheric bomber", "Antimatter bomber", "Eclipse bomber"]],
"Medium space": ["Orbital interceptor", "Ranged escorts of the space ages. Takes no harm when it attacks up there", ["Orbital interceptor", "Escort corvette", "Filament runner"]],
"Heavy space": ["Star cruiser", "The armored line of battle in orbit", ["Orbital fleet", "Star cruiser", "Heavy line ship"]],
"Raider space": ["Phase skirmisher", "Takes beaten ships as prizes", ["Phase skirmisher"]],
"Siege space": ["Siege monitor", "Strikes the next place over without being struck back", ["Siege monitor", "Void dreadnought"]],
"Weapons": ["Missile", "One strike, then it is spent", ["Missile", "Cruise missile", "Kinetic lance", "Plasma torpedo", "Singularity missile", "Atomic bomb", "Nuclear missile"]]}
## The last of its kind, though others stand after it in the row.
const LAST = ["Singularity missile"]

## Units that left the lines, and what they serve as now.
const GONE = {"Heavy chariot": "Horsemen", "Arbalest crew": "Composite bowmen", "Handgunners": "Musketeers", "Bombard": "Cannon", "Mortar crew": "Cannon", "War canoe": "Galley",
"Boarding galley": "Trireme", "Torpedo boat": "Destroyer", "Fast attack craft": "Destroyer", "Drone swarm": "Jet fighter", "Marines": "Infantry",
"Halberdiers": "Greatswordsmen", "Longbowmen": "Composite bowmen", "Outriders": "Mounted crossbowmen", "Hussars": "Cuirassiers", "War galley": "Trireme", "Sacred Band": "Spearmen",
"Warp frigate": "Star cruiser", "Battle station": "Star cruiser"}

## Everything of its line that is newer than this unit, in order. Whoever knows any of it raises this one no more.
static var heirs = {}
static func later(sim, k):
 if not heirs.has(k):
  var out = []
  var then = next(sim, k)
  while then and then not in out:
   out.append(then)
   then = next(sim, then)
  heirs[k] = out
 return heirs[k]

## The newest of its line that this people knows how to raise, or "".
static func heir(sim, k, f):
 var out = ""
 for x in later(sim, k): if sim.has(sim.UNITS[x][0], f): out = x
 return out

## The newest unit of a line that this city may be told to raise, or "".
static func newest(sim, line, c):
 var out = ""
 for k in sim.UNITS: if of(sim, k) == line and sim.allowed(k, c) and (out == "" or sim.UNITS[k][2] > sim.UNITS[out][2]): out = k
 return out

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
