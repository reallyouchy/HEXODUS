extends RefCounted
## What the peoples of other stars send into the field, and the animals they live among. Every body plan has a company for
## each work that people have at home, and every company looks different in each of the fifteen ages: stone and hide, bronze
## and iron, plate and banners, engines, and at last light. Each people is of a strain of its own besides, which grows
## stronger with the ages. Every living world has a counterpart, bred from its own lines, for the beasts and herds of home.
const Aliens = preload("res://src/aliens.gd")
const Kindred = preload("res://src/kindred.gd")
const Stone = preload("res://src/stoneage.gd")
const Xeno = preload("res://src/xeno.gd")
const U = 0.06
const CLOTH = 18.0
const PLATE = 6.0
const LIGHT = 9.0

## Each work, and what it is called in each of the five eras.
const ROLES = {
"Worker": ["Gatherers", "Tillers", "Masons", "Engineers", "Makers"],
"Settler": ["Wanderers", "Founders", "Colonists", "Colonists", "Seeders"],
"Scout": ["Trackers", "Runners", "Pathfinders", "Rangers", "Seekers"],
"Trader": ["Barterers", "Caravan", "Merchants", "Hauliers", "Free traders"],
"Infantry": ["Clubs", "Spears", "Halberds", "Rifles", "Lancers of light"],
"Marksmen": ["Slingers", "Bows", "Bolt throwers", "Sharpshooters", "Beam marksmen"],
"Riders": ["Tamers", "Riders", "Heavy riders", "Walkers", "Striders of steel"],
"Siege": ["Rollers", "Rams", "Stone throwers", "Field guns", "Sun breakers"],
"Flyers": ["Kite singers", "Beast flyers", "Glider crews", "Air wing", "Skimmers"],
"Fleet": ["Rafts", "Galleys", "Tall ships", "Ironclads", "Tide runners"]}
## The metal of each age, from flint to star metal.
const METALS = ["8a8478", "8f7a5c", "a48a68", "b8763c", "b08d4a", "7c7f86", "8c929c", "a4aab4", "b4b8c0", "5c6068", "4e565e", "68747c", "8894a4", "a8bcd0", "d0e0f0"]
## How a strain shows: [what it is called, the piece it grows, where it sits, how large].
const STRAINS = [["crested", "Back 1", "crown", 0.34], ["horned", "Tail 0", "brow", 0.3], ["spined", "Back 2", "back", 0.42], ["plated", "Back 3", "back", 0.46], ["tailed", "Tail 2", "rump", 0.5],
 ["fan-backed", "Back 5", "back", 0.4], ["humped", "Back 6", "back", 0.44], ["whip-tailed", "Tail 4", "rump", 0.5], ["thorn-backed", "Back 8", "back", 0.42], ["frilled", "Back 4", "crown", 0.36], ["many-tailed", "Tail 5", "rump", 0.46], ["mantled", "Back 7", "back", 0.42]]

static func era(age): return clampi(int(age / 3), 0, 4)
static func strain(sp): return STRAINS[absi(hash([int(sp.seed), sp.base, "strain"])) % STRAINS.size()]

## What stands on another world where one of our own units would stand.
static func role(sim, kind):
 if kind in ["Settler", "Founder", "Hunter-gatherer", "Pioneer", "Colonist"]: return "Settler"
 if kind in ["Worker", "Builder", "Engineer"]: return "Worker"
 if kind in ["Merchant", "Caravan"]: return "Trader"
 if kind in ["Scout", "Explorer", "Recon drones", "Spy"]: return "Scout"
 var u = sim.UNITS.get(kind)
 if u == null: return "Infantry"
 if u[7] == "Sea": return "Fleet"
 if u[7] == "Air" or kind in ["Air wing", "Bomber", "Jet fighter", "Drone swarm", "Helicopter"]: return "Flyers"
 var T = preload("res://src/troops.gd")
 if T.RIDERS.has(kind): return "Riders"
 if T.ENGINES.has(kind): return "Siege" if u[3] > 1 else "Riders"
 return "Marksmen" if u[3] > 1 else "Infantry"

static func title(sp, r, age): return "%s %s" % [sp.base, ROLES[r][era(age)].to_lower()]

const PURE = [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)]
static func lin(c): return Color(c).srgb_to_linear()

## One figure of a company, about as tall as our own soldiers, facing +z.
static var made = {}
static func unit(sp, r, age, seed_ = 0):
 var key = [sp.base, sp.skin, sp.trim, int(sp.seed), r, age, seed_]
 if made.has(key): return made[key]
 if made.size() > 400: made.clear()
 var j = Kindred.Joiner.new()
 var gear = Stone.open()
 var e = era(age)
 var metal = lin(METALS[age])
 var cloth = lin(sp.trim)
 var wood = lin(sp.trim.lerp(Color("6b4a33"), 0.7))
 var lamp = lin(Color.from_hsv(sp.eye.h, 0.6, 1.0))
 var h = absi(hash([int(sp.seed), sp.base]))
 var at = Transform3D.IDENTITY
 var ride = r in ["Riders", "Siege", "Flyers", "Fleet"]
 if ride: at = mount(j, gear, sp, r, age, seed_, metal, cloth, wood, lamp)
 if at != null: soldier(j, gear, sp, r, age, at, metal, cloth, wood, lamp, h)
 var set_ = gear.commit()
 if set_.get_surface_count():
  gear = SurfaceTool.new()
  gear.create_from(set_, 0)
  gear.index()
  j.add(gear.commit_to_arrays(), Transform3D.IDENTITY, PURE, -1.0)
 made[key] = j.mesh()
 return made[key]

