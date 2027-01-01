extends "res://src/spacescape.gd"
## The home star system. Distances follow a square root, so that the inner worlds and the outer giants share one
## picture, and every orbit moves with the turn clock. Fleets, works and structures are drawn where they are.
var system
var shown_turn = -1.0
var spin = 0.0
var belt
var orbits = {}
var dress = {}
var glint = {}
var follow = true
var light
const Worldface = preload("res://src/worldface.gd")
const AIR = Worldface.AIR
const Suns = preload("res://src/suns.gd")
const Starkinds = preload("res://src/starkinds.gd")
const RUNS = ["Ember", "Rust", "Wanderer", "Moon"]
const SUN = 1.7
var rig = {}             # the suns: what stands in the middle, see suns.gd
var drawn = []           # the lanes that the orbits on show were drawn for

func scale_au(a): return system.spread(a)

func world_mat(name, kind, order = 0):
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/world.gdshader")
 var b = system.find(name)
 if b and b.get("living", false) and painted(name) == null: return living_mat(b)
 if b and b.has("sort") and not b.get("living", false): return odd_mat(b)
 var k = Worldface.skin(system, name)
 mat.set_shader_parameter("map", load("res://art/space/%s.webp" % k))
 if b and b.has("tint"): mat.set_shader_parameter("tint", b.tint)
 # Craters belong on dead rock. The home world wears its own map and none of them.
 if name != system.home_body() and ResourceLoader.exists("res://art/space/%s_n.webp" % k) or not system.own and ResourceLoader.exists("res://art/space/%s_n.webp" % k):
  mat.set_shader_parameter("bump", load("res://art/space/%s_n.webp" % k))
  mat.set_shader_parameter("relief", 0.9)
 # Solid worlds have ground that stands up and falls away. Giants of gas have none.
 if ResourceLoader.exists("res://art/space/%s_h.webp" % k):
  mat.set_shader_parameter("high", load("res://art/space/%s_h.webp" % k))
  mat.set_shader_parameter("lift", {"veil": 0.02, "icemoon": 0.03}.get(k, 0.055))
 mat.set_shader_parameter("sunny", Color.WHITE if system.own else Suns.shine(system.star))
 if AIR.has(system.base(name)): mat.set_shader_parameter("air", AIR[system.base(name)])
 return mat

# ---- the faces of the worlds, painted from the very ground that is walked on there (src/worldface.gd)
var worn = {}            # {name: key of the face it wears}
var work = null
func painted(name): return Worldface.faces.get(Worldface.key(sim, name)) if sim and Worldface.paints(sim, name) else null

## One world after another takes its true face, a few rows in each frame: the one in hand first, then those near enough to be seen.
func paint_faces():
 if work:
  if Worldface.step(work):
   if system.find(work.name): put_on(work.name, Worldface.faces[work.key], work.key)
   work = null
  return
 var best = ""
 var most = 9.0
 for k in nodes:
  if worn.has(k) or k == system.key or k.begins_with("_") or not Worldface.paints(sim, k): continue
  var at = nodes[k].global_position
  if cam.is_position_behind(at): continue
  var wide = size_of(k) / maxf(0.01, cam.global_position.distance_to(at)) * 1100.0 + (500.0 if k == selected else 0.0)
  if wide > most:
   most = wide
   best = k
 if best == "": return
 var key = Worldface.key(sim, best)
 if Worldface.faces.has(key): put_on(best, Worldface.faces[key], key)
 else: work = Worldface.begin(sim, best)

func put_on(name, face, key):
 worn[name] = key
 var b = system.find(name)
 var m = dress[name].ball if dress.has(name) else nodes[name]
 var mat = m.material_override
 var spare = mat.get_shader_parameter("map")
 if mat.shader == preload("res://art/terra.gdshader"):
  mat = ShaderMaterial.new()
  mat.shader = preload("res://art/world.gdshader")
  mat.set_shader_parameter("sunny", Color.WHITE if system.own else Suns.shine(system.star))
  var q = sim.Aliens.of(sim, system.star.name)
  if q and sim.Aliens.age(sim, q) > 3: mat.set_shader_parameter("lamps", Worldface.lamps(face, hash(name), sim.Aliens.age(sim, q)))
  m.material_override = mat
  if dress.has(name): dress[name].mat = mat
 Worldface.wear(mat, face, spare if spare is Texture2D and not spare is ImageTexture else null)
 if dress.has(name) and dress[name].has("shell"): dress[name].shell.set_shader_parameter("tint", face[3])
 # The colours of those who live there lie flush with the new ground.
 if b.get("living", false): furnish()

## A world with no life on it, by its kind in starkinds.gd.
func odd_mat(b):
 var e = b.sort
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/oddworld.gdshader")
 var r = RandomNumberGenerator.new()
 r.seed = hash([b.name, "look"])
 # Each leans a little to a colour of its own.
 var tones = Worldface.tones(b)
 for p in [["look", e[1]], ["seed", r.randf() * 60.0], ["low", tones[0]], ["mid", tones[1]], ["top", tones[2]], ["ember", Color(e[3]) if e[3] else Color.BLACK], ["air", Color(Color(e[4]), 0.75) if e[4] else Color(0, 0, 0, 0)],
  ["held", 1.0 if Starkinds.turning(b).held else 0.0], ["shape", b.get("shape", Vector3.ONE)], ["sunny", Suns.shine(system.star)]]: mat.set_shader_parameter(p[0], p[1])
 return mat

