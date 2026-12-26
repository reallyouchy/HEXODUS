extends RefCounted
## Life that is not ours. Each living world among the stars has a look of its own, drawn from the world seed and its
## star's name: leaf, soil and sea, plants and beasts put together from a few pieces, and goods that stand beside our
## own as something new. Where a people arose there, their bodies are put together the same way from an older plan.
const BASES = ["Strider", "Winged", "Cephalid", "Mantid", "Saurian", "Fungal", "Crystalline", "Colossus"]
const TRAITS = {"Strider": "tall walkers with long limbs", "Winged": "light-boned fliers of high places", "Cephalid": "many-armed swimmers who learned the shore", "Mantid": "armored builders with folded arms",
 "Saurian": "heavy, patient and long-lived", "Fungal": "one mind in many bodies", "Crystalline": "slow growths that think in light", "Colossus": "giants from a heavy world",
 "Radial": "fivefold bodies that face every way at once", "Myriapod": "long-backed diggers with a hundred hands", "Floater": "drifters of the high clouds, light as breath", "Swarm": "small bodies past counting that agree to be someone", "Machine": "made minds that outlived their makers", "Rooted": "slow walking wood that remembers centuries", "Shelled": "travellers who carry their houses", "Serpent": "coiled and hooded, patient in all things"}
## What a living world sends home, each the like of something on Earth: [name, what it is like, kind of biome]
const GOODS = [["cattle", "Cattle", "grassland"], ["spice", "Spices", "jungle"], ["sweetener", "Sugar", "savannah"], ["silk", "Silk", "forest"], ["incense", "Incense", "desert"], ["furs", "Furs", "tundra"],
 ["pearls", "Pearls", "reef"], ["wine", "Wine", "hills"], ["amber", "Amber", "taiga"], ["dyes", "Dyes", "coast"], ["ivory", "Ivory", "plains"], ["cocoa", "Cocoa", "rainforest"]]

static func rng(sim, name, salt = ""):
 var r = RandomNumberGenerator.new()
 r.seed = hash([sim.world.world_seed, name, salt])
 return r

## Colours that belong together, as a painter would lay them out: leaf, a second leaf, blossom, bark, sea, sand, rock, air, hide.
const SCHEMES = [
 ["6e4a7e", "a8708a", "f2b84b", "4b3a44", "2f5f73", "d8b79a", "6a5a68", "e8b6c8", "8d6f86"],  # plum woods, amber blossom, teal sea
 ["b5533c", "d98e4e", "5fd0c5", "4a2f2a", "24505c", "e2bd8e", "7a5a4c", "f2c79a", "a4694c"],  # rust and turquoise
 ["2f7f7a", "6fae8e", "f07f6a", "3b4540", "35466f", "d9cfae", "56656a", "a9dfe0", "7d9a8c"],  # sea green and coral
 ["c7a93e", "e0cf7c", "a566c4", "5c4a2c", "4a4a86", "efdfb4", "857656", "f5e4a6", "b39a5a"],  # gold and violet
 ["3d4f8c", "6f88bd", "f5a3c0", "383a4e", "1f3a5a", "c9c4d2", "565c74", "b3c4f5", "6d7ba3"],  # indigo and rose
 ["9c3f5a", "cf7480", "e9d66b", "43292f", "3c5a5a", "dfc0ae", "6e4f55", "f3b4ac", "a65f63"],  # crimson and straw
 ["7d8f4a", "b4b86a", "e86f8d", "4d4633", "2c6a78", "dccf9f", "6c6a58", "d5e3b8", "94875c"],  # olive and pink
 ["55506a", "8c86a0", "6ff0d0", "2e2c38", "2a3248", "a9a3b0", "4a4754", "b7b1d8", "6a647c"],  # ash violet with lit teal
 ["d9d2c0", "bcae98", "e2643f", "6b5a4c", "3f7f8c", "efe6d4", "8f867a", "dfeef0", "b7a68c"],  # bone and vermilion
 ["1f6b4f", "4f9e6a", "ffb35c", "3a3028", "5a3f6e", "cdbb95", "4f5a50", "bfe6c4", "5f8468"],  # deep jade and orange over a violet sea
 ["8a5a34", "bd8a4c", "8fd6f0", "432f22", "2f5d50", "e3cba0", "6d5644", "f0d3a6", "946a45"],  # copper and pale blue
 ["a24a86", "d07fae", "c8e86a", "452b42", "3a3f7a", "e2c2c8", "685068", "f0b8e0", "a8688f"]]  # magenta and lime
## Colours and shapes of all that lives around one star. Every world has one scheme, turned a little its own way.
static func wild(sim, name):
 var r = rng(sim, name, "wild")
 var row = SCHEMES[r.randi() % SCHEMES.size()].map(func(c): return Color(c))
 var turn = r.randf_range(-0.035, 0.035)
 var deep = r.randf_range(0.9, 1.12)
 for k in row.size(): row[k] = Color.from_hsv(fposmod(row[k].h + turn, 1.0), clampf(row[k].s * deep, 0.0, 0.85), clampf(row[k].v * r.randf_range(0.93, 1.07), 0.0, 0.96))
 return {"leaf": row[0], "leaf2": row[1], "bloom": row[2], "bark": row[3], "sea": row[4], "sand": row[5], "rock": row[6], "air": row[7], "hide": row[8], "seed": r.randi() % 100000}

