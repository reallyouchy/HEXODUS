extends RefCounted
## Small things that live in the wild and do nothing in play: one or two that belong to each natural wonder and nowhere else, and
## a few rare ones in every kind of country, on about one tile in nine. They are sown with the woods: laid once, drawn only
## near the camera, fewer on lower settings, and gone from any ground that is built on. Where nature fails they thin out with it
## (woodland.gdshader). UV.x tells that shader what a mesh is: 76 a creature, 77 a file of ants on the move, 78 on the wing.
const Stones = preload("res://src/stones.gd")
## Creatures: [length, height of the back, girth, head, neck forward, neck up, tail, tail up, leg, back colour, belly colour, size].
const BEASTS = {
 "Tortoise": [0.62, 0.3, 0.3, 0.1, 0.2, 0.1, 0.06, -0.03, 0.075, "8a8062", "b8ab82", 1.15], "Iguana": [0.7, 0.14, 0.1, 0.085, 0.14, 0.05, 0.62, -0.08, 0.03, "4a4a40", "8d7a54", 0.8],
 "Komodo": [0.9, 0.2, 0.14, 0.1, 0.24, 0.02, 0.85, -0.1, 0.045, "4b4a3e", "7d7660", 1.3], "Lizard": [0.5, 0.1, 0.07, 0.06, 0.1, 0.05, 0.5, -0.04, 0.02, "8a6a3c", "d9b679", 0.55],
 "Salamander": [0.8, 0.09, 0.1, 0.12, 0.12, 0.0, 0.5, 0.0, 0.03, "3f3a34", "7a6a58", 0.8], "Hippo": [0.85, 0.5, 0.34, 0.22, 0.32, -0.06, 0.08, -0.06, 0.1, "5f4f52", "b08a86", 1.5],
 "Yak": [0.8, 0.6, 0.3, 0.17, 0.26, -0.06, 0.25, -0.2, 0.075, "2c221d", "54443a", 1.3],
 "Ibex": [0.62, 0.5, 0.18, 0.11, 0.2, 0.2, 0.06, 0.05, 0.045, "7a6048", "cbb698", 1.0], "Kangaroo": [0.42, 0.62, 0.18, 0.1, 0.12, 0.26, 0.6, -0.42, 0.06, "9c6a44", "dcb891", 1.0],
 "Monkey": [0.36, 0.3, 0.14, 0.12, 0.13, 0.12, 0.3, 0.16, 0.05, "8a7d72", "cfc5b6", 0.8], "Langur": [0.38, 0.3, 0.13, 0.11, 0.13, 0.13, 0.62, 0.12, 0.045, "24211f", "c98a3c", 0.8],
 "Lemur": [0.36, 0.28, 0.12, 0.1, 0.13, 0.12, 0.55, 0.46, 0.04, "8f8b86", "f2efe8", 0.8], "Coati": [0.46, 0.24, 0.12, 0.09, 0.18, 0.02, 0.5, 0.42, 0.04, "6b4229", "b98a5a", 0.8],
 "Prairie dog": [0.18, 0.3, 0.12, 0.09, 0.03, 0.16, 0.12, -0.16, 0.04, "a47c50", "e0c396", 0.6], "Meerkat": [0.14, 0.34, 0.09, 0.08, 0.02, 0.2, 0.2, -0.2, 0.035, "9c8156", "e2cfa4", 0.6],
 "Fennec": [0.4, 0.24, 0.11, 0.1, 0.15, 0.12, 0.34, 0.06, 0.035, "d9b27c", "f6e8cc", 0.75],

 "Bear cub": [0.5, 0.36, 0.2, 0.15, 0.18, 0.06, 0.03, 0.0, 0.07, "4b3322", "7d5a3c", 0.95], "Panda": [0.5, 0.42, 0.25, 0.19, 0.18, 0.12, 0.04, 0.02, 0.085, "f4f2ea", "fbfaf4", 1.05],
 "Capybara": [0.56, 0.36, 0.2, 0.14, 0.2, 0.06, 0.0, 0.0, 0.055, "7c5232", "b58a5e", 0.95], "Hare": [0.3, 0.2, 0.11, 0.08, 0.1, 0.08, 0.05, 0.04, 0.045, "8b6c4b", "d8c3a2", 0.6],
 "White hare": [0.3, 0.2, 0.12, 0.085, 0.1, 0.08, 0.05, 0.04, 0.045, "eef1f3", "ffffff", 0.6], "Dassie": [0.34, 0.2, 0.13, 0.095, 0.13, 0.05, 0.0, 0.0, 0.045, "6a5340", "a68d6c", 0.65],
 "Hedgehog": [0.26, 0.15, 0.12, 0.07, 0.13, -0.02, 0.0, 0.0, 0.03, "4a3a2c", "b79c78", 0.55], "Frog": [0.2, 0.12, 0.09, 0.075, 0.08, 0.03, 0.0, 0.0, 0.03, "4f7f2f", "b9cf6a", 0.5],
 "Tarsier": [0.18, 0.24, 0.1, 0.11, 0.03, 0.14, 0.42, -0.08, 0.035, "8a6a4c", "cbb08a", 0.55], "Seal": [0.72, 0.2, 0.27, 0.11, 0.2, 0.12, 0.22, -0.02, 0.0, "4f5258", "9a9a96", 1.05],
 "Manatee": [0.9, 0.3, 0.34, 0.15, 0.14, -0.04, 0.3, -0.06, 0.0, "7c858a", "b4b8b6", 1.5], "Otter": [0.6, 0.12, 0.13, 0.09, 0.12, 0.05, 0.3, 0.0, 0.02, "6a452c", "c49a6c", 0.9], "Tanuki": [0.4, 0.28, 0.17, 0.11, 0.14, 0.03, 0.24, -0.08, 0.05, "6e5a44", "b8a078", 0.8], "Mudskipper": [0.3, 0.1, 0.09, 0.085, 0.05, 0.03, 0.26, -0.03, 0.02, "6f6a48", "c2b98a", 0.55]}
## Birds that stand: [body, leg, neck, bill, back, breast, bill colour, size].
const WADERS = {"Puffin": [0.2, 0.06, 0.08, 0.1, "17181c", "f6f4ee", "ef7a22", 0.62], "Penguin": [0.24, 0.03, 0.1, 0.06, "2b3a55", "f4f5f2", "2a2624", 0.68], "Flamingo": [0.16, 0.46, 0.4, 0.09, "f08a8f", "ffc2bf", "2a2022", 0.95],
 "Heron": [0.17, 0.4, 0.34, 0.16, "8b98a6", "eceef0", "d9a13a", 0.95], "Kiwi": [0.2, 0.12, 0.05, 0.2, "5d4330", "8f6f50", "e0cfae", 0.6], "Cormorant": [0.19, 0.08, 0.22, 0.1, "1d2226", "33424a", "c9a24a", 0.75], "Nene": [0.2, 0.14, 0.2, 0.06, "6a5a48", "d9ccb0", "1b1a1a", 0.75],
 "Rhea": [0.24, 0.42, 0.42, 0.07, "7a6c5a", "b0a28c", "6a5a48", 1.25], "Owl": [0.2, 0.04, 0.03, 0.03, "e9e6dc", "ffffff", "2c2622", 0.7], "Ptarmigan": [0.17, 0.05, 0.06, 0.04, "f2f3f0", "ffffff", "1d1c1c", 0.6]}
