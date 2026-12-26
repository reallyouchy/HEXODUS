extends RefCounted
## Everyone out there who is not one of the players, and lives by the same rules. Empires hold stars, build fleets, keep
## treaties and go to war, as the peoples of the home world do. Free ports are the city states of space: they take envoys,
## ask favours and serve whoever stands first with them. Corsairs are its barbarians, with a chief, a den and a price.
const SPHERE = "stellar"
## Free ports: what they are known for, and what comes of being their patron.
const PORTS = {
"Trade": [{"Gold": 9}, "+9 gold a turn"], "Learning": [{"sch": 9}, "+9 science a turn"], "Shipwrights": [{"Components": 1}, "+1 component a turn"], "Pilgrims": [{"culture": 6}, "+6 influence a turn"],
"Farmers": [{"food": 8}, "+8 food at home"], "Miners": [{"Antimatter": 1}, "+1 antimatter a turn"], "Mercenaries": [{}, "A warship joins you every 18 turns"]}
const PORT_NAMES = ["Threeways", "Lantern Rock", "Oss Anchorage", "Quiet Harbor", "Mirrormoor", "Tollgate", "Saint Ember", "Low Orbit", "Brine", "Farewell", "Kettle Drum", "Nine Lamps"]
const CLAN_NAMES = [["Red Wake", "ff5a40"], ["Hollow Fleet", "c08aff"], ["Rust Kings", "e08a3a"], ["Night Tithe", "6f86ff"], ["Bone Sails", "e8e0c8"], ["Grinning Sun", "ffd23a"]]
const ALL_BASES = ["Strider", "Winged", "Cephalid", "Mantid", "Saurian", "Fungal", "Crystalline", "Colossus", "Radial", "Myriapod", "Floater", "Swarm", "Machine", "Rooted", "Shelled", "Serpent"]
## How a leader rules: [title, what they care for, what they say in greeting, in friendship, and in anger].
const TEMPERS = [
["Merchant prince", "trade", "Every star has a price. Let us find yours.", "Our holds are open to you.", "You have cost me money. That is worse than blood."],
["Oracle", "wonders", "We have dreamed of your arrival, though not of your ships.", "Your works sing to us.", "The dream ends badly for you."],
["War leader", "strength", "Show me your fleet, then we talk.", "You fight well. Stand beside us.", "Good. I was growing bored."],
["Gardener", "peace", "Tread softly. Things are growing here.", "Your roots and ours may share this soil.", "We prune what sickens."],
["Archivist", "learning", "Your history is short. Tell it to us.", "Our shelves are yours to walk.", "You will be a footnote."],
["Speaker for many", "friends", "We greet you, all of us at once.", "We count you among our number.", "We have voted. It was not close."],
["Admiral", "strength", "State your course and your cargo.", "Our patrols will watch your lanes.", "All ships, weapons free."],
["Shepherd of worlds", "growth", "How many live under your sun?", "May your cradles stay full.", "Your people deserve a better keeper."],
["Exile", "peace", "We lost one home already. Do not crowd this one.", "We had forgotten what neighbours were.", "Then we lose nothing by burning yours."],
["Engine of state", "wonders", "Query: purpose of visit.", "Cooperation is efficient.", "Conflict resolved to be cheaper."]]
const CARES = {"trade": "Likes those who trade among the stars", "wonders": "Admires great works in space", "strength": "Respects a strong fleet", "peace": "Dislikes those who are at war", "learning": "Admires those who have surveyed much", "friends": "Likes those with many treaties", "growth": "Admires many settled worlds"}
const CHIEFS = ["Captain", "Reaver", "Old", "Queen", "Baron", "Mother"]
const BITS = ["vor", "ael", "kith", "uun", "sha", "ro", "mek", "ith", "oss", "ya", "gral", "ten", "qu", "ima", "zet", "lo"]
const WANTS = {"route": "Open a trade route to %s", "corsairs": "Destroy a corsair ship", "claim": "Hold 2 more star systems", "wonder": "Raise another wonder in space", "survey": "Survey 12 more star systems", "gate": "Raise a star gate"}

static func all(sim):
 if not sim.options.has("starfolk"): sim.options.starfolk = {}
 return sim.options.starfolk

static func name_of(r, title = ""):
 var w = BITS[r.randi() % BITS.size()] + BITS[r.randi() % BITS.size()] + (BITS[r.randi() % BITS.size()] if r.randf() < 0.4 else "")
 return (title + " " if title else "") + w.capitalize()

