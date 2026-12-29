extends RefCounted
## Barbarians of the open country. Camps spring up where no people is looking, grow from huts to a
## stockade, and send out bands that rob travellers, burn farms, take tribute, break their word and lay
## siege to towns. A town they storm is razed. Bands and camps live in the list of beasts, so that
## everything that can hunt an animal can fight them.
const NAMES = ["Ashfoot", "Black Heron", "Red Hand", "Wolfskin", "Bone River", "Broken Spear", "Crow Hill", "Salt Wind", "Long Night", "Burnt Oak", "Grey Mare", "Thornwall", "Raven Ford", "Stone Jaw", "White Ash", "Hollow Moon"]
## The land each tribe comes from, and pitches its camps on when there is some to be had.
const HAUNTS = {"Ashfoot": {"Volcano": 5.0, "Mountains": 0.6}, "Black Heron": {"Wetland": 2.6, "Lake": 1.6}, "Red Hand": {"Savannah": 2.4}, "Wolfskin": {"Taiga": 2.4, "cool": 1.2}, "Bone River": {"river": 3.0}, "Broken Spear": {"Grassland": 2.2}, "Crow Hill": {"Hills": 2.6}, "Salt Wind": {"coast": 4.0},
 "Long Night": {"cool": 3.0, "Tundra": 1.6}, "Burnt Oak": {"Forest": 2.4}, "Grey Mare": {"Steppe": 2.4, "Grassland": 1.0, "game": 1.2}, "Thornwall": {"Jungle": 2.4, "Savannah": 1.0}, "Raven Ford": {"river": 2.4, "Forest": 1.2}, "Stone Jaw": {"Mountains": 2.2, "Hills": 1.2}, "White Ash": {"Forest": 1.8, "cool": 1.6}, "Hollow Moon": {"Desert": 1.6, "Hills": 1.6}}
## The clan whose look and hall its warlord shares, by its place in Clans.CLANS.
const KIN = {"Ashfoot": 5, "Black Heron": 7, "Red Hand": 10, "Wolfskin": 0, "Bone River": 9, "Broken Spear": 3, "Crow Hill": 1, "Salt Wind": 12, "Long Night": 8, "Burnt Oak": 0, "Grey Mare": 3, "Thornwall": 6, "Raven Ford": 9, "Stone Jaw": 4, "White Ash": 0, "Hollow Moon": 13}
const CROWD = [0.45, 0.8, 1.0, 1.25, 1.4, 1.35, 1.2, 1.1, 0.9, 0.5, 0.2, 0.0]
const CAMP = "Barbarian camp"

static func ours(b): return b.has("tribe")
static func era(sim):
 var top = 0
 for f in sim.players: top = maxi(top, f.age)
 return top

## The age barbarians fight in: the middle of the peoples around them, so they move on as everyone does.
static func times(sim):
 var living = sim.players.filter(func(f): return not f.has("dormant")).map(func(f): return f.age)
 living.sort()
 return living[living.size() / 2] if living else 0

## They field the same companies as any people, only never the ones that belong to a single civilization, faith or city state.
const ROLES = {"Raiders": ["Melee", "Ranged", "Anti-cavalry"], "Horse raiders": ["Light cavalry", "Heavy cavalry"], "War band": ["Heavy cavalry", "Melee", "Siege", "Ranged"]}
static var common = []
static func ranks(sim):
 if common.is_empty():
  var own = sim.CIVS.map(func(c): return c[4])
  for k in sim.UNITS:
   var u = sim.UNITS[k]
   if u[7] not in ["Land", "Armor", "Siege"] or u[2] <= 0 or k in own or sim.Faiths.UNITS.has(k) or sim.Clans.teacher(k) >= 0 or sim.Instead.camp_unit(k) or sim.Instead.for_hire(sim, k) or not sim.Warfare.ARMS.has(k): continue
   var at = sim.address(u[0])[0]
   if at >= 0: common.append([k, at, sim.Warfare.ARMS[k][0], u[2]])
 return common

## The best company of this arm the times allow, or "".
static func best(sim, arm):
 var age = times(sim)
 var top = ""
 var power = -1
 for r in ranks(sim):
  if r[2] == arm and r[1] <= age and r[3] > power:
   top = r[0]
   power = r[3]
 return top

