extends Node3D
const Ground = preload("res://src/ground.gd")
const Almanac = preload("res://src/almanac.gd")
const Planet = preload("res://src/planet.gd")
const Arms = preload("res://src/heraldry.gd")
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
## Set by the player: the camera never shakes at all.
var steady = false
var night_override = -1.0
## The eclipse a scene is showing, and how far one disc has slid over the other: -1 to 1, 0 when they meet.
var omen_show = ""
var omen_slide = 0.0
## How far the camera has tipped up from the land to look at the sky, in radians.
var gaze = 0.0
var tilt_override = -1.0
## Zooming alone never tips the camera further than this. R, F and the middle button still can.
const STEEPEST = PI / 4.0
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
## Light effects: sunbeams, bright edges on clouds toward the sun, a path of light on the sea, light moving on shallow sea floor.
var ray_mat = ShaderMaterial.new()
var rays = MeshInstance3D.new()
var wood_share = 0.0
func glory(): return quality >= 2 if visuals.get("glory", -1) < 0 else visuals.glory == 1
var sky_dome = MeshInstance3D.new()
var camera_lift = 0.0
var storm = 0.0
var flash = 0.0
var full_sight = false
var weather_on = true
var weather_active = false
## Fronts of a world other than the one the game is played on.
var heavens = null
var local_weather = ""
var center_id = 0
var horizon = true
## The world of the star map that this is, if it is not home. It has days and a year of its own.
var turning = null
var Starkinds = preload("res://src/starkinds.gd")
var fixed_hour = -1.0
## A scene can hold the world at any time of year. Below -90 the calendar decides.
var fixed_year = -99.0
var year_now = 0.0
var hour_now = 0.0

var clock = -1.0
var motion = true
var quick = false
var quick_fight = false

const Pace = preload("res://src/pace.gd")
## What each preset, Low to Ultra, sets. Browsers go without multisampling below Ultra.
static func preset(level):
 var web = OS.has_feature("web")
 return [
  {"shadows": 0, "ground": 0, "plants": 0, "clouds": 1, "aa": 0, "scale": 0.6, "bloom": 0, "rulers": 0, "lens": 0, "cards": 1},
  {"shadows": 0, "ground": 1, "plants": 1, "clouds": 2, "aa": 0 if web else 1, "scale": 1.0, "bloom": 0, "rulers": 1, "lens": 1, "cards": 2},
  {"shadows": 2, "ground": 2, "plants": 2, "clouds": 2, "aa": 0 if web else 1, "scale": 1.0, "bloom": 1, "rulers": 2, "lens": 2, "cards": 2},
  {"shadows": 3, "ground": 3, "plants": 3, "clouds": 3, "aa": 1 if web else 2, "scale": 1.0, "bloom": 1, "rulers": 3, "lens": 2, "cards": 2}][level]
var shade = 2
## Finer control than the four presets. -1 follows the preset.
var visuals = {"shadows": -1, "ground": -1, "plants": -1, "clouds": 2, "bloom": -1, "aa": -1, "scale": 1.0, "light": 1.0, "contrast": 1.0, "colour": 1.0, "fps": 0, "units": 1, "scenery": 1, "rulers": -1, "lens": -1, "cards": -1, "view": -1, "zoom": 1, "glory": -1}
## Render distance: how far from the middle of the view plants, detail and shadows reach. -1 follows the preset.
const VIEW = [0.42, 0.68, 1.0, 1.35]
var reach_far = 1.0
## Zoom render distance: how high the camera can rise before woods, towns, herds, troops and marks grow simple and vanish.
const ZOOM = [0.65, 1.0, 1.7, 3.0]
var zoom_far = 1.0
## The height of the camera as far as detail is concerned.
func height(): return range_now / zoom_far
func apply_visuals():
 shade = visuals.shadows if visuals.shadows >= 0 else [0, 0, 2, 3][quality]
 sun.shadow_enabled = shade > 0
 sun.directional_shadow_mode = [DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS][shade]
 sun.shadow_blur = 1.6 if shade >= 2 else 1.0
 RenderingServer.directional_shadow_atlas_set_size([1024, 1024, 2048, 4096][shade], shade < 3)
 reach_far = VIEW[clampi(visuals.get("view", -1), 0, 3) if visuals.get("view", -1) >= 0 else [0, 1, 2, 3][quality]]
 zoom_far = ZOOM[clampi(int(visuals.get("zoom", 1)), 0, 3)]
 var env = world_env.environment
 if env:
  env.glow_enabled = quality >= 2 if visuals.bloom < 0 else visuals.bloom == 1
  env.tonemap_exposure = 0.83 * visuals.light
  env.adjustment_contrast = 1.09 * visuals.contrast
  env.adjustment_saturation = 0.94 * visuals.colour
 clouds.amount = [0.0, 0.45, 1.0, 1.5][visuals.clouds]
 clouds.wait = 0.0
 clouds.choose()
 var grain = quality if visuals.ground < 0 else visuals.ground
 if grain != fineness:
  fineness = grain
  fine_reset()
 terrain_mat.set_shader_parameter("detail_level", minf(fineness, 0.5) if visuals.scenery == 0 else float(fineness))
 for region in regions: for node in region.pairs.slice(0, 1): node[0].cast_shadow = int(shade > 0)
 scape.band = -1
 lush = quality if visuals.plants < 0 else visuals.plants
 wood_cache.clear()
 grove_band = -1
 var thick = [0.5, 1.0, 1.5][clampi(visuals.scenery, 0, 2)]
 if thick != density:
  density = thick
  scatter.clear()
  bed = {}
  wood_job = null
  if w and sim and not title and is_same(built_tiles, w.tiles): scape.refresh()
 if troops.size != clampi(visuals.units, 0, 3):
  troops.size = clampi(visuals.units, 0, 3)
  if w and sim and not title and is_same(built_tiles, w.tiles):
   troops.refresh()
   scape.refresh()
   scape.draw_herds()
 if is_inside_tree():
  var vp = get_viewport()
  vp.scaling_3d_scale = visuals.scale
  if visuals.aa >= 0: vp.msaa_3d = visuals.aa
  Engine.max_fps = visuals.fps
var fineness = 2
var lush = 2
## Share of trees, plants, rocks and deposits shown: the Scenery setting.
var density = 1.0

func set_quality(level):
 quality = clampi(level, 0, 3)
 apply_visuals()
 if w and is_same(built_tiles, w.tiles):
  # A well explored world keeps its ground, or it would all go back under cloud to be cut again.
  # Ground near the camera, plants and sky change at once; the far ground follows on the next load.
  if streaming and tile_mesh.size() > 150:
   clouds.seed_sky()
   clouds.choose()
   adorn()
   build_bank()
  else:
   built_tiles = null
   rebuild()


func _ready():
 add_child(shell)
 shell.add_child(maps)
 shell.add_child(groves)
 for i in 9:
  var mat = ShaderMaterial.new()
  mat.shader = preload("res://art/bird.gdshader") if i == 4 else preload("res://art/woodland.gdshader")
  mat.set_shader_parameter("leaves", preload("res://art/foliage.png"))
  mat.set_shader_parameter("leafy", 1.0 if i < 2 or i > 4 else 0.0)
  mat.set_shader_parameter("deciduous", 1.0 if i in [1, 6, 8] else 0.0)
  mat.set_shader_parameter("pole", 1.0 if i in [5, 6] else (-1.0 if i in [7, 8] else 0.0))
  mat.set_shader_parameter("graze", 1.0 if i == 3 else 0.0)
  grove_mats.append(mat)
 flame_mat.shader = preload("res://art/fire.gdshader")
 smoke_mat.shader = preload("res://art/smoke.gdshader")
 smoke_mat.set_shader_parameter("vapor", preload("res://art/vapor.png"))
 spray_mat = smoke_mat.duplicate()
 steam_mat = smoke_mat.duplicate()
 steam_mat.set_shader_parameter("steam", true)
 spray_mat.set_shader_parameter("spray", true)
 shell.add_child(actors)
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
 terrain_mat.shader = GROUND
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
 ray_mat.shader = preload("res://art/rays.gdshader")
 ray_mat.set_shader_parameter("vapour", preload("res://art/vapor.png"))
 ray_mat.render_priority = 120
 rays.mesh = sky_dome.mesh
 rays.material_override = ray_mat
 rays.extra_cull_margin = 160.0
 rays.cast_shadow = 0
 rays.visible = false
 add_child(rays)
 river_mat.shader = preload("res://art/river.gdshader")
 river_mat.set_shader_parameter("ripples", preload("res://art/vapor.png"))
 cover_mat.shader = preload("res://art/cover.gdshader")
 cover_mat.set_shader_parameter("vapor", load("res://art/vapor.png"))
 cover_mat.render_priority = 2
 mist_mat.shader = preload("res://art/mist.gdshader")
 mist_mat.set_shader_parameter("vapor", preload("res://art/vapor.png"))
 mist_mat.set_shader_parameter("billow", billows())
 mist_mat.render_priority = 1
 cover_mat.next_pass = mist_mat
 water_mat.render_priority = -1
 bank_mat.shader = preload("res://art/cumulus.gdshader")
 bank_mat.set_shader_parameter("vapor", preload("res://art/vapor.png"))
 bank_mat.render_priority = 2
 shell.add_child(bank)
 lay_abyss()
 clouds.setup(self)
 shell.add_child(clouds)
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
 preload("res://src/stones.gd").add(meshes)
 Habitat.Trifles.add_scenes(meshes)
 Habitat.Small.add(meshes)
 Littoral.grow(meshes)
 for bird in FLYING: meshes[bird] = preload("res://src/birds.gd").mesh(bird)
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
 shell.add_child(troops)
 troops.setup(self)
 shell.add_child(ribbons)
 shell.add_child(sorties)
 sorties.g = self
 shell.add_child(clash)
 clash.g = self
 shell.add_child(calamity)
 calamity.g = self
 ribbons.g = self
 for k in ["Elephantry"]:
  var figure = MeshInstance3D.new()
  figure.name = k
  figure.mesh = scape.meshes["~" + k]
  kit.add_child(figure)
 set_quality(quality)

func _exit_tree():
 help_close()
 kit.free()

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

const FLYING = ["Gull", "Macaw", "Bluemacaw", "Parrot", "Toucan", "Egret"]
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

## Soft cloud along the edge of the known world, and the high weather seen from orbit.
var bank = Node3D.new()
var bank_mat = ShaderMaterial.new()
var mist_mat = ShaderMaterial.new()
var clouds = preload("res://src/clouds.gd").new()
## The cloud thins away as sight grows and closes in again when land is forgotten. Its heads fade at the old
## edge and form at the new one, both led by the same `veil` as the deck behind them.
const RECEDE = 0.45
var before = {}
var before_of = [-1, null]
var opening = {}
var closing = {}
var shift = 1.0
var fades = {}
var veil_img
var veil_tex
var heads = {}
func recede():
 var known = before_of[0] == sim.p.id and is_same(before_of[1], w.tiles)
 var now = {}
 for i in sim.p.seen: if shown.has(i): now[i] = true
 var gained = {}
 var lost = {}
 if known:
  for i in now: if not before.has(i): gained[i] = 0.0
  for i in before: if not now.has(i): lost[i] = 0.0
  if gained.is_empty() and lost.is_empty(): return
 var glide = known and motion and not quick and gained.size() + lost.size() < 220
 # What was still on its way is where it was going; the next change starts from there.
 for set in [opening, closing]: for i in set: set_veil(i, 1.0 if set == closing else 0.0)
 opening = gained if glide else {}
 closing = lost if glide else {}
 shift = 0.0 if glide else 1.0
 # Rings outward from the old edge, so that the deck gives way in step with the wall.
 for set in [opening, closing]:
  var ring = []
  for i in set: if w.tiles[i].adj.any(func(a): return before.has(a) if set == opening else not before.has(a)): ring.append(i)
  var done = {}
  for i in ring: done[i] = 0
  var deep = 0
  while ring:
   var next = []
   for i in ring:
    for a in w.tiles[i].adj:
     if set.has(a) and not done.has(a):
      done[a] = done[i] + 1
      deep = maxi(deep, done[a])
      next.append(a)
   ring = next
  for i in set: set[i] = 0.55 * done.get(i, 0) / float(deep + 1)
 before = now.duplicate()
 before_of = [sim.p.id, w.tiles]
 hemmed = {}
 for i in before: for a in w.tiles[i].adj: if not before.has(a):
  hemmed[i] = true
  break
 for set in [opening, closing]:
  for i in set:
   hemmed[i] = true
   for a in w.tiles[i].adj: hemmed[a] = true
 slopes = {}
 for i in hemmed: if before.has(i):
  for a in w.tiles[i].adj: if not before.has(a): slopes[a] = maxf(slopes.get(a, 0.0), brink(i))
 for i in w.tiles.size(): set_veil(i, 0.0 if before.has(i) else 1.0)
 for i in opening: set_veil(i, 1.0)
 for i in closing: set_veil(i, 0.0)
 veil_tex.update(veil_img)

## Known land that the hem of the cloud reaches over.
var hemmed = {}
## Hidden tiles beside it, and how high the known land next to them stands: there the cloud comes down over a whole tile.
var slopes = {}
func set_veil(i, amount):
 var hem = hemmed.has(i)
 veil_img.set_pixel(i % 64, i / 64, Color(amount, 1.0 if hem or slopes.has(i) else 0.0, (slopes.get(i, 0.0) * 0.5 if not before.has(i) else brink(i) if hem else 0.0) / 1.5))

## How high the rim of a known tile stands at most. The cloud beside it climbs as high, so that hills and mountains run
## into it and never end in a cut side. Only ever asked of known land.
var brinks = {}
func brink(i):
 if not brinks.has(i):
  var t = w.tiles[i]
  var top = 0.0
  if not t.water:
   for k in t.corners.size(): for v in [t.corners[k], (t.corners[k] + t.corners[k - 1]).normalized()]: top = maxf(top, w.landscape(v, i)[0])
  brinks[i] = clampf(top, 0.0, 1.5)
 return brinks[i]

func ease_sight(delta):
 if shift < 1.0:
  shift = minf(1.0, shift + delta / RECEDE)
  for i in opening: set_veil(i, 1.0 - smoothstep(opening[i], opening[i] + 0.45, shift))
  for i in closing: set_veil(i, smoothstep(closing[i], closing[i] + 0.45, shift))
  veil_tex.update(veil_img)
  if shift >= 1.0:
   opening = {}
   closing = {}
   build_bank()
 if fades.is_empty(): return
 for i in fades.keys():
  var c = state_img.get_pixel(i % 64, i / 64)
  c.g = move_toward(c.g, fades[i], delta * 2.6)
  state_img.set_pixel(i % 64, i / 64, c)
  if absf(c.g - fades[i]) < 0.005: fades.erase(i)
 state_tex.update(state_img)

## The wall is built well past the horizon, and again only when the view comes near the end of it.
var bank_axis = Vector3.ZERO
func bank_short():
 if bank_axis == Vector3.ZERO: return true
 var eye = shell.global_transform.affine_inverse() * cam.global_position
 return eye.angle_to(bank_axis) + acos(clampf(R / eye.length(), -1.0, 1.0)) + 0.16 > acos(0.25)

## A dark floor deep under everything. Where known sea ends beside the unknown, its bed ends sooner to the eye than its
## surface, and without this the far side of the sky would show through the water there.
var abyss = MeshInstance3D.new()
func lay_abyss():
 var ball = SphereMesh.new()
 ball.radius = R - 1.3
 ball.height = 2.0 * ball.radius
 ball.radial_segments = 48
 ball.rings = 24
 abyss.mesh = ball
 var m = StandardMaterial3D.new()
 m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_color = Color("04101f")
 abyss.material_override = m
 abyss.cast_shadow = 0
 shell.add_child(abyss)

## The unknown tiles that touch known land, in order. That depends on what is known and not on the camera, so `paint` empties
## it and turning the globe only chooses among them.
var bank_rim = null
func bank_edge() -> PackedInt32Array:
 var known = [shown.size(), sim.p.seen.size() if sim else 0, sim.p.id if sim else -1]
 if bank_rim != null and bank_rim[0] == known and is_same(bank_rim[1], w.tiles): return bank_rim[2]
 var beside = {}
 for i in shown:
  if not knows(i): continue
  for a in w.tiles[i].adj: if not beside.has(a) and not laid(a): beside[a] = true
 var order = PackedInt32Array(beside.keys())
 order.sort()
 bank_rim = [known, w.tiles, order]
 return order

## The heads over each of them, kept until another of its neighbours becomes known or is forgotten, or `brinks` is emptied.
var tile_heads = {}
## Those over one tile, by their place in it.
func bank_heads(i):
 var t = w.tiles[i]
 var near = 0
 for k in t.corners.size(): near |= int(laid(across(i, k))) << k
 var had = tile_heads.get(i)
 if had and had[0] == near: return had[1]
 var fresh = {}
 var wide = w.spacing * R
 var beside = -1
 var open_side = Vector3.ZERO
 for k in t.corners.size():
  var o = across(i, k)
  if not laid(o): continue
  if beside < 0 or brink(o) > brink(beside): beside = o
  # Which way the known land lies. Between two known tiles the cloud keeps small on every side.
  var away = (w.tiles[o].p - t.p).normalized()
  open_side += away
  var sides = t.corners.size()
  var narrow = laid(across(i, (k + sides / 2) % sides)) or laid(across(i, (k + sides / 2 + 1) % sides))
  if narrow: away = Vector3.ZERO
  # Low ones along the border, higher ones behind them.
  for j in 5:
   var luck = fposmod(sin(i * 12.9898 + o * 4.1 + j * 78.233) * 43758.5453, 1.0)
   var more = fposmod(luck * 97.13, 1.0)
   var low = j < 3
   var v = t.corners[k].lerp(t.corners[k - 1], (j + 0.2 + 0.6 * luck) / 3.0 if low else (j - 2.8 + 0.6 * luck) / 2.0).lerp(t.p, 0.06 + 0.26 * more if low else 0.4 + 0.35 * more).normalized()
   var size = wide * (0.27 + 0.13 * more if low else 0.46 + 0.26 * more)
   fresh[Vector3i(i, k, j)] = [v, 0.05 + 0.08 * luck + 0.6 * brink(o) if low else maxf(0.36 + 0.14 * luck, brink(o)), size, Color(i % 2048, o % 2048, i / 2048 + 16 * (o / 2048), (0.0 if low else 1.0) + 0.02 + 0.95 * luck), away]
 if beside >= 0:
  # And a broad one over the middle, which rounds off the shoulder of the bank.
  var luck = fposmod(sin(i * 7.77) * 24634.63, 1.0)
  fresh[Vector3i(i, -1, 0)] = [t.p, maxf(0.3, 0.8 * brink(beside)) + 0.08 * luck, wide * (0.7 + 0.2 * luck), Color(i % 2048, beside % 2048, i / 2048 + 16 * (beside / 2048), 1.02 + 0.95 * luck), open_side if open_side.length() > 0.3 else Vector3.ZERO]
 for key in fresh:
  var e = fresh[key]
  # The third axis points to the known land. Where that lies all round, two is added to the kind instead.
  var side = (e[4] - e[0] * e[4].dot(e[0])).normalized()
  var frame = Basis(e[0].cross(side), e[0], side) if side else pose(e[0])
  var x = frame.scaled_local(Vector3.ONE * e[2])
  var o = e[0] * (R + e[1])
  e.append(PackedFloat32Array([x.x.x, x.y.x, x.z.x, o.x, x.x.y, x.y.y, x.z.y, o.y, x.x.z, x.y.z, x.z.z, o.z, e[3].r, e[3].g, e[3].b, e[3].a if side else e[3].a + 2.0]))
  e.append(Vector3i(((e[0] + Vector3.ONE) * 1.9).floor()))
 tile_heads[i] = [near, fresh]
 return fresh

## The heads of cloud over the country of one region, each between two cells that are both hidden. The veil alone decides
## which of them stand, so they are laid once for a world. Low ones first, so that crowns are painted over what they rise from.
func lay_heads(group, bucket, axis):
 var wide = w.spacing * R
 var many = [5, 7, 9, 9][quality]
 var all = []
 deck(axis, -1)
 for i in bucket:
  var t = w.tiles[i]
  var sides = t.corners.size()
  for j in many:
   var luck = fposmod(sin(i * 12.9898 + j * 78.233) * 43758.5453, 1.0)
   var more = fposmod(luck * 97.13, 1.0)
   var k = (j * 2 + int(luck * 3.0)) % sides
   var o = across(i, k)
   # A golden spiral over the cell, out to its border, each head beside the neighbour that lies nearest to it.
   var out = sqrt((j + 0.3 + 0.5 * more) / many)
   var v = t.p.lerp(t.corners[k].lerp(t.corners[k - 1], 0.15 + 0.7 * luck), out * 0.98).normalized()
   # Heaps several cells wide, with hollows between them.
   var heap_ = clampf(0.5 + 1.1 * swells.get_noise_3dv(v * 2.2 / w.lay + Vector3.ONE * 7.0), 0.0, 1.0)
   var high = smoothstep(0.35, 0.9, 0.5 * heap_ + 0.5 * more)
   var size = wide * lerpf(0.26, 0.46, high) * (0.85 + 0.3 * luck)
   var up = deck(v, i) - 0.3 * size + 0.13 * high * minf(wide, 1.0)
   all.append([up, v, size, Color(i % 2048, o % 2048, i / 2048 + 16 * (o / 2048), (5.0 if high > 0.5 else 4.0) + 0.02 + 0.95 * luck)])
 all.sort_custom(func(a, b): return a[0] < b[0])
 var mm = heap(all.size())
 var rows = PackedFloat32Array()
 for e in all:
  var x = pose(e[1]).scaled_local(Vector3.ONE * e[2])
  var o = e[1] * (R + e[0])
  rows.append_array(PackedFloat32Array([x.x.x, x.y.x, x.z.x, o.x, x.x.y, x.y.y, x.z.y, o.y, x.x.z, x.y.z, x.z.z, o.z, e[3].r, e[3].g, e[3].b, e[3].a]))
 mm.buffer = rows
 var node = MultiMeshInstance3D.new()
 node.name = "Heads"
 node.multimesh = mm
 node.material_override = bank_mat
 node.cast_shadow = 0
 node.extra_cull_margin = 1.0
 group.add_child(node)

func build_bank():
 bank_axis = shell.basis.inverse() * Vector3.BACK
 var fresh = {}
 if not title and not full_sight and horizon:
  for i in bank_edge(): if bank_axis.dot(w.tiles[i].p) >= 0.25: fresh.merge(bank_heads(i))
 # While land is being uncovered, the heads of the old edge stay to fade away beside those of the new one.
 var all = fresh
 if shift < 1.0:
  all = heads.duplicate()
  all.merge(fresh, true)
 heads = fresh if shift >= 1.0 else all
 # They stand in blocks, so that those outside the picture are left out of it.
 var blocks = {}
 for e in all.values():
  var key: Vector3i = e[6]
  if not blocks.has(key): blocks[key] = []
  blocks[key].append(e)
 bank_blocks = []
 for node in bank.get_children():
  bank.remove_child(node)
  node.queue_free()
 for list in blocks.values():
  var node = MultiMeshInstance3D.new()
  node.multimesh = heap(list.size())
  var middle = Vector3.ZERO
  var rows = PackedFloat32Array()
  for e in list:
   rows.append_array(e[5])
   middle += e[0]
  node.multimesh.buffer = rows
  node.material_override = bank_mat
  node.cast_shadow = 0
  node.extra_cull_margin = 1.0
  bank.add_child(node)
  middle = middle.normalized()
  var reach_ = 0.0
  for e in list: reach_ = maxf(reach_, middle.angle_to(e[0]))
  bank_blocks.append([node, middle, reach_])

var bank_blocks = []
var head_mesh = QuadMesh.new()
func heap(n):
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_custom_data = true
 mm.mesh = head_mesh
 mm.instance_count = n
 return mm

const LENS_COLORS = [Color("428bc4"), Color("ff7532")]
const HAZARD_COLORS = {"Plague": Color("9aa832"), "Earthquake": Color("b08a5a"), "Eruption": Color("e8452a"), "Flood": Color("3f8fe0"), "Hurricane": Color("8fd0e8"), "Tsunami": Color("2a6ab8"), "Drought": Color("e8c048"), "Wildfire": Color("f08a2a"), "Blizzard": Color("eef4ff"), "Tornado": Color("9aa0a8"), "Avalanche": Color("b8c8dc"), "Sandstorm": Color("c89a5a"), "Locusts": Color("8a8f3a")}
const SUB_DESKTOP = 6
const SUB_WEB = 4
var built_tiles = null
const GROUND = preload("res://art/terrain.gdshader")
const GIANT = preload("res://art/giant.gdshader")
var terrain_mat = ShaderMaterial.new()
## Heads of cloud packed side by side in a block that repeats, for the vapour of the giants.
static var vapour_heads = null
static func billows():
 if vapour_heads: return vapour_heads
 var f = FastNoiseLite.new()
 f.noise_type = FastNoiseLite.TYPE_CELLULAR
 f.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
 f.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN_SQUARED
 f.fractal_type = FastNoiseLite.FRACTAL_NONE
 f.frequency = 0.075
 f.seed = 71
 var slices = f.get_seamless_image_3d(64, 64, 64, true)
 vapour_heads = ImageTexture3D.new()
 vapour_heads.create(slices[0].get_format(), 64, 64, 64, false, slices)
 return vapour_heads

## A giant shows cloud where other worlds show ground. The bands and storms lie where its tiles say they do.
func cloud_over():
 var img = Image.create(128, 64, false, Image.FORMAT_RF)
 for y in 64: for x in 128:
  var lat_ = PI * (0.5 - (y + 0.5) / 64.0)
  var lon_ = TAU * ((x + 0.5) / 128.0 - 0.5)
  img.set_pixel(x, y, Color(w.wander.get_noise_3dv(Vector3(sin(lon_) * cos(lat_), sin(lat_), cos(lon_) * cos(lat_))) * 0.5 + 0.5, 0, 0))
 terrain_mat.set_shader_parameter("deck", ImageTexture.create_from_image(img))
 var spin = []
 for k in 6: spin.append(Vector4(w.whirls[k][0].x, w.whirls[k][0].y, w.whirls[k][0].z, w.whirls[k][1]) if k < w.whirls.size() else Vector4())
 terrain_mat.set_shader_parameter("whirls", spin)
 terrain_mat.set_shader_parameter("billow", billows())
 terrain_mat.set_shader_parameter("bright", Color(w.palette.Frost))
 terrain_mat.set_shader_parameter("middle", Color(w.palette.Grassland))
 terrain_mat.set_shader_parameter("dark", Color(w.palette["Ice sheet"]))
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
var grid = 0.17
## The ground of another world: no game is played on this globe itself, but its lenses and its grid can be shown.
var abroad = false