## Those who are out there from the start, and those who are met when a galaxy is entered.
static func muster(sim):
 var rows = all(sim)
 var gx = sim.galaxy
 for q in gx.polities:
  if not q.has("home") or rows.has(q.name): continue
  var r = sim.Aliens.rng(sim, q.name, "court")
  rows[q.name] = {"kind": "empire", "seat": gx.systems[q.home].name, "scale": SPHERE, "color": q.color, "leader": name_of(r), "temper": r.randi() % TEMPERS.size(), "stars": [], "fleet": [], "war": {}, "wealth": 0.0}
 if not sim.options.get("aliens", true): return
 var rng = sim.Aliens.rng(sim, "lanes", "ports")
 var used = rows.values().map(func(e): return e.seat)
 var spot = func(near, far, kinds):
  var fit = range(1, gx.systems.size()).filter(func(i): return i != gx.home and not gx.systems[i].has("in") and gx.systems[i].kind in kinds and gx.systems[i].name not in used and gx.distance(i) >= near and gx.distance(i) <= far and gx.polity_of(i) == null)
  if fit.is_empty(): return ""
  var k = gx.systems[fit[rng.randi() % fit.size()]].name
  used.append(k)
  return k
 if not sim.options.get("ports_set", false):
  sim.options.ports_set = true
  for n in [0, 4, 7, 11][clampi(int(sim.options.get("ports", 2)), 0, 3)]:
   var at = spot.call(4000.0 + 2500.0 * n, 16000.0 + 5000.0 * n, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula"])
   if at == "": continue
   rows[PORT_NAMES[n]] = {"kind": "port", "seat": at, "scale": SPHERE, "color": "ffe0a0", "leader": name_of(rng, "Harbormaster"), "trade": PORTS.keys()[n % PORTS.size()], "base": ALL_BASES[rng.randi() % ALL_BASES.size()], "stars": [], "fleet": [], "war": {}, "envoys": {}, "wants": {}, "hp": 100.0}
  for n in [0, 3, 6][clampi(int(sim.options.get("corsairs", 1)), 0, 2)]:
   var row = CLAN_NAMES[n]
   var scale = "planetary" if n == 1 else SPHERE
   var at = spot.call(9000.0, 34000.0, ["Nebula", "Black hole", "Neutron star", "Star cluster", "Star"]) if n != 1 else sim.system.part("Belt")
   if at: rows[row[0]] = {"kind": "corsair", "seat": at, "scale": scale, "color": row[1], "leader": name_of(rng, CHIEFS[rng.randi() % CHIEFS.size()]), "base": ALL_BASES[rng.randi() % ALL_BASES.size()], "stars": [], "fleet": [], "war": {}, "loot": 20, "truce": {}, "hp": 100.0}

static func row(sim, name): return all(sim).get(name)
## What a people looks like. Empires take their body from the world they come from.
static func body(sim, name):
 var q = sim.galaxy.polity(name)
 var e = row(sim, name)
 return sim.Aliens.species(sim, q if q else {"name": name, "base": e.base} if e and e.has("base") else {"name": name})
static func live(sim, name):
 var e = row(sim, name)
 return e != null and not e.get("fallen", false)

## Whoever lives at a star, holds it or hides there.
static func at(sim, place):
 for n in all(sim): if live(sim, n) and (all(sim)[n].seat == place or place in all(sim)[n].stars): return n
 return ""
static func ours(sim, scale): return all(sim).keys().filter(func(n): return live(sim, n) and all(sim)[n].scale == scale)

## Whether a people is known to a player: met by treaty for an empire, seen for the rest.
static func known(sim, f, name):
 var e = row(sim, name)
 if e == null: return false
 if e.kind == "empire": return sim.ties.contacts(f).has(name)
 return e.scale == "planetary" and (f.space.probed.has(e.seat) or f.id in e.war) or f.stars.probed.has(e.seat) or f.id in e.war

static func hostile(sim, f, name):
 var e = row(sim, name)
 if e == null or e.get("fallen", false): return false
 if e.kind == "corsair": return e.truce.get(f.id, -1) < sim.turn
 return e.war.has(f.id)

static func rel(sim, f, name):
 var c = sim.ties.contacts(f)
 return c[name].rel if c.has(name) else 0

# ---- ships

static func power(sim, x): return maxf(5.0, sim.Armada.spec(sim, x.unit.kind)[2] * x.unit.hp / 100.0 * (1.0 + 0.1 * x.unit.get("rank", 0)))
static func force(sim, name): return all(sim)[name].fleet.reduce(func(n, x): return n + power(sim, x), 0.0)
static func age(sim, name):
 var q = sim.galaxy.polity(name)
 if q: return sim.Aliens.age(sim, q)
 return 14 if sim.turn > 240 else 13
static func kinds(sim, e, far): return ["Orbital interceptor", "Boarding sloop", "Rail destroyer"] if e.scale == "planetary" else (["Escort corvette", "Void raider", "Warp frigate"] if far < 14 else ["Void raider", "Star cruiser", "Lance cruiser"])
static func launch(sim, name, kind = ""):
 var e = all(sim)[name]
 sim.uid += 1
 var list = kinds(sim, e, age(sim, name))
 if kind == "": kind = list[(sim.uid + sim.turn) % list.size()]
 e.fleet.append({"unit": {"owner": -1, "kind": kind, "hp": 100, "xp": 0, "rank": 0, "uid": sim.uid}, "at": e.seat, "to": "", "since": sim.turn, "due": sim.turn, "scale": e.scale, "folk": name})
 return e.fleet.back()
static func fleets(sim, scale, place):
 var out = []
 for n in all(sim): for x in all(sim)[n].fleet: if x.scale == scale and x.at == place and not x.to: out.append([n, x])
 return out

const NOBODY = {"projects": [], "tech": [], "realm": {"built": {}}}
static func sail(sim, x, goal):
 var path = sim.Armada.way(sim, NOBODY, x, goal)
 if path.is_empty(): return
 x.path = path.map(func(p): return [p[0], p[1] + sim.turn])
 sim.Armada.depart(sim, x)

# ---- fighting them. These stand in for the parts of Armada that deal with another player.

static func foes(sim, f, scale, place):
 var out = []
 for n in all(sim):
  if not hostile(sim, f, n): continue
  var e = all(sim)[n]
  if e.scale != scale: continue
  for x in e.fleet: if x.at == place and not x.to: out.append({"who": -1, "folk": n, "fleet": x})
 out.sort_custom(func(a, b): return power(sim, a.fleet) > power(sim, b.fleet))
 if out.is_empty(): for n in all(sim):
  var e = all(sim)[n]
  if e.scale == scale and hostile(sim, f, n) and (place in e.stars or e.kind != "empire" and e.seat == place): out.append({"who": -1, "folk": n, "town": true})
 return out

static func walls(sim, e, place): return (120.0 if e.kind == "port" else 80.0) * e.hp / 100.0 if e.seat == place else 70.0
static func odds(sim, mine, foe, place, far):
 var e = all(sim)[foe.folk]
 if foe.has("town"): return "Storms %s of the %s   ·   strength %d against %d" % [place, foe.folk, mine, walls(sim, e, place)]
 var theirs = power(sim, foe.fleet)
 var deal = clampi(int(42.0 * mine / theirs * (0.7 if far else 1.0)), 8, 100)
 return "%s of the %s   ·   they lose about %d HP, you lose about %d" % [foe.fleet.unit.kind, foe.folk, deal, 0 if far or deal >= foe.fleet.unit.hp else clampi(int(32.0 * theirs / mine), 5, 90)]

static func fight(sim, f, s, foe, place, far, mine):
 var e = all(sim)[foe.folk]
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, s.unit.uid, place])
 s.flash = sim.turn
 if foe.has("town"):
  var hold = walls(sim, e, place)
  if not far: s.unit.hp -= clampi(int(26.0 * hold / mine), 4, 60)
  if s.unit.hp <= 0: return sim.Realms.lost(sim, f, s, "at " + place)
  if e.seat != place:
   if not far and mine * rng.randf_range(0.7, 1.2) > hold * 0.7: take(sim, f, foe.folk, place)
   else: sim.log_event(f.id, "%s holds out against you" % place)
   return ""
  e.hp -= mine * 0.4 * (0.6 if far else 1.0)
  if e.hp > 0.0 or far:
   e.hp = maxf(1.0, e.hp)
   sim.log_event(f.id, "%s is under fire   ·   %d%% of its defenses left" % [place, e.hp])
   return ""
  fall(sim, f, foe.folk)
  return ""
 var x = foe.fleet
 var theirs = power(sim, x) * sim.Armada.edge(x.unit.kind, s.unit.kind)
 x.unit.hp -= clampi(int(42.0 * mine / theirs * (0.7 if far else 1.0) * rng.randf_range(0.8, 1.2)), 8, 100)
 if x.unit.hp > 0 and not far: s.unit.hp -= clampi(int(32.0 * theirs / mine * rng.randf_range(0.8, 1.2)), 5, 90)
 s.unit.xp = s.unit.get("xp", 0) + 3
 s.unit.rank = maxi(s.unit.get("rank", 0), mini(5, int(s.unit.xp / 9.0)))
 if x.unit.hp <= 0:
  e.fleet.erase(x)
  sim.honor(f, 5)
  sim.Realms.put(sim, f, place, "Components", 1)
  if e.kind == "corsair":
   f.stock.Gold = f.stock.get("Gold", 0) + 12
   f.realm.sunk = f.realm.get("sunk", 0) + 1
   # Every port within hail of the fight hears of it.
   for n in all(sim): if all(sim)[n].kind == "port" and sim.ties.contacts(f).has(n): sim.ties.contacts(f)[n].rel += 3
  sim.log_event(f.id, "%s destroyed a ship of the %s at %s%s" % [sim.unit_name(s.unit), foe.folk, place, "   ·   +12 gold" if e.kind == "corsair" else ""])
 if s.unit.hp <= 0: sim.Realms.lost(sim, f, s, "to the " + foe.folk)
 return ""

