extends RefCounted
## Everyone out there who is not one of the players, and lives by the same rules. Empires hold stars, build fleets, keep
## the same treaties and go to war, as the peoples of the home world do. Free ports are city states and corsairs are
## barbarian clans: each is an ordinary entry in sim.posts (see clans.gd), so relations, favors, suzerains, tribute,
## mercenaries and war are the ones known from the ground. What is kept here is only where they live and their ships.
const SPHERE = "stellar"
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
const PORT_COUNT = 7
const CHIEFS = ["Captain", "Reaver", "Old", "Queen", "Baron", "Mother"]
const BITS = ["vor", "ael", "kith", "uun", "sha", "ro", "mek", "ith", "oss", "ya", "gral", "ten", "qu", "ima", "zet", "lo"]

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
  for k in [0, 3, 5, PORT_COUNT][clampi(int(sim.options.get("ports", 2)), 0, 3)]:
   var n = k * 2
   var at = spot.call(4000.0 + 2500.0 * n, 16000.0 + 5000.0 * n, ["Star", "Binary", "Neutron star", "Star cluster", "Nebula"])
   if at == "": continue
   rows[sim.Clans.STARS[k][0]] = {"kind": "port", "seat": at, "scale": SPHERE, "color": sim.Heraldry.Archetypes.ALL[sim.Heraldry.Archetypes.named(sim.Clans.STARS[k][0])][0], "leader": name_of(rng, "Harbormaster"), "base": ALL_BASES[rng.randi() % ALL_BASES.size()], "stars": [], "fleet": [], "hp": 100.0}
  for n in [0, 3, 6][clampi(int(sim.options.get("corsairs", 1)), 0, 2)]:
   var row = CLAN_NAMES[n]
   var scale = "planetary" if n == 1 else SPHERE
   var at = spot.call(9000.0, 34000.0, ["Nebula", "Black hole", "Neutron star", "Star cluster", "Star"]) if n != 1 else sim.system.part("Belt")
   if at: rows[row[0]] = {"kind": "corsair", "seat": at, "scale": scale, "color": row[1], "leader": name_of(rng, CHIEFS[rng.randi() % CHIEFS.size()]), "base": ALL_BASES[rng.randi() % ALL_BASES.size()], "stars": [], "fleet": [], "loot": 20, "hp": 100.0}

 enroll(sim)

## Free ports and corsairs take their place in the list of small powers.
static func enroll(sim):
 var had = {}
 for q in sim.posts: if q.has("star"): had[q.name] = true
 for name in all(sim):
  var e = all(sim)[name]
  if e.kind == "empire" or had.has(name): continue
  var list = (sim.Clans.STARS if e.kind == "port" else sim.Clans.STAR_CLANS).map(func(a): return a[0])
  sim.Loyalty.post(sim, {"at": -1, "star": e.seat, "name": name, "type": "Envoy" if e.kind == "port" else "Warden", "label": name, "trait": maxi(0, list.find(name)), "overlord": -1, "hp": 100, "truce": {}, "hired": -99, "target": -1})

static func row(sim, name): return all(sim).get(name)
## The place of a port or clan in the list of small powers, or null for an empire.
static func post(sim, name):
 for q in sim.posts: if q.get("name", "") == name and q.has("star"): return q
 return null
## The number by which the council, the audience and the spies know them, and the name that goes with a number.
static func id_of(sim, name):
 var q = post(sim, name)
 if q: return q.id
 for k in sim.galaxy.polities.size(): if sim.galaxy.polities[k].name == name: return sim.statecraft.FAR + k
 return -1
static func called(sim, id):
 if id >= sim.statecraft.FAR: return sim.galaxy.polities[id - sim.statecraft.FAR].name
 return sim.posts[id - sim.players.size()].get("name", "") if id >= sim.players.size() else ""
static func at_war(sim, f, name):
 var q = post(sim, name)
 return q.id in f.war if q else all(sim)[name].get("war", {}).has(f.id)
## What a people looks like. Empires take their body from the world they come from.
static func body(sim, name):
 var q = sim.galaxy.polity(name)
 var e = row(sim, name)
 return sim.Aliens.species(sim, q if q else {"name": name, "base": e.base} if e and e.has("base") else {"name": name})
static func live(sim, name):
 var e = row(sim, name)
 return e != null and not e.get("fallen", false)