static func roster(sim):
 var out = []
 for arm in ["Melee", "Ranged", "Light cavalry", "Siege"]:
  var k = best(sim, arm)
  if k and k not in out: out.append(k)
 return out if out else ["Stone warrior"]

## Give a band the company it fights as, and the strength that goes with it.
static func arm(sim, b, rng = null):
 var list = ROLES.get(b.kind, ROLES.Raiders).map(func(a): return best(sim, a)).filter(func(k): return k != "")
 if list.is_empty(): list = ["Stone warrior"]
 b.unit = list[rng.randi() % list.size() if rng else b.uid % list.size()]
 var strong = sim.UNITS[b.unit][2]
 # Raiders on foot and on horseback are the kind their camp is known for.
 if b.kind in ["Raiders", "Horse raiders"] and times(sim) < 9:
  var folk = sim.Instead.of_camp(b.get("camp", b.uid)) if b.kind == "Raiders" else "Steppe raiders"
  if sim.UNITS[folk][7] == "Land": b.unit = folk
 b.armed = times(sim)
 b.force = maxf(0.8, strong * 0.95 / sim.Wildlife.KINDS[b.kind][0]) + 0.08 * (b.get("rank", 1) - 1)

const CHIEFS = ["Orla", "Brannoc", "Skaldi", "Vharg", "Teshka", "Uldin", "Marrok", "Ysolde", "Korvin", "Hesk", "Aruda", "Dragan", "Runa", "Torvald", "Zeyk", "Imra"]
static func chief(b): return CHIEFS[b.uid % CHIEFS.size()]
static func title(b): return "%s of the %s" % [b.get("unit", b.kind), b.tribe] if b.has("tribe") and b.kind != CAMP else ("The %s camp" % b.tribe if b.has("tribe") else b.kind)

## Whether this band leaves a people alone, by its own bargain or that of its camp.
static func spares(sim, b, id):
 # Nobody rides back to a town that was emptied a season ago.
 if sim.turn - sim.players[id].get("emptied", -99) < 30: return true
 if b.get("paid", {}).get(id, -99) > sim.turn: return true
 # The harder the game, the better rivals keep the clans off their own land, and the more of them ride at you.
 if id >= sim.humans and hard(sim) > 0 and (b.uid + id) % (hard(sim) * 2) != 0: return true
 var camp = camp_of(sim, b)
 return camp != null and camp.get("paid", {}).get(id, -99) > sim.turn

## A bought truce is short, and one warlord in three means to break it. What they mean to do shows only when they do it.
const TRUCE = 10
const TREACHERY = 0.35
static func strike_bargain(sim, f, b):
 b.paid[f.id] = sim.turn + TRUCE
 if not b.has("scheme"): b.scheme = {}
 b.scheme.erase(f.id)
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, b.uid, f.id, "bargain"])
 if rng.randf() < TREACHERY: b.scheme[f.id] = sim.turn + rng.randi_range(3, TRUCE - 2)

static func betray(sim, b):
 for id in b.get("scheme", {}).keys():
  if sim.turn < b.scheme[id]: continue
  b.scheme.erase(id)
  if b.get("paid", {}).get(id, -99) <= sim.turn: continue
  b.paid.erase(id)
  b.aim = id
  b.aim_until = sim.turn + TRUCE
  sim.log_event(id, "The %s took your tribute and broke the truce" % b.tribe, b.at)

static func toll(f, b): return 6 + 4 * f.age + 4 * b.level
## The good a people can best spare for tribute: [good, how many], or [].
static func goods(f):
 var top = []
 for k in f.stock: if k != "Gold" and f.stock[k] >= 4 and (top.is_empty() or f.stock[k] > top[1]): top = [k, f.stock[k]]
 return [top[0], 4 + int(f.age / 2.0)] if top and top[1] >= 4 + int(f.age / 2.0) else []

static func due(f, kind): return "%d %s" % [kind[1], kind[0].to_lower()] if kind else "%d of any good" % (4 + int(f.age / 2.0))
static func hand_over(sim, f):
 var g = goods(f)
 sim.spend(f, g[0], g[1])
 return due(f, g)

