extends RefCounted
## The great weapons of the ages to come, from a beam that picks out one regiment to the end of a galaxy. Each needs
## its own discovery, and what it is fed must lie at home. Nobody who uses the worst of them is forgiven.

## name: [map, discovery, {what it is fed}, what it is aimed at, turns to ready again, what it does, sign, how far the others recoil]
const ARMS = {
"Space laser": ["planetary", "Lasers", {"Components": 1, "Energy": 6}, "City", 2, "A beam from orbit burns the troops in a city and cuts its walls", "Satellite", 0],
"Orbital strike": ["planetary", "Megastructural Engineering", {"Components": 3, "Energy": 6}, "City", 3, "Metal rods fall from orbit: defenses, a building and the works around the city are gone", "Missile silo", 4],
"Disaster engine": ["planetary", "Climate Control", {"Components": 2, "Energy": 10}, "City", 5, "Looses a storm, quake, flood or drought of the worst grade on an enemy city", "Environment", 10],
"Asteroid impact": ["planetary", "Planetary Engineering", {"Components": 4, "Energy": 12}, "City", 8, "Steers an asteroid down beside a city. The crater stays for good", "Star", 18],
"Antimatter bomb": ["planetary", "Antimatter", {"Components": 3, "Antimatter": 3}, "City", 6, "Levels a city and everything within two tiles", "Bomb", 25],
"World breaker": ["planetary", "Stellar Engineering Science", {"Components": 10, "Energy": 60, "Antimatter": 6}, "World", 12, "Breaks a planet or moon apart. A Dreadmoon needs no antimatter for it", "Black hole", 40],
"Nova bomb": ["stellar", "Stellar Megastructures", {"Components": 10, "Antimatter": 14}, "Star", 15, "The star explodes. Its worlds burn, and living worlds nearby suffer", "Star", 60],
"Black hole weapon": ["stellar", "Black Hole Singularity", {"Components": 12, "Antimatter": 18}, "Star", 15, "The star falls in on itself and takes its whole system along", "Black hole", 60],
"Galaxy breaker": ["galactic", "Universal Law", {"Components": 16, "Dark energy": 40}, "Galaxy", 25, "Feeds a galaxy to the black hole at its heart", "Black hole", 80]}
const STORMS = ["Earthquake", "Hurricane", "Eruption", "Tornado", "Flood", "Drought", "Blizzard", "Wildfire"]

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

static func price(sim, f, k):
 var out = ARMS[k][2].duplicate()
 if k == "World breaker" and sim.Realms.has(f, "Dreadmoon"): out.erase("Antimatter")
 return out

## The enemy cities a weapon in orbit can find.
static func targets(sim, f):
 return sim.cities.filter(func(c): return c.owner in f.war and (c.at in f.seen or "Satellite" in f.projects))

static func check(sim, f, k, place):
 var row = ARMS[k]
 if not sim.has(row[1], f): return "Requires " + row[1]
 var ready = sim.Realms.state(f).get("arms", {}).get(k, 0)
 if ready > sim.turn: return "Ready again in %d turns" % (ready - sim.turn)
 var at = sim.system.bodies[2].name
 match row[3]:
  "City": if targets(sim, f).is_empty(): return "No enemy city in sight. Weapons need a war"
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
 var fed = price(sim, f, k)
 for m in fed: if sim.Realms.purse(sim, f, m, at) < fed[m]: return "Needs %d %s at home, has %d" % [fed[m], m.to_lower(), sim.Realms.purse(sim, f, m, at)]
 return ""

## Let one go. What is to be seen of it is left in sim.dooms.
static func fire(sim, f, k, place, city = null, storm = "Earthquake"):
 var why = check(sim, f, k, place)
 if why: return why
 var row = ARMS[k]
 if row[3] == "City" and (city == null or city not in targets(sim, f)): return "No such enemy city"
 var fed = price(sim, f, k)
 for m in fed: sim.Realms.charge(sim, f, m, fed[m], sim.system.bodies[2].name)
 var r = sim.Realms.state(f)
 if not r.has("arms"): r.arms = {}
 r.arms[k] = sim.turn + row[4]
 var word = {"kind": k, "place": place, "by": f.id, "at": -1, "victim": -1, "storm": ""}
 if row[3] == "City": ground(sim, f, k, city, storm, word)
 else: unmake(sim, f, k, place)
 sim.dooms.append(word)
 recoil(sim, f, k, row[7], city.owner if city else -1)
 return ""

static func ground(sim, f, k, c, storm, word):
 var g = sim.players[c.owner]
 var guarded = g.has("realm") and (g.realm.get("guard", false) or "Orbital battery" in sim.Realms.stands(g, sim.system.bodies[2].name))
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
 var gone = func(p): return p == place or star and str(p).begins_with(place + " ")
 for g in sim.players:
  var hit = false
  if g.has("realm"):
   var r = g.realm
   for bag in ["built", "claims", "stores", "raid"]: for p in r.get(bag, {}).keys(): if gone.call(p):
    hit = hit or bag in ["built", "claims"]
    r[bag].erase(p)
   for s in r.fleet.duplicate():
    if gone.call(s.at) and not s.to:
     r.fleet.erase(s)
     hit = true
    elif s.has("route") and (gone.call(s.route.a) or gone.call(s.route.b)) or s.to and gone.call(s.to):
     s.erase("route")
     s.at = sim.system.bodies[2].name if s.scale == "planetary" else sim.galaxy.systems[sim.galaxy.home].name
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
   if g.stars.has("voyages"): g.stars.voyages = g.stars.voyages.filter(func(v): return not gone.call(v.target))
   if g.stars.has("expeditions"): g.stars.expeditions = g.stars.expeditions.filter(func(v): return not gone.call(v.target))
  if hit and g != f:
   sim.log_event(g.id, "%s destroyed %s, and everything of yours there is lost" % [sim.label(f.id), place])
   sim.remember(g, f.id, 60.0, "%s destroyed %s" % [sim.label(f.id), place])
   if f.id not in g.war: g.war.append(f.id)
   if g.id not in f.war: f.war.append(g.id)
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

## A computer people at war lets one go now and then. None of them ends worlds.
static func think(sim, f):
 if (sim.turn + f.id * 2) % 4 or f.war.is_empty(): return
 var prey = targets(sim, f).filter(func(c): return c.owner < sim.players.size())
 if prey.is_empty(): return
 prey.sort_custom(func(a, b): return a.pop > b.pop)
 for k in ["Antimatter bomb", "Asteroid impact", "Disaster engine", "Orbital strike", "Space laser"]:
  # The worst are kept for those who have been wronged.
  if ARMS[k][7] >= 10 and f.get("grudges", {}).get(prey[0].owner, 0.0) < 12.0: continue
  if check(sim, f, k, "") == "":
   fire(sim, f, k, "", prey[0], STORMS[(sim.turn + f.id) % STORMS.size()])
   return