## The ground read for a band of settlers, as {tile: color}. While a band is in hand it takes the place of the chosen lens
## and is painted by the same hand.
var survey = {}
func survey_ground(got):
 if got == survey: return
 survey = got
 if title or not lens_tex: return
 if survey.is_empty() and lens == 0: lens_img.fill(Color(0, 0, 0, 0))
 else: for i in w.tiles.size(): lens_img.set_pixel(i % 64, i / 64, lens_color(i))
 lens_tex.update(lens_img)

func lens_color(i):
 if survey: return survey.get(i, Color(0, 0, 0, 0))
 var t = w.tiles[i]
 if lens == 1 and t.owner >= 0: return sim.tone(t.owner)
 if lens==2:return LENS_COLORS[0].lerp(LENS_COLORS[1],clamp(t.heat,0.,1.))
 if lens==3:
  if sim.shown_res(t):return Color("f0c464")
  var offered=Planet.sources(t)
  if offered:return Color("9aa4ab") if offered[0]=="Stone" else Color("5d9a4e")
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
 # Weather over country nobody has seen stays unseen.
 var kinds = data[1].duplicate()
 if not title: kinds.fill(-1.0)
 cover_mat.set_shader_parameter("kinds", kinds)
 clouds.set_fronts(data)

var cloud3d_mat = ShaderMaterial.new()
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
    col = sim.hue(sim.players[top]) if top >= 0 and top < sim.players.size() else Color("8a8a8a")
    col.a = clamp(0.35 + float(n) / max(1, c.pop) * 0.65, 0.0, 1.0)
   7:
    var top = -1
    var n = 0
    for id in c.faith:
     if c.faith[id] > n:
      n = c.faith[id]
      top = id
    col = sim.hue(sim.players[top]).lerp(Color.WHITE, 0.25) if top >= 0 and top < sim.players.size() and sim.players[top].faith else Color("6a6a6a")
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
   if t.has("sinking"): lens_cache[i] = Color("ff5fa8")
   elif t.has("dry"): lens_cache[i] = Color("2a6ab8")
   elif sim.Climate.at_risk(sim, i, 1.0): lens_cache[i] = Color("5fb6ff")
   if t.res in ["Copper", "Iron", "Coal", "Oil", "Gold", "Uranium", "Aluminium"] and t.has("reserve") and t.reserve < 40 and not lens_cache.has(i): lens_cache[i] = Color("e0a040")

func tint(i):
 var c = lens_color(i)
 return c if c.a > 0 else w.color(w.tiles[i])

## Canonical point on a cell edge so neighboring cells produce bit-identical vertices.
func edge_point(a, b, f):
 if a.x < b.x or (a.x == b.x and (a.y < b.y or (a.y == b.y and a.z < b.z))): return a.lerp(b, f).normalized()
 return b.lerp(a, 1.0 - f).normalized()

## The cloud deck over unexplored land: a blanket that follows the ground a little above it.
var deck_cache = {}
var swells
func deck(v, id):
 var key = Vector3i(int(v.x * 20000.0), int(v.y * 20000.0), int(v.z * 20000.0))
 if deck_cache.has(key): return deck_cache[key]

 if not swells:
  swells = FastNoiseLite.new()
  swells.fractal_octaves = 2
  swells.frequency = 3.0
 # Gentle swells a few cells long, lower over small cells.
 var h = (0.42 + 0.15 * swells.get_noise_3dv(v / w.lay)) * lerpf(1.0, w.lay, 0.5)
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
var keep_sub = 7
var fine_tiles = {}
var fine_job = null
var fine_layouts = {}
## How finely each tile on show is cut, so the ones underfoot can be cut again more finely.
var fine_grade = {}
const FINE = [1, 3, 4, 6]
const FINE_CAP = [0, 14, 26, 44]
## At the highest setting the tiles right under a low camera get a second, much denser cut.
const CLOSEST = 11
func grade_for(i, d):
 if w.carve.has(i): return [6, 7, 8, 11][fineness]
 # Streets and yards are cut finely enough to show their banks and thresholds.
 if scape.grading.maps.has(i) and range_now < 5.0: return maxi([1, 5, 6, 8][fineness], CLOSEST if fineness == 3 and range_now < 4.2 and d < 1.7 else 0)
 return CLOSEST if fineness == 3 and range_now < 4.2 and d < 1.7 else FINE[fineness]

## Pieces along one side of a tile that carries a natural wonder: at full detail, on the first quick cut that already
## has the right shape, and in the country around it. The everyday mesh differs from size to size, so count pieces.
const WONDER_CUT = [28, 38, 50, 72]
## Wonders that lie flat, where half the detail is plenty.
const FLAT_WONDERS = [2, 5, 8, 15, 20, 23, 32, 42]
func pieces(n): return maxi(1, ceili(n / float(keep_sub)))
## The first quick cut has half the pieces of the full one, which then takes over all that it worked out.
func first_grade(i, full): return full / 2 if full == pieces(WONDER_CUT[fineness] * 0.5) * 2 else full
func wonder_grade(i):
 var k = w.tiles[i].get("natural_id", 0)
 var half = pieces(WONDER_CUT[fineness] * 0.5)
 # Beside a wonder half as many, so that a shared edge can be cut alike on both sides.
 if k <= 0: return half
 return half if k in FLAT_WONDERS else half * 2

## The country right beside a wonder whose landform reaches over the border. Edges between two such tiles are cut in
## full, so that a gorge can pass from one to the next.
var kin = {}
func keen(i): return w.tiles[i].get("natural_id", 0) > 0 or kin.has(i)

## Falling water and lakes of a wonder wait until the ground that holds them has been cut.
var airs = {}
func show_air():
 for i in airs:
  var ready = title or w.Landmarks.table(w, i).all(func(a): return fine_grade.has(a))
  for node in airs[i]: if is_instance_valid(node): node.visible = ready

func fine_reset():
 for k in shelf: if is_instance_valid(shelf[k][0]): shelf[k][0].queue_free()
 shelf.clear()
 help_cut = false
 for k in fine_tiles: if is_instance_valid(fine_tiles[k]): fine_tiles[k].queue_free()
 fine_tiles.clear()
 fine_grade.clear()
 fine_job = null
 fine_rest = []
 border.clear()
 fine_seed.clear()
 kin.clear()
 middles_of = null

## Where every tile stands and which are natural wonders, so the search below need not open each tile.
var middles = PackedVector3Array()
var middles_of = null
var sights = []
## The tile across each side of a tile. The grid never changes, so it is asked only once.
var mates_of = {}
func across(i, k):
 if not mates_of.has(i):
  var t = w.tiles[i]
  var list = []
  for n in t.corners.size(): list.append(neighbor(t, (t.corners[n] + t.corners[n - 1]).normalized()))
  mates_of[i] = list
 return mates_of[i][k]

func know_middles():
 if middles.size() != w.tiles.size() or not is_same(middles_of, w.tiles):
  middles_of = w.tiles
  middles.clear()
  sights.clear()
  kin.clear()
  for i in w.tiles.size():
   middles.append(w.tiles[i].p)
   var k = w.tiles[i].get("natural_id", 0)
   if k <= 0: continue
   sights.append(i)
   if k not in FLAT_WONDERS: for a in w.tiles[i].adj: if w.tiles[a].get("natural_id", 0) <= 0: kin[a] = true

# ---- the helper
## While a picture is drawn the scripts stand still, and until the screen is ready for the next one there is nothing to do.
## A second thread uses just that time to cut close-up ground and to work out plants. It holds the world only from the moment
## drawing begins until it ends, when it stops after the point it is at: nothing else ever runs beside it, so the many tables
## of the world need no locks. It must never call on the graphics card, which would wait for the drawing to end.
## A browser has no second thread; there, and where nothing is drawn, all is done in `refine` as before.
var helper: Thread = null
var help_go = Semaphore.new()
var help_done = Semaphore.new()
var help_stop = false
var help_quit = false
var help_wanted = false
var helping = false
## Two globes may share tables, so only one of them has a helper at work.
static var help_one = false
## Whether the tile in work is finished, and how long the helper worked on the ground since the last frame, in microseconds.
var help_cut = false
var help_spent = 0
static var help_able = OS.has_feature("threads") and not OS.has_feature("web") and OS.get_processor_count() > 1

func _enter_tree():
 if not help_able or RenderingServer.frame_pre_draw.is_connected(help_begin): return
 RenderingServer.frame_pre_draw.connect(help_begin)
 RenderingServer.frame_post_draw.connect(help_end)

func help_close():
 if not RenderingServer.frame_pre_draw.is_connected(help_begin): return
 help_end()
 RenderingServer.frame_pre_draw.disconnect(help_begin)
 RenderingServer.frame_post_draw.disconnect(help_end)
 if helper:
  help_quit = true
  help_go.post()
  helper.wait_to_finish()
  helper = null
  help_quit = false

func help_begin():
 if not help_wanted or help_one: return
 help_wanted = false
 if fine_job == null and wood_job == null or not is_same(built_tiles, w.tiles): return
 if helper == null:
  helper = Thread.new()
  helper.start(help)
 help_stop = false
 helping = true
 help_one = true
 help_go.post()

func help_end():
 if not helping: return
 help_stop = true
 help_done.wait()
 helping = false
 help_one = false

func help():
 while true:
  help_go.wait()
  if help_quit: return
  var began = Time.get_ticks_usec()
  if fine_job != null and not help_cut:
   while not help_stop and not help_cut: help_cut = fine_step(fine_job, 1 << 60)
   help_spent += Time.get_ticks_usec() - began
  if wood_job != null and lush >= 2:
   # What grows on the tiles that the woods in work will come to next.
   for k in range(wood_job.at, wood_job.list.size()):
    var i = int(wood_job.list[k].y)
    while not help_stop and not sown(i, Time.get_ticks_usec() + 200): pass
    if help_stop: break
  help_done.post()

## Close-up ground that the view has left, kept for a while in case it comes back: [mesh, how fine, shadows]. A tile is
## taken off as soon as its ground changes, in `recut`, and all of them in `fine_reset`.
var shelf = {}
const SHELF = 60
func shelve(i):
 if shelf.has(i): shelf[i][0].queue_free()
 shelf.erase(i)
 fine_tiles[i].visible = false
 shelf[i] = [fine_tiles[i], fine_grade[i], int(quality >= 2)]
 if shelf.size() <= SHELF: return
 var oldest = shelf.keys()[0]
 shelf[oldest][0].queue_free()
 shelf.erase(oldest)

func unshelve(i, grade):
 var had = shelf.get(i)
 if had == null or had[1] != grade or had[2] != int(quality >= 2): return false
 shelf.erase(i)
 if fine_tiles.has(i): fine_tiles[i].queue_free()
 had[0].visible = true
 fine_tiles[i] = had[0]
 fine_grade[i] = grade
 if w.tiles[i].get("natural_id", 0) > 0: show_air()
 scape.stamp_mark(i)
 return true

var fine_rest = []
func refine(budget = 4000, only_wonders = false):
 if title or tile_mesh.is_empty() or (w.carve.is_empty() and w.naturals.is_empty() and (fineness < 1 or not horizon)): return
 var began = Time.get_ticks_usec()
 var helped = help_spent
 help_spent = 0
 if help_cut:
  help_cut = false
  if fine_job != null:
   fine_finish(fine_job)
   fine_job = null
 # Work begun on far country gives way to a wonder that came into view, or its water and spray would wait for all the rest.
 if fine_job != null and not fine_job.haste and range_now < 9.0:
  know_middles()
  var eye = shell.basis.inverse() * Vector3.BACK
  if sights.any(func(i): return not fine_grade.has(i) and i != fine_job.id and eye.distance_to(middles[i]) < 0.5 and laid(i) and not w.carve.has(i)): fine_job = null
 if fine_job == null:
  var axis = shell.basis.inverse() * Vector3.BACK
  # Once everything in view is as fine as it should be, there is nothing to look for until something moves.
  var still = [axis, range_now, fineness, horizon, fine_grade.size(), shown.size(), w.carve.size(), sim.turn if sim else 0]
  if still == fine_rest: return
  know_middles()
  # What to cut and how finely, in order: [distance, tile, grade].
  var by_distance = func(a, b): return a[0] < b[0]
  # Ground reshaped by people exists only in the finer mesh, so it is cut first and from any height.
  var cuts = []
  for i in w.carve: if laid(i) and axis.distance_to(w.tiles[i].p) < 1.25: cuts.append([axis.distance_to(w.tiles[i].p), i, grade_for(i, 0.0)])
  cuts.sort_custom(by_distance)
  cuts = cuts.slice(0, 48)
  # Then the wonders: those near the camera at once, first roughly and then in full, and the rest while there is
  # nothing better to do, so that they stand ready before anyone comes to look.
  var near = []
  var later = []
  for i in sights + kin.keys():
   if w.carve.has(i) or not laid(i): continue
   var d: float = axis.distance_to(middles[i])
   (near if d < 0.5 and range_now < 9.0 else later).append([d + (0.6 * w.spacing if kin.has(i) else 0.0), i, wonder_grade(i)])
  near.sort_custom(by_distance)
  later.sort_custom(by_distance)
  near = near.slice(0, 60)
  later = later.slice(0, 40)
  # The country beside a wonder comes after the wonder itself and is cut only once.
  var rough_first = func(e): return [e[0] - (0.5 if kin.has(e[1]) else 1.4) * w.spacing, e[1], first_grade(e[1], e[2])]
  near += near.map(rough_first)
  near.sort_custom(by_distance)
  var want = cuts + near
  var urgent = want.size()
  if not only_wonders:
   var close = []
   if range_now < 6.5 and fineness > 0 and horizon:
    for i: int in middles.size():
     var d: float = axis.distance_to(middles[i]) / w.spacing
     if d > 4.4 or w.carve.has(i) or keen(i) or not laid(i): continue
     var t = w.tiles[i]
     var shore = t.water and t.adj.any(func(a): return not w.tiles[a].water)
     if t.water and not shore and t.kind != "Lake" and t.bio != "Sea ice": continue
     var rough = 1.6 if t.kind in ["Mountains", "Volcano"] or t.bio == "Sea ice" else 1.5 if t.kind == "Hills" or w.capped(t) else (1.0 if t.get("cliff", false) or t.river >= 0 or shore else 0.3)
     if scape.grading.maps.has(i): rough += 1.5
     close.append([d - rough, i, grade_for(i, d)])
    close.sort_custom(by_distance)
    close = close.slice(0, FINE_CAP[fineness])
   want += close + later.map(rough_first) + later.slice(0, 16)
  if not shelf.is_empty():
   var back = false
   for e in want: if fine_grade.get(e[1], 0) < e[2] and unshelve(e[1], e[2]): back = true
   if back: scape.pad_tex.update(scape.pad_img)
  var next = -1
  for n in want.size():
   if fine_grade.get(want[n][1], 0) < want[n][2]:
    next = n
    break
  if next < 0:
   if not only_wonders: fine_rest = still
   return
  var id = want[next][1]
  if not only_wonders and not fine_tiles.has(id):
   var wanted = {}
   for e in want: wanted[e[1]] = true
   # A wonder once cut stays cut.
   for i in sights: wanted[i] = true
   if fine_tiles.size() >= wanted.size():
    var changed = false
    for k in fine_tiles.keys(): if not wanted.has(k):
     shelve(k)
     fine_tiles.erase(k)
     fine_grade.erase(k)
     scape.stamp_mark(k)
     changed = true
    if changed:
     scape.pad_tex.update(scape.pad_img)
     show_air()
  fine_job = {"id": id, "much": want[next][2], "haste": next < urgent, "wedge": 0, "at": 0, "face": 0, "bases": [], "hems": [], "v": PackedVector3Array(), "n": PackedVector3Array(), "h": PackedFloat32Array(), "e": PackedFloat32Array(), "c": PackedColorArray(), "o": PackedVector4Array(), "u": PackedVector2Array(), "u2": PackedVector2Array(), "rep": PackedInt32Array(), "sum": PackedVector3Array(), "i": PackedInt32Array(), "rim": {}}
 if only_wonders and not fine_job.haste: return
 if fineness == 3: budget = maxi(budget, 7000)
 # What the rest of the frame takes sets the pace: on a slow machine a fixed few milliseconds a frame would keep a
 # wonder rough for minutes. While the view moves, smoothness comes first.
 if gliding: budget = maxi(budget, 9000) if fine_job.haste else budget
 else: budget = maxi(budget, clampi(int(frame_rest * 0.6), 12000, 40000) if fine_job.haste else mini(int(frame_rest * 0.2), 9000))
 help_wanted = true
 # Where the helper gets on with it, this thread only puts the finished tiles in place.
 if helped > 1500:
  fine_spent = Time.get_ticks_usec() - began
  return
 var until = began + budget - helped
 while Time.get_ticks_usec() < until:
  if fine_step(fine_job, until):
   fine_finish(fine_job)
   fine_job = null
   break
 fine_spent = Time.get_ticks_usec() - began

## How long the last frame took apart from this work, how long this work took in it, both in microseconds, and
## whether the view is on the move.
var frame_rest = 0.0
var fine_spent = 0
var gliding = false

## The points of one wedge in the order they are worked out: every second one first, then those between. Each of the
## latter knows the two it lies between, so that level ground need not be sampled as closely as a cliff.
func fine_layout(sub):
 var plain = fan_layout(sub, sub)
 var rows = plain[0]
 var order = [[], [], []]
 for p in plain[1]: order[0 if p.x >= sub or p.x % 4 == 0 and p.y % 4 == 0 else (1 if p.x % 2 == 0 and p.y % 2 == 0 else 2)].append(p)
 var points = order[0] + order[1] + order[2]
 var at = {}
 for n in points.size(): at[points[n]] = n
 var from = PackedInt32Array()
 var to = PackedInt32Array()
 for p in points:
  var step = 0
  if p.x < sub:
   if p.x % 2 or p.y % 2: step = 1
   elif p.x % 4 or p.y % 4: step = 2
  # The points on either side along whichever line of the net this one stands on.
  var way = Vector2i((p.x / step) % 2, (p.y / step) % 2) * step if step else Vector2i.ZERO
  var known = step > 0 and at.has(p - way) and at.has(p + way) and p.x + way.x <= sub
  from.append(at[p - way] if known else -1)
  to.append(at[p + way] if known else -1)
 var faces = [PackedInt32Array(), PackedInt32Array()]
 for tri in plain[2]:
  faces[0].append_array([at[tri[0]], at[tri[1]], at[tri[2]]])
  faces[1].append_array([at[tri[0]], at[tri[2]], at[tri[1]]])
 # Down the two sides of the wedge, which its neighbours share, and along the edge of the tile.
 var left = PackedInt32Array()
 var right = {}
 for r in rows + 1:
  left.append(at[Vector2i(r, 0)])
  right[at[Vector2i(r, mini(r, sub))]] = r
 var rim = PackedInt32Array()
 for j in sub + 1: rim.append(at[Vector2i(rows, j)])
 return {"rows": rows, "at": at, "points": points, "coarse": order[0].size() + order[1].size(), "from": from, "to": to, "faces": faces, "left": left, "right": right, "rim": rim, "one": at[Vector2i(1, 0)], "two": at[Vector2i(1, 1)]}

## The last rough cut of each wonder tile, kept until the full one has been made.
var fine_seed = {}
## Ground along the border of two finely cut tiles, worked out by whichever comes first and used by both.
var border = {}

func border_point(job, b: Vector3, c: Vector3, f: float, t):
 var at = 0 if f <= 0.0 else (2 if f >= 1.0 else 1)
 var v: Vector3 = b if at == 0 else (c if at == 2 else edge_point(b, c, f))
 var spot = Vector3i((v * 20000.0).round())
 if not job.near.has(spot):
  var s = w.landscape(v, job.id)
  var on = v * (R + s[0])
  # Measured the same way from both sides, so that the light agrees across the edge.
  var along = (c - b).normalized() * w.spacing * (0.02 if job.id < job.other else -0.02)
  var out = along.cross(v)
  var q1 = (v + along).normalized()
  var q2 = (v + out).normalized()
  var lean = (q1 * (R + w.landscape(q1, job.id)[0]) - on).cross(q2 * (R + w.landscape(q2, job.id)[0]) - on).normalized()
  var plain = tile_mesh[job.id]
  # A corner belongs to a third tile as well and keeps the place it has in the everyday mesh.
  if at != 1: on = plain.tv[job.edge + (0 if at == 0 else keep_sub)]
  job.near[spot] = [s, on, lean if lean.dot(v) > 0.0 else -lean]
 return job.near[spot]

## Work on one tile until the clock runs out. True once every point and every slope is known.
func fine_step(job, until):
 var t = w.tiles[job.id]
 var sides = t.corners.size()
 if job.wedge >= sides: return fine_slopes(job, until)
 var much = job.much
 var sub = keep_sub * much
 if not fine_layouts.has(sub): fine_layouts[sub] = fine_layout(sub)
 var layout = fine_layouts[sub]
 var rows = layout.rows
 var points = layout.points
 var from: PackedInt32Array = layout.from
 var to: PackedInt32Array = layout.to
 var plain = tile_mesh[job.id]
 if job.at == 0:
  job.base = job.v.size()
  # Each wedge of the everyday mesh ends in its rim, sub + 1 vertices long.
  var span = plain.body / sides
  job.edge = span * (job.wedge + 1) - keep_sub - 1
  job.other = neighbor(t, (t.corners[job.wedge] + t.corners[job.wedge - 1]).normalized())
  job.keen = keen(job.id) and keen(job.other)
  job.near = {}
  job.seam = keep_sub * pieces(WONDER_CUT[fineness] * 0.5)
  # Thor's face crosses the border between its own tiles, and is far too steep for a line with half the points.
  if sub % job.seam or (t.get("natural_id", 0) == 50 and w.tiles[job.other].get("natural_id", 0) == 50): job.seam = sub
  if job.keen:
   var pair = Vector2i(mini(job.id, job.other), maxi(job.id, job.other))
   if not border.has(pair): border[pair] = {}
   job.near = border[pair]
 var base: int = job.base
 var b = t.corners[job.wedge]
 var c = t.corners[job.wedge - 1]
 var built: bool = w.carve.has(job.id)
 # How far the ground may leave the straight line between two points before what lies between them is looked at.
 var slack: float = (0.0014 if sub < 28 else 0.0026) * w.lay
 var local_uv: bool = t.kind == "Volcano" or t.get("natural_id", 0) > 0 or built
 var vent: float = 3.0 if t.kind == "Volcano" else 0.0
 var turned = pose(t.p).inverse()
 # What the rough cut of this tile already found out.
 var rough = fine_seed.get(job.id)
 if rough and rough.much * 2 != much: rough = null
 var rough_at = fine_layouts[keep_sub * rough.much].at if rough else {}
 while job.at < points.size():
  if help_stop and helping or job.at % 8 == 0 and Time.get_ticks_usec() > until: return false
  var n: int = job.at
  job.at += 1
  var ij: Vector2i = points[n]
  var i = ij.x
  var j = ij.y
  var twin = -1
  if job.wedge > 0 and i < rows and layout.right.has(n): twin = job.bases[job.wedge - 1] + layout.left[layout.right[n]]
  var one = from[n]
  var two = to[n]
  if twin < 0 and one >= 0 and n >= layout.coarse and not built:
   var p1 = base + one
   var p2 = base + two
   var h1: float = job.h[p1]
   var h2: float = job.h[p2]
   if maxf(job.e[p1], job.e[p2]) < slack and absf(h1 - h2) < 0.035 * w.lay and absf(job.c[p1].a - job.c[p2].a) < 0.03 and job.o[p1].distance_squared_to(job.o[p2]) < 0.01:
    var v1: Vector3 = (job.n[p1] + job.n[p2]).normalized()
    var h: float = (h1 + h2) * 0.5
    job.v.append(v1 * (R + h))
    job.n.append(v1)
    job.h.append(h)
    job.e.append(0.0)
    job.c.append(job.c[p1].lerp(job.c[p2], 0.5))
    job.o.append((job.o[p1] + job.o[p2]) * 0.5)
    job.u.append((job.u[p1] + job.u[p2]) * 0.5)
    job.u2.append((job.u2[p1] + job.u2[p2]) * 0.5)
    job.rep.append(base + n)
    continue
  var v: Vector3
  var pin = null
  if i == rows:
   var k = mini(j / much, keep_sub - 1)
   var f = j / float(much) - k
   pin = [plain.tv[job.edge + k].lerp(plain.tv[job.edge + k + 1], f), plain.tn[job.edge + k].lerp(plain.tn[job.edge + k + 1], f).normalized()]
   v = pin[0].normalized()
   if t.get("natural_id", 0) == 50 and (j == 0 or j == sub) and thor_corner(v): pin[0] = v * (R + w.landscape(v, job.id)[0])
  elif i == 0: v = t.p
  else: v = t.p.lerp(b if j == 0 else (c if j == mini(i, sub) else edge_point(b, c, float(j) / mini(i, sub))), float(i) / rows).normalized()
  var h: float
  var col: Color
  var facies: Vector4
  var warm: float
  if twin >= 0:
   h = job.h[twin]
   col = job.c[twin]
   facies = job.o[twin]
   warm = job.u2[twin].y
  elif rough and not pin and i % 2 == 0 and j % 2 == 0:
   var old: int = rough.bases[job.wedge] + rough_at[Vector2i(i / 2, j / 2)]
   h = rough.h[old]
   col = rough.c[old]
   facies = rough.o[old]
   warm = rough.u2[old].y
  else:
   var s
   if pin and job.keen and j > 0 and j < sub:
    # Both sides of this edge are cut in full, so it need not follow the few points of the everyday mesh. They may
    # be cut with different numbers of pieces, so both follow the same line, bent only where each of them has a point.
    var coarse: int = sub / job.seam
    var low = j - j % coarse
    var x: float = float(j - low) / coarse
    var here = border_point(job, b, c, float(low) / sub, t)
    s = here[0]
    pin = [here[1], here[2]]
    if x > 0.0:
     var next = border_point(job, b, c, float(low + coarse) / sub, t)
     pin = [here[1].lerp(next[1], x), here[2].lerp(next[2], x).normalized()]
     s = [lerpf(here[0][0], next[0][0], x), here[0][1].lerp(next[0][1], x), lerpf(here[0][2], next[0][2], x), lerpf(here[0][3], next[0][3], x), here[0][4].lerp(next[0][4], x)]
   else: s = w.landscape(v, job.id)
   h = s[0]
   col = s[1]
   col.a = s[2]
   facies = s[4]
   warm = s[3] + vent + 100.0
  if pin:
   job.rim[job.v.size()] = pin[1]
   job.v.append(pin[0])
  else: job.v.append(v * (R + h))
  job.n.append(v)
  job.h.append(h)
  # How far off the straight line this point was found to lie, for the sake of those next to it.
  job.e.append(absf(h - (job.h[base + one] + job.h[base + two]) * 0.5) if one >= 0 and n < layout.coarse else 0.0)
  job.c.append(col)
  job.o.append(facies)
  var coord = Vector2(job.id, job.other)
  if local_uv:
   var local = turned * (v - t.p)
   coord += Vector2(local.x, local.z) * (0.5 / w.spacing)
  job.u.append(coord)
  job.u2.append(Vector2(1.0 - float(i) / rows, warm))
  job.rep.append(twin if twin >= 0 else base + n)
 # The last wedge meets the first, and all of them meet in the middle.
 for r in rows:
  var at = base + layout.left[r]
  if r == 0: job.rep[at] = job.bases[0] + layout.left[0] if job.wedge > 0 else at
  elif job.wedge == sides - 1: for k in layout.right: if layout.right[k] == r: job.rep[at] = k
 job.bases.append(base)
 var flip: bool = ((job.v[base + layout.one] - job.v[base]).cross(job.v[base + layout.two] - job.v[base])).dot(t.p) > 0
 for q: int in layout.faces[int(flip)]: job.i.append(base + q)
 if job.keen: job.hems.append([base, flip])
 job.wedge += 1
 job.at = 0
 return false