## What can be asked of a warlord: [name, price, note, reason it is refused, icon].
static func choices(sim, f, b):
 var gold = f.stock.Gold
 var coin = sim.has("Currency", f)
 var truce = b.get("paid", {}).get(f.id, -99) - sim.turn
 var cost = toll(f, b)
 var kind = goods(f)
 var need = func(n): return "Needs Currency" if not coin else ("Needs %d gold" % n if gold < n else "")
 var calm = "Truce for %d turns" % truce if truce > 0 else ""
 var foe = sim.Clans.rival(sim, f, b)
 var near = sim.troops(f.id).filter(func(u): return sim.UNITS[u.kind][2] > 0 and sim.world.near(u.at, b.at) < 3.5).reduce(func(s, u): return s + sim.power(u) * u.hp / 100.0, 0.0)
 var guard = sim.Wildlife.might(b) * (0.8 + 0.5 * b.level) * 1.6
 return [
  # Before there is coin, tribute is paid in goods.
  ["Pay tribute", "%d gold" % cost if coin else due(f, kind), "%d turns of truce, if they keep their word" % TRUCE, calm if calm else (need.call(cost) if coin else ("" if kind else "You have no good to spare")), "Gold" if coin else "Gather"],
  ["Hire a band", "%d gold" % (cost * 2), "%s, who fight for no one else" % sim.Instead.of_camp(b.uid), need.call(cost * 2), "Military"],
  ["Point them elsewhere", "%d gold" % (cost + 8), "They fall on %s for 20 turns" % (sim.label(foe) if foe >= 0 else "a rival"), "No rival within reach" if foe < 0 else need.call(cost + 8), "Pillage"],
  ["Order them to leave", "Free", "They go if your army beside the camp is strong enough", "" if near >= guard else "Bring more troops within 3 tiles   ·   %d of %d" % [int(near), ceili(guard)], "Target"]]

static func act(sim, f, b, k):
 for c in choices(sim, f, b): if c[0] == k and c[3]: return c[3]
 var cost = toll(f, b)
 var given = "%d gold" % cost
 if not b.has("paid"): b.paid = {}
 match k:
  "Pay tribute":
   if sim.has("Currency", f):
    f.stock.Gold -= cost
    b.loot += cost
   else: given = hand_over(sim, f)
   strike_bargain(sim, f, b)
  "Hire a band":
   f.stock.Gold -= cost * 2
   b.loot += cost
   var at = sim.towns(f.id)[0].at if sim.towns(f.id) else f.home
   var u = sim.Clans.lend(sim, f, sim.Instead.of_camp(b.uid), at)
   u.mercenary = b.tribe
   u.xp = 3
   b.next = sim.turn + 8
  "Point them elsewhere":
   f.stock.Gold -= cost + 8
   b.loot += cost
   b.aim = sim.Clans.rival(sim, f, b)
   b.aim_until = sim.turn + 20
   b.paid[f.id] = maxi(b.paid.get(f.id, 0), sim.turn + TRUCE)
  "Order them to leave":
   for q in bands(sim, b): q.camp = -1
   sim.beasts.erase(b)
   f.camps = f.get("camps", 0) + 1
   sim.honor(f, 3 + 2 * b.level)
 sim.log_event(f.id, {"Pay tribute": "The %s take %s and promise %d turns of truce" % [b.tribe, given, TRUCE], "Hire a band": "Fighters of the %s march under your banner" % b.tribe, "Point them elsewhere": "The %s turn their spears on %s" % [b.tribe, sim.label(b.get("aim", 0)) if b.get("aim", -1) >= 0 else "others"], "Order them to leave": "The %s break camp and go   ·   +%d culture" % [b.tribe, 3 + 2 * b.level]}[k], b.at)
 return ""

static func camp_of(sim, b):
 for q in sim.beasts: if q.kind == CAMP and q.uid == b.get("camp", -1): return q
 return null

static func bands(sim, camp): return sim.beasts.filter(func(b): return b.get("camp", -1) == camp.uid)
static func hard(sim): return clampi(sim.options.difficulty, 0, 3)

