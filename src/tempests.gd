extends RefCounted
## What the sky does to those who live in it. As on the ground, every disaster belongs to a kind of place, gives some
## warning, does its harm and leaves something behind. A shield of the right age turns most of it aside.

## name: [age, kinds of place it comes to, turns of warning, turns it lasts, share of people lost, harm to ships, works lost, idle while it lasts, what it leaves, sign, colour, words]
const KINDS = {
"Meteor swarm": ["planetary", ["Terrestrial", "Moon", "Dwarf"], 3, 1, 0.18, 30, 1, false, {"Iron": 8, "Aluminium": 4}, "flame", "ffb070", "Rocks fall for a day and a night. The craters are rich in metal"],
"Dust storm": ["planetary", ["Terrestrial"], 2, 5, 0.02, 0, 0, true, {}, "windmill", "e0b070", "Dust hides the sun, and nothing works until it settles"],
"Moonquake": ["planetary", ["Moon", "Ice giant", "Dwarf"], 1, 1, 0.12, 0, 1, false, {"Uranium": 4}, "peak", "c9c0b0", "The ground rings like a bell. New seams lie open"],
"Great storm": ["planetary", ["Gas giant", "Ice giant"], 2, 6, 0.05, 12, 0, true, {"Helium-3": 6}, "surf", "ffd0a0", "A storm wider than the home world, stirring gas from the deep"],
"Debris cascade": ["planetary", ["Home", "Belt"], 2, 4, 0.0, 14, 0, false, {"Components": 2}, "station", "d0dce8", "Wreckage strikes wreckage until the whole orbit is full of knives"],
"Comet strike": ["planetary", ["Terrestrial", "Gas giant", "Moon"], 6, 1, 0.35, 45, 2, false, {"growth": 3, "Helium-3": 4}, "spacewalk", "a0e0ff", "Ten billion tons of ice, seen from far off. It brings water with it"],
"Ion storm": ["stellar", ["Star", "Binary", "Nebula", "Star cluster"], 1, 6, 0.0, 10, 0, true, {"Antimatter": 4}, "bolt", "80b0ff", "Charged gas blinds every ship. None can set out until it has passed"],
"Gamma burst": ["stellar", ["Star", "Binary", "Star cluster"], 2, 1, 0.3, 35, 1, false, {}, "sunwheel", "ff80d0", "A star dies far away with its pole turned this way"],
"Star plague": ["stellar", ["Star", "Binary"], 0, 8, 0.05, 0, 0, false, {}, "plague", "a0e060", "A sickness from the docks. It travels with merchants"],
"Magnetar quake": ["stellar", ["Neutron star"], 1, 3, 0.1, 40, 1, true, {"Antimatter": 8}, "halo", "c0a0ff", "The crust of a dead star slips a hair's breadth"],
"Supernova": ["stellar", ["Star", "Binary"], 8, 1, 0.4, 60, 2, false, {"Antimatter": 6}, "sunwheel", "fff0c0", "A giant star comes to its end. Everything within 4,000 light years feels it"],
"Rogue star": ["stellar", ["Star", "Binary"], 5, 4, 0.12, 0, 0, true, {"Iron": 12}, "sunwheel", "ff9060", "A wandering sun crosses the system and drags its worlds about"],
"Quasar flare": ["galactic", ["Galaxy"], 3, 5, 0.15, 25, 0, true, {"Antimatter": 12}, "zeus", "a0c8ff", "The heart of the galaxy wakes and feeds"],
"Galactic collision": ["galactic", ["Galaxy"], 10, 6, 0.25, 20, 1, false, {"Antimatter": 20}, "yinyang", "ffb0e0", "Two galaxies pass through each other. Few stars touch, and none stay where they were"],
"Dark tide": ["galactic", ["Galaxy"], 2, 7, 0.0, 15, 0, true, {}, "tide", "7060c0", "Space itself runs out between the stars, then back"]}
const SHIELDS = {"planetary": "Deflector array", "stellar": "Star shield", "galactic": "Void shield"}
const WATCH = ["Far-side observatory", "Deep array"]

## How hard each of the three grades strikes. They are the grades of the disasters on the ground.
const FORCE = [0.6, 1.0, 1.5]
static func force(e): return FORCE[e.get("grade", 1)]
## The same facts that the encyclopedia gives of an earthquake or a flood.
static func entry(k):
 var row = KINDS[k]
 var harm = []
 if row[4]: harm.append("residents are lost")
 if row[5]: harm.append("ships are damaged")
 if row[6]: harm.append("structures are wrecked")
 if row[7]: harm.append("work stops")
 if k in ["Ion storm", "Debris cascade"]: harm.append("no ship can set out")
 var gift = row[8].keys().map(func(m): return "new residents" if m == "growth" else m.to_lower())
 return {"icon": row[9], "guard": SHIELDS[row[0]], "note": ", ".join(row[1].map(func(p): return "Home world" if p == "Home" else p)), "harm": ", ".join(harm), "gift": "it leaves " + " and ".join(gift) if gift else "none"}

