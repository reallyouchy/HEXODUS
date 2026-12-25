extends RefCounted
## Barbarians of the open country. Camps spring up where no people is looking, grow from huts to a
## stockade, and send out bands that rob travellers, burn farms, take tribute, break their word and lay
## siege to towns. A town they storm is razed. Bands and camps live in the list of beasts, so that
## everything that can hunt an animal can fight them.
const NAMES = ["Ashfoot", "Black Heron", "Red Hand", "Wolfskin", "Bone River", "Broken Spear", "Crow Hill", "Salt Wind", "Long Night", "Burnt Oak", "Grey Mare", "Thornwall", "Raven Ford", "Stone Jaw", "White Ash", "Hollow Moon"]
const CROWD = [0.45, 0.8, 1.0, 1.25, 1.4, 1.35, 1.2, 1.1, 0.9, 0.5, 0.2, 0.0]
const CAMP = "Barbarian camp"

static func ours(b): return b.has("tribe")
static func era(sim):
 var top = 0
 for f in sim.players: top = maxi(top, f.age)
 return top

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
  if b.kind == CAMP: brood(sim, b, rng, age)
  else: ride(sim, b, rng, age)

## A new camp, somewhere no one can see and no one owns, but close enough to somebody to matter.
static func settle(sim, rng, age):
 if sim.turn < 6: return
 var w = sim.world
 var camps = sim.beasts.filter(func(b): return b.kind == CAMP)
 var land = w.tiles.filter(func(t): return not t.water).size()
 var want = clampi(int(land / 95.0 * CROWD[mini(age, CROWD.size() - 1)] * [0.6, 1.0, 1.3, 1.6][hard(sim)]), 0, 26)
 if camps.size() >= want or rng.randf() > 0.5: return
 var best = -1
 var top = -INF
 for n in 60:
  var i = rng.randi() % w.tiles.size()
  var t = w.tiles[i]
  if t.owner >= 0 or t.kind not in ["Plains", "Hills"] or t.get("natural_id", 0) > 0 or t.bio == "Ice" or not sim.Wildlife.open(sim, i): continue
  if sim.players.any(func(f): return f.vision.has(i)) or camps.any(func(b): return w.near(b.at, i) < 4.5): continue
  var gap = 99.0
  for c in sim.cities: gap = minf(gap, w.near(c.at, i))
  if gap < 4.0: continue
  var score = -absf(gap - 6.5) + rng.randf() * 3.0
  if score > top:
   top = score
   best = i
 if best < 0: return
 var b = sim.Wildlife.add(sim, CAMP, best)
 b.tribe = NAMES[rng.randi() % NAMES.size()]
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
 var stood = sim.turn - b.born
 if b.level < 3 and stood > 14 * b.level - 4 * mini(2, int(b.loot / 20.0)):
  b.level += 1
  b.max += 45
  b.hp += 45
  b.force += 0.2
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
 u.force = b.force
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
  if gap > 19.0 or b.get("paid", {}).get(c.owner, -99) > sim.turn: continue
  var score = gap + 0.25 * c.pop + 2.5 * int("City walls" in c.built) + 1.5 * int(sim.Siege.garrison(sim, c) != null)
  if score < top or best < 0 and score < 20.0:
   top = score
   best = c.at
 return best

static func ride(sim, b, rng, age):
 var w = sim.world
 var k = sim.Wildlife.KINDS[b.kind]
 b.hp = mini(k[1], b.hp + 3)
 var goal = quarry(sim, b)
 for n in k[4]:
  # Whoever is in the way is robbed or fought first.
  var near = []
  for u in sim.units: if u.at in w.tiles[b.at].adj and sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege"]: near.append(u)
  if near and rng.randf() < 0.75:
   near.sort_custom(func(x, y): return sim.power(x) * x.hp < sim.power(y) * y.hp)
   sim.Wildlife.maul(sim, b, near[0], rng)
   return
  for j in w.tiles[b.at].adj:
   var c = sim.city_at(j)
   if c and c.owner < sim.players.size() and b.get("paid", {}).get(c.owner, -99) <= sim.turn:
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
    sim.log_event(c.owner, "%s of the %s are closing on %s" % [k[8].capitalize(), b.tribe, c.name], b.at)

## Burn what stands on the ground they hold.
static func plunder(sim, b, age):
 var t = sim.world.tiles[b.at]
 if t.owner < 0 or t.owner >= sim.players.size() or not t.improvement or b.get("paid", {}).get(t.owner, -99) > sim.turn: return false
 var f = sim.players[t.owner]
 var what = t.improvement
 t.improvement = ""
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
  b.paid[f.id] = sim.turn + (14 if kept else 2)
  b.lied = not kept
  sim.log_event(f.id, "The %s took %d gold to spare %s" % [b.tribe, price, c.name], c.at)
  return
 if b.get("lied", false):
  b.lied = false
  sim.log_event(f.id, "The %s broke their word and fell on %s" % [b.tribe, c.name], c.at)
 var k = sim.Wildlife.KINDS[b.kind]
 var guard = sim.Siege.garrison(sim, c)
 var hit = k[0] * b.force * rng.randf_range(0.8, 1.3) * (0.4 + 0.6 * b.hp / k[1])
 b.hp -= int(sim.Siege.strength(sim, c) * rng.randf_range(0.35, 0.6)) + (int(sim.power(guard) * 0.8) if guard else 0)
 if guard: guard.hp = maxi(1, guard.hp - int(hit * 0.5))
 var wall = sim.armor_of(c)
 c.armor = maxi(0, wall - int(hit))
 var through = int(maxf(0.0, hit - wall) * (0.45 if guard else 1.0))
 c.hp -= through
 if b.hp <= 0:
  sim.beasts.erase(b)
  f.victories += 1
  sim.log_event(f.id, "%s threw back the %s" % [c.name, b.tribe], c.at)
  c.hp = maxi(1, c.hp)
  return
 if c.hp > 0 or guard:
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
  c.pop = maxi(1, int(c.pop / 2.0))
  c["people"] = float(c.pop)
  sim.blight(c, 3)
  sim.log_event(f.id, "The %s sacked %s   ·   half its people fled%s" % [b.tribe, c.name, ", %d gold taken" % gold if gold else ""], c.at)
  return
 for other in sim.players: if other.id == f.id or other.seen.has(c.at): sim.log_event(other.id, "The %s stormed %s and burned it to the ground" % [b.tribe, c.name], c.at)
 sim.Siege.raze(sim, c)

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