## A living world of another star, in the colours of its own leaf, soil and sea.
func living_mat(b):
 var w = sim.Aliens.wild(sim, b.name)
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/terra.gdshader")
 var q = sim.Aliens.of(sim, system.star.name)
 var n = b.nature
 var pal = sim.Aliens.palette(w, ["Desert", "Savannah", "Grassland", "Forest", "Jungle", "Swamp", "Marsh", "Taiga", "Tundra", "Ice", "Bog"])
 var reign = sim.Planet.REIGN.get(n.climes[0], ["Desert", "Grassland", "Forest", "Tundra"])
 var other = sim.Planet.REIGN.get(n.climes.back(), reign)
 for e in [["seed", fposmod(b.seed * 0.137, 60.0)], ["level", lerpf(0.68, 0.3, n.land)], ["sea", w.sea], ["shore", w.sand], ["leaf", pal[reign[2]]], ["plain", pal[other[1 if n.climes.size() > 1 else 0]]], ["rock", w.rock], ["air", w.air], ["cloud", preload("res://art/space/clouds.webp")],
  ["locked", 1.0 if n.get("ring", false) else 0.0], ["sunny", Suns.shine(system.star)], ["lights", clampf((sim.Aliens.age(sim, q) - 3) / 8.0, 0.0, 1.3) if q else 0.0]]: mat.set_shader_parameter(e[0], e[1])
 return mat

## The people's own planet, painted from its map as it stands today, with the lamps of its cities.
var home_key = []
var home_map
var home_lamps
var home_high
func home_paint(mat):
 var w = sim.world
 var key = [w.world_seed, sim.turn / 10, sim.cities.size()]
 if key != home_key:
  home_key = key
  var wide = 512
  var high = 256
  var img = Image.create(wide, high, true, Image.FORMAT_RGBA8)
  var tones = []
  var steps = []
  var land = Image.create(wide, high, false, Image.FORMAT_RGB8)
  for t in w.tiles:
   var c = w.color(t)
   c.a = 0.0 if t.water and t.bio != "Sea ice" else 1.0
   tones.append(c)
   steps.append(0.33 if t.water else ({"Mountains": 0.86, "Volcano": 0.92, "Hills": 0.55}.get(t.kind, 0.4)))
  var id = 0
  for y in high:
   var lat = PI * (y + 0.5) / high
   for x in wide:
    var lon = TAU * (x + 0.5) / wide
    var v = Vector3(sin(lon) * sin(lat), cos(lat), cos(lon) * sin(lat))
    # A ragged edge, so that the hexagons do not show from space.
    v = (v + Vector3(sin(v.y * 71.0 + v.z * 37.0), sin(v.z * 67.0 + v.x * 41.0), sin(v.x * 73.0 + v.y * 43.0)) * w.spacing * 0.1).normalized()
    id = w.locate(v, id)
    img.set_pixel(x, y, tones[id])
    var up = steps[id]
    if up > 0.5: up += 0.16 * sin(v.x * 61.0 + v.z * 47.0) * sin(v.y * 53.0 + v.x * 29.0)
    land.set_pixel(x, y, Color(up, up, up))
  img.generate_mipmaps()
  land.resize(wide / 2, high / 2, Image.INTERPOLATE_BILINEAR)
  land.resize(wide, high, Image.INTERPOLATE_CUBIC)
  home_high = ImageTexture.create_from_image(land)
  home_map = ImageTexture.create_from_image(img)
  var lamps = Image.create(wide, high, false, Image.FORMAT_RGB8)
  for c in sim.cities:
   if c.pop < 5: continue
   var v = w.tiles[c.at].p
   var at = Vector2(fposmod(atan2(v.x, v.z), TAU) / TAU * wide, acos(clampf(v.y, -1.0, 1.0)) / PI * high)
   var r = 1.0 + sqrt(c.pop) * 0.55
   for dy in range(-6, 7):
    for dx in range(-6, 7):
     var g = exp(-(dx * dx + dy * dy) / (r * r)) * (0.55 + 0.45 * fposmod(sin(dx * 12.9 + dy * 78.2 + c.at) * 43.7, 1.0))
     var px = posmod(int(at.x) + dx, wide)
     var py = clampi(int(at.y) + dy, 0, high - 1)
     var was = lamps.get_pixel(px, py)
     lamps.set_pixel(px, py, Color(maxf(was.r, g), maxf(was.g, g * 0.78), maxf(was.b, g * 0.42)))
  home_lamps = ImageTexture.create_from_image(lamps)
 mat.set_shader_parameter("map", home_map)
 mat.set_shader_parameter("lamps", home_lamps)
 mat.set_shader_parameter("high", home_high)
 mat.set_shader_parameter("lift", 0.03)
 mat.set_shader_parameter("fray", 0.03)
 mat.set_shader_parameter("sea", 1.0)
 mat.set_shader_parameter("cloud", preload("res://art/space/clouds.webp"))
 mat.set_shader_parameter("cloudy", 0.9)

func orbit_line(b):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_LINE_STRIP)
 for k in 257:
  var t = TAU * k / 256.0
  st.set_uv(Vector2(k / 256.0, 0))
  st.add_vertex(system.spot(b, (t - b.phase) / TAU * b.period))
 var m = MeshInstance3D.new()
 m.mesh = st.commit()
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/orbit.gdshader")
 if b.get("home", false): mat.set_shader_parameter("tint", Color(0.49, 0.93, 0.86, 0.75))
 m.material_override = mat
 orbits[b.name] = mat
 return m

