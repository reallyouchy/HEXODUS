extends RefCounted
## The small powers of the world. City states prize good relations and pay for them, each in its own
## way. Barbarian clans each have a temper: some raid whoever is weak, some keep a bargain,
## some will fight for anyone's gold. Either can be hired, and either can kneel.

## [name, calling, bonus text, per-turn yield for a patron, mercenary]
## Yields: food and industry go to the capital, the rest to the treasury, culture and scholarship.
const STATES = [
 ["Tyre", "Harbor city", "+4 gold each turn, and sea trade routes earn 1 more", {"gold": 4}, "Galley"],
 ["Byblos", "Scribe city", "+3 scholarship each turn", {"lore": 3}, "Archers"],
 ["Petra", "Caravan city", "+3 gold and +1 renown each turn", {"gold": 3, "culture": 1}, "Horsemen"],
 ["Sparta", "Warrior city", "New soldiers sworn to you arrive every 12 turns", {"troops": 12}, "Spearmen"],
 ["Delphi", "Oracle city", "+3 renown and +1 scholarship each turn", {"culture": 3, "lore": 1}, "Archers"],
 ["Samarkand", "Silk city", "+2 gold, +1 renown and +1 scholarship each turn", {"gold": 2, "culture": 1, "lore": 1}, "Horse Archer"],
 ["Uruk", "Granary city", "+5 food each turn in your capital", {"food": 5}, "Spearmen"],
 ["Great Zimbabwe", "Mason city", "+4 industry each turn in your capital", {"industry": 4}, "Archers"]]
## [name, temper, what it means, chance of a raid each turn, relations needed for peace, mercenary, price factor]
const CLANS = [
 ["Wolf clan", "Raiders", "They strike whoever looks weakest and respect only gold or force", 0.16, 12, "Spearmen", 1.0],
 ["Iron clan", "Sellswords", "They seldom raid. Their riders belong to whoever pays", 0.05, -10, "Horsemen", 0.7],
 ["Sea wolves", "Reavers", "They fall on coasts and river towns", 0.15, 15, "Longship", 1.0],
 ["Horse lords", "Wanderers", "They move camp often, raid deep, and honor a gift for a long time", 0.12, 5, "Horsemen", 0.9],
 ["Stone kin", "Keepers", "They leave others alone until someone settles too near", 0.03, -25, "Archers", 1.2],
 ["Ash people", "Zealots", "They hate cities, and the larger the city the more they hate it", 0.18, 30, "Spearmen", 1.4]]

static func setup(sim, minors):
 var n = sim.players.size()
 var states = mini(minors, STATES.size())
 var clans = clampi(int(sim.world.tiles.size() / 900.0) + 1, 1, CLANS.size())
 for j in states + clans:
  if n + j >= sim.world.starts.size(): break
  var state = j < states
  var row = STATES[j] if state else CLANS[j - states]
  sim.posts.append({"at": sim.world.starts[n + j], "type": "Envoy" if state else "Warden", "label": row[0], "id": n + j, "trait": j if state else j - states, "overlord": -1, "hp": 100, "truce": {}, "hired": -99, "target": -1})

static func row(post):
 var list = STATES if post.type == "Envoy" else CLANS
 return list[clampi(post.get("trait", 0), 0, list.size() - 1)]

static func calling(post): return row(post)[1]
static func about(post): return row(post)[2]

## How a people stands with a small power: 0 none, 1 friend (half the bonus), 2 patron (all of it).
static func standing(sim, f, post):
 if post.type != "Envoy": return 0
 if post.get("overlord", -1) == f.id: return 2
 return 1 if f.opinion[post.id] >= 20 and post.get("overlord", -1) < 0 else 0

static func price(sim, f, post):
 var r = row(post)
 var factor = 1.0 if post.type == "Envoy" else r[6]
 return maxi(8, roundi((10 + 7 * f.age) * factor * (1.0 - clampf(f.opinion[post.id], 0.0, 60.0) * 0.006)))

## The best soldier the small power can field in this age.
static func soldier(sim, f, post):
 var r = row(post)
 if f.age < 5: return r[4] if post.type == "Envoy" else r[5]
 var best = "Spearmen"
 for k in sim.UNITS:
  var u = sim.UNITS[k]
  if u[7] == "Land" and not sim.Faiths.UNITS.has(k) and u[2] > sim.UNITS[best][2] and sim.has(u[0], f): best = k
 return best

