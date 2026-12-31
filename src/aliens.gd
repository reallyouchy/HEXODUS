extends RefCounted
## Life that is not ours. Each living world among the stars has a look of its own, drawn from the world seed and its
## star's name: leaf, soil and sea, plants and beasts put together from a few pieces, and goods that stand beside our
## own as something new. Where a people arose there, their bodies are put together the same way from an older plan.
const Kindred = preload("res://src/kindred.gd")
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
 ["a24a86", "d07fae", "c8e86a", "452b42", "3a3f7a", "e2c2c8", "685068", "f0b8e0", "a8688f"],  # magenta and lime
 ["2c5f86", "63a6b8", "ffd36e", "2b3340", "6a2f4a", "e6d9c2", "59606e", "ffd9b0", "6f8fa6"],  # blue leaf and gold over a wine-dark sea
 ["b8472f", "e58a5a", "f7e6b0", "3b2624", "1f5e6e", "f0cfa0", "8a5f50", "ffb48f", "c27a58"],  # ember and cream
 ["4a7a3a", "93b86a", "d76ae0", "3a3428", "2b4f8a", "e4d6a8", "6a6f5c", "bfe0ff", "86985e"],  # true green, orchid and a blue sea
 ["5a2f6a", "8f5fa8", "7af0a0", "30243a", "5a7a3a", "cbb7d6", "5c4f6c", "e0c8ff", "7c5f90"],  # violet and mint over a green sea
 ["c98a2a", "e8bf62", "3fb6c9", "513a22", "7a3a3a", "f2ddb0", "94785a", "ffe0b0", "b98f56"],  # amber and cyan over a red sea
 ["37424f", "6a7c8a", "ff6a4a", "22262c", "152a30", "a8b0b4", "4c5258", "9fc0c8", "5c6a74"],  # basalt and coral red
 ["d98fa0", "f0c0b8", "7a5ad0", "6a4a50", "3f9aa8", "f6e4da", "a08088", "ffe6ee", "d0a0a6"],  # shell pink and iris
 ["6f7f2f", "aab552", "ff9a3a", "3f3a22", "245a4a", "e0d08a", "75704a", "e8f0b0", "8f8f4a"],  # moss and tangerine
 ["7a4a5c", "b98a78", "9fe0d8", "3c2c34", "2a4e66", "dcc8b0", "6e6066", "c8dcf0", "94747a"],  # heather and dun under a cool sky
 ["3e5c50", "87a08a", "f3e27a", "332f2c", "20424e", "c8bfa8", "5e625e", "d8e8e0", "74887c"],  # spruce and primrose
 ["8c7450", "c2ac7c", "7a8cf0", "4a3c2e", "2c6058", "e6d8b8", "80746a", "dfe2ea", "a08c6c"],  # straw and cornflower
 ["4c4c74", "7f8aa8", "ffb070", "2e2a3a", "24584e", "c6bcc0", "5a5866", "f0c8b0", "70708c"],  # slate blue and apricot at dusk
 ["94505a", "c49a8e", "6ac8a0", "46302f", "30506e", "e2cdb8", "77625e", "cfe6e8", "a07a74"],  # brick rose and jade
 ["5c7468", "a4b8a0", "e07ab0", "38403c", "4a3a66", "d6cfc0", "6a7270", "e4d4ec", "84948a"],  # sage and orchid over a violet sea
 ["a87c3c", "d4b478", "d85a5a", "4e3a28", "1e4a50", "ecdcb4", "8a745c", "c8dce8", "ac9068"],  # wheat and poppy
 ["34606c", "7aa49c", "f8c8d8", "2e363a", "5c3c34", "ded0bc", "606a6e", "ffdcc0", "749094"],  # teal and blush over a rust sea
 ["6c5a8a", "a496b8", "f0e8a0", "38324a", "2e6a74", "d8cce0", "68627a", "c0e8e0", "8a80a0"],  # lavender and cream
 ["585c3c", "98986a", "68b8f0", "34321f", "3c3c62", "d2c8a0", "6c6a56", "f0dcc0", "80805c"]]  # drab moss and sky blue

