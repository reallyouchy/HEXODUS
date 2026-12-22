extends Node3D
const Ground = preload("res://src/ground.gd")
const Almanac = preload("res://src/almanac.gd")
const Planet = preload("res://src/planet.gd")
const R = 10.0
var sim
var w
var surface_heights = PackedFloat32Array()
var shell = Node3D.new()
var cam = Camera3D.new()
var sun = DirectionalLight3D.new()
var kit = preload("res://art/kit.glb").instantiate()
var meshmat = StandardMaterial3D.new()
var meshes = {}
var crowd = {}
var maps = Node3D.new()
var actors = Node3D.new()
var ring = MeshInstance3D.new()
var figures = []
var lat = 0.23
var lon = 0.0
var range_now = 6.4
var distance = 6.4
var title = true
var zooming = false
var phase = 0.0
var night = 0.0
var cycle = true
var lens = 0
var season = 0
var time = 0.0
var current = -1
var focus_lon = 0.0
var focus_lat = 0.0
var auto_orbit = false
var glide = 7.0
## Cinematic controls: camera heading around the focus, shake strength, forced night and tilt.
var heading = 0.0
var shake = 0.0
var night_override = -1.0
var tilt_override = -1.0
var orbit_return = false
var cached = {}
var cached_vision = {}
var prop_mat = ShaderMaterial.new()
var dim_mesh
var dim_wood
var title_cloud
var cloud_mesh = SphereMesh.new()
var world_env = WorldEnvironment.new()
var halo = MeshInstance3D.new()
## Showcase: an explored view of another world with the in-game camera and no units.
var showcase = false
var quality = 1 if OS.has_feature("web") else 2
var sky_mat = ShaderMaterial.new()
var sky_dome = MeshInstance3D.new()
var camera_lift = 0.0
var storm = 0.0
var flash = 0.0
var full_sight = false
var weather_active = false
var local_weather = ""
var center_id = 0
var horizon = true
var fixed_hour = -1.0

var clock = -1.0
var motion = true
var quick = false

func set_quality(level):
 quality = clampi(level, 0, 3)
 sun.shadow_enabled = quality >= 2

 sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if quality == 3 else (DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if quality == 2 else DirectionalLight3D.SHADOW_ORTHOGONAL)
 sun.shadow_blur = 1.6 if quality >= 2 else 1.0
 terrain_mat.set_shader_parameter("detail_level", float(quality))
 world_env.environment.glow_enabled = quality >= 2
 if w and is_same(built_tiles, w.tiles):
  built_tiles = null
  rebuild()


func _ready():
 add_child(shell)
 shell.add_child(maps)
 shell.add_child(groves)
 for i in 9:
  var mat = ShaderMaterial.new()
  mat.shader = preload("res://art/woodland.gdshader")
  mat.set_shader_parameter("leafy", 1.0 if i < 2 or i > 4 else 0.0)
  mat.set_shader_parameter("deciduous", 1.0 if i in [1, 6, 8] else 0.0)
  mat.set_shader_parameter("pole", 1.0 if i in [5, 6] else (-1.0 if i in [7, 8] else 0.0))
  mat.set_shader_parameter("graze", 1.0 if i == 3 else 0.0)
  mat.set_shader_parameter("bird", 1.0 if i == 4 else 0.0)
  grove_mats.append(mat)
 flame_mat.shader = preload("res://art/fire.gdshader")
 smoke_mat.shader = preload("res://art/smoke.gdshader")
 smoke_mat.set_shader_parameter("vapor", preload("res://art/vapor.png"))
 spray_mat = smoke_mat.duplicate()
 spray_mat.set_shader_parameter("spray", true)
 shell.add_child(actors)
 shell.add_child(ring)
 add_child(cam)
 cam.fov = 39.0
 cam.near = 0.08
 cam.far = 190
 add_child(sun)
 sun.light_color = Color("ffefcf")
 sun.shadow_enabled = true
 sun.directional_shadow_max_distance = 33.0
 sun.shadow_bias = 0.05
 sun.shadow_normal_bias = 0.68
 sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
 var env = Environment.new()
	# Stars and the Milky Way on a sky that turns with the planet.
 env.background_mode = Environment.BG_SKY
 env.sky = Sky.new()
 var stars = ShaderMaterial.new()
 stars.shader = preload("res://art/stars.gdshader")
 env.sky.sky_material = stars
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color("bdcee9")
 env.ambient_light_energy = 0.72
	# Warm, painterly grade: filmic tonemap, soft glow, a little contrast and saturation.
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure = 0.83
 env.glow_enabled = true
 env.glow_intensity = 0.31
 env.glow_bloom = 0.02
 env.adjustment_enabled = true
 env.adjustment_contrast = 1.09
 env.adjustment_saturation = 0.94

 env.fog_enabled = true
 env.fog_density = 0.0
 env.fog_sky_affect = 0.0
 env.fog_light_color = Color("aebfd2")
 env.fog_sun_scatter = 0.06
 world_env.environment = env
 add_child(world_env)
 shell.add_child(land)
 terrain_mat.shader = preload("res://art/terrain.gdshader")
 terrain_mat.set_shader_parameter("ground", load("res://art/ground_albedo.webp"))
 terrain_mat.set_shader_parameter("ground_n", load("res://art/ground_normal.webp"))
 water_mat.shader = preload("res://art/water.gdshader")
 water_mat.set_shader_parameter("ripples", preload("res://art/vapor.png"))
 sky_mat.shader = preload("res://art/sky.gdshader")
 sky_mat.set_shader_parameter("vapour", preload("res://art/vapor.png"))
 sky_mat.render_priority = -12
 sky_dome.mesh = QuadMesh.new()
 sky_dome.mesh.size = Vector2(2, 2)
 sky_dome.material_override = sky_mat
 sky_dome.extra_cull_margin = 160.0
 sky_dome.cast_shadow = 0
 sky_dome.visible = false
 add_child(sky_dome)
 river_mat.shader = preload("res://art/river.gdshader")
 river_mat.set_shader_parameter("ripples", preload("res://art/vapor.png"))
 cover_mat.shader = preload("res://art/cover.gdshader")
 cover_mat.set_shader_parameter("vapor", load("res://art/vapor.png"))
 cover_mat.render_priority = 2
 water_mat.render_priority = -1
 bank_mat.shader = preload("res://art/cumulus.gdshader")
 bank_mat.set_shader_parameter("vapor", preload("res://art/vapor.png"))
 bank.material_override = bank_mat
 bank.cast_shadow = 0
 shell.add_child(bank)
 veil_mat.shader = preload("res://art/weatherveil.gdshader")
 veil_mat.set_shader_parameter("vapor", preload("res://art/vapor.png"))
 var globe_shell = SphereMesh.new()
 globe_shell.radius = R + 0.72
 globe_shell.height = globe_shell.radius * 2.0
 globe_shell.radial_segments = 96
 globe_shell.rings = 48
 veil.mesh = globe_shell
 veil.material_override = veil_mat
 veil.cast_shadow = 0
 veil.visible = false
 shell.add_child(veil)
 if OS.has_feature("web"):
  sun.shadow_enabled = false
 meshmat.vertex_color_use_as_albedo = true
 meshmat.vertex_color_is_srgb = true
 meshmat.roughness = 0.88
 prop_mat.shader = preload("res://art/remembered.gdshader")
 dim_mesh = prop_mat.duplicate()
 dim_mesh.set_shader_parameter("always_tint", true)
 dim_wood = grove_mats[2].duplicate()
 dim_wood.set_shader_parameter("brightness", 0.0)
 grove_mats.append(dim_wood)
 for pack in [preload("res://art/leaders.glb"), preload("res://art/units.glb"), preload("res://art/fieldwork.glb")]:
  var extra = pack.instantiate()
  for c in extra.get_children():
   c.owner = null
   extra.remove_child(c)
   if not kit.has_node(NodePath(str(c.name))): kit.add_child(c)
   else: c.free()
  extra.free()
 for m in kit.get_children(): meshes[str(m.name)] = m.mesh
 var flora = preload("res://art/flora.glb").instantiate()
 for m in flora.get_children(): if m is MeshInstance3D: meshes[str(m.name)] = m.mesh
 flora.free()
 preload("res://src/botany.gd").add_species(meshes)
 preload("res://src/arbor.gd").add_species(meshes)
 Littoral.grow(meshes)
 cloud_mesh.radius = 0.5
 cloud_mesh.height = 1
 cloud_mesh.radial_segments = 8
 cloud_mesh.rings = 4
 var dome = SphereMesh.new()
 dome.radius = 10.9
 dome.height = 21.8
 dome.radial_segments = 128
 dome.rings = 64
 halo.mesh = dome
 var rim = ShaderMaterial.new()
 rim.shader = preload("res://art/rim.gdshader")
 halo.material_override = rim
 halo.cast_shadow = 0
 shell.add_child(halo)
 shell.add_child(scape)
 scape.setup(self)
 for k in ["Elephantry"]:
  var figure = MeshInstance3D.new()
  figure.name = k
  figure.mesh = scape.meshes["~" + k]
  kit.add_child(figure)
 set_quality(quality)

func _exit_tree():
 kit.free()
 if not storm_node.get_parent(): storm_node.free()
 if not twister_node.get_parent(): twister_node.free()

func pose(normal):
 var x = Vector3.UP.cross(normal)
 if x.length_squared() < 0.0001: x = Vector3.RIGHT
 x = x.normalized()
 return Basis(x, normal, x.cross(normal))

func place(i):
 return w.tiles[i].p * (R + (surface_heights[i] if i < surface_heights.size() else w.tiles[i].height))

func mesh_node(parent, mesh, mat):
 var m = MeshInstance3D.new()
 m.mesh = mesh
 m.material_override = mat
 parent.add_child(m)
 return m

func batch(cell, k, base, x, z, size, yaw = 0.0, factor = Vector3.ONE):
 if w:
  size *= cell_scale()
  x *= cell_scale()
  z *= cell_scale()
 if not crowd.has(k): crowd[k] = []
 var tr = base.translated_local(Vector3(x, 0, z))
 tr.basis = tr.basis * Basis(Vector3.UP, yaw) * Basis.from_scale(factor * size)
 crowd[k].append([tr, cell])

func triangle(st, a, b, c, col, n):
 st.set_color(col)
 st.set_normal(n)
 st.add_vertex(a)
 st.add_vertex(b)
 st.add_vertex(c)

func strip(st, a, b, width, col, n):
 var axis = (b - a).cross(n).normalized() * width
 triangle(st, a - axis, a + axis, b + axis, col, n)
 triangle(st, b + axis, b - axis, a - axis, col, n)