## The body with what it carries. `at` is where it stands or sits.
static func soldier(j, gear, sp, r, age, at, metal, cloth, wood, lamp, h):
 var e = era(age)
 var b = Xeno.BODY[sp.base]
 var arm = Xeno.ARMS[sp.base]
 var wide = lerpf(1.0, sp.wide, 0.5)
 var size = Vector3(wide, sp.tall, wide)
 var t = Kindred.tones(sp.skin, sp.trim, sp.get("bone", Color("d9c48f")))
 j.add(Aliens.shape("Folk " + sp.base).surface_get_arrays(0), at * Transform3D(Basis.from_scale(size), Vector3.ZERO), t, -1.0)
 var put = func(x, y, z): return at * (Vector3(x, y, z) * size * U)
 # The mark of the strain. It is small on the first of them and grown out on the last.
 var s = strain(sp)
 var grow = s[3] * lerpf(0.55, 1.15, age / 14.0) * U
 var seat = {"crown": Vector3(0, b[3] - 0.04, -0.02), "brow": Vector3(0, b[0] + 0.05, -0.04), "back": Vector3(0, b[2], -0.07), "rump": Vector3(0, b[2] * 0.52, -0.07)}[s[2]]
 var tip = {"crown": 0.0, "brow": 1.9, "back": -1.25, "rump": 0.25}[s[2]]
 j.add(Kindred.piece(s[1]), at * Transform3D(Basis(Vector3.RIGHT, tip).scaled(Vector3.ONE * grow), seat * size * U), Kindred.tones(sp.skin.darkened(0.12), sp.trim, sp.get("bone", Color("d9c48f"))), 0.0)
 var hand = arm[3]
 var x = hand.x
 var y = hand.y
 var z = hand.z
 var sh = b[4]
 # Clothing by era: a hide sash, a kilt of cloth, a coat of plates, webbing, and at the last a lit collar.
 var belt = b[2] * 0.62
 var ring = func(high, across, thick, col, code):
  for k in 10: Stone.rod(gear, put.call(cos(TAU * k / 10) * across, high, sin(TAU * k / 10) * across * 0.85), put.call(cos(TAU * (k + 1) / 10) * across, high, sin(TAU * (k + 1) / 10) * across * 0.85), thick * U, thick * U, col, code, 4)
 if e == 0: Stone.rod(gear, put.call(-sh, b[2], 0.05), put.call(sh * 0.8, belt, 0.07), 0.02 * U, 0.02 * U, wood, Stone.FUR, 4)
 elif e < 4: ring.call(belt, sh * 1.12, 0.026, cloth if e < 3 else metal, CLOTH if e < 3 else PLATE)
 else: ring.call(b[1], sh * 1.05, 0.016, lamp, LIGHT)
 # Shoulders are plated a little more with every age of an era.
 if r in ["Infantry", "Riders", "Marksmen"] and e > 0: for side in [-1, 1]: for n in 1 + age % 3:
  blob(gear, put.call(side * (sh + 0.012 + 0.012 * n), b[2] - 0.045 * n, 0), Vector3(0.05, 0.028, 0.062) * U * (1.0 - 0.12 * n), 0.0, n, metal, 0.0, 0.3, 0.1, PLATE)
 if r in ["Infantry", "Riders"] and e in [1, 2, 3]: helm(gear, put, b, h, e, metal, cloth)
 match r:
  "Worker":
   Stone.rod(gear, put.call(x, y - 0.24, z), put.call(x, y + 0.3, z + 0.02), 0.013 * U, 0.012 * U, wood if e < 3 else metal, Stone.WOODEN if e < 3 else PLATE, 5)
   var top = Vector3(x, y + 0.29, z + 0.02)
   if e < 4: Stone.rod(gear, put.call(top.x, top.y, top.z - 0.09), put.call(top.x, top.y - 0.03, top.z + 0.13), 0.026 * U, 0.01 * U, metal, PLATE if age > 2 else Stone.ROCKY, 5)
   else: blob(gear, put.call(top.x, top.y, top.z), Vector3.ONE * 0.04 * U, 0, 1, lamp, 0, 0.1, 0.0, LIGHT)
   blob(gear, put.call(0, belt + 0.1, -sh - 0.05), Vector3(0.07, 0.07 + 0.006 * (age % 3), 0.045) * U, 0, h % 9, wood if e < 3 else metal, 0, 0.5, 0.1, 12.0 if e < 2 else CLOTH)
  "Settler":
   for k in 2 + age % 3: blob(gear, put.call((k % 2 - 0.5) * 0.09, belt + 0.03 + 0.085 * k, -sh - 0.07), Vector3(0.095 - 0.008 * k, 0.05, 0.06) * U, k, k, cloth.lerp(wood, 0.25 * k), 0, 0.5, 0.1, CLOTH if e < 3 else PLATE)
   Stone.rod(gear, put.call(x, 0.0, z), put.call(x, b[3] * 0.95, z), 0.012 * U, 0.01 * U, wood if e < 3 else metal, Stone.WOODEN if e < 3 else PLATE, 5)
   if e > 2: blob(gear, put.call(x, b[3] * 0.97, z), Vector3.ONE * (0.026 + 0.008 * (e - 3)) * U, 0, 2, lamp, 0, 0.1, 0, LIGHT)
  "Scout":
   Stone.rod(gear, put.call(x, 0.0, z), put.call(x, b[3] * 1.1, z), 0.01 * U, 0.008 * U, wood if e < 3 else metal, Stone.WOODEN if e < 3 else PLATE, 5)
   # A streamer that lengthens with the age, and later an eye that sees far.
   if e < 3: for k in 2 + age % 3: Stone.rod(gear, put.call(x, b[3] * 1.08 - 0.03 * k, z - 0.06 * k), put.call(x, b[3] * 1.05 - 0.03 * k, z - 0.06 * (k + 1)), 0.02 * U, 0.012 * U, cloth, CLOTH, 4)
   else:
    Stone.rod(gear, put.call(x, b[3] * 1.08, z - 0.03), put.call(x, b[3] * 1.12, z + 0.05), 0.022 * U, 0.05 * U, metal, PLATE, 8)
    blob(gear, put.call(x, b[3] * 1.13, z + 0.06), Vector3.ONE * 0.022 * U, 0, 1, lamp, 0, 0, 0, LIGHT)
  "Trader":
   # A yoke with a pack at either end, one more for each age of the era.
   Stone.rod(gear, put.call(-0.32, b[2] + 0.02, -0.03), put.call(0.32, b[2] + 0.02, -0.03), 0.012 * U, 0.012 * U, wood if e < 3 else metal, Stone.WOODEN if e < 3 else PLATE, 5)
   for side in [-1, 1]: for n in 1 + age % 3: blob(gear, put.call(side * 0.3, b[2] - 0.1 - 0.1 * n, -0.03), Vector3(0.065, 0.05, 0.065) * U, n, n + h, cloth.lerp(metal, 0.3 * n), 0, 0.5, 0.1, [12.0, CLOTH, CLOTH, PLATE, LIGHT if n == 0 else PLATE][e])
  "Infantry", "Riders": arms(gear, put, age, h, Vector3(x, y, z), metal, cloth, wood, lamp, sh, b, r == "Riders")
  "Marksmen": bow(gear, put, age, h, Vector3(x, y, z), metal, cloth, wood, lamp, sh, b)