## A star of theirs that is not their home.
static func take(sim, f, name, place):
 all(sim)[name].stars.erase(place)
 sim.Realms.state(f).claims[place] = sim.turn
 f.stars.probed[place] = true
 sim.honor(f, 10)
 sim.log_event(f.id, "%s taken from the %s" % [place, name])

static func fall(sim, f, name):
 var e = all(sim)[name]
 if e.kind == "corsair":
  f.stock.Gold = f.stock.get("Gold", 0) + int(e.loot)
  sim.Realms.put(sim, f, e.seat, "Components", 4)
  sim.log_event(f.id, "The den of the %s is burned out   ·   %d gold and 4 components taken" % [name, e.loot])
  sim.honor(f, 25)
 else:
  sim.Realms.state(f).claims[e.seat] = sim.turn
  sim.log_event(f.id, "%s fell   ·   the free port at %s is yours" % [name, e.seat])
  for g in sim.players: if g.id != f.id: g.opinion[f.id] -= 6
  for n in all(sim): if all(sim)[n].kind == "port" and sim.ties.contacts(f).has(n): sim.ties.contacts(f)[n].rel -= 20
 e.fallen = true
 e.back = sim.turn + 40
 e.fleet = []

static func wage(sim, f, name, theirs = false):
 var e = row(sim, name)
 if e == null or e.war.has(f.id): return
 e.war[f.id] = sim.turn
 if not theirs: sim.Shadows.judge(sim, f, name)
 var c = sim.ties.contacts(f)
 if not c.has(name): c[name] = {"met": sim.turn, "rel": 0, "treaties": [], "pending": [], "temper": 0}
 c[name].rel = mini(c[name].rel, -45)
 c[name].treaties = []
 sim.log_event(f.id, ("The %s declare war on you" if theirs else "You are at war with the %s") % name)