## What the ground of a world is made of, whatever grows on it: its look close by, and what its woods, open country,
## dry country, wet country and cold country are called there. art/terrain.gdshader and planet.gd know each by its number.
const GROUNDS = [["Velvet", "feather woods", "velvet plains", "rust flats", "ink fens", "pale moors"], ["Pillar stone", "pillar groves", "cobble plains", "stone pavements", "mirror bogs", "frost columns"],
 ["Terraces", "step groves", "terraced downs", "layer deserts", "sill marshes", "shelf tundra"], ["Lit seams", "lamp woods", "ember plains", "cracked glass", "shining mires", "aurora heath"],
 ["Old reef", "coral woods", "polyp plains", "shell deserts", "brine gardens", "bleached reef"], ["Threaded soil", "cap forests", "ring meadows", "spore dunes", "rot gardens", "lichen barrens"],
 ["Combed sand", "plume woods", "striped plains", "singing dunes", "silt fens", "wind moors"], ["Pillow moss", "moss-head woods", "pillow meadows", "blister flats", "sponge bogs", "cushion heath"],
 ["Crystal crust", "shard groves", "facet plains", "salt mirrors", "gel marshes", "frost needles"], ["Marbled clay", "banner woods", "marbled plains", "painted deserts", "oil-sheen marsh", "streaked ice"]]
const FOLDS = {"Jungle": 0, "Rainforest": 0, "Forest": 0, "Taiga": 0, "Mangroves": 0, "Redwoods": 0, "Grassland": 1, "Savannah": 1, "Oasis": 1, "Desert": 2, "Beach": 2, "Badlands": 2, "Swamp": 3, "Marsh": 3, "Bog": 3, "Wetland": 3, "Tundra": 4, "Ice": 4, "Ice sheet": 4, "Glacier": 4}
static func country(w, bio): return GROUNDS[w.ground][FOLDS[bio] + 1] if FOLDS.has(bio) else bio.to_lower()
## What fills the seas: [name, how milky, how much it shines at its edges, how like a mirror, how dark].
const WATERS = [["clear water", 0.0, 0.0, 0.0, 0.0], ["milk-white water", 0.75, 0.0, 0.0, 0.0], ["living light in the water", 0.1, 1.0, 0.0, 0.15], ["ink-dark water", 0.0, 0.15, 0.25, 0.7], ["quicksilver sheen", 0.15, 0.0, 1.0, 0.1], ["algal bloom", 0.4, 0.3, 0.0, 0.0]]
## What hangs in the air: [name, share of the sky under cloud, haze, how strongly it colours the light].
const AIRS = [["thin clear air", 0.18, 0.5, 0.55], ["mild air", 0.45, 1.0, 0.8], ["high haze", 0.3, 1.7, 1.0], ["heavy cloud", 0.8, 1.3, 0.9], ["golden dust", 0.25, 2.0, 1.15], ["torn cloud", 0.6, 0.8, 0.7], ["pearl mist", 0.5, 1.8, 0.6], ["high thin ribbons of cloud", 0.28, 0.7, 0.75], ["washed air after rain", 0.62, 0.6, 0.45]]
## Colours and shapes of all that lives around one star. Every world has one scheme, turned a little its own way.
static func wild(sim, name):
 var r = rng(sim, name, "wild")
 var pick = r.randi() % SCHEMES.size()
 var row = SCHEMES[pick].map(func(c): return Color(c))
 var turn = r.randf_range(-0.035, 0.035)
 var deep = r.randf_range(0.9, 1.12)
 for k in row.size(): row[k] = Color.from_hsv(fposmod(row[k].h + turn, 1.0), clampf(row[k].s * deep, 0.0, 0.85 if k in [2, 4] else 0.6), clampf(row[k].v * r.randf_range(0.93, 1.07), 0.0, 0.96))
 var out = {"leaf": row[0], "leaf2": row[1], "bloom": row[2], "bark": row[3], "sea": row[4], "sand": row[5], "rock": row[6], "air": row[7], "hide": row[8], "seed": r.randi() % 100000}
 var e = rng(sim, name, "make")
 out.ground = e.randi() % GROUNDS.size()
 out.water = e.randi() % WATERS.size()
 out.sky = e.randi() % AIRS.size()
 # On about half of the worlds the dry and open country is of another family of colours than the woods.
 var other = SCHEMES[(pick + 1 + e.randi() % (SCHEMES.size() - 1)) % SCHEMES.size()].map(func(c): return Color(c))
 var two = e.randf() < 0.55
 out.open = other[1] if two else out.leaf2
 out.dust = other[5].lerp(other[6], 0.35) if two else out.sand
 out.bloom2 = other[2] if two else out.bloom.lerp(out.leaf2, 0.4)
 out.stage = stage(sim, name, e)
 rich(sim, name, out, pick)
 return out

