extends RefCounted
## The great weapons of the ages to come, from a beam that picks out one regiment to the end of a galaxy. Each is a unit,
## laid down at the shipyard of its age and moved from place to place like any other. It fires only beside a warship or a
## battery of yours. Most are spent when they fire. Using one is an act of war, and nobody who uses the worst is forgiven.

## name: [map, discovery, {what it is built of}, what it is aimed at, turns to ready again or 0 when it is used up, what it does, sign, how far the others recoil]
const ARMS = {
"Space laser": ["planetary", "Lasers", {"Components": 1, "Energy": 6}, "City", 2, "A beam from orbit burns the troops in a city and cuts its walls", "Satellite", 0],
"Orbital strike": ["planetary", "Megastructural Engineering", {"Components": 3, "Energy": 6}, "City", 0, "Metal rods fall from orbit: defenses, a building and the works around the city are gone", "Missile silo", 4],
"Disaster engine": ["planetary", "Climate Control", {"Components": 2, "Energy": 10}, "City", 5, "Looses a storm, quake, flood or drought of the worst grade on an enemy city", "Environment", 10],
"Asteroid impact": ["planetary", "Planetary Engineering", {"Components": 4, "Energy": 12}, "City", 0, "Steers an asteroid down beside a city. The crater stays for good", "Star", 18],
"Antimatter bomb": ["planetary", "Antimatter", {"Components": 3, "Antimatter": 3}, "City", 0, "Levels a city and everything within two tiles", "Bomb", 25],
"World breaker": ["planetary", "Stellar Engineering Science", {"Components": 10, "Energy": 60, "Antimatter": 6}, "World", 0, "Breaks a planet or moon apart", "Black hole", 40],
"Nova bomb": ["stellar", "Stellar Megastructures", {"Components": 10, "Antimatter": 14}, "Star", 0, "The star explodes. Its worlds burn, and living worlds nearby suffer", "Star", 60],
"Black hole weapon": ["stellar", "Black Hole Singularity", {"Components": 12, "Antimatter": 18}, "Star", 0, "The star falls in on itself and takes its whole system along", "Black hole", 60],
"Galaxy breaker": ["galactic", "Universal Law", {"Components": 16, "Dark energy": 25}, "Galaxy", 0, "Feeds a galaxy to the black hole at its heart", "Black hole", 80]}
const STORMS = ["Earthquake", "Hurricane", "Eruption", "Tornado", "Flood", "Drought", "Blizzard", "Wildfire"]

## Which of the maps its target is on.
static func scale_of(k): return ARMS[k][0]
static func ruins(sim):
 if not sim.options.has("ruins"): sim.options.ruins = {}
 return sim.options.ruins
static func ruin(sim, place): return sim.options.get("ruins", {}).get(place, {}).get("kind", "")

## Everything unmade or remade so far is unmade again when a saved game comes back.
static func restore(sim):
 for k in ruins(sim): mend(sim, k)

static func mend(sim, k):
 var e = ruins(sim)[k]
 var i = sim.galaxy.find(k)
 if i < 0: return
 var s = sim.galaxy.systems[i]
 s.kind = e.kind
 s.worlds = e.get("worlds", 0)
 s.habitable = e.get("habitable", 0)
 if e.kind == "Star": s.cls = "F"
 sim.suns.erase(k)
 if e.kind != "Star": sim.galaxy.polities = sim.galaxy.polities.filter(func(q): return q.home != i)

## The cities a weapon in orbit can find. You need not be at war with whoever lives there. After the shot you will be.
static func targets(sim, f):
 return sim.cities.filter(func(c): return c.owner != f.id and c.owner < sim.players.size() and (c.at in f.seen or "Satellite" in f.projects))

## Whatever aims it: a warship lying beside it, or guns that stand there.
static func platform(sim, f, s):
 for k in sim.Armada.GUARDS: if k in sim.Realms.stands(f, s.at): return k
 for x in sim.Realms.fleet_at(f, s.scale, s.at): if x != s and sim.Armada.spec(sim, x.unit.kind)[7] == "Space" and sim.Armada.warship(sim, x): return sim.unit_name(x.unit)
 return ""

## Whether it could be fired at all from where it lies.
static func ready(sim, f, s):
 var row = ARMS[s.unit.kind]
 if s.to: return "Still under way"
 if s.scale != row[0]: return "Fires on the %s map" % {"planetary": "solar system", "stellar": "galaxy", "galactic": "cosmic web"}[row[0]]
 if s.get("ready", 0) > sim.turn: return "Ready again in %d turns" % (s.ready - sim.turn)
 if platform(sim, f, s) == "": return "Needs a warship or a battery of yours beside it"
 return ""