const OTHERS = {"Termite hill": 1.3, "Ant hill": 0.75, "Mole hills": 0.9, "Beaver dam": 1.9, "Tide pool": 1.0, "Seashells": 0.8, "Tumbleweed": 0.8, "Cotton grass": 0.9, "Tracks": 1.2, "Orchids": 0.8, "Poppies": 1.0, "Canola": 1.0, "Edelweiss": 0.8, "Protea": 0.9, "Dragon tree": 2.4, "Giant groundsel": 2.0,
 "Giant lilies": 1.3, "Salt mushrooms": 1.1, "Broom": 1.0, "Hibiscus": 0.9, "Prayer flags": 1.8, "Ants": 1.0, "Butterflies": 1.0, "Morphos": 1.1, "Dragonflies": 0.9, "Reef fish": 1.7, "Silver fish": 1.5, "Ray": 1.2, "Jellyfish": 1.1, "Dolphins": 2.0}
## Whatever swims keeps just under the surface.
const SWIMS = ["Reef fish", "Silver fish", "Ray", "Jellyfish", "Dolphins", "Manatee", "Otter"]
const SEA = {"Coral reef": ["Ray", "Jellyfish"], "Seagrass": ["Manatee", "Ray"], "Kelp forest": ["Otter", "Jellyfish"], "Estuary": ["Silver fish"], "Shallow ocean": ["Silver fish", "Jellyfish", "Dolphins"], "Deep ocean": ["Dolphins", "Silver fish"], "Abyss": ["Jellyfish", "Dolphins"]}
## By number of the natural wonder: what lives there and nowhere else, or nowhere else so many.
const WONDERS = {1: ["Hippo", "Orchids"], 2: ["Reef fish", "Ray"], 3: ["Yak", "Prayer flags"], 4: ["Giant groundsel"], 5: ["Flamingo"], 6: ["Coati", "Orchids"], 7: ["Ibex"], 8: ["Kangaroo"], 9: ["Monkey"], 10: ["Puffin", "Seal"], 11: ["Bear cub"], 12: ["Langur"], 13: ["Salamander", "Monkey"], 14: ["Lizard"],
 15: ["Reef fish", "Ray"], 16: ["Orchids", "Frog"], 17: ["Butterflies", "Orchids"], 18: ["Poppies"], 19: ["Prairie dog"], 20: ["Fennec"], 21: ["Penguin"], 22: ["Lizard", "Prairie dog"], 23: ["Lemur"], 24: ["Coati", "Butterflies"], 25: ["Heron"], 26: ["Bear cub"], 27: ["Tortoise", "Iguana"], 28: ["Ibex", "Edelweiss"], 29: ["Rhea"],
 30: ["Cormorant"], 31: ["Ibex"], 32: ["Panda"], 33: ["Prairie dog", "Hare"], 34: ["Penguin"], 35: ["Capybara"], 36: ["Lizard"], 37: ["Tarsier"], 38: ["Dragon tree"], 39: ["Broom", "Poppies"], 40: ["Protea", "Dassie"], 41: ["Canola"], 42: ["Capybara", "Morphos", "Giant lilies"], 43: ["Komodo"], 44: ["Langur", "Morphos"], 45: ["Puffin"],
 46: ["Kiwi", "Seal"], 47: ["Seal"], 48: ["Edelweiss"], 49: ["Lizard"], 50: ["White hare"], 51: ["Hippo", "Giant lilies"], 52: ["Hare", "Bear cub"], 53: ["Salt mushrooms"], 54: ["Puffin", "Seal"], 55: ["Beaver dam", "Hare"], 56: ["Iguana", "Morphos"], 57: ["Tanuki"], 58: ["Hibiscus", "Nene"]}
const COUNTRY = {"Savannah": ["Termite hill", "Termite hill", "Meerkat"], "Grassland": ["Mole hills", "Hare", "Ant hill", "Butterflies"], "Forest": ["Ant hill", "Hedgehog", "Butterflies"], "Taiga": ["Ant hill", "Owl", "Bear cub"], "Jungle": ["Ant hill", "Morphos", "Orchids", "Frog"],
 "Desert": ["Lizard", "Fennec", "Tumbleweed"], "Tundra": ["White hare", "Tracks", "Ptarmigan", "Cotton grass"], "Ice": ["Tracks", "Penguin"], "Sea ice": ["Seal", "Tracks", "Penguin"], "Swamp": ["Frog", "Dragonflies"], "Marsh": ["Dragonflies", "Heron", "Frog"], "Bog": ["Cotton grass", "Dragonflies"],
 "Wetland": ["Heron", "Dragonflies"], "Mangroves": ["Mudskipper", "Heron"]}
const ALONE = ["Termite hill", "Ant hill", "Beaver dam", "Dragon tree", "Prayer flags", "Mole hills"]
const ODDS = 9

static func has(k): return BEASTS.has(k) or WADERS.has(k) or OTHERS.has(k)
static func all(): return BEASTS.keys() + WADERS.keys() + OTHERS.keys()
static func size(k): return BEASTS[k][11] if BEASTS.has(k) else WADERS[k][7] if WADERS.has(k) else OTHERS[k]

# ---- where

static func strew(g, id, hosts) -> Array:
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([id, g.w.world_seed, "small life"])
 var w = g.w
 var t = w.tiles[id]
 if not g.horizon or t.kind in ["Volcano", "Lake"]: return []
 var out = []
 var nat = t.get("natural_id", -1)
 var seaside = not t.water and t.adj.any(func(i): return w.tiles[i].water and w.tiles[i].kind != "Lake")
 if nat <= 0:
  for a in t.adj: if nat <= 0 and w.tiles[a].get("natural_id", -1) in [5, 11, 15, 17, 52, 53] and not t.water: nat = w.tiles[a].natural_id
 if WONDERS.has(nat):
  for k in WONDERS[nat]: for n in 1 if k in ALONE else rng.randi_range(3, 5): if t.water or k not in SWIMS: put(g, id, rng, k, out, hosts)
  if not t.water: return out
 var icy = t.bio in ["Ice", "Sea ice"]
 if t.water and not icy and t.bio != "Mangroves":
  # Every reef has its fish; the larger swimmers are on some of them.
  if t.bio == "Coral reef": for n in rng.randi_range(2, 4): put(g, id, rng, "Reef fish", out, hosts)
  if SEA.has(t.bio) and absi(hash([id, w.world_seed, "swims"])) % 4 == 0: for n in rng.randi_range(1, 2): put(g, id, rng, SEA[t.bio][absi(hash([id, "swimmer"])) % SEA[t.bio].size()], out, hosts)
  return out
 if absi(hash([id, w.world_seed, "small life"])) % ODDS: return out
 var list = ["Tide pool", "Seashells"] if seaside and t.bio not in ["Ice", "Tundra", "Taiga"] and id % 2 else ["Beaver dam"] if t.river >= 0 and t.bio in ["Taiga", "Forest"] and not t.get("navigable", false) else COUNTRY.get(t.bio, [])
 if list.is_empty(): return out
 var k = list[absi(hash([id, "kind"])) % list.size()]
 # Penguins keep to the south.
 if k == "Penguin" and icy and t.p.y > 0.0: k = "Seal"
 for n in 1 if k in ALONE or k in ["Butterflies", "Morphos", "Dragonflies"] else rng.randi_range(2, 3): put(g, id, rng, k, out, hosts)
 if k in ["Termite hill", "Ant hill"] and out: file(g, id, out[0][1].origin.normalized(), hosts, rng, out)
 return out

