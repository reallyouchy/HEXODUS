extends RefCounted
## Everything between peace and war. Sanctions, then a denouncement, then war is the order the world accepts, and
## each step taken in its time costs less regard. Hired companies and pirates fight for whoever pays without a
## declared war, and soldiers may sit on a trade route. The one who suffers knows who sent them.

const Temperament = preload("res://src/temperament.gd")
const WAIT = 5
const LAPSE = 40
const CRY = 20
const HIRED = 3
## [grievance, relations, what they remember]
const HARM = {"attack": [6.0, 9, "sent hired men against us"], "pillage": [6.0, 8, "robbed our merchants in peacetime"], "blockade": [1.2, 2, "blockaded our trade"], "wreck": [5.0, 7, "sent hired men to burn our land"], "seize": [9.0, 12, "sent hired men to carry off our people"]}

## Troops of any people that sail and march under no flag. They strike and pillage whom they please without a war.
const FLAGLESS = ["Mercenary", "Soldiers of fortune", "Privateer", "Commerce raider", "Buccaneer sloop", "Barbary corsair"]
static func hired(u): return u.has("mercenary") or u.get("kind", "") in FLAGLESS

## Whether u may strike v: enemies at war, and anyone at all when hired swords are on either side.
static func fair(sim, u, v):
 if v.owner in sim.players[u.owner].war: return true
 return v.owner != u.owner and v.owner < sim.players.size() and (hired(u) or hired(v))

## Whether u may wreck what stands on this owner's land.
static func open_to(sim, u, owner): return owner in sim.players[u.owner].war or hired(u) and owner >= 0 and owner < sim.players.size() and owner != u.owner

## Hired men who have lately done this people harm. Its troops and cities may answer them.
static func outlaw(sim, f, v): return hired(v) and v.owner < sim.players.size() and v.owner != f.id and sim.turn - f.get("wronged", {}).get(v.owner, -99) <= 10

## ---------------------------------------------------------------- the ladder
static func since(sim, f, key, id): return sim.turn - f.get(key, {}).get(id, -999)
static func mark(sim, f, key, id):
 if not f.has(key): f[key] = {}
 f[key][id] = sim.turn

## f holds sanctions over g. A campaign from before this was recorded counts both ways.
static func imposed(sim, f, g):
 if not sim.has_accord(f.id, g.id, "Sanctions"): return false
 return f.get("sanctioned", {}).has(g.id) or not g.get("sanctioned", {}).has(f.id)

static func denounced(sim, f, g): return since(sim, f, "denounced", g.id) <= LAPSE

## How ripe a war would be: 0 a surprise, 1 denounced only just now, 2 done by the forms.
static func cause(sim, f, g):
 if since(sim, f, "wronged", g.id) <= 15 or since(sim, f, "peace_at", g.id) > 10 and denounced(sim, f, g) and since(sim, f, "denounced", g.id) >= WAIT: return 2
 return 1 if denounced(sim, f, g) else 0

const CAUSE = [
["Surprise war", 34.0, 14.0, 14.0, "Every people will remember a war without warning. Sanction them, denounce them and wait %d turns to be judged less harshly." % WAIT],
["Hasty war", 26.0, 5.0, 6.0, "You denounced them only just now. Wait %d turns after a denouncement and other peoples will not hold it against you." % WAIT],
["Formal war", 18.0, 0.0, 0.0, "The world has had fair warning. Only their friends will resent it."]]

static func outlook(sim, g): return CAUSE[cause(sim, sim.p, g)]

## A war has just been declared by p on f: what everyone makes of the way it was done.
static func judge(sim, f, tier):
 var p = sim.p
 var row = CAUSE[tier]
 sim.remember(f, p.id, row[1], "%s declared a %s on us" % [sim.label(p.id), row[0].to_lower()])
 if tier < 2:
  sim.shake(p, row[3] * 0.4)
  if tier == 0: p.faithless = sim.turn
  for other in sim.players:
   if other.id in [p.id, f.id] or not sim.met(other, p) or f.id in other.war: continue
   sim.remember(other, p.id, row[2] * (0.4 + Temperament.part(other, "honour")), "%s went to war on %s %s" % [sim.label(p.id), sim.label(f.id), "without warning" if tier == 0 else "in haste"])
 forget(p, f)