## The mark of a people of the stars. An empire goes by the shape of its folk, a harbor by its trade, raiders by their own sign.
const TRADES = {"Toll harbor": "toll_harbor", "Scholar harbor": "scholar_harbor", "Shipwright harbor": "shipwright_harbor", "Pilgrim harbor": "pilgrim_harbor", "Garden harbor": "garden_harbor", "Miner harbor": "miner_harbor", "Soldier harbor": "soldier_harbor"}
const CLANS_OF = {"Red Wake": "red_wake", "Hollow Fleet": "hollow_fleet", "Rust Kings": "rust_kings", "Night Tithe": "night_tithe", "Bone Sails": "bone_sails", "Grinning Sun": "grinning_sun"}
const RULES = ["merchant_prince", "oracle", "war_leader", "gardener", "archivist", "speaker", "admiral", "shepherd", "exile", "engine"]
static func shape(base): return "../starry/" + ("serpent_folk" if base == "Serpent" else base.to_lower())
static func sigil(sim, name):
 var e = row(sim, name)
 if e == null: return "Diplomacy"
 if CLANS_OF.has(name): return "../starry/" + CLANS_OF[name]
 if e.kind == "port":
  for s in sim.Clans.STARS: if s[0] == name and TRADES.has(s[1]): return "../starry/" + TRADES[s[1]]
 return shape(body(sim, name).base)
## The mark of the way its leader rules.
static func rule_sign(e): return "../starry/" + RULES[e.temper % RULES.size()]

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
 return e.scale == "planetary" and f.space.probed.has(e.seat) or f.stars.probed.has(e.seat) or at_war(sim, f, name)

static func hostile(sim, f, name):
 var e = row(sim, name)
 if e == null or e.get("fallen", false): return false
 if at_war(sim, f, name): return true
 if e.kind != "corsair": return false
 # A clan leaves alone whoever has paid, and whoever it has come to like.
 var q = post(sim, name)
 return q != null and q.truce.get(f.id, -1) < sim.turn and f.opinion[q.id] < sim.Clans.row(q)[4] and not sim.Clans.Gifts.can(sim, f, "clans")

static func rel(sim, f, name):
 var q = post(sim, name)
 if q: return f.opinion[q.id]
 var c = sim.ties.contacts(f)
 return c[name].rel if c.has(name) else 0
static func shift(sim, f, name, n):
 var q = post(sim, name)
 if q: f.opinion[q.id] += n
 else:
  var c = contact(sim, f, name)
  c.rel = clampi(c.rel + n, -60, 80)
static func contact(sim, f, name):
 var c = sim.ties.contacts(f)
 if not c.has(name): c[name] = {"met": sim.turn, "rel": 0, "treaties": [], "pending": [], "temper": 0}
 return c[name]

# ---- ships

static func power(sim, x): return maxf(5.0, sim.Armada.spec(sim, x.unit.kind)[2] * x.unit.hp / 100.0 * (1.0 + 0.1 * x.unit.get("rank", 0)))
static func force(sim, name): return all(sim)[name].fleet.reduce(func(n, x): return n + power(sim, x), 0.0)
static func age(sim, name):
 var q = sim.galaxy.polity(name)
 if q: return sim.Aliens.age(sim, q)
 return 14 if sim.turn > 240 else 13
static func kinds(sim, e, far):
 # Corsairs sail with whoever will take a share.
 if e.kind == "corsair": return ["Belt privateer", "Boarding sloop", "Orbital interceptor"] if e.scale == "planetary" else ["Star corsair", "Void raider", "Escort corvette"]
 return ["Orbital interceptor", "Boarding sloop", "Rail destroyer"] if e.scale == "planetary" else (["Escort corvette", "Void raider", "Warp frigate"] if far < 14 else ["Void raider", "Star cruiser", "Lance cruiser"])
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
static func odds(sim, mine, foe, place, s, far):
 var e = all(sim)[foe.folk]
 if foe.has("town"): return "Storms %s of the %s   ·   strength %d against %d" % [place, foe.folk, mine, walls(sim, e, place)]
 var theirs = power(sim, foe.fleet)
 var deal = clampi(int(42.0 * mine / theirs * sim.Armada.weight(s, far)), 8, 100)
 return "%s of the %s   ·   they lose about %d HP, you lose about %d" % [foe.fleet.unit.kind, foe.folk, deal, 0 if sim.Armada.clear(s, far) or deal >= foe.fleet.unit.hp else clampi(int(32.0 * theirs / mine), 5, 90)]

