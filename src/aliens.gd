extends RefCounted
## Life that is not ours. Each living world among the stars has a look of its own, drawn from the world seed and its
## star's name: leaf, soil and sea, plants and beasts put together from a few pieces, and goods that stand beside our
## own as something new. Where a people arose there, their bodies are put together the same way from an older plan.
const Stone = preload("res://src/stoneage.gd")
const BASES = ["Strider", "Winged", "Cephalid", "Mantid", "Saurian", "Fungal", "Crystalline", "Colossus"]
const TRAITS = {"Strider": "tall walkers with long limbs", "Winged": "light-boned fliers of high places", "Cephalid": "many-armed swimmers who learned the shore", "Mantid": "armored builders with folded arms",
 "Saurian": "heavy, patient and long-lived", "Fungal": "one mind in many bodies", "Crystalline": "slow growths that think in light", "Colossus": "giants from a heavy world"}
## What a living world sends home, each the like of something on Earth: [name, what it is like, kind of biome]
const GOODS = [["cattle", "Cattle", "grassland"], ["spice", "Spices", "jungle"], ["sweetener", "Sugar", "savannah"], ["silk", "Silk", "forest"], ["incense", "Incense", "desert"], ["furs", "Furs", "tundra"],
 ["pearls", "Pearls", "reef"], ["wine", "Wine", "hills"], ["amber", "Amber", "taiga"], ["dyes", "Dyes", "coast"], ["ivory", "Ivory", "plains"], ["cocoa", "Cocoa", "rainforest"]]

static func rng(sim, name, salt = ""):
 var r = RandomNumberGenerator.new()
 r.seed = hash([sim.world.world_seed, name, salt])
 return r

## Colours and shapes of all that lives around one star.
static func wild(sim, name):
 var r = rng(sim, name, "wild")
 var h = r.randf()
 # Each world keeps to one key colour for its land and life, with a single second colour for its seas and blossom.
 var second = fposmod(h + [0.12, -0.12, 0.38, 0.5, 0.62][r.randi() % 5], 1.0)
 var sea = fposmod(second + r.randf_range(-0.03, 0.03), 1.0)
 return {"leaf": Color.from_hsv(h, r.randf_range(0.45, 0.8), r.randf_range(0.4, 0.72)), "bloom": Color.from_hsv(second, 0.68, 0.95), "bark": Color.from_hsv(fposmod(h + 0.05, 1.0), 0.32, 0.36),
  "sea": Color.from_hsv(sea, r.randf_range(0.45, 0.75), r.randf_range(0.28, 0.5)), "sand": Color.from_hsv(fposmod(h + r.randf_range(-0.05, 0.05), 1.0), 0.3, 0.74), "rock": Color.from_hsv(fposmod(h + 0.03, 1.0), 0.16, 0.42),
  "air": Color.from_hsv(fposmod([h, second][r.randi() % 2] + r.randf_range(-0.04, 0.04), 1.0), 0.45, 1.0), "hide": Color.from_hsv(fposmod([h, second][r.randi() % 2] + r.randf_range(-0.06, 0.06), 1.0), r.randf_range(0.25, 0.6), r.randf_range(0.4, 0.8)), "stem": r.randi() % 4, "legs": [2, 4, 4, 6][r.randi() % 4], "seed": r.randi() % 100000}

## Every kind of country on a living world in a colour of its own, so that a jungle there is not merely a green one.
const TURN = {"Jungle": [0.0, 0.95, 0.62], "Rainforest": [0.03, 1.0, 0.55], "Forest": [0.08, 0.9, 0.7], "Grassland": [-0.09, 0.85, 1.15], "Savannah": [-0.17, 0.8, 1.25], "Desert": [0.31, 0.55, 1.5], "Taiga": [0.17, 0.75, 0.62], "Tundra": [0.42, 0.45, 1.1],
 "Swamp": [0.55, 0.8, 0.55], "Marsh": [0.5, 0.8, 0.75], "Bog": [0.61, 0.7, 0.6], "Mangroves": [0.23, 0.9, 0.6], "Mountains": [0.5, 0.25, 0.8], "Volcano": [0.94, 0.7, 0.4], "Ice": [0.36, 0.2, 1.9], "Ice sheet": [0.36, 0.2, 1.9], "Glacier": [0.36, 0.25, 1.8], "Beach": [0.27, 0.45, 1.6], "Oasis": [0.12, 1.0, 1.0]}