static func put(g, id, rng, k, out, hosts):
 var w = g.w
 var t = w.tiles[id]
 var afloat = k in SWIMS
 for tries in 14:
  var n = rng.randi() % t.corners.size()
  var v
  if k == "Beaver dam": v = w.river_at(id, 0.35)[0].normalized()
  else:
   # Kin keep together.
   var f = rng.randf_range(0.15, 0.78)
   v = t.p.lerp(t.corners[n].lerp(t.corners[n - 1], rng.randf()), f).normalized()
   if out and out[-1][0] == k: v = out[-1][1].origin.normalized().lerp(v, 0.3).normalized()
  # In the open, where it can be seen, not under a crown.
  if tries < 6 and not afloat and hosts.any(func(e): return e[1].origin.normalized().distance_to(v) < 0.075 * w.spacing): continue
  var s = w.landscape(v, id)
  var h = s[0]
  if afloat:
   if h > -0.012: continue
   h = -0.0035 if k not in ["Manatee", "Otter", "Dolphins"] else -0.001
  elif k == "Beaver dam": h = maxf(h, 0.004)
  elif k == "Giant lilies":
   if s[2] < 0.25: continue
  elif h < (0.006 if t.bio not in ["Mangroves", "Sea ice"] else 0.0) * w.lay or s[2] > 0.12 and k not in ["Hippo", "Flamingo", "Heron", "Frog"]: continue
  elif k in ["Tide pool", "Seashells"] and h > 0.045 * w.lay and tries < 12: continue
  var big = 0.062 * g.cell_scale() * size(k) * rng.randf_range(0.88, 1.12)
  var up = v if afloat or k in ["Dragon tree", "Giant groundsel", "Prayer flags", "Butterflies", "Morphos", "Dragonflies"] else preload("res://src/trifles.gd").lean(w, v, id, h)
  out.append([k, Transform3D(Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * big), v * (g.R + h - 0.001)), v.distance_to(t.p) / w.spacing, g.site_data(id, s)])
  return

## A file of ants from their hill to something to eat: the foot of a tree or a bush a little way off. They find their way round
## stones, trunks and water on a small grid, once, when the tile is laid.
const GRID = 23
static func file(g, id, from, hosts, rng, out):
 var w = g.w
 var t = w.tiles[id]
 var x = from.cross(Vector3.UP).normalized()
 var z = x.cross(from)
 var step = w.spacing * 1.5 / GRID
 var at = func(c): return (from + x * (c.x - GRID / 2) * step + z * (c.y - GRID / 2) * step).normalized()
 var goals = hosts.filter(func(e):
  var d = e[1].origin.normalized().distance_to(from)
  return d > step * 4.5 and d < step * 10.0)
 if goals.is_empty(): return
 var goal = goals[rng.randi() % goals.size()][1].origin.normalized()
 var shut = {}
 for e in hosts + [out[0]]:
  var v = e[1].origin.normalized()
  if v.distance_to(goal) < 0.0001: continue
  var off = v - from
  var c = Vector2i(roundi(off.dot(x) / step) + GRID / 2, roundi(off.dot(z) / step) + GRID / 2)
  if c != Vector2i(GRID / 2, GRID / 2): shut[c] = true
 var maze = AStarGrid2D.new()
 maze.region = Rect2i(0, 0, GRID, GRID)
 maze.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 maze.update()
 for c in shut: if maze.is_in_boundsv(c): maze.set_point_solid(c)
 for a in GRID: for b in GRID:
  var v = at.call(Vector2i(a, b))
  if t.p.distance_to(v) > w.spacing * 0.6: maze.set_point_solid(Vector2i(a, b))
 var home = Vector2i(GRID / 2, GRID / 2)
 var off = goal - from
 var end = Vector2i(roundi(off.dot(x) / step) + GRID / 2, roundi(off.dot(z) / step) + GRID / 2)
 if not maze.is_in_boundsv(end) or maze.is_point_solid(end) or maze.is_point_solid(home): return
 var way = maze.get_id_path(home, end)
 if way.size() < 4: return
 var line = Curve3D.new()
 for n in way.size():
  var p = at.call(way[n]) + (x * rng.randf_range(-0.22, 0.22) + z * rng.randf_range(-0.22, 0.22)) * step * float(n > 0 and n < way.size() - 1)
  var last = at.call(way[maxi(0, n - 1)])
  var next = at.call(way[mini(way.size() - 1, n + 1)])
  line.add_point(p, (last - next) / 6.0, (next - last) / 6.0)
 var long = line.get_baked_length()
 var many = clampi(int(long / (step * 0.8)), 4, 26)
 for n in many:
  var a = line.sample_baked(long * n / many).normalized()
  var b = line.sample_baked(long * (n + 1) / many).normalized()
  var sa = w.landscape(a, id)
  var ha = sa[0]
  var hb = w.landscape(b, id)[0]
  if ha < 0.004 * w.lay or hb < 0.004 * w.lay or sa[2] > 0.15: return
  var pa = a * (g.R + ha)
  var pb = b * (g.R + hb)
  var along = pb - pa
  var side = a.cross(along).normalized()
  var up = along.cross(side).normalized()
  out.append(["Ants", Transform3D(Basis(side * 0.03 * g.cell_scale(), up * 0.03 * g.cell_scale(), along), (pa + pb) * 0.5 + up * 0.0008), a.distance_to(t.p) / w.spacing, g.site_data(id, sa)])

# ---- what they look like

static func add(meshes): for k in all(): meshes[k] = mesh(k)

static func mesh(k) -> ArrayMesh:
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(k)
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_uv2(Vector2.ZERO)
 var mark = 76.0
 if BEASTS.has(k): beast(st, k, BEASTS[k])
 elif WADERS.has(k): bird(st, k, WADERS[k])
 elif k == "Ants": return ants()
 elif k in ["Reef fish", "Silver fish", "Ray", "Jellyfish", "Dolphins"]: return school(k)
 elif k in ["Butterflies", "Morphos", "Dragonflies"]: return wings(k)
 else:
  thing(st, k, rng)
  if k not in ["Seashells", "Tumbleweed", "Cotton grass", "Orchids", "Poppies", "Canola", "Edelweiss", "Hibiscus", "Protea", "Giant lilies"]: mark = 40.0
 var made = preload("res://src/trifles.gd").outward(st.commit())
 var data = made.surface_get_arrays(0)
 var uv = PackedVector2Array()
 uv.resize(data[Mesh.ARRAY_VERTEX].size())
 uv.fill(Vector2(mark, 0))
 data[Mesh.ARRAY_TEX_UV] = uv
 data[Mesh.ARRAY_TEX_UV2] = null
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
 return out

