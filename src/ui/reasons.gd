extends RefCounted
## What each figure on a city's population tab is made of: rows of [what, how much].
## The rules themselves live in society.gd, livelihood.gd, loyalty.gd, siege.gd and works.gd. Whatever a list here does not
## name is shown as Other, so every list always adds up to the figure the game uses.

static func whole(rows, total, low = -INF, high = INF, least = 0.5):
 rows = rows.filter(func(r): return absf(r[1]) >= 0.05)
 rows.sort_custom(func(a, b): return absf(a[1]) > absf(b[1]))
 var left = total - rows.reduce(func(s, r): return s + r[1], 0.0)
 if absf(left) >= least: rows.append(["Limit of %d" % total if (total <= low and left > 0.0) or (total >= high and left < 0.0) else "Other", left])
 return rows

## Births and deaths for every 1,000 people, the change in people each turn and the turns until the next resident.
static func growth(sim, c):
 var D = sim.Life.DATA
 var f = sim.players[c.owner]
 var net = sim.income(c)[0]
 var v = sim.Life.rates(sim, c, net)
 var part = func(k): return float(D.get(k, 0.0))
 var ration = maxf(0.1, part.call("ration") * c.pop)
 var diet = clampf(net / ration, -1.0, 1.0)
 var crowd = 1.0 - clampf(net / (part.call("surplus") * c.pop + 1.0), 0.0, 1.0)
 var care = sim.health(c) * 0.01
 var water = float(sim.Life.fresh(sim, c))
 var clean = 0.5 * int("Engineering" in f.tech) + 0.5 * int("Medicine" in f.tech)
 var famine = part.call("famine") * minf(1.0, -net / ration) if net < 0 else 0.0
 var born = [["Usual rate", part.call("birth")], ["Food to spare" if diet >= 0.0 else "Hunger", diet * part.call("birth_diet")], ["Health", care * part.call("birth_care")], ["Fresh water", water * part.call("birth_water")],
  ["Life in a later age", -f.age * part.call("modern")], ["City life", -minf(1.0, c.pop / maxf(1.0, part.call("urban_scale"))) * part.call("urban")], ["Too little food to spare", -crowd * part.call("birth_crowd")],
  ["Happiness", (sim.society.happiness(sim, c) - 50) * 0.08], ["Taxes", float(sim.Taxes.births(sim, c))]]
 var dead = [["Usual rate", part.call("death")], ["Too little food to spare", crowd * part.call("crowd")], ["Health", -care * part.call("health")], ["Engineering and medicine", -part.call("medicine") * clean], ["Fresh water", -water * part.call("water")], ["Hunger", -minf(0.0, diet) * part.call("hunger") + famine]]
 var people = c.get("people", float(c.pop)) + c.pop - c.get("census", c.pop)
 return {"net": net, "births": v[0], "deaths": v[1] + famine, "born": whole(born, v[0], D.get("min_birth", 0.0)), "dead": whole(dead, v[1] + famine, D.get("min_death", 0.0)),
  "gain": people * (v[0] - v[1] - famine) * part.call("cohort") / 1000.0, "basket": sim.Life.basket(sim, c) if sim.nomadic(c) else [], "next": sim.Life.growth(sim, c, net)}

static func health(sim, c):
 var f = sim.players[c.owner]
 var has = func(k): return int(k in c.built)
 var rows = [["Every settlement", 58], ["River or coast", 10 * int(sim.world.tiles[c.at].river >= 0 or sim.world.riverside(sim.world.tiles[c.at]) or sim.shore(c) >= 0)],
  ["Medical and engineering technologies", 7 * ["Medicine", "Anatomy", "Pharmacology", "Engineering", "Genetic Engineering"].filter(func(k): return sim.has(k, f)).size()],
  ["Government and policies", sim.rule_bonus(f, "health")], ["Religion", sim.Faiths.local(sim, c, "health")], ["Governor and gifts", sim.Governors.sum(sim, c, "health")],
  ["Peaceful plazas", 9 * int(sim.Clans.granted(sim, f, "Peaceful plazas"))], ["Siege", -12 * int(sim.Siege.besieged(sim, c))],
  ["Crowding", -int(maxi(0, c.pop - 6) * (0.8 if has.call("Aqueduct") else 1.6))], ["Pollution", -int(c.get("pollution", 0.0) * 0.6)], ["Plague", -20 * int(c.get("plague", 0) > sim.turn)]]
 for e in [["Aqueduct", 12], ["Hospital", 15], ["Bathhouse", 10], ["Park", 5]]: rows.append([e[0], e[1] * has.call(e[0])])
 return whole(rows, sim.health(c), 5, 100)

static func happiness(sim, c):
 var f = sim.players[c.owner]
 var soc = sim.society
 var rows = [["Every settlement", 34], ["Luxuries", soc.FINE * mini(10, sim.Trade.fineries(sim, c).size())], ["Health", int(sim.health(c) * 0.42)], ["Religion", sim.Faiths.local(sim, c, "content") + 4 * int(sim.faithful(c))], ["Shared culture", 4 * int(sim.follows(c))], ["Great works", 2 * mini(4, c.works.size())],
  ["No work", -4 * soc.unemployed(sim, c)], ["Pollution", -int(c.get("pollution", 0.0) * 0.4)], ["Turmoil", -15 * int(sim.turmoil(f))], ["Strained rule", -6 * int(sim.strained(f))], ["War weariness", -int(f.get("weariness", 0.0))],
  ["Crime", -int(soc.crime(sim, c) / 2)], ["At war", -6 * f.war.filter(func(w): return w < sim.players.size()).size()], ["Damage to the city", -int(maxi(0, 100 - c.hp) * 0.25)], ["Governor and gifts", sim.Governors.sum(sim, c, "happy")],
  ["Taxes", sim.Taxes.mood(sim, c)], ["Siege", -20 * int(sim.Siege.besieged(sim, c))], ["Revolt", -25 * int(sim.Siege.revolting(sim, c))], ["Unease", -8 * int(c.get("uneasy", 0) > sim.turn)]]
 if f.has("stars"): rows.append(["Goods from other worlds", mini(10, sim.Aliens.exotics(sim, f).size())])
 for b in soc.DELIGHTS: if b in c.built: rows.append([b, soc.DELIGHTS[b]])
 return whole(rows, soc.happiness(sim, c), 0, 100)