func build(sys, s):
 var again = system == sys
 system = sys
 sim = s
 sim.Realms.lanes(sim, system)
 drawn = system.laid
 wipe()
 orbits = {}
 dress = {}
 worn = {}
 glint = {}
 bounds = [0.9, 170.0]
 if not again: shown_turn = -1.0
 backdrop(preload("res://art/space/milkyway.webp"), 0.55, 0.12, 0.2)
 light = OmniLight3D.new()
 light.omni_range = 320.0
 light.light_energy = 3.0
 light.omni_attenuation = 0.05
 add_child(light)
 # The suns, as many as there are, and what goes on round them.
 light.light_color = Suns.shine(system.star)
 rig = Suns.raise(self, system.star, SUN)
 rig.size = SUN
 rig.root.set_meta("wide", SUN * maxf(1.0, Starkinds.girth(system.star) * 0.6))
 add_child(rig.root)
 nodes[system.key] = rig.root
 for b in system.bodies:
  add_child(orbit_line(b))
  if b.kind == "Belt":
   add_belt(b)
   continue
  var holder = Node3D.new()
  add_child(holder)
  nodes[b.name] = holder
  var r = maxf(0.2, b.radius) if b.kind != "Comet" else 0.1
  holder.set_meta("wide", r)
  var axis = Node3D.new()
  axis.basis = system.waist(b)
  holder.add_child(axis)
  var mat = world_mat(b.name, b.kind)
  if b.home and system.own: home_paint(mat)
  var solid = b.home or b.get("living", false) or b.kind in ["Terrestrial", "Dwarf"]
  if b.kind == "Comet": mat = odd_mat({"name": b.name, "sort": ["Comet", 2, ["2c2a2c", "6d6a6a", "cfdbe2"], "", "", ""], "shape": Vector3(1.5, 0.85, 1.0)})
  var m = ball(r, mat, 200 if solid else (96 if b.radius > 0.5 else 64))
  axis.add_child(m)
  dress[b.name] = {"ball": m, "mat": mat, "axis": axis, "r": r}
  if b.has("sort") and b.sort[4] and not b.has("shape"):
   var am = ShaderMaterial.new()
   am.shader = preload("res://art/air.gdshader")
   am.set_shader_parameter("tint", Color(Color(b.sort[4]), 0.6))
   holder.add_child(ball(r * 1.05, am, 48))
  if AIR.has(b.get("base", b.name)) and AIR[b.get("base", b.name)].a >= 0.3:
   var am = ShaderMaterial.new()
   am.shader = preload("res://art/air.gdshader")
   am.set_shader_parameter("tint", AIR[b.get("base", b.name)])
   dress[b.name].shell = am
   holder.add_child(ball(r * 1.05, am, 48))
  if b.get("base", b.name) in ["Ochre", "Glacier"] or b.get("ringed", false):
   var a = r * (1.28 if b.get("base", b.name) != "Glacier" else 1.7)
   var z = r * (2.3 if b.get("base", b.name) != "Glacier" else 1.8)
   var ring_ = MeshInstance3D.new()
   ring_.mesh = annulus(a, z)
   var rm = ShaderMaterial.new()
   rm.shader = preload("res://art/rings.gdshader")
   rm.set_shader_parameter("map", preload("res://art/space/rings.png"))
   rm.set_shader_parameter("radius", r)
   ring_.material_override = rm
   axis.add_child(ring_)
   dress[b.name].ring = rm
   var ice = rubble(a, z, r, b.name)
   axis.add_child(ice)
   dress[b.name].ice = ice.material_override
   if b.get("base", b.name) != "Glacier":
    mat.set_shader_parameter("ring_in", a)
    mat.set_shader_parameter("ring_out", z)
  if b.kind == "Comet": add_tails(holder)
  for j in b.moons.size():
   var moon = b.moons[j]
   var mr = maxf(0.075, moon.radius)
   var mn = ball(mr, world_mat(moon.name, "Moon", j + 1 if not b.home else 0), 128)
   mn.set_meta("wide", mr)
   holder.add_child(mn)
   nodes[moon.name] = mn
 for k in sim.Doom.ruins(sim):
  if not nodes.has(k): continue
  if sim.Doom.ruin(sim, k) == "Ruins": preload("res://src/cataclysm.gd").wreck(self, k, size_of(k))
  elif sim.Doom.ruin(sim, k) == "Ignited":
   # A giant lit by hand is a small star with moons of its own.
   nodes[k].add_child(flare(size_of(k) * 5.5, Color(1.0, 0.72, 0.4, 0.95)))
   nodes[k].add_child(flare(size_of(k) * 2.6, Color(1.0, 0.95, 0.85, 1.0)))
   var lamp = OmniLight3D.new()
   lamp.light_color = Color("ffc48a")
   lamp.omni_range = size_of(k) * 14.0
   lamp.light_energy = 1.6
   nodes[k].add_child(lamp)
 furnish()
 place()
 if not again: middle = Vector3.ZERO