static func lump(st, at, size_, low, high): preload("res://src/trifles.gd").lump(st, at, size_, low, high, still(at), 0.06)
static func still(at):
 var r = RandomNumberGenerator.new()
 r.seed = hash(at)
 return r
static func limb(st, path, radii, low, high, sides = 6): Stones.limb(st, path, radii, low, high, sides, 0.0)

static func beast(st, k, b):
 var l = b[0]
 var girth = b[2]
 var top = b[1] + b[8] * 0.5
 var back = Color(b[9])
 var belly = Color(b[10])
 var mid = top - girth * 0.5
 var upright = k in ["Kangaroo", "Prairie dog", "Meerkat", "Tarsier", "Lemur"]
 var tail = Vector3(0, mid, -l * 0.5)
 var front = Vector3(0, mid, l * 0.5)
 if upright:
  tail = Vector3(0, girth * 0.7, -l * 0.4)
  front = Vector3(0, top, l * 0.3)
 limb(st, [tail - Vector3(0, 0, girth * 0.2), tail.lerp(front, 0.16), tail.lerp(front, 0.45) + Vector3(0, girth * 0.06, 0), tail.lerp(front, 0.8) + Vector3(0, girth * 0.04, 0), front + Vector3(0, 0, girth * 0.25)], [girth * 0.16, girth * 0.46, girth * 0.52, girth * 0.48, girth * 0.24], belly, back, 9)
 var head = front + Vector3(0, b[5], b[4])
 limb(st, [front, front.lerp(head, 0.6), head], [girth * (0.34 if b[5] < 0.25 else 0.24), b[3] * 0.62, b[3] * 0.56], belly, back, 7)
 var nose = head + Vector3(0, -b[3] * 0.28, b[3] * (1.5 if k in ["Komodo", "Iguana", "Lizard", "Coati", "Hippo"] else 1.15))
 limb(st, [head - Vector3(0, 0, b[3] * 0.5), head, head.lerp(nose, 0.6), nose], [b[3] * 0.3, b[3] * 0.62, b[3] * (0.52 if k == "Hippo" else 0.4), b[3] * (0.34 if k == "Hippo" else 0.14)], belly, back, 8)
 for s in [-1.0, 1.0]:
  lump(st, head + Vector3(s * b[3] * 0.42, b[3] * 0.2, b[3] * 0.34), Vector3.ONE * b[3] * (0.34 if k == "Tarsier" else 0.13), Color("0e0c0a"), Color("2a2622") if k != "Tarsier" else Color("d98a2c"))
  var ear = {"Fennec": 1.5, "Hare": 1.9, "White hare": 1.3, "Kangaroo": 1.0, "Lemur": 0.6, "Panda": 0.5, "Bear cub": 0.45, "Arctic fox": 0.6, "Guanaco": 0.9, "Sika deer": 0.9, "Ibex": 0.6, "Coati": 0.4, "Monkey": 0.4, "Tarsier": 0.8, "Hippo": 0.3}.get(k, 0.0)
  if ear: limb(st, [head + Vector3(s * b[3] * 0.36, b[3] * 0.4, -b[3] * 0.1), head + Vector3(s * b[3] * 0.6, b[3] * (0.4 + ear), -b[3] * 0.2)], [b[3] * 0.22, b[3] * 0.07], back if k != "Panda" else Color("191a1c"), belly if k != "Panda" else Color("2a2b2e"), 5)
  if k == "Yak": limb(st, [head + Vector3(s * b[3] * 0.5, b[3] * 0.4, 0), head + Vector3(s * b[3] * 1.3, b[3] * 0.7, 0), head + Vector3(s * b[3] * 1.3, b[3] * 1.3, 0.02)], [b[3] * 0.14, b[3] * 0.1, 0.005], Color("4a4238"), Color("d8ccb0"), 5)
  if k == "Ibex": limb(st, [head + Vector3(s * b[3] * 0.25, b[3] * 0.5, 0), head + Vector3(s * b[3] * 0.5, b[3] * 2.3, -b[3] * 0.6), head + Vector3(s * b[3] * 0.8, b[3] * 2.3, -b[3] * 2.0)], [b[3] * 0.24, b[3] * 0.18, 0.006], Color("4a3c2c"), Color("9c8664"), 6)
  # Legs.
  var dark = Color("191a1c") if k == "Panda" else back.darkened(0.12)
  var sprawl = k in ["Tortoise", "Iguana", "Komodo", "Lizard", "Salamander", "Frog"]
  if b[8] > 0.0: for f in ([0.16] if upright else [-0.34, 0.34]):
   var hip = Vector3(s * girth * (0.3 if not sprawl else 0.42), mid if not upright else girth * 0.5, l * f if not upright else -l * 0.1)
   var foot = Vector3(hip.x + s * (girth * 0.55 if sprawl else 0.01), 0.0, hip.z + (0.0 if not upright else l * 0.5))
   limb(st, [hip, hip.lerp(foot, 0.5) + Vector3(s * 0.01 + s * girth * 0.2 * float(sprawl), 0.02 * float(sprawl), 0), foot, foot + Vector3(0, 0.006, b[8] * 0.7)], [b[8] * 0.85, b[8] * 0.6, b[8] * 0.46, b[8] * 0.28], dark, dark.lightened(0.14), 6)
  if upright: limb(st, [front + Vector3(s * girth * 0.3, -girth * 0.2, 0), front + Vector3(s * girth * 0.34, -girth * 0.9, girth * 0.35)], [b[8] * 0.5, b[8] * 0.28], back, belly, 5)
  if k in ["Seal", "Manatee"]: limb(st, [front + Vector3(s * girth * 0.3, -girth * 0.25, -0.1), front + Vector3(s * girth * 1.1, -mid + 0.01, -0.16)], [0.05, 0.02], back, belly, 5)
 if b[6] > 0.0:
  var tip = tail + Vector3(0, b[7], -b[6])
  var ring = k in ["Lemur", "Coati"]
  for n in (6 if ring else 1):
   var a = n / 6.0 if ring else 0.0
   var c = (n + 1) / 6.0 if ring else 1.0
   var bow = func(f): return tail.lerp(tip, f) + Vector3(0, sin(PI * f) * b[6] * (0.16 if b[7] > 0.1 else -0.04), 0)
   var wide = girth * (0.17 if ring or "fox" in k or k == "Fennec" else 0.2)
   var tone = (Color("1d1b1a") if n % 2 else Color("f2efe8")) if ring else back
   limb(st, [bow.call(a), bow.call((a + c) * 0.5), bow.call(c)], [wide if ring else wide * 1.2, wide if ring or "fox" in k or k == "Fennec" else wide * 0.6, wide if ring and n < 5 else 0.008], tone.darkened(0.15), tone, 6)
 match k:
  "Tortoise":
   var at = Vector3(0, mid + girth * 0.1, 0)
   lump(st, at, Vector3(girth * 0.86, girth * (0.82 if k == "Tortoise" else 0.4), l * 0.52), Color("6a5e40") if k == "Tortoise" else Color("5a7344"), Color("b5a574") if k == "Tortoise" else Color("a9b868"))
   for n in 11:
    var a = n * 2.4
    var r = sqrt(n / 11.0) * 0.8
    var d = Vector3(cos(a) * r, sqrt(maxf(0.0, 1.0 - r * r)), sin(a) * r)
    lump(st, at + d * Vector3(girth * 0.8, girth * (0.78 if k == "Tortoise" else 0.38), l * 0.48), Vector3(girth * 0.2, girth * 0.1, l * 0.11), Color("7a6c48"), Color("d0c08e") if k == "Tortoise" else Color("c4cc84"))
  "Panda":
   lump(st, front - Vector3(0, 0, 0.03), Vector3(girth * 0.56, girth * 0.56, 0.07), Color("141517"), Color("26272a"))
   for s in [-1.0, 1.0]: lump(st, head + Vector3(s * b[3] * 0.38, b[3] * 0.16, b[3] * 0.3), Vector3.ONE * b[3] * 0.2, Color("141517"), Color("26272a"))
  "Iguana", "Komodo": for n in 9 if k == "Iguana" else 0: limb(st, [Vector3(0, mid + girth * 0.45, l * (0.45 - 0.1 * n)), Vector3(0, mid + girth * 0.95, l * (0.41 - 0.1 * n))], [0.014, 0.002], back, belly, 4)
  "Hedgehog": for n in 34:
   var a = n * 2.4
   var r = sqrt(n / 34.0)
   var d = Vector3(cos(a) * r, sqrt(maxf(0.0, 1.0 - r * r)) + 0.1, sin(a) * r).normalized()
   limb(st, [Vector3(0, mid, -0.01) + d * girth * 0.45, Vector3(0, mid, -0.02) + d * girth * 0.8], [0.01, 0.002], Color("3a2c20"), Color("e0cfa8"), 4)
  "Yak": lump(st, Vector3(0, top + 0.02, l * 0.26), Vector3(girth * 0.5, girth * 0.4, l * 0.26), back.darkened(0.2), back)