## Cloud heads heaped along the edge of the known world, and the high weather seen from orbit.
var bank = MultiMeshInstance3D.new()
var bank_mat = ShaderMaterial.new()
var veil = MeshInstance3D.new()
var veil_mat = ShaderMaterial.new()
func build_bank():
 var items = []
 if not title and not full_sight and horizon:
  var axis = shell.basis.inverse() * Vector3.BACK
  var scale = cell_scale() * 0.7
  for i in w.tiles.size():
   var t = w.tiles[i]
   if sim.p.seen.has(i) or axis.dot(t.p) < 0.25: continue
   var n = t.corners.size()
   var near = false
   for k in n:
    var a = t.corners[k]
    var b = t.corners[k - 1]
    var o = neighbor(t, (a + b).normalized())
    if not sim.p.seen.has(o): continue
    near = true
    for j in 7:
     var seed_value = fposmod(sin(i * 12.9898 + o * 4.1 + j * 78.233) * 43758.5453, 1.0)
     var low = j < 4
     var f = (j + 0.5) / 4.0 if low else (j - 3.5) / 3.0
     var v = a.lerp(b, f).lerp(t.p, (0.02 if low else 0.16) + 0.12 * seed_value).normalized()
     var size = scale * ((0.40 if low else 0.46) + 0.2 * seed_value)
     items.append([v, (0.12 if low else 0.36) + 0.09 * seed_value, Vector3(1.0, 0.95, 1.0) * size, seed_value, 0.2 if low else 0.8])
   for j in 3 if near else 1:
    var seed_value = fposmod(sin(i * 7.77 + j * 39.4) * 24634.63, 1.0)
    var v = t.p.lerp(t.corners[(j * 2 + int(seed_value * 6.0)) % n], 0.25 + 0.5 * seed_value).normalized()
    items.append([v, 0.40 + 0.05 * seed_value, Vector3(1.25, 0.62, 1.1) * scale * (0.5 + 0.5 * seed_value), seed_value, 0.9])
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_custom_data = true
 var ball = SphereMesh.new()
 ball.radius = 0.5
 ball.height = 1.0
 ball.radial_segments = [10, 14, 20, 26][quality]
 ball.rings = [5, 7, 10, 13][quality]
 mm.mesh = ball
 mm.instance_count = items.size()
 for k in items.size():
  var e = items[k]
  mm.set_instance_transform(k, Transform3D(pose(e[0]) * Basis(Vector3.UP, e[3] * TAU) * Basis.from_scale(e[2]), e[0] * (R + e[1])))
  mm.set_instance_custom_data(k, Color(e[3], e[4], 0, 0))
 bank.multimesh = mm

const LENS_COLORS = [Color("428bc4"), Color("ff7532")]
const HAZARD_COLORS = {"Earthquake": Color("b08a5a"), "Eruption": Color("e8452a"), "Flood": Color("3f8fe0"), "Hurricane": Color("8fd0e8"), "Tsunami": Color("2a6ab8"), "Drought": Color("e8c048"), "Wildfire": Color("f08a2a"), "Blizzard": Color("eef4ff"), "Tornado": Color("9aa0a8")}
const SUB_DESKTOP = 6
const SUB_WEB = 4
var built_tiles = null
var terrain_mat = ShaderMaterial.new()
var water_mat = ShaderMaterial.new()
var river_mat = ShaderMaterial.new()
var cover_mat = ShaderMaterial.new()
var land = Node3D.new()
var state_img
var lens_img
var state_tex
var lens_tex
var scatter = {}
var spots = {}
var caravans = []
var grid = 0.17

func lens_color(i):
 var t = w.tiles[i]
 if lens == 1 and t.owner >= 0: return Color(sim.CIVS[sim.players[t.owner].civ][7])
 if lens == 2: return LENS_COLORS[0].lerp(LENS_COLORS[1], clamp(t.heat, 0.0, 1.0))
 if lens == 3 and sim.shown_res(t): return Color("f0c464")
 if lens >= 5: return lens_cache.get(i, Color(0, 0, 0, 0))
 if lens == 4:
  var r = sim.hazards.risk(w, i)
  if r.is_empty(): return Color(0, 0, 0, 0)
  var top = r.keys()[0]
  for k in r: if r[k] > r[top]: top = k
  return HAZARD_COLORS.get(top, Color.WHITE)
 return Color(0, 0, 0, 0)

## Send the current weather fronts to the cloud shader.
func set_fronts(data):
 weather_active = data[1][0] >= 0.0
 cover_mat.set_shader_parameter("fronts", data[0])
 cover_mat.set_shader_parameter("kinds", data[1])
 build_storm_clouds(data)

var storm_node = MultiMeshInstance3D.new()
var cloud3d_mat = ShaderMaterial.new()
var twister_node = Node3D.new()


func build_storm_clouds(data):
 if cloud3d_mat.shader == null:
  cloud3d_mat.shader = preload("res://art/cloud3d.gdshader")
  storm_node.material_override = cloud3d_mat
  storm_node.cast_shadow = int(quality >= 2)
  shell.add_child(storm_node)
  shell.add_child(twister_node)
 var items = []
 var rng = RandomNumberGenerator.new()
 rng.seed = 17
 for j in data[1].size():
  var kind = int(data[1][j] + 0.5)
  if data[1][j] < -0.5: continue
  var f = data[0][j]
  var c = Vector3(f.x, f.y, f.z).normalized()
  var r = f.w
  var e1 = c.cross(Vector3(0.0013, 1.0, 0.0007)).normalized()
  var e2 = c.cross(e1)
  var count = [26, 22, 18, 40][clampi(kind, 0, 3)]
  if quality == 0: count = int(count * 0.5)
  for k in count:
   var ang = rng.randf() * TAU
   var dist = sqrt(rng.randf()) * r * 0.9
   if kind == 3:

    var arm = float(k % 2) * PI
    var tt = rng.randf()
    dist = r * (0.12 + 0.8 * tt)
    ang = arm + tt * 5.5
   var dir = (c * cos(dist) + (e1 * cos(ang) + e2 * sin(ang)) * sin(dist)).normalized()
   var height = R + 0.5
   if kind == 2: height = R + 0.44
   var size = rng.randf_range(0.18, 0.36) * (1.6 if kind == 1 else 1.0) * (1.3 if kind == 3 else 1.0)
   var anvil = kind == 1 and k % 4 == 0
   var stretch = Ground.cloud_scale(kind, anvil)
   if anvil: height += 0.31
   height += 0.17 * stretch.y * size
   var basis = pose(dir) * Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(stretch * size)
   var dark = [0.25, 0.85, 0.1, 0.6][clampi(kind, 0, 3)] * rng.randf_range(0.7, 1.0)
   items.append([Transform3D(basis, dir * height), Color(dark, rng.randf(), 0.0, 0.0)])
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_custom_data = true
 var sm = SphereMesh.new()
 sm.radius = 0.5
 sm.height = 1.0
 sm.radial_segments = 16
 sm.rings = 6
 mm.mesh = sm
 mm.instance_count = items.size()
 for i in items.size():
  mm.set_instance_transform(i, items[i][0])
  mm.set_instance_custom_data(i, items[i][1])
 storm_node.multimesh = mm
 storm_node.visible = horizon and items.size() > 0


func refresh_twisters():
 if cloud3d_mat.shader == null or not sim: return
 for ch in twister_node.get_children(): ch.queue_free()
 for i in w.tiles.size():
  var t = w.tiles[i]
  if not t.has("twister") or sim.turn - int(t.twister) > 1: continue
  var m = MeshInstance3D.new()
  var cone = CylinderMesh.new()
  cone.top_radius = 0.16
  cone.bottom_radius = 0.025
  cone.height = 0.62
  cone.radial_segments = 10
  cone.rings = 8
  m.mesh = cone
  var mat = cloud3d_mat.duplicate()
  m.material_override = mat
  mat.set_shader_parameter("force_funnel", 1.0)
  var v = t.p
  var h = w.landscape(v, i)[0]
  m.transform = Transform3D(pose(v), v * (R + h + 0.31))
  twister_node.add_child(m)

## Settlement lenses: population, culture, religion, trade, diplomacy and environment.
var lens_cache = {}
func prepare_lens():
 lens_cache.clear()
 if lens < 5 or sim == null: return
 var me = sim.p
 for c in sim.cities:
  var col = Color(0, 0, 0, 0)
  match lens:
   5: col = Color("3a2a5a").lerp(Color("ffd27a"), clamp(c.pop / 16.0, 0.0, 1.0))
   6:
    var top = -1
    var n = 0
    for id in c.culture:
     if c.culture[id] > n:
      n = c.culture[id]
      top = id
    col = Color(sim.CIVS[sim.players[top].civ][7]) if top >= 0 and top < sim.players.size() else Color("8a8a8a")
    col.a = clamp(0.35 + float(n) / max(1, c.pop) * 0.65, 0.0, 1.0)
   7:
    var top = -1
    var n = 0
    for id in c.faith:
     if c.faith[id] > n:
      n = c.faith[id]
      top = id
    col = Color(sim.CIVS[sim.players[top].civ][7]).lerp(Color.WHITE, 0.25) if top >= 0 and top < sim.players.size() and sim.players[top].faith else Color("6a6a6a")
    col.a = clamp(0.3 + float(n) / max(1, c.pop) * 0.7, 0.0, 1.0)
   8:
    if c.owner == me.id: col = Color("f0c464")
    elif c.owner in me.routes: col = Color("67d8c4")
    elif c.owner < sim.players.size() and sim.has_accord(me.id, c.owner, "Sanctions"): col = Color("e07060")
    else: col = Color("4a5560")
   9:
    if c.owner == me.id: col = Color("f0e6c8")
    elif c.owner >= sim.players.size(): col = Color("8a8a8a")
    elif c.owner in me.war: col = Color("e04a3a")
    elif sim.players[c.owner].get("overlord", -1) == me.id: col = Color("5fb6ff")
    elif c.owner in me.allies: col = Color("67d87a")
    elif sim.accords(me).get(c.owner, []).size(): col = Color("c8d86a")
    else: col = Color("b0a080")
   10: col = Color("67d87a").lerp(Color("8a3a2a"), clamp(c.get("pollution", 0.0) / 40.0, 0.0, 1.0))
  for j in sim.territory(c) + [c.at]: lens_cache[j] = col
 if lens == 10:
  for i in w.tiles.size():
   var t = w.tiles[i]
   if t.res in ["Copper", "Tin", "Iron", "Coal", "Oil", "Gold", "Uranium"] and t.has("reserve") and t.reserve < 40 and not lens_cache.has(i): lens_cache[i] = Color("e0a040")

func tint(i):
 var c = lens_color(i)
 return c if c.a > 0 else w.color(w.tiles[i])

## Canonical point on a cell edge so neighboring cells produce bit-identical vertices.
func edge_point(a, b, f):
 if a.x < b.x or (a.x == b.x and (a.y < b.y or (a.y == b.y and a.z < b.z))): return a.lerp(b, f).normalized()
 return b.lerp(a, 1.0 - f).normalized()

## The cloud deck over unexplored land: a blanket that follows the ground a little above it.
var deck_cache = {}
func deck(v, id):
 var key = Vector3i(int(v.x * 20000.0), int(v.y * 20000.0), int(v.z * 20000.0))
 if deck_cache.has(key): return deck_cache[key]

 var h = 0.40 + 0.12 * w.detail.get_noise_3dv(v * 3.1)
 deck_cache[key] = h
 return h

func wedge(center, b, c, i, j, sub):
 if i + j == sub: return edge_point(b, c, float(j) / sub) if j > 0 and i > 0 else (b if j == 0 else c)
 if i == 0 and j == 0: return center
 return (center + (b - center) * (float(i) / sub) + (c - center) * (float(j) / sub)).normalized()

## Averaged face normals across every wedge that shares a point, so the land shades smoothly.
# Close-up terrain ------------------------------------------------------------------------------
# Rough tiles under a low camera get a copy with several times the triangles. It is sampled a few
# milliseconds at a time, meets its neighbours exactly along the rim, and then replaces the original.
## Where each tile's vertices start and end in the everyday mesh.
var first_of = {}
var keep_v = PackedVector3Array()
var keep_n = PackedVector3Array()
var keep_sub = 7
var fine_tiles = {}
var fine_job = null
var fine_layouts = {}
const FINE = [1, 3, 4, 5]
const FINE_CAP = [0, 14, 26, 40]

