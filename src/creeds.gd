extends RefCounted
## One rule for each people that nobody else plays by. The bonuses in gifts_data.gd add to what a people does. A creed changes
## how it is done. Creeds work by themselves, so computer peoples play by them too.
const Gifts = preload("res://src/gifts.gd")

## One row for each people in Rules.RULERS, in the same order: [key, title, what it does].
const ROWS = [
["gangs", "Season of the flood", "While one of her cities builds a wonder, every other city sends it a third of its industry"],
["cities", "King of Asia", "A city he captures is fully his at once, with full loyalty and no unrest"],
["hajj", "The golden hajj", "Gold he spends on purchases comes back as culture, 1 for every 8 gold"],
["saddle", "Born in the saddle", "Her mounted troops cost no upkeep, and every victory restores the troops that won it to full health"],
["terraces", "Stairs of stone", "Every mountain inside his borders gives its city 2 food and 2 industry, with nobody working it"],
["edicts", "The will of the empress", "Her policies can change on any turn, at no cost"],
["ocean", "People of the canoe", "Every sea or lake tile he works gives 1 food and 1 industry more. Cities away from the coast make a third less industry"],
["plunder", "Strandhögg", "Pillaging pays double and takes no movement"],
["satraps", "King of the lands", "City states accept him as suzerain at 20 relations"],
["volleys", "Tanegashima", "Ranged and gunpowder troops need no materials and cost half as much gold"],
["captives", "The flower war", "Every victory brings a new resident to his capital"],
["bows", "Land of the bow", "Ranged troops are trained in pairs"],
["count", "The long count", "Every 20 turns a technology is completed for free. His own scholars make 30% less science"],
["colonia", "Colonia", "Every city he founds starts with a Monument, a Granary and City walls, as soon as he knows how to build them"],
["dharma", "The edicts of Dhamma", "He can never declare war. Every city makes 20% more of everything while he is at peace"],
["tumens", "Arrow storm", "His mounted troops can strike twice in a turn"],
["prizes", "Letters of marque", "Ships beaten by her ships join her fleet"],
["impi", "Age regiments", "In every new age each of his cities raises a free melee company"],
["marches", "The grand march", "His land troops move twice as far while he is at war. His cities make 15% less industry at peace"],
["ballot", "The peaceful handover", "He changes government at any time at no cost, and each new form of government gives 20 culture for every age reached"],
["bishops", "Alcuin's schools", "Every city that follows his faith makes 3 science more for each age reached. A city he captures takes his faith"],
["honor", "The word of Saladin", "Computer rulers never refuse his offer of peace"],
["bombards", "The great bombards", "Walls do not stop his siege engines. All of their damage reaches the city"],
["ibadat", "House of worship for all", "A city makes 6% more of everything for each faith followed in it"],
["andes", "Crossing the Andes", "Every tile takes his land troops one move, whatever the ground"],
["frost", "Winter is ours", "Every tundra, taiga or ice tile she works gives 2 food and 1 industry more"],
["embers", "They will rise again", "Her fallen troops return once, in the capital, at half health"],
["hangul", "Letters for everyone", "Technologies that a people he has met already knows cost 40% less science"],
["palapa", "The Palapa oath", "Every city on another landmass than his capital makes 4 gold and 4 industry more for each age reached"],
["forest", "The standing forest", "Woods that nobody works give their city 1 food and 1 industry. He can never build mines"],
["refuge", "A home for the displaced", "Whenever any city in the world is captured, each of her cities gains a resident"],
["codex", "Corpus juris", "Every third wonder they hold adds a policy slot"],
["drill", "The oblique order", "His troops strike 30% harder at any people that has more troops than he does"],
["wager", "The queen's wager", "Newly seen land and sea pays 1 gold and 1 culture for every 3 tiles"],
["wisdom", "House of Wisdom", "Every 12 turns each trade partner that knows more teaches him a third of a technology"],
["levies", "Fifty-four hundred at his table", "Troops cost 5% less for every city he holds, each city taking its share of what is left"],
["tablets", "The library of Nineveh", "Every victory brings a third of a technology. His own scholars make 20% less science"],
["friend", "Enkidu", "His oldest company never dies. Beaten, it returns to the capital with all it has learned"],
["gardens", "City of wonders", "Every wonder makes its city 8% better at everything"],
["barays", "The great reservoirs", "His cities grow twice as fast. Buildings take 30% more industry"],
["voyage", "Seven canoes", "Cities he founds on another landmass start with 4 residents, and never count against how many he can govern"],
["stele", "Laws in stone", "His policies never grow old, and once adopted they can never be dropped"],
["corvee", "House of eternity", "Wonders need no materials"],
["league", "The Delian League", "Every city makes 4% more science and influence for each city state that is his friend"],
["agoge", "The few", "Every city makes 40% more of everything while he holds four cities or fewer"],
["measure", "One measure", "Any building that stands in his capital takes half the industry in every other city"],
["rubicon", "The die is cast", "In the first 10 turns of a war his troops strike 35% harder"],
["mission", "The nine saints", "Every foreign city that follows his faith pays him 2 gold a turn for each age reached"],
["oxhide", "The ox hide", "Land costs her a third of the usual gold"],
["reading", "The long peace", "Every 8 turns without war make his science 1% greater. A war starts the count again"],
["scourge", "The scourge of God", "Every 10 turns each people he has met with less than half his strength pays him a tenth of its treasury"],
["cape", "The cape route", "A trade route earns more the longer it is: 1 more of everything it carries for every 4 tiles"],
["bourse", "The Amsterdam exchange", "His banks hold twice as much and pay twice the interest"],
["sling", "The smaller shepherd", "While any people he has met holds more cities than he does, his cities make 15% more and his troops strike 20% harder"],
["herds", "The great herds", "Open land he works and leaves unbuilt gives 2 food and 1 industry more. He can never build farms"],
["homestead", "The Homestead Act", "Settlers leave without taking a resident from their city"],
["satrapy", "The royal road", "There is no limit to how many cities he can govern"],
["artisans", "The craftsmen of Samarkand", "Every city he captures sends 2 residents and 40 industry for each age reached to his capital"],
["wedding", "Let others wage war", "A city state that has been sworn to her for 40 turns joins her realm for good"],
["golden", "The golden age", "After every victory all his cities make 15% more of everything for 5 turns"],
["treasury", "The temple treasury", "Buildings cost half as much gold in any city that has a Temple"],
["passes", "The mountain passes", "Enemy troops lose 8 health every turn inside her borders"],
["masons", "Built of stone", "Every fifth building he finishes brings another one free"],
["sankore", "The books of Timbuktu", "Every 3 gold a city makes also give 1 science"],
["cantons", "The canton system", "Troops standing in a city give it 1 food and 1 industry for each age reached"],
["danegeld", "Danegeld", "Whoever makes peace with him pays him a quarter of their treasury"],
["bell", "The bell at the gate", "His taxes never make anyone unhappy"],
["reich", "Bishops of the realm", "Cities with a Temple never count against how many he can govern"],
["guests", "Guests and strangers", "A city makes 8% more of everything for each culture living in it beyond the first"],
["domesday", "The Domesday Book", "Every tile a city holds pays 1 gold. Taxes on residents bring in half"],
["dhahab", "The incomparable palace", "His troops strike 4% harder for every different luxury his cities work"]]