static func bird(st, k, b):
 var back = Color(b[4])
 var breast = Color(b[5])
 var bill = Color(b[6])
 var r = b[0]
 var stand = k in ["Puffin", "Penguin", "Cormorant"]
 var low = Vector3(0, b[1] + r * 0.4, -r * (0.35 if stand else 0.8))
 var high = Vector3(0, b[1] + r * (2.0 if stand else 1.0), r * (0.15 if stand else 0.5))
 limb(st, [low, low.lerp(high, 0.3), low.lerp(high, 0.7), high], [r * 0.25, r * 0.66, r * 0.6, r * 0.34], back, back.lightened(0.1), 9)
 if stand: limb(st, [low + Vector3(0, r * 0.2, r * 0.24), high + Vector3(0, -r * 0.25, r * 0.24)], [r * 0.5, r * 0.4], breast.darkened(0.06), breast, 8)
 else: limb(st, [low + Vector3(0, -r * 0.16, r * 0.3), high + Vector3(0, -r * 0.22, -r * 0.1)], [r * 0.46, r * 0.42], breast.darkened(0.06), breast, 8)
 var head = high + Vector3(0, b[2], r * 0.35)
 limb(st, [high, high.lerp(head, 0.5) + Vector3(0, 0, -b[2] * (0.3 if b[2] > 0.3 else 0.0)), head], [r * (0.34 if b[2] < 0.15 else 0.2), r * (0.34 if b[2] < 0.15 else 0.13), r * 0.3], breast if b[2] > 0.3 else back, back if b[2] < 0.3 else breast.lerp(back, 0.4), 7)
 lump(st, head, Vector3(r * 0.34, r * 0.34, r * 0.4), back if k != "Flamingo" else breast, back.lightened(0.08))
 if k == "Puffin": for s in [-1.0, 1.0]: lump(st, head + Vector3(s * r * 0.2, 0, r * 0.1), Vector3(r * 0.18, r * 0.24, r * 0.24), Color("e9e6de"), Color("fbfaf5"))
 limb(st, [head + Vector3(0, 0, r * 0.25), head + Vector3(0, -b[3] * 0.1, r * 0.25 + b[3] * 0.6), head + Vector3(0, -b[3] * (0.5 if k in ["Flamingo", "Kiwi"] else 0.2), r * 0.25 + b[3])], [r * (0.26 if k == "Puffin" else 0.12), r * (0.2 if k == "Puffin" else 0.08), 0.004], bill.darkened(0.15), bill, 6)
 for s in [-1.0, 1.0]:
  lump(st, head + Vector3(s * r * 0.27, r * 0.08, r * 0.2), Vector3.ONE * r * 0.07, Color("0c0c0e"), Color("1c1c20"))
  limb(st, [low.lerp(high, 0.8) + Vector3(s * r * 0.5, 0, 0), low.lerp(high, 0.1) + Vector3(s * r * 0.56, 0, -r * 0.2)], [r * 0.24, r * 0.06], back.darkened(0.1), back, 6)
  limb(st, [Vector3(s * r * 0.25, b[1] + r * 0.4, 0), Vector3(s * r * 0.25, b[1] * 0.5, -0.01), Vector3(s * r * 0.25, 0.004, 0), Vector3(s * r * 0.3, 0.004, r * 0.5)], [0.02, 0.012, 0.012, 0.016], bill.darkened(0.1), bill, 5)