func add_belt(b):
 # Rocks of three shapes, tumbling on their own orbits.
 belt = Node3D.new()
 add_child(belt)
 var rng = RandomNumberGenerator.new()
 rng.seed = 11
 for shape in 3:
  var st = SurfaceTool.new()
  var base = SphereMesh.new()
  base.radius = 0.05
  base.height = 0.1
  base.radial_segments = 18
  base.rings = 10
  st.create_from(base, 0)
  var data = MeshDataTool.new()
  data.create_from_surface(st.commit(), 0)
  var knead = FastNoiseLite.new()
  knead.seed = shape + 5
  knead.frequency = 0.75
  for i in data.get_vertex_count():
   var v = data.get_vertex(i)
   var d = v.normalized()
   # Lumps, and two great bites where something struck.
   var r = 0.95 + 0.62 * knead.get_noise_3dv(d) + 0.16 * knead.get_noise_3dv(d * 3.1)
   for e in [Vector3(sin(shape * 2.1), 0.4, cos(shape * 2.1)), Vector3(-0.7, -0.3 + shape * 0.3, 0.6)]: r -= 0.2 * smoothstep(0.7, 0.96, d.dot(e.normalized()))
   data.set_vertex(i, v * r * Vector3(1.3, 0.78, 0.95))
  var arr = ArrayMesh.new()
  data.commit_to_surface(arr)
  var tidy = SurfaceTool.new()
  tidy.create_from(arr, 0)
  tidy.generate_normals()
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.use_colors = true
  mm.mesh = tidy.commit()
  mm.instance_count = 620
  for k in 620:
   var t = rng.randf() * TAU
   var r = b.far + clampf(rng.randfn(0.0, 0.34), -0.82, 0.82)
   var big = 0.3 + pow(rng.randf(), 5.0) * 2.4
   mm.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU).scaled(Vector3.ONE * big), Vector3(cos(t) * r, clampf(rng.randfn(0.0, 0.16), -0.5, 0.5), sin(t) * r)))
   mm.set_instance_color(k, Color("8d8071").lerp(Color("4f4a45"), rng.randf()).lerp(Color("b08c62"), pow(rng.randf(), 3.0)))
  var inst = MultiMeshInstance3D.new()
  inst.multimesh = mm
  inst.material_override = stone_mat()
  belt.add_child(inst)
 var hub = Node3D.new()
 hub.position = Vector3(b.far, 0, 0)
 hub.set_meta("wide", 0.2)
 belt.add_child(hub)
 nodes[b.name] = hub

## Broken rock: craters, dust in the hollows, veins of ore and ice, and a slow tumble.
static var stony
static func stone_mat():
 if stony == null:
  stony = ShaderMaterial.new()
  stony.shader = preload("res://art/boulder.gdshader")
 return stony

## The rings are ice and stone, and from close by each piece is seen.
func rubble(a, z, r, name):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([name, "rubble"])
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 var stone = SphereMesh.new()
 stone.radius = 1.0
 stone.height = 2.0
 stone.radial_segments = 6
 stone.rings = 3
 mm.mesh = stone
 mm.instance_count = 1500
 for k in 1500:
  var t = rng.randf() * TAU
  var far = lerpf(a, z, sqrt(rng.randf())) * rng.randf_range(0.99, 1.01)
  var big = r * (0.0035 + 0.011 * pow(rng.randf(), 7.0))
  mm.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU).scaled(Vector3(1.3, 0.8, 1.0) * big), Vector3(cos(t) * far, rng.randfn(0.0, 0.006) * r, sin(t) * far)))
  mm.set_instance_color(k, Color("b7a68c").lerp(Color("f0e6d4"), rng.randf()))
 var m = MultiMeshInstance3D.new()
 m.multimesh = mm
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/ice.gdshader")
 mat.set_shader_parameter("radius", r)
 m.material_override = mat
 return m

## A comet: a torn lump of ice, the breath round it, and two tails with body to them, one of light gas and one of dust.
func add_tails(holder):
 holder.add_child(flare(0.8, Color(0.7, 0.9, 1.0, 0.7)))
 for k in 2:
  var pivot = Node3D.new()
  pivot.name = "Tail%d" % k
  holder.add_child(pivot)
  var long = 6.5 if k == 0 else 4.6
  var line = range(15).map(func(j): return Vector3(0.0 if k == 0 else 0.5 * pow(j / 14.0, 2.0), -long * j / 14.0, 0.0))
  Suns.show(pivot, Suns.pipe(line, func(t): return (0.05 + 0.26 * t) if k == 0 else (0.07 + 0.62 * t)), Suns.fire(1, Color(0.8, 0.92, 1.0) if k == 0 else Color(1.0, 0.95, 0.85), Color(0.35, 0.6, 1.0) if k == 0 else Color(1.0, 0.78, 0.5), 0.9 if k == 0 else 0.5, 3.0 * k))

## Where a body stands. A comet's distance changes along the way.
func body_pos(b, turn):
 if b.kind == "Belt": return Vector3(cos(turn * 0.05), 0, sin(turn * 0.05)) * b.far
 return system.spot(b, turn)

func spot_of(name, turn):
 if name == system.key: return Vector3.ZERO
 var host = system.parent_of(name)
 if host:
  var moon = system.find(name)
  return body_pos(host, turn) + system.moon_way(host, moon, turn)
 return body_pos(system.find(name), turn)

func size_of(name): return (nodes[name].get_meta("wide", SUN) if nodes.has(name) else SUN) * 1.25 if name == system.key else nodes[name].get_meta("wide", 0.2) if nodes.has(name) else 0.3

## Everything people have put into space: stations, collectors, shields, fleets, probes and tugs.
var riders = []
## Moons are named once the camera is among them.
func near(k): return not system.parent_of(k) or eased < 9.0