## Average the slopes of the faces that meet at each point, a few hundred faces at a time.
func fine_slopes(job, until):
 var thor: bool = w.tiles[job.id].get("natural_id", 0) == 50
 var ups: PackedVector3Array = job.n
 if job.sum.is_empty():
  job.sum.resize(job.v.size())
  if thor: for q in ups.size(): job.v[q] = (ups[q] + Planet.Landmarks.overhang(w, job.id, ups[q])).normalized() * job.v[q].length()
 var tv: PackedVector3Array = job.v
 var ti: PackedInt32Array = job.i
 var rep: PackedInt32Array = job.rep
 var sum: PackedVector3Array = job.sum
 job.sum = null
 var k: int = job.face
 while k < ti.size():
  if k % 192 == 0 and (help_stop and helping or Time.get_ticks_usec() > until): break
  var i0: int = ti[k]
  var i1: int = ti[k + 1]
  var i2: int = ti[k + 2]
  k += 3
  var a: Vector3 = tv[i0]
  var n: Vector3 = (tv[i1] - a).cross(tv[i2] - a)
  # Rock that hangs over faces down, so there the side a face belongs to is told from where its corners stood before.
  if thor:
   if (ups[i1] - ups[i0]).cross(ups[i2] - ups[i0]).dot(ups[i0]) < 0.0: n = -n
  elif n.dot(a) < 0.0: n = -n
  i0 = rep[i0]
  i1 = rep[i1]
  i2 = rep[i2]
  sum[i0] += n
  sum[i1] += n
  sum[i2] += n
 job.sum = sum
 job.face = k
 return k >= ti.size()

## Whether all three tiles that meet at a corner are Thor's.
func thor_corner(v):
 var id = w.locate(v, 0)
 if w.tiles[id].get("natural_id", 0) != 50: return false
 for a in 6:
  var x = pose(v).x.rotated(v, a * TAU / 6.0)
  if w.tiles[w.locate((v + x * 0.05 * w.spacing).normalized(), id)].get("natural_id", 0) != 50: return false
 return true

## The way the ground faces at a point of a face that has been moved sideways.
func leaning(id, v):
 var out = []
 var side = v.cross(Vector3.UP).normalized() * 0.012 * w.spacing
 for q in [v, (v + side).normalized(), (v + side.cross(v)).normalized()]:
  out.append((q + Planet.Landmarks.overhang(w, id, q)).normalized() * (R + w.landscape(q, w.locate(q, id))[0]))
 var n = (out[1] - out[0]).cross(out[2] - out[0]).normalized()
 return n if side.cross(side.cross(v)).dot(v) > 0.0 else -n

func fine_finish(job):
 var sub = keep_sub * job.much
 var layout = fine_layouts[sub]
 var tn: PackedVector3Array = job.n
 var sum: PackedVector3Array = job.sum
 var rep: PackedInt32Array = job.rep
 var up: PackedVector3Array = tn.duplicate()
 var thor: bool = w.tiles[job.id].get("natural_id", 0) == 50
 for k in tn.size():
  var n: Vector3 = sum[rep[k]]
  tn[k] = n.normalized() if n != Vector3.ZERO else up[k]
 for k in job.rim:
  tn[k] = job.rim[k]
  if thor and Planet.Landmarks.overhang(w, job.id, up[k]) != Vector3.ZERO: tn[k] = leaning(job.id, up[k])
 fine_seed.erase(job.id)
 if w.tiles[job.id].get("natural_id", 0) > 0 and job.much * 2 == wonder_grade(job.id): fine_seed[job.id] = {"much": job.much, "bases": job.bases, "h": job.h, "c": job.c.duplicate(), "o": job.o.duplicate(), "u2": job.u2.duplicate()}
 # A hem hangs from the edge, so that no light shows between two sides cut with different numbers of pieces.
 for e in job.hems:
  var hem = job.v.size()
  for q in sub + 1:
   var from = e[0] + layout.rim[q]
   job.v.append(job.v[from] * (1.0 - 0.006))
   tn.append(tn[from])
   for key in ["c", "u", "u2", "o"]: job[key].append(job[key][from])
  for q in sub:
   var a0 = e[0] + layout.rim[q]
   var a1 = e[0] + layout.rim[q + 1]
   job.i.append_array([a0, hem + q, a1, a1, hem + q, hem + q + 1] if e[1] else [a0, a1, hem + q, a1, hem + q + 1, hem + q])
 var node = mesh_node(land, arrays_mesh(job.v, tn, job.c, job.u, job.u2, job.i, job.o.to_byte_array().to_float32_array()), terrain_mat)
 node.cast_shadow = int(quality >= 2)
 if fine_tiles.has(job.id): fine_tiles[job.id].queue_free()
 fine_tiles[job.id] = node
 fine_grade[job.id] = job.much
 if w.tiles[job.id].get("natural_id", 0) > 0: show_air()
 scape.stamp_mark(job.id)
 scape.pad_tex.update(scape.pad_img)

## Forget a tile's close-up mesh after its ground changes, so it is cut afresh.
func recut(i):
 fine_rest = []
 border.clear()
 fine_seed.erase(i)
 w.fresh()
 scape.loosen(i)
 if fine_job and fine_job.id == i: fine_job = null
 if shelf.has(i):
  shelf[i][0].queue_free()
  shelf.erase(i)
 if fine_tiles.has(i):
  fine_tiles[i].queue_free()
  fine_tiles.erase(i)
  # The everyday mesh folds away under a finer one. It has to be told at once that the finer one is gone, or the
  # tile is a hole down to the sea until it happens to be cut again.
  if scape.pad_img != null and scape.pad_img.get_height() * 64 >= w.tiles.size():
   scape.stamp_mark(i)
   if not marks_due:
    marks_due = true
    tell_marks.call_deferred()
 fine_grade.erase(i)
 show_air()

var marks_due = false
func tell_marks():
 marks_due = false
 if scape.pad_img != null and scape.pad_tex != null: scape.pad_tex.update(scape.pad_img)

## Average the slopes of the faces that meet at each point.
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
## Most plants, and most triangles of them, at the Low and Medium settings. Nearest land comes first.
const SCATTER_CAP = [3500, 11000]
const SCATTER_TRIANGLES = [420000, 1500000]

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
 var place: Transform3D = shell.global_transform
 var facing: Vector3 = shell.basis.inverse() * Vector3.BACK
 # The wall of cloud stands up to one unit high, and shows that much farther round the globe.
 for block in bank_blocks: block[0].visible = dir.dot(block[1]) >= cos(minf(PI, limit + block[2] + 0.45))
 for i: int in fine_tiles: fine_tiles[i].visible = dir.dot(w.tiles[i].p) >= cos(minf(PI, limit + w.spacing + 0.4))
 for patch in patches:
  var group = patch[0]
  # Settle the answer first and say it once: showing and hiding a region again costs as much as drawing it.
  var seen: bool = dir.dot(patch[1]) >= cos(minf(PI, limit + patch[2]))
  if seen:
   var box: AABB = place * patch[5]
   for plane: Plane in planes:
    if plane.distance_to(box.get_center()) > box.size.dot(plane.normal.abs()) * 0.5:
     seen = false
     break
  group.visible = seen
  if seen:
   var near = facing.angle_to(patch[1]) < 0.62 * reach_far + (0.5 if quality >= 2 else 0.0) and (range_now < 9.0 or quality >= 2 and reach_far >= 1.0)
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

## Marsh is cut finely all through, so that its ponds have round banks, but keeps the plain rim of its neighbours.
func marsh_layout(sub, much, rows):
 var points = [Vector2i(0, 0)]
 var faces = []
 var last = 0
 for r in range(1, rows + 1):
  var width = mini(r, much) if r < rows else sub
  for j in width + 1: points.append(Vector2i(r, j))
  # Walk both rows at once and always join on whichever side lags behind.
  var a = 0
  var b = 0
  while a < last or b < width:
   if b < width and (a == last or (b + 1) * last <= (a + 1) * width):
    faces.append([Vector2i(r - 1, a), Vector2i(r, b), Vector2i(r, b + 1)])
    b += 1
   else:
    faces.append([Vector2i(r - 1, a), Vector2i(r, b), Vector2i(r - 1, a + 1)])
    a += 1
  last = width
 return [rows, points, faces, much]

func vis_h(x): return Planet.lift(x) * w.lay
# Ground is cut only where it can be seen ------------------------------------------------------
# A planet's worth of detail takes the better part of a minute, and at the start nearly all of it lies
# under cloud. So each tile is cut on its own the first time it is seen, nearest first, a few
# milliseconds a frame. Tiles are then joined into regions, which is what the card draws. The cloud
# over a tile stays until its ground is ready.
var streaming = false
var tile_mesh = {}
var shown = {}
var regions = []
var region_of = PackedInt32Array()
var rim_cache = {}
var rim_acc = {}
var feeders = {}
var stream_lines = {}
var queue = []
var asked = [-1, -1, false]
var tile_job = null
var touched = {}
var flushing = false
var last_flush = 0
var layouts = []

func knows(i): return title or full_sight or sim.p.seen.has(i)
func laid(i): return shown.has(i) and knows(i)

func build_world():
 renewing = []
 forget_relay()
 renew_job = null
 w.fresh()
 mates_of.clear()
 patches.clear()
 built_tiles = w.tiles
 surface_heights.resize(w.tiles.size())
 deck_cache.clear()
 brinks.clear()
 tile_heads.clear()
 ledges.clear()
 for child in land.get_children():
  land.remove_child(child)
  child.queue_free()
 for d in [falls_done, tile_mesh, shown, rim_cache, rim_acc, feeders, stream_lines, touched, rough_tiles]: d.clear()
 queue = []
 asked = [-1, -1, false]
 tile_job = null
 flushing = false
 fine_reset()
 # The everyday mesh stays modest; refine() lays a much finer one under a low camera.
 var sub = [3, 4, 5, 6][quality]
 if w.tiles.size() > 3000: sub = [2, 3, 4, 4][quality]
 keep_sub = sub
 horizon = w.opts.get("type", "earth") in ["earth", "terra"]
 # A giant is a deck of cloud: none of the dust and craters of airless rock.
 terrain_mat.shader = GIANT if w.opts.get("type", "") == "gas" else GROUND
 if terrain_mat.shader == GIANT: cloud_over()
 terrain_mat.set_shader_parameter("alien", not horizon)
 # The banks of rivers and the sand of the shores belong to the world they are on.
 var ground = w.palette.get("Grassland", w.palette.get("Desert", Color("8a8a66")))
 for m in [terrain_mat, river_mat]: m.set_shader_parameter("bank_tone", w.palette.get("Bank", ground.darkened(0.42)) if w.palette else Color(0.36, 0.315, 0.22))
 terrain_mat.set_shader_parameter("strand_tone", w.palette.get("Strand", ground.lightened(0.18)) if w.palette else Color(0.86, 0.76, 0.57))
 for m in [terrain_mat, water_mat, river_mat] + grove_mats:
  m.set_shader_parameter("foreign", float(not w.palette.is_empty()))
  if w.palette:
   m.set_shader_parameter("sea_tone", w.palette.Sea)
   m.set_shader_parameter("shoal_tone", w.palette.Shoal)
   # What the water mirrors is the sky of this world.
   var over: Color = w.palette.get("Air", Color.WHITE)
   m.set_shader_parameter("air_tone", over / maxf(0.2, over.get_luminance()))
   m.set_shader_parameter("glow_tone", w.palette.get("Glow", Color("5fe0c8")))
   var brew = Aliens.WATERS[w.wild.water if w.wild else 0]
   m.set_shader_parameter("brew", Vector4(brew[1], brew[2], brew[3], brew[4]))
 terrain_mat.set_shader_parameter("weave", w.wild.ground if w.wild else w.palette.get("Weave", -1))
 if w.palette.has("Tones"): for j in 4: terrain_mat.set_shader_parameter("tone_%d" % j, w.palette.Tones[j])
 terrain_mat.set_shader_parameter("glow_tone", w.palette.get("Glow", Color("5fe0c8")))
 # The air and the clouds of the world take the colour of its own sky.
 var air: Color = w.palette.get("Air", Color.WHITE)
 var veil = Color.WHITE.lerp(air, 0.42) if w.palette else Color.WHITE
 # On a world without air the ground comes out of dust, not out of cloud.
 if not horizon: veil = Color(w.PALETTE.get(w.tiles[0].bio, "9a9a9e")).lerp(Color.WHITE, 0.12)
 sky_mat.set_shader_parameter("air_tone", Color.WHITE.lerp(air, 0.8) if w.palette else Color.WHITE)
 for m in [cover_mat, bank_mat] + clouds.mats: m.set_shader_parameter("vapor_tone", veil)
 var rim_mat = halo.material_override
 rim_mat.set_shader_parameter("air", air if w.palette else Color(0.3, 0.58, 0.92))
 rim_mat.set_shader_parameter("dusk_tone", Color.from_hsv(fposmod(air.h + 0.42, 1.0), 0.6, 1.0) if w.palette else Color(1.0, 0.55, 0.26))
 terrain_mat.set_shader_parameter("cell_width", w.spacing * R)
 terrain_mat.set_shader_parameter("land_scale", w.lay)
 # Open sea floor needs no more than its rim.
 var spokes = [sub, [Vector2i(0, 0)], []]
 for j in sub + 1:
  spokes[1].append(Vector2i(sub, j))
  if j: spokes[2].append([Vector2i(0, 0), Vector2i(sub, j - 1), Vector2i(sub, j)])
 layouts = [fan_layout(sub, sub), fan_layout(sub, sub + 6 + quality), fan_layout(sub, sub + 9 + quality), fan_layout(sub, sub + 3 + quality), spokes, marsh_layout(sub, 8 + 2 * quality, 10 + 2 * quality)]
 for i in w.tiles.size():
  var t = w.tiles[i]
  surface_heights[i] = t.height if t.water else maxf(0.005, w.landscape(t.p, i)[0])
  if t.river >= 0 and t.kind != "Volcano":
   if not feeders.has(t.river): feeders[t.river] = []
   feeders[t.river].append(i)
  if Pace.on and i % 32 == 0: await Pace.rest(0.33 + 0.12 * i / w.tiles.size(), "Somewhere a small band is keeping a fire alive")
 build_regions()
 if Pace.on: await Pace.rest(0.5)
 for i in first_sight():
  tile_job = tile_begin(i, false)
  while not tile_step(tile_job): pass
  if Pace.on: await Pace.rest(0.5 + 0.4 * tile_mesh.size() / 160.0, "Somewhere a small band is keeping a fire alive")
 tile_job = null
 for n in touched.keys():
  join_region(n)
  if Pace.on: await Pace.rest(0.9)
 touched.clear()
 for i in tile_mesh: shown[i] = true
 clouds.seed_sky()
 clouds.choose()
 build_scatter()
 var rows = int(ceil(w.tiles.size() / 64.0))
 state_img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 lens_img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 state_tex = ImageTexture.create_from_image(state_img)
 veil_img = Image.create(64, rows, false, Image.FORMAT_RGB8)
 veil_img.fill(Color(1, 0, 0))
 veil_tex = ImageTexture.create_from_image(veil_img)
 before_of = [-1, null]
 fades = {}
 cover_mat.set_shader_parameter("veil", veil_tex)
 lens_tex = ImageTexture.create_from_image(lens_img)
 build_site_textures(rows)
 for m in [terrain_mat, cover_mat, water_mat, river_mat]:
  m.set_shader_parameter("state", state_tex)
  m.set_shader_parameter("lens_tex", lens_tex)

## What must stand before the first picture: everything known, or in play only the country nearby.
func first_sight():
 var known = []
 for i in w.tiles.size(): if knows(i): known.append(i)
 if not streaming or known.size() <= 150: return known
 var axis = Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat))
 if not title:
  var mine = towns_or_troops()
  if mine >= 0: axis = w.tiles[mine].p
 known.sort_custom(func(a, b): return axis.dot(w.tiles[a].p) > axis.dot(w.tiles[b].p))
 return known.slice(0, 150)

func towns_or_troops():
 for c in sim.cities: if c.owner == sim.p.id: return c.at
 for u in sim.units: if u.owner == sim.p.id: return u.at
 return -1

## Bundles of neighbouring tiles that are drawn, or left out of the picture, together.
func build_regions():
 regions = []
 region_of.resize(w.tiles.size())
 var by = {}
 for i in w.tiles.size():
  var key = Vector3i(((w.tiles[i].p + Vector3.ONE) * 2.49).floor())
  if not by.has(key): by[key] = []
  by[key].append(i)
 # The deck of cloud is cut in rings round the middle of each cell, sharing every point between its wedges.
 var cuts = 3 if w.tiles.size() > 3000 else 4
 for m in [cover_mat, mist_mat]: m.set_shader_parameter("cuts", float(cuts))
 for bucket in by.values():
  var axis = Vector3.ZERO
  for i in bucket: axis += w.tiles[i].p
  axis = axis.normalized()
  var radius = 0.0
  var cv = PackedVector3Array()
  var cn = PackedVector3Array()
  var cc = PackedColorArray()
  var cu = PackedVector2Array()
  var cu2 = PackedVector2Array()
  var ci = PackedInt32Array()
  var bounds = AABB(axis * R, Vector3.ZERO)
  for id in bucket:
   region_of[id] = regions.size()
   radius = maxf(radius, axis.angle_to(w.tiles[id].p))
   var t = w.tiles[id]
   var sides = t.corners.size()
   for c in t.corners: bounds = bounds.expand(c * (R - 0.6)).expand(c * (R + 0.7))
   var first = cv.size()
   for r in range(0, cuts + 1):
    for k in sides if r else 1:
     var b = t.corners[k]
     var c = t.corners[k - 1]
     for j in maxi(r, 1):
      # From corner k toward corner k - 1.
      var v = t.p if r == 0 else edge_point(b, c, float(j) / cuts) if r == cuts and j else b if r == cuts else (t.p + (b - t.p) * (float(r - j) / cuts) + (c - t.p) * (float(j) / cuts)).normalized()
      cv.append(v * (R + deck(v, id)))
      cn.append(v)
      cc.append(Color(1.0 - float(r) / cuts, float(r - j) / cuts if r else 0.0, float(j) / cuts, 1.0))
      cu.append(Vector2(id, across(id, k)))
      cu2.append(Vector2(across(id, (k + 1) % sides), across(id, posmod(k - 1, sides))))
   var turned = (t.corners[0] - t.p).cross(t.corners[-1] - t.p).dot(t.p) > 0
   # Ring r starts after 1 + sides * (0 + 1 + ... + r - 1) points; along it the wedges follow each other backwards.
   var spot = func(r, k, j):
    if r == 0: return first
    if j == r:
     k = posmod(k - 1, sides)
     j = 0
    return first + 1 + sides * r * (r - 1) / 2 + k * r + j
   for r in range(1, cuts + 1):
    for k in sides:
     for j in r:
      var tri = [spot.call(r - 1, k, j), spot.call(r, k, j), spot.call(r, k, j + 1)]
      ci.append_array([tri[0], tri[2], tri[1]] if turned else tri)
      if j < r - 1:
       tri = [spot.call(r - 1, k, j), spot.call(r, k, j + 1), spot.call(r - 1, k, j + 1)]
       ci.append_array([tri[0], tri[2], tri[1]] if turned else tri)
  var group = Node3D.new()
  land.add_child(group)
  var high = R + 1.0
  var pairs = []
  patches.append([group, axis, radius + w.spacing + acos(9.96 / high), pairs, high, bounds.grow(0.65)])
  var cover = mesh_node(group, arrays_mesh(cv, cn, cc, cu, cu2, ci), cover_mat)
  cover.cast_shadow = 0
  cover.name = "Cover"
  lay_heads(group, bucket, axis)
  regions.append({"ids": bucket, "group": group, "pairs": pairs, "nodes": []})

func tile_begin(id, quick):
 var t = w.tiles[id]
 var vent = t.kind == "Volcano" and horizon
 var landmark = t.get("natural_id", 0) > 0 and horizon
 # Where an ice cap ends its front has to be cut finely, or it would run out in points.
 var front = w.capped(t) and t.adj.any(func(a): return not w.capped(w.tiles[a]) and w.tiles[a].kind != "Mountains")
 var shoreline = t.form == "Coast" or t.get("cliff", false) or t.kind == "Lake" or t.bio == "Sea ice"
 var open = t.water and t.kind not in ["Lake", "Shallow ocean"] and t.bio != "Sea ice" and not landmark and not t.get("islet", false)
 var seaward = false
 var lakeside = false
 var edge = []
 for a in t.adj:
  var q = w.tiles[a]
  if q.water and q.kind != "Lake": seaward = true
  if q.kind == "Lake": lakeside = true
  if t.water and t.kind != "Lake" and not q.water or q.kind == "Lake" or t.water and q.bio == "Sea ice": shoreline = true
  if not q.water or q.kind in ["Lake", "Shallow ocean"] or q.bio == "Sea ice": open = false
 for k in t.corners.size(): edge.append(neighbor(t, (t.corners[k] + t.corners[k - 1]).normalized()))
 var kind = 0
 if open: kind = 4
 elif vent or landmark: kind = 2
 elif front and horizon: kind = 5
 elif t.bio in Planet.WETLANDS and not t.water: kind = 5
 # The shore of a lake or a pool is cut as finely, or its bays would be corners.
 elif t.kind == "Lake" or lakeside and not seaward or t.get("oasis", false): kind = 5
 # In a hurry only the middle and the rim are cut, which is all that shows from high up.
 elif quick: kind = 4
 elif t.kind in ["Mountains", "Hills"] or shoreline: kind = 1
 elif t.river >= 0 or t.bio in Planet.WETLANDS or t.bio in Littoral.MARINE or t.get("islet", false): kind = 3
 return {"id": id, "at": 0, "quick": quick and kind != 5 and (not open or t.river >= 0), "layout": layouts[kind], "vent": vent, "landmark": landmark, "front": front, "edge": edge, "axes": pose(t.p),
  "coast": not t.water and seaward, "lakeside": not t.water and lakeside, "cache": {}, "segs": null, "known": {}, "ground_only": tile_mesh.has(id),
  "tv": PackedVector3Array(), "tn": PackedVector3Array(), "tc": PackedColorArray(), "cl": PackedFloat32Array(), "tu": PackedVector2Array(), "tu2": PackedVector2Array(), "ti": PackedInt32Array(), "lo": PackedInt32Array(), "rim": PackedInt32Array(),
  "wv": PackedVector3Array(), "wn": PackedVector3Array(), "wc": PackedColorArray(), "wu": PackedVector2Array(), "wu2": PackedVector2Array(), "wi": PackedInt32Array(), "wlo": PackedInt32Array(),
  "rv": PackedVector3Array(), "rn": PackedVector3Array(), "rc": PackedColorArray(), "ru": PackedVector2Array(), "ru2": PackedVector2Array(), "surf": []}

## One wedge of ground, or of river, or the finishing touches. True once the tile is done.
func tile_step(job):
 var sides = w.tiles[job.id].corners.size()
 var k = job.at
 job.at += 1
 if k < sides:
  tile_wedge(job, k)
  return false
 # Better ground under water already laid keeps that water.
 if job.ground_only:
  var old = tile_mesh[job.id]
  for key in ["rv", "rn", "rc", "ru", "ru2", "surf"]: job[key] = old[key]
  tile_done(job)
  return true
 if k < sides * 2:
  if job.segs == null: job.segs = river_segs(job.id)
  if job.segs.is_empty(): job.at = sides * 2
  else:
   var t = w.tiles[job.id]
   river_sheet(job, job.id, t.p, t.corners[k - sides], t.corners[(k - sides + 1) % sides], RIVER_FINE - int(job.quick) + scape.fineness(job.id), job.segs, job.known)
  return false
 tile_cut(job)
 tile_done(job)
 return true

## The same without the last step, which puts the finished tile in place. True once it is ready for that.
func tile_cut(job):
 var sides = w.tiles[job.id].corners.size()
 if job.at < sides * 2:
  tile_step(job)
  return false
 job.at = sides * 2 + 1
 job.surf = surf_spots(job.id)
 return true