# ---- diplomacy

## What can be said to them: [key, words, tip, why not or ""].
static func acts(sim, f, name):
 var e = row(sim, name)
 var gold = f.stock.get("Gold", 0)
 var out = []
 if e == null or e.get("fallen", false): return out
 var c = sim.ties.contacts(f).get(name, {"rel": 0, "treaties": []})
 var no = func(n): return "" if gold >= n else "Needs %d gold" % n
 var fighting = e.war.has(f.id)
 match e.kind:
  "empire":
   if not sim.Aliens.radio(sim, sim.galaxy.polity(name)): return [["gift", "Gift   ·   20 gold", "They will wonder who sent it. +6 relations", no.call(20)]]
   if fighting: return [["peace", "Peace   ·   %d gold" % peace_price(sim, f, name), "They listen once the war has gone on for 8 turns, or when their fleet is beaten", peace_bar(sim, f, name)]]
   out.append(["gift", "Gift   ·   20 gold", "+6 relations", no.call(20)])
   out.append(["tribute", "Demand tribute", "They pay if your fleet is twice theirs. It is never forgotten", "" if e.get("paid", -99) < sim.turn - 15 else "They paid not long ago"])
   out.append(["aid", "Call to war", "An ally attacks the empires and corsairs you are fighting", "" if "Non-aggression" in c.treaties and c.rel >= 35 else "Needs non-aggression and relations of 35"])
   out.append(["war", "Declare war", "Every treaty with them ends" + ("" if sim.Shadows.fair(sim, f, name) else ". Others will think less of you unless you denounce them 5 turns before"), ""])
  "port":
   if fighting: return [["peace", "Peace   ·   20 gold", "Free ports do not hold grudges for long", no.call(20)]]
   var n = e.envoys.get(f.id, 0)
   out.append(["envoy", "Envoy   ·   %d gold" % envoy_price(sim, f, name), "You have %d here. With 3 or more, and more than anyone else, you are patron: %s" % [n, PORTS[e.trade][1]], no.call(envoy_price(sim, f, name))])
   out.append(["favor", "Supplies   ·   25 gold", "3 components and 6 energy, delivered home", no.call(25) if n else "Needs an envoy here"])
   out.append(["war", "Declare war", "A free port can be stormed and made yours", ""])
  "corsair":
   if e.truce.get(f.id, -1) >= sim.turn:
    out.append(["hire", "Hire them   ·   60 gold", "They fall on whoever you are at war with, or on the strongest of your rivals", no.call(60)])
    return out
   out.append(["ransom", "Pay them off   ·   %d gold" % ransom(sim, f, name), "They leave you alone for 25 turns", no.call(ransom(sim, f, name))])
 return out