## What can be asked of a small power now: [name, note, reason it is refused or ""].
static func choices(sim, f, post):
 var id = post.id
 var gold = f.stock.Gold
 var out = []
 var cost = price(sim, f, post)
 var why = ""
 if not sim.has("Coinage", f): why = "Needs Coinage"
 elif gold < cost: why = "Needs %d gold" % cost
 elif sim.turn - post.get("hired", -99) < 8: why = "Their companies are away"
 elif post.type == "Envoy" and f.opinion[id] < 5: why = "Needs 5 relations"
 out.append(["Hire mercenaries", "%d gold   ·   %s" % [cost, soldier(sim, f, post)], why])
 if post.type == "Envoy":
  why = ""
  if post.get("overlord", -1) == f.id: why = "Already sworn to you"
  elif f.opinion[id] < 45: why = "Needs 45 relations"
  elif gold < 40: why = "Needs 40 gold"
  elif post.get("overlord", -1) >= 0 and sim.players[post.overlord].opinion[id] >= f.opinion[id]: why = "Sworn to " + sim.label(post.overlord)
  out.append(["Offer protection", "40 gold   ·   becomes your vassal", why])
 else:
  var truce = post.truce.get(f.id, -1) - sim.turn
  out.append(["Pay tribute", "%d gold   ·   20 turns of peace" % (6 + 3 * f.age), "Peace for %d turns" % truce if truce > 0 else ("Needs Coinage" if not sim.has("Coinage", f) else ("Needs %d gold" % (6 + 3 * f.age) if gold < 6 + 3 * f.age else ""))])
  var foe = rival(sim, f, post)
  out.append(["Incite raid", "%d gold   ·   against %s" % [cost + 5, sim.label(foe) if foe >= 0 else "nobody near"], "No rival within reach" if foe < 0 else ("Needs Coinage" if not sim.has("Coinage", f) else ("Needs %d gold" % (cost + 5) if gold < cost + 5 else ""))])
  out.append(["Settle the clan", "50 relations   ·   they found a city state", "" if f.opinion[id] >= 50 else "Needs 50 relations"])
  var troop = attacker(sim, f, post)
  out.append(["Storm the camp", "a fighting unit beside it", "" if troop else "No unit beside the camp"])
 return out

static func attacker(sim, f, post):
 for u in sim.troops(f.id):
  if u.mp > 0 and sim.UNITS[u.kind][2] > 0 and (u.at == post.at or post.at in sim.world.tiles[u.at].adj): return u
 return null

static func rival(sim, f, post):
 var best = -1
 var near = 14.0
 for c in sim.cities:
  if c.owner == f.id or c.owner in f.allies: continue
  var d = sim.world.near(c.at, post.at) - (4.0 if c.owner in f.war else 0.0)
  if d < near:
   near = d
   best = c.owner
 return best

static func act(sim, f, post, k):
 for c in choices(sim, f, post): if c[0] == k and c[2]: return c[2]
 var cost = price(sim, f, post)
 match k:
  "Hire mercenaries":
   f.stock.Gold -= cost
   var at = sim.towns(f.id)[0].at if sim.towns(f.id) else sim.p.home
   var kind = soldier(sim, f, post)
   if sim.UNITS[kind][7] == "Sea" and not sim.world.waterway(at):
    var wet = sim.world.tiles[at].adj.filter(func(a): return sim.world.waterway(a) and sim.unit_at(a) == null)
    if wet: at = wet[0]
    else: kind = "Spearmen"
   var u = sim.spawn(f.id, kind, at)
   u.xp = 2
   u.mercenary = post.label
   post.hired = sim.turn
   f.opinion[post.id] += 3
   sim.log_event(f.id, "%s from %s march under your banner" % [kind, post.label])
  "Offer protection":
   f.stock.Gold -= 40
   if post.get("overlord", -1) >= 0: sim.log_event(post.overlord, "%s has left your protection for %s" % [post.label, sim.label(f.id)])
   post.overlord = f.id
   sim.log_event(f.id, "%s is now your vassal   ·   %s" % [post.label, about(post)])
  "Pay tribute":
   f.stock.Gold -= 6 + 3 * f.age
   post.truce[f.id] = sim.turn + 20
   f.opinion[post.id] += 6
  "Incite raid":
   post.target = rival(sim, f, post)
   f.stock.Gold -= cost + 5
   raid(sim, post, true)
  "Settle the clan": settle(sim, f, post)
  "Storm the camp": return storm(sim, f, post)
 return ""

## A clan won over by friendship lays down its spears and becomes a city state.
static func settle(sim, f, post):
 var used = sim.posts.filter(func(q): return q.type == "Envoy").map(func(q): return q.get("trait", 0))
 var open = range(STATES.size()).filter(func(j): return j not in used)
 var old = post.label
 post.type = "Envoy"
 post.trait = open[0] if open else 3
 post.label = STATES[post.trait][0] if open else old + " hall"
 post.overlord = f.id
 f.war.erase(post.id)
 sim.log_event(f.id, "The %s have built a city, %s, under your protection" % [old, post.label])

static func storm(sim, f, post):
 var u = attacker(sim, f, post)
 var might = sim.power(u) * u.hp / 100.0
 var guard = 10.0 + 4.0 * f.age + 0.1 * post.hp
 u.mp = 0
 u.hp -= clampi(roundi(34.0 * guard / maxf(1.0, might)), 8, 60)
 post.hp -= clampi(roundi(48.0 * might / guard), 15, 100)
 f.opinion[post.id] = mini(f.opinion[post.id], -20)
 u.xp += 2
 if post.hp > 0:
  sim.bury()
  return "The camp holds   ·   its strength is %d%%" % post.hp
 var loot = 12 + 6 * f.age
 f.stock.Gold += loot
 sim.honor(f, 6)
 sim.log_event(f.id, "The %s camp is broken   ·   +%d gold, +6 renown" % [post.label, loot])
 wander(sim, post, 9.0)
 post.hp = 60
 post.truce[f.id] = sim.turn + 12
 sim.bury()
 return ""