static func palette(w, bios):
 var out = {}
 for b in bios:
  var e = TURN.get(b, [fposmod(hash(b) * 0.0137, 1.0), 0.6, 0.9])
  # The kinds of country differ in depth and strength of colour, and only a little in hue.
  out[b] = Color.from_hsv(fposmod(w.leaf.h + wrapf(e[0], -0.5, 0.5) * 0.2, 1.0), clampf(w.leaf.s * e[1], 0.08, 0.9), clampf(w.leaf.v * e[2], 0.16, 0.92))
 for b in ["Coral reef", "Reef"]: out[b] = w.bloom
 out.Sea = w.sea
 out.Shoal = Color.from_hsv(fposmod(w.sea.h + 0.07, 1.0), w.sea.s * 0.75, minf(0.9, w.sea.v * 1.8))
 out.Air = w.air
 out.Glow = w.bloom
 out.Haze = 0.7 + 0.25 * (w.seed % 7)
 return out

## The goods of the living worlds around a star, by their own names.
static func goods(sim, name):
 var i = sim.galaxy.find(name)
 if i < 0 or i == sim.galaxy.home or sim.galaxy.systems[i].habitable < 1: return []
 var r = rng(sim, name, "goods")
 var bag = range(GOODS.size())
 var out = []
 for k in 2 + mini(2, sim.galaxy.systems[i].habitable): out.append(GOODS[bag.pop_at(r.randi() % bag.size())])
 return out.map(func(g): return {"name": "%s %s" % [name, g[0]], "like": g[1], "biome": "%s %s" % [name, g[2]]})

## Every good from another world this people can lay hands on: from its colonies, and from peoples its merchants trade with.
static func exotics(sim, f):
 if not f.has("stars"): return []
 var out = []
 for name in f.stars.colonies: for g in goods(sim, name): out.append(g.name)
 var c = f.stars.get("contacts", {})
 for name in c:
  if not sim.Realms.trades_with(sim, f, name): continue
  var q = sim.galaxy.polity(name)
  if q: for g in goods(sim, sim.galaxy.systems[q.home].name): if g.name not in out: out.append(g.name)
 return out

# ---- peoples

static func species(sim, q):
 var r = rng(sim, q.name, "folk")
 var base = BASES[r.randi() % BASES.size()]
 var h = r.randf()
 return {"base": base, "skin": Color.from_hsv(h, r.randf_range(0.25, 0.65), r.randf_range(0.45, 0.85)), "trim": Color.from_hsv(fposmod(h + r.randf_range(0.3, 0.6), 1.0), 0.6, 0.85), "eyes": [1, 2, 2, 3, 4, 6][r.randi() % 6], "arms": [2, 2, 4, 6][r.randi() % 4], "crest": r.randi() % 4,
  "tall": r.randf_range(0.85, 1.2), "wide": r.randf_range(0.85, 1.25), "eye": Color.from_hsv(r.randf(), 0.7, 1.0), "seed": r.randi() % 1000}

## How far a people has come. They set out at different times, and walk on while we do.
static func age(sim, q): return clampi(int(q.get("age", 8) + sim.turn * q.get("pace", 0.0)), 0, sim.AGES.size() - 1)
static func starfaring(sim, q): return age(sim, q) >= 12
static func radio(sim, q): return age(sim, q) >= 10

## The people who live around this star, if it is anyone's home.
static func of(sim, name):
 for q in sim.galaxy.polities: if q.has("home") and sim.galaxy.systems[q.home].name == name: return q
 return null

# ---- bodies put together from pieces

