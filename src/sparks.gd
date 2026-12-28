extends RefCounted
## Every technology has a discovery of its own: something seen or done in the world that gives the idea away. To make it is
## worth half of what the technology costs. A people makes one by its own deeds, or hears of it from a people that already
## has the technology: over the border, on the trade roads, from migrants, from a shared faith, from allies or in war.

## What a discovery gives, out of the six parts that all the work on a technology is counted in.
const HALF = 3.0
## Contact that has to add up before the word of a discovery comes across.
const FULL = 6.0
## So many technologies behind, a people picks things up twice as fast.
const LEAP = 8

## technology: [what the discovery is called, the one deed that brings it about]. The only other way is word from peoples
## who have the technology already.
## None of them should fall into a people's lap: each asks for the thing itself, done several times over.
## d deeds done (joined by | they count together), h settlements on the coast or a river, b buildings standing, i improvements, u troops of an arm, n something within reach, c settlements,
## m peoples and city states met, r merchants on the road, l policies, y allies, z natural wonders seen, v water, x projects, s space.
const ROWS = {
"Stone Tools": ["Sharp flint", "d:chart:55"],
"Fire": ["The burning tree", "d:kill:2"],
"Language": ["Names for places", "d:chart:95"],
"Shelter": ["Somewhere to return to", "d:forage:4"],
"Music": ["The bone flute", "d:kill:4"],
"Seafaring": ["Drifting logs", "h:coast:1"],
"Ritual": ["The high place", "z:1"],
"Trade": ["Strangers at the fire", "m:3"],
"Fishing": ["Shapes under the water", "h:river:1"],
"Cave Art": ["Hands on the wall", "d:kill:6"],
"Domestication": ["The wolf that stayed", "d:hunt:20"],
"Pottery": ["Baked clay", "d:raise Granary:2"],
"Animism": ["A place unlike any other", "z:2"],
"Construction": ["Mud that sets", "d:build:14"],
"Agriculture": ["Seeds by the path", "n:Wheat|Rice|Corn|Barley|Potatoes:2"],
"Shamanism": ["The fever dream", "i:Standing stone|Stone circle|Stone alignment|Earth mound|Earth tomb:2"],
"Animal Husbandry": ["The orphaned calf", "n:Cattle|Sheep|Horses|Camels|Llamas:2"],
"Calendar": ["The same stars return", "i:Farm:5"],
"Hierarchy": ["Whose word is last", "c:4"],
"Metallurgy": ["Green fire", "d:dig Stone:12"],
"Herblism": ["Bitter leaves", "i:Camp|Plantation:3"],
"Wheel": ["Rolling logs", "d:trade:3"],
"Ancestor Worship": ["The names of the dead", "i:Standing stone|Stone circle|Stone alignment|Earth mound|Earth tomb:4"],
"Mythology": ["The hero who came home", "d:win:3"],
"Masonry": ["Dressed stone", "d:dig Stone:30"],
"Bronze": ["Two metals, one fire", "d:dig Copper:6"],
"Government": ["The third hearth", "c:6"],
"Sailing": ["Cloth that caught the wind", "i:Fishing boats:3"],
"Horseriding": ["The child who held on", "i:Pasture:4"],
"Writing": ["Marks for grain", "d:trade:8"],
"Religion": ["The one who came back changed", "z:3"],
"Literature": ["Names cut in stone", "b:Monument:2"],
"Laws": ["A quarrel over a field", "l:4"],
"Celestial Navigation": ["Out of sight of land", "d:voyage:20"],
"Currency": ["Weighed silver", "d:trade:16"],
"Sculpture": ["A face in the rock", "d:dig Stone:70"],
"Geometry": ["The drowned fields", "i:Farm:10"],
"Philosophy": ["A question in the market", "b:Library:3"],
"Drama": ["The chorus steps forward", "b:Temple:2"],
"Medicine": ["The physic garden", "b:Garden:3"],
"Engineering": ["The arch", "b:City walls:3"],
"Iron": ["Metal from the sky", "d:dig Copper|dig Tin:24"],
"Glassmaking": ["Sand in the furnace", "b:Smelter:3"],
"Paper": ["The wasps' nest", "b:Library:4"],
"Theology": ["The council of elders", "b:Temple:4"],
"Algebra": ["The thing not known", "r:4"],
"Machines": ["The river does the work", "b:Watermill:2"],
"Stirrup": ["A firm foot", "d:arm Light cavalry|arm Heavy cavalry:4"],
"Alchemy": ["Gold out of lead", "b:Smelter:4"],
"Theater": ["Standing room only", "b:Amphitheater:3"],
"Architecture": ["The water that crossed a valley", "b:Aqueduct:3"],
"Zero": ["The empty column", "b:Library:5"],
"Gunpowder": ["The medicine that burned", "d:win:8"],
"Compass": ["The stone that points north", "d:voyage:40"],
"Diplomacy": ["The sealed letter", "d:deal:5"],
"Anatomy": ["The covered table", "b:Hospital:3"],
"Banking": ["The bench in the square", "b:Market:4"],
"Scholasticism": ["The long debate", "b:Temple:5"],
"Painting": ["The wet wall", "b:Theater:2"],
"Astronomy": ["The star that moved", "d:chart:700"],
"Printing Press": ["The wine press", "b:Guild hall:2"],
"Cartography": ["The blank on the map", "d:ships:4"],
"Newspapers": ["News by morning", "c:8"],
"Scientific Method": ["The same result twice", "b:University:2"],
"Classical Physics": ["The falling apple", "b:Observatory:2"],
"Stocks": ["Shares in a ship", "b:Bank:3"],
"Zoology": ["The strange beak", "i:Pasture|Camp|Fishing boats:10"],
"Chemistry": ["The air that feeds the flame", "b:Workshop:5"],
"Photography": ["The shadow that stayed", "b:Museum:2"],
"Botany": ["The glasshouse", "i:Plantation:4"],
"Electromagnetism": ["The needle that jumped", "b:University:3"],
"Astrophysics": ["The starlight that bent", "b:Observatory:3"],
"Sociology": ["The crowded court", "b:Courthouse:6"],
"Steam Engine": ["The flooded mine", "i:Mine:6"],
"Steel": ["The hotter furnace", "d:dig Iron:80"],
"Biology": ["A drop of pond water", "b:Laboratory:2"],
"Quantum Mechanics": ["The light that came in pieces", "b:Laboratory:3"],
"Electricity": ["The kite in the storm", "b:Laboratory:4"],
"Geology": ["Shells on the mountain", "i:Mine|Quarry:10"],
"Archeology": ["The buried gate", "b:Museum:3"],
"Nuclear Physics": ["The glowing ore", "n:Uranium:1"],
"Mechanization": ["The moving line", "b:Workshop:7"],
"Petroleum": ["The last of the lamp oil", "i:Fishing boats:5"],
"Pharmacology": ["Mould in the dish", "b:Hospital:5"],
"Telecommunications": ["A wire across the valley", "r:8"],
"Internal Combustion": ["The horseless cart", "d:dig Oil:10"],
"Aviation": ["Twelve seconds in the air", "b:Factory:3"],
"Fiat Currency": ["A run on the bank", "b:Bank:5"],
"Television": ["A face in the glass", "b:Theater:5"],
"Materials Science": ["The cracked wing", "u:Light aircraft|Heavy aircraft:3"],
"Jet Engine": ["Too fast for a propeller", "u:Light aircraft|Heavy aircraft:5"],
"Computers": ["The broken code", "b:University:6"],
"Lasers": ["A beam that does not spread", "b:Laboratory:5"],
"Automation": ["The shift nobody works", "b:Factory:5"],
"Internet": ["Four machines talking", "b:Research lab:2"],
"Rocketry": ["The rocket over the sea", "i:Airport:2"],
"Ecology": ["A spring without birds", "b:Park:4"],
"Global Positioning": ["The beep from orbit", "x:Satellite:1"],
"Renewble Energy": ["The empty coalfield", "i:Coal plant|Oil plant|Hydro dam|Geothermal plant:4"],
"Social Media": ["The first post", "b:Broadcast tower:2"],
"Artificial Intelligence": ["The machine that won", "b:Research lab:4"],
"Quantum Computing": ["Both at once", "b:Electronics plant:5"],
"Genetic Engineering": ["The twisted ladder", "b:Research lab:5"],
"Reusable Heavy-Lift Spacecraft": ["The booster that came home", "i:Launch pad:2"],
"Artificial Gravity": ["The turning wheel", "x:Orbital station:1"],
"Cryptocurrency": ["The unsigned paper", "b:National bank:2"],
"Nueral Chip": ["The hand that moved by thought", "b:Electronics plant:4"],
"Regenerative Medicine": ["The heart grown in a dish", "b:Hospital:7"],
"Stellar Constitution": ["The empty chair", "y:3"],
"Fusion Power": ["A star in a jar", "i:Nuclear plant:2"],
"Antimatter": ["The mirror particle", "b:Fusion plant:2"],
"Nanobots": ["The gear of a few atoms", "b:Research lab:6"],
"Megastructural Engineering": ["The mile-high frame", "b:Factory:6"],
"Neural Web": ["Two sleepers, one dream", "b:Broadcast tower:4"],
"Climate Control": ["The storm that turned away", "i:Wind farm|Solar farm:6"],
"Engineered Biospheres": ["The sealed garden", "b:Park:5"],
"Planetary Engineering": ["Rain on a dry world", "s:probed:4"],
"Transhumanism": ["The pianist's new hand", "b:Hospital:8"],
"Dark Energy": ["The galaxies that fled", "s:stars:3"],
"Space Navigation": ["The clock in the pulsar", "s:probed:8"],
"Interstellar Propulsion": ["Past the last planet", "s:fleet:5"],
"Stellar Megastructures": ["The first mirror", "s:raised:5"],
"Superintelligent Systems": ["The question it asked", "b:Quantum lab:2"],
"Galactic Charter": ["The oldest treaty", "s:places:4"],
"Stellar Engineering Science": ["The drawn sunspot", "b:Fusion plant:4"],
"Black Hole Singularity": ["The sound of two suns falling", "s:stars:4"],
"Technological Singularity": ["The last invention", "b:Quantum lab:5"],
"Big Bang Singularity": ["The first light", "s:stars:10"],
"Universal Consciousness": ["The quiet between thoughts", "s:raised:12"],
"Universal Law": ["The law without exceptions", "s:places:8"]}