## War wipes the slate of sanctions and denouncements between two peoples.
static func forget(a, b):
 for pair in [[a, b], [b, a]]:
  for k in ["sanctioned", "denounced", "severed"]: pair[0].get(k, {}).erase(pair[1].id)

static func denounce_check(sim, f, g):
 if g.id in f.war: return "You are already at war"
 if g.id in f.allies: return "You are their ally"
 if since(sim, f, "denounced", g.id) < CRY: return "Denounced %d turns ago" % since(sim, f, "denounced", g.id)
 return ""

## Tell the world what they are. It weighs less once sanctions have stood for a while.
static func denounce(sim, f, g):
 var ripe = imposed(sim, f, g) and since(sim, f, "sanctioned", g.id) >= WAIT
 mark(sim, f, "denounced", g.id)
 sim.shift(f, g.id, -5 if ripe else -14)
 sim.remember(g, f.id, 3.0 if ripe else 9.0, sim.label(f.id) + " denounced us")
 for other in sim.players:
  if other.id in [f.id, g.id]: continue
  if g.id in other.allies or other.opinion[g.id] >= 20: sim.shift(other, f.id, -3 if ripe else -6)
  elif g.id in other.war or sim.Parley.mood(sim, other, g) < -15: sim.shift(other, f.id, 4)
  if other.id != f.id: sim.log_event(other.id, "%s denounced %s" % [sim.label(f.id), sim.label(g.id)])

## ---------------------------------------------------------------- sanctions
static func sanction(sim, f, g):
 var lost = 0
 for pair in [[f, g], [g, f]]:
  for l in pair[0].get("lanes", []): if l.partner == pair[1].id: lost += l.gold
 sim.sign_accord(f, g, "Sanctions")
 mark(sim, f, "sanctioned", g.id)
 if not f.has("severed"): f.severed = {}
 f.severed[g.id] = lost
 for pair in [[f, g], [g, f]]: sim.accords(pair[0]).get(pair[1].id, []).erase("Trade pact")
 sim.Trade.sever(sim, f.id, g.id)
 sim.shift(f, g.id, -10)
 # A people that lives by trade feels it more.
 sim.remember(g, f.id, 4.0 + 5.0 * Temperament.part(g, "trade"), sim.label(f.id) + " placed sanctions on us")

static func lift(sim, f, g):
 for pair in [[f, g], [g, f]]: sim.accords(pair[0]).get(pair[1].id, []).erase("Sanctions")
 for k in ["sanctioned", "severed"]: f.get(k, {}).erase(g.id)
 # Lifting only one side of a quarrel leaves the other in place.
 if g.get("sanctioned", {}).has(f.id):
  sim.accords(f)[g.id].append("Sanctions")
  sim.accords(g)[f.id].append("Sanctions")
 sim.remember(g, f.id, -minf(6.0, g.get("grudges", {}).get(f.id, 0.0)), sim.label(f.id) + " lifted their sanctions")
 sim.shift(f, g.id, 7)
 sim.log_event(f.id, "Sanctions on %s are lifted" % sim.label(g.id))

## What open trade between two peoples is worth to g, in gold: roads they had, cities to call on and how much
## their ruler cares for commerce.
static func trade_worth(sim, g, f):
 var lost = f.get("severed", {}).get(g.id, 0) + g.get("severed", {}).get(f.id, 0)
 var gates = mini(5, sim.towns(f.id).size())
 return (12.0 + 5.0 * gates + 2.0 * g.age + 2.5 * lost) * (0.5 + Temperament.part(g, "trade"))

## ---------------------------------------------------------------- harm done in peacetime
## What softens a blow: sanctions that have stood, and a denouncement.
static func soften(sim, f, g):
 var n = 1.0
 if imposed(sim, f, g): n *= 0.5 if since(sim, f, "sanctioned", g.id) >= WAIT else 0.75
 if denounced(sim, f, g): n *= 0.75
 if g.id in f.allies: n *= 1.7
 elif sim.has_accord(f.id, g.id, "Non-aggression"): n *= 1.3
 return n