static func play_round(sim):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, "hordes"])
 var age = era(sim)
 settle(sim, rng, age)
 for b in sim.beasts.duplicate():
  if not ours(b) or b not in sim.beasts: continue
  b.from = b.at
  if b.kind == CAMP:
   betray(sim, b)
   brood(sim, b, rng, age)
  else: ride(sim, b, rng, age)

## The most camps the world holds: two for every people alive, fewer as the last wild country is settled.
static func most(sim, age):
 var living = sim.players.filter(func(f): return not f.has("dormant") and (sim.towns(f.id) or sim.troops(f.id))).size()
 return roundi(2.0 * living * minf(1.0, CROWD[mini(age, CROWD.size() - 1)]) * [0.6, 1.0, 1.0, 1.0][hard(sim)])

## New camps, anywhere that no one can see and no one owns. A crowded world raises several in one turn.
static func settle(sim, rng, age):
 if sim.turn < 6: return
 for n in 1 + int(sim.players.size() / 6.0): pitch(sim, rng, age)

static func pitch(sim, rng, age):
 var w = sim.world
 var camps = sim.beasts.filter(func(b): return b.kind == CAMP)
 if camps.size() >= most(sim, age) or rng.randf() > 0.5: return
 var tribe = NAMES[rng.randi() % NAMES.size()]
 var best = -1
 var top = -INF
 var seen = 0
 for n in 80:
  var i = rng.randi() % w.tiles.size()
  var t = w.tiles[i]
  if t.owner >= 0 or t.kind not in ["Plains", "Hills"] or t.get("natural_id", 0) > 0 or t.bio == "Ice" or not sim.Wildlife.open(sim, i): continue
  if sim.players.any(func(f): return f.vision.has(i)) or camps.any(func(b): return w.near(b.at, i) < 3.5): continue
  if sim.cities.any(func(c): return w.near(c.at, i) < 2.5) or sim.posts.any(func(q): return q.at >= 0 and w.near(q.at, i) < 2.5): continue
  # Of the first few places that would do, the one most like the land this tribe comes from.
  var worth = w.suits(w.start_features(i), HAUNTS.get(tribe, {}))
  if worth > top:
   top = worth
   best = i
  seen += 1
  if seen >= 6: break
 if best < 0: return
 var b = sim.Wildlife.add(sim, CAMP, best)
 b.tribe = tribe
 b.level = 1
 b.max = 90 + 8 * age
 b.hp = b.max
 b.force = 1.0 + 0.32 * age
 b.born = sim.turn
 b.loot = 0
 b.next = sim.turn + 3

## A camp heals, digs in and raises bands.
static func brood(sim, b, rng, age):
 b.hp = mini(b.max, b.hp + 5)
 var now = 1.0 + 0.32 * times(sim) + 0.2 * (b.level - 1)
 if now > b.force:
  b.max += 8
  b.force = now
 var stood = sim.turn - b.born
 if b.level < 3 and stood > 14 * b.level - 4 * mini(2, int(b.loot / 20.0)):
  b.level += 1
  b.max += 45
  b.hp += 45
  for f in sim.players: if f.vision.has(b.at): sim.log_event(f.id, "The %s have built %s" % [b.tribe, "a stockade round their camp" if b.level == 2 else "a stronghold of earth and timber"], b.at)
 var out = bands(sim, b)
 if sim.turn < b.next or out.size() >= b.level + int(hard(sim) > 1): return
 var ways = sim.world.tiles[b.at].adj.filter(func(j): return sim.Wildlife.open(sim, j))
 if ways.is_empty(): return
 var kind = "Raiders"
 if age >= 3 and rng.randf() < 0.4: kind = "Horse raiders"
 elif age >= 5 and rng.randf() < 0.55: kind = "War band"
 var u = sim.Wildlife.add(sim, kind, ways[rng.randi() % ways.size()])
 u.camp = b.uid
 u.tribe = b.tribe
 u.rank = b.level
 arm(sim, u, rng)
 u.born = sim.turn
 u.loot = 0
 b.next = sim.turn + maxi(3, 9 - 2 * b.level - hard(sim)) + rng.randi() % 3

