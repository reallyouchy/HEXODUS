extends RefCounted
## The outline a town draws against the sky. Each town has one or more heights of its own, worked out from the place: one
## great peak on the square, two rival quarters, a ridge along the main road or the river, a needle over low roofs, or three
## lesser hills. Buildings rise toward them, and each town raises towers from its own short list of kinds.

var s
var c
var net
var stage = 0
var age = 0
var built = 0.5
## [place, height, reach along, reach across, direction]
var peaks = []
var kinds = []
var works = 0.0

func _init(scape, town, streets, built_, stage_, age_):
 s = scape
 c = town
 net = streets
 built = built_
 stage = stage_
 age = age_
 var way = Vector2.from_angle(r(1) * TAU)
 for e in net.streets: if e[1] < 2 and e[0].size() > 6 and e[0][0] != e[0][-1]:
  way = (e[0][-1] - e[0][0]).normalized()
  break
 var m = net.middle
 var B = built
 match int(r(2) * 5.0):
  0: peaks = [[m + way * 0.1, 1.0, 0.5, 0.5, way]]
  1: peaks = [[m + way * B * 0.42, 1.0, 0.3, 0.3, way], [m - way * B * 0.42, 0.86, 0.28, 0.28, way]]
  2: peaks = [[m + way * B * 0.15, 0.95, 0.85, 0.24, way]]
  3: peaks = [[m + way.orthogonal() * B * 0.2, 1.25, 0.26, 0.26, way], [m, 0.62, 0.6, 0.6, way]]
  _: peaks = [[m + way * B * 0.12, 1.0, 0.27, 0.27, way], [m + way.rotated(2.2) * B * 0.55, 0.76, 0.2, 0.2, way], [m + way.rotated(-2.0) * B * 0.55, 0.7, 0.2, 0.2, way]]
 works = way.angle() + PI * (0.6 + 0.8 * r(3))

func r(k) -> float: return s.rand(c.at * 3 + 5, 70 + k)

## How high the town stands here, from 0 at its edge to about 1 on its peak.
func height(p: Vector2) -> float:
 var best = 0.0
 for q in peaks:
  var d = p - q[0]
  var a = d.dot(q[4]) / (q[2] * built)
  var b = d.dot(q[4].orthogonal()) / (q[3] * built)
  best = maxf(best, q[1] * exp(-0.7 * (a * a + b * b)))
 return best

## Before steel a town is only as tall as its stairs, but its hills still show.
func lift(p: Vector2) -> float: return 0.92 + 0.3 * height(p) * clampf(stage / 4.0, 0.3, 1.0)

## Which way of building high each people has, whatever they believe.
const FAMILY = {"gothic": ["Norse", "Iceni", "Franks", "France", "England", "Castile", "Portugal", "United States", "Austria", "Poland", "Sweden", "Denmark", "Holy Roman Empire", "Hungary", "Normans"],
 "onion": ["Russia", "Byzantium", "Georgia", "Aksum"], "minaret": ["Ayyubids", "Ottomans", "Abbasids", "Mughals", "Timurids", "Morocco", "Persia"], "mud": ["Mali", "Songhai"], "pagoda": ["Tang", "Qin", "Korea", "Japan"],
 "shikhara": ["Maurya", "Khmer", "Majapahit", "Gupta", "Chola", "Siam"], "pyramid": ["Aztec", "Maya", "Inca"], "classical": ["Macedon", "Athens", "Sparta", "Rome", "Roman Republic", "Israel"], "obelisk": ["Egypt", "Ramesside Egypt", "Kush"],
 "watch": ["Scythia", "Mongolia", "Huns", "Hawaii", "Māori", "Haudenosaunee", "Comanche"]}
## These were raised from the first cities on; the rest belong to the Middle Ages and after.
const EARLY = ["pyramid", "classical", "obelisk", "watch"]
static func family(civ, style) -> String:
 for k in FAMILY: if civ in FAMILY[k]: return k
 return {"dry": "minaret", "wet": "shikhara", "cold": "onion"}.get(style, "gothic")