## Every kind of country on a living world, mixed from the few colours of its scheme: [from, to, how far, how bright].
const LIE = {"Jungle": ["leaf", "leaf2", 0.0, 0.72], "Rainforest": ["leaf", "leaf2", 0.1, 0.68], "Forest": ["leaf", "leaf2", 0.22, 0.86], "Grassland": ["leaf", "leaf2", 0.72, 1.0], "Savannah": ["leaf2", "sand", 0.42, 1.0],
 "Desert": ["sand", "leaf2", 0.1, 1.0], "Taiga": ["leaf", "rock", 0.35, 0.78], "Tundra": ["leaf2", "rock", 0.55, 1.05], "Swamp": ["leaf", "bark", 0.42, 0.8], "Marsh": ["leaf2", "bark", 0.34, 0.85], "Bog": ["leaf", "bark", 0.58, 0.85],
 "Wetland": ["leaf2", "sea", 0.3, 0.9], "Mangroves": ["leaf", "sea", 0.25, 0.85], "Mountains": ["rock", "sand", 0.16, 1.0], "Volcano": ["rock", "bark", 0.65, 0.65], "Beach": ["sand", "sand", 0.0, 1.06], "Oasis": ["leaf", "leaf2", 0.4, 1.1]}
const HOME = preload("res://src/planet.gd").PALETTE
static func palette(w, bios):
 var out = {}
 for b in bios:
  if b in ["Ice", "Ice sheet", "Glacier", "Sea ice"]: out[b] = Color("e6edf2").lerp(w.air, 0.16)
  else:
   var e = LIE.get(b, ["leaf2", "sand", 0.3, 1.0])
   var c = w[e[0]].lerp(w[e[1]], e[2])
   # As light or dark as that country is at home, so that the same sun falls on it in the same way.
   var home = Color(HOME.get(b, "8a8a66")).srgb_to_linear().get_luminance()
   var lin = c.srgb_to_linear()
   lin *= lerpf(home, lin.get_luminance(), 0.25) * e[3] / maxf(0.01, lin.get_luminance())
   c = Color(minf(lin.r, 1.0), minf(lin.g, 1.0), minf(lin.b, 1.0)).linear_to_srgb()
   out[b] = Color.from_hsv(c.h, minf(c.s, 0.56), c.v)
 for b in ["Coral reef", "Reef"]: out[b] = w.bloom
 out.Sea = w.sea
 out.Shoal = w.sea.lerp(w.sand, 0.3).lightened(0.12)
 out.Air = w.air
 out.Glow = w.bloom
 out.Haze = 0.7 + 0.2 * (w.seed % 6)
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
 if q.has("base"): base = q.base
 var h = r.randf()
 return {"base": base, "skin": Color.from_hsv(h, r.randf_range(0.22, 0.5), r.randf_range(0.42, 0.74)), "trim": Color.from_hsv(fposmod(h + r.randf_range(0.36, 0.62), 1.0), r.randf_range(0.42, 0.66), r.randf_range(0.4, 0.68)), "bone": Color.from_hsv(r.randf_range(0.07, 0.15), r.randf_range(0.12, 0.45), r.randf_range(0.74, 0.92)), "eyes": [1, 2, 2, 3, 4, 6][r.randi() % 6], "arms": [2, 2, 4, 6][r.randi() % 4], "crest": r.randi() % 4,
  "tall": r.randf_range(0.85, 1.2), "wide": r.randf_range(0.85, 1.25), "eye": Color.from_hsv(r.randf(), 0.7, 1.0), "seed": r.randi() % 1000}

## How far a people has come. They set out at different times, and walk on while we do.
static func age(sim, q): return clampi(int(q.get("age", 8) + sim.turn * q.get("pace", 0.0)), 0, sim.AGES.size() - 1)
static func starfaring(sim, q): return age(sim, q) >= 12
static func radio(sim, q): return age(sim, q) >= 10

## The people who live around this star, if it is anyone's home.
static func of(sim, name):
 for q in sim.galaxy.polities: if q.has("home") and sim.galaxy.systems[q.home].name == name: return q
 return null

# ---- bodies