func furnish():
 for c in moving.get_children(): c.queue_free()
 plates.clear()
 for k in nodes:
  if k == system.key or k.begins_with("_"): continue
  var b = system.find(k)
  var own = sim != null and sim.Realms.stands(sim.p, k) or b and b.get("home", false)
  plates.put(k, k, Color("7deedb") if own else (Color("aebccb") if system.parent_of(k) else Color("d9e4ee")), 1 if own else 5)
 riders = []
 crew = {}
 if sim == null: return
 # Land that has been changed is painted anew.
 for k in worn.keys(): if worn[k] != Worldface.key(sim, k): worn.erase(k)
 var R = sim.Realms
 var placed = {}
 var hang = func(thing, place, size, lift = 0.0):
  moving.add_child(thing)
  thing.scale = Vector3.ONE * size
  var k = placed.get(place, 0)
  placed[place] = k + 1
  riders.append({"node": thing, "place": place, "far": size_of(place) * (1.42 + 0.11 * (k % 5)) + 0.07 + 0.012 * (k / 5), "from": k * 2.4, "lean": 0.0, "pace": 0.09 / pow(1.0 + 0.11 * (k % 5), 1.5), "lift": lift, "plane": Basis(Vector3.UP, k * 1.9) * Basis(Vector3.RIGHT, 0.15 + 0.3 * (k % 4))})
 # A station grows as a city does: its buildings are joined to it, and its infrastructure flies by itself.
 var hubs = {}
 var who_ = {}
 var hub_at = func(place, tone):
  if not hubs.has(place):
   hubs[place] = station_of(who_.f, "planetary" if R.station_name(sim, "planetary", place) == "Orbital station" else "stellar", place, tone)
   hang.call(hubs[place], place, 0.34 if place == system.key else 0.16)
  return hubs[place]
 var fix = func(thing, place):
  moving.add_child(thing)
  riders.append({"node": thing, "fixed": place, "spin": 0.05})
 var name = system.star.name if not system.own else sim.galaxy.systems[sim.galaxy.home].name
 for f in sim.players:
  var mine = f.id == sim.p.id
  if not mine and not f.has("realm"): continue
  var tone = sim.hue(f)
  var r = R.state(f)
  who_.f = f
  hubs.clear()
  var known = func(place): return mine or place == system.key or place == system.home_body() or sim.p.space.probed.has(place)
  for place in f.space.get("sites", {}): if nodes.has(place) and known.call(place): hang.call(craft("station", tone), place, 0.08)
  if system.own and mine:
   if f.space.get("stations", 0): for k in mini(3, f.space.stations): hang.call(craft("station", tone), system.bodies[2].name, 0.08)
   if f.id >= 0 and "Satellite" in f.projects: hang.call(craft("probe", tone), system.bodies[2].name, 0.06)
  for place in r.get("stations", {}): if nodes.has(place) and known.call(place):
   var hub_ = hub_at.call(place, tone)
   if mine: plates.hubs[place] = hub_
  for place in r.built:
   if place == name:
    for k in r.built[place]: if k in ["Ringworld", "Stellar engine"]: fix.call(named(monument(k, system.ring_at if k == "Ringworld" and system.ring_at > 0.0 else nodes[system.key].get_meta("wide", SUN), tone), k), system.key)
   if not nodes.has(place) or not known.call(place): continue
   for k in r.built[place]:
    # The home star and the home world can share a name. What belongs to the star is not hung at the world as well.
    if place == name and place != system.key and R.STRUCTURES.get(k, [""])[0] == "stellar": continue
    # What the towns have built stands on the ground, and is seen from there.
    if R.Groundworks.on(sim, k, place): continue
    if k == "Dyson swarm": swarm(tone)
    elif k in ["Space elevator", "Planet ring", "Dyson sphere", "Solar array"]: fix.call(named(monument(k, nodes[place].get_meta("wide", 0.2), tone), k), place)
    elif k == "Deflector array":
     # It stands round the world it guards, in the plane of nothing else.
     var cage = named(Bulwark.cage(self, size_of(place) * 1.32, "planetary", tone), k)
     moving.add_child(cage)
     riders.append({"node": cage, "place": place, "far": 0.0, "from": 0.0, "lean": 0.0, "pace": 0.0, "lift": 0.0})
    elif k == "Dreadmoon":
     # A moon is made over whole. Round a giant it takes a lane outside all the moons.
     # It never stands in for the moon it was made beside: it is its own world, out in a lane of its own.
     var host_ = system.parent_of(place)
     var giant = host_ if host_ else system.find(place)
     var out = giant.get("guard", 0.0) if giant else 0.0
     if out <= 0.0: out = size_of(place) * 2.6 + 0.12
     var m = named(monument(k, size_of(place) * (0.8 if host_ else 0.45), tone), k)
     moving.add_child(m)
     riders.append({"node": m, "place": giant.name if host_ else place, "far": out, "from": 1.0, "lean": 0.0, "pace": 0.03, "lift": 0.0})
    elif R.hall(k): dock(hub_at.call(place, tone), named(craft(work_kind(k), tone), k), tone)
    else: hang.call(named(craft(work_kind(k), tone), k), place, (0.4 if k in R.WONDERS else 0.15) if place == system.key else (0.12 if k in R.WONDERS or k in R.GATES.values() else 0.075))
  for j in r.get("yard", []):
   if not nodes.has(j.place) or not mine: continue
   var frame = craft("Orbital shipyard", Color("ffdc78"))
   frame.add_child(badge(sim.Emblems.of(sim.title(j.kind)), Color("ffdc78"), 0.0003, 70))
   hang.call(frame, j.place, 0.06)
  for s in r.fleet:
   # Whoever stands where one's own ships are is seen, probed or not.
   if s.scale != "planetary" or not nodes.has(s.at) or not (known.call(s.at) or not s.to and sim.Realms.fleet_at(sim.p, "planetary", s.at) or s.to and known.call(s.to)): continue
   var ship = craft(craft_kind(s.unit.kind), tone)
   var hurt = s.unit.hp < 50
   if hurt: ship.add_child(flare(0.9, Color(1.0, 0.45, 0.2, 0.5)))
   crew[s.unit.uid] = ship
   if not s.to: hang.call(ship, s.at, 0.125)
   else:
    moving.add_child(ship)
    ship.scale = Vector3.ONE * 0.15
    Voyage.wake(self, ship, "planetary", tone)
    riders.append({"node": ship, "trip": [s.at, s.to, s.since, s.due]})
  if not mine: continue
  for m in f.space.get("missions", []):
   if not nodes.has(m.target): continue
   var probe = craft("probe", tone)
   moving.add_child(probe)
   probe.scale = Vector3.ONE * 0.1
   probe.add_child(badge(sim.Emblems.of("Satellite"), Color("ffdc78"), 0.00026, 70))
   riders.append({"node": probe, "trip": [system.home_body(), m.target, m.launched, m.arrive]})
  for w in r.work:
   if R.PROJECTS[w.kind][0] != "planetary" or not nodes.has(w.place): continue
   var home = system.home_body()
   var tug = craft("ship", tone)
   moving.add_child(tug)
   tug.scale = Vector3.ONE * 0.1
   tug.add_child(badge(sim.Emblems.of(w.kind), Color("ffdc78"), 0.0003, 70))
   var since = w.get("since", w.due - R.PROJECTS[w.kind][5])
   if w.kind in ["Asteroid capture", "Comet harvest"]:
    # Out empty, home again with the rock in tow.
    var rock = ball(0.42, stone_mat(), 28)
    rock.scale = Vector3(1.2, 0.85, 1.0)
    rock.position = Vector3(0, 0, 0.9)
    tug.add_child(rock)
    riders.append({"node": tug, "round": [home, w.place, since, w.due], "rock": rock})
   elif w.kind == "Giant skimming":
    riders.append({"node": tug, "skim": w.place})
    tug.add_child(flare(1.6, Color(1.0, 0.7, 0.4, 0.8)))
   elif w.kind == "Grand tour" and system.own: riders.append({"node": tug, "tour": [since, w.due]})
   else: riders.append({"node": tug, "place": w.place, "far": size_of(w.place) * 1.9, "from": 0.0, "lean": 0.4, "pace": 0.2, "lift": 0.0})
  if system.own and (r.get("guard", 0) or "Planetary defense" in r.done) and "Deflector array" not in r.built.get(system.bodies[2].name, []):
   var shell = Bulwark.cage(self, size_of(system.bodies[2].name) * 1.32, "planetary", tone)
   moving.add_child(shell)
   riders.append({"node": shell, "place": system.bodies[2].name, "far": 0.0, "from": 0.0, "lean": 0.0, "pace": 0.0, "lift": 0.0})
 var held_ = realm.seats(sim, self, "planetary")
 realm.clothe(sim, self, held_)
 hold(held_)
 # Corsairs and others who fly between these worlds, what is about to befall them, and marvels.
 for who in sim.Starfolk.ours(sim, "planetary"): for x in sim.Starfolk.row(sim, who).fleet:
  if not nodes.has(x.at): continue
  var tone = Color(sim.Starfolk.row(sim, who).color)
  var ship = Node3D.new()
  ship.add_child(stranger(who, x.unit.kind, tone))
  plates.guests.append({"node": ship, "unit": x.unit, "kind": x.unit.kind, "name": who, "col": tone, "foe": sim.Starfolk.hostile(sim, sim.p, who), "hp": x.unit.get("hp", 100), "place": "" if x.to else x.at})
  if not x.to: hang.call(ship, x.at, 0.125)
  elif nodes.has(x.to):
   moving.add_child(ship)
   ship.scale = Vector3.ONE * 0.15
   Voyage.wake(self, ship, "planetary", tone)
   riders.append({"node": ship, "trip": [x.at, x.to, x.since, x.due]})
 for e in sim.Tempests.all(sim): if e.scale == "planetary" and nodes.has(e.place) and sim.Tempests.seen(sim, sim.p, e):
  var row = sim.Tempests.KINDS[e.kind]
  var sign_ = Node3D.new()
  if sim.Tempests.raging(sim, e): sign_.add_child(flare(size_of(e.place) * 9.0 + 1.0, Color(Color(row[10]), 0.7)))
  plates.sign_(e.place, "../production/" + row[9], Color(row[10]).lightened(0.2))
  moving.add_child(sign_)
  riders.append({"node": sign_, "place": e.place, "far": 0.0, "from": 0.0, "lean": 0.0, "pace": 0.0, "lift": 0.0})
 if system.own: for place in sim.Finds.marvels(sim): if nodes.has(place) and sim.p.space.probed.has(place):
  var row = sim.Finds.MARVELS[sim.Finds.marvel(sim, place)]
  plates.sign_(place, "../production/" + row[3], Color(row[4]).lightened(0.2))
 # Whoever lives here has ships of their own, once they have learned to build them.
 var q = sim.Aliens.of(sim, name)
 var seat = system.bodies.filter(func(b): return b.get("living", false))
 if q and seat and sim.Aliens.starfaring(sim, q) and not R.held(sim, sim.p, name): for k in 3: hang.call(craft(["gate", "warship", "synchrotron"][k], Color(q.color)), seat[0].name, 0.22)
 settled_plates()
 under_way()