static func envoy_price(sim, f, name): return sim.Money.dear(f, 25 + 10 * row(sim, name).envoys.get(f.id, 0))
static func ransom(sim, f, name): return sim.Money.dear(f, 25 + int(row(sim, name).loot / 2.0))
static func peace_price(sim, f, name): return sim.Money.dear(f, clampi(int(force(sim, name) / 4.0), 10, 120))
static func peace_bar(sim, f, name):
 if sim.turn - row(sim, name).war.get(f.id, 0) < 8 and force(sim, name) > 60.0: return "They will not hear of it yet"
 var n = peace_price(sim, f, name)
 return "" if f.stock.get("Gold", 0) >= n else "Needs %d gold" % n

static func act(sim, f, name, key):
 if key in sim.Shadows.KEYS: return sim.Shadows.act(sim, f, name, key)
 for a in acts(sim, f, name): if a[0] == key and a[3]: return a[3]
 var e = row(sim, name)
 var c = sim.ties.contacts(f)
 if not c.has(name): c[name] = {"met": sim.turn, "rel": 0, "treaties": [], "pending": [], "temper": 0}
 var pay = func(n): f.stock.Gold -= n
 match key:
  "gift":
   pay.call(20)
   c[name].rel = mini(80, c[name].rel + 6)
  "envoy":
   pay.call(envoy_price(sim, f, name))
   e.envoys[f.id] = e.envoys.get(f.id, 0) + 1
   c[name].rel = mini(80, c[name].rel + 5)
   if patron(sim, name) == f.id: sim.log_event(f.id, "You are patron of %s   ·   %s" % [name, PORTS[e.trade][1]])
  "favor":
   pay.call(25)
   sim.gain(f, "Components", 3)
   sim.Realms.put(sim, f, "Home galaxy", "Energy", 6)
  "tribute":
   var mine = sim.Realms.state(f).fleet.reduce(func(n, s): return n + sim.Realms.power(sim, s), 0.0)
   e.paid = sim.turn
   c[name].rel -= 25
   if mine > 2.0 * maxf(60.0, force(sim, name)):
    sim.gain(f, "Gold", 45)
    sim.log_event(f.id, "The %s pay 45 gold in tribute" % name)
   else: return "They laugh at you"
  "aid":
   for n in all(sim): if n != name and all(sim)[n].war.has(f.id) or n != name and all(sim)[n].kind == "corsair" and hostile(sim, f, n): e.against = n
   if not e.has("against"): return "You have no war for them to join"
   sim.log_event(f.id, "The %s will fight the %s beside you" % [name, e.against])
  "war": wage(sim, f, name)
  "peace":
   pay.call(peace_price(sim, f, name) if e.kind == "empire" else 20)
   e.war.erase(f.id)
   c[name].rel = -10
   sim.log_event(f.id, "Peace with the %s" % name)
  "ransom":
   pay.call(ransom(sim, f, name))
   e.loot += ransom(sim, f, name)
   e.truce[f.id] = sim.turn + 25
  "hire":
   pay.call(60)
   e.loot += 60
   var foe = -1
   for g in sim.players: if g.id != f.id and g.has("realm") and (foe < 0 or g.id in f.war): foe = g.id
   e.prey = foe
   if foe < 0: return "There is nobody to send them against"
   sim.log_event(f.id, "The %s set out against %s" % [name, sim.label(foe)])
 return ""

static func patron(sim, name):
 var e = row(sim, name)
 var best = -1
 for id in e.get("envoys", {}): if e.envoys[id] >= 3 and not e.war.has(id) and (best < 0 or e.envoys[id] > e.envoys[best]): best = id
 return best
