extends RefCounted
## What a farm looks like in each country, and what shows through between the fields. The country alone decides the crop,
## so two farms on the same kind of ground always look alike; only a crop that grows wild on the tile takes its place.
const Planet = preload("res://src/planet.gd")
const Works = preload("res://src/works.gd")

const CROPS = ["Wheat", "Rice", "Corn", "Barley", "Potatoes", "Grapes", "Cotton", "Sugar", "Spices", "Coffee", "Dates", "Bananas", "Tea", "Cocoa", "Silk", "Incense"]
## Country: [what is sown there, how high it stands, what parts the fields].
const SOWN = {
"Grassland": [["Wheat", "Wheat", "Barley", "Wheat", "Greens"], 1.0, "Hedge"],
"Forest": [["Barley", "Greens", "Barley", "Potatoes"], 1.0, "Hedge"],
"Savannah": [["Corn", "Corn", "Greens", "Corn"], 1.0, "Fence"],
"Desert": [["Barley", "Greens", "Barley"], 0.9, "Ditch"],
"Taiga": [["Potatoes", "Barley", "Potatoes"], 0.8, "Fence"],
"Tundra": [["Potatoes", "Potatoes", "Greens"], 0.65, "Fence"],
"Jungle": [["Rice"], 1.0, ""],
"Wet": [["Greens", "Potatoes", "Greens"], 0.85, "Ditch"]}
static func row(t):
 if t.bio in Planet.WETLANDS: return SOWN["Jungle" if t.heat > 0.6 else "Wet"]
 return SOWN.get(t.bio, SOWN.Grassland)
## Paddies are flooded only where rice itself grows, in jungle and in warm marsh.
static func flooded(t, res): return res == "Rice" or res not in CROPS and row(t)[0][0] == "Rice"
static func crop(s, t, res, n):
 if res in CROPS and s.meshes.has(res): return res
 var bag = row(t)[0]
 return bag[n % bag.size()]
## How high the crop stands for the time of year.
static func grown(t, res, season):
 var tall = 1.0 if res in CROPS else row(t)[1]
 return tall * (0.35 if season == 3 and t.heat < 0.6 else (0.62 if season == 0 and t.heat < 0.6 else 1.0))
## A hedge, a fence or a ditch of water along the edge of a field.
static func part(s, t, v, i, turn, out):
 var k = row(t)[2]
 if k == "": return
 var tr = s.spot(v, i, turn, 1.0, 0.0, 1.0)
 if k == "Ditch":
  tr.basis = tr.basis.scaled_local(Vector3(0.8, 1.0, 0.17))
  k = "Paddy"
 s.put(out, k, tr, 1)

## Works that spread over the whole tile and so are laid out around whatever already stands there.
const SPREAD = ["Farm", "Plantation", "Pasture", "Solar farm", "Wind farm"]

## A dry, fairly level place with room `r` about it, looked for from `near` to `far` from the middle, or null.
static func plot(s, i, r, near, far):
 for ease in [1.0, 0.6]:
  for j in 48:
   var a = j * s.GOLDEN + s.rand(i, 5) * TAU
   var q = lerpf(near, far, sqrt(j / 48.0))
   var v = s.offset(i, sin(a) * q, cos(a) * q)
   var room = r * ease
   if s.depth(v, i) * 0.5 < room * 0.8 or s.taken_up(v, i) or not s.dry(v, i, room + 0.02): continue
   if s.level(v, i) > 0.014 and s.slope(v, i) < 0.4 / ease: return v
 return null

## The deposit that no works here are digging: the one people see, or the ore that they know lies below.
static func idle(sim, i, t, res):
 if t.water or t.get("natural_id", 0) > 0 or t.get("wonder", ""): return ""
 if res: return res if t.improvement and Works.RES.get(res, ["", 0, 0, 0, 0, 0, ""])[6] != t.improvement and not (res in CROPS and t.improvement in ["Farm", "Plantation"]) and t.improvement != "Camp" else ""
 if not t.get("vein", "") and not t.get("well", "") and t.res not in Works.ORES: return ""
 var low = Works.buried(sim, i)
 return low[0] if low else ""

## A few outcrops, or a few of the herd, so that the deposit is seen whatever was built over it.
static func strew(s, i, t, k, out):
 if k in Works.GEMS and not s.meshes.has(k): k = "Gems"
 if k == "Oil": k = "Seep"
 if k in s.CREATURE or k in ["Cattle", "Sheep", "Horses", "Furs", "Deer", "Bison", "Reindeer"]:
  var got = []
  s.deposit(i, t, k, got)
  out.append_array(got.slice(0, 3))
  return
 if not s.meshes.has(k): return
 for j in 4:
  var v = plot(s, i, 0.045, 0.12 if t.improvement in SPREAD or not t.improvement else 0.27, 0.4)
  if v == null: return
  s.put(out, k, s.spot(v, i, s.rand(i, j + 3) * TAU, (1.1 if k == "Seep" else s.even(k) * (1.35 if j == 0 else 0.95)), -0.003 if k == "Seep" else 0.0, 0.8))
  s.hold(v, i, 0.06)