## Plants stand in thousands and are cut from fewer faces than people and beasts.
static var coarse = false
static func ball(st, at, size, col, lean = 0.0):
 var hi = 4 if coarse else 8
 var round_ = 7 if coarse else 12
 var last = []
 var spin = Basis(Vector3.RIGHT, lean)
 for y in hi + 1:
  var row = []
  for x in round_ + 1:
   var a = TAU * x / round_
   var b = PI * y / hi
   var n = Vector3(sin(b) * cos(a), cos(b), sin(b) * sin(a))
   row.append([at + spin * (n * size), (spin * (n / size)).normalized()])
  if last: for x in round_: for e in [last[x], last[x + 1], row[x], last[x + 1], row[x + 1], row[x]]: Stone.corner(st, e[0], e[1], col, 0)
  last = row

static func limb(st, pts, r0, r1, col):
 for k in pts.size() - 1: 
  Stone.rod(st, pts[k], pts[k + 1], lerpf(r0, r1, k / float(pts.size() - 1)), lerpf(r0, r1, (k + 1) / float(pts.size() - 1)), col, 0, 8)
  ball(st, pts[k + 1], Vector3.ONE * lerpf(r0, r1, (k + 1) / float(pts.size() - 1)) * 1.04, col)

static var mat
static func skin():
 if mat == null:
  mat = StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo = true
  mat.vertex_color_is_srgb = true
  mat.roughness = 0.62
  mat.cull_mode = BaseMaterial3D.CULL_DISABLED
 return mat

static func whole(st):
 var m = MeshInstance3D.new()
 m.mesh = st.commit()
 m.material_override = skin()
 return m