## A burn as a craft sets out or comes in. Between the two the turn clock carries it along its way.
var was_under = {}
func under_way():
 var now = {}
 for f in sim.players: if f.has("realm"): for s in f.realm.fleet: if s.scale == "planetary" and crew.has(s.unit.uid) and nodes.has(s.at):
  now[s.unit.uid] = s.to != ""
  if was_under.has(s.unit.uid) and was_under[s.unit.uid] != now[s.unit.uid] and is_visible_in_tree():
   var at = nodes[s.at].global_position + Vector3(0, size_of(s.at) * 1.5, 0)
   if s.to: Voyage.leave(self, at, 0.3, "planetary")
   else: Voyage.arrive(self, at, 0.3, "planetary")
 was_under = now

## The same bounded territory as among the stars. Each settled world holds the space round it, and in the system of another
## star whoever holds that star holds everything out to the last lane, but for the worlds that others have settled.
func hold(seats):
 var out = []
 var cell = 0.3
 var whole = 0.0
 if not system.own:
  for b in system.bodies: whole = maxf(whole, scale_au(b.a) + 1.4)
  cell = maxf(0.3, whole / 17.0)
 var first = {}
 for s in seats:
  var lord = whole > 0.0 and (s[0] == system.home_body() or s[0] == system.key) and not first.has(s[1]) and (s[1] is String or sim.players[s[1]].get("stars", {}).get("colonies", {}).has(system.star.name) or sim.Realms.held(sim, sim.players[s[1]], system.star.name))
  if lord:
   first[s[1]] = true
   out.append([system.key, s[1], s[2], whole, true])
  if nodes.has(s[0]) and s[0] != system.key: out.append([s[0], s[1], s[2], maxf(cell * 2.1, clampf(0.85 + size_of(s[0]) * 1.9, 1.1, 3.6)), false])
 realm.claim(out, 1.6, cell)