## A world with every kind of country has colours for each of them, as Earth does: its wet lands, its cold lands and its
## grass are of other families than its woods, chosen as far from one another as the painter's schemes allow.
static func rich(sim, name, out, pick):
 var n = sim.nature_of(sim.p, name)
 out.whole = "Garden" in n.get("climes", [])
 var r = rng(sim, name, "rich")
 var used = [out.leaf.h]
 var far = func(c): return used.reduce(func(m, h): return minf(m, absf(angle_difference(c.h * TAU, h * TAU))), 9.0) * (0.35 + c.s)
 var take = func(k):
  var best = null
  for j in 7:
   var c = Color(SCHEMES[(pick + 1 + r.randi() % (SCHEMES.size() - 1)) % SCHEMES.size()][k])
   if best == null or far.call(c) > far.call(best): best = c
  used.append(best.h)
  return best
 out.grass = take.call(1) if out.whole else out.open
 out.fen = take.call(0) if out.whole else out.leaf
 out.cold = take.call(1).lerp(out.air, 0.25) if out.whole else out.open
 if out.whole:
  out.open = out.grass
  out.dust = Color(SCHEMES[(pick + 3 + r.randi() % 20) % SCHEMES.size()][5]).lerp(take.call(1), 0.3)

## How far life has come here, 0 to 4, as Kindred.AGES tells it. It moves on by itself, one age in some two hundred turns.
static func stage(sim, name, r):
 var from = [0, 1, 1, 2, 2, 2, 3, 3][r.randi() % 8]
 if of(sim, sim.star_of(name)): return 4
 return mini(3, from + int((sim.turn + r.randi() % 200) / 200))

## Every kind of country on a living world, mixed from the few colours of its scheme: [from, to, how far, how bright].
const LIE = {"Jungle": ["leaf", "leaf2", 0.0, 0.72], "Rainforest": ["leaf", "leaf2", 0.1, 0.68], "Forest": ["leaf", "leaf2", 0.22, 0.86], "Grassland": ["leaf", "open", 0.72, 1.0], "Savannah": ["open", "dust", 0.42, 1.0],
 "Desert": ["dust", "open", 0.1, 1.0], "Taiga": ["leaf", "rock", 0.35, 0.78], "Tundra": ["open", "rock", 0.55, 1.05], "Swamp": ["leaf", "bark", 0.42, 0.8], "Marsh": ["leaf2", "bark", 0.34, 0.85], "Bog": ["leaf", "bark", 0.58, 0.85],
 "Wetland": ["leaf2", "sea", 0.3, 0.9], "Mangroves": ["leaf", "sea", 0.25, 0.85], "Mountains": ["rock", "sand", 0.16, 1.0], "Volcano": ["rock", "bark", 0.65, 0.65], "Beach": ["sand", "sand", 0.0, 1.06], "Oasis": ["leaf", "leaf2", 0.4, 1.1]}
## The same on a world that has every kind of country.
const WHOLE = {"Jungle": ["leaf", "leaf", 0.0, 0.8], "Rainforest": ["leaf", "fen", 0.3, 0.74], "Forest": ["leaf2", "leaf", 0.4, 0.95], "Grassland": ["grass", "leaf2", 0.2, 1.05], "Savannah": ["dust", "grass", 0.45, 1.05],
 "Desert": ["dust", "sand", 0.3, 1.05], "Taiga": ["cold", "leaf", 0.3, 0.85], "Tundra": ["cold", "sand", 0.3, 1.1], "Swamp": ["fen", "bark", 0.25, 0.85], "Marsh": ["fen", "grass", 0.35, 0.95], "Bog": ["fen", "cold", 0.4, 0.85], "Wetland": ["fen", "sea", 0.25, 0.95]}