static func fight(sim, f, s, foe, place, far, mine):
 var e = all(sim)[foe.folk]
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, s.unit.uid, place])
 s.flash = sim.turn
 if foe.has("town"):
  var hold = walls(sim, e, place)
  if not sim.Armada.clear(s, far): s.unit.hp -= clampi(int(26.0 * hold / mine), 4, 60)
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
 x.unit.hp -= clampi(int(42.0 * mine / theirs * sim.Armada.weight(s, far) * rng.randf_range(0.8, 1.2)), 8, 100)
 if x.unit.hp > 0 and not sim.Armada.clear(s, far): s.unit.hp -= clampi(int(32.0 * theirs / mine * rng.randf_range(0.8, 1.2)), 5, 90)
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
   for n in all(sim): if all(sim)[n].kind == "port" and known(sim, f, n): shift(sim, f, n, 3)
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

## A den burned out, or a port stormed: what it held goes to the victor, and its place among the small powers is empty.
static func fall(sim, f, name):
 var e = all(sim)[name]
 var q = post(sim, name)
 f.victories += 1
 if e.kind == "corsair":
  f.stock.Gold = f.stock.get("Gold", 0) + int(e.loot)
  sim.Realms.put(sim, f, e.seat, "Components", 4)
  sim.log_event(f.id, "The den of the %s is broken   ·   %d gold and 4 components taken" % [name, e.loot])
  sim.honor(f, 25)
  f.camps = f.get("camps", 0) + 1
  sim.Clans.Gifts.event(sim, f, "camp")
 else:
  sim.Clans.release(sim, q)
  sim.Realms.state(f).claims[e.seat] = sim.turn
  f.captures = f.get("captures", 0) + 1
  for g in sim.players:
   if g.id != f.id and g.has("realm"): sim.remember(g, f.id, 6.0, "%s conquered %s" % [sim.label(f.id), name])
   sim.log_event(g.id, "%s conquered %s   ·   its gift, %s, is lost" % [sim.label(f.id), name, sim.Clans.unique(q)])
  for n in all(sim): if all(sim)[n].kind == "port" and n != name and known(sim, f, n): shift(sim, f, n, -20)
 for g in sim.players:
  g.war.erase(q.id)
  g.allies.erase(q.id)
 q.fallen = true
 e.fallen = true
 e.back = sim.turn + 40
 e.fleet = []

static func wage(sim, f, name, theirs = false):
 var e = row(sim, name)
 if e == null or at_war(sim, f, name): return
 if e.kind != "empire": return sim.Intrigue.play(sim, f, func(): sim.diplomacy(post(sim, name).id, "Declare war"))
 e.war[f.id] = sim.turn
 if not theirs: judge_war(sim, f, name)
 var c = contact(sim, f, name)
 c.rel = mini(c.rel, -45)
 c.treaties = []
 c.pending = []
 sim.log_event(f.id, ("The %s declare war on you" if theirs else "You are at war with the %s") % name)

# ---- diplomacy with an empire: the same steps, prices and treaties as with any other people

const WAIT = 5
const LAPSE = 40
static func since(sim, f, key, name): return sim.turn - f.get("realm", {}).get(key, {}).get(name, -999)
static func mark(sim, f, key, name):
 var r = sim.Realms.state(f)
 if not r.has(key): r[key] = {}
 r[key][name] = sim.turn
static func sanctioned(f, name): return f.get("realm", {}).get("sanctions", {}).has(name)

## 0 a surprise war, 1 a hasty one, 2 one done by the forms.
static func cause(sim, f, name):
 var n = since(sim, f, "cried", name)
 return 0 if n > LAPSE else (2 if n >= WAIT else 1)
static func judge_war(sim, f, name):
 var tier = cause(sim, f, name)
 if tier == 2: return
 var heard = 0
 for n in all(sim):
  var e = all(sim)[n]
  if n == name or e.kind == "corsair" or not live(sim, n) or not known(sim, f, n) or e.get("against", "") == name: continue
  shift(sim, f, n, -8 if tier == 0 else -4)
  heard += 1
 sim.shake(f, sim.Intrigue.CAUSE[tier][3] * 0.4)
 if heard: sim.log_event(f.id, "%s on the %s   ·   the others think less of you" % [sim.Intrigue.CAUSE[tier][0], name])