## Which discoveries a deed can bring about, so that one can be made the moment the deed is done.
static var by_deed = {}
static func moved_by(key):
 if by_deed.is_empty():
  for k in ROWS:
   if not ROWS[k][1].begins_with("d:"): continue
   var d = ROWS[k][1].get_slice(":", 1)
   for key_ in d.split("|"):
    if not by_deed.has(key_): by_deed[key_] = []
    by_deed[key_].append(k)
 return by_deed.get(key, [])

static func title(k): return ROWS[k][0] if ROWS.has(k) else ""
static func made(f, k): return f.get("found", {}).has(k)
static func code(k): return ROWS[k][1]

## How far a people has come toward a discovery: [so far, asked for].
static func count(sim, f, k, ctx):
 var part = code(k).split(":")
 var n = int(part[2]) if part.size() > 2 else int(part[1])
 var what = part[1].split("|")
 var have = 0
 match part[0]:
  "d": for x in what: have += int(sim.Greats.done(sim, f, x))
  "h": have = sim.towns(f.id).filter(func(c): return sim.shore(c) >= 0 if part[1] == "coast" else sim.world.tiles[c.at].river >= 0).size()
  "b": for x in what: have += ctx.built.get(x, 0)
  "i": for x in what: have += ctx.improved.get(x, 0)
  "u": for x in what: have += ctx.arms.get(x, 0)
  "n": for x in what: have += int(ctx.terrain.has(x) or (ctx.res.has(x) and (not sim.REVEAL.has(x) or sim.has(sim.REVEAL[x], f))))
  "c": have = ctx.towns.size()
  "m":
   for o in sim.players: have += int(o.id != f.id and sim.met(f, o))
   for q in sim.posts: have += int(f.seen.has(q.at))
  "r": have = sim.Trade.running(sim, f).size()
  "l": have = f.policies.size()
  "y": have = f.allies.size()
  "z": for i in f.seen: have += int(sim.world.tiles[i].get("natural_id", 0) > 0)
  "v": have = int(ctx.river or ctx.has("river_seen") or (part[1] == "water" and ctx.coast))
  "x": have = int(part[1] in f.projects)
  "s": have = sim.Heavens.measure(sim, f, part[1] + ":0")
 return [clampi(have, 0, n), n]