static func incident(sim, id, kind):
 var p = sim.p
 if id < 0 or id >= sim.players.size() or id == p.id or id in p.war: return
 var g = sim.players[id]
 var row = HARM[kind]
 var n = soften(sim, p, g)
 var fresh = since(sim, g, "wronged", p.id) > 3
 mark(sim, g, "wronged", p.id)
 sim.shift(p, id, -maxi(1, roundi(row[1] * n)))
 var note = "%s %s" % [sim.label(p.id), row[2]]
 if fresh or kind != "blockade": sim.remember(g, p.id, row[0] * n, note)
 else: g.grudges[p.id] = g.get("grudges", {}).get(p.id, 0.0) + row[0] * n
 if sim.has_accord(p.id, id, "Non-aggression"): p.faithless = sim.turn
 if id in p.allies and p.opinion[id] < 10:
  p.allies.erase(id)
  g.allies.erase(p.id)
  for f in [p, g]: sim.log_event(f.id, "The alliance between %s and %s is broken" % [sim.label(p.id), sim.label(id)])
 if fresh: sim.log_event(id, note)
 if id >= sim.humans: answer(sim, g, p)

## An injured ruler decides what to do about it: war, a denouncement, sanctions or nothing yet.
static func answer(sim, g, f):
 var mood = sim.Parley.mood(sim, g, f)
 var war = Temperament.part(g, "war")
 if mood < -58.0 + 26.0 * war and sim.might(g.id) > sim.might(f.id) * (1.35 - 0.7 * war) and g.war.size() < 2:
  play(sim, g, func(): sim.diplomacy(f.id, "Declare war"))
 elif mood < -22.0 and denounce_check(sim, g, f) == "": play(sim, g, func(): sim.diplomacy(f.id, "Denounce"))
 elif mood < -12.0: play(sim, g, func(): if sim.accord_gate(f.id, "Sanctions") == "": sim.diplomacy(f.id, "Sanctions"))

static func play(sim, f, act):
 var was = sim.p
 sim.p = f
 act.call()
 sim.p = was

## ---------------------------------------------------------------- hired swords
const COMPANIES = ["Mercenaries", "Pirates"]
static func count(sim, f): return sim.troops(f.id).filter(func(u): return u.has("mercenary")).size()

static func vessel(sim, f):
 var best = ""
 for k in ["Galley", "Frigate", "Ironclad", "Destroyer"]: if sim.UNITS.has(k) and sim.has(sim.UNITS[k][0], f): best = k
 return best

static func soldier(sim, f):
 var best = "Spearmen"
 for k in sim.UNITS:
  var u = sim.UNITS[k]
  if u[7] == "Land" and u[2] > sim.UNITS[best][2] and not sim.Faiths.UNITS.has(k) and sim.Clans.teacher(k) < 0 and not sim.unique_unit(k) and k not in FLAGLESS and sim.has(u[0], f): best = k
 return best

static func price(sim, f, kind): return (16 if kind == "Mercenaries" else 20) + 9 * f.age

## A town of f they can muster at, the nearest to the people they are meant for.
static func muster(sim, f, kind, id):
 var homes = sim.towns(f.id)
 var there = sim.towns(id) if id >= 0 else []
 if there: homes.sort_custom(func(a, b): return sim.world.near(a.at, there[0].at) < sim.world.near(b.at, there[0].at))
 for c in homes:
  if kind == "Mercenaries": return c.at
  if sim.world.waterway(c.at): return c.at
  for i in sim.world.tiles[c.at].adj: if sim.world.waterway(i) and sim.world.tiles[i].kind != "Lake" and sim.unit_at(i) == null: return i
 return -1

static func hire_check(sim, f, kind):
 if not sim.has("Currency", f): return "Needs Currency"
 if kind == "Pirates" and vessel(sim, f) == "": return "Needs Sailing"
 if f.stock.Gold < price(sim, f, kind): return "Needs %d gold" % price(sim, f, kind)
 if count(sim, f) >= HIRED: return "No more than %d hired companies at once" % HIRED
 if sim.turn - f.get("hired_at", -99) < 3: return "The next company gathers in %d turns" % (3 - sim.turn + f.hired_at)
 if muster(sim, f, kind, -1) < 0: return "Needs a town with open water beside it" if kind == "Pirates" else "Needs a town"
 return ""