## A rounded body about its middle, half as wide, high and long as `size` says each way.
static func blob(gear, at, size, yaw, seed_, col, lean, square, taper, code): Stone.stone(gear, at - Vector3(0, size.y, 0), Vector3(size.x, size.y * 2.0, size.z), yaw, seed_, col, lean, square, taper, code)

static func helm(gear, put, b, h, e, metal, cloth):
 var top = Vector3(0, b[3] - 0.015, -0.01)
 blob(gear, put.call(top.x, top.y, top.z), Vector3(0.07, 0.036, 0.075) * U, 0, 3, metal, 0, 0.1, 0.35, PLATE)
 # Four families of crest, each shared by the body plans that wear it.
 if e == 3: return
 match h % 4:
  0: Stone.rod(gear, put.call(0, top.y + 0.02, 0), put.call(0, top.y + 0.13, -0.03), 0.012 * U, 0.002 * U, metal, PLATE, 5)
  1: for k in 4: blob(gear, put.call(0, top.y + 0.045 - 0.008 * absf(k - 1.0), 0.06 - 0.045 * k), Vector3(0.012, 0.04, 0.026) * U, 0, k, cloth, 0, 0.2, 0.2, CLOTH)
  2: for side in [-1, 1]: Stone.rod(gear, put.call(side * 0.05, top.y, 0), put.call(side * 0.13, top.y + 0.1, -0.02), 0.016 * U, 0.002 * U, metal, PLATE, 5)
  3: for k in 5: Stone.rod(gear, put.call(0, top.y + 0.01, 0), put.call(sin((k - 2) * 0.45) * 0.12, top.y + cos((k - 2) * 0.45) * 0.12, -0.02), 0.008 * U, 0.005 * U, cloth, CLOTH, 4)

## What foot and riders fight with. The point of it is of one of four families that belong to a people.
static func arms(gear, put, age, h, at, metal, cloth, wood, lamp, sh, b, mounted):
 var e = era(age)
 var x = at.x
 var y = at.y
 var z = at.z
 if e == 0:
  Stone.rod(gear, put.call(x, y - 0.12, z), put.call(x, y + 0.26 + 0.04 * age, z + 0.05), 0.014 * U, 0.018 * U, wood, Stone.WOODEN, 5)
  blob(gear, put.call(x, y + 0.27 + 0.04 * age, z + 0.055), Vector3(0.034, 0.055, 0.034) * U, h, h % 7, metal, 0, [0.1, 0.6, 0.3, 0.8][h % 4], 0.3, Stone.ROCKY)
  return
 if e < 3:
  var tall = b[3] * (1.12 + 0.07 * (age - 3)) + (0.15 if mounted else 0.0)
  Stone.rod(gear, put.call(x, 0.1 if mounted else 0.0, z), put.call(x, tall, z), 0.011 * U, 0.01 * U, wood, Stone.WOODEN, 5)
  match h % 4:
   0: Stone.rod(gear, put.call(x, tall - 0.01, z), put.call(x, tall + 0.13, z), 0.024 * U, 0.001 * U, metal, PLATE, 4)
   1: for k in 5: Stone.rod(gear, put.call(x, tall - 0.06 + 0.035 * k, z + 0.07 * sin(PI * k / 5.0)), put.call(x, tall - 0.025 + 0.035 * k, z + 0.07 * sin(PI * (k + 1) / 5.0)), 0.014 * U, 0.014 * U, metal, PLATE, 4)
   2: for side in [-1, 0, 1]: Stone.rod(gear, put.call(x, tall - 0.02, z + 0.045 * side), put.call(x, tall + 0.12, z + 0.05 * side), 0.01 * U, 0.002 * U, metal, PLATE, 4)
   3: blob(gear, put.call(x, tall + 0.03, z), Vector3(0.036, 0.05, 0.036) * U, 0, 5, metal, 0, 0.7, 0.2, PLATE)
  if e == 2: blob(gear, put.call(x, tall - 0.04, z + 0.055), Vector3(0.008, 0.05, 0.05) * U, 0, 4, metal, 0, 0.4, 0.2, PLATE)
  # A shield on the other arm: round, tall, notched or many-sided.
  if not mounted or age % 3 == 2:
   var form = [Vector3(0.018, 0.11, 0.11), Vector3(0.018, 0.17, 0.08), Vector3(0.022, 0.13, 0.1), Vector3(0.026, 0.1, 0.1)][h / 4 % 4]
   blob(gear, put.call(-x - 0.05, y + 0.1, z), form * U * (1.0 + 0.07 * (age % 3)), 0, 2, cloth, 0, 0.1 + 0.2 * (h % 4), 0.05, Stone.WOODEN if e == 1 else PLATE)
   blob(gear, put.call(-x - 0.07, y + 0.1, z), Vector3(0.02, 0.035, 0.035) * U, 0, 2, metal, 0, 0.1, 0, PLATE)
  return
 gun(gear, put, age, h, at, metal, lamp, 0.36 if e == 3 else 0.44, 0.016 + 0.003 * (age % 3))
 if e == 4:
  # A blade of light under the barrel, and lamps down the front.
  Stone.rod(gear, put.call(x, y - 0.03, z + 0.12), put.call(x, y - 0.03, z + 0.42), 0.007 * U, 0.003 * U, lamp, LIGHT, 5)
  for k in 1 + age % 3: blob(gear, put.call(0, b[2] - 0.05 - 0.07 * k, sh * 0.95), Vector3.ONE * 0.014 * U, 0, 1, lamp, 0, 0, 0, LIGHT)

