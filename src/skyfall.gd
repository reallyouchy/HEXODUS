extends "res://src/cataclysm.gd"
## The disasters of space as they are seen on the maps: what comes, what it does to the place it finds, and what is left hanging
## there. Nothing is unmade by them, so the place itself stays where it is.
const Skirmish = preload("res://src/skirmish.gd")
const BLOW = 3.4    # when it strikes
const ENDS = 8.6
var veil      # a shell drawn with art/skyfall.gdshader
var comers = []   # {node, from, to, start, long, rides}
var sheet_
var shield = 0.0
var hooked = []
var tone = Color.WHITE
var other
var began

func setup(v, where, what, wide):
 view = v
 place = where
 kind = what
 size = wide
 v.add_child(self)
 global_position = v.nodes[where].global_position
 tone = Color(v.sim.Tempests.KINDS[what][10])
 flash = v.flare(size * 9.0, Color(tone.lightened(0.6), 0.0))
 add_child(flash)
 core = v.flare(size * 3.4, Color(tone, 0.0))
 add_child(core)
 glare = OmniLight3D.new()
 glare.omni_range = size * 40.0
 glare.light_color = tone
 glare.light_energy = 0.0
 add_child(glare)
 var rng = RandomNumberGenerator.new()
 rng.seed = 11
 # What comes, comes over the shoulder of whoever is watching, so that it is seen to land.
 var eye = (v.cam.global_position - global_position).normalized()
 var side = v.cam.global_basis.x
 match what:
  "Meteor swarm":
   for k in 70:
    var u = (eye * 0.62 + side * 0.75 + Vector3.UP * 0.4).normalized() + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.42
    comer(stone(size * rng.randf_range(0.025, 0.09)), u.normalized() * size * rng.randf_range(9.0, 14.0), u.normalized() * size, rng.randf_range(0.4, 6.2), rng.randf_range(1.1, 1.9), Color(1.0, 0.62, 0.3))
  "Comet strike":
   var u = (eye * 0.8 + side * 0.45 + Vector3.UP * 0.3).normalized()
   var ice = Node3D.new()
   ice.add_child(stone(size * 0.13, Color("b9d6e6")))
   comer(ice, (side * 0.95 + Vector3.UP * 0.4 + eye * 0.25).normalized() * size * 13.0, u * size * 0.98, 0.0, BLOW, Color(0.6, 0.9, 1.0), 3.0)
   rings(Color(0.75, 0.95, 1.0), Color(1.0, 0.55, 0.3))
  "Debris cascade": shards(420, rng)
  "Dust storm": cover(0, 1.035)
  "Great storm": cover(1, 1.02)
  "Moonquake":
   cracks = ball(3, size * 1.015, Color(1.0, 0.72, 0.42), tone)
   rings(Color(0.8, 0.74, 0.66), Color(0.5, 0.45, 0.4))
  "Ion storm":
   cover(2, 2.6)
  "Gamma burst": for e in [1, -1]: lance((side * 0.96 + Vector3.UP * 0.3 + eye * 0.1) * e, size * 30.0, 0.26)
  "Star plague":
   cover(4, 1.5)
   for k in 26: mote(rng)
  "Magnetar quake":
   for k in 9: loop(k)
   rings(Color(0.85, 0.75, 1.0), Color(0.4, 0.45, 1.0))
  "Supernova":
   shell = ball(0, 1.0, Color(1.0, 0.95, 0.8), Color(0.5, 0.45, 1.0))
   sheet_ = ball(0, 1.0, Color(1.0, 0.5, 0.35), Color(0.35, 0.8, 1.0))
   rings(Color(1.0, 0.9, 0.7), Color(0.5, 0.75, 1.0))
  "Rogue star":
   var sun = Node3D.new()
   sun.add_child(v.flare(size * 5.0, Color(1.0, 0.42, 0.2, 0.9)))
   sun.add_child(v.flare(size * 1.9, Color(1.0, 0.85, 0.7, 1.0)))
   comer(sun, Vector3(-13.0, 1.5, -5.0) * size, Vector3(13.0, -0.8, 4.2) * size, 0.0, ENDS, Color(1.0, 0.5, 0.25), 0.0)
   stream(260, rng)
  "Quasar flare":
   lance(Vector3.UP, size * 11.0, 0.2)
   lance(Vector3.DOWN, size * 11.0, 0.2)
   disc = plate(2, size * 1.5, Color(1.0, 0.85, 0.6), Color(0.45, 0.6, 1.0))
  "Galactic collision":
   other = v.Galaxies.body(v, v.cosmos, {"name": "Stranger", "kind": "Barred spiral"}, size * 2.1, 0.8)
   other.rotation = Vector3(1.0, 0.3, 0.5)
   comer(other, Vector3(-9.0, 5.0, -3.0) * size, Vector3(5.5, -3.2, 2.0) * size, 0.0, ENDS + 1.0, tone, 0.0)
   stream(700, rng)
  "Dark tide": cover(3, 1.0)
 for m in [shell, ring, ring2, sheet_]: if m: m.visible = false