## The great towers of a town: more as it grows, and only the oldest once steel stands over them.
static func crowns(scape, town, stage, age, civ) -> Array:
 if stage < 2 or age < 3 or age > 13: return []
 var k = family(civ, scape.climate(scape.g.w.tiles[town.at]))
 if age < 6 and k not in EARLY: k = "watch"
 var n = 1 + int(stage > 2) + int(stage > 3) + int(stage > 4 and scape.rand(town.at, 81) > 0.4)
 var out = []
 for j in (mini(n, 2) if age > 10 else n): out.append("Crown_" + (k if j != 1 or age > 10 else "watch"))
 if age == 10 and stage > 2: out += ["Tower_10_1", "Tower_10_2"]
 return out

## The towers this town builds, from all that its age knows: two or three kinds, one of them the favourite.
const CHOICE = {11: ["Home_11_0", "Home_11_3", "Tower_11_0", "Tower_11_1", "Tower_11_2", "Tower_11_3", "Tower_11_4"], 12: ["Home_12_0", "Home_12_3", "Tower_12_0", "Tower_12_1", "Tower_12_2"],
 13: ["Home_13_0", "Home_13_3", "Tower_13_0", "Tower_13_1", "Tower_13_2"], 14: ["Home_14_0", "Home_14_3", "Tower_14_0", "Tower_14_1", "Tower_14_2"]}
func towers() -> Array:
 if kinds: return kinds
 var all = CHOICE[age].duplicate()
 for n in 4: kinds.append(all.pop_at(int(r(10 + n) * all.size())))
 return kinds

## What stands on a lot since the age of iron and steam: [model, size, how tall].
func block(p: Vector2, mid: float, luck: float, pick: int) -> Array:
 var h = height(p)
 if age == 10:
  # The mills keep to a quarter of their own, with rows of brick between them.
  if stage > 0 and mid < 0.66 and absf(angle_difference((p - net.middle).angle(), works)) < 0.7 and pick % 3 == 0: return ["Tower_10_0" if stage > 2 and pick % 2 else "Home_10_4", 1.34, 1.0]
  if h > 0.5: return ["Home_10_0" if pick % 2 else "Home_10_3", 1.3, 0.72 + 0.4 * h]
  return ["Home_10_1" if mid > 0.2 or pick % 3 else "Home_10_2", 1.3, 0.94 + 0.2 * luck]
 var no = "Home_%d_" % age
 var tower = h * (0.8 + 0.4 * luck)
 if tower > 0.4 and stage > 1:
  var mix = towers()
  return [mix[[0, 0, 0, 1, 1, 2, 2, 3][pick % 8]], 1.14, (0.4 + 0.95 * h) * (0.8 + 0.36 * luck)]
 var middle_ = mid > 0.16 or h > 0.3
 match age:
  # Between the towers and the gardens stand flats, offices and streets of brick older than all of them.
  11: return [["Home_11_1", "Block_11_0", "Block_11_1", "Home_10_0", "Block_11_0", "Block_11_1", "Home_10_1"][pick % 7], 1.24, 0.75 + 0.55 * h + 0.25 * luck] if middle_ else [["Block_11_2", "Block_11_3", "Block_11_4", "Home_11_2"][pick % 4], 1.36, 1.0]
  12: return [["Block_12_0", no + "1", "Block_12_0", "Home_11_1", no + "1"][pick % 5], 1.22, 0.8 + 0.6 * h + 0.2 * luck] if middle_ else [no + "2", 1.3, 1.0]
  13: return [[no + "1", no + "1", "Block_12_0", no + "1", "Home_12_1"][pick % 5], 1.22, 0.85 + 0.6 * h + 0.2 * luck] if middle_ else [no + "2", 1.3, 1.0]
 return [no + ("1" if pick % 4 else "2"), 1.24, 0.9 + 0.6 * h + 0.2 * luck] if middle_ else [no + "2", 1.3, 1.0]