static func gun(gear, put, age, h, at, metal, lamp, long, thick):
 Stone.rod(gear, put.call(at.x, at.y - 0.03, at.z - 0.16), put.call(at.x, at.y + 0.02, at.z + 0.02), thick * 1.5 * U, thick * 1.7 * U, metal.darkened(0.3), PLATE, 6)
 Stone.rod(gear, put.call(at.x, at.y + 0.02, at.z), put.call(at.x, at.y + 0.04, at.z + long), thick * U, thick * (0.8 if h % 2 else 1.3) * U, metal, PLATE, 6)
 # The magazine: a drum, a spine or a pair of cells, by the people.
 match h % 3:
  0: blob(gear, put.call(at.x, at.y - 0.03, at.z + 0.04), Vector3(0.026, 0.04, 0.04) * U, 0, 2, metal.lightened(0.15), 0, 0.1, 0, PLATE)
  1: for k in 3: Stone.rod(gear, put.call(at.x, at.y + 0.03, at.z + 0.05 + 0.06 * k), put.call(at.x, at.y + 0.085, at.z + 0.03 + 0.06 * k), 0.008 * U, 0.004 * U, metal, PLATE, 4)
  2: for side in [-1, 1]: blob(gear, put.call(at.x + side * 0.03, at.y + 0.01, at.z + 0.05), Vector3(0.014, 0.022, 0.06) * U, 0, 2, metal.lightened(0.1), 0, 0.4, 0, PLATE)
 if era(age) == 4: blob(gear, put.call(at.x, at.y + 0.04, at.z + long), Vector3.ONE * (0.02 + 0.004 * (age % 3)) * U, 0, 1, lamp, 0, 0, 0, LIGHT)

static func bow(gear, put, age, h, at, metal, cloth, wood, lamp, sh, b):
 var e = era(age)
 var x = at.x
 var y = at.y
 var z = at.z
 if e == 0:
  Stone.rod(gear, put.call(x, y, z), put.call(x + 0.05, y + 0.24, z - 0.06), 0.006 * U, 0.006 * U, wood, Stone.WOODEN, 4)
  blob(gear, put.call(x + 0.05, y + 0.25, z - 0.06), Vector3.ONE * (0.026 + 0.005 * age) * U, 0, h % 5, metal, 0, 0.3, 0, Stone.ROCKY)
  blob(gear, put.call(-sh, b[2] * 0.6, 0.02), Vector3(0.05, 0.06, 0.04) * U, 0, 1, wood, 0, 0.2, 0.2, Stone.FUR)
 elif e == 1 or e == 2:
  # A bow bent once, twice or into a ring, larger with the ages. Later it lies across a stock.
  var n = 8
  var r = 0.24 + 0.02 * (age % 3)
  var bend = [0.09, 0.14, 0.05, 0.11][h % 4]
  for k in n:
   var a = lerpf(-1.0, 1.0, k / float(n))
   var c = lerpf(-1.0, 1.0, (k + 1) / float(n))
   var f = func(q): return (cos(q * PI * 0.5) if h % 2 else absf(sin(q * PI)) * 0.8 + 0.1) * bend
   if e == 1: Stone.rod(gear, put.call(x, y + a * r, z + f.call(a)), put.call(x, y + c * r, z + f.call(c)), 0.01 * U, 0.01 * U, wood, Stone.WOODEN, 4)
   else: Stone.rod(gear, put.call(x + a * r * 0.8, y + 0.03, z + 0.1 + f.call(a)), put.call(x + c * r * 0.8, y + 0.03, z + 0.1 + f.call(c)), 0.012 * U, 0.012 * U, metal, PLATE, 4)
  if e == 2: Stone.rod(gear, put.call(x, y - 0.01, z - 0.16), put.call(x, y + 0.03, z + 0.24), 0.02 * U, 0.016 * U, wood, Stone.WOODEN, 5)
  # Quiver.
  Stone.rod(gear, put.call(-0.04, b[2] * 0.7, -sh - 0.04), put.call(0.07, b[2] * 1.05, -sh - 0.04), 0.028 * U, 0.034 * U, cloth, CLOTH, 6)
 else:
  gun(gear, put, age, h + 1, at, metal, lamp, 0.55 if e == 3 else 0.66, 0.012 + 0.002 * (age % 3))
  Stone.rod(gear, put.call(x, y + 0.085, z - 0.02), put.call(x, y + 0.095, z + 0.12), 0.014 * U, 0.018 * U, metal if e == 3 else lamp, PLATE if e == 3 else LIGHT, 6)