static func all(sim):
 if not sim.options.has("tempests"): sim.options.tempests = []
 return sim.options.tempests
static func here(sim, place): return all(sim).filter(func(e): return e.place == place)
static func raging(sim, e): return sim.turn >= e.due and sim.turn < e.until
static func still(sim, place): return all(sim).any(func(e): return e.place == place and raging(sim, e) and KINDS[e.kind][7])
## Nobody can set out through a storm of charged gas or a cloud of wreckage.
static func grounded(sim, place): return all(sim).any(func(e): return e.place == place and raging(sim, e) and e.kind in ["Ion storm", "Debris cascade"])

static func shelter(sim, f, scale, place): return 0.33 if SHIELDS[scale] in sim.Realms.stands(f, place) or scale == "planetary" and sim.Realms.kind(sim, scale, place) == "Home" and f.realm.get("guard", false) else 1.0
## Whether a player is told of it yet. Those who watch the sky know sooner.
static func seen(sim, f, e):
 if not f.has("realm"): return false
 if not (sim.Realms.stands(f, e.place) or sim.Armada.holds(sim, f, e.scale, e.place) or sim.Realms.home(sim, e.place) or sim.Realms.fleet_at(f, e.scale, e.place) or e.kind == "Supernova"): return false
 return sim.turn >= e.due - KINDS[e.kind][2] - (3 if WATCH.any(func(k): return sim.Realms.has(f, k)) else 0)

static func named(sim, e): return "%s (%s)" % [e.kind, sim.hazards.grade_name(e.kind, e.get("grade", 1))]
static func words(sim, e): return "%s at %s   ·   %s" % [named(sim, e), e.place, ("in %d turns" % (e.due - sim.turn) if e.due - sim.turn > 1 else "next turn") if sim.turn < e.due else ("%d turn%s left" % [e.until - sim.turn, "" if e.until - sim.turn == 1 else "s"])]

static func brew(sim, kind, place, grade = 1):
 var row = KINDS[kind]
 var e = {"kind": kind, "scale": row[0], "place": place, "grade": grade, "due": sim.turn + 3 + row[2], "until": sim.turn + 3 + row[2] + row[3]}
 all(sim).append(e)
 return e

static func round_(sim, often):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, "tempest"])
 for e in all(sim).duplicate():
  if sim.turn == e.due: strike(sim, e, rng)
  elif raging(sim, e): wear(sim, e, 0.3)
  if sim.turn >= e.until:
   leave(sim, e)
   all(sim).erase(e)
 if often <= 0.0: return
 # They come where people are. An empty sky storms as well, but nobody is there to tell of it.
 for scale in ["planetary", "stellar", "galactic"]:
  var spots = {}
  for f in sim.players:
   if not f.has("realm") or not sim.Realms.open(sim, f, scale): continue
   for k in f.realm.built.keys() + f.space.sites.keys() + f.realm.claims.keys() + f.stars.colonies.keys() + f.stars.get("galaxies", {}).keys() + [sim.system.bodies[2].name]:
    if sim.Realms.kind(sim, scale, k) != "" and here(sim, k).is_empty(): spots[k] = true
  if spots.is_empty() or rng.randf() > often * minf(0.1, 0.025 + 0.007 * spots.size()): continue
  var k = spots.keys()[rng.randi() % spots.size()]
  var fit = KINDS.keys().filter(func(n): return KINDS[n][0] == scale and sim.Realms.kind(sim, scale, k) in KINDS[n][1] and n != "Supernova" and not (n in ["Ion storm", "Dark tide"] and sim.Realms.home(sim, k)))
  if scale == "stellar" and rng.randf() < 0.12:
   var old = giant(sim, k)
   if old:
    brew(sim, "Supernova", old, sim.hazards.roll(sim, "Supernova", rng))
    continue
  if fit:
   var kind = fit[rng.randi() % fit.size()]
   brew(sim, kind, k, sim.hazards.roll(sim, kind, rng))