func fine_reset():
 for k in fine_tiles: if is_instance_valid(fine_tiles[k]): fine_tiles[k].queue_free()
 fine_tiles.clear()
 fine_job = null

func refine(budget = 5000):
 if quality < 1 or title or not horizon or first_of.is_empty(): return
 var began = Time.get_ticks_usec()
 if fine_job == null:
  var want = []
  if range_now < 6.5:
   var axis = shell.basis.inverse() * Vector3.BACK
   for i in w.tiles.size():
    var d = axis.distance_to(w.tiles[i].p) / w.spacing
    if d > 4.4 or not sim.p.seen.has(i): continue
    var t = w.tiles[i]
    var shore = t.water and t.adj.any(func(a): return not w.tiles[a].water)
    if t.water and not shore and t.kind != "Lake" and t.bio != "Sea ice" and t.get("natural_id", 0) <= 0: continue
    var rough = 1.6 if t.kind in ["Mountains", "Volcano"] or t.get("natural_id", 0) > 0 or t.bio == "Sea ice" else (1.0 if t.kind == "Hills" or t.get("cliff", false) or t.river >= 0 or shore else 0.3)
    want.append([d - rough, i])
   want.sort_custom(func(a, b): return a[0] < b[0])
   want = want.slice(0, FINE_CAP[quality])
  var next = -1
  for e in want: if not fine_tiles.has(e[1]):
   next = e[1]
   break
  if next < 0: return
  if fine_tiles.size() >= FINE_CAP[quality]:
   var wanted = want.map(func(e): return e[1])
   var changed = false
   for k in fine_tiles.keys(): if k not in wanted:
    fine_tiles[k].queue_free()
    fine_tiles.erase(k)
    scape.stamp_mark(k)
    changed = true
   if changed: scape.pad_tex.update(scape.pad_img)
  fine_job = {"id": next, "wedge": 0, "at": 0, "v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "u": PackedVector2Array(), "u2": PackedVector2Array(), "f": PackedFloat32Array(), "i": PackedInt32Array(), "rim": {}}
 while Time.get_ticks_usec() - began < budget:
  if fine_step(fine_job):
   fine_finish(fine_job)
   fine_job = null
   return

func fine_step(job):
 var t = w.tiles[job.id]
 var sides = t.corners.size()
 if job.wedge >= sides: return true
 var much = FINE[quality]
 var sub = keep_sub * much
 if not fine_layouts.has(sub): fine_layouts[sub] = fan_layout(sub, sub + 3)
 var layout = fine_layouts[sub]
 var rows = layout[0]
 var last = first_of[job.id][0]
 if job.at == 0:
  job.base = job.v.size()
  job.index = {}
  # Each wedge of the everyday mesh ends in its rim, sub + 1 vertices long.
  var span = (first_of[job.id][1] - last) / sides
  job.edge = last + span * (job.wedge + 1) - keep_sub - 1
  job.other = neighbor(t, (t.corners[job.wedge] + t.corners[job.wedge - 1]).normalized())
 var b = t.corners[job.wedge]
 var c = t.corners[job.wedge - 1]
 var stop = mini(job.at + 12, layout[1].size())
 while job.at < stop:
  var ij = layout[1][job.at]
  job.at += 1
  var i = ij.x
  var j = ij.y
  job.index[ij] = job.v.size() - job.base
  var v
  var pin = null
  if i == rows:
   var k = mini(j / much, keep_sub - 1)
   var f = j / float(much) - k
   pin = [keep_v[job.edge + k].lerp(keep_v[job.edge + k + 1], f), keep_n[job.edge + k].lerp(keep_n[job.edge + k + 1], f).normalized()]
   v = pin[0].normalized()
  elif i == 0: v = t.p
  else: v = t.p.lerp(b if j == 0 else (c if j == mini(i, sub) else edge_point(b, c, float(j) / mini(i, sub))), float(i) / rows).normalized()
  var s = w.landscape(v, job.id)
  if pin:
   job.rim[job.v.size()] = pin[1]
   job.v.append(pin[0])
  else: job.v.append(v * (R + s[0]))
  job.n.append(v)
  var col = s[1]
  col.a = s[2]
  job.c.append(col)
  for q in [s[4].x, s[4].y, s[4].z, s[4].w]: job.f.append(q)
  var coord = Vector2(job.id, job.other)
  var vent = t.kind == "Volcano"
  if vent or t.get("natural_id", 0) > 0:
   var local = pose(t.p).inverse() * (v - t.p)
   coord += Vector2(local.x, local.z) * (0.5 / w.spacing)
  job.u.append(coord)
  job.u2.append(Vector2(1.0 - float(i) / rows, s[3] + (3.0 if vent else 0.0) + 100.0))
 if job.at >= layout[1].size():
  var base = job.base
  var flip = ((job.v[base + job.index[Vector2i(1, 0)]] - job.v[base]).cross(job.v[base + job.index[Vector2i(1, 1)]] - job.v[base])).dot(t.p) > 0
  for tri in layout[2]:
   var a0 = base + job.index[tri[0]]
   var a1 = base + job.index[tri[1]]
   var a2 = base + job.index[tri[2]]
   if flip: job.i.append_array([a0, a2, a1])
   else: job.i.append_array([a0, a1, a2])
  job.wedge += 1
  job.at = 0
 return false

func fine_finish(job):
 smooth_normals(job.v, job.n, job.i)
 for k in job.rim: job.n[k] = job.rim[k]
 var node = mesh_node(land, arrays_mesh(job.v, job.n, job.c, job.u, job.u2, job.i, job.f), terrain_mat)
 node.cast_shadow = int(quality >= 2)
 fine_tiles[job.id] = node
 scape.stamp_mark(job.id)
 scape.pad_tex.update(scape.pad_img)

func smooth_normals(tv, tn, ti):
 var acc = {}
 for k in range(0, ti.size(), 3):
  var a = tv[ti[k]]
  var n = (tv[ti[k + 1]] - a).cross(tv[ti[k + 2]] - a)
  if n.dot(a) < 0.0: n = -n
  for q in 3:
   var p = tv[ti[k + q]]
   acc[p] = acc.get(p, Vector3.ZERO) + n
 for i in tv.size():
  var n = acc.get(tv[i], tn[i])
  tn[i] = n.normalized()

var patches = []
const SCATTER_CAP = 1300
const SCATTER_TRIANGLES = 330000

func local_indices(indices, begin, end, base):
 var local = indices.slice(begin, end)
 for j in local.size(): local[j] -= base
 return local

func update_visibility():
	# Conservative spherical horizon. Include tall peaks and the exploration deck.
 var eye = shell.to_local(cam.global_position)
 var limit = acos(clampf(9.96 / eye.length(), 0.0, 1.0))
 var dir = eye.normalized()
 var planes = cam.get_frustum()
 for patch in patches:
  var group = patch[0]
  group.visible = dir.dot(patch[1]) >= cos(minf(PI, limit + patch[2]))
  if not group.visible: continue
  var box = shell.global_transform * patch[5]
  for plane in planes:
   if plane.distance_to(box.get_center()) > box.size.dot(plane.normal.abs()) * 0.5:
    group.visible = false
    break
  if group.visible:
   var near = quality >= 2 or (shell.basis.inverse() * Vector3.BACK).angle_to(patch[1]) < 0.36 and range_now < 9.0
   for pair in patch[3]:
    pair[0].visible = near
    pair[1].visible = not near

## Radial subdivisions preserve a common edge vertex count across quality levels.
## Every successive row adds one segment up to the shared outer resolution.
func fan_layout(sub, rows):
 var points = [Vector2i(0, 0)]
 var faces = []
 for r in range(1, rows + 1):
  var width = mini(r, sub)
  for j in width + 1:
   points.append(Vector2i(r, j))
   if j == 0: continue
   faces.append([Vector2i(r - 1, j - 1), Vector2i(r, j - 1), Vector2i(r, j)])
   if j <= mini(r - 1, sub):
    faces.append([Vector2i(r - 1, j - 1), Vector2i(r, j), Vector2i(r - 1, j)])
 return [rows, points, faces]


func vis_h(x): return Planet.lift(x)
func build_world():
 patches.clear()
 first_of.clear()
 built_tiles = w.tiles
 surface_heights.resize(w.tiles.size())
 deck_cache.clear()
 for child in land.get_children():
  land.remove_child(child)
  child.queue_free()
 # The everyday mesh stays modest; refine() lays a much finer one under a low camera.
 var sub = [3, 5, 6, 7][quality]
 if w.tiles.size() > 3000: sub = [2, 3, 4, 4][quality]
 horizon = w.opts.get("type", "earth") in ["earth", "terra"]
 terrain_mat.set_shader_parameter("alien", not horizon)
 terrain_mat.set_shader_parameter("cell_width", w.spacing * R)
 var cache = {}
 var tv = PackedVector3Array()
 var tn = PackedVector3Array()
 var tc = PackedColorArray()
 var climate = PackedFloat32Array()
 var tu = PackedVector2Array()
 var tu2 = PackedVector2Array()
 var ti = PackedInt32Array()
 var coarse = PackedInt32Array()
 var sea_coarse = PackedInt32Array()
 var wv = PackedVector3Array()
 var wn = PackedVector3Array()
 var wu = PackedVector2Array()
 var wu2 = PackedVector2Array()
 var wc = PackedColorArray()
 var wi = PackedInt32Array()
 var cv = PackedVector3Array()
 var cn = PackedVector3Array()
 var cu = PackedVector2Array()
 var cu2 = PackedVector2Array()
 var ci = PackedInt32Array()
 var layouts = [fan_layout(sub, sub), fan_layout(sub, sub + 6 + quality), fan_layout(sub, sub + 9 + quality), fan_layout(sub, sub + 3 + quality)]
 var cloud_tris = []
 for i in 2:
  for j in 2 - i:
   cloud_tris.append([Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i, j + 1)])
   if i + j < 1: cloud_tris.append([Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)])
	# Keep common normals even across patch boundaries, then slice for GPU culling.
 var regions = {}
 for i in w.tiles.size():
  var key = Vector3i(((w.tiles[i].p + Vector3.ONE) * 2.49).floor())
  if not regions.has(key): regions[key] = []
  regions[key].append(i)
 var ranges = []
 var arch_normals = {}
 for bucket in regions.values():
  var start = [tv.size(), ti.size(), wv.size(), wi.size(), cv.size(), ci.size(), coarse.size(), sea_coarse.size()]
  var axis = Vector3.ZERO
  for i in bucket: axis += w.tiles[i].p
  axis = axis.normalized()
  var radius = 0.0
  for id in bucket:
   radius = maxf(radius, axis.angle_to(w.tiles[id].p))
   var t = w.tiles[id]
   var corners = t.corners
   var vent = t.kind == "Volcano" and horizon

   var shoreline = t.form == "Coast" or t.get("cliff", false) or (t.water and t.kind != "Lake" and t.adj.any(func(a): return not w.tiles[a].water)) or t.kind == "Lake" or t.adj.any(func(a): return w.tiles[a].kind == "Lake") or t.bio == "Sea ice" or (t.water and t.adj.any(func(a): return w.tiles[a].bio == "Sea ice"))
   var first = tv.size()
   var landmark = t.get("natural_id", 0) > 0 and horizon
   var layout = layouts[2 if vent or landmark else (1 if t.kind == "Mountains" or shoreline else (3 if (t.river >= 0 or t.kind == "Hills" or t.bio in Planet.WETLANDS or t.bio in Littoral.MARINE or t.get("islet", false)) else 0))]
   var rows = layout[0]
   var tris = layout[2]
   var axes = pose(t.p)
   surface_heights[id] = t.height if t.water else maxf(0.005, w.landscape(t.p, id)[0])

   var edge_nbr = []
   var seaward = false
   for k in corners.size():
    var o = neighbor(t, (corners[k] + corners[k - 1]).normalized())
    edge_nbr.append(o)
    if o >= 0 and w.tiles[o].water and w.tiles[o].kind != "Lake": seaward = true
   var coast_tile = not t.water and seaward
   var lake_tile = not t.water and not seaward and t.adj.any(func(a): return w.tiles[a].kind == "Lake")
   for k in corners.size():
    var b = corners[k]
    var c = corners[k - 1]
    var other = neighbor(t, (b + c).normalized())
    var index = {}
    var base = tv.size()
    var wet_base = wv.size()
    var lowest = 9.0
    var pts = []
    for ij in layout[1]:
     var i = ij.x
     var j = ij.y
     var v = t.p
     if i > 0:
      var rim = b if j == 0 else (c if j == mini(i, sub) else edge_point(b, c, float(j) / mini(i, sub)))
      v = rim if i == rows else t.p.lerp(rim, float(i) / rows).normalized()
     var s = cache.get(v)
     if s == null:
      s = w.landscape(v, id)
      cache[v] = s
     var h = s[0]
     lowest = min(lowest, h)
     index[Vector2i(i, j)] = tv.size() - base
     pts.append([v, h, s, float(i) / rows])
     tv.append(v * (R + h))
     tn.append(v)
     var col = s[1]
     col.a = s[2]
     tc.append(col)
     var rock = s[4]
     climate.append(rock.x)
     climate.append(rock.y)
     climate.append(rock.z)
     climate.append(rock.w)
     var coord = Vector2(id, other)
     if vent or landmark:
      var local = axes.inverse() * (v - t.p)
      coord += Vector2(local.x, local.z) * (0.5 / w.spacing)
     tu.append(coord)
     tu2.append(Vector2(1.0 - float(i) / rows, s[3] + (3.0 if vent else 0.0)))
    var flip = ((tv[base + index[Vector2i(1, 0)]] - tv[base]).cross(tv[base + index[Vector2i(1, 1)]] - tv[base])).dot(t.p) > 0
    for tri in tris:
     var a0 = base + index[tri[0]]
     var a1 = base + index[tri[1]]
     var a2 = base + index[tri[2]]
     if flip: ti.append_array([a0, a2, a1])
     else: ti.append_array([a0, a1, a2])

    var rim_base = tv.size() - sub - 1
    for j in sub:
     var a = rim_base + j
     if flip: coarse.append_array([base, a + 1, a])
     else: coarse.append_array([base, a, a + 1])
    var level = vis_h(t.level) if t.kind == "Lake" else 0.0
    if t.get("oasis", false): level = vis_h(w.oasis_level(t))
    if lake_tile:
     level = -1.0
     for o in [edge_nbr[k], edge_nbr[k - 1], edge_nbr[(k + 1) % corners.size()]]:
      if o >= 0 and w.tiles[o].kind == "Lake": level = maxf(level, vis_h(w.tiles[o].level))


    if (lowest < level + 0.012 or (coast_tile and level == 0.0)) and w.opts.get("type", "earth") in ["earth", "terra"]:
     for j in sub:
      var a = wet_base + rim_base - base + j
      if flip: sea_coarse.append_array([wet_base, a + 1, a])
      else: sea_coarse.append_array([wet_base, a, a + 1])
     for q in pts:
      wv.append(q[0] * (R + level))
      wn.append(q[0])
      var sea = w.sea_mix(q[0], id)
      wc.append(sea[0])
      wu.append(Vector2(id, sea[1]))
      wu2.append(Vector2(Ground.shelf_depth(w, q[0], maxf(0.0, level - q[1])) if level == 0.0 else maxf(0.0, level - q[1]), q[2][3]))
     for tri in tris:
      var a0 = wet_base + index[tri[0]]
      var a1 = wet_base + index[tri[1]]
      var a2 = wet_base + index[tri[2]]
      if flip: wi.append_array([a0, a2, a1])
      else: wi.append_array([a0, a1, a2])
    var cloud_base = cv.size()
    var cidx = {}
    for i in 3:
     for j in 3 - i:
      var v = wedge(t.p, b, c, i, j, 2)
      cidx[Vector2i(i, j)] = cv.size() - cloud_base
      cv.append(v * (R + deck(v, id)))
      cn.append(v)
      cu.append(Vector2(id, other))
      cu2.append(Vector2(1.0 - (i + j) / 2.0, 0.0))
    for tri in cloud_tris:
     var a0 = cloud_base + cidx[tri[0]]
     var a1 = cloud_base + cidx[tri[1]]
     var a2 = cloud_base + cidx[tri[2]]
     if flip: ci.append_array([a0, a2, a1])
     else: ci.append_array([a0, a1, a2])
   first_of[id] = [first, tv.size()]
   if horizon and w.arch_site(id): add_arch(id, tv, tn, tc, tu, tu2, climate, ti, arch_normals)
  var bounds = [tv.size(), ti.size(), wv.size(), wi.size(), cv.size(), ci.size(), coarse.size(), sea_coarse.size()]
  ranges.append([start, bounds, axis, radius + w.spacing])
 smooth_normals(tv, tn, ti)
 keep_v = tv
 keep_n = tn
 keep_sub = sub
 fine_reset()
 for k in arch_normals: tn[k] = arch_normals[k]
 for region in ranges:
  var a = region[0]
  var b = region[1]
  var group = Node3D.new()
  land.add_child(group)
  var points = tv.slice(a[0], b[0])
  var high = R + 0.4
  for pt in points: high = maxf(high, pt.length() + 0.56)
  var pairs = []
  var bounds = AABB(points[0], Vector3.ZERO)
  for pt in points: bounds = bounds.expand(pt)
  patches.append([group, region[2], region[3] + acos(9.96 / high), pairs, high, bounds.grow(0.65)])
  var seg = local_indices(ti, a[1], b[1], a[0])
		# Let ridges cast across valleys at the highest detail settings.
  mesh_node(group, arrays_mesh(points, tn.slice(a[0], b[0]), tc.slice(a[0], b[0]), tu.slice(a[0], b[0]), tu2.slice(a[0], b[0]), seg, climate.slice(a[0] * 4, b[0] * 4)), terrain_mat).cast_shadow = int(quality >= 2)
  var low = mesh_node(group, rim_mesh(tv, tn, tc, tu, tu2, coarse.slice(a[6], b[6]), climate), terrain_mat)
  low.visible = false
  pairs.append([group.get_child(0), low])
  if b[2] > a[2]:
   var water_seg = local_indices(wi, a[3], b[3], a[2])
   mesh_node(group, arrays_mesh(wv.slice(a[2], b[2]), wn.slice(a[2], b[2]), wc.slice(a[2], b[2]), wu.slice(a[2], b[2]), wu2.slice(a[2], b[2]), water_seg), water_mat).cast_shadow = 0
   var fine = group.get_child(-1)
   var far_water = mesh_node(group, rim_mesh(wv, wn, wc, wu, wu2, sea_coarse.slice(a[7], b[7])), water_mat)
   far_water.visible = false
   far_water.cast_shadow = 0
   pairs.append([fine, far_water])
  var sky_seg = local_indices(ci, a[5], b[5], a[4])
  var cover = mesh_node(group, arrays_mesh(cv.slice(a[4], b[4]), cn.slice(a[4], b[4]), null, cu.slice(a[4], b[4]), cu2.slice(a[4], b[4]), sky_seg), cover_mat)
  cover.cast_shadow = 0
  cover.name = "Cover"
 build_rivers()
 build_scatter()
 var rows = int(ceil(w.tiles.size() / 64.0))
 state_img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 lens_img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 state_tex = ImageTexture.create_from_image(state_img)
 lens_tex = ImageTexture.create_from_image(lens_img)
 build_site_textures(rows)
 for m in [terrain_mat, cover_mat, water_mat, river_mat]:
  m.set_shader_parameter("state", state_tex)
  m.set_shader_parameter("lens_tex", lens_tex)