static func thing(st, k, rng):
 var T = preload("res://src/trifles.gd")
 var up = Vector3.UP
 match k:
  "Termite hill":
   var low = Color("7a4a2c")
   var high = Color("c08a5a")
   for q in [[Vector3.ZERO, 0.95, 0.2], [Vector3(0.18, 0, 0.1), 0.6, 0.13], [Vector3(-0.17, 0, 0.06), 0.5, 0.12], [Vector3(0.04, 0, -0.19), 0.42, 0.12], [Vector3(-0.1, 0, -0.16), 0.3, 0.1]]:
    limb(st, [q[0] - up * 0.05, q[0] + up * q[1] * 0.35 + Vector3(0.02, 0, 0.01), q[0] + up * q[1] * 0.75 - Vector3(0.02, 0, 0), q[0] + up * q[1]], [q[2] * 1.25, q[2], q[2] * 0.6, q[2] * 0.14], low, high, 8)
   for n in 9: T.lump(st, T.spot(rng, 0.28, 0.5), Vector3(0.05, 0.025, 0.05), low, high, rng, 0.2)
  "Ant hill":
   T.lump(st, up * 0.02, Vector3(0.42, 0.24, 0.42), Color("5a3f28"), Color("a67c50"), rng, 0.08)
   T.lump(st, up * 0.25, Vector3(0.06, 0.02, 0.06), Color("1c120a"), Color("2c1e12"), rng, 0.05)
   for n in 34: limb(st, [T.spot(rng, 0.05, 0.42) + up * 0.0, T.spot(rng, 0.05, 0.3) + up * 0.2], [0.006, 0.003], Color("6a4a2a"), Color("b98f5c"), 3)
  "Mole hills": for n in 5: T.lump(st, T.spot(rng, 0.0, 0.7) + up * 0.01, Vector3(0.15, 0.1, 0.14) * rng.randf_range(0.7, 1.1), Color("3c2a1c"), Color("6e5036"), rng, 0.2)
  "Beaver dam":
   for n in 46:
    var at = Vector3(rng.randf_range(-0.7, 0.7), 0.0, rng.randf_range(-0.13, 0.13))
    var d = Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.1, 0.35), rng.randf_range(-0.5, 0.5)).normalized() * rng.randf_range(0.14, 0.3)
    at.y = 0.02 + 0.13 * rng.randf() * (1.0 - absf(at.x))
    limb(st, [at - d, at + d * 0.2, at + d], [0.018, 0.016, 0.01], Color("5a4330"), Color("a98a62"), 5)
   T.lump(st, Vector3(0.1, 0.04, -0.34), Vector3(0.24, 0.16, 0.22), Color("4a3626"), Color("8d7350"), rng, 0.2)
  "Tide pool":
   T.lump(st, up * 0.004, Vector3(0.4, 0.012, 0.3), Color("2c6a70"), Color("3f9a98"), rng, 0.12)
   for n in 15: T.rock(st, Vector3(cos(n * 0.42) * 0.44, 0.02, sin(n * 0.42) * 0.34), Vector3.ONE * rng.randf_range(0.05, 0.12), Color("3c4046"), Color("7c8084"), rng, null)
   for n in 3:
    var at = T.spot(rng, 0.05, 0.25) + up * 0.018
    for a in 5: limb(st, [at, at + Vector3(cos(a * TAU / 5), 0, sin(a * TAU / 5)) * 0.07], [0.018, 0.005], Color("b8401f"), Color("f08a3c"), 5)
   for n in 4: T.lump(st, T.spot(rng, 0.25, 0.4) + up * 0.03, Vector3(0.03, 0.025, 0.03), Color("7a2f5a"), Color("d07ab0"), rng, 0.1)
  "Seashells": for n in 9:
   var at = T.spot(rng, 0.0, 0.6) + up * 0.02
   var tone = [["e8a08c", "ffe6da"], ["d8b06a", "fff2d4"], ["c88ab0", "fbe4f2"]][n % 3]
   if n % 3: for a in 7: T.leaf(st, at, Vector3(cos(a * 0.4 + n), 0.25, sin(a * 0.4 + n)).normalized(), 0.11, 0.028, Color(tone[0]), Color(tone[1]), 0.1)
   else: limb(st, [at, at + Vector3(0.06, 0.02, 0.02), at + Vector3(0.14, 0.0, 0.05)], [0.05, 0.035, 0.005], Color(tone[0]), Color(tone[1]), 7)
  "Tumbleweed": for q in 2: for n in 30:
   var mid = Vector3(q * 0.55 - 0.2, 0.2 - q * 0.05, q * 0.3)
   var d = Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
   var e = d.cross(Vector3(rng.randf_range(-1, 1), 1, rng.randf_range(-1, 1))).normalized()
   limb(st, [mid + d * 0.06, mid + (d + e * 0.5).normalized() * 0.15, mid + (d * 0.5 + e).normalized() * (0.2 - q * 0.05)], [0.008, 0.007, 0.004], Color("7a5c36"), Color("d0ac70"), 3)
  "Cotton grass": for n in 30:
   var at = T.spot(rng, 0.0, 0.75)
   var h = rng.randf_range(0.14, 0.28)
   limb(st, [at, at + Vector3(0.01, h, 0)], [0.006, 0.004], Color("6a6a34"), Color("94924a"), 3)
   T.lump(st, at + Vector3(0.01, h, 0), Vector3(0.032, 0.04, 0.032), Color("dcdcd2"), Color("ffffff"), rng, 0.25)
  "Tracks": for n in 16:
   var at = Vector3(sin(n * 0.35) * 0.14 + (0.045 if n % 2 else -0.045), 0.006, -0.8 + n * 0.1)
   T.lump(st, at, Vector3(0.024, 0.003, 0.034), Color("7d97b4"), Color("93acc6"), rng, 0.1)
   for q in 3: T.lump(st, at + Vector3(-0.02 + 0.02 * q, 0.0, 0.045), Vector3(0.008, 0.002, 0.011), Color("7d97b4"), Color("93acc6"), rng, 0.1)
  "Orchids", "Poppies", "Canola", "Edelweiss", "Hibiscus":
   var tone = {"Orchids": ["a83a8a", "f0a8dc"], "Poppies": ["b81f14", "f4553a"], "Canola": ["d9a80c", "ffe24a"], "Edelweiss": ["d8dccc", "ffffff"], "Hibiscus": ["b8183c", "ff6a7c"]}[k]
   var many = {"Canola": 46, "Poppies": 26, "Hibiscus": 12}.get(k, 18)
   for n in many:
    var at = T.spot(rng, 0.0, 0.75)
    var h = {"Edelweiss": 0.08, "Hibiscus": 0.24}.get(k, 0.2) * rng.randf_range(0.7, 1.25)
    limb(st, [at, at + up * h], [0.007, 0.005], Color("3f5a26"), Color("6c8a3a"), 3)
    for a in 5: T.leaf(st, at + up * h, Vector3(cos(a * 1.257 + n), 0.35, sin(a * 1.257 + n)).normalized(), 0.065 if k != "Canola" else 0.04, 0.026 if k != "Canola" else 0.02, Color(tone[0]), Color(tone[1]), 0.3)
    T.lump(st, at + up * (h + 0.006), Vector3.ONE * 0.011, Color("3a2a14"), Color("f0c84a"), rng, 0.05)
   T.blades(st, Vector3.ZERO, 14, 0.18, 1.2, Color("3f5a26"), Color("7f9c48"), rng)
  "Broom", "Protea": for n in 7:
   var at = T.spot(rng, 0.0, 0.5)
   T.lump(st, at + up * 0.12, Vector3(0.17, 0.15, 0.17), Color("33481f"), Color("6d8440"), rng, 0.2)
   for a in 10 if k == "Broom" else 3:
    var d = Vector3(rng.randf_range(-1, 1), rng.randf_range(0.2, 1), rng.randf_range(-1, 1)).normalized()
    if k == "Broom": T.lump(st, at + up * 0.12 + d * 0.16, Vector3.ONE * 0.024, Color("d9a80c"), Color("ffe65a"), rng, 0.1)
    else: for q in 8: T.leaf(st, at + up * 0.14 + d * 0.15, (d + Vector3(cos(q * 0.785), 0.2, sin(q * 0.785)) * 0.6).normalized(), 0.11, 0.022, Color("b83a62"), Color("f6b8c4"), 0.0)
  "Dragon tree":
   var bark = Color("6a5a4a")
   limb(st, [-up * 0.05, up * 0.25, up * 0.5], [0.075, 0.055, 0.05], bark, Color("a8988a"), 8)
   for n in 12:
    var d = Vector3(cos(n * 0.5236), 0, sin(n * 0.5236))
    var q = up * 0.72 + d * (0.36 if n % 2 else 0.2)
    limb(st, [up * 0.47, up * 0.6 + d * 0.13, q], [0.032, 0.024, 0.014], bark, Color("a8988a"), 5)
    T.lump(st, q + up * 0.05, Vector3(0.14, 0.055, 0.14), Color("2c4426"), Color("63823c"), rng, 0.15)
    for a in 7: T.leaf(st, q + up * 0.05, (Vector3(cos(a * 0.9), 0.9, sin(a * 0.9))).normalized(), 0.13, 0.014, Color("3a5a2c"), Color("86a04e"), 0.1)
  "Giant groundsel": for q in [[Vector3.ZERO, 0.9], [Vector3(0.25, 0, 0.12), 0.6], [Vector3(-0.2, 0, 0.2), 0.45]]:
   limb(st, [q[0], q[0] + up * q[1] * 0.5, q[0] + up * q[1]], [0.075, 0.085, 0.07], Color("3f3022"), Color("7a6248"), 8)
   for a in 16: T.leaf(st, q[0] + up * q[1], Vector3(cos(a * 2.4), 0.25 + a * 0.05, sin(a * 2.4)).normalized(), 0.24 - a * 0.006, 0.05, Color("4a6a34"), Color("a3bd6c"), 0.2)
  "Giant lilies": for n in 5:
   var at = T.spot(rng, 0.0, 0.7) + up * 0.01
   var r = rng.randf_range(0.14, 0.24)
   T.lump(st, at, Vector3(r, 0.008, r), Color("3f6a2c"), Color("7fa848"), rng, 0.02)
   for a in 14: limb(st, [at + Vector3(cos(a * 0.449), 0, sin(a * 0.449)) * r, at + Vector3(cos((a + 1) * 0.449), 0, sin((a + 1) * 0.449)) * r], [0.016, 0.016], Color("6a3a34"), Color("93a858"), 4)
   if n < 2: for a in 9: T.leaf(st, at + up * 0.02, Vector3(cos(a * 0.7), 1.0, sin(a * 0.7)).normalized(), 0.1, 0.028, Color("f0a8c0"), Color("fff4f6"), -0.1)
  "Salt mushrooms": for n in 6:
   var at = T.spot(rng, 0.0, 0.7)
   limb(st, [at, at + up * 0.09], [0.04, 0.05], Color("c4cdd2"), Color("f0f4f4"), 7)
   T.lump(st, at + up * 0.11, Vector3(0.13, 0.05, 0.12), Color("cfd8dc"), Color("ffffff"), rng, 0.16)
  "Prayer flags":
   for s in [-0.8, 0.8]: limb(st, [Vector3(s, -0.05, 0), Vector3(s, 0.7, 0)], [0.022, 0.014], Color("5a4a3a"), Color("9a8468"), 6)
   for n in 20:
    var f = n / 19.0
    var at = Vector3(lerpf(-0.78, 0.78, f), 0.68 - 0.24 * sin(PI * f), 0)
    var tone = [Color("2c5fa8"), Color("f2f0e6"), Color("c8342c"), Color("3c8a4a"), Color("e8b82c")][n % 5]
    for q in [at, at + Vector3(0.062, 0, 0), at + Vector3(0.066, -0.12, 0.02), at, at + Vector3(0.066, -0.12, 0.02), at + Vector3(0.004, -0.12, 0.025)]:
     st.set_normal(Vector3(0, 0.3, 1).normalized())
     st.set_color(tone.srgb_to_linear())
     st.add_vertex(q)
   for n in 7: T.rock(st, Vector3(-0.8, 0.02, 0) + T.spot(rng, 0.05, 0.16), Vector3.ONE * 0.07, Color("5b5a55"), Color("a09c90"), rng, null)