## A star near this one that is ready to die, and that nobody lives by.
static func giant(sim, near):
 var gx = sim.galaxy
 var from = gx.systems[gx.find(near)].pos
 for s in gx.systems:
  if s.kind != "Star" or s.cls not in ["O", "B", "A"] or s.name == near or s.pos.distance_to(from) > 4000.0: continue
  if sim.Starfolk.at(sim, s.name) or sim.Realms.home(sim, s.name) or sim.players.any(func(f): return f.has("realm") and sim.Armada.holds(sim, f, "stellar", s.name)): continue
  return s.name
 return ""

static func reach(sim, e):
 if e.kind != "Supernova": return [e.place]
 var gx = sim.galaxy
 var from = gx.systems[gx.find(e.place)].pos
 return gx.systems.filter(func(s): return s.pos.distance_to(from) <= 4000.0).map(func(s): return s.name)

static func strike(sim, e, rng):
 var row = KINDS[e.kind]
 var gone = wear(sim, e, 1.0)
 for place in reach(sim, e):
  if e.kind == "Supernova" and sim.Realms.home(sim, place): continue
  for f in sim.players:
   if not f.has("realm"): continue
   var part = shelter(sim, f, e.scale, place)
   var hit = false
   var lost = []
   if row[6] and not sim.Realms.home(sim, place):
    for n in row[6]:
     var can = sim.Realms.stands(f, place).filter(func(k): return k not in sim.Realms.WONDERS and k not in SHIELDS.values())
     if can and rng.randf() < 0.8 * part * force(e):
      lost.append(can[rng.randi() % can.size()])
      f.realm.built[place].erase(lost.back())
   hit = sim.Realms.stands(f, place) or sim.Armada.holds(sim, f, e.scale, place)
   if not hit and not lost: continue
   var msg = "%s struck %s" % [named(sim, e), place]
   var dead = roundi(gone.get([f.id, place], 0.0))
   if dead: msg += "   ·   %d %s lost" % [dead, "resident" if dead == 1 else "residents"]
   if lost: msg += "   ·   " + ", ".join(lost.slice(0, 2).map(func(k): return k + " destroyed"))
   if part < 1.0: msg += "   ·   the shield took most of it"
   sim.log_event(f.id, msg)
   # It stands among the disasters of the turn, with a place in the sky and none on the ground.
   sim.hazards.recent.append({"kind": e.kind, "at": -1, "place": place, "scale": e.scale, "city": place, "owner": f.id, "sev": e.get("grade", 1) + 1, "grade": e.get("grade", 1), "path": [-1], "msg": msg})
 if e.kind == "Supernova":
  sim.Doom.ruins(sim)[e.place] = {"kind": "Neutron star", "turn": sim.turn, "by": -1}
  sim.Doom.mend(sim, e.place)

## People and ships suffer while it lasts, most of all at the first blow.
static func wear(sim, e, much):
 var row = KINDS[e.kind]
 var gone = {}
 for place in reach(sim, e): for f in sim.players:
  if not f.has("realm"): continue
  var part = shelter(sim, f, e.scale, place) * much * force(e)
  if row[4] and not sim.Realms.home(sim, place) and f.realm.get("folk", {}).has(place):
   var share = 0.02 if e.kind == "Star plague" and sim.has("Regenerative Medicine", f) else row[4]
   var were = f.realm.folk[place].n
   f.realm.folk[place].n = maxf(0.5, were * (1.0 - minf(0.8, share * part)))
   gone[[f.id, place]] = were - f.realm.folk[place].n
  if row[5]: for s in sim.Realms.fleet_at(f, e.scale, place):
   s.unit.hp = maxi(5, s.unit.hp - int(row[5] * part))
 return gone

static func leave(sim, e):
 for f in sim.players:
  if not f.has("realm") or not (sim.Realms.stands(f, e.place) or sim.Armada.holds(sim, f, e.scale, e.place)): continue
  var got = KINDS[e.kind][8]
  for k in got:
   if k == "growth":
    if f.realm.get("folk", {}).has(e.place): f.realm.folk[e.place].n += got[k]
   else: sim.Realms.put(sim, f, e.place, k, got[k])
  if got: sim.log_event(f.id, "%s has passed at %s   ·   it left %s" % [e.kind, e.place, ", ".join(got.keys().map(func(k): return "%d %s" % [got[k], "new residents" if k == "growth" else k.to_lower()]))])
  # A sickness goes home with whoever trades there.
  if e.kind == "Star plague": for s in f.realm.fleet: if s.has("route") and s.scale == "stellar" and e.place in [s.route.a, s.route.b]:
   var other = s.route.b if s.route.a == e.place else s.route.a
   if here(sim, other).is_empty() and not sim.Realms.home(sim, other) and hash([sim.turn, other]) % 3 == 0: brew(sim, "Star plague", other)