func settled_plates(): plates.settle("planetary")

## The wonders keep their names, so that the camera can find them when they are raised.
func named(node, k):
 node.set_meta("wonder", k)
 return node

## A cloud of mirrors around the star.
func swarm(tone):
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.mesh = brick(Vector3(0.12, 0.12, 0.006))
 mm.instance_count = 520
 for k in 520:
  var y = 1.0 - 2.0 * (k + 0.5) / 520.0
  var a = k * 2.399963
  var v = Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
  mm.set_instance_transform(k, Transform3D(Basis.looking_at(-v, Vector3.UP if absf(v.y) < 0.95 else Vector3.RIGHT), v * nodes[system.key].get_meta("wide", SUN) * (1.45 + 0.12 * (k % 3))))
 var inst = MultiMeshInstance3D.new()
 inst.multimesh = mm
 inst.material_override = skin(Color("d9b56a").lerp(tone, 0.25), 0.85, 0.35)
 moving.add_child(inst)
 riders.append({"node": inst, "swarm": true})

func between(a, b, since, due, turn):
 var f = clampf((turn - since) / maxf(0.01, due - since), 0.0, 1.0)
 var from = spot_of(a, since)
 var to = spot_of(b, due)
 var side = Vector3(from.z - to.z, 0, to.x - from.x) * 0.1
 var mid = (from + to) / 2.0 + side + Vector3(0, from.distance_to(to) * 0.08, 0)
 return from.lerp(mid, f).lerp(mid.lerp(to, f), f)

## Ways under way are drawn as arrows over the map (src/spacearrows.gd), which follow the worlds as they go round.
func path(_a, _b, _since, _due, _col): pass

const Bulwark = preload("res://src/bulwark.gd")
func strike(place, down = false):
 if not nodes.has(place): return
 guard_up(nodes[place], size_of(place) * 1.32, "planetary", place)
 var at = nodes[place].global_position
 var wide = size_of(place)
 # Ships meet on the near side of a world, where they can be seen. Bombs fall on the world itself.
 if not down: at += ((cam.global_position - at).normalized() + Vector3(0, 0.25, 0)) * wide * 1.15
 fight(at, wide * (1.3 if down else 0.85), Color(1.0, 0.5, 0.25), down)