func add_arch(id, tv, tn, tc, tu, tu2, climate, ti, normals):
 var site = w.arch_site(id)
 var c = site[0]
 var along = site[1]
 var span = site[2] * w.spacing * R
 var rise = site[3] * w.spacing * R
 var side = along.cross(c).normalized()
 var feet = []
 var foot_s = []
 var foot_n = []
 for e in [-1.0, 1.0]:
  var fp = (c + along * e * span * 0.5 / R).normalized()
  var fs = w.landscape(fp, id)
  feet.append(fs[0])
  foot_s.append(fs)
  var eps = 0.025 / R
  var p0 = fp * (R + fs[0])
  var pa = (fp + along * eps).normalized()
  var pb = (fp + side * eps).normalized()
  var na = (pa * (R + w.landscape(pa, id)[0]) - p0).cross(pb * (R + w.landscape(pb, id)[0]) - p0).normalized()
  if na.dot(fp) < 0.0: na = -na
  foot_n.append(na)
 var rock = foot_s[0][4]
 var steps = 24
 var sides = 12
 var start = tv.size()
 for k in steps + 1:
  var f = float(k) / steps
  var a = PI * f
  var x = -cos(a) * span * 0.5
  var up_k = sin(a)
  var dir = (c + along * x / R).normalized()
  var ground = lerpf(feet[0], feet[1], f)

  var low = 1.0 - smoothstep(0.0, 0.3, up_k)
  var hgt = ground + up_k * rise - 0.03 - 0.09 * low
  var o = (along * (-cos(a)) * rise + dir * up_k * span * 0.5).normalized()
  var thick = (0.036 + 0.1 * pow(1.0 - up_k, 2.2)) * (1.0 + 1.3 * low * low)
  var depth = (0.05 + 0.035 * pow(1.0 - up_k, 1.5)) * (1.0 + 0.7 * low * low) * (1.1 - 0.2 * sin(f * 9.0 + id * 0.3))
  var gn = foot_n[0].slerp(foot_n[1], smoothstep(0.3, 0.7, f))
  var blend = 0.9 * pow(1.0 - up_k, 3.0)
  var base_col = foot_s[0][1].lerp(foot_s[1][1], f)
  for j in sides:
   var b = TAU * j / sides
   var cb = cos(b)
   var sb = sin(b)

   var ex = signf(cb) * pow(absf(cb), 0.55)
   var ey = signf(sb) * pow(absf(sb), 0.55)
   var rough = 1.0 + 0.14 * sin(f * 23.0 + b * 3.0 + id) + 0.08 * sin(f * 51.0 - b * 5.0)
   var n = (o * cb / thick + side * sb / depth).normalized().lerp(gn, blend).normalized()
   tv.append(dir * (R + hgt) + (o * ex * thick + side * ey * depth) * rough)
   tn.append(n)
   normals[tv.size() - 1] = n
   var band = 0.92 + 0.08 * sin(hgt * 160.0 + cb * 2.0)
   tc.append(Color(base_col.r * band, base_col.g * band, base_col.b * band, 0.0))
   climate.append_array([rock.x, rock.y, rock.z, rock.w])
   tu.append(Vector2(id, id))
   tu2.append(Vector2(2.0, foot_s[0][3]))
 for k in steps:
  for j in sides:
   var j2 = (j + 1) % sides
   var q = [start + k * sides + j, start + (k + 1) * sides + j, start + (k + 1) * sides + j2, start + k * sides + j2]
   for tri in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
    var g = (tv[tri[1]] - tv[tri[0]]).cross(tv[tri[2]] - tv[tri[0]])
    if g.dot(tn[tri[0]]) > 0.0: ti.append_array([tri[0], tri[2], tri[1]])
    else: ti.append_array(tri)