## One of a people, about one unit tall, facing +z.
static func figure(sp):
 var st = Stone.open()
 var s = sp.skin
 var d = s.darkened(0.25)
 var t = sp.trim
 var w = sp.wide
 var head = Vector3(0, 0.82, 0.03)
 var skull = Vector3(0.1, 0.12, 0.1)
 match sp.base:
  "Strider", "Winged", "Saurian", "Colossus":
   var bulk = {"Strider": 0.8, "Winged": 0.75, "Saurian": 1.15, "Colossus": 1.5}[sp.base] * w
   ball(st, Vector3(0, 0.56, 0), Vector3(0.12 * bulk, 0.18, 0.09 * bulk), t)
   ball(st, Vector3(0, 0.42, 0), Vector3(0.1 * bulk, 0.08, 0.08 * bulk), d)
   limb(st, [Vector3(0, 0.68, 0), head], 0.045 * bulk, 0.04, s)
   for x in [-1, 1]:
    var bend = -0.08 if sp.base in ["Winged", "Saurian"] else 0.05
    limb(st, [Vector3(x * 0.06 * bulk, 0.4, 0), Vector3(x * 0.075 * bulk, 0.21, bend), Vector3(x * 0.075 * bulk, 0.03, -0.01), Vector3(x * 0.08 * bulk, 0.02, 0.08)], 0.045 * bulk, 0.022, s)
    for k in int(sp.arms / 2.0): limb(st, [Vector3(x * 0.11 * bulk, 0.66 - k * 0.09, 0), Vector3(x * (0.19 + 0.03 * k) * bulk, 0.5 - k * 0.07, 0.03), Vector3(x * 0.16 * bulk, 0.38 - k * 0.04, 0.12)], 0.032 * bulk, 0.017, s)
    if sp.base == "Winged":
     for k in 6: limb(st, [Vector3(x * 0.06, 0.68, -0.07), Vector3(x * (0.2 + k * 0.045), 0.9 - k * 0.075, -0.12), Vector3(x * (0.24 + k * 0.05), 0.62 - k * 0.075, -0.13)], 0.014, 0.006, t.lightened(0.05 * k))
   if sp.base == "Saurian": limb(st, [Vector3(0, 0.42, -0.06), Vector3(0, 0.24, -0.2), Vector3(0, 0.08, -0.36), Vector3(0, 0.05, -0.5)], 0.07, 0.012, d)
   if sp.base == "Saurian": skull = Vector3(0.085, 0.085, 0.15)
   if sp.base == "Winged": Stone.rod(st, head + Vector3(0, -0.02, 0.08), head + Vector3(0, -0.045, 0.2), 0.03, 0.003, t, 0, 8)
  "Cephalid":
   head = Vector3(0, 0.66, 0)
   skull = Vector3(0.15 * w, 0.24, 0.16)
   ball(st, Vector3(0, 0.42, 0), Vector3(0.12, 0.08, 0.12), d)
   for k in 8:
    var a = TAU * k / 8.0
    var o = Vector3(sin(a), 0, cos(a))
    limb(st, [Vector3(0, 0.4, 0) + o * 0.07, Vector3(0, 0.3, 0) + o * 0.2, Vector3(0, 0.08, 0) + o * 0.22, Vector3(0, 0.02, 0) + o * (0.32 + 0.05 * (k % 2))], 0.042, 0.012, s if k % 2 else d)
  "Mantid":
   skull = Vector3(0.11, 0.075, 0.08)
   ball(st, Vector3(0, 0.6, 0), Vector3(0.075 * w, 0.17, 0.07), s, 0.15)
   ball(st, Vector3(0, 0.38, -0.16), Vector3(0.1 * w, 0.1, 0.23), d, -0.35)
   limb(st, [Vector3(0, 0.72, 0.02), head], 0.03, 0.028, s)
   for x in [-1, 1]:
    for k in 2: limb(st, [Vector3(x * 0.06, 0.42, -0.04 - k * 0.12), Vector3(x * 0.24, 0.46, -0.05 - k * 0.2), Vector3(x * 0.28, 0.0, 0.0 - k * 0.26)], 0.022, 0.01, s)
    limb(st, [Vector3(x * 0.07, 0.68, 0.03), Vector3(x * 0.15, 0.5, 0.14), Vector3(x * 0.11, 0.7, 0.2), Vector3(x * 0.07, 0.52, 0.24)], 0.026, 0.01, t)
  "Fungal":
   head = Vector3(0, 0.6, 0.0)
   skull = Vector3(0.085, 0.1, 0.085)
   limb(st, [Vector3.ZERO, Vector3(0, 0.25, 0), Vector3(0, 0.55, 0)], 0.11 * w, 0.075, s)
   ball(st, Vector3(0, 0.74, 0), Vector3(0.27 * w, 0.11, 0.27 * w), t)
   for k in 9: ball(st, Vector3(sin(k * 2.4) * 0.16, 0.815 - 0.01 * (k % 3), cos(k * 2.4) * 0.16), Vector3.ONE * 0.026, t.lightened(0.35))
   for x in [-1, 1]: limb(st, [Vector3(x * 0.07, 0.42, 0), Vector3(x * 0.2, 0.34, 0.05), Vector3(x * 0.22, 0.2, 0.12)], 0.026, 0.012, s)
   for k in 6: limb(st, [Vector3(0, 0.05, 0), Vector3(sin(k * 1.05) * 0.17, 0.0, cos(k * 1.05) * 0.17)], 0.04, 0.01, d)
  _:
   head = Vector3(0, 0.6, 0.06)
   skull = Vector3(0.05, 0.07, 0.05)
   for k in 11:
    var a = k * 2.4 + sp.seed
    var lean = 0.05 + 0.028 * k
    Stone.rod(st, Vector3(sin(a) * lean * 0.5, 0, cos(a) * lean * 0.5), Vector3(sin(a) * lean, 0.9 - 0.06 * k, cos(a) * lean), 0.06 * w, 0.004, s.lerp(t, (k % 4) / 4.0).lightened(0.12), 0, 6)
 ball(st, head, skull, s)
 for k in sp.eyes:
  var x = (k - (sp.eyes - 1) / 2.0)
  var span = minf(0.045, 0.15 / sp.eyes)
  var at = head + Vector3(x * span * 1.35, skull.y * (0.18 + 0.12 * (k % 2) * int(sp.eyes > 3)), skull.z * sqrt(maxf(0.1, 1.0 - pow(x * span * 1.35 / skull.x, 2.0))) * 0.93)
  ball(st, at, Vector3.ONE * minf(0.026, span * 0.62), Color.WHITE if sp.base != "Mantid" else sp.eye)
  ball(st, at + Vector3(0, 0, 0.012), Vector3.ONE * minf(0.018, span * 0.42), sp.eye.darkened(0.55))
 match int(sp.crest):
  1: for x in [-1, 1]: limb(st, [head + Vector3(x * 0.05, skull.y * 0.8, 0), head + Vector3(x * 0.1, skull.y + 0.09, -0.02), head + Vector3(x * 0.07, skull.y + 0.17, 0.02)], 0.016, 0.004, t)
  2: for k in 5: Stone.rod(st, head + Vector3(0, skull.y * (0.95 - 0.12 * k), -skull.z * 0.22 * k), head + Vector3(0, skull.y + 0.07 - 0.03 * k, -0.03 - skull.z * 0.42 * k), 0.018, 0.002, t, 0, 6)
  3: for x in [-1, 1]: ball(st, head + Vector3(x * skull.x * 1.1, 0.01, -0.02), Vector3(0.012, 0.07, 0.04), t)
 var m = whole(st)
 m.scale = Vector3(1, sp.tall, 1)
 return m