static func mine(sim, f): return sim.Realms.state(f).fleet.reduce(func(n, s): return n + (sim.Realms.might(sim, f, s) if sim.Armada.warship(sim, s) else 0.0), 0.0)

## What can be done about them: [choice, words on the button, why not or "", what it does].
static func acts(sim, f, name):
 var out = []
 var e = row(sim, name)
 if e == null or e.get("fallen", false) or e.kind != "empire": return out
 var gold = f.stock.get("Gold", 0)
 var radio = sim.Aliens.radio(sim, sim.galaxy.polity(name))
 out.append(["Offer gift", "Gift", sim.gift_bar(id_of(sim, name)) if sim.gift_bar(id_of(sim, name)) else ("" if gold >= 8 else "Needs 8 gold"), "8 gold   ·   +15 relations"])
 if sim.statecraft.ops(f).any(func(o): return o.kind == sim.Shadows.HELD and o.target == id_of(sim, name)): out.append(["Free our agent", "Free our agent", "" if gold >= sim.Shadows.price(sim, f) else "Needs %d gold" % sim.Shadows.price(sim, f), "%d gold, or wait until they let them go" % sim.Shadows.price(sim, f)])
 if name in f.get("realm", {}).get("captives", []):
  out.append(["Return their spy", "Return their spy", "", "+12 relations"])
  out.append(["Question their spy", "Question their spy", "", "Shows their stars, their fleet and their plans. -8 relations"])
 if at_war(sim, f, name):
  out.append(["Make peace", "Make peace", peace_bar(sim, f, name), "12 gold. The fighting ends"])
  out.append(["Peace with reparations", "Demand payment", "" if mine(sim, f) >= 1.2 * force(sim, name) + 40.0 else "You are not winning this war", "30 gold, and peace"])
  return out
 if not radio: return out
 out.append(["Lift sanctions", "Lift sanctions", "", "Trade may flow again. +7 relations"] if sanctioned(f, name) else ["Sanctions", "Sanctions", "", "Trade between you ends, and they earn half as much. The first step before a war"])
 out.append(["Denounce", "Denounce", "Denounced %d turns ago" % since(sim, f, "cried", name) if since(sim, f, "cried", name) < sim.Intrigue.CRY else "", "Tell the others what they are. After %d turns a war is a formal one" % WAIT])
 out.append(["Ultimatum", "Demand tribute", "They do not fear you enough" if mine(sim, f) < 1.4 * maxf(60.0, force(sim, name)) else ("They paid not long ago" if e.get("paid", -99) > sim.turn - 15 else ""), "25 gold, or else"])
 var plan = sim.Intrigue.CAUSE[cause(sim, f, name)]
 out.append(["Declare war", plan[0], "", "Every treaty between you ends. " + plan[4]])
 return out

static func peace_bar(sim, f, name):
 if sim.turn - row(sim, name).war.get(f.id, 0) < 8 and force(sim, name) > 60.0: return "They will not hear of it yet"
 return "" if f.stock.get("Gold", 0) >= 12 else "Peace costs 12 gold"