func tile_wedge(job, k):
 var id = job.id
 var t = w.tiles[id]
 var corners = t.corners
 var sub = keep_sub
 var rows = job.layout[0]
 var tris = job.layout[2]
 var b = corners[k]
 var c = corners[k - 1]
 var other = job.edge[k]
 var tv = job.tv
 var tn = job.tn
 var tc = job.tc
 var cl = job.cl
 var tu = job.tu
 var tu2 = job.tu2
 var ti = job.ti
 var lo = job.lo
 var rim_at = job.rim
 var many = job.layout[3] if job.layout.size() > 3 else sub
 var index = {}
 var base = tv.size()
 var lowest = 9.0
 var mire = false
 var pts = []
 for ij in job.layout[1]:
  var i = ij.x
  var j = ij.y
  var v = t.p
  if i > 0:
   var width = mini(i, many) if i < rows else sub
   var rim = b if j == 0 else (c if j == width else edge_point(b, c, float(j) / width))
   v = rim if i == rows else t.p.lerp(rim, float(i) / rows).normalized()
  # Rim samples are shared with the neighbours, so that they meet exactly.
  var store = rim_cache if i == rows else job.cache
  var s = store.get(v)
  if s == null:
   s = w.landscape(v, id)
   store[v] = s
  var h = s[0]
  lowest = minf(lowest, h)
  index[ij] = tv.size() - base
  if i == rows: rim_at.append(tv.size())
  pts.append([v, h, s])
  if s.size() > 5 and s[5] != null and s[5].x > h and (t.bio in Planet.WETLANDS or w.about_delta([id]) >= 0): mire = true
  tv.append(v * (R + h))
  tn.append(v)
  var col = s[1]
  col.a = s[2]
  tc.append(col)
  var rock = s[4]
  cl.append(rock.x)
  cl.append(rock.y)
  cl.append(rock.z)
  cl.append(rock.w)
  var coord = Vector2(id, other)
  if job.vent or job.landmark:
   var local = job.axes.inverse() * (v - t.p)
   coord += Vector2(local.x, local.z) * (0.5 / w.spacing)
  tu.append(coord)
  tu2.append(Vector2(1.0 - float(i) / rows, s[3] + (3.0 if job.vent else 0.0)))
 var one = tris[0]
 var flip = (tv[base + index[one[1]]] - tv[base]).cross(tv[base + index[one[2]]] - tv[base]).dot(t.p) > 0
 for tri in tris:
  ti.append(base + index[tri[0]])
  ti.append(base + index[tri[2 if flip else 1]])
  ti.append(base + index[tri[1 if flip else 2]])
 var rim_base = tv.size() - sub - 1
 # From afar a tile is a plain fan, but the shape of a wonder is the whole point of it.
 if job.landmark or job.front: lo.append_array(ti.slice(ti.size() - tris.size() * 3))
 else: for j in sub:
  lo.append(base)
  lo.append(rim_base + j + int(flip))
  lo.append(rim_base + j + int(not flip))
 job.tv = tv
 job.tn = tn
 job.tc = tc
 job.cl = cl
 job.tu = tu
 job.tu2 = tu2
 job.ti = ti
 job.lo = lo
 job.rim = rim_at
 var level = vis_h(t.level) if t.kind == "Lake" else 0.0
 if t.get("oasis", false): level = vis_h(w.oasis_level(t))
 if job.lakeside:
  # Between a lake and the sea each side of the tile has the water it faces.
  var sides = [job.edge[k], job.edge[k - 1], job.edge[(k + 1) % corners.size()]].filter(func(o): return o >= 0 and w.tiles[o].water)
  if not job.coast or not sides.any(func(o): return w.tiles[o].kind != "Lake") or w.tiles[job.edge[k]].kind == "Lake":
   level = -1.0
   for o in sides: if w.tiles[o].kind == "Lake": level = maxf(level, vis_h(w.tiles[o].level))
   if job.coast and sides.is_empty(): level = 0.0
 if not horizon and t.kind != "Lake" and not job.lakeside: return
 if not (mire or lowest < level + 0.012 or (job.coast and level == 0.0)): return
 var wet = job.wv.size()
 for j in sub: job.wlo.append_array([wet, wet + rim_base - base + j + int(flip), wet + rim_base - base + j + int(not flip)])
 for q in pts:
  var y = level
  var sea = w.sea_mix(q[0], id)
  var deep = maxf(0.0, y - q[1])
  # Beside a lake or a pool the depth goes on below nothing up the bank, so that the shader can tell just where the shore runs.
  if level != 0.0: deep = maxf(-0.05, y - q[1])
  if level == 0.0: deep = Ground.shelf_depth(w, q[0], deep)
  # Marsh water stands at the height of its own ground and passes under the turf before the sea or a lake.
  var bog = q[2][5] if q[2].size() > 5 else null
  if bog != null:
   y = lerpf(maxf(level, minf(bog.x, q[1]) - 0.02), bog.x, bog.y)
   deep = lerpf(maxf(0.0, deep), 4.0 * maxf(0.0, y - q[1]), bog.y)
   sea[0] = sea[0].lerp(Color(0.0, 0.0, 0.0, 1.0) if w.tiles[id].get("natural_id", 0) != 51 else Color(0.6, 0.0, 0.0, 0.5), smoothstep(0.0, 0.3, bog.y))
  elif mire: y = minf(y, q[1] - 0.01) if level != 0.0 else y
  # The pool of an oasis lies in its middle. Out to the edges of the tile, where the desert may dip lower than the pool, the sheet goes underground.
  if t.get("oasis", false) and q[0].distance_to(t.p) > 0.25 * w.spacing and q[1] < y + 0.002: y = q[1] - 0.015
  job.wv.append(q[0] * (R + y))
  job.wn.append(q[0])
  job.wc.append(sea[0])
  job.wu.append(Vector2(id, sea[1]))
  job.wu2.append(Vector2(deep, q[2][3]))
 for tri in tris: job.wi.append_array([wet + index[tri[0]], wet + index[tri[2 if flip else 1]], wet + index[tri[1 if flip else 2]]])

## Shade the tile, share the slope of its rim with the neighbours, and hand it to its region.
func tile_done(job):
 var id = job.id
 if tile_mesh.has(id):
  for p in tile_mesh[id].lean: rim_acc[p] -= tile_mesh[id].lean[p]
 var tv = job.tv
 var ti = job.ti
 var tn = job.tn
 var acc = {}
 for k in range(0, ti.size(), 3):
  var a = tv[ti[k]]
  var b = tv[ti[k + 1]]
  var c = tv[ti[k + 2]]
  var n = (b - a).cross(c - a)
  if n.dot(a) < 0.0: n = -n
  acc[a] = acc.get(a, Vector3.ZERO) + n
  acc[b] = acc.get(b, Vector3.ZERO) + n
  acc[c] = acc.get(c, Vector3.ZERO) + n
 for i in tv.size(): tn[i] = acc[tv[i]].normalized()
 job.tn = tn
 var lean = {}
 for i in job.rim: lean[tv[i]] = acc[tv[i]]
 for p in lean: rim_acc[p] = rim_acc.get(p, Vector3.ZERO) + lean[p]
 job.lean = lean
 job.body = tv.size()
 job.arch = {}
 if horizon and w.arch_site(id):
  # Packed arrays inside a dictionary are copies until they are put back.
  var set = [job.tv, job.tn, job.tc, job.tu, job.tu2, job.cl, job.ti]
  add_arch(id, set[0], set[1], set[2], set[3], set[4], set[5], set[6], job.arch)
  job.tv = set[0]
  job.tn = set[1]
  job.tc = set[2]
  job.tu = set[3]
  job.tu2 = set[4]
  job.cl = set[5]
  job.ti = set[6]
 job.cache = {}
 job.known = {}
 job.segs = null
 tile_mesh[id] = job
 if job.quick: rough_tiles[id] = true
 else: rough_tiles.erase(id)
 touched[region_of[id]] = true
 for a in w.tiles[id].adj: if tile_mesh.has(a): touched[region_of[a]] = true

func shifted(list, by):
 var out = list.duplicate()
 for i in out.size(): out[i] += by
 return out

## Join a region's finished tiles into the few meshes that are drawn.
func join_region(n):
 var region = regions[n]
 var tv = PackedVector3Array()
 var tn = PackedVector3Array()
 var tc = PackedColorArray()
 var cl = PackedFloat32Array()
 var tu = PackedVector2Array()
 var tu2 = PackedVector2Array()
 var ti = PackedInt32Array()
 var lo = PackedInt32Array()
 var wv = PackedVector3Array()
 var wn = PackedVector3Array()
 var wc = PackedColorArray()
 var wu = PackedVector2Array()
 var wu2 = PackedVector2Array()
 var wi = PackedInt32Array()
 var wlo = PackedInt32Array()
 var rv = PackedVector3Array()
 var rn = PackedVector3Array()
 var rc = PackedColorArray()
 var ru = PackedVector2Array()
 var ru2 = PackedVector2Array()
 var surf = []
 for id in region.ids:
  if not tile_mesh.has(id): continue
  var m = tile_mesh[id]
  var normals = m.tn
  for i in m.rim: normals[i] = rim_acc[m.tv[i]].normalized()
  m.tn = normals
  ti.append_array(shifted(m.ti, tv.size()))
  lo.append_array(shifted(m.lo, tv.size()))
  tv.append_array(m.tv)
  tn.append_array(normals)
  tc.append_array(m.tc)
  cl.append_array(m.cl)
  tu.append_array(m.tu)
  tu2.append_array(m.tu2)
  if m.wv.size():
   wi.append_array(shifted(m.wi, wv.size()))
   wlo.append_array(shifted(m.wlo, wv.size()))
   wv.append_array(m.wv)
   wn.append_array(m.wn)
   wc.append_array(m.wc)
   wu.append_array(m.wu)
   wu2.append_array(m.wu2)
  rv.append_array(m.rv)
  rn.append_array(m.rn)
  rc.append_array(m.rc)
  ru.append_array(m.ru)
  ru2.append_array(m.ru2)
  surf.append_array(m.surf)
 for node in region.nodes: node.queue_free()
 region.nodes = []
 region.pairs.clear()
 if tv.is_empty(): return
 var group = region.group
 var full = mesh_node(group, arrays_mesh(tv, tn, tc, tu, tu2, ti, cl), terrain_mat)
 # Let ridges cast across valleys at the highest detail settings.
 full.cast_shadow = int(shade > 0)
 var low = mesh_node(group, rim_mesh(tv, tn, tc, tu, tu2, lo, cl), terrain_mat)
 low.visible = false
 region.nodes = [full, low]
 region.pairs.append([full, low])
 if wv.size():
  var sea = mesh_node(group, arrays_mesh(wv, wn, wc, wu, wu2, wi), water_mat)
  var far_sea = mesh_node(group, rim_mesh(wv, wn, wc, wu, wu2, wlo), water_mat)
  sea.cast_shadow = 0
  far_sea.cast_shadow = 0
  far_sea.visible = false
  region.nodes.append_array([sea, far_sea])
  region.pairs.append([sea, far_sea])
 if rv.size():
  var arr = []
  arr.resize(Mesh.ARRAY_MAX)
  arr[Mesh.ARRAY_VERTEX] = rv
  arr[Mesh.ARRAY_NORMAL] = rn
  arr[Mesh.ARRAY_COLOR] = rc
  arr[Mesh.ARRAY_TEX_UV] = ru
  arr[Mesh.ARRAY_TEX_UV2] = ru2
  var mesh = ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
  var river = mesh_node(group, mesh, river_mat)
  river.cast_shadow = 0
  region.nodes.append(river)
 if surf.size(): region.nodes.append(breakers(group, surf))

## Cut newly seen ground a little every frame, and lift the cloud from it when it is ready.
func stream_land():
 w.fresh()
 var known = [sim.p.id, sim.p.seen.size(), full_sight]
 if known != asked:
  asked = known
  var axis = shell.basis.inverse() * Vector3.BACK
  queue = []
  for i in w.tiles.size(): if not tile_mesh.has(i) and knows(i) and (tile_job == null or tile_job.id != i): queue.append(i)
  # Nearest last, so that they come off the end.
  queue.sort_custom(func(a, b): return axis.dot(w.tiles[a].p) < axis.dot(w.tiles[b].p))
 var many = queue.size() > 60
 if tile_job == null and queue.is_empty() and touched.is_empty() and not flushing:
  var better = plain_tile()
  if better < 0: return
  tile_job = tile_begin(better, false)
 var until = Time.get_ticks_usec() + (20000 if queue.size() > 700 else 14000 if many else 11000)
 if not flushing:
  while Time.get_ticks_usec() < until:
   if tile_job == null:
    if queue.is_empty(): break
    tile_job = tile_begin(queue.pop_back(), many)
   if tile_step(tile_job): tile_job = null
  if touched.size() and not placing and shift >= 0.3 and (tile_job == null and queue.is_empty() or Time.get_ticks_msec() - last_flush > (1400 if queue.size() > 700 else 500)): flushing = true
  return
 # One region a frame; the clouds move once all of them are in place.
 # Ground cut afresh in between, as by a meteorite, may have joined the last of them already.
 if touched.size():
  var n = touched.keys()[0]
  touched.erase(n)
  join_region(n)
 if touched.is_empty():
  flushing = false
  last_flush = Time.get_ticks_msec()
  var fresh = shown.size() < tile_mesh.size()
  for i in tile_mesh: shown[i] = true
  if fresh:
   paint(true)
   adorn()
   if not title: scape.refresh()
   if not title: grove_region = Vector3.ZERO

## Lay every tile this people knows of at once, roughly, and lift all cloud from it. The ground near the camera
## is cut properly in the frames that follow.
func reveal_now(budget = 2600):
 var stop = Time.get_ticks_msec() + budget
 w.fresh()
 if tile_job: while not tile_step(tile_job): pass
 tile_job = null
 var axis = shell.basis.inverse() * Vector3.BACK
 var wait = []
 for i in w.tiles.size(): if not tile_mesh.has(i) and knows(i): wait.append(i)
 wait.sort_custom(func(a, b): return axis.dot(w.tiles[a].p) > axis.dot(w.tiles[b].p))
 # The side that faces the camera comes first. On a large planet the far side follows over the next moments.
 for i in wait:
  if streaming and Time.get_ticks_msec() > stop: break
  var job = tile_begin(i, true)
  while not tile_step(job): pass
 for n in touched.keys(): join_region(n)
 touched.clear()
 queue = []
 asked = [-1, -1, false]
 flushing = false
 for i in tile_mesh: shown[i] = true
 before_of = [-1, null]
 fades = {}
 paint()
 adorn()
 if not title: scape.refresh()
 grove_region = Vector3.ZERO

## After a great reveal some ground was laid roughly; once there is time, do it properly near the camera.
func plain_tile():
 if rough_tiles.is_empty(): return -1
 var axis = shell.basis.inverse() * Vector3.BACK
 var best = -1
 var most = 0.86
 for i in rough_tiles:
  var d = axis.dot(w.tiles[i].p)
  if d > most:
   most = d
   best = i
 return best
var rough_tiles = {}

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




## Every stretch of running water as a line of stations: place, half width, surface height, strength
## (fades where it joins a sea or lake), direction, climate, depth class, white water, discharge.
func river_lines(id, incoming):
 var t = w.tiles[id]
 var q = w.tiles[t.river]
 var outlet = t.get("outlet", "")
 var floor_h = vis_h(q.level) if q.kind == "Lake" else (vis_h(q.base) - 0.004 if outlet == "Wetland" else 0.0)
 var ends = outlet != "" or q.water
 # What it runs into: 1 for the dark water of a marsh, a half for the clear water of a lake, -1 for the silt of an estuary, 0 for the sea. Then the level of
 # that water, and whether it is a marsh, which has a level of its own from place to place.
 var into = [(0.25 if q.get("natural_id", -1) == 51 else 1.0) if outlet == "Wetland" else 0.5 if q.kind == "Lake" else (-1.0 if q.bio == "Estuary" else 0.0), floor_h, outlet == "Wetland"]
 # Long before the waters meet, the river begins to take on the colour of the other: the last number of a station.
 var meets = ends
 var out = []
 var churn = 0.0
 var grade = 0.0
 var sheer = 0.0
 # A fall has more stations about its edge, so that the water goes over it and not down a slope.
 var marks = range(37).map(func(k): return k / 36.0)
 if t.get("falls", false) and t.get("natural_id", -1) not in Planet.FALLS:
  marks.append_array([0.46, 0.468, 0.476, 0.484, 0.492])
  marks.sort()
 var brink = INF
 for f in marks:
  var at = w.river_at(id, f)
  var width = w.spacing * Planet.Geology.channel_width(t, q, f)
  if w.rises(id) and not incoming.has(id): width *= 0.15 + 0.85 * smoothstep(0.0, 0.4, f)
  elif not incoming.has(id): width *= 0.45 + 0.55 * smoothstep(0.0, 0.5, f)
  if outlet == "Estuary": width += w.spacing * Planet.Geology.fan(f) * 0.5
  elif ends and outlet not in ["Wetland", "Delta"] and not t.has("amazon"): width *= 1.0 + 0.9 * smoothstep(0.45, 1.0, f)
  var h = maxf(vis_h(w.river_height(t, q, f)) + w.draught(t, q, f) * w.lay, floor_h + 0.004)
  if ends: h = lerpf(h, floor_h + 0.004, smoothstep(0.3, 0.7, f))
  h = scape.Waters.sunk(w, id, at[0], h)
  # A wonder, a hollow or a cutting can lie lower than the river was planned to run. Water never stands over its banks, nor
  # climbs again on its way down.
  # A great fall is shaped to its own lip and gorge.
  if t.get("falls", false): brink = INF
  elif out.size() % 3 == 0 or f == 1.0: brink = brim(id, at, width)
  h = minf(h, maxf(brink, floor_h + 0.004) if outlet != "Wetland" else brink)
  if out and not t.get("navigable", false) and not t.get("falls", false): h = minf(h, out[-1][2])
  # Nor does it sink into its own bed.
  if outlet not in ["Estuary", "Delta", "Wetland"] and not t.get("falls", false): h = maxf(h, w.landscape(at[0], id)[0] + 0.0035)
  if out:
   var seg = maxf(0.001, out[-1][0].distance_to(at[0]) * R)
   grade = lerpf(grade, clampf((out[-1][2] - h) / seg * 2.0, 0.0, 1.0), 0.75)
   churn = maxf(grade, churn - seg * 5.0)
   if t.get("rapids", false): churn = maxf(churn, 0.35 + 0.4 * grade)
   sheer = smoothstep(0.7, 1.6, (out[-1][2] - h) / seg) if t.get("falls", false) else 0.0
  var strength = 1.0 - smoothstep(0.5, 0.98, f) if ends else 1.0
  if q.kind == "Lake": strength = 1.0 - smoothstep(0.55, 0.98, f)
  # At its spring it seeps out of the ground.
  if w.rises(id) and not incoming.has(id): strength *= smoothstep(0.05, 0.24, f)
  # A stream that ends in a marsh is lost among the reeds.
  if outlet == "Wetland": strength = 1.0 - smoothstep(0.5, 0.9, f)
  # The Okavango runs whole and full into the head of its fan.
  if outlet == "Wetland" and q.get("natural_id", -1) == 51: strength = 1.0 - smoothstep(0.6, 0.98, f)
  var deep = 1.0 if t.get("navigable", false) else 0.22
  if ends: deep = lerpf(deep, 0.45, smoothstep(0.35, 0.9, f))
  # Fast water quietens as it nears the level of what it joins.
  if meets: churn *= 1.0 - 0.6 * smoothstep(0.2, 0.6, f)
  out.append([at[0], width, h, strength, at[0].cross(at[1]).normalized(), lerpf(t.heat, q.heat, f), deep, churn, clampf(log(maxf(1.0, t.flow)) / 3.0, 0.0, 1.0), sheer] + (into + [smoothstep(0.02, 0.62, f)] if meets else []))
 var lines = [out]
 if outlet == "Delta":
  for direction in Planet.Geology.arms(t).map(func(x): return -x) + Planet.Geology.arms(t):
   var arm = []
   for k in 15:
    var f = (0.12 + 0.055 * k) if t.has("amazon") else 0.29 + 0.046 * k
    var at = w.river_at(id, f)
    var v = (at[0] + at[1] * w.spacing * direction * Planet.Geology.spread(t, f)).normalized()
    var r = w.spacing * (0.03 if t.has("amazon") else 0.03 + 0.2 * t.width) * (1.0 - 0.3 * k / 14.0)
    var h = lerpf(vis_h(w.river_height(t, q, f)) + w.draught(t, q, f) * w.lay, floor_h + 0.004, smoothstep(0.12 if t.has("amazon") else 0.29, 0.65, f))
    arm.append([v, r, h, 1.0 - smoothstep(6.0, 13.0, k), at[0].cross(at[1]).normalized(), t.heat, 0.25, 0.0, 0.3, 0.0] + (into + [smoothstep(0.02, 0.62, f)] if meets else []))
   lines.append(arm)
 return lines

## Tiles whose river passes the edge of a cliff, where the water must fall with the ground and not reach out over it.
var ledges = {}
## Whether a tile holds a fall or the gorge right below one.
func below_fall(i): return w.tiles[i].get("falls", false) or w.tiles[i].adj.any(func(j): return w.tiles[j].get("falls", false) and w.tiles[j].river == i)
## How high water can stand at a station of a river before it runs over: the lower of its two banks, though never under the bed.
func brim(id, at, width):
 var bed = w.landscape(at[0], id)[0]
 var least = INF
 for dir in [-1.0, 1.0]:
  var top = -INF
  for q in [1.15, 1.55, 2.0]:
   var v = (at[0] + at[1] * dir * width * q).normalized()
   var o = w.locate(v, id)
   if w.tiles[o].water:
    top = INF
    break
   top = maxf(top, w.landscape(v, o)[0])
  least = minf(least, top)
 if least < bed - 0.015: for i in [id] + Array(w.tiles[id].adj): ledges[i] = true
 return maxf(least - 0.001, bed + 0.0035)

## Rivers are sheets of water laid over the cut ground. Every corner of a fine mesh asks how far it lies
## from the nearest streams and takes its level, flow and depth from them, so bends never fold,
## tributaries melt together, and mouths open into the sea without a seam.
const RIVER_FINE = 4
func river_segs(c, led = true):
 var near = {}
 for a in [c] + Array(w.tiles[c].adj):
  if w.tiles[a].river >= 0 and w.tiles[a].kind != "Volcano": near[a] = true
  for b in feeders.get(a, []): near[b] = true
 var out = []
 for id in near:
  if not stream_lines.has(id):
   stream_lines[id] = []
   for line in river_lines(id, feeders): stream_lines[id].append_array(river_reaches(line))
  out.append_array(stream_lines[id])
 # Water that people have led aside: ponds, ditches, mill weirs and the reach before a quay.
 if led: for a in [c] + Array(w.tiles[c].adj): for line in scape.waters(a): out.append_array(river_reaches(line))
 return out

## How high the water stands over a spot, tile by tile: the sea, the level of a lake, or the river that runs there.
## -INF on dry land.
func water_top(v, id):
 var t = w.tiles[id]
 if t.water: return maxf(0.0, vis_h(t.level)) if t.kind == "Lake" else 0.0
 var best = 1.15
 var out = -INF
 for s in river_segs(id):
  if v.distance_to(s[5]) > s[6]: continue
  var u = clampf((v - s[0]).dot(s[1]) * s[4], 0.0, 1.0)
  var d = v.distance_to(s[0] + s[1] * u) / lerpf(s[2][1], s[3][1], u)
  if d >= best: continue
  best = d
  # A river is drawn a little nearer to the eye than it lies: see river.gdshader.
  out = lerpf(s[2][2], s[3][2], u) + 0.012
 return out

func river_reaches(line):
 var segs = []
 for k in line.size() - 1:
  var run = line[k + 1][0] - line[k][0]
  # Start, run, both stations, 1 / length squared, midpoint, reach.
  segs.append([line[k][0], run, line[k], line[k + 1], 1.0 / maxf(1e-9, run.length_squared()), line[k][0] + run * 0.5, run.length() * 0.5 + maxf(line[k][1], line[k + 1][1]) * 1.5])
 return segs

## Split a piece of ground until its mesh is fine, keeping only what lies close to water.
func river_sheet(st, c, a, b, d, level, segs, known):
 var mid = (a + b + d) / 3.0
 var edge = maxf(a.distance_to(b), maxf(b.distance_to(d), d.distance_to(a)))
 var radius = maxf(mid.distance_to(a), maxf(mid.distance_to(b), mid.distance_to(d)))
 # The last ring of corners must still see every stream that its neighbours can.
 var margin = radius + edge / (1 << level) * 1.1
 var close = []
 for s in segs: if mid.distance_to(s[5]) < s[6] + margin: close.append(s)
 if close.is_empty(): return
 if level == 0:
  river_face(st, c, river_corner(a, close, c, edge, known), river_corner(b, close, c, edge, known), river_corner(d, close, c, edge, known))
  return
 var ab = (a + b) * 0.5
 var bd = (b + d) * 0.5
 var da = (d + a) * 0.5
 for q in [[a, ab, da], [ab, b, bd], [da, bd, d], [ab, bd, da]]: river_sheet(st, c, q[0], q[1], q[2], level - 1, close, known)