func rings(a, b):
 ring = plate(1, 1.0, a, b)
 ring2 = plate(1, 1.0, b, a)
 ring.rotation = Vector3(0.3, 0, 0.2)
 ring2.rotation = Vector3(-1.0, 0.4, 0.5)
func cover(part, far):
 veil = MeshInstance3D.new()
 var s = SphereMesh.new()
 s.radius = size * far
 s.height = size * far * 2.0
 s.radial_segments = 96
 s.rings = 48
 veil.mesh = s
 var m = ShaderMaterial.new()
 m.shader = preload("res://art/skyfall.gdshader")
 m.set_shader_parameter("part", part)
 m.set_shader_parameter("tone", tone)
 m.render_priority = 9
 veil.material_override = m
 veil.cast_shadow = 0
 add_child(veil)
func stone(r, col = Color("6d5a4a")):
 var m = MeshInstance3D.new()
 var s = SphereMesh.new()
 s.radius = r
 s.height = r * 1.6
 s.radial_segments = 8
 s.rings = 4
 m.mesh = s
 m.material_override = view.skin(col, 0.05)
 return m
## Something on its way in, with a tail behind it.
func comer(node, from, to, start, long, col, tail = 1.0):
 add_child(node)
 node.visible = false
 if tail > 0.0:
  for q in 16:
   var f = view.flare(size * (0.36 - 0.017 * q) * (1.0 if tail == 1.0 else 2.1), Color(col.lerp(Color.WHITE, 0.5 if q < 2 else 0.0), 0.62 * pow(1.0 - q / 16.0, 1.3)))
   f.position = (from - to).normalized() * size * 0.075 * q * tail
   node.add_child(f)
 comers.append({"node": node, "from": from, "to": to, "start": start, "long": long, "col": col, "tail": tail, "done": false})
func lance(way, long, thick):
 for e in [[1.0, 0.9], [0.35, 2.4]]:
  var m = view.beam(self, Vector3.ZERO, way.normalized() * long, size * thick * e[0], Skirmish.light(tone.lerp(Color.WHITE, 0.0 if e[0] == 1.0 else 0.7), e[1]))
  m.cast_shadow = 0
  hooked.append([m, "lance", m.scale])
func loop(k):
 # The lines of its field, thrown open and snapped shut again.
 var n = Node3D.new()
 n.rotation.y = TAU * k / 9.0
 add_child(n)
 var m = view.part(n, view.hoop(size * 0.97, size * 1.0), Skirmish.light(tone.lerp(Color.WHITE, 0.3), 1.0), Vector3(size * 1.05, 0, 0), Vector3(PI / 2, 0, 0))
 m.cast_shadow = 0
 hooked.append([n, "loop", k])
func mote(rng):
 var f = view.flare(size * rng.randf_range(0.3, 0.7), Color(tone, 0.8))
 f.set_meta("way", Vector3(rng.randfn(), rng.randfn() * 0.4, rng.randfn()).normalized() * size * rng.randf_range(2.0, 5.0))
 f.set_meta("from", rng.randf_range(0.5, 4.5))
 add_child(f)
 hooked.append([f, "mote", 0])
func swarm(n, mat, mesh):
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 mm.mesh = mesh
 mm.instance_count = n
 chunks = MultiMeshInstance3D.new()
 chunks.multimesh = mm
 chunks.material_override = mat
 chunks.cast_shadow = 0
 add_child(chunks)
 return mm
func shards(n, rng):
 var b = BoxMesh.new()
 b.size = Vector3(1.0, 0.25, 0.7)
 var mat = StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo = true
 mat.metallic = 0.6
 mat.roughness = 0.4
 var mm = swarm(n, mat, b)
 for k in n:
  flights.append({"a": rng.randf() * TAU, "r": size * rng.randf_range(1.18, 1.75), "lean": rng.randf_range(-1.2, 1.2), "node": rng.randf() * TAU, "rate": rng.randf_range(0.7, 1.5) * (1 if rng.randf() < 0.75 else -1), "big": size * rng.randf_range(0.012, 0.045), "from": pow(rng.randf(), 0.45) * 6.0})
  mm.set_instance_color(k, Color("c8d2dc").lerp(Color("d8a75a"), rng.randf() * 0.6))
 for k in 9: comer(Node3D.new(), Vector3.ZERO, Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * size * 1.4, 0.6 + k * 0.75, 0.02, Color(1.0, 0.8, 0.5), 0.5)