func rim_mesh(v, n, c, u, u2, idx, climate = null):
 var vertices = PackedVector3Array()
 var normals = PackedVector3Array()
 var colors = PackedColorArray()
 var coords = PackedVector2Array()
 var coords2 = PackedVector2Array()
 var rock = PackedFloat32Array() if climate != null else null
 var remap = {}
 for j in idx.size():
  var i = idx[j]
  if not remap.has(i):
   remap[i] = vertices.size()
   vertices.append(v[i])
   normals.append(n[i])
   colors.append(c[i])
   coords.append(u[i])
   coords2.append(u2[i])
   if rock != null:
    for k in 4: rock.append(climate[i * 4 + k])
  idx[j] = remap[i]
 return arrays_mesh(vertices, normals, colors, coords, coords2, idx, rock)

func arrays_mesh(v, n, c, u, u2, idx, climate = null):
 var arr = []
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX] = v
 arr[Mesh.ARRAY_NORMAL] = n
 if c: arr[Mesh.ARRAY_COLOR] = c
 arr[Mesh.ARRAY_TEX_UV] = u
 arr[Mesh.ARRAY_TEX_UV2] = u2
 arr[Mesh.ARRAY_INDEX] = idx
 var m = ArrayMesh.new()
 if climate != null:
  arr[Mesh.ARRAY_CUSTOM0] = climate
  m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
 else: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
 return m

func surface_point(v, hint):
 var id = w.locate(v, hint)
 var s = w.landscape(v, id)
 return [id, s[0], s[2]]




## Cross sections of a river's surface. Bed, water's edge and damp bank all follow the drawn ground.
const RIVER_ACROSS = [-1.9, -1.3, -0.92, -0.45, 0.0, 0.45, 0.92, 1.3, 1.9]
func river_steps(id, incoming):
 var t = w.tiles[id]
 var q = w.tiles[t.river]
 var outlet = t.get("outlet", "")
 var steps = 40 if t.get("falls", false) or t.get("canyon", false) else 28
 var hint = id
 var floor_h = vis_h(q.level) if q.kind == "Lake" else 0.0
 var out = []
 for k in steps + 1:
  var f = float(k) / steps
  var at = w.river_at(id, f)
  var v = at[0]
  var side = at[1]
  var swell = sin(PI * f)
  var width = R * w.spacing * Planet.Geology.channel_width(t, q, f) * (1.0 + swell * (0.1 * sin(11.0 * f + id) + 0.07 * cos(17.0 * f)))
  if not incoming.has(id): width *= 0.3 + 0.7 * smoothstep(0.0, 0.5, f)
  if outlet == "Estuary": width += R * w.spacing * Planet.Geology.fan(f) * 0.5
  elif outlet != "" and outlet != "Lake" and not t.get("navigable", false): width *= 1.0 - 0.35 * smoothstep(0.32, 0.71, f)
  elif q.water: width *= 1.0 + 0.42 * smoothstep(0.6, 1.0, f)
  var mid = surface_point(v, hint)
  hint = mid[0]
  var h = maxf(Planet.lift(w.river_height(t, q, f)) + 0.011, floor_h + 0.006)
  if outlet != "": h = lerpf(h, floor_h + 0.007, smoothstep(0.29, 0.65, f))
  h = maxf(h, mid[1] + 0.007)
  var opacity = 1.0 - smoothstep(0.45, 0.97, f) if outlet != "" or q.water else 1.0
  var row = []
  for u in RIVER_ACROSS:
   var p = (v + side * u * width / R).normalized()
   var ground = surface_point(p, hint)[1]
   # Water lies level; only where the bank stands higher does the edge climb with it.
   var top = maxf(ground + 0.006, h) if absf(u) < 1.0 else ground + 0.005
   if absf(u) > 1.0 and top < h - 0.02: top = lerpf(h, top, 0.5)
   row.append(p * (R + top))
  out.append([row, v, width, h, opacity])
 return out

func build_rivers():
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var any = false
 var incoming = {}
 for tile in w.tiles:
  if tile.river >= 0: incoming[tile.river] = true
 for id in w.tiles.size():
  var t = w.tiles[id]
  if t.river < 0 or t.kind == "Volcano": continue
  any = true
  var q = w.tiles[t.river]
  var outlet = t.get("outlet", "")
  var floor_h = vis_h(q.level) if q.kind == "Lake" else 0.0
  var falls = 1.0 if t.get("falls", false) else 0.0
  var start = -w.river_miles(id)
  var along = start
  var steps = river_steps(id, incoming)
  var total = 0.0
  for k in steps.size() - 1: total += steps[k][1].distance_to(steps[k + 1][1]) * R
  # The mesh samples the curve more coarsely than the mileage does; stretch to meet exactly.
  var pace = w.river_miles(id) - (w.river_miles(t.river) if q.river >= 0 else 0.0)
  pace = pace / total if total > 0.0 else 1.0
  var prev = null
  var churn = 0.0
  var grade = 0.0
  for k in steps.size():
   var step = steps[k]
   var f = float(k) / (steps.size() - 1)
   if prev:
    var seg = maxf(0.001, prev[0][1].distance_to(step[1]) * R)
    along += seg * pace
    var fall = clampf((prev[0][3] - step[3]) / seg * 2.0, 0.0, 1.0)
    grade = lerpf(grade, fall, 0.75)
    # White water carries on below the drop and settles downstream.
    churn = maxf(grade, churn - seg * 5.0)
   var kind = 0.77 if outlet == "Estuary" and step[4] < 0.9 else float(t.get("navigable", false))
   var heat = lerpf(t.heat, q.heat, f)
   var flow = lerpf(t.flow, q.flow if q.river >= 0 else t.flow, smoothstep(0.6, 1.0, f))
   var now = [step, along, Color(heat, step[4], kind, maxf(churn, falls * churn)), Vector2(minf(1.0, log(maxf(1.0, flow)) / 3.0), grade)]
   if prev:
    for n in RIVER_ACROSS.size() - 1:
     for c in [[prev, n], [now, n], [prev, n + 1], [now, n], [now, n + 1], [prev, n + 1]]:
      st.set_normal(c[0][0][1])
      st.set_color(c[0][2])
      st.set_uv(Vector2(id * 8.0 + 2.0 + RIVER_ACROSS[c[1]], c[0][1]))
      st.set_uv2(c[0][3])
      st.add_vertex(c[0][0][0][c[1]])
   prev = now
  if outlet in ["Delta", "Wetland"]:
   for direction in [-1.0, 1.0]: tributary(st, id, t, q, direction, floor_h)
 if any: mesh_node(land, st.commit(), river_mat).cast_shadow = 0

func tributary(st, id, t, q, direction, level):
 var prev = []
 for k in 21:
  var f = 0.29 + 0.032 * k
  var at = w.river_at(id, f)
  var v = (at[0] + at[1] * w.spacing * direction * Planet.Geology.fan(f)).normalized()
  var rb = Planet.lift(w.river_height(t, q, f))
  var h = lerpf(rb + 0.012, level + 0.009, smoothstep(0.29, 0.65, f))
  h = maxf(h, surface_point(v, t.river)[1] + 0.008)
  var r = w.spacing * (0.03 + 0.2 * t.width) * (1.0 - 0.48 * k / 20.0)
  var row = []
  for u in [-1.6, 0.0, 1.6]: row.append((v + at[1] * r * u).normalized() * (R + h))
  if prev:
   for n in 2:
    for c in [[0, n], [1, n], [0, n + 1], [1, n], [1, n + 1], [0, n + 1]]:
     var step = k - 1 + c[0]
     st.set_color(Color(t.heat, smoothstep(0.0, 3.0, step) * (1.0 - smoothstep(12.0, 20.0, step)), 0.22, 0.0))
     st.set_normal(v)
     st.set_uv(Vector2(id * 8.0 + 2.0 + [-1.6, 0.0, 1.6][c[1]], step * 0.03))
     st.set_uv2(Vector2.ZERO)
     st.add_vertex((row if c[0] else prev)[c[1]])
  prev = row

const Littoral = preload("res://src/littoral.gd")
const Habitat = preload("res://src/habitat.gd")
var groves = Node3D.new()
var grove_region = Vector3.ZERO
var grove_band = -1
var blocked = {}
var scape = preload("res://src/townscape.gd").new()
var grove_mats = []
var flame_mat = ShaderMaterial.new()
var smoke_mat = ShaderMaterial.new()
var spray_mat = ShaderMaterial.new()
var fires = []

func build_scatter():
 scatter.clear()
 site_cache.clear()
 spots.clear()
 for id in w.tiles.size():
  var t = w.tiles[id]
  var v = t.p.lerp(t.corners[0], 0.42).normalized()
  var sh = w.landscape(v, id)[0]
  if t.water: sh = min(sh, t.height) - 0.01
  spots[id] = Transform3D(pose(v), v * (R + max(sh, -0.12)))



func proxy_share(d2, zoom):
 if quality >= 2: return smoothstep(0.3, 0.5, d2)
 return maxf(smoothstep(0.035, 0.125, d2), smoothstep(5.5, 7.5, zoom))
# Stream a cap around the visible surface. Only newly visited cells need sampling.
func stream_woods():
 var axis = shell.basis.inverse() * Vector3.BACK
 var band = 0 if range_now < 6.6 else (1 if range_now < 12.0 else 2)
 if grove_band == 0 and range_now < 7.0: band = 0
 if grove_band == 1 and range_now > 6.2 and range_now < 12.6: band = 1
 if grove_band == 2 and range_now > 11.4: band = 2
 if grove_band == band and axis.distance_squared_to(grove_region) < (0.004 if band == 0 else 0.018): return
 if axis.distance_squared_to(grove_region) > 0.0001: build_bank()
 grove_region = axis
 grove_band = band
 var groups = {}
 var remaining = SCATTER_TRIANGLES
 var count = 0
 var candidates = []
 for i in w.tiles.size():
  if (title or sim.p.seen.has(i)) and axis.distance_squared_to(w.tiles[i].p) <= [0.54, 1.28, 2.1][band]: candidates.append(i)
 candidates.sort_custom(func(a, b): return axis.dot(w.tiles[a].p) > axis.dot(w.tiles[b].p))
 for i in candidates:
  if quality < 2 and count >= SCATTER_CAP: break
  var t = w.tiles[i]
  var worked = scape.bare.has(i) or scape.towns.has(i)
  var dist = axis.distance_squared_to(t.p)
  if t.bio in Littoral.MARINE and (band == 2 or dist > 0.34): continue
  if not scatter.has(i): scatter[i] = Habitat.plant(self, i)
  var fraction = 1.0 if band == 2 else proxy_share(dist, range_now)
  var step = [3, 1, 1, 1][quality] if dist < 0.14 else [4, 3, 2, 2][quality]
  if fraction >= 1.0: step = maxi(step, 4 if band == 2 else 2)
  var list = scatter[i]
  for j in range(0, list.size(), step):
   var e = list[j]
   if blocked.has(i) and e[2] < 0.43: continue
   if worked and scape.cleared(i, e[1].origin, j): continue
   var k = e[0]
   if k in Habitat.GROUND and (quality == 0 or band == 2 or dist > 0.16): continue
   if fraction > fposmod(float(i) * 0.381966 + j * 0.618034, 1.0):
    if k in Habitat.BARE or k in Habitat.GROUND or k in Littoral.MESHES or j % 3 == 1: continue
    k = "Drylot" if t.bio in ["Savannah", "Desert", "Steppe"] else "Woodlot"
   var region = 0
   if absf(t.p.y) > 0.29 and k not in Habitat.BARE and k not in Littoral.MESHES: region = 1 if t.p.y > 0 else 2
   if quality < 2:
    var cost = 0
    for surface in meshes[k].get_surface_count():
     cost += maxi(meshes[k].surface_get_array_index_len(surface), meshes[k].surface_get_array_len(surface)) / 3
    if cost > remaining or count >= SCATTER_CAP: continue
    remaining -= cost
    count += 1
   var key = k + str(region)
   if not groups.has(key): groups[key] = []
   groups[key].append([e[1], i, e[3] if e.size() > 3 else null])
 for node in groves.get_children():
  groves.remove_child(node)
  node.queue_free()
 for key in groups:
  var k = key.left(-1)
  var region = int(key.right(1))
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.mesh = meshes[k]
  fill_instances(mm, groups[key])
  var inst = MultiMeshInstance3D.new()
  inst.multimesh = mm
  var variant = 2 if k in Habitat.BARE or k in ["Staghorn", "PlateCoral"] else (1 if k in Habitat.BROAD else 0)
  inst.material_override = grove_mats[variant + ([0, 5, 7][region])]
  inst.cast_shadow = int(quality >= 2 and band == 0 and k not in Habitat.GROUND)
  groves.add_child(inst)