## The far end of sim.diplomacy, for a people of another star.
static func treat(sim, f, name, k):
 if sim.ties.PROPOSALS.has(k): return sim.ties.propose(sim, f, name, k)
 for a in acts(sim, f, name): if a[0] == k and a[2]: return a[2]
 var e = row(sim, name)
 var c = contact(sim, f, name)
 var r = sim.Realms.state(f)
 match k:
  "Offer gift":
   f.stock.Gold -= 8
   sim.gifted(f, id_of(sim, name))
   shift(sim, f, name, 15)
  "Free our agent": sim.Shadows.ransom(sim, f, name)
  "Return their spy":
   r.captives.erase(name)
   shift(sim, f, name, 12)
  "Question their spy":
   r.captives.erase(name)
   shift(sim, f, name, -8)
   sim.Shadows.survey(sim, f, id_of(sim, name))
  "Make peace", "Peace with reparations":
   f.stock.Gold += -12 if k == "Make peace" else 30
   e.war.erase(f.id)
   c.rel = 0 if k == "Make peace" else -5
   sim.log_event(f.id, "Peace with the %s" % name)
   sim.Clans.Gifts.event(sim, f, "peace")
  "Sanctions":
   mark(sim, f, "sanctions", name)
   c.treaties.erase("Trade pact")
   shift(sim, f, name, -10)
   for s in r.fleet: if s.has("route") and s.route.b == e.seat: sim.Realms.close_route(sim, f, s)
  "Lift sanctions":
   r.sanctions.erase(name)
   shift(sim, f, name, 7)
  "Denounce":
   shift(sim, f, name, -5 if sanctioned(f, name) and since(sim, f, "sanctions", name) >= WAIT else -14)
   mark(sim, f, "cried", name)
   for n in all(sim): if n != name and live(sim, n) and all(sim)[n].get("against", "") == name: shift(sim, f, n, 4)
  "Ultimatum":
   e.paid = sim.turn
   f.stock.Gold += 25
   shift(sim, f, name, -20)
  "Declare war": wage(sim, f, name)
  _: return "They do not know what you mean"
 return ""

# ---- what the small powers do out here that they do with troops on the ground

## Whom a clan can be sent against: somebody you are at war with, or else the strongest of the others in space.
static func quarry(sim, f):
 var list = sim.players.filter(func(g): return g.id != f.id and g.id not in f.allies and g.has("realm") and sim.Projects.spacefaring(g) and sim.towns(g.id))
 list.sort_custom(func(a, b): return int(a.id in f.war) * 1e6 + mine(sim, a) > int(b.id in f.war) * 1e6 + mine(sim, b))
 return list[0].id if list else -1
static func berth(sim, f, scale):
 if scale == "planetary": return sim.system.bodies[2].name
 return f.stars.colonies.keys()[0] if f.stars.colonies else sim.galaxy.systems[sim.galaxy.home].name
static func enlist(sim, f, post_):
 var e = row(sim, post_.name)
 var kind = sim.Clans.soldier(sim, f, post_)
 sim.Realms.raise(sim, f, {"kind": kind, "place": berth(sim, f, e.scale), "since": sim.turn, "due": sim.turn, "scale": e.scale})
 sim.Realms.state(f).fleet.back().unit.mercenary = post_.label
 sim.log_event(f.id, "%s from %s fly under your banner" % [sim.title(kind), post_.label])
## A clan that has laid down its guns keeps its name and opens its docks.
static func settle(sim, post_):
 var e = row(sim, post_.name)
 e.kind = "port"
 e.erase("prey")
 e.fleet = e.fleet.slice(0, 1)
 e.scale = e.scale
 post_.trait = 0
static func chart(sim, f, post_):
 var e = row(sim, post_.name)
 if e.scale == "planetary":
  for b in sim.system.bodies: f.space.probed[b.name] = true
  return
 var gx = sim.galaxy
 var from = gx.systems[gx.find(e.seat)].pos
 for s in gx.systems: if s.pos.distance_to(from) < 3500.0: f.stars.probed[s.name] = true