## Where a band is going: a town within reach, the weakest and nearest first, or home with what it has taken.
static func quarry(sim, b):
 var camp = camp_of(sim, b)
 var from = camp.at if camp else b.at
 if camp and b.loot >= 24: return camp.at
 var best = -1
 var top = 11.0
 for c in sim.cities:
  if c.owner >= sim.players.size(): continue
  var gap = sim.world.near(c.at, from) + 0.6 * sim.world.near(c.at, b.at)
  if gap > 19.0 or spares(sim, b, c.owner): continue
  var score = gap + 0.25 * c.pop + 2.5 * int("City walls" in c.built) + 1.5 * int(sim.Siege.garrison(sim, c) != null) - 9.0 * int(camp != null and camp.get("aim", -1) == c.owner and camp.get("aim_until", 0) > sim.turn)
  if score < top or best < 0 and score < 20.0:
   top = score
   best = c.at
 return best

static func ride(sim, b, rng, age):
 var w = sim.world
 var k = sim.Wildlife.KINDS[b.kind]
 b.hp = mini(k[1], b.hp + 3)
 if b.get("armed", -1) != times(sim): arm(sim, b)
 var goal = quarry(sim, b)
 for n in k[4]:
  # Whoever is in the way is robbed or fought first.
  var near = []
  for u in sim.units: if u.at in w.tiles[b.at].adj and sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and not spares(sim, b, u.owner): near.append(u)
  if near and rng.randf() < 0.75:
   near.sort_custom(func(x, y): return sim.power(x) * x.hp < sim.power(y) * y.hp)
   sim.Wildlife.maul(sim, b, near[0], rng)
   return
  for j in w.tiles[b.at].adj:
   var c = sim.city_at(j)
   if c and c.owner < sim.players.size() and not spares(sim, b, c.owner):
    storm(sim, b, c, rng, age)
    return
  if plunder(sim, b, age): return
  if goal < 0:
   if rng.randf() < 0.5:
    var roam = sim.Wildlife.options(sim, b).filter(func(j): return camp_of(sim, b) == null or w.near(j, camp_of(sim, b).at) < 4.0)
    if roam: b.at = roam[rng.randi() % roam.size()]
   return
  if w.near(b.at, goal) < 1.5 and camp_of(sim, b) and goal == camp_of(sim, b).at:
   camp_of(sim, b).loot += b.loot
   sim.beasts.erase(b)
   return
  var ways = sim.Wildlife.options(sim, b).filter(func(j): return j != b.get("last", -1))
  if ways.is_empty(): return
  ways.sort_custom(func(i, j): return w.near(i, goal) < w.near(j, goal))
  if w.near(ways[0], goal) > w.near(b.at, goal) + 0.9: return
  b.last = b.at
  b.at = ways[0]
  for c in sim.cities:
   if c.owner < sim.players.size() and w.near(c.at, b.at) < 3.6 and sim.players[c.owner].vision.has(b.at) and not b.get("cried", false):
    b.cried = true
    sim.log_event(c.owner, "%s of the %s are closing on %s" % [b.get("unit", k[8].capitalize()), b.tribe, c.name], b.at)

## Burn what stands on the ground they hold.
static func plunder(sim, b, age):
 var t = sim.world.tiles[b.at]
 if t.owner < 0 or t.owner >= sim.players.size() or not t.improvement or spares(sim, b, t.owner): return false
 var f = sim.players[t.owner]
 var what = t.improvement
 sim.Instead.wreck(sim, b.at)
 var gold = mini(f.stock.Gold, 3 + 2 * age)
 f.stock.Gold -= gold
 b.loot += 8 + gold
 b.hp += 10
 sim.work_cache.clear()
 sim.log_event(f.id, "The %s burned your %s%s" % [b.tribe, what.to_lower(), "   ·   %d gold stolen" % gold if gold else ""], b.at)
 return true