## What a company rides, sails, flies or pushes. Beasts of their own world serve until there are engines. Gives back where
## the rider sits.
static func mount(j, gear, sp, r, age, world, metal, cloth, wood, lamp):
 var e = era(age)
 var h = absi(hash([int(sp.seed), sp.base]))
 var soft = sp.base in ["Fungal", "Rooted", "Cephalid", "Serpent", "Floater", "Winged", "Shelled", "Radial"]
 var bone = sp.get("bone", Color("d9c48f"))
 var skin = lin(sp.skin)
 if r == "Riders" and e < 3 or r == "Flyers" and e < 2:
  var g = Kindred.line(world if world else int(sp.seed), h % 9)
  g.pairs = clampi(g.pairs, 1 if r == "Flyers" else 2, 4)
  g.body = [0, 1, 3, 6, 9][g.body % 5] if r == "Riders" else 8
  if r == "Flyers": g.limb = 4
  g.leg = clampf(g.leg, 0.55, 0.95)
  g = Kindred.step(g, 1 + mini(2, e))
  var body = Kindred.beast(g, sp.trim.lerp(Color("8a7a62"), 0.5), sp.skin, bone).surface_get_arrays(0)
  var box = Kindred.beast(g, Color.WHITE, Color.WHITE, Color.WHITE).get_aabb()
  var k = 1.35 * U / maxf(box.size.y, box.size.z * 0.62)
  var lift = 0.75 * U if r == "Flyers" else 0.0
  j.add(body, Transform3D(Basis.from_scale(Vector3.ONE * k), Vector3(0, lift, 0)), PURE, -1.0)
  var b = Kindred.BODY[g.body]
  var top = (Kindred.height(g) + b.back[0] * g.fat) * U * k * _shrink(g) + lift
  # A saddle cloth, and barding on the great beasts of the later ages.
  blob(gear, Vector3(0, top, 0), Vector3(0.3, 0.05, 0.34) * U * 0.6, 0, 2, cloth, 0, 0.3, 0.1, CLOTH)
  if e == 2: for q in 3: blob(gear, Vector3(0, top - 0.01 * U, (0.42 - 0.3 * q) * U), Vector3(0.22, 0.05, 0.12) * U, 0, q, metal, 0, 0.3, 0.1, PLATE)
  return Transform3D(Basis.from_scale(Vector3.ONE * 0.72), Vector3(0, top - 0.26 * U, -0.04 * U))
 match r:
  "Riders":
   # A machine that walks on as many legs as they like to see under a thing, or runs on rings.
   var y = 0.62 * U
   var form = Vector3(0.34, 0.15 + 0.015 * (age % 3), 0.5) * U
   blob(gear, Vector3(0, y, 0), form, 0, h % 5, metal.lerp(cloth, 0.35), 0, 0.1 if soft else 0.75, 0.2, PLATE)
   var legs = [2, 3, 4][h % 3]
   if e == 3 or soft: for side in [-1, 1]: for n in legs:
    var z = lerpf(0.36, -0.36, n / float(legs - 1)) * U
    var knee = Vector3(side * 0.62 * U, y + (0.16 if h % 2 else -0.05) * U, z * 1.25)
    Stone.rod(gear, Vector3(side * 0.24 * U, y, z), knee, 0.05 * U, 0.04 * U, metal, PLATE, 6)
    Stone.rod(gear, knee, Vector3(side * 0.6 * U, 0, z * 1.4), 0.045 * U, 0.02 * U, metal.darkened(0.2), PLATE, 6)
   else: for side in [-1, 1]: for n in 2:
    var axle = Vector3(side * 0.36 * U, 0.3 * U, (0.3 - 0.6 * n) * U)
    Stone.rod(gear, Vector3(0, y, axle.z * 0.7), axle, 0.05 * U, 0.03 * U, metal.darkened(0.2), PLATE, 6)
    _hoop(gear, Vector3(side * 0.36 * U, 0.3 * U, (0.3 - 0.6 * n) * U), 0.24 * U, 0.035 * U, metal, Vector3.RIGHT, lamp if n == 0 else null)
   # The turret and its gun.
   blob(gear, Vector3(0, y + 0.2 * U, -0.06 * U), Vector3(0.2, 0.1, 0.22) * U, 0, 3, metal, 0, 0.2 if soft else 0.8, 0.3, PLATE)
   for n in 1 + int(age % 3 == 2):
    var gx = (0.0 if age % 3 < 2 else (n - 0.5) * 0.14) * U
    Stone.rod(gear, Vector3(gx, y + 0.24 * U, 0.1 * U), Vector3(gx, y + 0.28 * U, (0.62 + 0.06 * (age % 3)) * U), 0.04 * U, 0.03 * U, metal, PLATE, 8)
    if e == 4: blob(gear, Vector3(gx, y + 0.28 * U, (0.64 + 0.06 * (age % 3)) * U), Vector3.ONE * 0.045 * U, 0, 1, lamp, 0, 0, 0, LIGHT)
   _face(gear, Vector3(0, y + 0.03 * U, form.z * 0.93), lamp, h)
   return null
  "Siege":
   if e < 3:
    # A frame on rollers or wheels with a ram, then with an arm that throws.
    for side in [-1, 1]:
     Stone.rod(gear, Vector3(side * 0.26, 0.2, -0.5) * U, Vector3(side * 0.26, 0.2, 0.5) * U, 0.045 * U, 0.045 * U, wood, Stone.WOODEN, 5)
     for n in 2: _hoop(gear, Vector3(side * 0.34, 0.17, 0.32 - 0.64 * n) * U, 0.15 * U, 0.03 * U, wood if e < 2 else metal, Vector3.RIGHT)
     Stone.rod(gear, Vector3(side * 0.26, 0.2, -0.1) * U, Vector3(side * 0.1, 0.85, 0) * U, 0.035 * U, 0.03 * U, wood, Stone.WOODEN, 5)
     Stone.rod(gear, Vector3(side * 0.26, 0.2, 0.25) * U, Vector3(side * 0.1, 0.85, 0) * U, 0.03 * U, 0.03 * U, wood, Stone.WOODEN, 5)
    if e < 2:
     Stone.rod(gear, Vector3(0, 0.48, -0.55) * U, Vector3(0, 0.48, (0.72 + 0.05 * age) * U / U) * U, 0.07 * U, 0.08 * U, wood, Stone.WOODEN, 7)
     blob(gear, Vector3(0, 0.48, 0.76 + 0.05 * age) * U, Vector3(0.1, 0.11, 0.13) * U, 0, h % 6, metal, 0, 0.2 * (h % 4), 0.2, PLATE if e else Stone.ROCKY)
     if age % 3: for side in [-1, 1]: blob(gear, Vector3(side * 0.16, 0.82, 0) * U, Vector3(0.18, 0.02, 0.36 + 0.06 * (age % 3)) * U, 0, 2, cloth, 0, 0.7, 0, Stone.FUR if e == 0 else CLOTH)
    else:
     Stone.rod(gear, Vector3(0, 0.55, 0.36) * U, Vector3(0, 1.5 + 0.1 * (age % 3), -0.62) * U, 0.045 * U, 0.025 * U, wood, Stone.WOODEN, 5)
     blob(gear, Vector3(0, 0.5, 0.42) * U, Vector3(0.17, 0.17, 0.14) * U, 0, 5, metal, 0, 0.7, 0.1, PLATE)
     blob(gear, Vector3(0, 1.52 + 0.1 * (age % 3), -0.66) * U, Vector3.ONE * 0.09 * U, 0, h % 5, lin("8a8478"), 0, 0.2, 0, Stone.ROCKY)
    return Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3(0.52, 0, -0.3) * U)
   # A gun as long as its carriage, and then a dish that throws the light of their sun.
   for side in [-1, 1]:
    for n in 2 + age % 3: _hoop(gear, Vector3(side * 0.3, 0.17, 0.36 - 0.72 * n / (1.0 + age % 3)) * U, 0.15 * U, 0.035 * U, metal.darkened(0.25), Vector3.RIGHT)
   blob(gear, Vector3(0, 0.34, 0) * U, Vector3(0.3, 0.13, 0.48) * U, 0, 4, metal.lerp(cloth, 0.4), 0, 0.2 if soft else 0.8, 0.1, PLATE)
   if e == 3:
    Stone.rod(gear, Vector3(0, 0.5, -0.32) * U, Vector3(0, 1.0, 0.9 + 0.1 * (age % 3)) * U, 0.09 * U, 0.055 * U, metal, PLATE, 9)
    Stone.rod(gear, Vector3(0, 0.97, 0.82 + 0.1 * (age % 3)) * U, Vector3(0, 1.0, 0.92 + 0.1 * (age % 3)) * U, 0.075 * U, 0.08 * U, metal, PLATE, 9)
   else:
    Stone.rod(gear, Vector3(0, 0.45, 0) * U, Vector3(0, 0.86, 0) * U, 0.07 * U, 0.05 * U, metal, PLATE, 8)
    var way = Vector3(0, 0.45, 0.9).normalized()
    for n in 2 + age % 3: _hoop(gear, Vector3(0, 0.9, 0) * U + way * 0.13 * n * U, (0.4 - 0.08 * n) * U, 0.028 * U, metal if n else cloth, way)
    blob(gear, Vector3(0, 0.9, 0) * U + way * (0.2 + 0.13 * (age % 3)) * U, Vector3.ONE * 0.09 * U, 0, 1, lamp, 0, 0, 0, LIGHT)
   return Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3(0.6, 0, -0.35) * U)
  "Flyers":
   var y = 0.95 * U
   if e == 2: _wing(gear, y, 0.95 + 0.08 * (age % 3), 0.42, 0.2, cloth, CLOTH, h, soft)
   else:
    blob(gear, Vector3(0, y, 0), Vector3(0.13, 0.12, 0.55 + 0.04 * (age % 3)) * U, 0, 2, metal.lerp(cloth, 0.3), 0, 0.05 if soft else 0.5, 0.2, PLATE)
    _wing(gear, y, 0.7 + 0.08 * (age % 3), 0.34, [0.0, 0.3, -0.25, 0.15][h % 4], metal, PLATE, h, soft)
    for side in [-1, 1]: blob(gear, Vector3(side * 0.16 * U, y - 0.02 * U, -0.42 * U), Vector3(0.05, 0.05, 0.12) * U, 0, 1, lamp if e == 4 else metal.darkened(0.3), 0, 0, 0, LIGHT if e == 4 else PLATE)
    if e == 4: _hoop(gear, Vector3(0, y, 0), 0.34 * U, 0.018 * U, lamp, Vector3.UP, null, LIGHT)
    _face(gear, Vector3(0, y + 0.02 * U, 0.5 * U), lamp, h)
    return null
   return Transform3D(Basis.from_scale(Vector3.ONE * 0.62), Vector3(0, y - 0.62 * U, 0))
  "Fleet":
   var long = 0.8 + 0.12 * e + 0.04 * (age % 3)
   if e == 0: for n in 5: Stone.rod(gear, Vector3((n - 2) * 0.13, 0.06, -long * 0.8) * U, Vector3((n - 2) * 0.13, 0.06, long * 0.8) * U, 0.065 * U, 0.06 * U, wood, Stone.WOODEN, 6)
   else:
    blob(gear, Vector3(0, 0.1, 0) * U, Vector3(0.24 + 0.03 * e, 0.16, long) * U, 0, 2, (wood if e < 3 else metal).lerp(skin, 0.2), 0, 0.05 if soft else 0.45, -0.1, Stone.WOODEN if e < 3 else PLATE)
    # Every people raises its own kind of prow.
    match h % 3:
     0: Stone.rod(gear, Vector3(0, 0.15, long * 0.9) * U, Vector3(0, 0.62, long * 1.15) * U, 0.06 * U, 0.02 * U, cloth, Stone.WOODEN, 6)
     1: for side in [-1, 1]: Stone.rod(gear, Vector3(side * 0.08, 0.14, long * 0.86) * U, Vector3(side * 0.2, 0.3, long * 1.2) * U, 0.05 * U, 0.015 * U, metal, PLATE, 5)
     2: _hoop(gear, Vector3(0, 0.36, long * 0.95) * U, 0.17 * U, 0.03 * U, cloth, Vector3.BACK)
   if e < 3:
    var masts = 1 + int(e == 2) + int(age % 3 == 2)
    for n in masts:
     var z = (0.0 if masts == 1 else lerpf(0.4, -0.45, n / float(masts - 1))) * U
     Stone.rod(gear, Vector3(0, 0.1 * U, z), Vector3(0, (1.15 + 0.1 * e) * U, z), 0.025 * U, 0.015 * U, wood, Stone.WOODEN, 5)
     if age: for q in 5:
      var a = (q - 2) * 0.34
      Stone.rod(gear, Vector3(0, 0.32 * U, z), Vector3(sin(a) * 0.42 * U, (0.32 + cos(a) * (0.72 + 0.08 * e)) * U, z + 0.05 * U), 0.015 * U, 0.075 * U, cloth, CLOTH, 4)
    return Transform3D(Basis.from_scale(Vector3.ONE * 0.62), Vector3(0, 0.14, -0.5) * U)
   for n in 1 + age % 3: blob(gear, Vector3(0, 0.3 + 0.13 * n, -0.12 - 0.1 * n) * U, Vector3(0.17 - 0.035 * n, 0.09, 0.3 - 0.07 * n) * U, 0, 3, metal, 0, 0.1 if soft else 0.8, 0.1, PLATE)
   for z in [0.45, -0.62]: Stone.rod(gear, Vector3(0, 0.27, z) * U, Vector3(0, 0.33, z + 0.34) * U, 0.045 * U, 0.03 * U, metal if e == 3 else lamp, PLATE if e == 3 else LIGHT, 6)
   if e == 4: for side in [-1, 1]: _hoop(gear, Vector3(side * 0.4, 0.1, 0) * U, 0.2 * U, 0.02 * U, lamp, Vector3.RIGHT, null, LIGHT)
   return null
 return Transform3D.IDENTITY