const HOME = preload("res://src/planet.gd").PALETTE
static func palette(w, bios):
 var out = {}
 # The banks of its rivers through dry country and the woods that stand in its shallows are coloured by it too.
 for b in bios + ["Oasis", "Mangroves"].filter(func(k): return k not in bios):
  if b in ["Ice", "Ice sheet", "Glacier", "Sea ice"]: out[b] = Color("e6edf2").lerp(w.air, 0.16)
  else:
   var e = WHOLE[b] if w.get("whole", false) and WHOLE.has(b) else LIE.get(b, ["leaf2", "sand", 0.3, 1.0])
   var c = w[e[0]].lerp(w[e[1]], e[2])
   # As light or dark as that country is at home, so that the same sun falls on it in the same way.
   var home = Color(HOME.get(b, "8a8a66")).srgb_to_linear().get_luminance()
   var lin = c.srgb_to_linear()
   lin *= lerpf(home, lin.get_luminance(), 0.25) * e[3] / maxf(0.01, lin.get_luminance())
   c = Color(minf(lin.r, 1.0), minf(lin.g, 1.0), minf(lin.b, 1.0)).linear_to_srgb()
   out[b] = Color.from_hsv(c.h, clampf(c.s * 1.3, 0.34 if b != "Tundra" else 0.2, 0.68) if w.get("whole", false) else minf(c.s * 1.12, 0.58), c.v)
 for b in ["Coral reef", "Reef"]: out[b] = w.bloom
 out.Sea = Color.from_hsv(w.sea.h, clampf(w.sea.s, 0.4, 0.7), w.sea.v * 0.95)
 # Shallows are the same water with light in it, with a little of the sand below.
 out.Shoal = Color.from_hsv(fposmod(w.sea.h - 0.03, 1.0), clampf(w.sea.s * 0.8, 0.3, 0.52), clampf(w.sea.v * 1.5, 0.45, 0.68)).lerp(w.sand, 0.1)
 # Wet earth at the edge of its waters, and the sand of its shores.
 out.Bank = Color.from_hsv(w.open.h, minf(w.open.s, 0.45), 0.42).lerp(w.bark, 0.45)
 out.Strand = w.sand.lerp(w.open, 0.38).lerp(w.rock, 0.12)
 out.Air = w.air
 out.Glow = w.bloom
 out.Haze = AIRS[w.sky][2]
 out.Tint = AIRS[w.sky][3]
 # What the ground shader mixes into every country, beside the colour of the country itself.
 out.Tones = [w.leaf, w.open, w.bloom2, w.rock.lerp(w.bark, 0.3)].map(func(c): return Color.from_hsv(c.h, minf(c.s * (1.2 if w.get("whole", false) else 1.0), 0.6 if w.get("whole", false) else 0.5), c.v))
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
  paint.set_shader_parameter("strange", 1.0)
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

## The tree that stands on this world where another kind stands at home. Numbers from TREES on are put together from parts,
## and from DAWN on they are the low things that came before trees.
const DAWN = 100000
static func tree_of(w, kind):
 var h = absi(hash([int(w.seed), kind]))
 if w.stage == 0: return DAWN + h % Kindred.DAWNS
 return h / 7 % TREES if h % 5 == 0 else TREES + h % 9000
## The same trees as the woods of home: the shader of the woods gives them the colours of the soil and season.
static var groves = {}
static func grove(n, young = false):
 var key = [n, young]
 if not groves.has(key):
  var a = Color("5c8a3c")
  var b = Color("a8c25a")
  var c = Color("6b4a33")
  if n >= DAWN: groves[key] = Kindred.dawn(n - DAWN, a, b, c, 40.0, 0.62)
  elif n >= TREES: groves[key] = Kindred.flora(n, a, b, c, 40.0, 0.62 if young else 1.0, 1.35)
  else: groves[key] = dress("Xeno %d" % n, a, b, c, 40.0, 0.62 if young else 1.0)
 return groves[key]

## A colour that stands out from the ground it is seen on, and is never so dark that its shapes are lost.
static func apart(c, soil):
 var v = clampf(c.v, 0.6, 0.95)
 if absf(v - soil.v) < 0.16 and absf(angle_difference(c.h * TAU, soil.h * TAU)) < 0.7: v = 0.95 if soil.v < 0.7 else 0.55
 return Color.from_hsv(c.h, clampf(c.s * 1.1, 0.3, 0.8), v)
## What the ground of each of the LANDS is coloured like.
static func soil(w, k): return [w.leaf, w.leaf2 if w.get("whole", false) else w.leaf, w.open, w.dust, w.leaf2][k]

