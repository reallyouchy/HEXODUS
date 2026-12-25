extends Node3D
## Things in flight over the globe: aircraft out and home again, missiles on their arc, and what happens when
## they land.
var g
var live = []
var clouds = []
var shell_mesh
var shell_mat
var blast = preload("res://art/blast.gdshader")

func missile():
 if shell_mesh: return shell_mesh
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rows = [[-1.0, 0.0], [-1.0, 0.13], [-0.7, 0.15], [0.45, 0.15], [0.75, 0.1], [1.0, 0.0]]
 for k in rows.size() - 1:
  st.set_color(Color("b8382e") if k >= 3 else Color("dfe3e4"))
  for j in 12:
   var a = TAU * j / 12.0
   var b = TAU * (j + 1) / 12.0
   var p = [Vector3(cos(a) * rows[k][1], sin(a) * rows[k][1], rows[k][0]), Vector3(cos(b) * rows[k][1], sin(b) * rows[k][1], rows[k][0]), Vector3(cos(b) * rows[k + 1][1], sin(b) * rows[k + 1][1], rows[k + 1][0]), Vector3(cos(a) * rows[k + 1][1], sin(a) * rows[k + 1][1], rows[k + 1][0])]
   for q in [0, 1, 2, 0, 2, 3]: st.add_vertex(p[q])
 st.set_color(Color("6d767b"))
 for j in 4:
  var out = Vector3(cos(j * PI / 2), sin(j * PI / 2), 0)
  for q in [out * 0.1 + Vector3(0, 0, -0.5), out * 0.38 + Vector3(0, 0, -0.95), out * 0.1 + Vector3(0, 0, -1.0)]: st.add_vertex(q)
 st.generate_normals()
 shell_mesh = st.commit()
 shell_mat = StandardMaterial3D.new()
 shell_mat.vertex_color_use_as_albedo = true
 shell_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
 shell_mat.roughness = 0.5
 return shell_mesh

## s holds from, to, kind, back and stopped; landed is called at the moment of impact.
func fly(s, landed = Callable()):
 var plane = g.sim.UNITS[s.kind][7] == "Air"
 # What troops, guns and ships let fly is drawn with the fight itself.
 if not plane and g.sim.UNITS[s.kind][7] != "Missile": return g.clash.shoot(s.from, s.to, s.kind, landed)
 var body = MeshInstance3D.new()
 var size = g.scape.width()
 if plane:
  var spec = g.troops.ENGINES[s.kind]
  body.mesh = g.troops.meshes.get(spec[0])
  body.material_override = g.scape.lone_mat
  size *= spec[3] * 1.9
 elif g.sim.UNITS[s.kind][7] != "Missile":
  # Arrows fly thin; stones and shells are round.
  var siege = g.sim.UNITS[s.kind][7] in ["Siege", "Sea"]
  body.mesh = SphereMesh.new() if siege else missile()
  size *= 0.05
  if not shell_mat: missile()
  body.material_override = shell_mat
 else:
  body.mesh = missile()
  body.material_override = shell_mat
  size *= 0.17 if s.kind in ["Nuclear missile", "Missile"] else 0.12
 add_child(body)
 var trail = MeshInstance3D.new()
 trail.mesh = ImmediateMesh.new()
 var mat = StandardMaterial3D.new()
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.vertex_color_use_as_albedo = true
 mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.cull_mode = BaseMaterial3D.CULL_DISABLED
 trail.material_override = mat
 trail.cast_shadow = 0
 add_child(trail)
 var span = g.w.tiles[s.from].p.angle_to(g.w.tiles[s.to].p) * g.R
 live.append({"s": s, "body": body, "trail": trail, "t": 0.0, "time": clampf(0.9 + span * 0.28, 1.1, 3.2), "plane": plane, "size": size, "landed": landed, "hit": false, "past": []})