## How far Kindred.beast draws a frame in, which is worked out there from its longest side.
static func _shrink(g):
 var box = Kindred.beast(g, Color.WHITE, Color.WHITE, Color.WHITE).get_aabb()
 return box.end.y / maxf(0.001, (Kindred.height(g) + Kindred.BODY[g.body].back[0] * g.fat + (0.25 if g.back >= 0 else 0.0)) * U)

static func _hoop(gear, at, radius, thick, col, axis, heart = null, code = PLATE):
 var side = axis.cross(Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT).normalized()
 var up = axis.cross(side)
 for k in 12: Stone.rod(gear, at + (side * cos(TAU * k / 12) + up * sin(TAU * k / 12)) * radius, at + (side * cos(TAU * (k + 1) / 12) + up * sin(TAU * (k + 1) / 12)) * radius, thick, thick, col, code, 5)
 if heart != null: blob(gear, at, Vector3.ONE * radius * 0.4, 0, 1, heart, 0, 0, 0, LIGHT)

static func _face(gear, at, lamp, h):
 for k in 1 + h % 4: blob(gear, at + Vector3((k - (h % 4) * 0.5) * 0.09 * U, 0, 0), Vector3.ONE * 0.03 * U, 0, 1, lamp, 0, 0, 0, LIGHT)