static func many(n, one, more = ""): return a(one) if n == 1 else "%d %s" % [n, more if more else one + "s"]
static func list(names): return names[0] if names.size() == 1 else ", ".join(names.slice(0, -1)) + " or " + names[-1]
static func a(word): return ("an " if word.left(1).to_upper() in "AEIOU" else "a ") + word

static func words(sim, k):
 var part = code(k).split(":")
 var n = int(part[2]) if part.size() > 2 else int(part[1])
 var what = Array(part[1].split("|"))
 match part[0]:
  "d":
   match part[1]:
    "kill": return "Bring down %s" % many(n, "wild animal")
    "chart": return "See %d tiles of the world" % n
    "build": return "Finish %s" % many(n, "work")
    "forage": return "Send a band to hunt and gather %d times" % n
    "hunt": return "Hunt wild herds %d times" % n
    "arm Light cavalry|arm Heavy cavalry": return "Raise %s" % many(n, "mounted company", "mounted companies")
   if part[1].begins_with("dig "): return "Dig %d %s from the ground" % [n, list(what.map(func(x): return x.substr(4).to_lower()))]
   return sim.Greats.words("acts:%s:%d" % [part[1], n])
  "b", "i":
   var low = what.map(func(k): return k.to_lower())
   return "Have %s" % a(list(low)) if n == 1 else "Have %d of these: %s" % [n, ", ".join(low)] if low.size() > 1 else "Have %d × %s" % [n, low[0]]
  "u":
   if "aircraft" in part[1]: return "Keep %d aircraft" % n
   if "cavalry" in part[1]: return "Keep %s" % many(n, "mounted unit")
   return "Keep %s" % many(n, "ship")
  "n" when n > 1: return "Find %d of these within your reach: %s" % [n, ", ".join(what.map(func(k): return k.to_lower()))]
  "h": return "Found %s on the %s" % [many(n, "settlement"), part[1]]
  "n": return "Find %s within your reach" % list(what.map(func(k): return {"Coast": "the sea", "Lake": "a lake", "Mountains": "mountains", "Wetland": "marshland"}.get(k, k.to_lower())))
  "c": return "Hold %s" % many(n, "settlement")
  "m": return "Meet another people" if n == 1 else "Meet %d peoples and city states" % n
  "r": return "Keep %s on the road" % many(n, "merchant")
  "l": return "Put %s in force" % many(n, "policy", "policies")
  "y": return "Have %s" % many(n, "ally", "allies")
  "z": return "Find %s" % many(n, "natural wonder")
  "v": return "Reach the bank of a river" if part[1] == "river" else "Settle on the coast, or reach a river"
  "x": return "Complete the %s project" % part[1].to_lower()
  "s": return sim.Heavens.deed_words(part[1] + ":%d" % n)
 return ""