func place():
 var turn = shown_turn if shown_turn >= 0.0 else float(sim.turn)
 # Close pairs of suns would stand still if they moved with the turns alone, so they go round while you watch too.
 Suns.move(rig, turn + spin * 0.04, spin)
 for b in system.bodies:
  if b.kind == "Belt":
   belt.rotation.y = -turn * 0.05
   continue
  var n = nodes[b.name]
  n.position = body_pos(b, turn)
  orbits[b.name].set_shader_parameter("at", fposmod(system.angle(b, turn) / TAU, 1.0))
  var d = dress[b.name]
  # A world held fast shows its star one face for ever. The others turn at their own pace.
  var t_ = Starkinds.turning(b)
  d.ball.rotation.y = atan2(-n.position.x, -n.position.z) if t_.held else spin * clampf(0.9 / maxf(0.5, t_.day), 0.05, 0.8)
  if d.has("ring"):
   d.ring.set_shader_parameter("middle", n.position)
   d.ice.set_shader_parameter("middle", n.position)
   d.mat.set_shader_parameter("middle", n.position)
   d.mat.set_shader_parameter("pole", d.axis.global_basis.y.normalized())
  if b.kind == "Comet":
   var away = n.position.normalized()
   var near = clampf(16.0 / maxf(4.0, n.position.length()), 0.35, 1.7)
   for k in 2:
    var t = n.get_node("Tail%d" % k)
    var dir = away if k == 0 else (away + Vector3(-away.z, 0, away.x) * -0.35).normalized()
    t.basis = Basis(Quaternion(Vector3.DOWN, dir)).scaled(Vector3.ONE * near)
  for moon in b.moons:
   nodes[moon.name].position = system.moon_way(b, moon, turn)
   nodes[moon.name].rotation.y = -(moon.phase + TAU * turn / moon.period)
 var here = float(sim.turn) + fposmod(turn, 1.0) * 0.0 + (turn - float(sim.turn))
 for e in riders:
  if e.has("fixed"):
   e.node.position = Vector3.ZERO if e.fixed == system.key else nodes[e.fixed].global_position
   e.node.rotate_object_local(Vector3.UP, get_process_delta_time() * e.spin)
  elif e.has("swarm"): e.node.rotation.y = spin * 0.06
  elif e.has("place"):
   var a = e.from + spin * e.pace
   var at = spot_of(e.place, turn) if e.place == system.key or not nodes.has(e.place) else nodes[e.place].global_position
   if e.has("plane"):
    e.node.position = at + e.plane * Vector3(cos(a), 0, sin(a)) * e.far
    e.node.look_at(e.node.position + e.plane * Vector3(-sin(a), 0, cos(a)), e.plane * Vector3.UP)
    continue
   e.node.position = at + Vector3(cos(a), sin(a) * e.lean, sin(a)) * e.far
   if e.far > 0.0: e.node.look_at(e.node.position + Vector3(-sin(a), cos(a) * e.lean, cos(a)))
  elif e.has("trip"): fly(e.node, between(e.trip[0], e.trip[1], e.trip[2], e.trip[3], here), between(e.trip[0], e.trip[1], e.trip[2], e.trip[3], here + 0.05), spot_of(e.trip[1], e.trip[3]))
  elif e.has("round"):
   var r = e.round
   var half = (r[2] + r[3]) / 2.0
   var back = here > half
   e.rock.visible = back
   if back: fly(e.node, between(r[1], r[0], half, r[3], here), between(r[1], r[0], half, r[3], here + 0.05), spot_of(r[0], r[3]))
   else: fly(e.node, between(r[0], r[1], r[2], half, here), between(r[0], r[1], r[2], half, here + 0.05), spot_of(r[1], half))
  elif e.has("skim"):
   var a = spin * 0.25
   var r = size_of(e.skim) * (1.03 + 0.35 * absf(sin(a * 0.5)))
   e.node.position = nodes[e.skim].global_position + Vector3(cos(a), 0.15, sin(a)) * r
   e.node.look_at(e.node.position + Vector3(-sin(a), 0, cos(a)))
  elif e.has("tour"):
   var stops = ["Home", "Rust", "Titanus", "Ochre", "Glacier", "Rime"]
   var f = clampf((here - e.tour[0]) / maxf(1.0, e.tour[1] - e.tour[0]), 0.0, 0.999) * (stops.size() - 1)
   var a = spot_of(system.bodies[2].name if int(f) == 0 else system.part(stops[int(f)]), here)
   var b = spot_of(system.part(stops[int(f) + 1]), here)
   fly(e.node, a.lerp(b, fposmod(f, 1.0)) + Vector3(0, 0.5, 0), b, b)

func fly(node, at, ahead, goal):
 node.position = at
 var way = ahead if at.distance_to(ahead) > 0.0005 else goal
 if at.distance_to(way) > 0.0005 and absf((way - at).normalized().y) < 0.99: node.look_at(way)

func _process(delta):
 if not visible or system == null: return
 spin += delta * (5.0 if is_instance_valid(film) and film.busy() else 1.0)
 # The clock runs a little way into the turn and waits there; a new turn carries every world onward.
 var goal = float(sim.turn) + 0.45
 if shown_turn < 0.0 or absf(goal - shown_turn) > 12.0: shown_turn = float(sim.turn)
 shown_turn = move_toward(shown_turn, goal, delta * maxf(0.012, (goal - shown_turn - 0.45) * 0.9))
 place()
 if DisplayServer.get_name() != "headless": paint_faces()
 var at = nodes[selected].global_position if follow and selected and nodes.has(selected) else Vector3.ZERO
 var near = size_of(selected) * 2.4 if follow and selected else 4.0
 bounds[0] = maxf(0.5, near)
 distance = maxf(distance, bounds[0])
 aim(delta, at)

## Swing round to the side of a world that the star lights.
func face_light():
 if selected in ["", system.key] or not nodes.has(selected): return
 var p = spot_of(selected, shown_turn if shown_turn >= 0.0 else float(sim.turn))
 turn_to = atan2(-p.z, -p.x) + 0.85

func pick(pt):
 var best = super(pt)
 if best: return best
 for b in system.bodies:
  if b.kind != "Belt": continue
  var from = cam.project_ray_origin(pt)
  var way = cam.project_ray_normal(pt)
  if absf(way.y) < 0.01: continue
  var hit = from - way * from.y / way.y
  if (hit - from).dot(way) > 0 and absf(hit.length() - b.far) < 0.9: return b.name
 return ""