func remembered(cell):
 return not title and cell in sim.p.seen and cell not in sim.p.vision

const TROPICAL = ["Jungle", "Monsoon forest", "Savannah", "Mangroves", "Swamp", "Desert", "Coral reef", "Seagrass", "Estuary"]
var site_cache = {}
var site_tex
var wood_tex



func site_data(id, s = null):
 var t = w.tiles[id]
 if s == null:
  if site_cache.has(id): return site_cache[id]
  s = w.landscape(t.p, id)
 var h = s[0]
 var fac = s[4]
 var dry = smoothstep(0.26, 0.96, fac.x)
 var ice = smoothstep(0.7, 0.96, fac.y)
 var alt = Planet.unlift(h)
 var line = 0.46 + s[3] * 0.86 + dry * 0.95 + fac.z * 0.12 - 0.73 * ice
 var out = [1 if (t.bio in TROPICAL or absf(t.p.y) < 0.2) else 0, -1.0 if ice > 0.5 else line - alt]
 if not site_cache.has(id): site_cache[id] = out
 return out

func build_site_textures(rows):
 var site_img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 var wood_img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 for i in w.tiles.size():
  var t = w.tiles[i]
  var c = w.color(t)
  var fac = Planet.Geology.profile(t)
  var dry = smoothstep(0.26, 0.96, fac.x)
  var cover = (1.0 - smoothstep(0.2, 0.5, t.heat)) * (1.0 - dry * 0.78)
  site_img.set_pixel(i % 64, i / 64, Color(c.r, c.g, c.b, cover))
  var dens = 0.0 if t.water and t.bio != "Mangroves" else float(Habitat.TYPES.get(t.bio, [0])[0]) / 55.0
  var marsh = 1.0 if t.bio in ["Swamp", "Bog", "Marsh", "Wetland", "Mangroves"] else 0.0
  if t.kind == "Mountains": dens *= 0.67

  var material = Ground.material(t, Ground.relief(w, i))
  var packed = (material * 32 + roundi(clampf(dens, 0.0, 1.0) * 31.0)) / 255.0
  wood_img.set_pixel(i % 64, i / 64, Color(packed, t.p.y * 0.5 + 0.5, smoothstep(0.7, 0.96, fac.y), 1.0 - marsh))
 site_tex = ImageTexture.create_from_image(site_img)
 flags_img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 flags_tex = ImageTexture.create_from_image(flags_img)
 refresh_flags()
 wood_tex = ImageTexture.create_from_image(wood_img)
 for m in grove_mats + scape.materials() + [prop_mat, dim_mesh, terrain_mat]:
  m.set_shader_parameter("site_tex", site_tex)
  m.set_shader_parameter("wood_tex", wood_tex)
  m.set_shader_parameter("flags_tex", flags_tex)

var flags_img
var flags_tex


func field_code(t, turn):
 if not sim or t.owner < 0 or t.owner >= sim.players.size() or not sim.Life.field(t): return 0
 if not sim.has("Agriculture", sim.players[t.owner]): return 0
 var style = 1 + sim.Life.PLANS.find(sim.Life.plan(t, turn))
 return 32 * style + 8 * t.p.abs().max_axis_index() + roundi(7.0 * sim.Life.fertility(t, turn))

func write_flags(i, turn):
 var t = w.tiles[i]
 var fire = 0.0
 if t.has("burnt"):
  var age = turn - int(t.burnt)
  fire = 1.0 if age < 8 else (0.66 if age < 16 else (0.33 if age < 24 else 0.0))
 var ash = 0.0
 if t.has("ashfall"):
  var age = turn - int(t.ashfall)
  ash = 1.0 if age < 6 else (0.6 if age < 12 else (0.3 if age < 18 else 0.0))
 var flood = 128 if t.has("flooded") and turn - int(t.flooded) < 3 else 0
 flags_img.set_pixel(i % 64, i / 64, Color(1.0 if t.form == "Floodplain" else 0.0, (flood + field_code(t, turn)) / 255.0, fire, ash))

func refresh_flags(id = -1):
 if not flags_img or not w: return
 var turn = sim.turn if sim else 1
 if id >= 0: write_flags(id, turn)
 else:
  for i in w.tiles.size(): write_flags(i, turn)
 flags_tex.update(flags_img)

func fill_instances(mm, items):
 mm.use_custom_data = true
 mm.use_colors = true
 mm.instance_count = items.size()
 for j in items.size():
  var transform = items[j][0]
  var id = maxi(0, items[j][1])
  var dim = remembered(items[j][1])
  var variation = hash(transform.origin) % 16
  mm.set_instance_transform(j, transform)
  mm.set_instance_color(j, Color.WHITE)
  var site = items[j][2] if items[j].size() > 2 and items[j][2] != null else site_data(id)

  var r = 2 * site[0] + 4 * variation + 64 * int(id / 2048)
  mm.set_instance_custom_data(j, Color(float(r), float(dim), float(id % 2048), site[1]))

func paint():
 if not state_img: return
 if not title: prepare_lens()
 for i in w.tiles.size():
  var t = w.tiles[i]
  var seen = title or sim.p.seen.has(i)
  var vis = title or sim.p.vision.has(i)
  var light = 0.0
  if not title:
   var c = sim.city_at(i)
   var wired = t.owner >= 0 and t.owner < sim.players.size() and sim.has("Electricity", sim.players[t.owner])
   if c: light = clamp(0.35 + c.pop * 0.09, 0.0, 1.0) if sim.stage(c) > 0 else 0.0
   elif t.owner >= 0:
    var reach = 2.6 if wired else 1.6
    var near = sim.cities.filter(func(x): return x.owner == t.owner and x.pop >= (3 if wired else 6) and w.near(x.at, i) < reach)
    if near: light = clamp(0.18 + near.map(func(x): return x.pop).max() * 0.025, 0.0, 0.6) * (1.3 if wired else 1.0)
    elif wired and t.improvement != "": light = 0.12
  if horizon and t.kind == "Volcano": light = 0.5 * w.vent_state(i, 1 if title else sim.turn)
  state_img.set_pixel(i % 64, i / 64, Color(1.0 if seen else 0.0, 1.0 if vis else 0.0, (t.owner + 1) / 255.0, light))
  lens_img.set_pixel(i % 64, i / 64, lens_color(i) if not title else Color(0, 0, 0, 0))
 state_tex.update(state_img)
 build_bank()
 lens_tex.update(lens_img)
 refresh_flags()
 refresh_twisters()
 var owners = []
 for k in 16:
  var oc = Color(sim.CIVS[sim.players[k].civ][7]) if sim and k < sim.players.size() else Color.WHITE
  oc.a = (1.0 if sim.has("Electricity", sim.players[k]) else 0.0) if sim and k < sim.players.size() else 0.0
  owners.append(oc)
 terrain_mat.set_shader_parameter("owners", owners)
 terrain_mat.set_shader_parameter("grid", 0.0 if title else grid)
 var all_seen = 1.0 if title or full_sight else 0.0
 for m in [terrain_mat, cover_mat, water_mat, river_mat]: m.set_shader_parameter("reveal", all_seen)
 cover_mat.set_shader_parameter("weather", w.opts.get("clouds", 0.5 if title else 0.22))

func rebuild():
 if not is_same(built_tiles, w.tiles):
  build_world()
  scape.reset()
 for child in maps.get_children():
  maps.remove_child(child)
  child.queue_free()
 crowd.clear()
 blocked.clear()
 grove_band = -1
 paint()
 for i in w.tiles.size():
  var t = w.tiles[i]
  var seen = title or sim.p.seen.has(i)
  if not seen: continue
  if horizon and t.get("falls", false) and t.river >= 0 and t.heat > 0.12:
   var downstream = w.tiles[t.river]
   var center = w.river_at(i, 0.55)[0]
   var cloud = QuadMesh.new()
   var breadth = R * w.spacing * t.width
   cloud.size = Vector2(breadth * 4.2, breadth * 1.66)
   var mist = mesh_node(maps, cloud, spray_mat)
   mist.cast_shadow = 0
   mist.transform = Transform3D(pose(center), center * (R + w.landscape(center, i)[0] + cloud.size.y * 0.46))
  if horizon and t.kind == "Volcano" and w.vent_state(i, 1 if title else sim.turn) > 0:
   var erupting = w.vent_state(i, 1 if title else sim.turn) == 2
   var plume = QuadMesh.new()
   plume.size = Vector2(0.84, 1.5) * cell_scale() if erupting else Vector2(0.39, 0.64) * cell_scale()
   var smoke = mesh_node(maps, plume, smoke_mat)
   smoke.cast_shadow = 0
   smoke.name = "Plume_" + str(i)
   smoke.transform = Transform3D(pose(t.p), place(i) + t.p * plume.size.y * 0.5)
   if erupting: lava_fountain(i)
  var occupied = not title and (sim.city_at(i) or sim.post_at(i))
  if not title and sim.post_at(i): blocked[i] = true
  if horizon and quality >= 2 and t.form == "Coast" and i % 6 == 0 and not occupied:
   for j in 3:
    var perch = Transform3D(pose(t.p), place(i) + t.p * (0.28 + j * 0.029))
    batch(i, "Gull", perch, 0.13 * j, 0.08 * j, 0.045, 0.8)
 for k in crowd:
  if not (k == "Cloud" or meshes.has(k)): continue
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.mesh = cloud_mesh if k == "Cloud" else meshes[k]
  var wildlife = k in ["Stag", "Fox", "Cattle", "Hart", "Camel", "Gazelle", "Caribou"]
  fill_instances(mm, crowd[k])
  var inst = MultiMeshInstance3D.new()
  inst.multimesh = mm
  if k != "Cloud": inst.material_override = grove_mats[3] if wildlife else (grove_mats[4] if k == "Gull" else prop_mat)
  inst.cast_shadow = 0
  maps.add_child(inst)
 if not title: refresh_units()
 build_aurora()
 cached = sim.p.seen.duplicate()
 cached_vision = sim.p.vision.duplicate()