## A plant of a living world: [0] tree, [1] bush, [2] flower.
static func plant(w, size_ = 0):
 coarse = true
 var out = plant_of(w, size_)
 coarse = false
 return out

## The same world grows other things in other country: each kind of land has its own build of tree and its own leaf.
const LANDS = [["Jungle", "Rainforest", "Mangroves"], ["Forest", "Taiga", "Redwoods"], ["Grassland", "Savannah", "Oasis"], ["Desert", "Beach", "Badlands"], ["Swamp", "Marsh", "Bog", "Tundra"]]
static func land_of(bio):
 for k in LANDS.size(): if bio in LANDS[k]: return k
 return 2
static func strain(w, k, soil):
 var out = w.duplicate()
 out.stem = (w.stem + k) % 4
 out.seed = w.seed + 101 * k
 out.leaf = Color.from_hsv(fposmod(soil.h + 0.09 + 0.05 * k, 1.0), clampf(soil.s + 0.12, 0.3, 0.9), clampf(soil.v * 0.95 + 0.06, 0.25, 0.85))
 out.bloom = Color.from_hsv(fposmod(w.bloom.h + 0.17 * k, 1.0), 0.65, 0.95)
 out.bark = w.bark.lerp(soil, 0.25)
 return out
static func plant_of(w, size_):
 var st = Stone.open()
 var r = RandomNumberGenerator.new()
 r.seed = w.seed + size_
 if size_ == 0:
  match w.stem:
   0:
    limb(st, [Vector3.ZERO, Vector3(0.03, 0.35, 0), Vector3(-0.02, 0.7, 0.02)], 0.06, 0.035, w.bark)
    for k in 7: ball(st, Vector3(sin(k * 2.4) * 0.2, 0.72 + 0.06 * (k % 3), cos(k * 2.4) * 0.2), Vector3(0.19, 0.11, 0.19), w.leaf.lightened(0.05 * (k % 3)))
   1:
    limb(st, [Vector3.ZERO, Vector3(0, 0.5, 0), Vector3(0.04, 0.95, 0)], 0.05, 0.02, w.bark)
    for k in 5: ball(st, Vector3(0.008 * k, 0.32 + 0.15 * k, 0), Vector3(0.28 - 0.045 * k, 0.03, 0.28 - 0.045 * k), w.leaf.lightened(0.06 * k))
   2:
    for k in 9:
     var o = Vector3(sin(k * 2.4), 0, cos(k * 2.4))
     limb(st, [o * 0.03, o * 0.1 + Vector3(0, 0.5, 0), o * 0.28 + Vector3(0, 0.72 + 0.03 * k, 0), o * 0.42 + Vector3(0, 0.55, 0)], 0.032, 0.008, w.leaf if k % 2 else w.leaf.darkened(0.2))
     if k % 3 == 0: ball(st, o * 0.42 + Vector3(0, 0.55, 0), Vector3.ONE * 0.05, w.bloom)
   _:
    limb(st, [Vector3.ZERO, Vector3(0, 0.6, 0)], 0.09, 0.06, w.bark.lightened(0.2))
    ball(st, Vector3(0, 0.68, 0), Vector3(0.33, 0.15, 0.33), w.leaf)
    for k in 8: ball(st, Vector3(sin(k * 2.4) * 0.2, 0.79, cos(k * 2.4) * 0.2), Vector3.ONE * 0.035, w.bloom)
 elif size_ == 1:
  for k in 8: ball(st, Vector3(r.randfn(0, 0.12), 0.08 + r.randf() * 0.1, r.randfn(0, 0.12)), Vector3(0.09, 0.08, 0.09), w.leaf.darkened(r.randf() * 0.25))
  for k in 6: ball(st, Vector3(r.randfn(0, 0.12), 0.2, r.randfn(0, 0.12)), Vector3.ONE * 0.022, w.bloom)
 else:
  limb(st, [Vector3.ZERO, Vector3(0.02, 0.2, 0), Vector3(0, 0.34, 0.03)], 0.016, 0.01, w.leaf)
  for k in 6: ball(st, Vector3(sin(k * 1.05) * 0.06, 0.35, 0.03 + cos(k * 1.05) * 0.06), Vector3(0.045, 0.014, 0.045), w.bloom)
  ball(st, Vector3(0, 0.36, 0.03), Vector3.ONE * 0.03, w.leaf.lightened(0.5))
 return whole(st)