static func check(sim, f, s, place, city = null):
 var why = ready(sim, f, s)
 if why: return why
 match ARMS[s.unit.kind][3]:
  "City":
   if sim.Realms.kind(sim, "planetary", s.at) != "Home": return "Bring it into orbit over your home world"
   if city == null or city not in targets(sim, f): return "No foreign city in sight"
   return ""
  "World":
   if sim.Realms.home(sim, place): return "Everyone you know lives here"
   if sim.Realms.kind(sim, "planetary", place) not in ["Terrestrial", "Moon", "Dwarf", "Gas giant", "Ice giant"]: return "Choose a planet or a moon"
  "Star":
   if sim.Realms.home(sim, place): return "This is the star you live by"
   if sim.Realms.kind(sim, "stellar", place) not in ["Star", "Binary"]: return "Choose a star"
   if not f.stars.probed.has(place): return "Survey it first"
  "Galaxy":
   if sim.cosmos.find(place) <= 0: return "Choose another galaxy"
   if ruin(sim, place): return "Nothing is left there"
   if not f.stars.get("charted", {}).has(place): return "Chart this galaxy first"
 if place == s.at: return "" if ARMS[s.unit.kind][3] == "World" else "Fire it from another place"
 return "" if place in sim.Armada.within(sim, s) else "Out of range. Move it closer"

## Everything it could be fired at from where it lies, for the marks on the map.
static func prey(sim, f, s): return [] if ARMS[s.unit.kind][3] == "City" or ready(sim, f, s) else (sim.Armada.within(sim, s) + [s.at]).filter(func(k): return check(sim, f, s, k) == "")

## Let one go. What is to be seen of it is left in sim.dooms.
static func fire(sim, f, s, place, city = null, storm = "Earthquake"):
 var why = check(sim, f, s, place, city)
 if why: return why
 var k = s.unit.kind
 var row = ARMS[k]
 if row[4]: s.ready = sim.turn + row[4]
 else: sim.Realms.state(f).fleet.erase(s)
 var word = {"kind": k, "place": place, "by": f.id, "at": -1, "victim": -1, "storm": ""}
 if row[3] == "City":
  sim.Armada.wage(sim, f, sim.players[city.owner], "%s used a %s on %s" % [sim.label(f.id), k.to_lower(), city.name])
  ground(sim, f, k, city, storm, word)
 else: unmake(sim, f, k, place)
 sim.dooms.append(word)
 recoil(sim, f, k, row[7], city.owner if city else -1)
 return ""

static func ground(sim, f, k, c, storm, word):
 var g = sim.players[c.owner]
 var guarded = g.has("realm") and (g.realm.get("guard", false) or sim.Armada.shield(sim, g, sim.system.bodies[2].name) > 0.0)
 var part = 0.4 if guarded else 1.0
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, k, c.at])
 word.at = c.at
 word.victim = c.owner
 match k:
  "Space laser":
   c.hp = maxi(1, c.hp - int(55 * part))
   for u in sim.units.duplicate():
    if u.at != c.at or u.owner == f.id: continue
    u.hp -= int(65 * part)
    if u.hp <= 0: sim.units.erase(u)
  "Orbital strike":
   c.hp = maxi(1, c.hp - int(95 * part))
   c.armor = 0
   c.pop = maxi(1, int(c.pop * (1.0 - 0.14 * part)))
   if c.has("people"): c.people = maxf(0.2, c.people * (1.0 - 0.14 * part))
   c.census = c.pop
   for i in sim.world.tiles[c.at].adj: if sim.world.tiles[i].owner == c.owner: sim.Strike.wreck(sim, i)
   var can = c.built.filter(func(b): return b not in sim.WONDERS and c.get("sites", {}).get(b, -1) < 0)
   if can and not guarded: c.built.erase(can.back())
  "Disaster engine":
   word.storm = storm
   sim.hazards.strike(sim, storm, c, c.at, 1 if guarded else 2, rng)
  "Asteroid impact":
   var near = sim.world.tiles[c.at].adj.filter(func(i): return not sim.world.tiles[i].water)
   var spot = near[rng.randi() % near.size()] if near else c.at
   word.at = spot
   word.storm = "Meteorite"
   sim.hazards.strike(sim, "Meteorite", c, spot, 1 if guarded else 2, rng)
   c.hp = maxi(1, c.hp - int(70 * part))
  "Antimatter bomb":
   sim.Strike.blast(sim, {"owner": f.id, "kind": k}, c.at, 1 if guarded else 2)
 sim.work_cache.clear()
 sim.log_event(f.id, "%s used on %s%s" % [k, c.name, "   ·   their orbital defenses took the worst of it" if guarded else ""], c.at)
 if k != "Antimatter bomb": sim.log_event(g.id, "%s used a %s on %s" % [sim.label(f.id), k.to_lower(), c.name], c.at)