var aurora_mat = ShaderMaterial.new()
## A waving curtain of light over the polar natural wonder, brightest at night.
func lava_fountain(i):
 var sparks = CPUParticles3D.new()
 sparks.name = "Fountain_" + str(i)
 sparks.local_coords = true
 sparks.transform = Transform3D(pose(w.tiles[i].p), place(i) + w.tiles[i].p * 0.052)
 sparks.direction = Vector3.UP
 sparks.spread = 29.0
 sparks.amount = 76
 sparks.explosiveness = 0.56
 sparks.randomness = 0.46
 sparks.lifetime = 1.62
 sparks.gravity = Vector3.DOWN * 2.3
 sparks.initial_velocity_min = 1.08
 sparks.initial_velocity_max = 1.81
 sparks.scale_amount_min = 0.38
 sparks.scale_amount_max = 1.4
 var bomb = SphereMesh.new()
 bomb.radial_segments = 5
 bomb.rings = 2
 bomb.radius = 0.012 * cell_scale()
 bomb.height = bomb.radius * 2.7
 var mat = StandardMaterial3D.new()
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.vertex_color_use_as_albedo = true
 var ramp = Gradient.new()
 ramp.colors = PackedColorArray([Color(1.0, 0.92, 0.31), Color(1.0, 0.27, 0.01), Color(0.25, 0.037, 0.009)])
 ramp.offsets = PackedFloat32Array([0.0, 0.53, 1.0])
 sparks.color_ramp = ramp
 bomb.material = mat
 sparks.mesh = bomb
 sparks.cast_shadow = 0
 maps.add_child(sparks)

func build_aurora():
 if not horizon or w.naturals.is_empty(): return
 if aurora_mat.shader == null: aurora_mat.shader = preload("res://art/aurora.gdshader")
 for pole in [-1, 1]:
  var st = SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  var prev = []
  for j in 257:
   var f = j / 256.0
   var a = f * TAU
   var phi = pole * (deg_to_rad(66.55) + 0.021 * sin(a * 6.0 + pole) + 0.014 * sin(a * 13.0))
   var ray = Vector3(cos(phi) * cos(a), sin(phi), cos(phi) * sin(a))
   var pair = [ray * (R + 0.36), ray * (R + 1.24 + 0.22 * sin(a * 8.0 + pole))]
   if j > 0:
    for n in [0, 2, 3, 0, 3, 1]:
     st.set_normal(Vector3(cos(a), 0.0, sin(a)))
     st.set_uv(Vector2(f if n > 1 else f - 1.0 / 256.0, float(n % 2)))
     st.add_vertex(pair[n % 2] if n > 1 else prev[n % 2])
   prev = pair
  var ring_node = mesh_node(maps, st.commit(), aurora_mat)
  ring_node.name = "AuroraNorth" if pole > 0 else "AuroraSouth"
  ring_node.cast_shadow = 0

func neighbor(t, dir):
 var best = -2.0
 var idx = 0
 for i in t.adj:
  var val = w.tiles[i].p.dot(dir)
  if val > best:
   best = val
   idx = i
 return idx

## Models and decorations shrink with the cells on larger worlds.
func cell_scale():
 return clamp(w.spacing / 0.0697, 0.4, 1.0)

func actor(k, where, size, port = Vector2.ZERO):
 size *= cell_scale()
 port *= cell_scale()
 var m = kit.get_node(k).duplicate()
 actors.add_child(m)
 m.material_override = dim_mesh if remembered(where) else meshmat
 for part in m.get_children(): part.material_override = m.material_override
 var b = pose(w.tiles[where].p)
 var at = place(where) + b.x * port.x + b.z * port.y
 if port != Vector2.ZERO and not w.tiles[where].water:
  var v = at.normalized()
  at = v * (R + maxf(0.003, w.landscape(v, where)[0]))
 m.transform = Transform3D(b.scaled_local(Vector3.ONE * size), at)
 if k in ["Ranger", "Tracker", "Lodge", "PaleLodge", "Hearth", "Rack", "Hall", "Adobe", "Stilt", "SnowHall", "TowerHouse"]:
  m.material_override = dim_wood if remembered(where) else grove_mats[2]
  for part in m.get_children(): part.material_override = m.material_override
 if k == "Elephantry": m.material_override = scape.lone_mat
 if k in ["Tracker", "Ranger"]:
  m.set_meta("rig", k)
  figures.append(m)
 elif m.get_child_count() >= 3: figures.append(m)
 return m

func encampment(i):
 var t = w.tiles[i]
 var warm = t.bio in ["Savannah", "Desert", "Steppe"]
 var lodge = actor("PaleLodge" if warm else "Lodge", i, 0.232, Vector2(-0.103, -0.035))
 lodge.rotate_object_local(Vector3.UP, 0.44)
 var second = actor("Lodge" if warm else "PaleLodge", i, 0.154, Vector2(0.083, -0.141))
 second.rotate_object_local(Vector3.UP, -0.51)
 actor("Rack", i, 0.118, Vector2(0.18, -0.045))
 var base = Vector2(0.017, 0.076)
 actor("Hearth", i, 0.109, base)
 if remembered(i): return
 var flame = actor("Firelight", i, 0.118, base)
 flame.material_override = flame_mat
 flame.cast_shadow = 0
 if quality > 0:
  var smoke = MeshInstance3D.new()
  smoke.mesh = QuadMesh.new()
  smoke.mesh.size = Vector2(0.26, 0.48) * cell_scale()
  smoke.material_override = smoke_mat
  smoke.cast_shadow = 0
  actors.add_child(smoke)
  smoke.transform = Transform3D(pose(t.p), flame.position + t.p * 0.267 * cell_scale())
 if quality > 0:
  var light = OmniLight3D.new()
  actors.add_child(light)
  light.position = flame.position + t.p * 0.062 * cell_scale()
  light.omni_range = 0.62 * cell_scale()
  light.light_color = Color("ff862a")
  fires.append(light)

func housing_style(t, level):
 if level >= 4: return "TowerHouse"
 if t.heat < 0.3: return "SnowHall"
 if t.bio in ["Desert", "Savannah"]: return "Adobe"
 if t.bio in ["Wetland", "Marsh", "Bog", "Swamp", "Jungle"]: return "Stilt"
 return "Hall"


func unit_size(kind):
 if kind in ["Tracker", "Ranger"]: return 0.12
 if kind == "Elephantry": return 6.4
 if kind in ["Ship", "Longship", "Galley"]: return 0.4
 return 0.25 if kind in ["Soldier", "Worker", "Archer", "Rifleman", "Infantry", "Mech"] else 0.36

func refresh_units():
 for child in actors.get_children():
  actors.remove_child(child)
  child.queue_free()
 figures = []
 fires.clear()
 scape.refresh()
 for post in sim.posts:
  if post.at in sim.p.seen:
   if post.type == "Warden": encampment(post.at)
 for c in sim.cities:
  if c.at not in sim.p.seen: continue
  if sim.stage(c) == 0: encampment(c.at)
 caravans = []
 for l in sim.p.get("lanes", []).slice(0, 14):
  var path = l.path.filter(func(i): return i in sim.p.seen)
  if path.size() < 2: continue
  var m = actor("Ship" if l.sea else "Worker", path[0], 0.22 if l.sea else 0.2)
  caravans.append([m, path, randf() * path.size(), l.raided])
 var seen = {}
 for u in sim.units:
  if u.at in seen or (u.owner != sim.active and u.at not in sim.p.vision): continue
  seen[u.at] = true
  var kind = sim.UNITS[u.kind][6]
  if kind == "Hunter": kind = "Ranger" if u.kind == "Scout" else "Tracker"
  if sim.UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and w.waterway(u.at) and not sim.city_at(u.at) and sim.has("Sailing", sim.players[u.owner]): kind = "Ship"
  var hunter = kind in ["Tracker", "Ranger"]
  var size = unit_size(kind)
  var m = actor(kind, u.at, size, Vector2(0.17, 0.093) if sim.city_at(u.at) else Vector2.ZERO)
  if hunter: m.rotate_object_local(Vector3.UP, -0.58 if kind == "Tracker" else 0.93)
  m.name = "Order" + str(u.uid)
  if kind in ["Plane", "Cruiser", "Orbital", "Jet", "Drone", "Warpship", "Station"]: m.position += w.tiles[u.at].p * 0.38

func mark(id):
 current = id
 ring.visible = id >= 0
 if id < 0: return
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var t = w.tiles[id]
 for j in t.corners.size():
  var prev = null
  for k in 5:
   var v = edge_point(t.corners[j], t.corners[j - 1], k / 4.0)
   var p = v * (R + max(w.landscape(v, id)[0], t.level if t.kind == "Lake" else 0.0) + 0.03)
   if prev != null: strip(st, prev, p, 0.009 * cell_scale(), Color.WHITE, v)
   prev = p
 var mat = StandardMaterial3D.new()
 mat.cull_mode = BaseMaterial3D.CULL_DISABLED
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color = Color("ffdc78")
 ring.mesh = st.commit()
 ring.material_override = mat
 ring.cast_shadow = 0

func focus(id, instant = false):
 var v = w.tiles[id].p
 focus_lat = asin(v.y)
 focus_lon = atan2(v.x, v.z)
 auto_orbit = not instant
 glide = 7.0
 if instant:
  lat = focus_lat
  lon = focus_lon

func pick(pt):
 var origin = shell.to_local(cam.project_ray_origin(pt))
 var dir = shell.global_basis.inverse() * cam.project_ray_normal(pt)
 var d = origin.dot(dir)
 var disc = d * d - origin.length_squared() + R * R
 if d >= 0.0 or disc < 0.0: return -1
 var dist = -d - sqrt(disc)
 var i = w.locate((origin + dir * dist).normalized(), clampi(center_id, 0, w.tiles.size() - 1))
	# Iterate against the same climate-conditioned surface used by the mesh.
 for step in 4:
  var at = (origin + dir * dist).normalized()
  var tile = w.tiles[i]
  var h = tile.height if tile.water else maxf(0.0, w.landscape(at, i)[0])
  var depth = -d - sqrt(maxf(0.0, disc + 2.0 * R * h + h * h))
  dist = lerpf(dist, depth, 0.8)
  i = w.locate((origin + dir * dist).normalized(), i)
 return i

func unit_badge(u):
 return (0.36 if u.kind in ["Hunter-gatherer", "Scout"] else 0.56) * cell_scale()

func screen(id, offset = 0.0):
 var pt = shell.to_global(place(id) + w.tiles[id].p * offset)
 if (cam.global_position - pt).dot(pt - shell.global_position) < 0: return Vector2(-999, -999)
 return cam.unproject_position(pt)

func drag(delta):
 auto_orbit = false
 lon -= delta.x * 9.9e-05 * range_now / max(0.32, cos(lat))
 lat = clamp(lat + delta.y * 9.2e-05 * range_now, -1.56, 1.56)