static func _wing(gear, y, span, chord, sweep, col, code, h, soft):
 var n = 5
 for side in [-1, 1]: for k in n:
  var f = (k + 0.5) / n
  var c = chord * (1.0 - f * 0.62) * (1.0 + (0.25 * sin(f * PI) if soft else 0.0))
  blob(gear, Vector3(side * (0.08 + f * span) * U, y + (0.02 + 0.12 * f * [1, -1, 0][h % 3]) * U, (-sweep * f * 1.2) * U), Vector3(span / n * 0.62, 0.018, c * 0.55) * U, 0, 2, col, 0, 0.25 if soft else 0.7, 0, code)

# ---- the animals of another world

## [like which beast or herd of home, what it is called there, body plans, pairs of legs from, to, leg from, to, mass from, to, where: land, tundra, wood, shore or sea]
const FAUNA = [
["Cattle", "herd-beast", [0, 3, 9], 2, 3, 0.45, 0.7, 0.35, 0.55, "open"], ["Sheep", "fleece-beast", [3, 2, 7], 2, 4, 0.45, 0.6, 0.12, 0.2, "open"],
["Horses", "runner", [0, 1, 6], 1, 2, 0.95, 1.15, 0.3, 0.45, "open"], ["Camels", "sand-walker", [3, 0], 2, 3, 1.0, 1.15, 0.4, 0.5, "dry"],
["Llamas", "hill-carrier", [0, 5], 1, 2, 0.8, 1.0, 0.2, 0.3, "hills"], ["Deer", "leaper", [4, 0], 1, 2, 0.9, 1.15, 0.16, 0.26, "wood"],
["Furs", "burrower", [1, 6], 2, 3, 0.3, 0.45, 0.05, 0.12, "wood"], ["Boar", "rooter", [9, 2], 2, 3, 0.45, 0.55, 0.2, 0.3, "wood"],
["Elephant", "thunder-beast", [0, 9, 7], 2, 4, 0.8, 1.0, 0.95, 1.0, "open"], ["Wolves", "pack hunter", [1, 4], 2, 2, 0.75, 0.95, 0.18, 0.3, "wood"],
["Lions", "stalker", [6, 1], 2, 3, 0.7, 0.85, 0.35, 0.5, "open"], ["Bear", "den-beast", [9, 5], 1, 3, 0.55, 0.75, 0.55, 0.7, "cold"],
["Crocodile", "mud-lurker", [6, 7], 2, 4, 0.3, 0.4, 0.4, 0.6, "wet"], ["Silk", "spinner", [2, 7], 4, 5, 0.6, 0.8, 0.03, 0.08, "wood"],
["Fish", "shoaler", [1, 6], 1, 1, 0.2, 0.3, 0.06, 0.14, "sea"], ["Crabs", "shore-crawler", [2, 7], 4, 5, 0.4, 0.55, 0.05, 0.12, "shore"],
["Whales", "deep giant", [1, 6, 9], 1, 2, 0.2, 0.3, 0.95, 1.0, "sea"], ["Pearls", "tide-shell", [7], 2, 3, 0.2, 0.3, 0.04, 0.1, "shore"]]

