extends Node3D
## What moves around a finished wonder: birds, incense, mist, petals, fireflies, spray and searchlights, and a sound of its own.
## Only the wonder being looked at from close by is dressed, so the rest of the world pays nothing for it.
const Almanac = preload("res://src/almanac.gd")
## "bird, effects : sound". Birds circle; the sound joins the land's own.
const LIFE = {
 "Stonehenge": "crow mist firefly:ridgewind", "Pyramids": "hawk dust:dunes", "Hanging Gardens": "dove firefly petal:brook", "Great Library": "gull firefly:tideline",
 "Colossus": "gull spray:seabirds", "Great Lighthouse": "gull spray beacon:surf", "Petra": "hawk dust incense:dunes", "Parthenon": "hawk incense firefly:crickets", "Colosseum": "dove dust:trade",
 "Machu Picchu": "condor mist:ridgewind", "Great Wall": "hawk mist:ridgewind", "Chichen Itza": "macaw firefly incense:rainforest", "Moai": "gull spray:surf", "Potala Palace": "hawk incense mist:ridgewind",
 "Neuschwanstein": "crow mist firefly:boreal", "Hagia Sophia": "gull incense:seabirds", "Angkor Wat": "egret mist firefly:rainforest", "Forbidden City": "dove incense:meadow", "Taj Mahal": "dove mist:brook",
 "Eiffel Tower": "dove beacon firefly:meadow", "Statue of Liberty": "gull spray:seabirds", "Hoover Dam": "hawk falls:brook", "Apollo Program": "egret steam:floodplain",
 "Göbekli Tepe": "hawk dust firefly:dunes", "Oracle of Delphi": "hawk incense mist:ridgewind", "Temple of Solomon": "dove incense:meadow", "Church of the Holy Sepulchre": "dove incense:meadow",
 "Great Mosque of Djenné": "egret dust:floodplain", "Great Mosque of Samarra": "dove dust:dunes", "Mahabodhi Temple": "dove incense firefly:canopy", "Varanasi ghats": "gull incense firefly mist:brook",
 "Ise Grand Shrine": "crane mist firefly:boreal", "Harmandir Sahib": "dove incense:brook", "Fire Temple of Yazd": "dove dust incense:dunes", "Temple of Heaven": "crane incense:meadow",
 "Borobudur": "egret mist firefly:rainforest", "Shwedagon Pagoda": "dove incense firefly:canopy", "Karnak": "egret dust incense:floodplain", "Newgrange": "crow mist:ridgewind", "Lalibela": "hawk incense dust:ridgewind",
 "Teotihuacan": "hawk dust incense:dunes", "Uppsala temple": "crow mist incense:boreal", "Mount Athos": "gull incense:surf", "Ellora Caves": "hawk incense mist:canopy", "Taputapuātea": "gull spray firefly:surf",
 "Christ the Redeemer": "macaw mist:rainforest", "Angkor Thom": "macaw mist firefly:rainforest", "Burj Khalifa": "beacon falls:trade", "Pantheon": "dove:trade", "Abu Simbel": "egret dust:tideline",
 "Terracotta Army": "crow dust incense:meadow", "Prambanan": "egret mist incense:rainforest", "Bagan": "egret mist dust:floodplain", "Tikal": "macaw mist firefly:rainforest", "Sagrada Família": "dove:meadow",
 "Mont-Saint-Michel": "gull spray mist:tideline", "Notre-Dame": "dove incense:brook", "Saint Basil's Cathedral": "crow:meadow", "Meenakshi Temple": "dove incense firefly:canopy", "Las Vegas Strip": "beacon beams falls:trade",
 "Sydney Opera House": "gull spray:seabirds", "Temple of Artemis": "crane mist firefly incense:reedbed", "Statue of Zeus": "hawk incense firefly:crickets", "Mausoleum at Halicarnassus": "gull:tideline",
 "Alhambra": "dove petal firefly:brook", "Sigiriya": "egret hawk mist firefly:rainforest", "Himeji Castle": "crane petal mist:brook", "Leaning Tower of Pisa": "dove firefly:meadow"}
## Colour, how many, size against a gull, height, reach, speed.
const BIRDS = {"gull": ["f4f4f0", 14, 1.0, 0.30, 0.34, 0.5], "crow": ["23252b", 12, 0.9, 0.26, 0.3, 0.55], "dove": ["dfe0e4", 20, 0.65, 0.24, 0.24, 0.8], "hawk": ["5a4028", 4, 1.5, 0.44, 0.36, 0.28],
 "condor": ["1d1b1c", 3, 2.2, 0.4, 0.4, 0.2], "macaw": ["d8432c", 10, 0.9, 0.24, 0.3, 0.6], "egret": ["fbfaf4", 12, 1.2, 0.18, 0.4, 0.35], "crane": ["f2efe8", 7, 1.6, 0.32, 0.38, 0.3]}