func river_corner(flat, segs, c, edge, known):
 var key = Vector3i(flat * 40000.0)
 if known.has(key): return known[key]
 var v = flat.normalized()
 var best = INF
 var total = 0.0
 var acc = [0.0, 0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0, 0.0]
 # Weight of streams that end here, what they end in, its level, and how much of it is marsh.
 var meet = [0.0, 0.0, 0.0, 0.0]
 var tone = 0.0
 for s in segs:
  var u = clampf((v - s[0]).dot(s[1]) * s[4], 0.0, 1.0)
  var a = s[2]
  var b = s[3]
  var half = lerpf(a[1], b[1], u)
  var away = v.distance_to(s[0] + s[1] * u)
  if away > half * 1.5 + edge * 1.05: continue
  var d = away / half
  best = minf(best, d)
  var g = 1.0 / (0.02 + d * d)
  g *= g
  total += g
  acc[0] += g * lerpf(a[2], b[2], u)
  acc[1] += g * lerpf(a[3], b[3], u)
  acc[2] += g * a[4].lerp(b[4], u)
  acc[3] += g * lerpf(a[5], b[5], u)
  acc[4] += g * lerpf(a[6], b[6], u)
  acc[5] += g * lerpf(a[7], b[7], u)
  acc[6] += g * lerpf(a[8], b[8], u)
  acc[7] += g * lerpf(a[9], b[9], u)
  if a.size() > 10:
   meet[0] += g
   meet[1] += g * a[10]
   meet[2] += g * a[11]
   meet[3] += g * float(a[12])
   tone += g * lerpf(a[13], b[13], u)
 if total == 0.0:
  known[key] = null
  return null
 var h = acc[0] / total
 var still = meet[1] / total
 tone /= total
 var strength = acc[1] / total
 if meet[0] > 0.0 and tone > 0.3:
  # The river gives way only where the other water really lies: it takes its height and hands over to it bit by bit. On ground
  # that is still dry it runs on whole.
  var land = w.landscape(v, c)
  var share = meet[0] / total
  var top = meet[2] / meet[0]
  var bog = land[5] if land.size() > 5 else null
  if meet[3] > 0.5 * meet[0]: top = bog.x if bog != null and bog.y > 0.3 else -INF
  var there = smoothstep(-0.001, 0.012, top - land[0]) if top > -INF else 0.0
  if there > 0.0: h = lerpf(h, top + 0.003, there * smoothstep(0.0, 0.5, 1.0 - strength) * share)
  # At the coast it always thins out toward the sea, and so do its banks. In front of a lake or a marsh it waits for their water.
  var whole = lerpf(strength, smoothstep(0.0, 0.3, strength), clampf(still * 2.0, 0.0, 1.0) * (1.0 - smoothstep(0.85, 1.0, best)))
  # Where that water also stands beside the stream, no bank parts the two.
  acc[1] = total * lerpf(whole, strength * (1.0 - smoothstep(0.45, 1.0, best) * clampf(still * 2.0, 0.0, 1.0)), there)
 if best > 0.25 and best <= 0.92 and ledges.has(c) and not w.carve.has(c) and not below_fall(c):
  # Beside a drop the water follows the rock down.
  var floor_ = w.landscape(v, c)[0]
  if h > 0.012: h = lerpf(h, maxf(floor_ + 0.012, 0.004), smoothstep(0.03, 0.1, (h - floor_) / w.lay) * smoothstep(0.25, 0.65, best))
 # Water lies level in its cut bed; only the damp bank climbs with the ground.
 if best > 0.92:
  var ground = w.landscape(v, c)[0] + 0.004
  # It climbs a bank and not a cliff: against a wall it stays level and ends in the rock.
  var climb = (ground - h) / w.lay
  if ledges.has(c) and not w.carve.has(c) and not below_fall(c) and h > 0.012: h = lerpf(h, maxf(ground + 0.008, 0.004), smoothstep(0.03, 0.1, (h - ground) / w.lay))
  h = maxf(h, minf(ground, h + 0.02 * w.lay)) if best < 1.05 else lerpf(h, minf(ground, h + 0.02 * w.lay), smoothstep(1.05, 1.5, best))
  acc[1] *= 1.0 - smoothstep(0.02, 0.045, climb)
 var out = [v * (R + h), best * best, acc[2].normalized(), Color(acc[3] / total, acc[1] / total, acc[4] / total, acc[5] / total), acc[6] / total, acc[7] / total, still, tone]
 known[key] = out
 return out

func river_face(st, c, a, b, d):
 if a == null or b == null or d == null: return
 if minf(a[1], minf(b[1], d[1])) > 2.2: return
 for p in [a, d, b]:
  st.rv.append(p[0])
  st.rn.append(p[2])
  st.rc.append(p[3])
  # The part behind the point of the cell number tells what kind of water the river runs into.
  st.ru.append(Vector2(c + 0.4 * clampf(p[6], -1.0, 1.0), p[1]))
  st.ru2.append(Vector2(p[4], 0.45 * p[7] - p[5]))

## Sea thrown up where swell meets rock: tall sheets of spray along the foot of every cliff.
var surf_mat = ShaderMaterial.new()
func surf_spots(i):
 var spots = []
 var t = w.tiles[i]
 if not horizon or t.water: return spots
 for j in t.adj:
  if not w.tiles[j].water or not w.edge_cliff(i, j): continue
  var o = w.tiles[j]
  var side = (o.p - t.p).cross(t.p).normalized() * w.spacing
  # Spray goes up here and there, not along the whole foot of the cliff.
  for k in 3:
   if fposmod(sin(i * 7.13 + j * 3.7 + k * 41.3) * 9137.7, 1.0) > (0.5 if quality > 0 else 0.3): continue
   var u = (k - 1) * 0.19 + 0.05 * sin(i * 3.1 + j + k)
   var land_side = (t.p + side * u).normalized()
   var sea_side = (o.p + side * u).normalized()
   # Walk the waterline in from both sides.
   for n in 5:
    var m = (land_side + sea_side).normalized()
    if w.landscape(m, w.locate(m, i))[0] > 0.0: land_side = m
    else: sea_side = m
   # The whole Atlantic comes in under the Cliffs of Moher.
   var grand = 1.0 if t.get("natural_id", -1) == 45 or o.get("natural_id", -1) == 45 else 0.0
   spots.append([sea_side, (o.p - t.p).normalized(), fposmod(sin(i * 12.9898 + j * 4.1 + k * 78.2) * 43758.5453, 1.0), grand])
 return spots

func breakers(group, spots):
 surf_mat.shader = preload("res://art/breaker.gdshader")
 surf_mat.set_shader_parameter("ripples", preload("res://art/vapor.png"))
 surf_mat.render_priority = 1
 var quad = QuadMesh.new()
 quad.subdivide_width = 6
 quad.center_offset = Vector3(0, 0.5, 0)
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_custom_data = true
 mm.mesh = quad
 mm.instance_count = spots.size() * 2
 for n in spots.size():
  var s = spots[n]
  var out = s[1].slide(s[0]).normalized()
  var wide = cell_scale() * lerpf(0.13, 0.23, s[2]) * (1.0 + 0.8 * s[3])
  for k in 2:
   var b = Basis(s[0].cross(out), s[0], out)
   b = Basis(s[0], (s[2] - 0.5) * 0.9 + (0.0 if k == 0 else 0.35)) * b
   mm.set_instance_transform(n * 2 + k, Transform3D(b.scaled_local(Vector3(wide, wide * (0.62 if k == 0 else 0.36), 1.0)), s[0] * (R - 0.004) + out * (0.008 + 0.022 * k)))
   mm.set_instance_custom_data(n * 2 + k, Color(s[2], float(k), s[3], 0.0))
 var node = MultiMeshInstance3D.new()
 node.multimesh = mm
 node.material_override = surf_mat
 node.cast_shadow = 0
 group.add_child(node)
 return node

const Littoral = preload("res://src/littoral.gd")
const Habitat = preload("res://src/habitat.gd")
var groves = Node3D.new()
var grove_region = Vector3.ZERO
var grove_band = -1
var grove_zoom = 0.0
var blocked = {}
var scape = preload("res://src/townscape.gd").new()
var troops = preload("res://src/troops.gd").new()
var ribbons = preload("res://src/ribbon.gd").new()
var sorties = preload("res://src/sortie.gd").new()
var clash = preload("res://src/clash.gd").new()
var calamity = preload("res://src/calamity.gd").new()
func night_now(): return night

## The sea has taken some tiles, or given them back.
func redraw_shores(ids):
 scape.dry_up()
 for i in ids:
  for r in feeders.keys(): feeders[r].erase(i)
  var t = w.tiles[i]
  if t.river >= 0:
   if not feeders.has(t.river): feeders[t.river] = []
   feeders[t.river].append(i)
 reground(ids)
 build_scatter()
 grove_band = -1

## When a great part of the world changes at once, its ground is cut anew a little in every frame, outward from the
## middle of the view, so the game never stands still for it and the land is seen to change.
var renewing = []
var renew_job = null
## Heights along the edges between tiles are kept, so that both sides meet. Where the ground on both sides is cut afresh
## the old ones have to go, or they stand as a ridge the shape of the tile.
func forget_rims(all):
 for i in all:
  var t = w.tiles[i]
  for k in t.corners.size():
   var b = t.corners[k]
   var c = t.corners[k - 1]
   if not all.has(neighbor(t, (b + c).normalized())): continue
   for j in range(1, keep_sub): rim_cache.erase(edge_point(b, c, float(j) / keep_sub))
   # A corner belongs to three tiles.
   if t.adj.all(func(a): return all.has(a) or b.distance_to(w.tiles[a].p) > w.spacing * 0.8): rim_cache.erase(b)

func renew(ids):
 scape.dry_up()
 w.fresh()
 # Ground that waited to be cut goes with the rest.
 ids = ids + relaid.keys()
 for call_ in relay: ids += call_[1]
 forget_relay()
 var all = {}
 for i in renewing: all[i] = true
 for i in ids:
  for r in feeders.keys(): feeders[r].erase(i)
  var t = w.tiles[i]
  if t.river >= 0:
   if not feeders.has(t.river): feeders[t.river] = []
   feeders[t.river].append(i)
  all[i] = true
  for a in t.adj: all[a] = true
 forget_rims(all)
 for i in all: if surface_heights.size() > i: surface_heights[i] = w.tiles[i].height if w.tiles[i].water else maxf(0.005, w.landscape(w.tiles[i].p, i)[0])
 var axis = Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat))
 renewing = all.keys()
 renewing.sort_custom(func(a, b): return axis.dot(w.tiles[a].p) < axis.dot(w.tiles[b].p))
 renew_job = null
 build_scatter()
 # What grew on the old ground is worked out again, or trees would stand in the new water.
 grove_band = -1

func renew_step():
 if renewing.is_empty() and renew_job == null: return
 var stop = Time.get_ticks_msec() + 14
 while Time.get_ticks_msec() < stop:
  if renew_job == null:
   if renewing.is_empty(): break
   var i = renewing.pop_back()
   recut(i)
   if not tile_mesh.has(i): continue
   renew_job = tile_begin(i, false)
   renew_job.ground_only = false
  while Time.get_ticks_msec() < stop:
   if tile_step(renew_job):
    renew_job = null
    break
 if renew_job == null and (touched.size() > 3 or renewing.is_empty()):
  for n in touched.keys(): join_region(n)
  touched.clear()
 if renewing.is_empty() and renew_job == null: cull_woods(true)

## Cut the ground of some tiles afresh after it has changed for good, as where a meteorite fell.
func reground(ids):
 w.fresh()
 var all = {}
 for i in ids:
  all[i] = true
  for a in w.tiles[i].adj: all[a] = true
 forget_rims(all)
 for i in all:
  relaid.erase(i)
  if relay_job and relay_job.id == i: relay_job = null
  recut(i)
  if surface_heights.size() > i: surface_heights[i] = w.tiles[i].height if w.tiles[i].water else maxf(0.005, w.landscape(w.tiles[i].p, i)[0])
  if not tile_mesh.has(i): continue
  var job = tile_begin(i, false)
  # Water may have been led somewhere new, so its surface is laid afresh as well.
  job.ground_only = false
  while not tile_step(job): pass
 for n in touched.keys(): join_region(n)
 touched.clear()

## The same, a few milliseconds a frame. The old ground stays in sight until every tile of the new one is ready, and then all of
## it is put in place at once, so that no edge is seen between old and new. `relay` holds what was asked for, call by call, `relaid`
## the finished ones that wait for the rest. A tile asked for twice is cut twice, or the shared points would come out otherwise.
var relay = []
var relaid = {}
var relay_job = null
var placing = false
## Tiles whose height was asked for while a town was being built. Emptied as `furnish` begins, which measures them once more when
## it is done: the height of the ground itself comes last, as it does when nothing is cut into bites.
var leveled = {}
func bare_height(i): if surface_heights.size() > i: surface_heights[i] = w.tiles[i].height if w.tiles[i].water else maxf(0.005, w.landscape(w.tiles[i].p, i)[0])
func reground_soon(ids):
 if not streaming or Pace.on: return reground(ids)
 w.fresh()
 var all = {}
 for i in ids:
  all[i] = true
  for a in w.tiles[i].adj: all[a] = true
 for i in all:
  bare_height(i)
  leveled[i] = true
 relay.append([all, all.keys(), 0])
 placing = false

func relaying(): return not relay.is_empty() or not relaid.is_empty()
func forget_relay():
 relay.clear()
 relaid.clear()
 relay_job = null
 placing = false

func relay_step(until):
 if scape.surveying: return
 while not relay.is_empty():
  if relay_job == null:
   # In the order they were asked for: whoever comes first decides the points both sides of an edge share.
   var call_ = relay[0]
   if call_[2] == 0: forget_rims(call_[0])
   if call_[2] >= call_[1].size():
    relay.pop_front()
    continue
   var i = call_[1][call_[2]]
   call_[2] += 1
   if not tile_mesh.has(i):
    recut(i)
    continue
   relay_job = tile_begin(i, false)
   # Water may have been led somewhere new, so its surface is laid afresh as well.
   relay_job.ground_only = false
  while not tile_cut(relay_job): if Time.get_ticks_usec() > until: return
  relaid[relay_job.id] = relay_job
  relay_job = null
  if Time.get_ticks_usec() > until: return
 placing = true
 for i in relaid.keys():
  recut(i)
  if tile_mesh.has(i): tile_done(relaid[i])
  relaid.erase(i)
  if Time.get_ticks_usec() > until: return
 placing = false

var grove_mats = []
var flame_mat = ShaderMaterial.new()
var smoke_mat = ShaderMaterial.new()
var spray_mat = ShaderMaterial.new()
var steam_mat = ShaderMaterial.new()
var fires = []

func build_scatter():
 scatter.clear()
 bed = {}
 wood_cache.clear()
 wood_job = null
 site_cache.clear()
 spots.clear()
 for id in w.tiles.size():
  var t = w.tiles[id]
  var v = t.p.lerp(t.corners[0], 0.42).normalized()
  var sh = w.landscape(v, id)[0]
  if t.water: sh = min(sh, t.height) - 0.01
  spots[id] = Transform3D(pose(v), v * (R + max(sh, -0.12)))



## How far away, in world units, each plants setting goes on drawing full trees, then lighter ones.
## Past that stand the lightest, which still have the shape and colour of their kind.
const FULL_TREES = [1.8, 3.6, 5.6, 8.0]
const LIGHT_TREES = [4.5, 8.5, 12.5, 17.0]
## Only every so many plants is kept, at each of the three levels.
const THIN = [[2, 3, 5], [1, 1, 3], [1, 1, 2], [1, 1, 1]]
func tree_level(dist, zoom):
 # The camera looks down from `zoom` above the middle of the view; dist is the squared chord from there.
 var away = sqrt(zoom * zoom + R * (R + zoom) * dist)
 return 0 if away < FULL_TREES[lush] else (1 if away < LIGHT_TREES[lush] else 2)
# Stream a cap around the visible surface. What grows on a tile is worked out once, kept as a
# block of numbers ready for the graphics card, and only copied after that. A pan is spread over
# several frames while the old woods stay up, so the camera never waits for it.
const WOOD_BUDGET = 2500
var wood_cache = {}
var wood_job = null
var wood_nodes = {}
var idle_at = 0
func stream_woods():
 var axis = shell.basis.inverse() * Vector3.BACK
 var up = height()
 var band = 0 if up < 6.6 else (1 if up < 12.0 else 2)
 if grove_band == 0 and up < 7.0: band = 0
 if grove_band == 1 and up > 6.2 and up < 12.6: band = 1
 if grove_band == 2 and up > 11.4: band = 2
 var fresh = grove_band == -1
 if fresh: wood_job = null
 if wood_job:
  help_wanted = true
  woods_step(Time.get_ticks_usec() + WOOD_BUDGET)
  return
 if grove_band == band and absf(range_now / maxf(0.1, grove_zoom) - 1.0) < 0.22 and axis.distance_squared_to(grove_region) < (0.004 if band == 0 else 0.018):
  # With nothing else to do, work out what grows on land not looked at yet, a tile every few frames.
  if not title and sim and Engine.get_process_frames() % 3 == 0:
   for n in 60:
    if not scatter.has(idle_at) and laid(idle_at):
     sown(idle_at, Time.get_ticks_usec() + 1500)
     break
    idle_at = (idle_at + 1) % w.tiles.size()
  return
 if band != 2 and sim and not title and sim.p.seen.size() < w.tiles.size() and bank_short(): build_bank()
 grove_region = axis
 grove_band = band
 grove_zoom = range_now
 if fresh:
  for set in [scape.bare, scape.towns, w.carve]:
   for i in set: wood_cache.erase(i)
 var candidates = []
 var reach = 1.0 - [1.0, 1.35, 1.7][band] * 0.5 * reach_far * reach_far
 know_middles()
 for i: int in middles.size():
  var c: float = axis.dot(middles[i])
  if c >= reach and laid(i): candidates.append(Vector2(-c, i))
 candidates.sort()
 wood_job = {"blocks": [], "band": band, "axis": axis, "range": range_now, "list": candidates, "at": 0, "groups": {}, "count": 0, "remaining": SCATTER_TRIANGLES[mini(lush, 1)] * maxf(1.0, density)}
 # The search is enough for one frame; the plants follow from the next one on.
 if wood_nodes.is_empty(): woods_step(0)

## What grows on a tile, worked out a few plants at a time when there is a clock to keep to. True once all of it is known.
var bed = {}
func sown(i, until):
 if scatter.has(i): return true
 # Bare new land under another sky, where nothing has been sown yet.
 if w.opts.get("sterile", false):
  scatter[i] = []
  return true
 if bed.get("tile", -1) != i:
  bed = Habitat.sow(self, i)
  bed.tile = i
 if not Habitat.grow(bed, until): return false
 scatter[i] = bed.list + Habitat.Small.strew(self, i, bed.list.filter(func(e): return e[0] not in Habitat.GROUND))
 bed = {}
 return true

func woods_step(until):
 var job = wood_job
 var began: int = job.at
 while job.at < job.list.size():
  if until > 0 and Time.get_ticks_usec() > until: return
  var i = int(job.list[job.at].y)
  if not sown(i, until): return
  job.at += 1
  if lush < 2 and job.count >= SCATTER_CAP[lush] * maxf(1.0, density): break
  var p = w.tiles[i].p
  var dist = 2.0 + 2.0 * job.list[job.at - 1].x
  if w.tiles[i].bio in Littoral.MARINE and (job.band == 2 or dist > 0.5): continue
  var got = woods_of(i, dist, job.band, job.range)
  if lush < 2:
   if got[1] > job.remaining: continue
   job.remaining -= got[1]
   job.count += got[2]
  job.blocks.append([p * (R + 0.06), got[0]])
 # Handing them to the card is a frame's work of its own.
 if until > 0 and job.at - began > 6: return
 wood_job = null
 wood_set = job.blocks
 wood_near = job.band == 0
 cull_woods(true)

## Only plants in the picture, or close to its edge, are handed to the card: up close that is one in four or fewer.
## The blocks above stay at hand, so when the view moves the right ones are put together again in an instant.
var wood_set = []
var wood_near = false
var wood_drawn = PackedByteArray()
var wood_view = []
var wood_wide = false
func cull_woods(force = false):
 if wood_set.is_empty() and not force: return
 var place: Transform3D = shell.global_transform
 var view = [place, cam.global_transform, cam.fov]
 if not force and view == wood_view and (gliding or not wood_wide): return
 wood_view = view
 var local: Transform3D = place.affine_inverse()
 var eye: Vector3 = local * cam.global_position
 var planes = []
 for plane: Plane in cam.get_frustum(): planes.append(local * plane)
 # A tile with its tallest trees, and beyond that a strip for what comes into view next.
 var size: float = w.spacing * R * 0.62 + 0.14
 # The strip is wide while the view moves and nearly nothing once it rests.
 var strip: float = 0.3 + 0.05 * range_now if gliding else 0.02
 # Trees outside the picture may still throw their shadow into it.
 var throw_: float = maxf(strip, 0.7) if shade > 0 and wood_near else 0.0
 var casting = PackedByteArray()
 casting.resize(wood_set.size())
 var horizon_: float = -sqrt(maxf(0.0, eye.length_squared() - 99.0)) - size - 1.6
 var want = PackedByteArray()
 want.resize(wood_set.size())
 var missing: bool = force or wood_drawn.size() != wood_set.size()
 var many: int = 0
 var kept: int = 0
 for n: int in wood_set.size():
  var p: Vector3 = wood_set[n][0]
  var out: float = -INF
  for plane: Plane in planes: out = maxf(out, plane.distance_to(p))
  # Behind the curve of the globe nothing shows.
  if eye.distance_to(p) > -horizon_: out = INF
  casting[n] = int(out < size + throw_)
  if out < size + strip:
   want[n] = 1
   many += 1
  if missing: continue
  kept += wood_drawn[n]
  if out < size and wood_drawn[n] == 0: missing = true
 if not missing and (gliding or not wood_wide and kept < many * 1.5 + 12): return
 wood_drawn = want
 wood_wide = gliding
 var groups = gather(want)
 var shadows = gather(casting) if throw_ > 0.0 else {}
 for key in wood_nodes: if not groups.has(key): wood_nodes[key].visible = false
 for key in groups:
  var k = key.left(-1)
  var inst = wood_nodes.get(key)
  if not inst:
   inst = MultiMeshInstance3D.new()
   inst.multimesh = MultiMesh.new()
   inst.multimesh.transform_format = MultiMesh.TRANSFORM_3D
   inst.multimesh.use_custom_data = true
   inst.multimesh.use_colors = true
   inst.multimesh.mesh = meshes[k]
   inst.material_override = grove_mats[leaf_kind(k) + ([0, 5, 7][int(key[-1])])]
   groves.add_child(inst)
   wood_nodes[key] = inst
  pour(inst.multimesh, groups[key])
  inst.cast_shadow = 0
  inst.visible = true
 for key in shade_nodes: if not shadows.has(key): shade_nodes[key].visible = false
 for key in shadows:
  var k = key.left(-1)
  if k in Habitat.GROUND or k.ends_with("~2"): continue
  var inst = shade_nodes.get(key)
  if not inst:
   inst = MultiMeshInstance3D.new()
   inst.multimesh = MultiMesh.new()
   inst.multimesh.transform_format = MultiMesh.TRANSFORM_3D
   inst.multimesh.use_custom_data = true
   inst.multimesh.use_colors = true
   inst.multimesh.mesh = lighter(k, 14, true)
   inst.material_override = grove_mats[leaf_kind(k) + ([0, 5, 7][int(key[-1])])]
   inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
   groves.add_child(inst)
   shade_nodes[key] = inst
  pour(inst.multimesh, shadows[key])
  inst.visible = true

## The plants of the chosen tiles, sorted by kind.
func gather(want: PackedByteArray):
 var groups = {}
 for n: int in wood_set.size():
  if want[n] == 0: continue
  var got: Dictionary = wood_set[n][1]
  for key: String in got:
   if groups.has(key): groups[key].append_array(got[key])
   else: groups[key] = got[key].duplicate()
 return groups

func leaf_kind(k):
 var kind = k.get_slice("~", 0)
 return 2 if kind in Habitat.BARE or kind in Habitat.Trifles.STILL or Habitat.Small.has(kind) or kind in ["Staghorn", "PlateCoral"] else (1 if kind in Habitat.BROAD else 0)

## Shadows are thrown by a plainer copy of each plant: nobody can tell from its shadow, and the shadow map is drawn
## afresh in every frame.
var shade_nodes = {}
var lighter_cache = {}
## The same mesh with corners closer together than a small fraction of its size made one. What is left keeps its
## colours and its outline; `bare_` keeps the outline only, for shadows.
func lighter(k, cells, bare_ = false):
 var name_ = k + str(cells) + str(bare_)
 if lighter_cache.has(name_): return lighter_cache[name_]
 var from = meshes[k]
 var out = from
 if bare_ or weight_of(k) > 120:
  var box: AABB = from.get_aabb()
  var step: float = maxf(box.size.x, maxf(box.size.y, box.size.z)) / cells
  out = ArrayMesh.new()
  for surface in from.get_surface_count():
   var data = from.surface_get_arrays(surface)
   var v: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
   var idx = data[Mesh.ARRAY_INDEX]
   if idx == null or idx.is_empty(): idx = PackedInt32Array(range(v.size()))
   var sums = {}
   var home = []
   for p: Vector3 in v:
    var at = Vector3i(((p - box.position) / step).round())
    home.append(at)
    sums[at] = sums.get(at, Vector4.ZERO) + Vector4(p.x, p.y, p.z, 1.0)
   for n: int in v.size():
    var q: Vector4 = sums[home[n]]
    v[n] = Vector3(q.x, q.y, q.z) / q.w
   var keep = PackedInt32Array()
   var met = {}
   for n: int in range(0, idx.size(), 3):
    var a = home[idx[n]]
    var b = home[idx[n + 1]]
    var c = home[idx[n + 2]]
    if a == b or b == c or a == c: continue
    var face = [a, b, c]
    face.sort()
    if met.has(face): continue
    met[face] = true
    keep.append_array([idx[n], idx[n + 1], idx[n + 2]])
   if bare_ and not keep.is_empty():
    var spots_ = PackedVector3Array()
    var number = {}
    for at in sums:
     number[at] = spots_.size()
     var q: Vector4 = sums[at]
     spots_.append(Vector3(q.x, q.y, q.z) / q.w)
    for n: int in keep.size(): keep[n] = number[home[keep[n]]]
    v = spots_
    data.fill(null)
   if keep.is_empty(): keep = idx
   data[Mesh.ARRAY_VERTEX] = v
   data[Mesh.ARRAY_INDEX] = keep
   out.add_surface_from_arrays(from.surface_get_primitive_type(surface), data)
   if from.surface_get_material(surface): out.surface_set_material(surface, from.surface_get_material(surface))
 lighter_cache[name_] = out
 return out

## Fill a multimesh from ready-made numbers, growing it only when it must.
func pour(mm, data):
 var n = data.size() / 20
 if mm.instance_count < n or mm.instance_count > n * 3 + 64: mm.instance_count = n + n / 4
 data.resize(mm.instance_count * 20)
 mm.buffer = data
 mm.visible_instance_count = n

## One instance as the graphics card wants it: placing, tint, then what the shader needs to know.
func pack(out, x, tint, r, dim, cell, line):
 var b = x.basis
 var o = x.origin
 out.append_array(PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, 1.0, 1.0, 1.0, tint, r, dim, cell, line]))