## A discovery can be made once the age of its technology is open, and only while the technology is still unknown.
static func awaits(sim, f, k): return ROWS.has(k) and k not in f.tech and not made(f, k) and sim.lore.open(f, k)

## Make one. "via" says how the word came, and is empty when it was the people's own doing.
static func make(sim, f, k, by = "deed", via = ""):
 if not awaits(sim, f, k): return false
 for field in ["found", "progress"]: if not f.has(field): f[field] = {}
 f.found[k] = {"by": str(by), "turn": sim.turn}
 if via: f.found[k].via = via
 f.get("contact", {}).erase(k)
 f.progress[k] = minf(6.0, f.progress.get(k, 0.0) + HALF)
 if f.id < sim.humans: sim.sparked.append([f.id, k])
 sim.log_event(f.id, "Discovery: %s%s   ·   half of %s is learned" % [title(k), "   ·   " + via if via else "", k])
 return true

## A deed was just done: whatever it brings about is discovered on the spot.
static func deed(sim, f, key):
 for k in moved_by(key):
  if not awaits(sim, f, k): continue
  var c = count(sim, f, k, {})
  if c[0] >= c[1]: make(sim, f, k)

## Once a turn: everything a people has come to do, hold or see.
static func look(sim, f, ctx):
 for k in ROWS:
  if not awaits(sim, f, k): continue
  var c = count(sim, f, k, ctx)
  if c[0] >= c[1]: make(sim, f, k)