## Colour and strength, how many, seconds each lasts, size, spread, height, rise, sideways drift.
const AIR = {"mist": ["dfe8ee", 0.13, 22, 9.0, 0.3, 0.46, 0.05, 0.004, 0.02], "incense": ["e8e4dc", 0.24, 16, 5.0, 0.05, 0.07, 0.03, 0.035, 0.012], "dust": ["d8bd8c", 0.12, 14, 6.0, 0.16, 0.42, 0.02, 0.006, 0.05],
 "steam": ["ffffff", 0.3, 18, 4.0, 0.08, 0.06, 0.02, 0.05, 0.02], "spray": ["ffffff", 0.34, 26, 1.8, 0.05, 0.4, 0.0, 0.05, 0.01], "falls": ["eef6fa", 0.35, 26, 1.6, 0.045, 0.07, 0.02, 0.05, 0.0],
 "petal": ["ffc4d8", 0.95, 60, 6.0, 0.006, 0.4, 0.2, -0.035, 0.04], "leaf": ["d8762c", 0.95, 44, 6.0, 0.006, 0.44, 0.18, -0.035, 0.04], "snow": ["ffffff", 0.9, 120, 5.0, 0.005, 0.46, 0.26, -0.06, 0.015],
 "firefly": ["ffe27a", 1.0, 34, 5.0, 0.0055, 0.42, 0.03, 0.004, 0.02]}
var at = -1
var bed = ""
var due = 0.0
var layers = {}
var beams = []

func update(g, sim, delta):
 due -= delta
 if due > 0.0: return
 due = 0.25
 var want = -1
 if g.motion and sim and sim.p and not g.title and g.range_now < 4.6:
  for i in [g.center_id] + g.w.tiles[g.center_id].adj:
   if LIFE.has(g.w.tiles[i].get("wonder", "")) or g.scape.hearts.has(i):
    if i in sim.p.seen:
     want = i
     break
 if want != at: dress(g, want)
 if at < 0: return
 var side = g.w.tiles[at].p.y
 var temperate = smoothstep(0.3, 0.6, absf(side))
 var turn = g.year_now * 1.0
 var winter = maxf(0.0, -sin(turn) * signf(side)) * temperate
 var show = {"petal": Almanac.flowering(turn, side) > 0.1, "leaf": temperate > 0.2 and -cos(turn) * (1.0 if side >= 0.0 else -1.0) > 0.45, "snow": winter > 0.5,
  "firefly": g.night > 0.45 and winter < 0.3, "mist": g.night > 0.15 or absf(sin(g.hour_now)) > 0.6, "dust": g.night < 0.6}
 for k in layers: layers[k].emitting = show.get(k, true)
 for b in beams: b.visible = g.night > 0.35

func dress(g, i):
 for n in get_children(): n.queue_free()
 layers = {}
 beams = []
 bed = ""
 at = i
 if i < 0: return
 var heart = g.scape.hearts.get(i)
 var name_ = g.w.tiles[i].get("wonder", "")
 if name_ == "" and heart and heart.size() > 4: name_ = heart[4]
 if not LIFE.has(name_):
  at = -1
  return
 var e = g.w.carve.get(i)
 var v = g.w.tiles[i].p
 var base = g.w.landscape(v, i)[0]
 var size = 0.5
 var turn = 0.0
 if heart:
  v = heart[0]
  base = heart[1]
  size = heart[2]
  turn = heart[3]
 elif e and e.d.has("c"):
  v = e.at
  base = e.base
  size = e.k
 var W = g.scape.width()
 var frame = Basis(e.ex, v, e.ez).orthonormalized() if e and e.d.has("c") and not heart else (g.pose(v) * Basis(Vector3.UP, turn)).orthonormalized()
 transform = Transform3D(frame, v * (g.R + base))
 var box = g.scape.meshes[name_].get_aabb() if g.scape.meshes.has(name_) else AABB(Vector3.ZERO, Vector3(0.6, 0.3, 0.6))
 var tall = box.end.y * size
 var row = LIFE[name_].split(":")
 bed = row[1]
 for k in row[0].split(" ", false):
  if BIRDS.has(k): flock(BIRDS[k], W, tall)
  elif k == "beacon": for q in 2: beam(W, tall * W, 0.55 * W, PI * q, 0.25, 0.45)
  elif k == "beams":
   for q in 5: beam(W, 0.04 * W, 1.1 * W, q * 1.9, 1.15, 0.2)
  elif k in ["incense", "steam", "falls"]: air(k, W, Vector3(0.0, 0.0, box.end.z * size * 0.8))
  else: air(k, W, Vector3.ZERO)
 for k in ["leaf", "snow"]: air(k, W, Vector3.ZERO)