## Trees, shrubs and grasses stand a little smaller than they are modelled, so that towns and armies read clearly among them.
const VERDURE = 0.85
func woods_of(i, dist, band, zoom):
 var t = w.tiles[i]
 var worked = scape.bare.has(i) or scape.towns.has(i)
 var level = 2 if band == 2 else tree_level(dist, zoom)
 var step = THIN[lush][level]
 # Flowers and grasses go further out than the small scenes, which are many times heavier.
 var ground = lush > 0 and band < 2 and level < 2 and dist <= [0.0, 0.16, 0.3, 0.5][lush] * (1.6 if t.bio in Planet.WETLANDS else 1.0)
 var scenes = lush > 0 and band < 2 and dist <= [0.0, 0.13, 0.18, 0.28][lush]
 var dim = remembered(i)
 var sig = level + 4 * int(scenes) + 16 * step + 128 * int(ground) + 256 * int(dim) + 512 * int(blocked.has(i)) + 1024 * int(worked) + 2048 * int(band == 2)
 if not wood_cache.has(i): wood_cache[i] = {}
 if wood_cache[i].has(sig): return wood_cache[i][sig]
 if not scatter.has(i): scatter[i] = Habitat.plant(self, i) if not w.opts.get("sterile", false) and not w.marvels.has(i) else []
 var groups = {}
 var cost = 0
 var count = 0
 var list = scatter[i]
 for j in range(0, list.size(), step):
  var e = list[j]
  var k = e[0]
  var small = Habitat.Small.has(k)
  # What lives about a natural wonder stays, for nothing is ever built there.
  var kept = small and t.get("natural_id", -1) > 0
  if blocked.has(i) and e[2] < 0.43 and not kept: continue
  if worked and not kept and scape.cleared(i, e[1].origin, j): continue
  var trifle = small or k in Habitat.Trifles.KINDS
  if trifle and not scenes: continue
  # Under another star, trees of its own stand where ours would.
  if w.wild and k in WOODS:
   var n = Aliens.tree_of(w.wild, k)
   k = "Xeno%d" % n
   if w.wild.stage == 1: k += "y"
   if not meshes.has(k): meshes[k] = Aliens.grove(n, w.wild.stage == 1)
  if k in Habitat.GROUND and not ground: continue
  # From afar only the larger rocks still show.
  if level == 2 and (k in Littoral.MESHES or k == "Cactus" or k in Habitat.BARE and e[1].basis.x.length() < 0.1 * cell_scale()): continue
  var region = 0
  if level > 0 and not small and not meshes.has(k + "~" + str(level)) and weight_of(k) > 300:
   # Small and heavy things have no lighter version of their own.
   meshes[k + "~" + str(level)] = lighter(k, 30 if level == 1 else 16)
  if level > 0 and meshes.has(k + "~" + str(level)): k += "~" + str(level)
  if absf(t.p.y) > 0.29 and k not in Habitat.BARE and k not in Littoral.MESHES and k not in Habitat.Trifles.STILL and not small: region = 1 if t.p.y > 0 else 2
  if lush < 2: cost += weight_of(k)
  count += 1
  var x = scape.drape(i, j, e[1])
  if e[0] not in Habitat.BARE and e[0] not in Littoral.MESHES and not trifle: x.basis = x.basis.scaled_local(Vector3.ONE * VERDURE)
  var site = e[3] if e.size() > 3 and e[3] != null else site_data(i)
  var key = k + str(region)
  if not groups.has(key): groups[key] = PackedFloat32Array()
  pack(groups[key], x, 1.0, float(2 * site[0] + 4 * (hash(x.origin) % 16) + 64 * int(i / 2048)), float(dim), float(i % 2048), site[1])
 var out = [groups, cost, count]
 wood_cache[i][sig] = out
 return out

const Aliens = preload("res://src/aliens.gd")
const WOODS = ["Willow", "Alder", "Mangrove", "Fir", "Sprig", "Cedar", "Birchwood", "Aspen", "Rowan", "Canopy", "Palm", "Thorn", "Cactus", "Teak", "Sal", "Cherry"]
var weights = {}
func weight_of(k):
 if not weights.has(k):
  weights[k] = 0
  for surface in meshes[k].get_surface_count():
   weights[k] += maxi(meshes[k].surface_get_array_index_len(surface), meshes[k].surface_get_array_len(surface)) / 3
 return weights[k]

func remembered(cell):
 return not title and cell in sim.p.seen and cell not in sim.p.vision

const TROPICAL = ["Jungle", "Savannah", "Mangroves", "Swamp", "Desert", "Coral reef", "Seagrass", "Estuary"]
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
 var alt = Planet.unlift(h / w.lay)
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
  # Shallows beside a shore lend that shore's color to whatever is built on an island there.
  if t.kind == "Shallow ocean":
   for j in t.adj: if not w.tiles[j].water: c = w.color(w.tiles[j])
  var fac = Planet.Geology.profile(t)
  var dry = smoothstep(0.26, 0.96, fac.x)
  var cover = (1.0 - smoothstep(0.2, 0.5, t.heat)) * (1.0 - dry * 0.78)
  site_img.set_pixel(i % 64, i / 64, Color(c.r, c.g, c.b, cover))
  var dens = 0.0 if t.water and t.bio != "Mangroves" else float(Habitat.TYPES.get(t.bio, [0])[0]) / 55.0
  var marsh = 1.0 if t.bio in ["Swamp", "Bog", "Marsh", "Wetland", "Mangroves"] else 0.0
  if t.kind == "Mountains": dens *= 0.67

  # Alpha: 1 for ordinary woods, 0 for wetland.
  var material = Ground.material(t, Ground.relief(w, i))
  var packed = (material * 32 + roundi(clampf(dens, 0.0, 1.0) * 31.0)) / 255.0
  wood_img.set_pixel(i % 64, i / 64, Color(packed, t.p.y * 0.5 + 0.5, smoothstep(0.7, 0.96, fac.y), {55: 0.8, 57: 0.94}.get(t.get("natural_id", 0), 1.0 - marsh)))
 site_tex = ImageTexture.create_from_image(site_img)
 flags_img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 flags_tex = ImageTexture.create_from_image(flags_img)
 refresh_flags()
 wood_tex = ImageTexture.create_from_image(wood_img)
 life_img = Image.create(64, rows, false, Image.FORMAT_R8)
 life_tex = ImageTexture.create_from_image(life_img)
 show_life()
 for m in grove_mats + scape.materials() + [prop_mat, dim_mesh, terrain_mat]:
  m.set_shader_parameter("site_tex", site_tex)
  m.set_shader_parameter("wood_tex", wood_tex)
  m.set_shader_parameter("life_tex", life_tex)
  m.set_shader_parameter("flags_tex", flags_tex)

var flags_img
var flags_tex
## How well nature is on each tile. Ground, woods, creatures and water take their look from it.
var life_img
var life_tex
func show_life():
 if life_img == null: return
 for i in w.tiles.size(): life_img.set_pixel(i % 64, i / 64, Color(w.tiles[i].get("life", 1.0), 0, 0))
 life_tex.update(life_img)
 water_mat.set_shader_parameter("life_tex", life_tex)


func field_code(t, turn):
 if not sim or t.owner < 0 or t.owner >= sim.players.size() or t.improvement not in ["Farm", "Plantation"] or not sim.Life.field(t): return 0
 if not sim.has("Agriculture", sim.players[t.owner]): return 0
 return 32 + 8 * t.p.abs().max_axis_index() + 4

func write_flags(i, turn):
 var t = w.tiles[i]
 var fire = 0.0
 if t.has("burnt"):
  fire = sqrt(clampf(1.0 - float(turn - int(t.burnt)) / (sim.Perils.SCAR + 1.0), 0.0, 1.0)) if sim else 0.0
 var ash = 0.0
 if t.has("ashfall"):
  ash = clampf(1.0 - float(turn - int(t.ashfall)) / (sim.Perils.ASH + 1.0), 0.0, 1.0) if sim else 0.0
 # Scorched ground under ash stays black. Only fallout may have both at once.
 if fire > 0.0 and ash > 0.0:
  fire = minf(fire, 0.55)
  ash = minf(ash, 0.6)
 # Radioactive ground is written as burnt and ash-covered at once. The shader reads the pair as fallout.
 if t.get("fallout", 0) > turn:
  fire = 1.0
  ash = 1.0
 var flood = 128 if t.get("flooded", -9) == turn else 0
 # Parched ground is written below six tenths of the first channel, where the level ground along a river is all of it.
 var parched = 0.5 * sim.Perils.dryness(t, turn) if sim and t.has("parched") else 0.0
 flags_img.set_pixel(i % 64, i / 64, Color(parched if parched > 0.0 else (1.0 if t.river >= 0 and t.kind == "Plains" and t.form == "Valley" else 0.0), (flood + field_code(t, turn)) / 255.0, fire, ash))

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

## Brief, when only clouds have lifted: owners, flags and storms have not changed since the turn began.
func paint(brief = false, later = false):
 w.fresh()
 bank_rim = null
 if not state_img: return
 if aurora_mat.shader: light_aurora()
 var soft = not title and motion and before_of[0] == sim.p.id and is_same(before_of[1], w.tiles)
 if not soft: fades = {}
 if not title:
  prepare_lens()
  recede()
 show_life()
 # Look towns and powers up once, not once for every tile on the planet.
 var homes = {}
 var wires = []
 var bright = {}
 if not title:
  for c in sim.cities:
   if not homes.has(c.at): homes[c.at] = c
  for q in sim.players: wires.append(sim.has("Electricity", q))
  for c in sim.cities:
   var on = c.owner >= 0 and c.owner < wires.size() and wires[c.owner]
   if c.pop < (3 if on else 6): continue
   var r = 2.6 if on else 1.6
   var got = w.rings(c.at, ceili(r) + 1)
   for i in got: if w.tiles[i].owner == c.owner and w.near(c.at, i) < r: bright[i] = maxi(bright.get(i, 0), c.pop)
 var tinted = (lens != 0 or not survey.is_empty()) and (not title or abroad)
 for i in w.tiles.size():
  var t = w.tiles[i]
  var seen = laid(i)
  var vis = title or sim.p.vision.has(i)
  var light = 0.0
  if not title:
   var c = homes.get(i)
   var wired = t.owner >= 0 and t.owner < wires.size() and wires[t.owner]
   if c: light = clamp(0.35 + c.pop * 0.09, 0.0, 1.0) if sim.stage(c) > 0 else 0.0
   elif t.owner >= 0:
    if bright.has(i): light = clamp(0.18 + bright[i] * 0.025, 0.0, 0.6) * (1.3 if wired else 1.0)
    elif wired and t.improvement != "": light = 0.12
  if horizon and t.kind == "Volcano": light = 0.5 * w.vent_state(i, 1 if title else sim.turn)
  var clear_ = float(vis)
  if soft and seen:
   var now = state_img.get_pixel(i % 64, i / 64).g
   if absf(now - clear_) > 0.01:
    fades[i] = clear_
    clear_ = now
   else: fades.erase(i)
  state_img.set_pixel(i % 64, i / 64, Color(1.0 if seen else 0.0, clear_, (t.owner + 1) / 255.0, light))
  if tinted: lens_img.set_pixel(i % 64, i / 64, lens_color(i))
 if not tinted: lens_img.fill(Color(0, 0, 0, 0))
 if not brief and not later: outline()
 state_tex.update(state_img)
 build_bank()
 lens_tex.update(lens_img)
 if not brief and not later:
  refresh_flags()
  calamity.stand_by()
 var owners = []
 for k in 64:
  var oc = sim.tone(k) if sim else Color.WHITE
  oc.a = (1.0 if sim.has("Electricity", sim.players[k]) else 0.0) if sim and k < sim.players.size() else 0.0
  owners.append(oc)
 terrain_mat.set_shader_parameter("owners", owners)
 terrain_mat.set_shader_parameter("grid", 0.0 if title and not abroad or staging else grid)
 # Another world opened from space is seen whole from the first frame, even while its ground is still being cut,
 # so no fog of clouds lies over it while it loads.
 var all_seen = 1.0 if showcase or (title or full_sight) and shown.size() == w.tiles.size() else 0.0
 for m in [terrain_mat, cover_mat, water_mat, river_mat]: m.set_shader_parameter("reveal", all_seen)
 cover_mat.set_shader_parameter("weather", w.opts.get("clouds", 0.5 if title else 0.22))

func rebuild():
 if not is_same(built_tiles, w.tiles):
  if Pace.on: await build_world()
  else: build_world()
  scape.reset()
 elif not streaming: catch_up()
 paint()
 adorn()
 if not title: refresh_units()
 cached = sim.p.seen.duplicate()
 cached_vision = sim.p.vision.duplicate()

## The same at the end of a turn, with a picture between its parts. The screen is covered against clicks meanwhile.
func rebuild_spread():
 if Pace.on or not is_same(built_tiles, w.tiles):
  await rebuild()
  return
 if not streaming: catch_up()
 paint(false, true)
 await get_tree().process_frame
 outline()
 await get_tree().process_frame
 refresh_flags()
 calamity.stand_by()
 await get_tree().process_frame
 adorn()
 await get_tree().process_frame
 if not title: refresh_units()
 cached = sim.p.seen.duplicate()
 cached_vision = sim.p.vision.duplicate()

## Lift the clouds at once and leave woods and props for the next full rebuild.
func refresh_fog():
 if not is_same(built_tiles, w.tiles):
  rebuild()
  return
 paint()
 refresh_units()
 cached = sim.p.seen.duplicate()
 cached_vision = sim.p.vision.duplicate()

## Without streaming, everything known is cut at once.
func catch_up():
 for i in w.tiles.size():
  if tile_mesh.has(i) or not knows(i): continue
  var job = tile_begin(i, false)
  while not tile_step(job): pass
  shown[i] = true
 for n in touched.keys(): join_region(n)
 touched.clear()

## Spray, smoke and birds: what hangs in the air over ground that is on show.
func adorn():
 var kinds_flown = 0
 w.fresh()
 for child in maps.get_children():
  maps.remove_child(child)
  child.queue_free()
 crowd.clear()
 blocked.clear()
 airs.clear()
 grove_band = -1
 for i in w.tiles.size():
  var t = w.tiles[i]
  var seen = laid(i)
  if not seen: continue
  if horizon and t.get("falls", false) and t.river >= 0 and t.heat > 0.12 and t.get("natural_id", -1) not in Planet.FALLS:
   var breadth = R * w.spacing * t.width
   haze(w.river_at(i, 0.5)[0], Vector2(breadth * 4.2, breadth * 1.66), i)
   # Low spray rolls off the pool on either side.
   for side in [-0.8, 0.8]:
    var foot = w.river_at(i, 0.525)
    haze((foot[0] + foot[1] * w.spacing * t.width * side).normalized(), Vector2(breadth * 2.6, breadth * 1.3), i, 0.3)
   lesser_fall(i, t)
  if horizon and t.get("natural_id", -1) > 0 and t.get("wonder_center", i) == i:
   var before = maps.get_child_count()
   wonder_air(i, t)
   airs[i] = maps.get_children().slice(before)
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
  # Birds of many kinds cross the rain forest, a few here and a pair there, and egrets stand up from the reeds.
  if horizon and quality >= 1 and not occupied and (t.has("amazon") or t.get("natural_id", -1) in [42, 44, 51, 56]):
   var luck = RandomNumberGenerator.new()
   luck.seed = hash([w.opts.get("seed", 0), i, "birds"])
   var fen = t.get("natural_id", -1) == 51
   if fen or luck.randf() < 0.8:
    var company = ["Egret", 3, 6] if fen else [["Bluemacaw", 2, 3], ["Parrot", 3, 5], ["Toucan", 1, 2], ["Egret", 2, 3], ["Macaw", 1, 2], ["Parrot", 2, 4]][kinds_flown % 6]
    kinds_flown += 1
    var high = luck.randf_range(0.17, 0.36)
    var way = Basis(Vector3.UP, luck.randf() * TAU)
    var off = Vector2.from_angle(luck.randf() * TAU) * luck.randf_range(0.0, 0.3)
    for j in luck.randi_range(company[1], company[2]):
     var perch = Transform3D(pose(t.p) * way, place(i) + t.p * (high + luck.randf_range(0.0, 0.05)) * cell_scale())
     batch(i, company[0], perch, off.x + luck.randf_range(-0.14, 0.14), off.y + 0.1 * j + luck.randf_range(-0.03, 0.03), 0.05 * luck.randf_range(0.85, 1.1) * {"Parrot": 0.72, "Toucan": 0.8}.get(company[0], 1.0), luck.randf_range(-0.25, 0.25))
 for k in crowd:
  if not (k == "Cloud" or meshes.has(k)): continue
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.mesh = cloud_mesh if k == "Cloud" else meshes[k]
  var wildlife = k in ["Stag", "Fox", "Cattle", "Hart", "Camel", "Gazelle", "Caribou"]
  fill_instances(mm, crowd[k])
  var inst = MultiMeshInstance3D.new()
  inst.multimesh = mm
  if k != "Cloud": inst.material_override = grove_mats[3] if wildlife else (grove_mats[4] if k in FLYING else prop_mat)
  inst.cast_shadow = 0
  maps.add_child(inst)
 build_aurora()
 show_air()

## The sheet of water that hangs over the edge of an ordinary fall, and the pool it churns below.
func lesser_fall(i, t):
 var q = w.tiles[t.river]
 var edge = w.river_at(i, 0.455)
 var ahead = edge[0].cross(edge[1]).normalized()
 if ahead.dot(q.p - t.p) < 0.0: ahead = -ahead
 var ax = [ahead, edge[1], edge[0]]
 var half = Planet.Geology.channel_width(t, q, 0.47) * 0.96
 var top = vis_h(w.river_height(t, q, 0.45)) + 0.014 * w.lay
 var low = vis_h(w.river_height(t, q, 0.51)) + 0.014 * w.lay
 if top - low < 0.02 * w.lay: return
 var st = water_sheet()
 var lip = func(s): return 0.012 * sin(s * 60.0 + i)
 curtain(st, i, ax, 0.0, lip, -half, half, 12, top, low, 0.058, [])
 var last = null
 for n in 6:
  var x = n / 5.0
  var row = []
  # The foam spreads from the foot of the fall in a rough fan and breaks up as it runs off.
  for k in 9:
   var c = k / 4.0 - 1.0
   row.append([at_facet(ax, 0.045 + (0.2 - 0.05 * absf(c) + 0.02 * sin(k * 2.7 + i)) * x, c * half * (1.0 + 0.12 * sin(PI * minf(x * 1.4, 1.0)))) * (R + low + 0.003), ahead, absf(c) * 0.8, (1.0 - x) * (1.0 - 0.3 * absf(c)), 1.0 - smoothstep(0.45, 1.0, x)])
  if last: for k in 8: water_quad(st, i, last[k], last[k + 1], row[k + 1], row[k])
  last = row
 lay_water(st)

func haze(at, size, i, drop = 0.46):
 var cloud = QuadMesh.new()
 cloud.size = size
 var mist = mesh_node(maps, cloud, spray_mat)
 mist.cast_shadow = 0
 mist.transform = Transform3D(pose(at), at * (R + w.landscape(at, i)[0] + size.y * drop))

const L_BLOW = Planet.Landmarks.BLOW
## The spray of great falls, the steam of hot springs and the cloud that gathers between stone pillars.
func wonder_air(i, t):
 var u = R * w.spacing
 var ax = w.facet(i, t.natural_id)
 var at = func(f, s): return (ax[2] + (ax[0] * f + ax[1] * s) * w.spacing).normalized()
 match t.natural_id:
  1:
   great_falls(i, t, ax)
   for k in 5: haze(at.call(0.07, (k - 2) * 0.15), Vector2(0.34, 0.36 + 0.08 * (k % 2)) * u, i, 0.42)
  24:
   great_falls(i, t, ax)
   for k in 3: haze(at.call(0.04 + 0.07 * k, 0.0), Vector2(0.3, 0.4 - 0.06 * k) * u, i, 0.42)
   for k in 10: haze(rim_at(i, 24, (k - 4.5) * 0.17, -0.07), Vector2(0.2, 0.17) * u, i, 0.34)
  25:
   great_falls(i, t, ax)
   for k in 5: haze(rim_at(i, 25, (k - 2) * 0.09, -0.06), Vector2(0.24, 0.34 + 0.06 * (k % 2)) * u, i, 0.42)
   for k in 3: haze(rim_at(i, 25, 0.41 + 0.08 * k, -0.045), Vector2(0.16, 0.14) * u, i, 0.34)
  26:
   var st = water_sheet()
   # Yosemite Falls in three leaps on the sunny side, Bridalveil across from El Capitan, Nevada Fall at the head.
   leap(st, i, ax, 0.44, -1.0, 0.014)
   leap(st, i, ax, 1.02, 1.0, 0.009)
   leap(st, i, ax, 0.4, 1.0, 0.007)
   lay_water(st)
  31:
   # Two white threads run down the walls of the fjord.
   var st = water_sheet()
   leap(st, i, ax, 0.34, 1.0, 0.007, 31)
   leap(st, i, ax, 0.16, -1.0, 0.006, 31)
   lay_water(st)
  41:
   # Baengnokdam lies in the crater; Jeongbang falls from the southern cliffs straight into the sea.
   var c = ax[2]
   var east = Vector3.UP.cross(c).normalized()
   var turned = [east, c.cross(east), c]
   var H = Planet.Landmarks.HALLA
   tarn_water(i, turned, H.x, H.y, 0.05, 0.036, 1.0)
   var st = water_sheet()
   for e in [[0.07, 0.013], [-0.1, 0.009]]: seaward(st, i, turned, e[0], e[1])
   lay_water(st)
  42: for k in 9: haze(at.call(0.42 * sin(k * 2.4), 0.42 * cos(k * 2.4)), Vector2(0.42, 0.13) * u, i, 0.17)
  45:
   # Spray hangs at the foot of the wall, wherever the wall happens to run.
   for k in 9:
    var out = 0.1
    while out < 1.2 and w.landscape(at.call(out, 0.2 * (k - 4)), w.locate(at.call(out, 0.2 * (k - 4)), i))[0] > 0.0: out += 0.03
    if out < 1.2: haze(at.call(out + 0.05, 0.2 * (k - 4)), Vector2(0.3, 0.2 + 0.09 * (k % 3)) * u, i, 0.36)
  46:
   # Bowen Falls and Stirling Falls, hung with their own weather.
   var st = water_sheet()
   leap(st, i, ax, 0.42, 1.0, 0.009, 46)
   leap(st, i, ax, 0.08, -1.0, 0.007, 46)
   leap(st, i, ax, 0.86, 1.0, 0.006, 46)
   lay_water(st)
   for k in 6: haze(at.call(0.05 + 0.2 * k, 0.12 * sin(k * 2.3)), Vector2(0.36, 0.07) * u, i, 0.2)
  47:
   sea_arch(i, ax)
   for k in 5: haze(at.call(1.08 + 0.05 * k, 0.12 * (k - 2)), Vector2(0.14, 0.12) * u, i, 0.34)
  52:
   # The eruption: one tall jet that breaks into cloud and leans away on the wind.
   var jet = QuadMesh.new()
   jet.size = Vector2(0.8, 0.96) * u
   var steam = mesh_node(maps, jet, steam_mat)
   steam.cast_shadow = 0
   steam.transform = Transform3D(pose(t.p), t.p * (R + w.landscape(t.p, i)[0] + jet.size.y * 0.49))
   for k in 4: haze(at.call(0.05 * sin(k * 1.6), 0.05 * cos(k * 1.6)), Vector2(0.17, 0.07) * u, i, 0.4)
  53: lake_sheet(i, ax, 0.0, 0.0, 0.92, 0.36, Color(1.0, 0, 0, 0.45))
  55: lake_sheet(i, ax, -0.2, -0.15, 0.27, 0.09)
  57: petals(i)
  56:
   lake_sheet(i, ax, 0.0, 0.0, 0.25, 0.25, Color(1.0, 0, 0, 0.3))
   # Water seeps out under the roots and falls in threads all the way down.
   var st = water_sheet()
   var pool = Planet.Landmarks.tarn(w, i, 56) * w.lay
   for e in [0.6, 1.5, 2.9, 4.4]:
    var inward = -(ax[0] * cos(e) + ax[1] * sin(e))
    var turned = [inward, inward.cross(ax[2]), at.call(0.3 * cos(e), 0.3 * sin(e))]
    var lip = 0.0
    var top = w.landscape(turned[2], i)[0]
    while lip < 0.2 and w.landscape(at_facet(turned, lip + 0.005, 0.0), i)[0] > top - 0.02 * w.lay: lip += 0.005
    # Out past every ledge, to open water.
    var clear = lip + 0.02
    while clear < 0.26 and w.landscape(at_facet(turned, clear, 0.0), i)[0] > pool - 0.004: clear += 0.006
    clear += 0.012
    curtain(st, i, turned, lip - 0.003, func(_s): return 0.0, -0.006, 0.006, 3, top + 0.002, pool, clear - lip + 0.003, [])
    # It strikes the water in a ring of foam, and spray hangs over the place.
    var foot = at_facet(turned, clear, 0.0)
    var last = null
    for n in 5:
     var ring = []
     for k in 17:
      var a = TAU * k / 16.0
      var pt = (foot + (turned[0] * cos(a) + turned[1] * sin(a)) * w.spacing * 0.011 * n).normalized()
      ring.append([pt * (R + pool + 0.004), (pt - foot).normalized() if n else turned[0], 0.2, 1.0 - 0.24 * n, 1.0 - 0.25 * maxi(0, n - 1)])
     if last: for k in 16: water_quad(st, i, last[k], last[k + 1], ring[k + 1], ring[k])
     last = ring
    var puff = QuadMesh.new()
    puff.size = Vector2(0.09, 0.06) * R * w.spacing
    var mist = mesh_node(maps, puff, spray_mat)
    mist.cast_shadow = 0
    mist.transform = Transform3D(pose(foot), foot * (R + pool + puff.size.y * 0.4))
   lay_water(st)
  54:
   # Skogafoss and its neighbour drop from the old sea cliffs, and Hekla breathes.
   var west = ax[0]
   var turned = [-west, ax[2].cross(-west), ax[2]]
   var st = water_sheet()
   for e in [[0.02, 0.022], [0.2, 0.016]]: seaward(st, i, turned, e[0], e[1])
   lay_water(st)
   haze(at_facet(turned, -0.22, -0.13), Vector2(0.24, 0.2) * u, i, 0.42)
  34:
   # The swell comes up the shaft as a tall white column that falls back as rain.
   for e in [[0.11, 1.05], [0.15, 0.92], [0.22, 0.74], [0.3, 0.52], [0.42, 0.34], [0.6, 0.18]]: haze(at.call(L_BLOW, 0.0), Vector2(e[0], e[1]) * u, i, 0.42)
   for k in 3: haze(at.call(L_BLOW + 0.03, 0.05 * (k - 1)), Vector2(0.16, 0.8 - 0.14 * absi(k - 1)) * u, i, 0.42)
   for k in 4: haze(at.call(0.52, (k - 1.5) * 0.24), Vector2(0.26, 0.17 + 0.06 * (k % 2)) * u, i, 0.34)
   haze(at.call(L_BLOW + 0.27, 0.0), Vector2(0.34, 0.12) * u, i, 0.3)
  36, 39, 48, 49:
   var grown = Planet.Landmarks.GROWN.get(int(t.natural_id), 0.7)
   var plume = QuadMesh.new()
   plume.size = (Vector2(0.24, 0.4) if t.natural_id in [36, 48, 49] else Vector2(0.17, 0.26)) * cell_scale() * grown
   var smoke = mesh_node(maps, plume, smoke_mat)
   smoke.cast_shadow = 0
   var vent = at.call(Planet.Landmarks.BROMO.x * grown, Planet.Landmarks.BROMO.y * grown) if t.natural_id == 48 else ((t.p + t.p.cross(Vector3.UP.cross(t.p).normalized()) * -0.055 * grown * w.spacing + Vector3.UP.cross(t.p).normalized() * 0.01 * grown * w.spacing).normalized() if t.natural_id == 49 else t.p)
   smoke.transform = Transform3D(pose(vent), vent * (R + w.landscape(vent, i)[0] + plume.size.y * 0.46))
   if t.natural_id == 48: for k in 6: haze(at.call(0.28 * sin(k * 2.4), 0.28 * cos(k * 2.4)), Vector2(0.26, 0.04) * u, i, 0.14)
  40:
   # The tablecloth: cloud that pours over the edge of the summit when the south-easter blows.
   for k in 10: haze(at.call(-0.05 + 0.05 * sin(k * 2.1), -0.55 + 0.125 * k), Vector2(0.28, 0.05) * u, i, 0.14)
   for k in 7: haze(at.call(-0.27, -0.48 + 0.17 * k), Vector2(0.18, 0.06) * u, i, 0.06)
  33: tarn_water(i, ax, 0.0, 0.0, 0.335, 0.335, 1.0)
  11:
   for e in Planet.Landmarks.SPRINGS: haze((t.p + (pose(t.p).x * e[0] + pose(t.p).z * e[1]) * w.spacing).normalized(), Vector2(0.13, 0.16) * u, i)
   for k in 4: haze(at.call(0.12 * sin(k * 1.9), 0.12 * cos(k * 1.9)), Vector2(0.24, 0.3) * u, i)
  14: stone_arch(i, ax)
  16:
   var lip = 0.2
   var top = w.landscape(at.call(lip, 0.0), i)[0]
   while lip < 0.6 and w.landscape(at.call(lip + 0.01, 0.0), w.locate(at.call(lip + 0.01, 0.0), i))[0] > top - 0.05 * w.lay: lip += 0.01
   top = w.landscape(at.call(lip, 0.0), i)[0]
   var foot = at.call(lip + 0.07, 0.0)
   var low = w.landscape(foot, w.locate(foot, i))[0]
   # The river runs out of its gully, leaps clear of the wall and gathers again among the trees.
   var st = water_sheet()
   curtain(st, i, ax, lip - 0.006, func(_s): return 0.0, -0.02, 0.02, 5, top + 0.006, low, 0.06, [])
   for k in 10:
    var f0 = lip - 0.16 + k * 0.016
    pane(st, i, ax, f0, f0 + 0.016, 0.013, 0.013, 0.007, k / 9.0 * 0.3)
   for k in 14:
    var f0 = lip + 0.05 + k * 0.02
    pane(st, i, ax, f0, f0 + 0.02, 0.026 - 0.0008 * k, 0.026 - 0.0008 * (k + 1), 0.006, 0.9 * (1.0 - k / 14.0), 1.0 - k / 14.0)
   lay_water(st)
   haze(foot, Vector2(0.24, 0.2) * u, i, 0.36)
  18: haze(at.call(-0.3, 0.1), Vector2(0.22, 0.18) * u, i)