func _process(delta):
 for e in live.duplicate():
  e.t += delta
  var f = e.t / e.time
  var home = f > 1.0
  var stop = 0.72 if e.s.stopped else 1.0
  if not e.hit and f >= stop:
   e.hit = true
   if not e.s.stopped and e.s.bomb and not e.s.nuke: burst(g.arc_point(e.s.from, e.s.to, 1.0), 0.32)
   elif e.s.stopped: burst(g.arc_point(e.s.from, e.s.to, stop, e.plane), 0.22)
   if e.landed.is_valid(): e.landed.call()
  if (home and not e.s.back) or f >= 2.0 or (e.hit and e.s.stopped):
   e.body.queue_free()
   e.trail.queue_free()
   live.erase(e)
   continue
  var way = 2.0 - f if home else f
  var at = g.arc_point(e.s.from, e.s.to, way, e.plane)
  var ahead = g.arc_point(e.s.from, e.s.to, clampf(way + (-0.01 if home else 0.01), 0.0, 1.0), e.plane)
  var dir = ahead - at
  if dir.length() < 0.0001: dir = at.cross(Vector3.UP)
  dir = dir.normalized()
  var up = at.normalized()
  if absf(up.dot(dir)) > 0.98: up = up.cross(Vector3.RIGHT).normalized()
  var side = up.cross(dir).normalized()
  e.body.transform = Transform3D(Basis(side, dir.cross(side), dir).scaled_local(Vector3.ONE * e.size), at)
  e.past.append(at)
  if e.past.size() > 26: e.past.pop_front()
  var im = e.trail.mesh
  im.clear_surfaces()
  if e.past.size() > 2:
   im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
   for k in e.past.size():
    var n = float(k) / e.past.size()
    im.surface_set_color(Color(1, 1, 1, 0.35 * n) if e.plane else Color(1.0, 0.55 + 0.35 * n, 0.3 + 0.4 * n, 0.8 * n))
    var broad = side * e.size * (0.04 if e.plane else 0.12 + 0.2 * (1.0 - n))
    im.surface_add_vertex(e.past[k] - broad)
    im.surface_add_vertex(e.past[k] + broad)
   im.surface_end()
 for c in clouds.duplicate():
  c.t += delta
  for m in c.parts: m.material_override.set_shader_parameter("age", c.t / c.time)
  c.light.light_energy = c.power * exp(-c.t * 3.0 / c.time * 2.0)
  if c.t >= c.time:
   c.node.queue_free()
   clouds.erase(c)

func ball(parent, part, size, seed_value):
 var m = MeshInstance3D.new()
 var s = SphereMesh.new()
 s.radial_segments = 96
 s.rings = 64
 s.radius = 1.0
 s.height = 2.0
 m.mesh = s
 var mat = ShaderMaterial.new()
 mat.shader = blast
 mat.set_shader_parameter("part", part)
 mat.set_shader_parameter("age", 0.0)
 mat.set_shader_parameter("chance", seed_value)
 m.material_override = mat
 m.cast_shadow = 0
 m.extra_cull_margin = 4.0
 m.scale = Vector3.ONE * size
 parent.add_child(m)
 return m

func cloud(at, size, parts, time, power):
 var node = Node3D.new()
 node.transform = Transform3D(g.pose(at.normalized()), at)
 add_child(node)
 var made = []
 for k in parts: made.append(ball(node, k, size, randf() * 30.0))
 var light = OmniLight3D.new()
 light.light_color = Color("ffb466")
 light.omni_range = size * 9.0
 light.position = Vector3(0, size, 0)
 light.shadow_enabled = false
 node.add_child(light)
 clouds.append({"node": node, "parts": made, "light": light, "t": 0.0, "time": time, "power": power})

## Something comes down from orbit: a steady beam, falling rods, or one white point.
func ray(id, kind):
 var foot = g.place(id)
 var up = foot.normalized()
 var tone = {"Space laser": Color(0.4, 1.0, 0.7), "Orbital strike": Color(1.0, 0.75, 0.4)}.get(kind, Color(0.8, 0.75, 1.0))
 var wide = g.scape.width()
 var n = 1 if kind != "Orbital strike" else 7
 for k in n:
  var rod = MeshInstance3D.new()
  var c = CylinderMesh.new()
  c.top_radius = wide * (0.05 if n == 1 else 0.02)
  c.bottom_radius = c.top_radius * 1.3
  c.height = 6.0
  rod.mesh = c
  var mat = StandardMaterial3D.new()
  mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
  mat.albedo_color = Color(tone, 0.0)
  rod.material_override = mat
  rod.cast_shadow = 0
  add_child(rod)
  var base = g.pose(up)
  var at = foot + base.x * randf_range(-0.5, 0.5) * wide * float(n > 1) + base.z * randf_range(-0.5, 0.5) * wide * float(n > 1)
  rod.transform = Transform3D(base, at + up * 3.0)
  var tw = create_tween()
  tw.tween_interval(0.9 + k * 0.22)
  tw.tween_property(mat, "albedo_color:a", 0.95, 0.08)
  tw.tween_callback(burst.bind(at, 0.5 if n == 1 else 0.3))
  tw.tween_interval(1.6 if n == 1 else 0.12)
  tw.tween_property(mat, "albedo_color:a", 0.0, 0.5)
  tw.tween_callback(rod.queue_free)

func burst(at, size): cloud(at, size * g.scape.width(), [0], 1.3, 3.0)
func mushroom(id, size): cloud(g.place(id), size * g.scape.width() * 0.3, [1, 2, 3], 11.0, 14.0)