# ---- what comes from other peoples

## How a word travels, by the kind of contact that carried most of it.
const VIA = {"border": "word from %s next door", "trade": "carried home by merchants from %s", "migration": "brought by migrants from %s", "culture": "learned from the ways of %s",
"faith": "shared by the faithful of %s", "alliance": "shared by your ally %s", "war": "learned in war against %s", "pact": "from the scholars of %s", "conquest": "found in a city taken from %s", "theft": "stolen from %s",
"embassy": "heard at the embassy of %s", "travel": "brought by travellers from %s", "suzerain": "taught by %s, who look to you"}
## The same, as the tree names them.
const TIES = {"border": "near borders", "trade": "trade", "migration": "migrants", "culture": "mixed culture", "faith": "shared faith", "alliance": "alliance", "war": "war", "embassy": "embassy",
"travel": "open borders", "suzerain": "you are their suzerain"}
const ARMS = ["Stone Tools", "Metallurgy", "Bronze", "Iron", "Horseriding", "Engineering", "Stirrup", "Gunpowder", "Steel", "Mechanization", "Internal Combustion", "Aviation", "Jet Engine", "Nuclear Physics", "Rocketry", "Lasers"]

## What a people could learn of from another: technologies the other has, whose discovery this one is ready for.
static func lessons(sim, f, other):
 return ready(sim, f).filter(func(k): return k in other.tech)
## What a people stands ready to discover. The same for whomever it hears from, so it is worked out once until it learns more.
static var readied = {}
static func ready(sim, f):
 var now = [sim.get_instance_id(), sim.turn, f.tech.size(), f.get("found", {}).size(), f.age]
 if readied.has(f.id) and readied[f.id][0] == now: return readied[f.id][1]
 var out = sim.lore.order.filter(func(k): return awaits(sim, f, k) and sim.lore.nodes[k].needs.all(func(x): return x in f.tech))
 readied[f.id] = [now, out]
 return out
static func pick(f, open): return f.target if f.get("target", "") in open else open[0]

## Ways of sending word. Each makes all of it quicker, and matters more than how far apart two peoples live.
const REACH = ["Writing", "Paper", "Printing Press", "Telecommunications", "Internet"]
static func reach(sim, f): return REACH.reduce(func(n, k): return n + int(sim.has(k, f)), 0)

## How easily one thing comes across: quicker from a people far ahead, with better ways of sending word, and when
## others whom this people has met know it too.
static func haste(sim, f, k, other):
 var known = 0
 for o in sim.players: known += int(o.id != f.id and o.id != other.id and k in o.tech and sim.met(f, o))
 return (2.0 if other.tech.size() - f.tech.size() >= LEAP else 1.0) * (1.0 + 0.1 * reach(sim, f)) * (1.0 + minf(0.75, 0.25 * known)) * (1.0 + 0.01 * sim.Boons.rule(sim, f, "hear%"))

## Contact over one discovery adds up, whoever it is with, until the word is across.
static func gather(sim, f, k, n, other, by):
 if not awaits(sim, f, k): return false
 if not f.has("contact"): f.contact = {}
 f.contact[k] = f.contact.get(k, 0.0) + n
 return f.contact[k] >= FULL and make(sim, f, k, by, VIA[by] % sim.label(other.id))
static func hear(sim, f, k, n, other, by): return gather(sim, f, k, n * haste(sim, f, k, other), other, by)