static func of(sim, f): return ROWS[sim.root(f.civ)] if f.get("civ", -1) >= 0 else ROWS[0]
static func has(sim, f, key): return ROWS[sim.root(f.civ)][0] == key
static func text(i): return "%s: %s" % [ROWS[i][1], ROWS[i][2]]

## ---------------------------------------------------------------- landmasses
static var lands = {}
## Which stretch of connected land every tile belongs to, counted once for each world.
static func land(sim, at):
 var key = [sim.world.world_seed, sim.world.tiles.size()]
 if lands.get("key") != key:
  var of_tile = PackedInt32Array()
  of_tile.resize(sim.world.tiles.size())
  of_tile.fill(-1)
  var n = 0
  for i in sim.world.tiles.size():
   if of_tile[i] >= 0 or sim.world.tiles[i].water: continue
   var open = [i]
   of_tile[i] = n
   while open:
    var a = open.pop_back()
    for b in sim.world.tiles[a].adj:
     if of_tile[b] < 0 and not sim.world.tiles[b].water:
      of_tile[b] = n
      open.append(b)
   n += 1
  lands = {"key": key, "of": of_tile}
 return lands.of[at]
static func abroad(sim, f, at):
 var seat = sim.capital(f.id)
 return seat != null and seat.at != at and land(sim, seat.at) != land(sim, at)