static func ports(sim, f): return all(sim).keys().filter(func(n): return all(sim)[n].kind == "port" and live(sim, n) and patron(sim, n) == f.id)

## What friends send: food, production and science to the capital, the rest into the stores.
static func gifts(sim, f):
 var out = {}
 for n in ports(sim, f): for k in PORTS[all(sim)[n].trade][0]: out[k] = out.get(k, 0) + PORTS[all(sim)[n].trade][0][k]
 for n in sim.ties.contacts(f):
  var e = row(sim, n)
  if e and e.kind == "empire" and live(sim, n) and sim.ties.contacts(f)[n].treaties.size() >= 2:
   var k = {"trade": "Gold", "learning": "sch", "wonders": "culture", "growth": "food", "strength": "prod"}.get(TEMPERS[e.temper][1], "sch")
   out[k] = out.get(k, 0) + 5
 return out
static func yields(sim, f, key): return gifts(sim, f).get(key, 0)
static func pay(sim, f):
 var got = gifts(sim, f)
 for k in got:
  if k in ["food", "prod", "sch"]: continue
  if k == "culture": sim.honor(f, got[k])
  else: sim.gain(f, k, got[k])

# ---- a turn of theirs

static func round_(sim):
 # Nobody out here stirs before somebody can see them.
 if not sim.players.any(func(f): return sim.Projects.spacefaring(f)): return
 muster(sim)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, "starfolk"])
 for name in all(sim).keys():
  var e = all(sim)[name]
  if e.get("fallen", false):
   # Another chief gathers what is left.
   if e.kind == "corsair" and sim.turn >= e.get("back", 0):
    e.erase("fallen")
    e.hp = 100.0
    e.loot = 20
    e.leader = name_of(rng, CHIEFS[rng.randi() % CHIEFS.size()])
   continue
  if e.kind != "empire": e.hp = minf(100.0, e.hp + 3.0)
  for x in e.fleet.duplicate(): if x in e.fleet: voyage(sim, name, e, x)
  match e.kind:
   "empire": empire(sim, name, e, rng)
   "port": port(sim, name, e, rng)
   "corsair": corsair(sim, name, e, rng)
 sim.Shadows.round_(sim, rng)

static func voyage(sim, name, e, x):
 if not x.to:
  x.unit.hp = mini(100, x.unit.hp + 6)
  return
 if sim.turn < x.due: return
 x.at = x.to
 x.to = ""
 # Empires clear the lanes of corsairs, and of whoever they are fighting.
 for g in fleets(sim, x.scale, x.at):
  if g[0] == name or not (all(sim)[g[0]].kind == "corsair" or e.kind == "corsair" or e.get("against", "") == g[0]): continue
  var a = power(sim, x)
  var b = power(sim, g[1])
  g[1].unit.hp -= clampi(int(50.0 * a / b), 10, 100)
  x.unit.hp -= clampi(int(40.0 * b / a), 5, 100)
  if g[1].unit.hp <= 0: all(sim)[g[0]].fleet.erase(g[1])
  if x.unit.hp <= 0:
   e.fleet.erase(x)
   return
 for f in sim.players: if f.has("realm") and hostile(sim, f, name) and assail(sim, name, e, x, f): return
 if x.get("path", []): sim.Armada.depart(sim, x)

## One of their ships meets what a player has there. True when it stays to fight or is lost.
static func assail(sim, name, e, x, f):
 var R = sim.Realms
 var here = R.fleet_at(f, x.scale, x.at)
 var guard = sim.Armada.shield(sim, f, x.at)
 if here.is_empty() and guard <= 0.0:
  if R.home(sim, x.at) or not (R.stands(f, x.at) or sim.Armada.holds(sim, f, x.scale, x.at)): return false
  x.path = []
  if not f.realm.raid.has(x.at):
   f.realm.raid[x.at] = power(sim, x)
   f.realm.raid_by = f.realm.get("raid_by", {})
   f.realm.raid_by[x.at] = [name, sim.turn]
   if e.kind == "corsair":
    var n = mini(20, f.stock.get("Gold", 0))
    f.stock.Gold -= n
    e.loot += n
   sim.log_event(f.id, "The %s have seized %s. Send a fleet" % [name, x.at])
  return true
 x.path = []
 here.sort_custom(func(a, b): return R.might(sim, f, a) > R.might(sim, f, b))
 var theirs = guard + (R.might(sim, f, here[0]) * (1.3 if here[0].get("guard", false) else 1.0) if here else 0.0)
 var mine = power(sim, x)
 if here:
  here[0].unit.hp -= clampi(int(34.0 * mine / maxf(5.0, theirs) * sim.Armada.edge(x.unit.kind, here[0].unit.kind)), 4, 80)
  here[0].flash = sim.turn
  if here[0].unit.hp <= 0: R.lost(sim, f, here[0], "to the " + name)
 x.unit.hp -= clampi(int(38.0 * theirs / mine), 5, 100)
 sim.log_event(f.id, "The %s attacked you at %s%s" % [name, x.at, "   ·   their ship was destroyed" if x.unit.hp <= 0 else ""])
 if x.unit.hp <= 0: e.fleet.erase(x)
 return true