## The channels open between two peoples, each with its strength.
static func ties(sim, f, other):
 var out = {}
 var mine = sim.towns(f.id)
 var theirs = sim.towns(other.id)
 if not mine or not theirs: return out
 var distance = INF
 var mixed = 0.0
 for b in theirs: mixed = maxf(mixed, float(b.culture.get(f.id, 0)) / maxf(1.0, b.pop))
 for c in mine:
  mixed = maxf(mixed, float(c.culture.get(other.id, 0)) / maxf(1.0, c.pop))
  if c.faith.get(other.id, 0) > 0: out.faith = 0.55
  if c.get("newcomers", -1) == other.id and c.get("contact_end", 0) >= sim.turn: out.migration = 1.0
  for b in theirs:
   distance = minf(distance, sim.world.near(c.at, b.at))
   if b.faith.get(f.id, 0) > 0: out.faith = 0.55
 var close = clampf(1.0 - distance / 14.0, 0.0, 1.0)
 if f.get("lanes", []).any(func(l): return l.partner == other.id and not l.raided): out.trade = 1.0
 if mixed > 0.0: out.culture = minf(1.0, 1.5 * mixed)
 # The nearer they live, the more of it comes through.
 for k in out: out[k] *= lerpf(0.45 + 0.65 * close, 1.1, float(mini(reach(sim, f), reach(sim, other))) / REACH.size())
 if other.id in f.allies: out.alliance = 0.5
 else:
  if sim.has_accord(f.id, other.id, "Embassy"): out.embassy = 0.15
  if sim.has_accord(f.id, other.id, "Open borders"): out.travel = 0.2
 if close > 0.0: out.border = 0.45 * close
 if other.id in f.war: out.war = 0.4 + close
 elif sim.Trade.closed(sim, f.id, other.id):
  # Sanctions and embargoes shut the doors that can be shut, and what still slips through is half of what it was.
  for k in ["trade", "embassy", "travel"]: out.erase(k)
  for k in out: out[k] *= 0.5
 return out

## What a city state can teach: whatever at least half of the peoples know by now.
static func common(sim):
 var out = []
 for k in sim.lore.order:
  var n = 0
  for o in sim.players: n += int(k in o.tech)
  if n * 2 >= sim.players.size(): out.append(k)
 return out

## Everything that reaches a people in one turn: [{k, n, other, by, all}], one row for each people or city state it comes
## from. With each of them one thing at a time is talked about, the goal in hand first.
static func stream(sim, f):
 var out = []
 if not sim.towns(f.id): return out
 # Scholars listen better, and an accord between them doubles all of it.
 var keen = (1.0 + minf(1.5, sim.lore.output(sim, f) / 150.0)) * (2.0 if sim.statecraft.active(sim, "Scholars' exchange") else 1.0)
 var from = []
 for other in sim.players: if other.id != f.id: from.append([other, ties.bind(sim, f, other)])
 var taught = null
 for q in sim.posts:
  if q.type != "Envoy" or q.get("fallen", false): continue
  var by = {}
  if f.get("lanes", []).any(func(l): return l.partner == q.id and not l.raided): by.trade = 0.5
  if q.get("overlord", -1) == f.id: by.suzerain = 0.4
  if not by: continue
  if taught == null: taught = common(sim)
  from.append([{"id": q.id, "tech": taught}, func(): return by])
 for row in from:
  var other = row[0]
  var open = lessons(sim, f, other)
  if not open: continue
  var by = row[1].call()
  # Whoever is fought is watched for how they fight, and for nothing else.
  if by.has("war"):
   by = {"war": by.war}
   open = open.filter(func(k): return k in ARMS)
  if not by or not open: continue
  var most = ""
  var total = 0.0
  for k in by:
   total += by[k]
   if most == "" or by[k] > by[most]: most = k
  var k = pick(f, open)
  out.append({"k": k, "n": total * keen * haste(sim, f, k, other), "other": other, "by": most, "all": by.keys()})
 return out

## One turn of living among others.
static func mingle(sim, f):
 for r in stream(sim, f): gather(sim, f, r.k, r.n, r.other, r.by)

## Word that comes all at once, as when a city falls: the most useful discovery its people could show.
static func reveal(sim, f, other, by):
 var open = lessons(sim, f, other)
 if not open: return ""
 var k = pick(f, open)
 return k if make(sim, f, k, by, VIA[by] % sim.label(other.id)) else ""

## Games from before this: what neighbours had given stands for the discovery, so that it is not given twice.
static func migrate(f):
 if f.has("found"): return
 f.found = {}
 for k in f.get("taught", {}): if ROWS.has(k): f.found[k] = {"by": "border", "turn": 0}
 f.erase("taught")