static func wander(sim, post, reach):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, post.id])
 for k in 60:
  var i = rng.randi() % sim.world.tiles.size()
  var t = sim.world.tiles[i]
  if t.water or t.owner >= 0 or t.kind in ["Mountains", "Volcano"] or sim.world.near(i, post.at) > reach or sim.post_at(i) or sim.unit_at(i): continue
  post.at = i
  return

static func raid(sim, post, hired = false):
 var r = row(post)
 var best = null
 var top = -INF
 for c in sim.cities:
  var d = sim.world.near(c.at, post.at)
  if d > (16.0 if hired else 9.0) or (hired and c.owner != post.target): continue
  var f = sim.players[c.owner]
  if not hired:
   if post.truce.get(c.owner, -1) > sim.turn or f.opinion[post.id] >= r[4]: continue
   if r[1] == "Reavers" and not sim.world.tiles[c.at].adj.any(func(a): return sim.world.waterway(a)): continue
   if r[1] == "Keepers" and d > 4.5: continue
  var score = -d + (c.pop if r[1] == "Zealots" else -0.5 * c.pop) - f.opinion[post.id] * 0.1
  if score > top:
   top = score
   best = c
 if best == null: return
 var f = sim.players[best.owner]
 var guards = sim.troops(best.owner).filter(func(u): return sim.UNITS[u.kind][2] > 0 and (u.at == best.at or best.at in sim.world.tiles[u.at].adj))
 if guards or "City walls" in best.built:
  if guards:
   guards[0].hp = maxi(12, guards[0].hp - 14)
   guards[0].xp += 1
  post.hp = maxi(20, post.hp - 20)
  sim.log_event(best.owner, "Your garrison at %s drove off the %s" % [best.name, post.label])
 else:
  var gold = mini(f.stock.Gold, 5 + 3 * f.age)
  f.stock.Gold -= gold
  best.food = maxf(0.0, best.food - 5.0)
  best.hp = maxi(20, best.hp - 14)
  sim.log_event(best.owner, "The %s raided %s   ·   %s5 food lost" % [post.label, best.name, "%d gold and " % gold if gold else ""])
 if hired: post.target = -1

## Patrons collect what their city states give.
static func income(sim, f):
 var capital = sim.towns(f.id)[0] if sim.towns(f.id) else null
 for post in sim.posts:
  var rank = standing(sim, f, post)
  if rank == 0: continue
  var share = 0.5 * rank
  var y = STATES[post.get("trait", 0)][3]
  f.stock.Gold += int(y.get("gold", 0) * share)
  sim.honor(f, y.get("culture", 0) * share)
  f.knowledge += int(ceil(y.get("lore", 0) * share))
  if capital:
   capital.food += y.get("food", 0) * share
   capital.prod += int(y.get("industry", 0) * share)
   if rank == 2 and y.has("troops") and sim.turn % int(y.troops) == 0:
    sim.spawn(f.id, soldier(sim, f, post), capital.at)
    sim.log_event(f.id, "%s sends you soldiers" % post.label)
  if rank == 2: sim.see(f, post.at, 2)

static func play_round(sim, rng):
 for post in sim.posts:
  if not post.has("truce"): continue
  post.hp = mini(100, post.hp + 2)
  if post.type == "Envoy":
   var lord = post.get("overlord", -1)
   if lord >= 0:
    sim.players[lord].opinion[post.id] -= int(sim.turn % 6 == 0)
    if sim.players[lord].opinion[post.id] < 15:
     sim.log_event(lord, "%s no longer looks to you for protection" % post.label)
     post.overlord = -1
   continue
  var r = row(post)
  if sim.turn > 14 and rng.randf() < r[3] * [0.5, 1.0, 1.3, 1.6][clampi(sim.options.difficulty, 0, 3)]: raid(sim, post)
  if r[1] == "Wanderers" and sim.turn % 15 == 0: wander(sim, post, 7.0)

## Computer peoples court the small powers they can reach.
static func ai(sim, f):
 if (sim.turn + f.id) % 6 or not sim.has("Coinage", f) or f.stock.Gold < 30: return
 var near = sim.posts.filter(func(q): return q.at in f.seen)
 if near.is_empty(): return
 var post = near[(sim.turn / 6 + f.id) % near.size()]
 for k in ["Offer protection", "Pay tribute" if f.stock.Gold < 90 else "Hire mercenaries"]:
  if choices(sim, f, post).any(func(c): return c[0] == k and c[2] == "") and (k != "Offer protection" or f.stock.Gold >= 60):
   act(sim, f, post, k)
   return
 if f.stock.Gold >= 40: sim.diplomacy(post.id, "Offer gift")