## A beast of a living world, cut from the finest models there are: the body of an animal of this one drawn out on other
## legs and another neck, banded in the colours of its own country, with a crest, horns or a fan along the back.
static func wild_beast(mesh, w):
 var a = mesh.surface_get_arrays(0)
 var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
 var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
 var box: AABB = mesh.get_aabb()
 var r = RandomNumberGenerator.new()
 r.seed = w.seed
 var k = 1.0 / box.end.y
 var leg = r.randf_range(0.8, 1.75)
 var neck = r.randf_range(0.0, 0.85)
 var fat = r.randf_range(0.75, 1.5)
 var hump = r.randf_range(-0.08, 0.2)
 var band = r.randf_range(7.0, 22.0)
 var nose = box.end.z * k
 var ridge = {}
 for i in v.size():
  var p = v[i] * k
  var z = p.z / nose
  var body = smoothstep(0.35, 0.6, p.y) * (1.0 - smoothstep(0.35, 0.75, absf(z)))
  p.x *= 1.0 + (fat - 1.0) * body
  p.y += hump * body * smoothstep(0.4, 0.8, p.y)
  p.y = p.y * leg if p.y < 0.42 else p.y + 0.42 * (leg - 1.0)
  var fore = smoothstep(0.45, 0.95, z) * smoothstep(0.4, 0.7, v[i].y * k)
  p.y += neck * fore
  p.z += 0.12 * neck * fore
  v[i] = p
  if absf(p.x) < 0.09: ridge[int(floorf(z * 8.0))] = maxf(ridge.get(int(floorf(z * 8.0)), 0.0), p.y)
  var light = clampf(c[i].get_luminance() * 1.9, 0.12, 1.25)
  var hue = w.hide.lerp(w.bloom, smoothstep(0.25, 0.6, sin(p.z * band + p.y * 5.0)) * smoothstep(0.35, 0.8, p.y) * 0.75).lerp(w.hide.lightened(0.45), smoothstep(0.1, -0.35, p.y - 0.42 * leg))
  c[i] = Color(hue.r * light, hue.g * light, hue.b * light)
 a[Mesh.ARRAY_VERTEX] = v
 a[Mesh.ARRAY_COLOR] = c
 a[Mesh.ARRAY_NORMAL] = null
 a[Mesh.ARRAY_TANGENT] = null
 a[Mesh.ARRAY_TEX_UV] = null
 a[Mesh.ARRAY_TEX_UV2] = null
 a[Mesh.ARRAY_CUSTOM0] = null
 var st = SurfaceTool.new()
 st.create_from_arrays(a)
 st.generate_normals()
 var out = st.commit()
 st = Stone.open()
 var kind = r.randi() % 4
 for j in range(-5, 6):
  if not ridge.has(j): continue
  var at = Vector3(0, ridge[j] - 0.02, (j + 0.5) / 8.0 * nose)
  match kind:
   0: limb(st, [at, at + Vector3(0, 0.12, -0.03), at + Vector3(0, 0.2, -0.1)], 0.028, 0.004, w.bloom)
   1: ball(st, at + Vector3(0, 0.05, 0), Vector3(0.012, 0.13, 0.07), w.bloom.lerp(w.hide, 0.2 * absi(j % 3)))
   2: for x in [-1, 1]: ball(st, at + Vector3(x * 0.06, 0.0, 0), Vector3(0.035, 0.03, 0.045), w.bloom)
 var brow = Vector3(0, ridge.get(6, ridge.get(5, 1.0)), 0.8 * nose + 0.12 * neck)
 for x in [-1, 1]:
  if kind != 2: limb(st, [brow + Vector3(x * 0.04, -0.04, 0), brow + Vector3(x * 0.16, 0.14, -0.04), brow + Vector3(x * 0.1, 0.3, 0.06)], 0.022, 0.005, w.bloom.lerp(Color("efe4c8"), 0.55))
  ball(st, brow + Vector3(x * 0.055, -0.09, 0.05), Vector3.ONE * 0.016, Color("f4ffd8"))
 st.generate_normals()
 st.commit(out)
 return out

