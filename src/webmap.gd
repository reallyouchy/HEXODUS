extends "res://src/starmap.gd"
## The cosmic web view: galaxies as glowing points on filaments, clusters at the nodes.
var cosmos

func build_web(c, s):
 cosmos = c
 sim = s
 galaxy = null
 for k in nodes: nodes[k].queue_free()
 nodes.clear()
 for ch in lanes.get_children(): ch.queue_free()
 distance = 260.0
 if not has_node("WebEnv"):
  var env = WorldEnvironment.new()
  env.name = "WebEnv"
  var e = Environment.new()
  e.background_mode = Environment.BG_COLOR
  e.background_color = Color.BLACK
  env.environment = e
  add_child(env)
 cam.far = 2000.0
 var known = sim.has("Space Navigation")
 var charted = sim.p.get("stars", {}).get("charted", {})
 var im = ImmediateMesh.new()
 im.surface_begin(Mesh.PRIMITIVE_LINES)
 for f in cosmos.filaments:
  im.surface_add_vertex(cosmos.nodes[f[0]])
  im.surface_add_vertex(cosmos.nodes[f[1]])
 im.surface_end()
 var web = MeshInstance3D.new()
 web.mesh = im
 var wm = StandardMaterial3D.new()
 wm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 wm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
 wm.albedo_color = Color(0.45, 0.6, 1.0, 0.28 if known else 0.1)
 web.material_override = wm
 lanes.add_child(web)
 for g in cosmos.galaxies:
  var col = {"Spiral": Color("a9c4ff"), "Elliptical": Color("ffd9a8"), "Dwarf": Color("c8c8d8"), "Lenticular": Color("f0e6c8"), "Irregular": Color("c4a8ff")}[g.kind]
  var size = 2.2 if g.cluster else 1.2
  if g.name == "Home galaxy":
   col = Color("67d8c4")
   size = 3.0
  elif charted.has(g.name): col = col.lerp(Color("67d8c4"), 0.5)
  var n = dot(size, col, 0.9 if (known or charted.has(g.name) or g.name == "Home galaxy") else 0.35)
  n.position = g.pos
  var halo = dot(size * 2.4, col, 0.12)
  n.add_child(halo)
  add_child(n)
  nodes[g.name] = n
 var st = sim.p.get("stars", {})
 for e in st.get("expeditions", []):
  var i = cosmos.find(e.target)
  if i < 0: continue
  var line = ImmediateMesh.new()
  line.surface_begin(Mesh.PRIMITIVE_LINES)
  line.surface_add_vertex(Vector3.ZERO)
  line.surface_add_vertex(cosmos.galaxies[i].pos)
  line.surface_end()
  var m = MeshInstance3D.new()
  m.mesh = line
  var lm = StandardMaterial3D.new()
  lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  lm.albedo_color = Color("ffdc78")
  m.material_override = lm
  lanes.add_child(m)

func refresh():
 if cosmos and sim: build_web(cosmos, sim)

func _process(_delta):
 if not visible or cosmos == null: return
 cam.position = Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)) * distance
 cam.look_at(Vector3.ZERO)
 if selected and nodes.has(selected):
  marker.visible = true
  marker.scale = Vector3.ONE * 3.0
  marker.position = nodes[selected].position
  marker.look_at(cam.global_position)
  marker.rotate_object_local(Vector3.RIGHT, PI * 0.5)
 else: marker.visible = false

func zoom(step):
 distance = clamp(distance * step, 40.0, 700.0)