static func hire(sim, f, kind, id = -1):
 var why = hire_check(sim, f, kind)
 if why: return why
 f.stock.Gold -= price(sim, f, kind)
 f.hired_at = sim.turn
 var u = sim.spawn(f.id, vessel(sim, f) if kind == "Pirates" else soldier(sim, f), muster(sim, f, kind, id))
 u.mercenary = kind
 u.name = "Pirates" if kind == "Pirates" else "Mercenaries"
 u.xp = 2
 if id >= 0: u.against = id
 sim.log_event(f.id, "%s take your gold   ·   they may strike anyone without a declared war" % u.name)
 return ""

## ---------------------------------------------------------------- trade routes
## Foreign routes that pass within a tile of this unit: [{who, lane}], the one we like least first.
static func lanes_at(sim, u):
 var out = []
 var spots = [u.at] + sim.world.tiles[u.at].adj
 var me = sim.players[u.owner]
 for f in sim.players:
  if f.id == u.owner: continue
  for l in f.get("lanes", []):
   if l.partner == u.owner: continue
   if l.path.any(func(i): return i in spots): out.append({"who": f.id, "lane": l})
 out.sort_custom(func(a, b): return me.opinion[a.who] < me.opinion[b.who])
 return out

static func fighter(sim, u): return not sim.civilian(u) and sim.UNITS[u.kind][2] > 0 and sim.UNITS[u.kind][7] not in ["Air", "Missile", "Space"]

static func blockade_check(sim, u):
 if not fighter(sim, u): return "Only fighting units can close a route"
 return "" if lanes_at(sim, u) else "No foreign trade route passes here"

static func blockade(sim, u):
 if u.has("blockade"):
  u.erase("blockade")
  return ""
 var why = blockade_check(sim, u)
 if why: return why
 var id = lanes_at(sim, u)[0].who
 u.blockade = id
 u.erase("path")
 u.mp = 0
 incident(sim, id, "blockade")
 sim.log_event(sim.p.id, "Blockading the trade of %s" % sim.label(id))
 return ""

## Whoever closes the next tile to this merchant, or null.
static func closed_by(sim, u, next):
 for v in sim.units:
  if v.get("blockade", -1) == u.owner and v.owner != u.owner and (v.at == next or next in sim.world.tiles[v.at].adj): return v
 return null

## Merchants of other peoples within two tiles of a unit, the nearest first. Those inside a city are safe.
static func caravans(sim, u):
 var out = sim.units.filter(func(v): return v.owner != u.owner and v.has("trade") and sim.world.near(v.at, u.at) <= 2.44 and sim.city_at(v.at) == null)
 out.sort_custom(func(a, b): return sim.world.near(a.at, u.at) < sim.world.near(b.at, u.at))
 return out

static func rob_check(sim, u):
 if not fighter(sim, u): return "Only fighting units can rob a merchant"
 if u.mp <= 0: return "Movement spent"
 return "" if caravans(sim, u) else "No merchant within two tiles. A blockade will hold the next one here"

static func rob(sim, u):
 var why = rob_check(sim, u)
 if why: return why
 var prey = caravans(sim, u)[0]
 u.mp = 0
 sim.Trade.pillage(sim, u, prey)
 sim.update_lanes()
 var spoils = sim.p.events[0]
 incident(sim, prey.owner, "pillage")
 sim.log_event(sim.p.id, spoils)
 return ""

## Blockades wear on the peace for as long as they last.
static func turn(sim, f):
 for u in sim.troops(f.id):
  if not u.has("blockade"): continue
  if not lanes_at(sim, u).any(func(r): return r.who == u.blockade): u.erase("blockade")
  else: incident(sim, u.blockade, "blockade")