## A world, a star or a galaxy, with all that anyone had there.
static func unmake(sim, f, k, place):
 var R = sim.Realms
 var star = ARMS[k][3] == "Star"
 var all = ARMS[k][3] == "Galaxy"
 var gone = func(p): return p == place or star and str(p).begins_with(place + " ") or all and sim.galaxy.place_of(str(p).get_slice(" ", 0)) == place
 for g in sim.players:
  var hit = false
  if g.has("realm"):
   var r = g.realm
   for bag in ["built", "claims", "stores", "raid", "folk"]: for p in r.get(bag, {}).keys(): if gone.call(p):
    hit = hit or bag in ["built", "claims"]
    r[bag].erase(p)
   for s in r.fleet.duplicate():
    if gone.call(s.at) and not s.to:
     r.fleet.erase(s)
     hit = true
    elif s.has("route") and (gone.call(s.route.a) or gone.call(s.route.b)) or s.to and (gone.call(s.to) or s.get("path", []).any(func(e): return gone.call(e[0]))):
     s.path = []
     s.erase("route")
     s.at = sim.system.bodies[2].name if s.scale == "planetary" else (sim.galaxy.systems[sim.galaxy.home].name if s.scale == "stellar" else "Home galaxy")
     s.to = ""
   for list in ["work", "yard"]: if r.has(list): r[list] = r[list].filter(func(w): return not gone.call(w.place))
  if g.has("space"):
   for bag in ["sites", "worlds"]: for p in g.space.get(bag, {}).keys(): if gone.call(p):
    hit = true
    g.space[bag].erase(p)
   g.space.missions = g.space.missions.filter(func(m): return not gone.call(m.target))
  if g.has("stars"):
   if g.stars.colonies.has(place): hit = true
   g.stars.colonies.erase(place)
   if g.stars.has("charted"): g.stars.charted.erase(place)
   if g.stars.get("galaxies", {}).has(place):
    hit = true
    g.stars.galaxies.erase(place)
   if g.stars.has("voyages"): g.stars.voyages = g.stars.voyages.filter(func(v): return not gone.call(v.target))
   if g.stars.has("expeditions"): g.stars.expeditions = g.stars.expeditions.filter(func(v): return not gone.call(v.target))
  if hit and g != f:
   sim.log_event(g.id, "%s destroyed %s, and everything of yours there is lost" % [sim.label(f.id), place])
   sim.remember(g, f.id, 60.0, "%s destroyed %s" % [sim.label(f.id), place])
   sim.Armada.wage(sim, f, g, "%s destroyed %s" % [sim.label(f.id), place])
 if star:
  var i = sim.galaxy.find(place)
  for q in sim.galaxy.polities: if q.home == i:
   for g in sim.players: if g.has("stars") and g.stars.get("contacts", {}).has(q.name): g.stars.contacts.erase(q.name)
   sim.log_event(f.id, "The %s are no more" % q.name)
  for s in sim.galaxy.systems:
   if k == "Nova bomb" and s.habitable and s.name != "Home" and s.pos.distance_to(sim.galaxy.systems[i].pos) < 2500.0: s.habitable -= 1
 ruins(sim)[place] = {"kind": {"World": "Ruins", "Star": "Black hole" if k == "Black hole weapon" else "Neutron star", "Galaxy": "Void"}[ARMS[k][3]], "turn": sim.turn, "by": f.id}
 if star: mend(sim, place)
 sim.log_event(f.id, "%s is gone" % place)

## The rest of the world does not forget, and neither do the peoples among the stars.
static func recoil(sim, f, k, much, victim):
 if much == 0 or k == "Antimatter bomb":
  if much: sim.statecraft.outrage(sim, f.id, "used an " + k.to_lower())
  return
 for g in sim.players:
  if g == f or g.id == victim: continue
  g.opinion[f.id] -= much / 2
  sim.remember(g, f.id, much * 0.5, "%s used a %s" % [sim.label(f.id), k.to_lower()])
 if much >= 40: for q in sim.ties.contacts(f).values(): q.rel -= much
 if much >= 10: sim.statecraft.outrage(sim, f.id, "used a " + k.to_lower())

## A computer people at war builds one now and then, and lets it go. None of them ends worlds.
static func think(sim, f):
 if (sim.turn + f.id * 2) % 4 or f.war.is_empty(): return
 var prey = targets(sim, f).filter(func(c): return c.owner in f.war)
 if prey.is_empty(): return
 prey.sort_custom(func(a, b): return a.pop > b.pop)
 # The worst are kept for those who have been wronged.
 var grim = f.get("grudges", {}).get(prey[0].owner, 0.0) >= 12.0
 for s in sim.Realms.state(f).fleet.duplicate():
  if not ARMS.has(s.unit.kind) or ARMS[s.unit.kind][3] != "City" or ARMS[s.unit.kind][7] >= 10 and not grim: continue
  if fire(sim, f, s, s.at, prey[0], STORMS[(sim.turn + f.id) % STORMS.size()]) == "": return
 var hub = sim.system.bodies[2].name
 if not sim.Realms.queue(f, hub).is_empty() or sim.Realms.state(f).fleet.any(func(s): return ARMS.has(s.unit.kind)): return
 for k in ["Antimatter bomb", "Asteroid impact", "Disaster engine", "Orbital strike", "Space laser"]:
  if ARMS[k][7] >= 10 and not grim: continue
  if sim.Armada.build_check(sim, f, k, hub, "planetary") == "" and sim.Realms.dues(sim, f, k, hub) == "": return sim.Realms.ship(sim, f, k, hub)