static func crime(sim, c):
 var f = sim.players[c.owner]
 var soc = sim.society
 var rows = [["No work", 6 * soc.unemployed(sim, c)], ["Crowding", 2 * maxi(0, c.pop - 6)], ["Unrest", int(30.0 * sim.unrest(f))], ["Progress through the ages", -2 * f.age], ["Government technology", -8 * int("Government" in f.tech)], ["Laws", -4 * int("Laws" in f.tech)],
  ["Courthouse", -14 * int("Courthouse" in c.built)], ["Barracks", -3 * int("Barracks" in c.built)], ["Foreign agents", 12 * int(c.get("agitated", 0) > sim.turn)], ["Unease", 15 * int(c.get("uneasy", 0) > sim.turn)], ["Revolt", 25 * int(sim.Siege.revolting(sim, c))],
  ["Governor and gifts", -sim.Governors.sum(sim, c, "crime")], ["Taxes", sim.Taxes.crime(sim, c)]]
 return whole(rows, soc.crime(sim, c), 0, 100)

static func work(sim, c, roles):
 var rows = [["Working the land", roles.tiles.size() + roles.crew.values().reduce(func(a, b): return a + b, 0)]]
 for k in roles.desks: rows.append([k, roles.desks[k]])
 rows.append(["City center", roles.idle])
 return rows.filter(func(r): return r[1] > 0)

static func water(sim, c):
 var t = sim.world.tiles[c.at]
 if t.river >= 0: return "The city stands on a river"
 if t.get("oasis", false): return "The city stands at an oasis"
 if t.adj.any(func(i): return sim.world.tiles[i].kind == "Lake"): return "A lake lies beside the city"
 if sim.world.riverside(t): return "A great river runs beside the city"
 if sim.Life.spring(sim, c): return "A river rises beside the city"
 if sim.Life.fresh(sim, c): return "A water main brings it from another city"
 return "No river, lake or oasis beside the city"

static func defense(sim, c):
 var f = sim.players[c.owner]
 var g = sim.Siege.garrison(sim, c)
 return whole([["Every settlement", 5.0], ["Your age", 2.4 * f.age], ["Standing walls", sim.Siege.defence(sim, c)], ["Garrison", 0.6 * sim.Warfare.strength(sim, g) if g else 0.0]], sim.Siege.strength(sim, c))

static func armor(sim, c):
 var full = sim.armor_max(c)
 if full <= 0: return []
 return whole([["City walls", 70 * int("City walls" in c.built)], ["Great Wall", 50 * int("Great Wall" in c.built)], ["City size", 6 * sim.stage(c)], ["Governor and gifts", sim.Governors.sum(sim, c, "armor")], ["Damage", sim.armor_of(c) - full]], sim.armor_of(c))

static func border(sim, c): return whole([["Every settlement", 1.0], ["Residents", c.pop * 0.5], ["Buildings", c.built.size() * 0.3]], sim.border_rate(c), -INF, INF, 0.05)

static func energy(sim, c):
 var made = {}
 var used = {"Residents": -3 * c.pop}
 for i in sim.territory(c):
  var k = sim.world.tiles[i].improvement
  var rule = sim.Works.INFRA.get(k, {})
  if rule.get("load", 0): used[k] = used.get(k, 0) - rule.load
  if rule.has("energy"): made[k] = made.get(k, 0) + rule.energy
 for b in c.built: if sim.Works.LOAD.has(b): used[b] = -sim.Works.LOAD[b]
 var e = sim.Works.energy(sim, c)
 # Plants may stand idle or lack a crew, so what they make is checked against the real figure.
 return whole(made.keys().map(func(k): return [k, made[k]]), e[0]) + whole(used.keys().map(func(k): return [k, used[k]]), -e[1])

## Who wins people over here each turn: your own rule, and foreign peoples close by or along trade routes.
static func sway(sim, c, aspect):
 var f = sim.players[c.owner]
 var rows = []
 if aspect == "culture":
  if sim.has("Language", f): rows.append(["Your influence here", 1 + int(sim.city_influence(c, sim.income(c)) / 6.0)])
 elif f.faith: rows.append(["Your faith preached here", (2 if "Sacred site" in c.built else 1) + sim.Faiths.wide(f, "spread") + sim.Governors.sum(sim, c, "faith")])
 for o in sim.players:
  if o.id == f.id or aspect == "faith" and not o.faith or aspect == "culture" and not sim.has("Language", o): continue
  var near = sim.towns(o.id).filter(func(t): return (sim.faithful(t) if aspect == "faith" else sim.follows(t)) and (sim.world.near(t.at, c.at) < 5 or c.owner in o.routes)).size()
  if near: rows.append([sim.label(o.id), "from %d cit%s" % [near, "y" if near == 1 else "ies"]])
 return rows