## At the gates. They may name a price first, and they do not always keep the bargain.
static func storm(sim, b, c, rng, age):
 var f = sim.players[c.owner]
 var price = 8 + 5 * age
 if not b.has("asked") and sim.has("Currency", f) and f.stock.Gold >= price and rng.randf() < 0.45:
  b.asked = true
  f.stock.Gold -= price
  b.loot += price
  var kept = rng.randf() < 0.4
  if not b.has("paid"): b.paid = {}
  b.paid[f.id] = sim.turn + (TRUCE if kept else 2)
  b.lied = not kept
  sim.log_event(f.id, "The %s took %d gold to spare %s" % [b.tribe, price, c.name], c.at)
  return
 if b.get("lied", false):
  b.lied = false
  sim.log_event(f.id, "The %s broke their word and fell on %s" % [b.tribe, c.name], c.at)
 var k = sim.Wildlife.KINDS[b.kind]
 sim.clashed(f.id, b.at, c.at, -1, b.get("unit", ""), "The %s attacked %s" % [b.tribe, c.name])
 var guard = sim.Siege.garrison(sim, c)
 var hit = k[0] * b.force * rng.randf_range(0.8, 1.3) * (0.4 + 0.6 * b.hp / k[1])
 b.hp -= int(sim.Siege.strength(sim, c) * rng.randf_range(0.35, 0.6)) + (int(sim.power(guard) * 0.8) if guard else 0)
 var share = sim.Siege.batter(sim, c, int(hit), b.get("unit", ""))
 sim.Siege.breach(sim, c, share[0])
 # The attack falls on the settlement. Troops in it turn part of the blow aside, but take none of it themselves.
 var through = int(share[1] * (0.45 if guard else 1.0))
 c.hp -= through
 if b.hp <= 0:
  sim.beasts.erase(b)
  f.victories += 1
  sim.log_event(f.id, "%s threw back the %s" % [c.name, b.tribe], c.at)
  c.hp = maxi(1, c.hp)
  return
 if c.hp > 0:
  c.hp = maxi(1, c.hp)
  sim.blight(c, 1)
  sim.log_event(f.id, "The %s are attacking %s   ·   %d damage" % [b.tribe, c.name, int(hit)], c.at)
  return
 var gold = int(f.stock.Gold * 0.5)
 f.stock.Gold -= gold
 b.loot += 20 + gold
 if sim.towns(f.id).size() <= 1:
  # A people's last town is sacked, not wiped from the earth.
  c.hp = 45
  f.emptied = sim.turn
  c.pop = maxi(1, int(c.pop / 2.0))
  c["people"] = float(c.pop)
  sim.blight(c, 3)
  sim.log_event(f.id, "The %s sacked %s   ·   half its people fled%s" % [b.tribe, c.name, ", %d gold taken" % gold if gold else ""], c.at)
  return
 for other in sim.players: if other.id == f.id or other.seen.has(c.at): sim.log_event(other.id, "The %s stormed %s and burned it to the ground" % [b.tribe, c.name], c.at)
 sim.Siege.raze(sim, c)

## The borders of a settlement have reached this camp. It breaks up without a fight, and its bands lose their home.
static func evict(sim, f, b):
 for q in bands(sim, b): q.camp = -1
 sim.beasts.erase(b)
 if f == null: return
 f.camps = f.get("camps", 0) + 1
 sim.honor(f, 2 + b.level)
 sim.log_event(f.id, "Your borders reached the camp of the %s   ·   it is dispersed, +%d culture" % [b.tribe, 2 + b.level], b.at)

## What it is worth to a people to break a band or a camp.
static func broken(sim, f, u, b):
 f.victories += 1
 if b.kind != CAMP:
  if b.loot and sim.has("Currency", f): f.stock.Gold += b.loot
  sim.honor(f, 2)
  sim.log_event(f.id, "%s scattered the %s%s" % [u.get("person", u.kind), b.tribe, "   ·   %d gold won back" % b.loot if b.loot and sim.has("Currency", f) else ""], b.at)
  return
 var spoil = b.loot + 10 * b.level + 4 * f.age
 if sim.has("Currency", f): f.stock.Gold += spoil
 else: sim.gain(f, "Food", 6 + 4 * b.level, sim.nearest(f, b.at))
 sim.honor(f, 4 + 3 * b.level)
 f.camps = f.get("camps", 0) + 1
 for q in bands(sim, b): q.camp = -1
 sim.log_event(f.id, "The %s camp is destroyed   ·   +%s, +%d culture" % [b.tribe, "%d gold" % spoil if sim.has("Currency", f) else "%d food" % (6 + 4 * b.level), 4 + 3 * b.level], b.at)