## What allies among the empires send. City states pay through Clans.income like all the others.
static func gifts(sim, f):
 var out = {}
 for n in sim.ties.contacts(f):
  var e = row(sim, n)
  if e == null or e.kind != "empire" or not live(sim, n): continue
  var t = sim.ties.contacts(f)[n].treaties
  if "Research pact" in t: out.sch = out.get("sch", 0) + 6
  if "Alliance" in t:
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
  var q = post(sim, name)
  if e.get("fallen", false):
   # Another chief gathers what is left.
   if e.kind == "corsair" and sim.turn >= e.get("back", 0):
    e.erase("fallen")
    q.erase("fallen")
    q.truce = {}
    e.hp = 100.0
    e.loot = 20
    e.leader = name_of(rng, CHIEFS[rng.randi() % CHIEFS.size()])
   continue
  if e.kind != "empire":
   e.hp = minf(100.0, e.hp + 3.0)
   q.hp = int(e.hp)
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
 here.sort_custom(func(a, b): return sim.Armada.stand(sim, f, a) > sim.Armada.stand(sim, f, b))
 var theirs = guard + (sim.Armada.stand(sim, f, here[0]) * (1.3 if here[0].get("guard", false) else 1.0) if here else 0.0)
 var mine = power(sim, x)
 var B = sim.Armada.Skybattle
 var seen = null
 if f.id < sim.humans:
  var work = here.is_empty() and sim.Realms.stands(f, x.at)
  seen = {"place": x.at, "scale": x.scale, "seed": sim.turn * 97, "theirs": other_side(sim, B, name, x), "ours": B.one(sim, f, here[0].unit) if here else {"name": x.at, "tone": sim.hue(f), "kind": sim.Realms.stands(f, x.at)[0] if work else "Orbital station", "role": "Heavy", "was": 100, "now": 100, "town": true}, "first": 1}
 if here:
  here[0].unit.hp -= clampi(int(34.0 * mine / maxf(5.0, theirs) * sim.Armada.edge(x.unit.kind, here[0].unit.kind)), 4, 80)
  here[0].flash = sim.turn
  if here[0].unit.hp <= 0: R.lost(sim, f, here[0], "to the " + name)
 x.unit.hp -= clampi(int(38.0 * theirs / mine), 5, 100)
 sim.log_event(f.id, "The %s attacked you at %s%s" % [name, x.at, "   ·   their ship was destroyed" if x.unit.hp <= 0 else ""])
 if seen:
  if here: seen.ours.now = clampi(here[0].unit.hp, 0, seen.ours.was)
  seen.theirs.now = clampi(x.unit.hp, 0, seen.theirs.was)
  seen.words = "The attack is beaten off" if x.unit.hp <= 0 else ("%s is lost" % seen.ours.name if seen.ours.now <= 0 else "You lost %d, they lost %d" % [seen.ours.was - seen.ours.now, seen.theirs.was - seen.theirs.now])
  sim.sky_fights.append([f.id, seen])
 if x.unit.hp <= 0: e.fleet.erase(x)
 return true
static func other_side(sim, B, name, x): return B.other(sim, name, x.unit)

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
 e.wealth += (1.0 + 0.4 * e.stars.size()) * (0.5 if sim.players.any(func(f): return sanctioned(f, name)) else 1.0)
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
  if not e.war.has(f.id) and r.rel <= -35 and not ["Non-aggression", "Defensive pact", "Alliance"].any(func(t): return t in r.treaties) and rng.randf() < 0.05: wage(sim, f, name, true)
  elif e.war.has(f.id) and sim.turn - e.war[f.id] > 30 and rng.randf() < 0.05:
   e.war.erase(f.id)
   r.rel = -15
   sim.log_event(f.id, "The %s are tired of war and lay down their arms" % name)
  elif r.rel >= 45 and rng.randf() < 0.04:
   sim.gain(f, "Components", 2)
   sim.log_event(f.id, "A gift from the %s   ·   2 components" % name)
 # Whoever has sworn to stand with a player takes up their war.
 if not e.has("against"):
  for f in sim.players:
   var t = sim.ties.contacts(f).get(name, {"treaties": []}).treaties
   if "Alliance" not in t and "Defensive pact" not in t: continue
   var foe = all(sim).keys().filter(func(n): return n != name and live(sim, n) and at_war(sim, f, n) and row(sim, n).scale == e.scale)
   if foe:
    e.against = foe[0]
    sim.log_event(f.id, "The %s stand by you against the %s" % [name, foe[0]])
    break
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
  "friends": return 1 if sim.ties.contacts(f).values().any(func(c): return c.treaties.size() >= 3) else 0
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
 for f in sim.players:
  if not f.has("realm") or not known(sim, f, name) or f.realm.get("hailed", {}).has(name): continue
  mark(sim, f, "hailed", name)
  sim.log_event(f.id, "%s, a city state at %s, opens its docks to you" % [name, e.seat])

## Deeds among the stars, for the favors that city states ask.
static func count(sim, f, k):
 if not f.has("realm"): return 0
 match k:
  "starroutes": return f.realm.fleet.filter(func(s): return s.has("route")).size()
  "raiders": return f.realm.get("sunk", 0)
  "stars": return f.realm.claims.size() + f.stars.colonies.size()
  "heights": return sim.Realms.wonders(f).size()
  "charts": return f.stars.probed.size()
  "gates": return f.realm.built.values().filter(func(a): return "Star gate" in a).size()
 return 0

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