## ---------------------------------------------------------------- how a computer ruler plays it
static func ai(sim):
 var f = sim.p
 if not sim.towns(f.id): return
 for id in f.get("sanctioned", {}).keys():
  if not sim.has_accord(f.id, id, "Sanctions"): f.sanctioned.erase(id)
  elif since(sim, f, "sanctioned", id) >= 10 and f.get("design", {}).get("id", -1) != id and sim.Parley.mood(sim, f, sim.players[id]) > 2.0: play(sim, f, func(): sim.diplomacy(id, "Lift sanctions"))
 # What a ruler sees in others moves their opinion a little, never far.
 if (sim.turn + f.id) % 7 == 0:
  for g in sim.players:
   if g.id == f.id or g.id in f.war or not sim.towns(g.id) or not sim.met(f, g): continue
   var n = Temperament.regard(sim, f, g)
   if n > 0 and f.opinion[g.id] < 30 or n < 0 and f.opinion[g.id] > -25: sim.shift(f, g.id, n * 2)
 climb(sim, f)
 shadow(sim, f)

## A ruler who means to fight goes up the ladder one step at a time, unless they have no patience for forms.
static func climb(sim, f):
 if not f.has("design"): return
 var g = sim.players[f.design.id]
 var strong = sim.might(f.id) >= sim.might(g.id) * 1.1
 if f.war or not sim.towns(g.id) or g.id in f.allies or sim.turn - f.design.turn > 45 or not strong and sim.turn - f.design.turn > 3 or sim.Parley.mood(sim, f, g) > 22.0:
  f.erase("design")
  return
 var honour = Temperament.part(f, "honour")
 var bold = honour < 0.3 and sim.might(f.id) >= sim.might(g.id) * 1.6
 if bold or cause(sim, f, g) == 2:
  f.erase("design")
  sim.diplomacy(g.id, "Declare war")
  return
 if denounced(sim, f, g): return
 if not imposed(sim, f, g) and Temperament.part(f, "trade") < 0.9 and sim.accord_gate(g.id, "Sanctions") == "": sim.diplomacy(g.id, "Sanctions")
 elif not imposed(sim, f, g) or since(sim, f, "sanctioned", g.id) >= WAIT:
  if denounce_check(sim, f, g) == "": sim.diplomacy(g.id, "Denounce")

## Rulers with a taste for it pay others to rob the people they dislike.
static func shadow(sim, f):
 if Temperament.part(f, "guile") < 0.55 or (sim.turn + f.id * 3) % 8 or f.war or count(sim, f) >= 2: return
 var mark_ = -1
 var worst = -4.0
 for g in sim.players:
  if g.id == f.id or g.id in f.allies or not sim.towns(g.id) or not sim.met(f, g) or not g.get("lanes", []): continue
  var mood = sim.Parley.mood(sim, f, g)
  if mood < worst:
   worst = mood
   mark_ = g.id
 if mark_ < 0: return
 var sea = sim.players[mark_].lanes.any(func(l): return l.sea)
 for kind in (["Pirates", "Mercenaries"] if sea else ["Mercenaries"]):
  if f.stock.Gold >= price(sim, f, kind) + 15 and hire(sim, f, kind, mark_) == "": return

## Hired men sent against someone hunt their merchants. Returns whether the unit has had its turn.
static func ai_unit(sim, u):
 if not u.has("against"): return false
 var id = u.against
 if id in sim.p.war or id in sim.p.allies or not sim.towns(id) or sim.turn - sim.p.get("hired_at", 0) > 30:
  u.erase("against")
  u.erase("blockade")
  return false
 if u.hp < 45: return false
 if caravans(sim, u).any(func(v): return v.owner == id) and caravans(sim, u)[0].owner == id: return rob(sim, u) == ""
 if u.has("blockade"): return true
 if lanes_at(sim, u).any(func(r): return r.who == id) and lanes_at(sim, u)[0].who == id: return blockade(sim, u) == ""
 var best = -1
 var near = 24.0
 var sea = sim.UNITS[u.kind][7] == "Sea"
 for l in sim.players[id].get("lanes", []):
  for i in l.path:
   if sim.world.tiles[i].water != sea or sim.city_at(i): continue
   var d = sim.world.near(i, u.at)
   if d < near:
    near = d
    best = i
 if best < 0: return false
 var hop = sim.approach(u, best)
 if hop >= 0: sim.step(u, hop)
 return true