## The models of tools/aliens.py. Their red, green and blue are shares of three colours, given by the world they live on.
const BEASTS = ["Stilt", "Sailback", "Domeback", "Drifter", "Bounder", "Reaper", "Bearer", "Starwalker", "Vane", "Tuft", "Ribbonworm", "Glider"]
## What lives where: the open country, woods and wetlands each suit some of them better.
const RANGE = [["Reaper", "Drifter", "Starwalker", "Ribbonworm", "Glider", "Vane"], ["Stilt", "Tuft", "Reaper", "Vane", "Bearer", "Drifter"], ["Bearer", "Bounder", "Stilt", "Sailback", "Tuft", "Vane"], ["Sailback", "Domeback", "Ribbonworm", "Starwalker", "Bounder"], ["Glider", "Domeback", "Drifter", "Tuft", "Ribbonworm"]]
const LARGE = {"Bearer": 0.5, "Stilt": 0.4, "Glider": 0.34, "Drifter": 0.34, "Vane": 0.34, "Reaper": 0.32, "Tuft": 0.22}
const TREES = 12
const BLOOMS = 4
static var shapes = {}
static func shape(k):
 if shapes.is_empty():
  var scene = preload("res://art/aliens.glb").instantiate()
  for m in scene.get_children(): if m is MeshInstance3D: shapes[str(m.name).replace("_", " ")] = m.mesh
  scene.free()
  scene = preload("res://art/peoples.glb").instantiate()
  for m in scene.get_children(): if m is MeshInstance3D: shapes[str(m.name).replace("_", " ")] = m.mesh
  scene.free()
 return shapes[k]

## A model in the colours of its world. With `code` set, every surface takes that one instead of its own.
static func dress(k, a, b, c, code = -1.0, size = 1.0):
 var rows = shape(k).surface_get_arrays(0)
 var cols: PackedColorArray = rows[Mesh.ARRAY_COLOR]
 var la = a.srgb_to_linear()
 var lb = b.srgb_to_linear()
 var lc = c.srgb_to_linear()
 for i in cols.size():
  var q = cols[i]
  var v = la * q.r + lb * q.g + lc * q.b
  cols[i] = Color(minf(v.r, 1.0), minf(v.g, 1.0), minf(v.b, 1.0), 1.0)
 rows[Mesh.ARRAY_COLOR] = cols
 if code >= 0.0:
  var uv: PackedVector2Array = rows[Mesh.ARRAY_TEX_UV]
  for i in uv.size(): uv[i].x = code
  rows[Mesh.ARRAY_TEX_UV] = uv
 if size != 1.0:
  var at: PackedVector3Array = rows[Mesh.ARRAY_VERTEX]
  for i in at.size(): at[i] *= size
  rows[Mesh.ARRAY_VERTEX] = at
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, rows)
 return out

## One of a people, about one unit tall, facing +z, in the light and paint of everything else that lives.
static var paint
static func figure(sp):
 if paint == null:
  paint = ShaderMaterial.new()
  paint.shader = preload("res://art/works.gdshader")
  paint.set_shader_parameter("lone", 1.0)
  paint.set_shader_parameter("gait", 0.0)
 var m = MeshInstance3D.new()
 m.mesh = dress("Folk " + sp.base, sp.skin, sp.trim, sp.get("bone", Color("d9c48f")))
 m.material_override = paint
 m.scale = Vector3(lerpf(1.0, sp.wide, 0.5), sp.tall, lerpf(1.0, sp.wide, 0.5)) / 0.06
 return m

## The same world grows other things in other country: each kind of land has its own trees, flowers and beasts.
const LANDS = [["Jungle", "Rainforest", "Mangroves"], ["Forest", "Taiga", "Redwoods"], ["Grassland", "Savannah", "Oasis"], ["Desert", "Beach", "Badlands"], ["Swamp", "Marsh", "Bog", "Tundra"]]
static func land_of(bio):
 for k in LANDS.size(): if bio in LANDS[k]: return k
 return 2

## The tree that stands on this world where another kind stands at home.
static func tree_of(w, kind): return (int(w.seed) + absi(hash(kind)) % 5 * 5) % TREES
## The same trees as the woods of home: the shader of the woods gives them the colours of the soil and season.
static var groves = {}
static func grove(n):
 if not groves.has(n): groves[n] = dress("Xeno %d" % n, Color("5c8a3c"), Color("a8c25a"), Color("6b4a33"), 40.0)
 return groves[n]

## A giant among the plants of a kind of country, or a flower of it.
static func plant(w, k, flower = false):
 var leaf = w.leaf.lerp(w.leaf2, fposmod(0.23 * k + 0.31 * (w.seed % 7), 1.0))
 if flower: return dress("Bloom %d" % ((w.seed + k) % BLOOMS), leaf.lightened(0.08), w.bloom, w.bloom.lerp(Color("fff4d8"), 0.6), -1.0, 0.08)
 return dress("Xeno %d" % ((w.seed + 5 * k + 3) % TREES), leaf, w.bloom, w.bark.lightened(0.12), -1.0, 0.24)

## The beasts of one kind of country: their names, and each in a coat that suits its ground.
static func herd(w, k):
 var bag = RANGE[k].duplicate()
 var r = RandomNumberGenerator.new()
 r.seed = w.seed + 41 * k
 var out = []
 for j in 3:
  var name = bag.pop_at(r.randi() % bag.size())
  var hide = [w.hide, w.hide.lerp(w.leaf2, 0.55), w.rock.lerp(w.hide, 0.4).lightened(0.1)][(j + k) % 3]
  var mark = [w.bloom, w.leaf.darkened(0.25), w.bark, w.bloom.lerp(w.sand, 0.4)][r.randi() % 4]
  out.append([name, dress(name, hide, mark, w.sand.lightened(0.15))])
 return out