## ---------------------------------------------------------------- what cities make
const KEYS = ["food", "prod", "sci", "gold", "cult"]
## What a city makes once the creed of its people and the policies in force have had their say. Food, industry, science, gold, culture.
static func yields(sim, c, worked, v):
 var f = sim.players[c.owner]
 var out = v.duplicate()
 var pct = [0.0, 0.0, 0.0, 0.0, 0.0]
 var each = func(n): for i in 5: pct[i] += n
 var age = 1 + f.age
 match of(sim, f)[0]:
  "terraces":
   var n = sim.territory(c).filter(func(i): return sim.world.tiles[i].kind in ["Mountains", "Volcano"]).size()
   out[0] += 2 * n
   out[1] += 2 * n
  "ocean":
   var n = worked.filter(func(i): return sim.world.tiles[i].water).size()
   out[0] += n
   out[1] += n
   if sim.shore(c) < 0: pct[1] -= 33.0
  "count": pct[2] -= 30.0
  "tablets": pct[2] -= 20.0
  "dharma": if f.war.is_empty(): each.call(20.0)
  "marches": if f.war.is_empty(): pct[1] -= 15.0
  "bishops": if f.faith and sim.faithful(c): out[2] += 3 * age
  "ibadat": each.call(6.0 * c.faith.keys().filter(func(i): return c.faith[i] > 0).size())
  "frost":
   var n = worked.filter(func(i): return sim.world.tiles[i].bio in ["Tundra", "Taiga", "Ice"]).size()
   out[0] += 2 * n
   out[1] += n
  "palapa":
   if abroad(sim, f, c.at):
    out[1] += 4 * age
    out[3] += 4 * age
  "forest":
   var n = sim.territory(c).filter(func(i): return i not in worked and i != c.at and sim.world.tiles[i].bio in ["Forest", "Jungle", "Taiga"]).size()
   out[0] += n
   out[1] += n
  "gardens": each.call(8.0 * c.built.filter(func(k): return k in sim.WONDERS).size())
  "league":
   var n = 4.0 * sim.posts.filter(func(q): return q.type == "Envoy" and not q.get("fallen", false) and sim.Clans.standing(sim, f, q) > 0).size()
   pct[2] += n
   pct[4] += n
  "agoge": if sim.towns(f.id).size() <= 4: each.call(40.0)
  "reading": pct[2] += int((sim.turn - f.get("calm", 0)) / 8.0) if f.war.is_empty() else 0
  "sling": if smaller(sim, f): each.call(15.0)
  "herds":
   var n = worked.filter(func(i): return i != c.at and sim.world.tiles[i].improvement == "" and sim.world.tiles[i].bio in ["Grassland", "Savannah", "Steppe", "Plains"]).size()
   out[0] += 2 * n
   out[1] += n
  "golden": if f.get("glow", -1) >= sim.turn: each.call(15.0)
  "cantons":
   var n = sim.troops(f.id).filter(func(u): return u.at == c.at and sim.UNITS[u.kind][2] > 0).size()
   out[0] += age * n
   out[1] += age * n
  "guests": each.call(8.0 * maxi(0, c.culture.keys().filter(func(i): return c.culture[i] > 0).size() - 1))
  "domesday": out[3] += c.land.size() - int(sim.Taxes.yields(sim, c) / 2.0)
 for k in f.get("policies", []):
  if not sim.POLICIES.has(k): continue
  var row = sim.POLICIES[k][2]
  for key in row:
   if "%" not in key: continue
   var what = KEYS.find(key.get_slice("%", 0))
   if what >= 0 and Gifts.holds(sim, c, key.get_slice("%", 1)): pct[what] += row[key]
 for i in 5: if pct[i] and out[i] > 0: out[i] = maxi(0, roundi(out[i] * maxf(0.1, 1.0 + pct[i] / 100.0)))
 if has(sim, f, "sankore"): out[2] += int(out[3] / 3.0)
 return out