static func suits(w, i, where):
 var t = w.tiles[i]
 if t.kind == "Volcano" or t.bio in ["Ice", "Glacier", "Ice sheet"]: return false
 if where == "sea": return t.water and t.kind in ["Coast", "Shallow ocean", "Ocean"]
 if t.water: return false
 match where:
  "open": return t.kind in ["Plains", "Hills"] and t.bio in ["Grassland", "Savannah", "Oasis"]
  "dry": return t.kind == "Plains" and t.bio in ["Desert", "Badlands", "Savannah"]
  "hills": return t.kind == "Hills"
  "wood": return t.kind in ["Plains", "Hills"] and t.bio in ["Forest", "Jungle", "Rainforest", "Taiga"]
  "cold": return t.kind in ["Plains", "Hills"] and t.bio in ["Tundra", "Taiga"]
  "wet": return t.kind == "Plains" and t.bio in ["Swamp", "Marsh", "Bog", "Mangroves", "Wetland"]
 return t.kind == "Plains" and t.adj.any(func(a): return w.tiles[a].water)

## Every counterpart that lives on a world, as {like, name, call, mesh, size, where}. `w` is what Aliens.wild() returns. The
## step of their line follows the age of life there. `morph` gives the one in several that is born otherwise.
static func fauna(w, morph = false):
 var out = []
 if w.stage == 0: return out
 for k in FAUNA.size():
  var e = FAUNA[k]
  var r = RandomNumberGenerator.new()
  r.seed = hash([int(w.seed), "fauna", k])
  var g = Kindred.line(w.seed, 20 + k)
  g.body = e[2][r.randi() % e[2].size()]
  g.pairs = r.randi_range(e[3], e[4])
  g.leg = r.randf_range(e[5], e[6])
  if g.body == 5: g.limb = [3, 1, 7, 0][r.randi() % 4]
  var s = clampi([1, 1, 2, 3, 3][w.stage] - int((k + int(w.seed)) % 4 == 0), 0, 3)
  # Beasts that swim are long and finned, with a tail to drive them.
  if e[9] == "sea":
   g.tail = r.randi() % Kindred.TAILS
   g.back = [1, 5, 3][r.randi() % 3]
  var land = {"open": 2, "dry": 3, "hills": 2, "wood": 1, "cold": 4, "wet": 4, "shore": 3, "sea": 0}[e[9]]
  var hide = [w.hide, w.rock.lerp(w.hide, 0.5).lightened(0.1), w.bark.lerp(w.sand, 0.4), w.hide.lerp(w.leaf2, 0.45)][r.randi() % 4]
  if e[9] == "sea": hide = w.hide.lerp(w.sea, 0.35).lightened(0.1)
  var mark = [w.bloom, w.bloom2, w.bark, w.leaf.darkened(0.2)][r.randi() % 4]
  if morph:
   # A morph is pale or dark all over, and wears something that its kin do not.
   hide = [hide.lightened(0.55), hide.darkened(0.45), w.bloom2.lerp(hide, 0.4)][r.randi() % 3]
   mark = w.bloom if r.randf() < 0.5 else mark.lightened(0.3)
   g.head = (g.head + 1 + r.randi() % (Kindred.HEADS - 1)) % Kindred.HEADS
   g.back = r.randi() % Kindred.BACKS
  g = Kindred.step(g, s)
  var mass = r.randf_range(e[7], e[8])
  out.append({"like": e[0], "name": Kindred.title(w.seed, 20 + k, s), "call": e[1], "mesh": Kindred.beast(g, Aliens.apart(hide, Aliens.soil(w, land)), mark if absf(mark.v - hide.v) > 0.12 else mark.lightened(0.35), w.sand.lightened(0.15)),
   "size": lerpf(0.17, 0.56, mass) * [0.75, 0.8, 0.9, 1.0, 1.0][w.stage], "where": e[9]})
 return out

## A row of models side by side for a page: [mesh, how large, x, y].
static func line_up(rows):
 var node = Node3D.new()
 if Aliens.paint == null: Aliens.figure({"base": "Strider", "skin": Color.WHITE, "trim": Color.WHITE, "tall": 1.0, "wide": 1.0}).free()
 for e in rows:
  var m = MeshInstance3D.new()
  m.mesh = e[0]
  m.material_override = Aliens.paint
  var box = e[0].get_aabb()
  var k = e[1] / maxf(0.001, maxf(box.size.y, maxf(box.size.x, box.size.z) * 0.72))
  m.scale = Vector3.ONE * k
  m.position = Vector3(e[2], e[3] - box.position.y * k, 0)
  m.rotation.y = 0.55
  node.add_child(m)
 return node