func flock(row, W, tall):
 var bird = ArrayMesh.new()
 var a = []
 a.resize(Mesh.ARRAY_MAX)
 # Two swept wings and a small body; the wings beat in the shader.
 a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0, 0, 0.45), Vector3(-1, 0, -0.15), Vector3(0, 0, -0.1), Vector3(0, 0, 0.45), Vector3(0, 0, -0.1), Vector3(1, 0, -0.15), Vector3(0, 0.02, 0.55), Vector3(-0.13, 0, -0.55), Vector3(0.13, 0, -0.55)])
 bird.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/flock.gdshader")
 mat.set_shader_parameter("tint", Color(row[0]))
 mat.set_shader_parameter("reach", row[4] * W)
 mat.set_shader_parameter("high", (0.35 * row[3] + minf(tall, 0.4)) * W)
 mat.set_shader_parameter("pace", row[5])
 mat.set_shader_parameter("size", 0.0085 * row[2] * W)
 var many = MultiMesh.new()
 many.transform_format = MultiMesh.TRANSFORM_3D
 many.use_custom_data = true
 many.mesh = bird
 many.instance_count = row[1]
 var r = RandomNumberGenerator.new()
 r.seed = at
 for n in row[1]:
  many.set_instance_transform(n, Transform3D.IDENTITY)
  # A loose flock rather than a ring: most fly together, a few apart.
  many.set_instance_custom_data(n, Color(r.randf() * (0.22 if n % 5 else 1.0), r.randf_range(0.55, 1.0), r.randf_range(0.6, 1.1), r.randf()))
 var m = MultiMeshInstance3D.new()
 m.multimesh = many
 m.material_override = mat
 m.cast_shadow = 0
 m.custom_aabb = AABB(Vector3(-W, -W * 0.2, -W), Vector3(W * 2.0, W * 1.6, W * 2.0))
 add_child(m)

func beam(W, y, length, turn, lean, pace):
 var cone = CylinderMesh.new()
 cone.top_radius = 0.035 * length
 cone.bottom_radius = 0.003 * W
 cone.height = length
 cone.radial_segments = 12
 cone.rings = 1
 cone.cap_top = false
 cone.cap_bottom = false
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/beam.gdshader")
 mat.set_shader_parameter("tall", length)
 mat.set_shader_parameter("lean", lean)
 mat.set_shader_parameter("turn", turn)
 mat.set_shader_parameter("pace", pace)
 var m = MeshInstance3D.new()
 m.mesh = cone
 m.material_override = mat
 m.cast_shadow = 0
 m.position.y = y
 m.custom_aabb = AABB(Vector3.ONE * -length, Vector3.ONE * length * 2.0)
 m.visible = false
 beams.append(m)
 add_child(m)

static var soft
func air(k, W, where):
 var row = AIR[k]
 var tiny = row[4] < 0.01
 var p = CPUParticles3D.new()
 p.amount = row[2]
 p.lifetime = row[3]
 p.preprocess = row[3]
 p.local_coords = true
 p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING if k == "spray" else CPUParticles3D.EMISSION_SHAPE_BOX
 if k == "spray":
  p.emission_ring_axis = Vector3.UP
  p.emission_ring_radius = 0.36 * W
  p.emission_ring_inner_radius = 0.3 * W
  p.emission_ring_height = 0.0
 else: p.emission_box_extents = Vector3(row[5], 0.02 if not tiny or k == "firefly" else 0.12, row[5]) * W
 p.direction = Vector3(row[8], row[7], 0.3 * row[8])
 p.spread = 22.0
 p.gravity = Vector3.ZERO
 var pace = Vector2(row[8], row[7]).length() * W
 p.initial_velocity_min = pace * 0.6
 p.initial_velocity_max = pace * 1.3
 if tiny:
  p.tangential_accel_min = -0.004 * W
  p.tangential_accel_max = 0.004 * W
 p.scale_amount_min = 0.6
 p.scale_amount_max = 1.4
 var quad = QuadMesh.new()
 quad.size = Vector2.ONE * row[4] * W
 var m = StandardMaterial3D.new()
 m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
 m.billboard_keep_scale = true
 m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if k == "firefly" else BaseMaterial3D.SHADING_MODE_PER_VERTEX
 m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 m.vertex_color_use_as_albedo = true
 if k == "firefly": m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
 if soft == null:
  soft = GradientTexture2D.new()
  soft.fill = GradientTexture2D.FILL_RADIAL
  soft.fill_from = Vector2(0.5, 0.5)
  soft.fill_to = Vector2(0.5, 0.0)
  soft.gradient = Gradient.new()
  soft.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
 m.albedo_texture = soft
 quad.material = m
 p.mesh = quad
 var c = Color(row[0])
 var fade = Gradient.new()
 fade.offsets = PackedFloat32Array([0.0, 0.25, 0.7, 1.0])
 fade.colors = PackedColorArray([Color(c, 0.0), Color(c, row[1]), Color(c, row[1] * 0.8), Color(c, 0.0)])
 p.color_ramp = fade
 p.cast_shadow = 0
 p.position = where * W + Vector3.UP * row[6] * W
 p.emitting = not k in ["petal", "leaf", "snow", "firefly"]
 layers[k] = p
 add_child(p)