static func smaller(sim, f):
 var mine = sim.towns(f.id).size()
 return sim.players.any(func(o): return o.id != f.id and sim.towns(o.id).size() > mine and sim.met(o, f))

## Industry that the other cities send to the one building a wonder.
static func lend(sim, c, v):
 if not has(sim, sim.p, "gangs") or c.job in sim.WONDERS or v[1] < 3: return
 for o in sim.towns(sim.p.id):
  if o.job in sim.WONDERS:
   var n = int(v[1] / 3.0)
   v[1] -= n
   o.prod += n
   return

## ---------------------------------------------------------------- prices
## The industry an order takes, as a share of the usual.
static func price(sim, f, k):
 match of(sim, f)[0]:
  "barays": if building(sim, k): return 1.3
  "levies": if fighter(sim, k): return pow(0.95, sim.towns(f.id).size())
  "measure":
   var seat = sim.capital(f.id)
   if building(sim, k) and seat and k in seat.built: return 0.5
 return 1.0
static func building(sim, k): return sim.BUILD.has(k) and k not in sim.WONDERS
static func fighter(sim, k): return sim.UNITS.has(k) and sim.UNITS[k][2] > 0
static func shooter(sim, k): return fighter(sim, k) and (Gifts.group(sim, k, "shot") or Gifts.group(sim, k, "gun"))
static func gold(sim, f, k, c):
 match of(sim, f)[0]:
  "volleys": if shooter(sim, k): return 0.5
  "treasury": if c and building(sim, k) and "Temple" in c.built: return 0.5
 return 1.0
## Whether an order asks for no materials at all.
static func spared(sim, f, k): return has(sim, f, "corvee") and k in sim.WONDERS or has(sim, f, "volleys") and shooter(sim, k)
static func spent(sim, f, n): if has(sim, f, "hajj"): sim.honor(f, int(n / 8.0))

## ---------------------------------------------------------------- war
static func battle(sim, u, target, is_city):
 if u.owner >= sim.players.size(): return [1.0, ""]
 var f = sim.players[u.owner]
 var foe = target.owner
 var n = 0
 match of(sim, f)[0]:
  "drill": n = 30 * int(foe >= 0 and sim.troops(foe).size() > sim.troops(f.id).size())
  "rubicon": n = 35 * int(foe in f.war and sim.turn - f.get("war_since", {}).get(foe, -99) < 10)
  "sling": n = 20 * int(smaller(sim, f))
  "dhahab": n = 4 * f.get("finery", 0)
 return [1.0 + n / 100.0, "%s +%d%%" % [of(sim, f)[1].to_lower(), n] if n else ""]

## What one victory brings.
static func won(sim, f, u):
 match of(sim, f)[0]:
  "saddle": u.hp = 100
  "captives": if sim.capital(f.id): sim.capital(f.id).pop += 1
  "tablets": Gifts.give(sim, f, null, ["third", 1])
  "golden": f.glow = sim.turn + 5