## A grazing beast of a living world, facing +z.
static func beast(w):
 var st = Stone.open()
 var h = w.hide
 ball(st, Vector3(0, 0.34, 0), Vector3(0.13, 0.13, 0.25), h)
 ball(st, Vector3(0, 0.45, 0.02), Vector3(0.09, 0.05, 0.17), h.darkened(0.2))
 var pairs = maxi(1, int(w.legs / 2.0))
 for k in pairs:
  var z = 0.0 if pairs == 1 else lerpf(0.17, -0.17, k / float(pairs - 1))
  for x in [-1, 1]: limb(st, [Vector3(x * 0.08, 0.28, z), Vector3(x * 0.11, 0.15, z + 0.03), Vector3(x * 0.1, 0.0, z)], 0.036, 0.018, h.darkened(0.12))
 var necks = 2 if w.seed % 5 == 0 else 1
 for n in necks:
  var x = (n - (necks - 1) / 2.0) * 0.16
  limb(st, [Vector3(x * 0.5, 0.4, 0.2), Vector3(x, 0.54, 0.32), Vector3(x, 0.58, 0.4)], 0.055, 0.04, h)
  ball(st, Vector3(x, 0.58, 0.43), Vector3(0.05, 0.045, 0.085), h.lightened(0.1))
  for e in [-1, 1]:
   ball(st, Vector3(x + e * 0.042, 0.605, 0.45), Vector3.ONE * 0.012, Color("15100c"))
   limb(st, [Vector3(x + e * 0.03, 0.62, 0.4), Vector3(x + e * 0.1, 0.72, 0.36), Vector3(x + e * 0.08, 0.82, 0.42)], 0.016, 0.004, w.bloom.lerp(Color("e8dcc0"), 0.6))
 limb(st, [Vector3(0, 0.38, -0.23), Vector3(0, 0.34, -0.36), Vector3(0, 0.2, -0.42)], 0.03, 0.008, h)
 return whole(st)