## Gas or suns drawn out toward what is passing.
func stream(n, rng):
 var q = QuadMesh.new()
 var mat = view.glow(Color.WHITE)
 mat.vertex_color_use_as_albedo = true
 var mm = swarm(n, mat, q)
 for k in n:
  flights.append({"at": Vector3(rng.randfn(), rng.randfn() * 0.25, rng.randfn()).normalized() * size * rng.randf_range(0.7, 1.7), "pull": rng.randf(), "big": size * rng.randf_range(0.04, 0.16), "a": rng.randf() * TAU})
  mm.set_instance_color(k, Color(Color(1.0, 0.8, 0.55).lerp(Color(0.6, 0.75, 1.0), rng.randf()), 0.7))

func hit(e):
 e.done = true
 var at = e.to
 if shield > 0.0:
  # What a shield stops never comes down.
  at = e.to.normalized() * shield
  preload("res://src/bulwark.gd").flare_up(view, self, shield, view.realm_scale(), at, 1.8)
 var f = view.flare(size * (2.6 if kind == "Comet strike" else 0.9), Color(e.col.lightened(0.5), 1.0))
 f.position = at * 1.02
 add_child(f)
 var tw = f.create_tween()
 tw.tween_property(f, "scale", Vector3.ONE * 1.6, 0.7)
 tw.parallel().tween_property(f.material_override, "albedo_color:a", 0.0, 0.9)
 tw.tween_callback(f.queue_free)