static func marks(sim, f, scale, from):
 var out = []
 if not f.has("realm"): return out
 for k in f.realm.built.keys() + f.realm.claims.keys() + f.stars.colonies.keys() + (f.space.sites.keys() if scale == "planetary" else []):
  if k in out or sim.Realms.home(sim, k) or sim.Realms.kind(sim, scale, k) == "" or f.realm.raid.has(k): continue
  if scale == SPHERE and sim.galaxy.place_of(k) != sim.galaxy.place_of(from): continue
  if scale == "planetary" and not sim.sky_of(k).own: continue
  out.append(k)
 out.sort_custom(func(a, b): return sim.Armada.where(sim, scale, a).distance_to(sim.Armada.where(sim, scale, from)) < sim.Armada.where(sim, scale, b).distance_to(sim.Armada.where(sim, scale, from)))
 return out

static func empire(sim, name, e, rng):
 var q = sim.galaxy.polity(name)
 if q == null:
  e.fallen = true
  return
 if sim.players.any(func(f): return f.stars.colonies.has(e.seat) and f.has("realm") and f.realm.get("hurt", {}).has(name)):
  e.fallen = true
  e.fleet = []
  return
 if not sim.Aliens.starfaring(sim, q): return
 e.wealth += (1.0 + 0.4 * e.stars.size()) * (0.5 if sim.Shadows.embargoed(sim, name) else 1.0)
 var cap = 2 + mini(5, e.stars.size() / 2) + int(not e.war.is_empty())
 if e.wealth >= 9.0 and e.fleet.size() < cap:
  e.wealth -= 9.0
  launch(sim, name)
 # They spread star by star through what they call their own.
 if (sim.turn + hash(name)) % 14 == 0 and e.stars.size() < 9:
  var gx = sim.galaxy
  var best = -1
  for i in gx.systems.size():
   var k = gx.systems[i].name
   if i in [gx.home, q.home] or k in e.stars or gx.systems[i].pos.distance_to(gx.systems[q.home].pos) > maxf(7500.0, q.sphere * 1.3) or at(sim, k) or sim.players.any(func(f): return f.has("realm") and sim.Armada.holds(sim, f, SPHERE, k)): continue
   if best < 0 or gx.systems[i].pos.distance_to(gx.systems[q.home].pos) < gx.systems[best].pos.distance_to(gx.systems[q.home].pos): best = i
  if best >= 0: e.stars.append(gx.systems[best].name)
 for f in sim.players:
  var c = sim.ties.contacts(f)
  if not c.has(name): continue
  var r = c[name]
  if sim.turn % 8 == 0: r.rel = clampi(r.rel + judge(sim, f, e), -60, 80)
  if not e.war.has(f.id) and r.rel <= -35 and "Non-aggression" not in r.treaties and rng.randf() < 0.05: wage(sim, f, name, true)
  elif e.war.has(f.id) and sim.turn - e.war[f.id] > 30 and rng.randf() < 0.05:
   e.war.erase(f.id)
   r.rel = -15
   sim.log_event(f.id, "The %s are tired of war and lay down their arms" % name)
  elif r.rel >= 45 and rng.randf() < 0.04:
   sim.gain(f, "Components", 2)
   sim.log_event(f.id, "A gift from the %s   ·   2 components" % name)
 # A quarrel with a neighbour now and then.
 if not e.has("against") and q.temper < 0 and rng.randf() < 0.01:
  var near = ours(sim, SPHERE).filter(func(n): return n != name and all(sim)[n].kind == "empire")
  if near: e.against = near[rng.randi() % near.size()]
 elif e.has("against") and (not live(sim, e.against) or rng.randf() < 0.03): e.erase("against")
 orders(sim, name, e, rng)