## A tuft of the small things that grow between the great ones: fronds, bulbs and cups of several sorts, close together.
static func tuft(w, k, n):
 var r = RandomNumberGenerator.new()
 r.seed = hash([int(w.seed), "tuft", k, n])
 var j = Kindred.Joiner.new()
 var under = soil(w, k)
 var sorts = [r.randi() % Kindred.DAWNS, r.randi() % Kindred.DAWNS, r.randi() % Kindred.CROWNS]
 for q in 7:
  var far = sqrt(q / 7.0) * 0.95
  var way = q * 2.4 + r.randf() * 0.5
  var size = lerpf(0.62, 0.3, q / 6.0) * r.randf_range(0.8, 1.2)
  var leaf = apart([w.leaf, w.leaf2, w.open][(q + n) % 3], under)
  var bloom = [w.bloom, w.bloom2][(q + k) % 2]
  var at = Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(size, size * r.randf_range(0.8, 1.5), size)), Vector3(cos(way) * far, 0.0, sin(way) * far))
  var s = sorts[q % 3]
  j.add(Kindred.piece(("Crown %d" if q % 3 == 2 else "Dawn %d") % s), at, Kindred.tones(leaf, bloom, w.bark.lightened(0.3)))
 return j.mesh([0.1, 0.085, 0.07, 0.06, 0.085][k])

## A giant among the plants of a kind of country, or a flower of it.
static func plant(w, k, flower = false):
 var leaf = w.leaf.lerp(w.leaf2, fposmod(0.23 * k + 0.31 * (w.seed % 7), 1.0))
 leaf = apart(leaf, soil(w, k))
 var h = absi(hash([int(w.seed), k, flower]))
 if w.stage == 0: return Kindred.dawn(h, leaf, w.bloom, w.bark.lightened(0.2), -1.0, 0.09 if flower else 0.17)
 if flower: return dress("Bloom %d" % (h % BLOOMS), leaf.lightened(0.08), w.bloom, w.bloom.lerp(Color("fff4d8"), 0.6), -1.0, 0.08) if h % 2 else Kindred.dawn(h / 2, leaf.lightened(0.05), w.bloom2, w.bark.lightened(0.25), -1.0, 0.075)
 var size = 0.15 if w.stage == 1 else 0.24
 if h % 4 == 0: return dress("Xeno %d" % (h / 4 % TREES), leaf, w.bloom, w.bark.lightened(0.12), -1.0, size)
 return Kindred.flora(h % 9000, leaf, w.bloom, w.bark.lightened(0.12), -1.0, size, 1.25)

## The beasts of one kind of country as [what it is called, model, size], each in a coat that suits its ground. They are
## of the lines of this world, at the steps life has reached, and from the age of giants on one of the great old kinds too.
static func herd(w, k):
 var out = []
 if w.stage == 0: return out
 var r = RandomNumberGenerator.new()
 r.seed = w.seed + 41 * k
 var coat = func(j):
  var hide = [w.hide, w.hide.lerp(w.leaf2, 0.55), w.rock.lerp(w.hide, 0.4).lightened(0.1), w.bark.lerp(w.sand, 0.45)][(j + k) % 4]
  var mark = [w.bloom, w.leaf.darkened(0.25), w.bark, w.bloom2, w.bloom.lerp(w.sand, 0.4)][r.randi() % 5]
  return [apart(hide, soil(w, k)), mark if absf(mark.v - hide.v) > 0.12 else mark.lightened(0.35), w.sand.lightened(0.15)]
 for j in 3:
  var n = (k * 2 + j) % 9
  # Cousins live side by side: most are of the newest step, some still of the one before.
  var s = clampi([1, 1, 2, 3, 3][w.stage] - (1 if (n + k) % 3 == 0 else 0), 0, 3)
  var g = Kindred.step(Kindred.line(w.seed, n), s)
  var c = coat.call(j)
  out.append([Kindred.title(w.seed, n, s), Kindred.beast(g, c[0], c[1], c[2]), Kindred.bulk(g)])
 if w.stage > 1:
  var name = RANGE[k][r.randi() % RANGE[k].size()]
  var c = coat.call(3)
  out.append([name, dress(name, c[0], c[1], c[2]), LARGE.get(name, 0.28)])
 return out

## What a visitor would write down about this world.
static func notes(w):
 var out = [Kindred.AGES[w.stage][0], GROUNDS[w.ground][0] + " underfoot", WATERS[w.water][0].left(1).to_upper() + WATERS[w.water][0].substr(1), AIRS[w.sky][0].left(1).to_upper() + AIRS[w.sky][0].substr(1)]
 return out