## Two lanes of ants, out and home again, over a stretch one unit long.
static func ants() -> ArrayMesh:
 var v = PackedVector3Array()
 var n = PackedVector3Array()
 var c = PackedColorArray()
 var u = PackedVector2Array()
 var put_ = func(p, lane, tone):
  v.append(p)
  n.append(Vector3.UP)
  c.append(Color(tone, 0.5))
  u.append(Vector2(77, lane))
 for lane in [-1.0, 1.0]: for k in 6:
  var at = Vector3(lane * 0.07, 0.03, -0.5 + k / 6.0 + (0.04 if lane > 0.0 else 0.0))
  # Three beads, flat from above and a little raised, and a crumb on every second one going home.
  for q in [[-0.028, 0.055], [0.0, 0.035], [0.024, 0.045]]:
   for e in 4:
    var a = e * PI / 2.0
    var b = (e + 1) * PI / 2.0
    for p in [Vector3(0, 0.05, q[0]), Vector3(cos(a) * q[1], 0, q[0] + sin(a) * 0.016), Vector3(cos(b) * q[1], 0, q[0] + sin(b) * 0.016)]: put_.call(at + p, lane, Color("1e1009"))
  if lane > 0.0 and k % 2: for p in [Vector3(-0.07, 0.09, 0.0), Vector3(0.07, 0.09, 0.0), Vector3(0, 0.16, 0.05)]: put_.call(at + p, lane, Color("a8c04a"))
 var d = []
 d.resize(Mesh.ARRAY_MAX)
 d[Mesh.ARRAY_VERTEX] = v
 d[Mesh.ARRAY_NORMAL] = n
 d[Mesh.ARRAY_COLOR] = c
 d[Mesh.ARRAY_TEX_UV] = u
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
 return out

