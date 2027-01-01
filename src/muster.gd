extends RefCounted
## What a computer people should raise next. Every company on offer is weighed on its strength, on what it does to
## the troops actually faced, on what the army lacks, and on its price, so that no single order wins every time.
## The answer follows from the state of the game alone: no chance, and the same on every machine.
const Warfare = preload("res://src/warfare.gd")

const HAND = ["Melee", "Anti-cavalry", "Heavy cavalry", "Light cavalry"]
const NAVY = ["Light naval", "Heavy naval", "Submarine", "Carrier"]

static func domain(sim, k): return sim.UNITS[k][7]
static func fighter(sim, k): return k not in sim.CIVIL and Warfare.arm(k) != "Scouts" and not Warfare.mends(k) and sim.UNITS[k][2] > 0

## What this people has to fight: the troops of its enemies, or at peace those of everyone it can see, as shares of the whole.
static func rivals(sim, f):
 var seen = {"n": 0, "mounted": 0.0, "armored": 0.0, "shot": 0.0, "foot": 0.0, "ships": 0.0, "subs": 0.0, "hulks": 0.0, "air": 0.0, "space": 0.0, "towns": 0}
 for u in sim.units:
  if u.owner == f.id or not fighter(sim, u.kind) or not (u.owner in f.war if f.war else f.vision.has(u.at)): continue
  var arm = Warfare.arm(u.kind)
  seen.n += 1
  if arm in Warfare.MOUNTED: seen.mounted += 1
  if Warfare.ARMS.get(u.kind, ["", 0])[1] >= 20: seen.armored += 1
  if arm in ["Ranged", "Siege"]: seen.shot += 1
  if arm in ["Melee", "Anti-cavalry"]: seen.foot += 1
  if arm == "Submarine": seen.subs += 1
  if arm in ["Heavy naval", "Carrier"]: seen.hulks += 1
  match domain(sim, u.kind):
   "Sea": seen.ships += 1
   "Air": seen.air += 1
   "Space": seen.space += 1
 if u_any(seen): for k in seen: if k not in ["n", "towns"]: seen[k] /= seen.n
 if f.war: seen.towns = sim.cities.filter(func(c): return c.owner in f.war).size()
 return seen
static func u_any(seen): return seen.n > 0

## How much better or worse a company does against that crowd than its bare strength says.
static func answer(sim, k, foe):
 var arm = Warfare.arm(k)
 var gift = sim.Gifts.Data.UNITS.get(k, "")
 var v = 1.0
 if arm == "Anti-cavalry": v += 0.6 * foe.mounted - 0.1
 if arm in Warfare.MOUNTED: v += 0.3 * foe.shot
 if arm == "Ranged": v += 0.15 * foe.foot
 # Destroyers for submarines, submarines for the big ships, and a carrier once there is a fleet to go with it.
 if arm == "Light naval": v += 0.5 * foe.subs
 if arm == "Submarine": v += 0.4 * foe.hulks
 if k in sim.Strike.FLAK: v += 1.2 * foe.air - 0.25
 # Each company's own trick counts as far as the enemy gives it a chance.
 for r in [["att:/mounted", "mounted"], ["att:/armored", "armored"], ["att:/ships", "ships"], ["att:/air", "air"], ["def:/far", "shot"], ["def:/mounted", "mounted"]]:
  if r[0] in gift: v += foe[r[1]] * 0.3
 if foe.towns and ("att:/city" in gift or "att:/walls" in gift or "att:/fort" in gift): v += 0.12
 return v

## The worth of raising one more of this kind for an army that already looks like this.
static func worth(sim, f, k, army, foe, top):
 var d = sim.UNITS[k]
 var strong = float(d[2]) + sim.Faiths.growth(f, k)
 # Old companies stay useful for a while, then not at all.
 if strong < top * 0.55: return 0.0
 var same = army.filter(func(u): return u.kind == k).size()
 var arm = Warfare.arm(k)
 var kin = army.filter(func(u): return Warfare.arm(u.kind) == arm).size()
 var v = pow(strong, 1.25) * answer(sim, k, foe) / (1.0 + 0.3 * same + 0.12 * kin)
 v *= pow(30.0 / maxf(8.0, sim.item_cost(k)), 0.3)
 if d[7] == "Siege":
  var guns = army.filter(func(u): return sim.UNITS[u.kind][7] == "Siege").size()
  v *= 0.45 if guns * 3 >= army.size() else (1.15 if f.war else 0.9)
 # Cities fall only to troops who fight hand to hand, and a gun line needs someone in front of it.
 elif d[7] == "Land" and sim.storms(k) and army.filter(func(u): return sim.storms(u.kind)).size() * 2 <= army.size(): v *= 1.35
 if d[4] >= 4: v *= 1.05
 if arm == "Carrier": v *= 1.3 if kin == 0 and army.size() >= 2 else 0.4
 return v

## The best order for this city, or "" when nothing fits. realm lists the domains to choose among.
static func pick(sim, f, c, army, realm, spare = 0):
 var open = []
 for k in sim.UNITS:
  if fighter(sim, k) and domain(sim, k) in realm and sim.allowed(k, c) and sim.ai_able(c, k):
   if spare and sim.held(f, "Components") < sim.bill(k).get("Components", 0) + spare: continue
   open.append(k)
 if open.is_empty(): return ""
 var top = 0.0
 for k in open: top = maxf(top, sim.UNITS[k][2])
 var foe = rivals(sim, f)
 var best = ""
 var high = 0.0
 for k in open:
  var v = worth(sim, f, k, army, foe, top)
  if v > high:
   high = v
   best = k
 return best

## A coastal people keeps a few ships, more of them when an enemy has a fleet.
static func fleet(sim, f, c):
 if sim.shore(c) < 0: return ""
 var ports = sim.towns(f.id).filter(func(o): return sim.shore(o) >= 0).size()
 var ships = sim.troops(f.id).filter(func(u): return domain(sim, u.kind) == "Sea")
 var foes = sim.units.filter(func(u): return u.owner in f.war and domain(sim, u.kind) == "Sea").size()
 if ships.size() >= mini(4, ceili(ports / 3.0) + mini(2, foes)): return ""
 return pick(sim, f, c, ships, ["Sea"])
