extends RefCounted
const Almanac = preload("res://src/almanac.gd")

## Weather fronts that move across the planet with its wind belts.
## Trade winds push tropical weather west, westerlies carry mid-latitude storms east, and
## polar easterlies drag cold fronts west again. Cyclones form over warm oceans in summer,
## track west and curve poleward, and die over land or cold water. Each front covers a disc
## of cells: storms and snow slow armies, cyclones batter ships and coasts, rain refills rivers.
const KINDS = {"Rain": 0, "Storm": 1, "Snow": 2, "Cyclone": 3}
const MAX = 16
var fronts = []

func lat_of(v):
 return asin(clamp(v.y, -1.0, 1.0))

## Wind direction (tangent vector, unit) at point v from the planet's circulation belts.
func wind(v):
 var lat = lat_of(v)
 var east = Vector3.UP.cross(v)
 if east.length_squared() < 0.0001: return Vector3.RIGHT
 east = east.normalized()
 var north = v.cross(east).normalized()
 var a = abs(lat)
 var u = -1.0 if a < 0.52 else (1.0 if a < 1.05 else -0.6)
 var meridional = (0.25 if a < 0.52 else -0.15) * sign(lat)
 return (east * u + north * meridional).normalized()

func spawn(w, rng, turn):
 var n = w.tiles.size()
 for attempt in 6:
  if fronts.size() >= MAX: return
  var i = rng.randi() % n
  var t = w.tiles[i]
  var lat = abs(lat_of(t.p))
  var kind = ""
  var temp = Almanac.heat(turn, t)
  var wet = Almanac.rain(turn, t)
  if t.water and temp > 0.72 and lat < 0.5 and Almanac.season(turn, t.p.y) == 1 and rng.randf() < 0.35: kind = "Cyclone"
  elif temp < 0.28 and rng.randf() < 0.28 + 0.42 * wet: kind = "Snow"
  elif lat > 0.5 and lat < 1.1 and rng.randf() < 0.55: kind = "Storm"
  elif wet > 0.45 and rng.randf() < 0.5: kind = "Rain"
  if kind == "": continue
  var r = {"Cyclone": 0.13, "Storm": 0.17, "Snow": 0.2, "Rain": 0.15}[kind]
  fronts.append({"cell": i, "p": t.p.normalized(), "kind": kind, "r": r * rng.randf_range(0.8, 1.25), "life": rng.randi_range(4, 9), "age": 0})

## Advance one round: move with the wind, decay, spawn new systems.
func step(w, rng, turn):
 var keep = []
 for f in fronts:
  var v = f.p
  var dir = wind(v)
  var speed = {"Cyclone": 0.07, "Storm": 0.11, "Snow": 0.08, "Rain": 0.06}[f.kind]
  if f.kind == "Cyclone":
   var north = v.cross(Vector3.UP.cross(v).normalized()).normalized()
   dir = (dir + north * (0.6 * sign(lat_of(v)) + 0.001)).normalized()
  f.p = (v + dir * speed).normalized()
  f.dir = dir
  f.age += 1
  var cell = w.locate(f.p, f.get("cell", 0))
  f.cell = cell
  if f.kind == "Cyclone" and (not w.tiles[cell].water or Almanac.heat(turn, w.tiles[cell]) < 0.55): f.life -= 2
  if f.kind in ["Snow", "Rain"]:
   f.kind = "Snow" if Almanac.heat(turn, w.tiles[cell]) < 0.27 else "Rain"
  if f.age < f.life: keep.append(f)
 fronts = keep
 spawn(w, rng, turn)

func covering(w, i):
 var v = w.tiles[i].p.normalized()
 var best = null
 var bd = 9.0
 for f in fronts:
  var d = v.angle_to(f.p)
  if d < f.r and d / f.r < bd:
   bd = d / f.r
   best = f
 return best

## Effects at the start of a people's turn for their units.
func apply_units(sim, f):
 for u in sim.troops(f.id):
  var front = covering(sim.world, u.at)
  if front == null: continue
  match front.kind:
   "Storm", "Snow": u.mp = max(1, u.mp - 1) if u.mp > 0 else 0
   "Cyclone":
    if sim.world.tiles[u.at].water: u.hp = max(5, u.hp - 15)
    u.mp = max(1, u.mp - 1) if u.mp > 0 else 0

## Shader data: up to MAX fronts as (direction, radius) and kind codes.
func packed():
 var a = PackedVector4Array()
 var k = PackedFloat32Array()
 for j in MAX:
  if j < fronts.size():
   var f = fronts[j]
   a.append(Vector4(f.p.x, f.p.y, f.p.z, f.r))
   k.append(KINDS[f.kind])
  else:
   a.append(Vector4(0, 1, 0, 0))
   k.append(-1.0)
 return [a, k]

func packed_empty():
 var a = PackedVector4Array()
 var k = PackedFloat32Array()
 for j in MAX:
  a.append(Vector4(0, 1, 0, 0))
  k.append(-1.0)
 return [a, k]