## Fish going round together, or one or two larger swimmers. UV.x past 79 is how far a part sways, UV.y which of them it is.
static func school(k) -> ArrayMesh:
 var v = PackedVector3Array()
 var n = PackedVector3Array()
 var c = PackedColorArray()
 var u = PackedVector2Array()
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(k)
 var tones = [["ffb01e", "ffffff"], ["ff6a1e", "ffffff"], ["2f7dff", "ffe23a"], ["ffe63a", "1d2230"], ["ff4f8a", "ffd24a"], ["39d6ff", "1b3fb0"], ["f7f7f2", "20242c"]] if k == "Reef fish" else [["dfeaf0", "9fb8c8"]] if k == "Silver fish" else [["3d5266", "a9bcc8"]]
 var many = {"Reef fish": 20, "Silver fish": 24, "Ray": 1, "Jellyfish": 4, "Dolphins": 4}[k]
 for q in many:
  var who = (q + 0.5) / many
  var r = 0.2 + 0.5 * sqrt(rng.randf()) if k != "Ray" else 0.4
  var a = rng.randf() * TAU
  var at = Vector3(cos(a) * r, rng.randf_range(-0.05, 0.03), sin(a) * r)
  # Round the way the shader turns them: nose along the tangent.
  var nose = Vector3(-sin(a), 0, cos(a))
  var side = Vector3(cos(a), 0, sin(a))
  var l = {"Reef fish": rng.randf_range(0.15, 0.24), "Silver fish": 0.13, "Ray": 0.3, "Jellyfish": 0.06, "Dolphins": 0.24}[k]
  var add_ = func(p, tone, sway = 0.0):
   v.append(at + side * p.x + Vector3.UP * p.y + nose * p.z)
   n.append(Vector3.UP)
   c.append(Color(tone, 0.5))
   u.append(Vector2(79.0 + sway, who))
  var tone = Color(tones[q % tones.size()][0])
  var band = Color(tones[q % tones.size()][1])
  if k == "Ray":
   for s in [-1.0, 1.0]:
    for t in [[Vector3(0, 0.03, 0.55), Vector3(s * 0.85, 0.05, -0.02), Vector3(0, 0.04, 0.1)], [Vector3(0, 0.04, 0.1), Vector3(s * 0.85, 0.05, -0.02), Vector3(0, 0.02, -0.5)]]: for p in t: add_.call(p * l, Color("4a5a72") if absf(p.x) < 0.5 else Color("8fa6bc"))
    for p in [Vector3(s * 0.02, 0.02, -0.45), Vector3(-s * 0.02, 0.02, -0.45), Vector3(0, 0.02, -1.25)]: add_.call(p * l, Color("3a475a"), 0.012 if p.z < -1.0 else 0.0)
   for d in 9:
    var e = Vector3(rng.randf_range(-0.34, 0.34), 0.075, rng.randf_range(-0.2, 0.2))
    for p in [Vector3(-0.03, 0, -0.02), Vector3(0.03, 0, -0.02), Vector3(0, 0, 0.035)]: add_.call((e + p) * l, Color("e8f2f6"))
   continue
  if k == "Jellyfish":
   for e in 10:
    var b = e * TAU / 10
    var b2 = (e + 1) * TAU / 10
    for p in [Vector3(0, 0.5, 0), Vector3(cos(b), 0, sin(b)), Vector3(cos(b2), 0, sin(b2))]: add_.call(p * l, Color("fff0fa") if p.y > 0.1 else Color("e88fd0"))
   for e in 4:
    var x = -0.6 + 0.4 * e
    for p in [Vector3(x, 0, 0), Vector3(x + 0.12, 0, 0), Vector3(x, -0.3, -2.0)]: add_.call(p * l, Color("f6b8e0"), 0.02 if p.z < -1.0 else 0.0)
   continue
  if k == "Dolphins":
   for s in [-1.0, 1.0]:
    for p in [Vector3(0, 0.12, 0.62), Vector3(s * 0.04, 0.1, 0.45), Vector3(0, 0.15, 0.3), Vector3(s * 0.04, 0.1, 0.45), Vector3(s * 0.13, 0.08, 0.15), Vector3(0, 0.15, 0.3), Vector3(0, 0.15, 0.3), Vector3(s * 0.13, 0.08, 0.15), Vector3(0, 0.15, -0.5), Vector3(s * 0.12, 0.08, 0.16), Vector3(s * 0.34, 0.05, -0.06), Vector3(s * 0.11, 0.08, 0.02)]: add_.call(p * l, band if absf(p.x) > 0.1 else tone)
    for p in [Vector3(0, 0.14, -0.46), Vector3(s * 0.2, 0.13, -0.68), Vector3(0, 0.13, -0.58)]: add_.call(p * l, tone, 0.006 if p.z < -0.6 else 0.0)
   for p in [Vector3(0, 0.14, 0.06), Vector3(0, 0.3, -0.1), Vector3(0, 0.14, -0.14)]: add_.call(p * l, tone)
   continue
  # Seen from above and from the side alike: a leaf lying flat and one on edge, a band across, and a tail.
  for flat in [true, false]:
   var wide = 0.26 if flat else 0.4
   var put_ = func(x, z, t, sway = 0.0): add_.call((Vector3(x * wide, 0.12, z) if flat else Vector3(0, 0.12 + x * wide, z)) * l, t, sway)
   for s in [-1.0, 1.0]:
    for t in [[0.0, 0.6, tone], [s, 0.1, tone], [0.0, 0.1, tone], [0.0, 0.1, band], [s, 0.1, band], [s * 0.75, -0.14, band], [0.0, 0.1, band], [s * 0.75, -0.14, band], [0.0, -0.14, band], [0.0, -0.14, tone], [s * 0.75, -0.14, tone], [0.0, -0.5, tone]]: put_.call(t[0], t[1], t[2])
    for t in [[0.0, -0.44, band, 0.0], [s * 0.9, -0.78, band, 0.014], [0.0, -0.66, band, 0.01]]: put_.call(t[0], t[1], t[2], t[3])
 var d = []
 d.resize(Mesh.ARRAY_MAX)
 d[Mesh.ARRAY_VERTEX] = v
 d[Mesh.ARRAY_NORMAL] = n
 d[Mesh.ARRAY_COLOR] = c
 d[Mesh.ARRAY_TEX_UV] = u
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
 return out

static func wings(k) -> ArrayMesh:
 var v = PackedVector3Array()
 var n = PackedVector3Array()
 var c = PackedColorArray()
 var u = PackedVector2Array()
 var tones = {"Butterflies": ["f4c542", "f7f3e4", "e8762c", "b9c8f0", "f4c542"], "Morphos": ["2f8cff", "2f8cff", "43b0ff", "f0a63a", "2f8cff"], "Dragonflies": ["8fd8e8", "e86a4a", "7fe0b0", "8fd8e8", "8fa8ff"]}[k]
 for q in 5:
  var tone = Color(tones[q])
  var phase = q / 5.0 + 0.07
  var add_ = func(p, wing, t):
   v.append(p)
   n.append(Vector3.UP)
   c.append(Color(t, 0.5))
   u.append(Vector2(78.0 + 0.5 * wing, phase))
  var l = 0.11 if k != "Dragonflies" else 0.12
  for s in [-1.0, 1.0]:
   var fore = [Vector3(0, 0, 0.02), Vector3(s * l, 0, 0.075), Vector3(s * l * 0.85, 0, -0.005)] if k != "Dragonflies" else [Vector3(0, 0, 0.03), Vector3(s * l, 0, 0.05), Vector3(s * l, 0, 0.02)]
   var hind = [Vector3(0, 0, 0.01), Vector3(s * l * 0.8, 0, -0.01), Vector3(s * l * 0.5, 0, -0.08)] if k != "Dragonflies" else [Vector3(0, 0, 0.0), Vector3(s * l, 0, 0.0), Vector3(s * l, 0, -0.03)]
   for w in [fore, hind]: for p in w: add_.call(p, minf(1.0, absf(p.x) / l), tone if absf(p.x) < l * 0.9 else tone.darkened(0.55))
  var tail = -0.05 if k != "Dragonflies" else -0.13
  for p in [Vector3(-0.008, 0.004, 0.045), Vector3(0.008, 0.004, 0.045), Vector3(0, 0.004, tail)]: add_.call(p, 0.0, Color("18130f"))
 var d = []
 d.resize(Mesh.ARRAY_MAX)
 d[Mesh.ARRAY_VERTEX] = v
 d[Mesh.ARRAY_NORMAL] = n
 d[Mesh.ARRAY_COLOR] = c
 d[Mesh.ARRAY_TEX_UV] = u
 var out = ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
 return out