func _process(delta):
 t += delta
 if view == null or not view.nodes.has(place) or not is_instance_valid(view.nodes[place]): return
 global_position = view.nodes[place].global_position
 view.yaw += delta * 0.09
 view.bounds[0] = 0.01
 var after = maxf(0.0, t - BLOW)
 var age = clampf(t / ENDS, 0.0, 1.0)
 var wide = {"Supernova": 15.0, "Galactic collision": 12.0, "Rogue star": 13.0, "Gamma burst": 9.0, "Ion storm": 9.0, "Quasar flare": 12.0, "Dark tide": 9.0, "Comet strike": 6.5, "Magnetar quake": 7.5, "Star plague": 8.0}.get(kind, 4.8)
 view.distance = size * lerpf(wide * 0.8, wide, smoothstep(0.0, 1.0, age))
 if after > 0.0 and not broke:
  broke = true
  for m in [shell, ring, ring2, sheet_]: if m: m.visible = true
  if shield > 0.0 and not comers: preload("res://src/bulwark.gd").flare_up(view, self, shield, view.realm_scale(), Vector3(1.0, 0.3, 0.4), 4.0)
  if sound.is_valid(): sound.call("impact")
 var sharp = kind in ["Comet strike", "Supernova", "Magnetar quake", "Gamma burst"]
 var quake = 0.0
 if kind == "Moonquake": quake = 0.05 * smoothstep(0.6, 2.0, t) * smoothstep(ENDS, ENDS - 2.5, t)
 elif sharp and after > 0.0: quake = 0.09 * exp(-after * 1.6)
 elif kind == "Meteor swarm": quake = 0.012 * smoothstep(1.5, 2.5, t) * smoothstep(ENDS, 6.5, t)
 view.cam.h_offset = randf_range(-1.0, 1.0) * quake * size
 view.cam.v_offset = randf_range(-1.0, 1.0) * quake * size
 for e in comers:
  var f = (t - e.start) / e.long
  e.node.visible = f > 0.0 and f < 1.0
  if f > 0.0 and f < 1.0:
   e.node.position = e.from.lerp(e.to, f if e.tail == 0.0 else f * f * 0.6 + f * 0.4)
   e.node.rotation.x += delta * (0.4 if e.tail == 0.0 else 0.0)
  if f >= 1.0 and not e.done and e.tail > 0.0: hit(e)
 if veil:
  veil.material_override.set_shader_parameter("age", age)
  if kind == "Dark tide": veil.scale = Vector3.ONE * (0.05 + 1.7 * smoothstep(0.0, 0.55, age) * (1.0 - 0.75 * smoothstep(0.7, 1.0, age)))
 if cracks: cracks.material_override.set_shader_parameter("age", smoothstep(0.8, 4.0, t) * smoothstep(ENDS, ENDS - 2.0, t))
 if disc:
  disc.material_override.set_shader_parameter("age", clampf(age, 0.0, 1.0))
  disc.rotation.y = -t * 1.1
 for h in hooked:
  match h[1]:
   "lance":
    var on = smoothstep(BLOW - 0.5, BLOW, t) * smoothstep(ENDS - 0.4, BLOW + 1.8, t)
    var trem = 0.85 + 0.25 * absf(sin(t * 27.0))
    h[0].visible = on > 0.01
    h[0].basis = h[0].basis.orthonormalized().scaled_local(Vector3(maxf(0.01, on * trem), 1.0, maxf(0.01, on * trem)))
   "loop":
    var open = smoothstep(0.2, BLOW - 0.3, t) * 1.5 if after == 0.0 else 1.5 * exp(-after * 3.0) + 0.55 + 0.1 * sin(t * 9.0 + h[2])
    h[0].scale = Vector3.ONE * maxf(0.05, open + 0.05 * sin(t * 5.0 + h[2] * 2.0))
   "mote":
    var f = clampf((t - h[0].get_meta("from")) / 3.0, 0.0, 1.0)
    h[0].visible = f > 0.0 and f < 1.0
    h[0].position = h[0].get_meta("way") * f
    h[0].material_override.albedo_color.a = sin(f * PI) * 0.8
 if chunks: drift()
 if broke:
  var out = 1.0 - exp(-after * 0.75)
  var faded = clampf(after / (ENDS - BLOW), 0.0, 1.0)
  var far = {"Supernova": 6.5, "Magnetar quake": 4.5, "Moonquake": 1.1, "Comet strike": 1.5}.get(kind, 2.0)
  if shell: shell.scale = Vector3.ONE * size * (0.4 + far * out)
  if sheet_: sheet_.scale = Vector3.ONE * size * (0.3 + far * 0.6 * out)
  if ring: ring.scale = Vector3.ONE * size * (0.6 + far * 1.5 * out)
  if ring2: ring2.scale = Vector3.ONE * size * (0.6 + far * out)
  for m in [shell, sheet_, ring, ring2]: if m: m.material_override.set_shader_parameter("age", faded)
 var much = {"Supernova": 1.0, "Comet strike": 0.8, "Gamma burst": 0.8, "Magnetar quake": 0.7, "Quasar flare": 0.5}.get(kind, 0.0)
 flash.material_override.albedo_color.a = much * exp(-after * 1.8) if broke else 0.0
 flash.scale = Vector3.ONE * (1.0 + (2.5 if kind == "Supernova" else 1.0) * exp(-after * 3.0))
 core.material_override.albedo_color.a = (0.0 if kind in ["Dust storm", "Great storm", "Meteor swarm", "Moonquake", "Debris cascade", "Dark tide", "Comet strike"] else 0.45) * (clampf(t / BLOW, 0.0, 1.0) if not broke else exp(-after * 0.5))
 if kind == "Supernova" and not broke: core.scale = Vector3.ONE * lerpf(1.8, 0.4, pow(t / BLOW, 3.0)) * (1.0 + 0.1 * sin(t * 26.0))
 glare.light_energy = 0.0 if not broke else 9.0 * much * exp(-after * 1.5)

func drift():
 var mm = chunks.multimesh
 if kind == "Debris cascade":
  for k in mm.instance_count:
   var e = flights[k]
   var a = e.a + t * e.rate
   var pt = Vector3(cos(a), 0, sin(a)).rotated(Vector3.RIGHT, e.lean).rotated(Vector3.UP, e.node) * e.r
   mm.set_instance_transform(k, Transform3D(Basis.from_euler(Vector3(t * 3.0 + e.a, t * 2.0, e.a)).scaled(Vector3.ONE * (e.big if t > e.from else 0.0001)), pt))
  return
 # What is loose is drawn after the one that passes, and falls back when it has gone by.
 var to = comers[0].node.position
 var turn_ = view.cam.global_basis
 for k in mm.instance_count:
  var e = flights[k]
  var near = clampf(1.0 - to.length() / (size * 9.0), 0.0, 1.0)
  var pt = e.at.rotated(Vector3.UP, t * 0.35).lerp(to, near * e.pull * 0.85)
  pt += Vector3(sin(e.a + t), cos(e.a * 3.0 + t), sin(e.a * 2.0)) * size * 0.18 * near
  mm.set_instance_transform(k, Transform3D(turn_.scaled(Vector3.ONE * e.big * smoothstep(0.0, 1.2, t) * smoothstep(ENDS, ENDS - 1.5, t)), pt))