## A city has changed hands in war.
static func taken(sim, f, c):
 match of(sim, f)[0]:
  "cities": if sim.Siege.lacks(sim, c, "annex") == "":
   c.loyalty = 100.0
   c.erase("fell")
   c.erase("revolt")
   c.erase("uneasy")
  "bishops": if f.faith: c.faith = {f.id: c.pop}
  "artisans":
   var seat = sim.capital(f.id)
   if seat:
    seat.pop += 2
    seat.prod += 40 * (1 + f.age)
 for o in sim.players:
  if not has(sim, o, "refuge"): continue
  for t in sim.towns(o.id): if t != c: t.pop += 1
  if sim.towns(o.id): sim.log_event(o.id, "Refugees from %s find a home in your cities" % c.name)

## The company that never dies is the oldest one still in the field.
static func fallen(sim, u):
 if u.owner >= sim.players.size() or u.owner < 0 or sim.UNITS[u.kind][2] <= 0 or sim.UNITS[u.kind][7] in ["Air", "Missile", "Space"]: return
 var f = sim.players[u.owner]
 var seat = sim.capital(f.id)
 if seat == null: return
 var back = 0
 if has(sim, f, "embers") and not u.get("risen", false): back = 50
 elif has(sim, f, "friend") and not sim.troops(f.id).any(func(v): return v.uid < u.uid and sim.UNITS[v.kind][2] > 0): back = 30
 if not back or sim.UNITS[u.kind][7] == "Sea" and sim.shore(seat) < 0: return
 var again = sim.spawn(f.id, u.kind, sim.Siege.berth(sim, f.id, u.kind, sim.shore(seat) if sim.UNITS[u.kind][7] == "Sea" else seat.at))
 for k in ["xp", "rank", "traits", "name", "morale"]: if u.has(k): again[k] = u[k]
 if has(sim, f, "friend"): again.uid = u.uid
 again.hp = back
 again.mp = 0
 again.risen = true
 sim.log_event(f.id, "%s of yours fell and stands again in %s" % [sim.unit_name(again), seat.name], seat.at)

static func ship(sim, k): return sim.UNITS[k][7] == "Sea"
## A beaten ship strikes its flag instead of going down.
static func prize(sim, u, target): return u.owner < sim.players.size() and has(sim, sim.players[u.owner], "prizes") and ship(sim, u.kind) and ship(sim, target.kind)
static func again(sim, u):
 if u.owner >= sim.players.size() or not has(sim, sim.players[u.owner], "tumens") or not Gifts.group(sim, u.kind, "mounted") or u.get("blow", -1) == sim.turn: return false
 u.blow = sim.turn
 return true

## ---------------------------------------------------------------- cities and knowledge
static func founded(sim, f, c):
 match of(sim, f)[0]:
  "colonia": for k in ["Monument", "Granary", "City walls"]: if sim.has(sim.BUILD[k][0], f) and k not in c.built and not sim.obsolete(k): c.built.append(k)
  "voyage": if abroad(sim, f, c.at): c.pop = 4
## Settlements that never strain a ruler.
static func light(sim, f, c):
 match of(sim, f)[0]:
  "voyage": return abroad(sim, f, c.at)
  "reich": return "Temple" in c.built
 return false
static func built(sim, f, c, k):
 if not has(sim, f, "masons") or not building(sim, k): return
 f.masons = f.get("masons", 0) + 1
 if f.masons % 5: return
 var best = ""
 for x in sim.BUILD: if building(sim, x) and (best == "" or sim.BUILD[x][1] < sim.BUILD[best][1]) and sim.allowed(x, c) and x not in ["Upgrade walls", "National bank"]: best = x
 if not best: return
 c.built.append(best)
 sim.raise_work(c, best)
 sim.log_event(f.id, "The masons of %s add a %s at no cost" % [c.name, sim.title(best).to_lower()], c.at)