func _process(delta):
 if not w or not visible: return
 cam.fov = 39.0 if title else Ground.view_angle(range_now)
 time += delta
 if title and not showcase:
  sky_dome.visible = false
  halo.visible = true
  lon += delta * 0.041
  shell.position = Vector3(6.7, -2.96, 0)
  cam.position = Vector3(0, 0, 33)
  cam.rotation = Vector3.ZERO
  night = 0.0
  sun.position = Vector3(-7, 8, -3)
  sun.light_energy = 1.05
  world_env.environment.ambient_light_energy = 0.48
 else:
  if auto_orbit:
   lon = lerp_angle(lon, focus_lon, min(1.0, delta * glide))
   lat = lerp(lat, focus_lat, min(1.0, delta * glide))
  shell.position = Vector3.ZERO
  if not zooming: range_now = lerp(range_now, distance, min(1.0, delta * 9.0))
  if orbit_return:

   var usual = clamp((13.0 - range_now) / 9.0, 0.0, 1.13)
   var k = minf(1.0, delta * 6.0)
   heading = lerp_angle(heading, 0.0, k)
   if tilt_override >= 0.0: tilt_override = lerpf(tilt_override, usual, k)
   if absf(wrapf(heading, -PI, PI)) < 0.003 and (tilt_override < 0.0 or absf(tilt_override - usual) < 0.003):
    heading = 0.0
    tilt_override = -1.0
    orbit_return = false
  var tilt = clamp((13.0 - range_now) / 9.0, 0.0, 1.13) if tilt_override < 0.0 else tilt_override
  var axis = Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat))
  center_id = w.locate(axis, clampi(center_id, 0, w.tiles.size() - 1))
  var front = sim.skies.covering(w, center_id) if weather_active and horizon and not title else null
  local_weather = front.kind if front else ""
  var intensity = 0.0 if not front else (0.57 if local_weather == "Rain" else 1.0)
  storm = lerpf(storm, intensity, 1.0 - exp(-delta * 2.0))

  if local_weather in ["Storm", "Cyclone"] and motion and randf() < delta * 0.4: flash = 1.0 + randf() * 0.6
  flash = maxf(0.0, flash - delta * (6.0 + randf() * 8.0))
  var close = 1.0 - smoothstep(3.3, 8.5, range_now)
  var h = maxf(0.0, w.landscape(axis, center_id)[0])
  var eye_dir = Vector3(sin(heading) * sin(tilt), -cos(heading) * sin(tilt), cos(tilt))
  var inv = Basis(Vector3.UP, lon) * Basis(Vector3.RIGHT, -lat)
  var eye = Vector3(0, 0, R) + eye_dir * range_now
  var under = inv * eye.normalized()
  var clearance = w.landscape(under, w.locate(under, center_id))[0] + R + 0.18 - eye.length()
  camera_lift = maxf(clearance, lerpf(camera_lift, close * (minf(h, 0.63) + 0.074), minf(1.0, delta * 10.0)))
  var target = Vector3(0, 0, R + camera_lift)
  var jolt = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * shake * 0.06 * range_now
  cam.position = target + eye_dir * range_now + jolt
  cam.look_at(target + jolt * 0.5, Vector3(-sin(heading), cos(heading), 0.0))
  var tick = sim.turn if sim else 1
  var year = Almanac.angle(tick)
  var clock_target = (tick - 1) * PI * 0.5
  if clock < 0.0 or absf(clock_target - clock) > TAU or not motion: clock = clock_target
  else: clock = lerpf(clock, clock_target, 1.0 - exp(-delta * 1.7))
  var phase_angle = clock * 0.5 + PI * 0.5
  var lunar = 0.5 - 0.5 * cos(phase_angle)
  var warmth = Almanac.warmth(tick, w.tiles[center_id]) if horizon else 0.0
  var hour = clock if cycle else 0.0
  if fixed_hour != -1.0: hour = fixed_hour
  var day = cos(hour) + 0.14 * warmth
  night = 1.0 - smoothstep(-0.56, 0.17, day)
  if night_override >= 0.0: night = night_override
  var golden = 1.0 - smoothstep(0.12, 0.99, absf(day))
  sky_mat.set_shader_parameter("chill", maxf(0.0, -warmth))
  sky_mat.set_shader_parameter("lunar", lunar)
  sky_mat.set_shader_parameter("phase", phase_angle)
  sky_mat.set_shader_parameter("moon_up", clampf(0.5 - 0.5 * cos(hour), 0.0, 1.0) if cycle else 0.0)
  cover_mat.set_shader_parameter("golden", golden)
  cover_mat.set_shader_parameter("season", year)
  sky_dome.visible = horizon and range_now < 11.0
  sky_mat.set_shader_parameter("density", 1.0 - smoothstep(6.0, 11.0, range_now))
  sky_mat.set_shader_parameter("storm", storm)
  sky_mat.set_shader_parameter("golden", golden)
  sky_mat.set_shader_parameter("dawn", 1.0 if sin(hour) < 0.0 else 0.0)

  halo.visible = range_now > 6.5 and (horizon or w.opts.get("clouds", 0.0) > 0.0)
  halo.material_override.set_shader_parameter("fade", smoothstep(6.5, 12.0, range_now))
  sun.directional_shadow_max_distance = clampf(range_now * 2.45, 6.0, 34.0)
  # The sun never stands straight overhead: slanting light is what gives land its shape.
  sun.position = Vector3(8.6 if sin(hour) >= -0.5 else -8.6, 4.8 + warmth * 1.5, lerpf(5.4 + warmth, 2.5, golden))
  sun.light_energy = (1.16 + 0.075 * warmth - 0.76 * night + 0.12 * night * lunar) * (1.0 - 0.42 * storm)


  var morning = 1.0 if sin(hour) < 0.0 else 0.0
  var low_sun = Color("ff9650").lerp(Color("ffb49a"), morning)
  sun.light_color = Color("ffe9c6").lerp(low_sun, golden).lerp(Color("86a8ee"), night)
  sun.light_energy *= 1.0 - 0.12 * golden * (1.0 - night)
  world_env.environment.glow_intensity = (0.31 if quality >= 2 else 0.0) + 0.22 * golden * (1.0 - night)
  world_env.environment.ambient_light_energy = 0.50 - night * (0.17 - 0.1 * lunar) + flash * 0.9 * storm
  sky_mat.set_shader_parameter("flash", flash * storm)
  var toward = sun.position.normalized()
  for m in [cover_mat, bank_mat, veil_mat]:
   m.set_shader_parameter("sun_dir", toward)
   m.set_shader_parameter("night", night)
  bank_mat.set_shader_parameter("golden", golden)
  veil.visible = horizon and range_now > 6.0
  veil_mat.set_shader_parameter("fade", smoothstep(6.0, 13.0, range_now))
  veil_mat.set_shader_parameter("cover", w.opts.get("clouds", 0.45))
  if cloud3d_mat.shader:
   cloud3d_mat.set_shader_parameter("night", night)
   cloud3d_mat.set_shader_parameter("golden", golden)
   cloud3d_mat.set_shader_parameter("flash", flash)

  world_env.environment.ambient_light_color = Color("c2d2ea").lerp(Color("c4a6c0").lerp(Color("b2b6dc"), morning), golden * 0.8).lerp(Color("6f88c8"), night)
  world_env.environment.adjustment_saturation = lerpf(1.08, 0.72, night)
  world_env.environment.adjustment_brightness = lerpf(1.0, 0.92, night)

  var haze = (1.0 - smoothstep(3.0, 8.0, range_now)) * (1.0 - 0.6 * night)
  world_env.environment.fog_density = (0.009 + 0.008 * storm) * haze if horizon else 0.0
  world_env.environment.fog_light_color = Color("b4c4d6").lerp(Color("e9bf94"), golden * 0.75).lerp(Color("1d2740"), night).lerp(Color("8e98a4"), storm * 0.6)
  for m in [cover_mat, terrain_mat, water_mat, aurora_mat, river_mat, sky_mat]:
   if m.shader: m.set_shader_parameter("night", night)
  for m in [terrain_mat, water_mat, river_mat]: m.set_shader_parameter("season", year)
  river_mat.set_shader_parameter("golden", golden)
  terrain_mat.set_shader_parameter("damp", storm)
  water_mat.set_shader_parameter("storm", storm)
  water_mat.set_shader_parameter("golden", golden)
 if title and not showcase: sun.light_color = Color("ffddb2")
 sun.look_at(Vector3.ZERO)
 shell.basis = Basis(Vector3.RIGHT, lat) * Basis(Vector3.UP, -lon)
 halo.material_override.set_shader_parameter("sun_world", sun.global_transform.basis.z)
 world_env.environment.sky_rotation = shell.basis.get_euler()
 if visible and is_same(built_tiles, w.tiles) and (not title or showcase):
  scape.advance(delta)
  refine()
  stream_woods()
  update_visibility()
 smoke_mat.set_shader_parameter("night", night)
 spray_mat.set_shader_parameter("night", night)
 for mat in grove_mats + scape.materials():
  mat.set_shader_parameter("night", night)
  mat.set_shader_parameter("breeze", 1.0 + storm * 2.0 if motion else 0.0)
  mat.set_shader_parameter("autumn", -cos(Almanac.angle(sim.turn if sim else 1)))
  mat.set_shader_parameter("season", Almanac.angle(sim.turn if sim else 1))
  mat.set_shader_parameter("frost", -0.91 * sin(Almanac.angle(sim.turn if sim else 1)))
 for light in fires:
  light.light_energy = (0.24 + night * 2.6) * (0.9 + 0.12 * sin(time * 14.0) + 0.1 * cos(time * 19.0))
 for m in figures:
  if not motion: continue
  var head = m.get_node(m.get_meta("rig") + "Head") if m.has_meta("rig") else m.get_child(0)
  head.rotation.y = 0.26 * sin(time * 1.42 + m.position.x)
  head.rotation.x = 0.057 * sin(time * 1.93)
 for cv in caravans:
  var m = cv[0]
  if not is_instance_valid(m): continue
  var path = cv[1]
  if cv[3]:
   m.visible = int(time * 2.0) % 2 == 0
   continue
  var k = fposmod(time * 0.45 + cv[2], path.size() - 1.0)
  var i = int(k)
  var a = place(path[i])
  var b = place(path[mini(i + 1, path.size() - 1)])
  var at = a.lerp(b, k - i)
  var up = at.normalized()
  var fwd = (b - a).normalized()
  if fwd.length_squared() < 0.5: continue
  var side = up.cross(fwd).normalized()
  var size = m.basis.get_scale().x
  m.transform = Transform3D(Basis(side, up, -fwd).scaled_local(Vector3.ONE * size), at + up * 0.01)
  if m.get_child_count() > 2:
   m.get_child(1).rotation.x = 0.14 * sin(time * 2.5)
   m.get_child(2).rotation.x = 0.32 + 0.085 * cos(time * 2.5)
 if ring.material_override: ring.material_override.albedo_color = Color("ffda71").lerp(Color.WHITE, 0.38 + 0.32 * sin(4.0 * time))

func walk(u, origin):
 var model = actors.get_node_or_null("Order" + str(u.uid))
 if not model or not motion or quick: return
 if model.has_meta("rig"):
  for sign_x in [-1, 1]:
   var leg = model.get_node(model.get_meta("rig") + ("LeftLeg" if sign_x < 0 else "RightLeg"))
   var stride = leg.create_tween()
   for angle in [0.54, -0.53, 0.44, -0.44, 0.0]:
    stride.tween_property(leg, "rotation:x", angle * sign_x, 0.072)
 var destination = model.position
 var start = place(origin)
 model.position = start
 var tween = model.create_tween()
 tween.set_trans(Tween.TRANS_SINE)
 tween.tween_property(model, "position", (destination + start) * 0.5 + start.normalized() * 0.056, 0.17)
 tween.tween_property(model, "position", destination, 0.19)