## Falling and spreading water, made of the same stuff as the rivers: see river.gdshader for what each part means.
func water_sheet(): return {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "u": PackedVector2Array(), "u2": PackedVector2Array()}
func lay_water(st):
 var data = []
 data.resize(Mesh.ARRAY_MAX)
 data[Mesh.ARRAY_VERTEX] = st.v
 data[Mesh.ARRAY_NORMAL] = st.n
 data[Mesh.ARRAY_COLOR] = st.c
 data[Mesh.ARRAY_TEX_UV] = st.u
 data[Mesh.ARRAY_TEX_UV2] = st.u2
 var mesh = ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
 mesh_node(maps, mesh, river_mat).cast_shadow = 0

## A brook laid along points on the ground, given as [ahead, aside].
func brook(st, i, ax, pts, half, up):
 var last = null
 var low = INF
 for k in pts.size():
  var e = pts[k]
  var way = Vector2(pts[mini(k + 1, pts.size() - 1)][0] - pts[maxi(k - 1, 0)][0], pts[mini(k + 1, pts.size() - 1)][1] - pts[maxi(k - 1, 0)][1]).normalized()
  var mid = at_facet(ax, e[0], e[1])
  low = minf(low, w.landscape(mid, w.locate(mid, i))[0])
  var row = []
  for q in [-1.0, 0.0, 1.0]: row.append([at_facet(ax, e[0] - way.y * half * q, e[1] + way.x * half * q) * (R + low + up * w.lay), (ax[0] * way.x + ax[1] * way.y).normalized(), absf(q), 0.0, smoothstep(0.0, 0.15, float(k) / pts.size())])
  if last:
   water_quad(st, i, last[0], last[1], row[1], row[0])
   water_quad(st, i, last[1], last[2], row[2], row[1])
  last = row

## Water that drops from the rim of a valley into it. `side` says which rim, `f` how far along.
func leap(st, i, ax, f, side, half, wonder = 26):
 var L = Planet.Landmarks
 var from = (L.yosemite_bend(f) + side * (L.yosemite_half(f) + 0.1)) if wonder == 26 else (L.fjord_bend(f) + side * (L.fjord_half(f) + 0.08))
 # Look the other way from the rim: forward is out over the valley.
 var turned = [-ax[1] * side, ax[0] * side, (ax[2] + (ax[0] * f + ax[1] * from) * w.spacing).normalized()]
 var ground = func(x): return w.landscape(at_facet(turned, x, 0.0), w.locate(at_facet(turned, x, 0.0), i))[0]
 var lip = 0.0
 var top = ground.call(0.0)
 while lip < 0.2 and ground.call(lip + 0.006) > top - 0.05 * w.lay: lip += 0.006
 var low = INF
 var foot = 0.03
 for k in 12:
  var g_ = ground.call(lip + 0.01 + 0.008 * k)
  if g_ < low - 0.012: foot = 0.01 + 0.008 * k
  low = minf(low, g_)
 low = maxf(low, 0.0)
 for k in 5: pane(st, i, turned, lip - 0.06 + k * 0.012, lip - 0.048 + k * 0.012, half * 0.8, half * 0.8, 0.005, 0.1 + 0.1 * k, k / 4.0)
 curtain(st, i, turned, lip - 0.003, func(_s): return 0.0, -half, half, 4, ground.call(lip) + 0.005, low, foot + 0.006, [])
 haze(at_facet(turned, lip + 0.035, 0.0), Vector2(0.13, 0.1) * R * w.spacing, i, 0.34)

## A stream that drops from a sea cliff: walks out from the hills until the ground gives way.
func seaward(st, i, ax, x, half):
 var back = [-ax[1], ax[0], at_facet(ax, x, -0.05)]
 var ground = func(q): return w.landscape(at_facet(back, q, 0.0), w.locate(at_facet(back, q, 0.0), i))[0]
 var lip = 0.0
 while lip < 0.25 and ground.call(lip + 0.01) > 0.024 * w.lay: lip += 0.004
 for k in 6: pane(st, i, back, lip - 0.075 + k * 0.0125, lip - 0.0625 + k * 0.0125, half * 0.75, half * 0.75, 0.004, 0.1 + 0.1 * k, k / 5.0)
 curtain(st, i, back, lip - 0.003, func(_s): return 0.0, -half, half, 4, ground.call(lip) + 0.005, 0.0, 0.03, [])
 haze(at_facet(back, lip + 0.035, 0.0), Vector2(0.11, 0.07) * R * w.spacing, i, 0.32)

## Still water held up in a hollow: level, round, and cut off by the ground it lies in.
func tarn_water(i, ax, f0, s0, long, wide, tint):
 var st = water_sheet()
 var y = R + Planet.Landmarks.tarn(w, i, w.tiles[i].natural_id) * w.lay
 var last = null
 for k in 49:
  var a = TAU * k / 48.0
  var row = []
  for n in 7:
   var x = n / 6.0
   row.append([at_facet(ax, f0 + cos(a) * long * x, s0 + sin(a) * wide * x) * y, ax[0], 0.35 * x, 0.0, 1.0])
  if last: for n in 6: water_quad(st, i, last[n], last[n + 1], row[n + 1], row[n], tint)
  last = row
 lay_water(st)

## A lake that a wonder holds, drawn with the very water of every other lake.
func lake_sheet(i, ax, f0, s0, long, wide, tint = Color(0, 0, 0, 1)):
 var level = Planet.Landmarks.tarn(w, i, w.tiles[i].natural_id)
 var st = water_sheet()
 var warm = w.tiles[i].heat
 var net = []
 for n in 9:
  for k in 48:
   var a = TAU * k / 48.0
   var v = at_facet(ax, f0 + cos(a) * long * n / 8.0, s0 + sin(a) * wide * n / 8.0)
   var id = w.locate(v, i)
   net.append([v, id, maxf(0.0, level * w.lay - w.landscape(v, id)[0])])
 for n in 8:
  for k in 48:
   var a = net[n * 48 + k]
   var b = net[n * 48 + (k + 1) % 48]
   var c = net[(n + 1) * 48 + (k + 1) % 48]
   var d = net[(n + 1) * 48 + k]
   for e in [a, c, b, a, d, c]:
    st.v.append(e[0] * (R + level * w.lay))
    st.n.append(e[0])
    st.c.append(tint)
    st.u.append(Vector2(e[1], 0.0))
    st.u2.append(Vector2(e[2], warm))
 var data = []
 data.resize(Mesh.ARRAY_MAX)
 data[Mesh.ARRAY_VERTEX] = st.v
 data[Mesh.ARRAY_NORMAL] = st.n
 data[Mesh.ARRAY_COLOR] = st.c
 data[Mesh.ARRAY_TEX_UV] = st.u
 data[Mesh.ARRAY_TEX_UV2] = st.u2
 var mesh = ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
 mesh_node(maps, mesh, water_mat).cast_shadow = 0

## Corners are [place, flow, across (0 midstream, 1 bank), white water, strength].
func water_quad(st, i, a, b, c, d, tint = 0.0):
 var heat = w.tiles[i].heat
 for e in [a, b, c, a, c, d]:
  st.v.append(e[0])
  st.n.append(e[1])
  st.c.append(Color(heat, e[4], 0.6, e[3]))
  st.u.append(Vector2(i, e[2] * e[2]))
  st.u2.append(Vector2(0.7, tint))

func at_facet(ax, f, s): return (ax[2] + (ax[0] * f + ax[1] * s) * w.spacing).normalized()

## One reach of a brook that follows the ground.
func pane(st, i, ax, f0, f1, half0, half1, up, white, strength = 1.0):
 var row = []
 for e in [[f0, half0], [f1, half1]]:
  var mid = at_facet(ax, e[0], 0.0)
  var y = R + w.landscape(mid, w.locate(mid, i))[0] + up
  for q in [-1.0, 0.0, 1.0]: row.append([at_facet(ax, e[0], q * e[1]) * y, ax[0], absf(q), white, strength])
 water_quad(st, i, row[0], row[1], row[4], row[3])
 water_quad(st, i, row[1], row[2], row[5], row[4])

## A sheet of falling water between two sides, bowing out from its lip.
func curtain(st, i, ax, f, lip, s0, s1, n, top, low, far, gaps):
 for k in n:
  var a = lerpf(s0, s1, float(k) / n)
  var b = lerpf(s0, s1, float(k + 1) / n)
  if gaps.any(func(g): return absf((a + b) * 0.5 - g) < 0.014): continue
  var last = null
  for r in 9:
   var x = r / 8.0
   var row = []
   for q in [a, b]:
    var v = at_facet(ax, f + lip.call(q) + far * (0.72 + 0.28 * sin(q * 61.0)) * sqrt(x), q)
    row.append([v * (R + lerpf(top, low, x)), (-v + ax[0] * 0.2).normalized(), 0.1, lerpf(0.35, 1.0, sqrt(x)), 1.0])
   if last: water_quad(st, i, last[0], last[1], row[1], row[0], -1.0)
   last = row

func rim_at(i, k, u, out): return Planet.Landmarks.gorge_rim(w, i, k, u, out)[0]

## Water that pours over the rim of a gorge from `u0` to `u1` along it, standing off the wall by `from` and by `far` at its foot.
func rim_curtain(st, i, k, u0, u1, top, low, from, far, gaps):
 var L = Planet.Landmarks
 var n = maxi(2, roundi((u1 - u0) / 0.013))
 for j in n:
  var a = lerpf(u0, u1, float(j) / n)
  var b = lerpf(u0, u1, float(j + 1) / n)
  if gaps.any(func(e): return absf((a + b) * 0.5 - e) < 0.009): continue
  var last = null
  for r in 9:
   var x = r / 8.0
   var row = []
   for q in [a, b]:
    var e = L.gorge_rim(w, i, k, q, -from - far * (0.72 + 0.28 * sin(q * 61.0)) * sqrt(x))
    row.append([e[0] * (R + lerpf(top, low, x)), (-e[0] + e[1] * 0.2).normalized(), 0.1, lerpf(0.35, 1.0, sqrt(x)), 1.0])
   if last: water_quad(st, i, last[0], last[1], row[1], row[0], -1.0)
   last = row

## The great falls: the river spread out above them, the sheets that drop, and the churned water they drop into.
## The water of each great falls, worked out once.
var falls_done = {}
func great_falls(i, t, ax):
 if t.river < 0: return
 var L = Planet.Landmarks
 var q = w.tiles[t.river]
 var kind = t.natural_id
 var top = vis_h(w.river_height(t, q, 0.27)) + 0.012 * w.lay
 var low = vis_h(w.river_height(t, q, 0.36)) + 0.012 * w.lay
 if falls_done.has(i):
  lay_water(falls_done[i])
  return
 var st = water_sheet()
 falls_done[i] = st
 if kind == 1:
  var side = L.FACE[1]
  var lip = func(s): return L.falls_lip(s)
  var last = null
  for j in 19:
   var x = j / 18.0
   var f = lerpf(-0.42, 0.0, x)
   var row = []
   for k in 65:
    var c = k / 32.0 - 1.0
    var s = c * (L.fan_half(-f, 1) + 0.02)
    row.append([at_facet(ax, f + lip.call(s) * x * x, s) * (R + top + 0.001), (ax[0] + ax[1] * c * 0.4).normalized(), absf(c), 0.5 * pow(x, 9.0), smoothstep(0.0, 0.2, x)])
   if last: for k in 64: water_quad(st, i, last[k], last[k + 1], row[k + 1], row[k])
   last = row
  curtain(st, i, ax, 0.0, lip, 0.01 - side, side - 0.01, 84, top, low, 0.026, L.PARTS[1])
  for k in 48:
   var a = lerpf(-side - 0.01, side + 0.01, k / 48.0)
   var b = lerpf(-side - 0.01, side + 0.01, (k + 1) / 48.0)
   for n in 4:
    var row = []
    for e in [[n, a], [n, b], [n + 1, b], [n + 1, a]]: row.append([at_facet(ax, lip.call(e[1]) + lerpf(0.004, 0.1, e[0] / 4.0), e[1]) * (R + low + 0.001), ax[0], 0.3, lerpf(0.8, 0.4, sqrt(e[0] / 4.0)), 1.0])
    water_quad(st, i, row[0], row[1], row[2], row[3])
  lay_water(st)
  return
 # The river above lies in a pan the ground holds for it. The sheet is a net of small squares over that pan, and
 # those that would hang out over the gorge are drawn back to its rim.
 var step = 0.02
 var net = {}
 var place_ = func(a, b):
  var key = Vector2i(a, b)
  if net.has(key): return net[key]
  var f = a * step
  var s = b * step
  var v = at_facet(ax, f, s)
  var g = L.gorge_at(w, i, kind, v)
  var half = L.gorge_half(kind, g.z)
  var pan = L.gorge_pan(kind, g.z)
  var rim = L.gorge_rim(w, i, kind, g.z)
  var over = g.x < half
  var up = L.feed_at(w, i, kind, v)
  var fan = L.fan_half(up.y, kind) + 0.05 - up.x if f < 0.08 else -1.0
  var in_ = up.y < (0.95 if t.has("inlet") else 0.62) and (fan > 0.0 or pan > 0.0 and g.x < half + pan + 0.03)
  var close = 1.0 - smoothstep(0.0, 0.16, g.x - half)
  var way = ax[0].lerp(rim[1], close * float(pan > 0.0)).normalized()
  var y = top + 0.001
  # At its edge the sheet dips under the bank, so that no loose border shows.
  if in_ and not over and maxf(fan - 0.05, half + pan - g.x if pan > 0.0 else -1.0) < 0.0: y = minf(y, w.landscape(v, w.locate(v, i))[0] - 0.004)
  net[key] = [[(rim[0] if over else v) * (R + y), way, clampf(1.0 - maxf(fan * 6.0, (half + pan - g.x) * 12.0), 0.0, 0.8), 0.5 * pow(close, 9.0), (smoothstep(0.62, 0.5, up.y) if not t.has("inlet") else smoothstep(0.95, 0.82, up.y)) * (1.0 if over else smoothstep(0.0, 0.035, maxf(fan, half + pan + 0.03 - g.x if pan > 0.0 else -1.0)))], in_, over]
  return net[key]
 for a in range(-48, 62):
  for b in range(-38, 39):
   var c = [place_.call(a, b), place_.call(a + 1, b), place_.call(a + 1, b + 1), place_.call(a, b + 1)]
   if c.any(func(e): return not e[1]) or c.all(func(e): return e[2]): continue
   water_quad(st, i, c[0][0], c[3][0], c[2][0], c[1][0])
 if kind == 24:
  # One unbroken wall of water, from one side of the gorge round to the other.
  rim_curtain(st, i, 24, -0.82, 0.82, top, low, 0.0, 0.028, [])
 else:
  rim_curtain(st, i, 25, -0.21, 0.21, top, low, 0.0, 0.03, [])
  rim_curtain(st, i, 25, 0.37, 0.615, top, low, 0.0, 0.022, [])
 # Churned water fills the gorge under the falls and quietens as it goes.
 var g = L.gorge(w, i, kind)
 var end = 0.9 if kind == 24 else 0.62
 var head = L.GORGE[kind] * PI * 0.5
 var rows = 30
 var last = null
 for n in rows + 1:
  var x = float(n) / rows
  var u = lerpf(0.0, head + end, x)
  var a = L.gorge_rim(w, i, kind, -u, 0.004)[0]
  var b = L.gorge_rim(w, i, kind, u, 0.004)[0]
  var row = []
  for m in 9:
   var c = m / 4.0 - 1.0
   row.append([a.lerp(b, m / 8.0).normalized() * (R + low + 0.001), ax[0], absf(c) * 0.6, maxf(0.75 * smoothstep(0.55, 0.0, x), 0.8 * smoothstep(0.55, 1.0, absf(c)) * L.pours(kind, signf(c) * u)), 1.0 - smoothstep(0.8, 1.0, x)])
  if last: for m in 8: water_quad(st, i, last[m], last[m + 1], row[m + 1], row[m])
  last = row
 lay_water(st)

## A free-standing arch in the very rock it stands on: same colours, same beds, same shader as the ground.
func stone_arch(i, ax):
 var v = PackedVector3Array()
 var n = PackedVector3Array()
 var c = PackedColorArray()
 var u = PackedVector2Array()
 var u2 = PackedVector2Array()
 var cl = PackedFloat32Array()
 var idx = PackedInt32Array()
 var unit = R * w.spacing
 var mid = at_facet(ax, 0.0, 0.0)
 var up = mid
 var across = ax[1]
 var front = across.cross(up).normalized()
 var feet = []
 for e in [-1.0, 1.0]: feet.append(w.landscape(at_facet(ax, 0.0, e * 0.135), i))
 var steps = 44
 var sides = 22
 for k in steps + 1:
  var x = float(k) / steps
  var a = PI * x
  var ground = lerpf(feet[0][0], feet[1][0], x)
  # A stout leg and a slender one hold up a heavy, level crown.
  var arch = signf(-cos(a)) * pow(absf(cos(a)), 0.72)
  var tall = pow(sin(a), 0.62)
  var foot = pow(1.0 - tall, 3.0)
  var thick = (0.03 + 0.016 * (1.0 - x) + 0.022 * pow(tall, 6.0) + 0.05 * foot) * unit
  thick *= 1.0 - 0.3 * exp(-pow((x - 0.8) / 0.07, 2.0))
  var deep = thick * lerpf(1.25, 0.95, tall)
  var heart = mid * (R + ground - 0.035) + across * arch * (0.135 + 0.012 * tall) * unit + up * tall * 0.3 * unit
  var way = (across * sin(a) + up * cos(a)).normalized()
  var out = way.cross(front).normalized()
  var here = feet[0] if x < 0.5 else feet[1]
  for j in sides:
   var b = TAU * j / sides
   var ex = signf(cos(b)) * pow(absf(cos(b)), 0.75)
   var ey = signf(sin(b)) * pow(absf(sin(b)), 0.75)
   var p = heart + out * ex * thick + front * ey * deep
   var dir = p.normalized()
   # Beds and joints of the sandstone stand out as ribs, the same beds that show in the fins behind.
   var rib = 0.07 * sin(p.length() * 170.0 + 3.0 * w.detail.get_noise_3dv(dir * 30.0)) + 0.26 * w.detail.get_noise_3dv(p * 1.7) + 0.12 * w.detail.get_noise_3dv(p * 5.0)
   p += (out * ex * thick + front * ey * deep) * rib
   v.append(p)
   n.append((out * cos(b) + front * sin(b)).normalized())
   c.append(Color(here[1].r, here[1].g, here[1].b, 0.0))
   var o = pose(w.tiles[i].p).inverse() * (dir - w.tiles[i].p)
   u.append(Vector2(i, i) + Vector2(o.x, o.z) * (0.5 / w.spacing))
   u2.append(Vector2(2.0, here[3] + 100.0))
   cl.append_array([here[4].x, here[4].y, -1.0, here[4].w])
 for k in steps:
  for j in sides:
   var q = [k * sides + j, (k + 1) * sides + j, (k + 1) * sides + (j + 1) % sides, k * sides + (j + 1) % sides]
   for tri in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
    if (v[tri[1]] - v[tri[0]]).cross(v[tri[2]] - v[tri[0]]).dot(n[tri[0]]) > 0.0: tri = [tri[0], tri[2], tri[1]]
    idx.append_array(tri)
 mesh_node(maps, arrays_mesh(v, n, c, u, u2, idx, cl), terrain_mat).cast_shadow = 1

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
 preload("res://src/motes.gd").still(sparks)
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

## El Arco: the last of the Cape's own granite, bent over the water. It is ground like any other, grown out of the crag
## behind it and worn through at the waterline, and it takes the same colours, light and weather.
func sea_arch(i, ax):
 var v = PackedVector3Array()
 var n = PackedVector3Array()
 var c = PackedColorArray()
 var u = PackedVector2Array()
 var u2 = PackedVector2Array()
 var cl = PackedFloat32Array()
 var idx = PackedInt32Array()
 var unit = R * w.spacing
 var mid = at_facet(ax, 1.155, 0.008)
 var up = mid
 var along = ax[0].slide(up).normalized()
 var front = along.cross(up).normalized()
 var here = w.landscape(at_facet(ax, 1.0, 0.004), i)
 var steps = 40
 var sides = 20
 for k in steps + 1:
  var x = float(k) / steps
  var a = PI * x
  var tall = pow(sin(a), 0.6)
  # Stout where it leaves the crag, thick over the crown, slender at the seaward leg, and splayed at the foot.
  var foot = pow(1.0 - tall, 2.5)
  var thick = (lerpf(0.042, 0.022, smoothstep(0.1, 0.9, x)) + 0.012 * pow(tall, 5.0) + 0.026 * foot) * unit
  var deep = thick * lerpf(1.5, 1.05, tall)
  var bow = signf(-cos(a)) * pow(absf(cos(a)), 0.8)
  var heart = mid * (R - 0.02) + along * bow * 0.09 * unit + up * tall * (0.115 - 0.02 * x) * unit
  var way = (along * sin(a) + up * cos(a)).normalized()
  var out = way.cross(front).normalized()
  for j in sides:
   var b = TAU * j / sides
   var arm = out * cos(b) * thick + front * sin(b) * deep
   var p = heart + arm
   p += arm * (0.5 * w.detail.get_noise_3dv(p * 2.2) + 0.32 * w.detail.get_noise_3dv(p * 6.0))
   v.append(p)
   n.append((out * cos(b) + front * sin(b)).normalized())
   c.append(Color(here[1].r, here[1].g, here[1].b, 0.0))
   var o = pose(w.tiles[i].p).inverse() * (p.normalized() - w.tiles[i].p)
   u.append(Vector2(i, i) + Vector2(o.x, o.z).limit_length(0.8 * w.spacing) * (0.5 / w.spacing))
   u2.append(Vector2(2.0, here[3] + 100.0))
   cl.append_array([0.0, here[4].y, -1.0, 0.0])
 for k in steps:
  for j in sides:
   var q = [k * sides + j, (k + 1) * sides + j, (k + 1) * sides + (j + 1) % sides, k * sides + (j + 1) % sides]
   for tri in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
    if (v[tri[1]] - v[tri[0]]).cross(v[tri[2]] - v[tri[0]]).dot(n[tri[0]]) > 0.0: tri = [tri[0], tri[2], tri[1]]
    idx.append_array(tri)
 mesh_node(maps, arrays_mesh(v, n, c, u, u2, idx, cl), terrain_mat).cast_shadow = 1