## How much further science goes toward this technology.
static func learns(sim, f, name): return 1.0 / 0.6 if has(sim, f, "hangul") and sim.players.any(func(o): return o.id != f.id and name in o.tech and sim.met(o, f)) else 1.0
static func aged(sim, f):
 if not has(sim, f, "impi"): return
 var best = ""
 for k in sim.UNITS: if fighter(sim, k) and Gifts.group(sim, k, "melee") and sim.UNITS[k][7] == "Land" and sim.has(sim.UNITS[k][0], f) and not sim.obsolete(k) and sim.Instead.common(sim, k) and (best == "" or sim.UNITS[k][2] > sim.UNITS[best][2]): best = k
 if best: for c in sim.towns(f.id): sim.spawn(f.id, best, sim.Siege.berth(sim, f.id, best, c.at))
## No treasury is left whole by a peace with Cnut.
static func peace(sim, a, b):
 for pair in [[a, b], [b, a]]:
  if not has(sim, pair[0], "danegeld"): continue
  var n = int(maxi(0, pair[1].stock.Gold) / 4.0)
  pair[1].stock.Gold -= n
  pair[0].stock.Gold += n
  if n: for f in pair: sim.log_event(f.id, "%s paid %d gold for peace" % [sim.label(pair[1].id), n])

## Once a turn for the people whose turn it is.
static func turn(sim, f):
 if f.war.any(func(w): return w < sim.players.size()): f.calm = sim.turn
 match of(sim, f)[0]:
  "count": if sim.turn % 20 == 0 and sim.towns(f.id): Gifts.give(sim, f, null, ["idea", 1])
  "wisdom":
   if sim.turn % 12: return
   for id in f.routes:
    if id >= sim.players.size() or id == f.id: continue
    if sim.players[id].tech.any(func(k): return k not in f.tech): Gifts.give(sim, f, null, ["third", 1])
  "wager":
   var n = f.seen.size() - f.get("charted", f.seen.size())
   f.charted = f.seen.size() - n % 3 if n > 0 else f.seen.size()
   if n >= 3:
    if sim.has("Currency", f): f.stock.Gold += int(n / 3.0)
    sim.honor(f, int(n / 3.0))
  "mission":
   if not f.faith or not sim.has("Currency", f): return
   f.stock.Gold += 2 * (1 + f.age) * sim.cities.filter(func(c): return c.owner != f.id and c.faith.get(f.id, 0) * 2 >= c.pop).size()
  "scourge":
   if sim.turn % 10 or not sim.has("Currency", f): return
   var mine = sim.might(f.id)
   for o in sim.players:
    if o.id == f.id or not sim.met(o, f) or sim.might(o.id) * 2 >= mine: continue
    var n = int(maxi(0, o.stock.Gold) / 10.0)
    o.stock.Gold -= n
    f.stock.Gold += n
    if n: for x in [o, f]: sim.log_event(x.id, "%s paid %s a tribute of %d gold" % [sim.label(o.id), sim.label(f.id), n])
  "wedding":
   for post in sim.posts:
    if post.type != "Envoy" or post.get("fallen", false) or post.get("overlord", -1) != f.id or sim.Clans.served(sim, post) < 40 or post.at < 0: continue
    var name = post.label
    var c = sim.Clans.hand_over(sim, f, post, 1.0)
    c.loyalty = 100.0
    sim.claim_land()
    sim.see_town(f, c)
    sim.log_event(f.id, "%s joins your realm for good" % name, c.at)
    return
  "passes": for u in sim.units: if u.owner in f.war and sim.world.tiles[u.at].owner == f.id: u.hp = maxi(1, u.hp - 8)
  "dhahab":
   var kinds = {}
   for c in sim.towns(f.id): for k in sim.luxuries(c): kinds[k] = true
   f.finery = kinds.size()
  "oxhide":
   if f.id < sim.humans and not f.get("autopilot", false): return
   for c in sim.towns(f.id):
    var spots = sim.border_choices(c)
    if spots and f.stock.Gold > 40 + 12 * f.age + sim.land_price(c, spots[0]) and sim.buy_land(c, spots[0]): return