## What the ruler thinks of you, by what they care for.
static func judge(sim, f, e):
 var r = sim.Realms.state(f)
 match TEMPERS[e.temper][1]:
  "trade": return 2 if r.fleet.any(func(s): return s.has("route") and s.scale != "planetary") else -1
  "wonders": return mini(3, sim.Realms.wonders(f).size()) if sim.Realms.wonders(f) else -1
  "strength": return 2 if r.fleet.filter(func(s): return sim.Armada.warship(sim, s)).size() >= 4 else -1
  "peace": return -2 if f.war else 1
  "learning": return 1 if f.stars.probed.size() >= 15 else 0
  "friends": return 1 if sim.ties.contacts(f).values().any(func(c): return c.treaties.size() >= 2) else 0
 return 1 if sim.Townships.places(sim, f).size() >= 4 else 0

static func orders(sim, name, e, rng):
 for x in e.fleet:
  if x.to or x.unit.hp < 45: continue
  var goal = ""
  for f in sim.players:
   if not f.has("realm") or not hostile(sim, f, name): continue
   if sim.Armada.shield(sim, f, x.at) <= 0.0 and f.realm.raid.has(x.at): goal = x.at
   var list = marks(sim, f, e.scale, x.at)
   if goal == "" and list: goal = list[rng.randi() % mini(3, list.size())]
  if goal == "" and e.has("against") and row(sim, e.against): goal = row(sim, e.against).seat
  if goal == "" and rng.randf() < 0.2:
   var round_trip = [e.seat] + e.stars
   goal = round_trip[rng.randi() % round_trip.size()]
  if goal and goal != x.at: sail(sim, x, goal)

static func port(sim, name, e, rng):
 if e.fleet.is_empty() and sim.turn % 10 == 0: launch(sim, name, "Escort corvette")
 var first = patron(sim, name)
 if first >= 0 and e.trade == "Mercenaries" and sim.turn % 18 == 0:
  var f = sim.players[first]
  sim.Realms.raise(sim, f, {"kind": "Warp frigate", "place": e.seat, "since": sim.turn, "due": sim.turn, "scale": SPHERE})
 for f in sim.players:
  if not f.has("realm") or not f.stars.probed.has(e.seat): continue
  if not sim.ties.contacts(f).has(name):
   sim.ties.contacts(f)[name] = {"met": sim.turn, "rel": 5, "treaties": [], "pending": [], "temper": 4}
   sim.log_event(f.id, "%s, a free port at %s, opens its docks to you" % [name, e.seat])
  # A favour is asked of everyone who has been here.
  if not e.wants.has(f.id):
   if rng.randf() < 0.12: e.wants[f.id] = {"kind": WANTS.keys()[rng.randi() % WANTS.size()], "from": count(sim, f, "")}
   continue
  var w = e.wants[f.id]
  if w.kind == "route" and f.realm.fleet.any(func(s): return s.has("route") and e.seat in [s.route.a, s.route.b]) or w.kind != "route" and count(sim, f, w.kind) >= w.from.get(w.kind, 0) + {"claim": 2, "survey": 12}.get(w.kind, 1):
   e.wants.erase(f.id)
   e.envoys[f.id] = e.envoys.get(f.id, 0) + 2
   sim.ties.contacts(f)[name].rel += 12
   sim.gain(f, "Gold", 20)
   sim.log_event(f.id, "%s thanks you   ·   two of your envoys are welcomed, and 20 gold" % name)

static func count(sim, f, kind):
 var all_ = {"corsairs": f.realm.get("sunk", 0), "claim": f.realm.claims.size() + f.stars.colonies.size(), "wonder": sim.Realms.wonders(f).size(), "survey": f.stars.probed.size(), "gate": f.realm.built.values().filter(func(a): return "Star gate" in a).size()}
 return all_ if kind == "" else all_[kind]
static func want_words(sim, f, name):
 var e = row(sim, name)
 return WANTS[e.wants[f.id].kind].replace("%s", e.seat) if e.get("wants", {}).has(f.id) else ""

static func corsair(sim, name, e, rng):
 var fury = [0.0, 1.0, 1.6][clampi(int(sim.options.get("corsairs", 1)), 0, 2)]
 var ready = sim.players.any(func(f): return sim.Realms.open(sim, f, e.scale) and f.has("realm") and not f.realm.built.is_empty())
 if not ready: return
 if e.fleet.size() < 2 + int(fury > 1.0) + sim.turn / 160 and rng.randf() < 0.06 * fury: launch(sim, name)
 if e.has("prey"):
  var f = sim.players[e.prey] if e.prey >= 0 else null
  var list = marks(sim, f, e.scale, e.seat) if f else []
  for x in e.fleet: if not x.to and list: sail(sim, x, list[0])
  if rng.randf() < 0.06: e.erase("prey")
  return
 if rng.randf() < 0.3: orders(sim, name, e, rng)