## Cherry petals on the wind, while the trees are in flower.
func petals(i):
 var fall = CPUParticles3D.new()
 fall.add_to_group("petals")
 fall.set_meta("side", signf(w.tiles[i].p.y))
 fall.local_coords = true
 fall.transform = Transform3D(pose(w.tiles[i].p), place(i) + w.tiles[i].p * 0.16 * cell_scale())
 fall.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
 fall.emission_box_extents = Vector3(0.42 * R * w.spacing, 0.05 * cell_scale(), 0.42 * R * w.spacing)
 fall.amount = 160 if quality >= 1 else 70
 preload("res://src/motes.gd").still(fall)
 fall.lifetime = 5.0
 fall.preprocess = 5.0
 fall.direction = Vector3(1, -0.4, 0.3)
 fall.spread = 25.0
 fall.gravity = Vector3.DOWN * 0.012 * cell_scale()
 fall.initial_velocity_min = 0.02 * cell_scale()
 fall.initial_velocity_max = 0.05 * cell_scale()
 fall.angle_max = 360.0
 var leaf = QuadMesh.new()
 leaf.size = Vector2(0.0055, 0.004) * cell_scale()
 var mat = StandardMaterial3D.new()
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
 mat.cull_mode = BaseMaterial3D.CULL_DISABLED
 mat.albedo_color = Color("ffd3e2")
 leaf.material = mat
 fall.mesh = leaf
 fall.cast_shadow = 0
 fall.visible = Almanac.blossom(sim.turn if sim else 1, fall.get_meta("side")) > 0.1
 maps.add_child(fall)

## The lights show only over the stretches of polar sky that have been discovered.
var aurora_seen = PackedByteArray()
func light_aurora():
 var sky = PackedByteArray()
 sky.resize(256)
 for j in w.polar_cells:
  if not knows(j): continue
  var v = w.tiles[j].p
  var at = fposmod(atan2(v.z, v.x) / TAU, 1.0) * 128.0
  var wide = ceili(w.spacing / maxf(0.2, Vector2(v.x, v.z).length()) / TAU * 128.0 * 0.6)
  for k in range(-wide, wide + 1): sky[posmod(int(at) + k, 128) + (128 if v.y > 0.0 else 0)] = 255
 if sky == aurora_seen: return
 aurora_seen = sky
 aurora_mat.set_shader_parameter("found", ImageTexture.create_from_image(Image.create_from_data(128, 2, false, Image.FORMAT_L8, sky)))
 for n in ["AuroraNorth", "AuroraSouth"]:
  var ring = maps.get_node_or_null(n)
  if ring: ring.visible = sky.slice(128 if n == "AuroraNorth" else 0, 256 if n == "AuroraNorth" else 128).has(255)

func build_aurora():
 aurora_seen = PackedByteArray()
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
 light_aurora()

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
 m.transform = Transform3D(b.scaled_local(Vector3.ONE * size), place(where) + b.x * port.x + b.z * port.y)
 return m

## The fire on the green of a camp, the size of the huts around it.
func campfire(i, big = 1.0):
 if remembered(i): return
 var v = scape.green(i)
 var up = v
 var at = v * (R + scape.level(v, w.locate(v, i)))
 var s = cell_scale()
 var flame = kit.get_node("Firelight").duplicate()
 actors.add_child(flame)
 flame.transform = Transform3D(pose(v).scaled_local(Vector3.ONE * 0.042 * s * big), at - up * 0.12 * 0.042 * s * big)
 flame.material_override = flame_mat
 for part in flame.get_children(): part.material_override = flame_mat
 flame.cast_shadow = 0
 if quality == 0: return
 var smoke = MeshInstance3D.new()
 smoke.mesh = QuadMesh.new()
 smoke.mesh.size = Vector2(0.1, 0.22) * s * big
 smoke.material_override = smoke_mat
 smoke.cast_shadow = 0
 actors.add_child(smoke)
 smoke.transform = Transform3D(pose(v), at + up * 0.12 * s * big)
 var light = OmniLight3D.new()
 actors.add_child(light)
 light.position = at + up * 0.045 * s * big
 light.omni_range = 0.34 * s * big
 light.light_color = Color("ff862a")
 # A bigger fire burns higher above the ground, so it has to be stronger to light it as well.
 light.set_meta("big", pow(big, 1.5))
 fires.append(light)

## Coal smoke over the works of the Industrial Age.
const STACKS = {"Mark_10_1": [Vector3(-0.02, 0.064, -0.0255), Vector3(-0.0085, 0.055, -0.0255)], "Home_10_4": [Vector3(-0.0125, 0.072, -0.0185)], "Tower_10_0": [Vector3(0.0205, 0.087, -0.0225)]}
var smokes = null
var soot_mat = null
func stacks():
 if smokes == null:
  smokes = Node3D.new()
  soot_mat = smoke_mat.duplicate()
  soot_mat.set_shader_parameter("soot", 1.0)
  actors.get_parent().add_child(smokes)
 for n in smokes.get_children(): n.queue_free()
 if quality == 0 or title: return
 smoulder()
 for c in sim.cities:
  if remembered(c.at) or scape.age_of(c.owner) != 10 or not scape.cache.has(c.at): continue
  var left = 18
  for e in scape.cache[c.at][1]:
   if not STACKS.has(e[0]): continue
   for top in STACKS[e[0]]:
    if left <= 0: break
    left -= 1
    var at = e[1] * top
    var smoke = MeshInstance3D.new()
    smoke.mesh = QuadMesh.new()
    smoke.mesh.size = Vector2(0.17, 0.24) * cell_scale()
    smoke.material_override = soot_mat
    smoke.cast_shadow = 0
    smokes.add_child(smoke)
    smoke.transform = Transform3D(pose(at.normalized()), at + at.normalized() * 0.113 * cell_scale())

## Smoke over whatever was struck down in the last few turns.
func smoulder():
 var i: int = -1
 for t: Dictionary in w.tiles:
  i += 1
  if not (t.get("broken") or t.get("ruined")) or t.water or remembered(i): continue
  var at = place(i)
  var smoke = MeshInstance3D.new()
  smoke.mesh = QuadMesh.new()
  smoke.mesh.size = Vector2(0.2, 0.3) * cell_scale()
  smoke.material_override = soot_mat
  smoke.cast_shadow = 0
  smokes.add_child(smoke)
  smoke.transform = Transform3D(pose(at.normalized()), at + at.normalized() * 0.13 * cell_scale())

func refresh_units():
 for child in actors.get_children():
  actors.remove_child(child)
  child.queue_free()
 fires.clear()
 scape.refresh()
 for post in sim.posts:
  if post.at in sim.p.seen and post.type == "Warden": campfire(post.at)
 for c in sim.cities:
  if c.at in sim.p.seen and sim.stage(c) == 0: campfire(c.at, 1.3 if "Hearth" in c.built else 1.0)
 troops.refresh()
 var done = {}
 for u in sim.units:
  if u.at in done or (u.owner != sim.active and u.at not in sim.p.vision): continue
  done[u.at] = true
  if sim.UNITS[u.kind][7] != "Space": continue
  sim.Descent.hull(self, u, sim.hue(sim.players[u.owner]) if u.owner < sim.players.size() else Color("c05a3a"))

func mark(id):
 current = id
 if ribbons: ribbons.select(id)

## The tile a city grows into next, outlined in teal. The line breathes, so that it does not pass for the selection.
var glow_ring
var glow_id = -1
func glow(id):
 if id == glow_id: return
 glow_id = id
 if glow_ring == null:
  glow_ring = MeshInstance3D.new()
  shell.add_child(glow_ring)
 trace(glow_ring, id, Color("35f0dc"), 0.013)

func trace(node, id, color, wide):
 node.visible = id >= 0
 if id < 0: return
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var t = w.tiles[id]
 for j in t.corners.size():
  var prev = null
  for k in 5:
   var v = edge_point(t.corners[j], t.corners[j - 1], k / 4.0)
   var p = v * (R + max(w.landscape(v, id)[0], vis_h(t.level) if t.kind == "Lake" else 0.0) + 0.03)
   if prev != null: strip(st, prev, p, wide * cell_scale(), Color.WHITE, v)
   prev = p
 var mat = StandardMaterial3D.new()
 mat.cull_mode = BaseMaterial3D.CULL_DISABLED
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.albedo_color = color
 node.mesh = st.commit()
 node.material_override = mat
 node.cast_shadow = 0

## Borders, the chosen tile and the grid leave the stage while a scene plays.
var staging = false
func lines_off(on):
 staging = on
 ribbons.visible = not on
 if glow_ring: glow_ring.visible = not on and glow_id >= 0
 terrain_mat.set_shader_parameter("grid", 0.0 if title or on else grid)

## Outlines of every people's land, as far as it is known (holdings.gd).
var land_key = 0
func outline():
 lines_off(staging)
 if not ribbons or title or not sim: return
 ribbons.borders(preload("res://src/holdings.gd").areas(sim, w, knows, Arms))

func focus(id, instant = false):
 var v = w.tiles[id].p
 focus_lat = asin(v.y)
 focus_lon = atan2(v.x, v.z)
 auto_orbit = not instant
 glide = 7.0
 if instant:
  lat = focus_lat
  lon = focus_lon

## The tile seen under a point of the screen. The look is followed down from above the highest peak to the first ground it
## meets, so a mountain answers for itself and not for the valley behind it.
const SKYLINE = 1.2
func pick(pt):
 var origin = shell.to_local(cam.project_ray_origin(pt))
 var dir = shell.global_basis.inverse() * cam.project_ray_normal(pt)
 var d = origin.dot(dir)
 var disc = d * d - origin.length_squared() + pow(R + SKYLINE, 2.0)
 if d >= 0.0 or disc < 0.0: return -1
 var dist = maxf(0.0, -d - sqrt(disc))
 var above = dist
 var i = clampi(center_id, 0, w.tiles.size() - 1)
 while dist < 0.4 - d:
  i = w.locate((origin + dir * dist).normalized(), i)
  var gap = clearance(origin + dir * dist, i)
  if gap <= 0.0:
   # Between the last point in the air and the first in the ground.
   for step in 6:
    var mid = (above + dist) * 0.5
    i = w.locate((origin + dir * mid).normalized(), i)
    if clearance(origin + dir * mid, i) > 0.0: above = mid
    else: dist = mid
   return w.locate((origin + dir * dist).normalized(), i)
  above = dist
  dist += clampf(gap * 0.45, 0.02, 0.5)
 return -1

## How far a point lies over the ground or the water of a tile.
func clearance(at, i):
 var tile = w.tiles[i]
 return at.length() - R - (tile.height if tile.water else maxf(0.0, w.landscape(at.normalized(), i)[0]))

func unit_badge(u):
 var branch = sim.UNITS[u.kind][7]
 return (0.62 if branch == "Space" else ([0.34, 0.37, 0.41, 0.46][troops.size] if branch in ["Air", "Missile", "Sea"] else 0.29 * [0.9, 1.05, 1.3, 1.65][troops.size])) * cell_scale()

## A point given in the globe's own space, or far off screen when the planet hides it.
func screen_at(v):
 var pt = shell.to_global(v)
 if (cam.global_position - pt).dot(pt - shell.global_position) < 0: return Vector2(-999, -999)
 return cam.unproject_position(pt)

## Height of a flight over the ground, 0 to 1 along the way. Missiles climb into a tall arc, aircraft cruise.
func arc_point(from, to, f, plane = false):
 var a = w.tiles[from].p
 var b = w.tiles[to].p
 var span = a.angle_to(b) * R
 var ends = lerpf(place(from).length(), place(to).length(), f)
 # A shot at the next tile stays low. Only from about three tiles on does it have to climb over the country.
 var least = lerpf(span * 0.3, 0.35, smoothstep(1.3, 3.4, span / (w.spacing * R)))
 var rise = minf(0.5, 0.2 + span * 0.1) * (1.0 - pow(absf(f * 2.0 - 1.0), 4.0)) if plane else minf(maxf(span * 0.42 * smoothstep(0.6, 3.0, span / (w.spacing * R)), least), 4.0) * 4.0 * f * (1.0 - f)
 return (a.slerp(b, f) if span > 0.001 else a) * (ends + 0.05 + rise)

func screen(id, offset = 0.0):
 var pt = shell.to_global(place(id) + w.tiles[id].p * offset)
 if (cam.global_position - pt).dot(pt - shell.global_position) < 0: return Vector2(-999, -999)
 return cam.unproject_position(pt)

func drag(delta):
 auto_orbit = false
 lon -= delta.x * 9.9e-05 * range_now / max(0.32, cos(lat))
 lat = clamp(lat + delta.y * 9.2e-05 * range_now, -1.56, 1.56)

## Hands a value to a material only when it differs from the one already there. Most of what the sky, the
## season and the weather say stays the same from one frame to the next, and telling the card costs time.
func tell(m, key: StringName, value):
 if m.get_shader_parameter(key) != value: m.set_shader_parameter(key, value)

var sun_was = Vector3.ZERO
func _process(delta):
 help_end()
 if not w or not visible: return
 if glow_ring and glow_ring.visible: glow_ring.material_override.albedo_color.a = 0.62 + 0.38 * sin(Time.get_ticks_msec() * 0.004)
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
  if not zooming: range_now = lerpf(range_now, distance, min(1.0, delta * 9.0))
  if orbit_return:

   var usual = clamp((13.0 - range_now) / 10.5, 0.0, STEEPEST)
   var k = minf(1.0, delta * 6.0)
   heading = lerp_angle(heading, 0.0, k)
   if tilt_override >= 0.0: tilt_override = lerpf(tilt_override, usual, k)
   if absf(wrapf(heading, -PI, PI)) < 0.003 and (tilt_override < 0.0 or absf(tilt_override - usual) < 0.003):
    heading = 0.0
    tilt_override = -1.0
    orbit_return = false
  var tilt = clamp((13.0 - range_now) / 10.5, 0.0, STEEPEST) if tilt_override < 0.0 else tilt_override
  var axis = Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat))
  center_id = w.locate(axis, clampi(center_id, 0, w.tiles.size() - 1))
  var front = (heavens if heavens else sim.skies).covering(w, center_id) if weather_active and laid(center_id) and horizon and (not title or heavens) else null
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
  # The ground under the eye steps from tile to tile, so the lift eases after it and only the last margin is hard.
  camera_lift = maxf(clearance - 0.13, lerpf(camera_lift, maxf(clearance, close * (minf(h, 0.63) + 0.074)), 1.0 - exp(-delta * 6.0)))
  var target = Vector3(0, 0, R + camera_lift)
  if steady: shake = 0.0
  var jolt = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * shake * 0.06 * range_now
  # Whatever set it off, a shake dies away by itself.
  shake = move_toward(shake, 0.0, delta * 2.5)
  cam.position = target + eye_dir * range_now + jolt
  cam.look_at(target + jolt * 0.5, Vector3(-sin(heading), cos(heading), 0.0))
  if gaze: cam.rotate_object_local(Vector3.RIGHT, gaze)
  var tick = sim.turn if sim else 1
  var year = fixed_year if fixed_year > -90.0 else Almanac.angle(tick)
  var clock_target = (tick - 1) * PI * 0.5
  if clock < 0.0 or absf(clock_target - clock) > TAU or not motion: clock = clock_target
  else: clock = lerpf(clock, clock_target, 1.0 - exp(-delta * 1.7))
  var phase_angle = clock * 0.5 + PI * 0.5
  var lunar = 0.5 - 0.5 * cos(phase_angle)
  var warmth = Almanac.warmth(tick, w.tiles[center_id]) if horizon else 0.0
  var hour = clock if cycle else 0.0
  if fixed_hour != -1.0: hour = fixed_hour
  if fixed_year > -90.0 and horizon: warmth = Almanac.warmth(0, w.tiles[center_id], year)
  if turning != null:
   var own = Starkinds.time(turning, 1.0 + clock / (PI * 0.5), w.tiles[center_id].p)
   # Never quite black: a visitor has to see where the feet go.
   hour = own.hour
   year = own.year
   warmth = own.warmth * (1.0 if horizon else 0.0)
  hour_now = hour
  var day = cos(hour) + 0.14 * warmth
  night = 1.0 - smoothstep(-0.56, 0.17, day)
  # Some worlds keep one side in the dark for good, and people build there too, so it is never darker than dusk.
  if turning != null: night = minf(night, 0.3)
  if night_override >= 0.0: night = night_override
  # An eclipse of the sun is a night with a rim of fire; one of the moon turns its light to copper.
  var omen = omen_show if omen_show else (Almanac.eclipse(tick, w.world_seed) if cycle and horizon else "")
  var solar = 1.0 - smoothstep(0.02, 0.9, absf(omen_slide)) if omen == "Solar eclipse" else 0.0
  var blood = 1.0 - smoothstep(0.25, 1.0, absf(omen_slide)) if omen == "Lunar eclipse" else 0.0
  if solar > 0.0: night = lerpf(night, 0.8, solar)
  var moonlight = night * lunar * (1.0 - solar) * (1.0 - 0.55 * blood)
  var golden = 1.0 - smoothstep(0.12, 0.99, absf(day))
  tell(sky_mat, "chill", maxf(0.0, -warmth))
  tell(sky_mat, "lunar", lunar)
  tell(sky_mat, "phase", phase_angle)
  tell(sky_mat, "omen", 1.0 if omen == "Solar eclipse" else 0.0)
  tell(sky_mat, "slide", omen_slide)
  tell(sky_mat, "blood", blood)
  tell(sky_mat, "grand", 1.0 if omen_show else 0.0)
  for m in [water_mat, river_mat, terrain_mat, cover_mat]: if m.shader: tell(m, "moonlit", moonlight)
  tell(sky_mat, "moon_up", clampf(0.5 - 0.5 * cos(hour), 0.0, 1.0) if cycle else 0.0)
  tell(cover_mat, "golden", golden)
  tell(cover_mat, "season", year)
  sky_dome.visible = horizon and range_now < 11.0
  var shine = glory()
  rays.visible = shine and horizon and range_now < 11.0 and not omen
  if rays.visible:
   wood_share = lerpf(wood_share, 1.0 if w.tiles[center_id].bio in ["Forest", "Jungle", "Taiga"] and range_now < 4.5 else 0.0, 1.0 - exp(-delta * 1.5))
   for e in [["golden", golden], ["night", night], ["moonlit", moonlight], ["storm", storm], ["dawn", 1.0 if sin(hour) < 0.0 else 0.0], ["wood", wood_share], ["amount", 1.0 - smoothstep(6.0, 11.0, range_now)], ["air_tone", Color.WHITE.lerp(w.palette.air, 0.6) if w.palette and w.palette.has("air") else Color.WHITE]]: tell(ray_mat, e[0], e[1])
  for m in [water_mat, cover_mat] + clouds.mats: tell(m, "glory", 1.0 if shine else 0.0)
  tell(sky_mat, "density", 1.0 - smoothstep(6.0, 11.0, range_now))
  tell(sky_mat, "storm", storm)
  tell(sky_mat, "smog", 1.0 - smoothstep(0.35, 0.72, float(sim.options.get("vital", 1.0))) if sim and not w.palette and not title else 0.0)
  tell(sky_mat, "golden", golden)
  tell(sky_mat, "dawn", 1.0 if sin(hour) < 0.0 else 0.0)

  halo.visible = range_now > 6.5 and (horizon or w.opts.get("clouds", 0.0) > 0.0 or w.opts.get("type", "") == "gas")
  tell(halo.material_override, "fade", smoothstep(6.5, 12.0, range_now))
  sun.directional_shadow_max_distance = clampf(range_now * 2.45, 6.0, 34.0) * minf(1.0, reach_far)
  # The sun never stands straight overhead: slanting light is what gives land its shape.
  sun.position = Vector3(8.6 if sin(hour) >= -0.5 else -8.6, 4.8 + warmth * 1.5, lerpf(5.4 + warmth, 2.5, golden))
  sun.light_energy = (1.16 + 0.075 * warmth - 0.92 * night + 0.52 * moonlight) * (1.0 - 0.42 * storm)


  var morning = 1.0 if sin(hour) < 0.0 else 0.0
  var low_sun = Color("ff9650").lerp(Color("ffb49a"), morning)
  sun.light_color = Color("ffe9c6").lerp(low_sun, golden).lerp(Color("86a8ee").lerp(Color("c9d8ff"), 0.6 * lunar).lerp(Color("e0683c"), blood), night)
  sun.light_specular = lerpf(0.5, 1.4, moonlight)
  sun.light_energy *= 1.0 - 0.12 * golden * (1.0 - night)
  world_env.environment.glow_intensity = (0.31 if world_env.environment.glow_enabled else 0.0) + 0.22 * golden * (1.0 - night)
  world_env.environment.ambient_light_energy = 0.50 - 0.14 * night + 0.22 * moonlight + flash * 0.9 * storm
  if turning != null:
   sun.light_energy += 0.9 * night
   world_env.environment.ambient_light_energy += 0.8 * night
  tell(sky_mat, "flash", flash * storm)
  var toward = sun.position.normalized()
  for m in [cover_mat, bank_mat] + clouds.mats:
   tell(m, "sun_dir", toward)
   tell(m, "night", night)
  # The hem and the heads take their light from the deck, so the three never differ.
  for m in [mist_mat, bank_mat]: for key in [&"vapor_tone", &"moonlit", &"golden", &"night", &"sun_dir", &"reveal", &"veil"]: tell(m, key, cover_mat.get_shader_parameter(key))
  clouds.visible = weather_on and (horizon or w.opts.get("clouds", 0.0) > 0.0)
  for m in clouds.mats:
   tell(m, "golden", golden)
   tell(m, "moonlit", moonlight)
   tell(m, "flash", flash)
   tell(m, "focus", range_now)
   tell(m, "snowing", float(local_weather == "Snow"))
   # Low down the view is kept open; from orbit the weather is part of the picture.
   tell(m, "clear", lerpf(1.0, 0.0 if title else 0.4, smoothstep(9.0, 17.0, range_now)))
  clouds.tick(delta, inv * eye, motion)

  if cloud3d_mat.shader:
   tell(cloud3d_mat, "night", night)
   tell(cloud3d_mat, "golden", golden)
   tell(cloud3d_mat, "flash", flash)

  world_env.environment.ambient_light_color = Color("c2d2ea").lerp(Color("c4a6c0").lerp(Color("b2b6dc"), morning), golden * 0.8).lerp(Color("5a70b4").lerp(Color("93a9dc"), lunar).lerp(Color("a85a44"), blood * 0.7), night)
  world_env.environment.adjustment_saturation = lerpf(1.08, 0.72, night)
  world_env.environment.adjustment_brightness = lerpf(1.0, 1.04, night)

  var haze = (1.0 - smoothstep(3.0, 8.0, range_now)) * (1.0 - 0.6 * night)
  world_env.environment.fog_density = (0.009 + 0.008 * storm) * haze if horizon else 0.0
  world_env.environment.fog_light_color = Color("b4c4d6").lerp(Color("e9bf94"), golden * 0.75).lerp(Color("1d2740"), night).lerp(Color("8e98a4"), storm * 0.6)
  tell(water_mat, "haze_tone", world_env.environment.fog_light_color)
  for m in [cover_mat, terrain_mat, water_mat, aurora_mat, river_mat, sky_mat]:
   if m.shader: tell(m, "night", night)
  for m in [terrain_mat, water_mat, river_mat]: tell(m, "season", year)
  tell(river_mat, "golden", golden)
  if surf_mat.shader:
   tell(surf_mat, "night", night)
   tell(surf_mat, "storm", storm)
  tell(terrain_mat, "damp", storm)
  tell(water_mat, "storm", storm)
  tell(water_mat, "golden", golden)
 if title and not showcase: sun.light_color = Color("ffddb2")
 # The light is that of the star it circles. The night has its own.
 if w.palette.has("Star"):
  var star: Color = Color.WHITE.lerp(w.palette.Star, 1.0 - 0.8 * night)
  sun.light_color = sun.light_color * star
  world_env.environment.ambient_light_color = world_env.environment.ambient_light_color * Color.WHITE.lerp(star, 0.45)
 # Under another star the shade and the haze are of that sky.
 if w.palette.has("Air"):
  var air: Color = w.palette.Air
  var env = world_env.environment
  env.ambient_light_color = env.ambient_light_color.lerp(air * env.ambient_light_color.get_luminance() * 1.5, 0.42)
  env.fog_light_color = env.fog_light_color.lerp(air * env.fog_light_color.get_luminance() * 1.4, 0.7)
  env.fog_density *= w.palette.get("Haze", 1.0)
 if not sun.position.is_equal_approx(sun_was):
  sun_was = sun.position
  sun.look_at(Vector3.ZERO)
 # Turning the shell moves every region, wood and town in it, so a globe at rest is left alone.
 var turned = Basis(Vector3.RIGHT, lat) * Basis(Vector3.UP, -lon)
 var moved: bool = turned != shell.basis
 if moved: shell.basis = turned
 if terrain_mat.shader == GIANT: tell(terrain_mat, "sun_local", shell.global_basis.inverse() * sun.global_transform.basis.z)
 gliding = moved or zooming or absf(range_now - distance) > 0.02
 frame_rest = clampf(delta * 1000000.0 - fine_spent, 0.0, 200000.0)
 fine_spent = 0
 tell(halo.material_override, "sun_world", sun.global_transform.basis.z)
 if moved: world_env.environment.sky_rotation = shell.basis.get_euler()
 if visible and is_same(built_tiles, w.tiles) and (not title or showcase):
  scape.advance(delta)
  if not title: troops.advance(delta)
  stream_land()
  renew_step()
  if relaying(): relay_step(Time.get_ticks_usec() + clampi(int(delta * 300000.0), 6000, 30000))
  # Fresh ground comes before finer ground.
  if queue.is_empty() and not flushing: refine()
  elif not flushing: refine(4000, true)
  stream_woods()
  cull_woods()
  update_visibility()
  if not title: ease_sight(delta)
 tell(smoke_mat, "night", night)
 if soot_mat: tell(soot_mat, "night", night)
 tell(spray_mat, "night", night)
 tell(steam_mat, "night", night)
 var circle = fixed_year if fixed_year > -90.0 else Almanac.angle(sim.turn if sim else 1)
 if turning != null: circle = Starkinds.time(turning, float(sim.turn if sim else 1), Vector3(0, 0.5, 0.8)).year
 year_now = circle
 var breeze = 1.0 + storm * 2.0 if motion else 0.0
 for q in get_tree().get_nodes_in_group("petals"): q.visible = motion and Almanac.flowering(circle, q.get_meta("side")) > 0.1
 for mat in grove_mats + scape.materials() + [troops.march]:
  tell(mat, "night", night)
  tell(mat, "breeze", breeze)
  tell(mat, "autumn", -cos(circle))
  tell(mat, "season", circle)
  tell(mat, "frost", -0.91 * sin(circle))
 for light in fires:
  light.light_energy = light.get_meta("big", 1.0) * (0.24 + night * 2.6) * (0.9 + 0.12 * sin(time * 14.0) + 0.1 * cos(time * 19.0))

func walk(u, origin): troops.walk(u.uid, origin)
