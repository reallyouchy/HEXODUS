extends RefCounted
## Towns on other worlds. They are built of the houses and landmarks of their people's age, so each of the fifteen ages
## changes every one of them, and the world decides the rest: a footing of rock, heated ground on ice, a raft in the clouds.
## [footing, trim of the streets, light]: one for each age.
const AGES = [["6b5a42", "8a7350", "ff9a4a"], ["705c40", "917a54", "ff9a4a"], ["8a7048", "a88a5a", "ff9f50"], ["9a8258", "bda274", "ffa658"], ["a8987a", "cdbb95", "ffb060"], ["8f8878", "b9b09c", "ffb468"], ["8d8a84", "b5b1a8", "ffc070"], ["96685a", "c4b7a4", "ffc678"], ["84807c", "b2482f", "ffcf86"], ["76787a", "4f7a62", "ffd890"],
["8d8f8e", "c86a2a", "ffe2a8"], ["9aa6ae", "3f8fb0", "fff0c8"], ["cdd6e0", "58c08a", "a8ffd8"], ["dfe6ee", "4fb4f0", "8fe6ff"], ["eceaf4", "a57cf0", "d8b0ff"]]
const BIG = 1.15

static func paint(col, glow = 0.0, metal = 0.0, clear = 1.0):
 var m = StandardMaterial3D.new()
 m.albedo_color = Color(Color(col), clear)
 if clear < 1.0: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 m.roughness = 0.45
 m.metallic = metal
 if glow > 0.0:
  m.emission_enabled = true
  m.emission = Color(col)
  m.emission_energy_multiplier = glow
 return m
static func add(hub, mesh, at, mat):
 var m = MeshInstance3D.new()
 m.mesh = mesh
 m.material_override = mat
 m.position = at
 hub.add_child(m)
 return m
static func drum(r0, r1, h, sides = 24):
 var c = CylinderMesh.new()
 c.bottom_radius = r0
 c.top_radius = r1
 c.height = h
 c.radial_segments = sides
 return c
static func hoop(r, thick):
 var t = TorusMesh.new()
 t.inner_radius = r - thick
 t.outer_radius = r + thick
 t.rings = 40
 t.ring_segments = 8
 return t

## What stands in such a town: [model, where, how it is turned, how large]. `kind` is rock, ice or gas.
static func plan(scape, age, kind, people, seed_):
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_
 var style = {"ice": "cold", "gas": "wood"}.get(kind, "dry")
 var house = func(part, n):
  if age < 2: return "Home_%d_%d" % [age, n % 3]
  if age < 10: return "Home_%d_%s_%d" % [age, style, part]
  return "Home_%d_%d" % [age, 3 if part == 0 and n % 2 else part]
 var mark = "Mark_%d_0" % age
 # A landmark never breaks through the roof.
 var out = [[mark, Vector3.ZERO, 0.0, minf(1.45, 0.24 / (maxf(0.01, scape.heights.get(mark, 0.1)) * BIG))]]
 # The rings fill from the middle as people come. Early ages build low and close, late ones wide and tall.
 for r in [[0.085, 7, 0], [0.15, 12, 1], [0.212, 16, 2]]:
  var full = clampf(0.55 + 0.07 * people - 0.2 * r[2], 0.3, 1.0)
  for k in r[1]:
   var a = TAU * (k + 0.5 * (r[2] % 2)) / r[1] + rng.randf_range(-0.06, 0.06)
   if rng.randf() > full: continue
   var at = Vector3(sin(a), 0, cos(a)) * r[0]
   if r[2] == 1 and k % 6 == 0: out.append(["Mark_%d_1" % age, at, a, 1.05])
   else: out.append([house.call(r[2], k), at, a, rng.randf_range(0.88, 1.08)])
 return out.filter(func(e): return scape.meshes.has(e[0]))

static func raise(scape, hub, age, kind, tone, people, seed_):
 age = clampi(age, 0, 14)
 var look = AGES[age]
 var ground = paint("e6f0f6" if kind == "ice" and age < 12 else look[0], 0.0, 0.3 if age >= 11 else 0.0)
 var trim = paint(Color(look[1]).lerp(tone, 0.35))
 var lamp = paint(look[2], 1.5)
 var sides = 9 if age < 3 else 24
 add(hub, drum(0.25, 0.243, 0.012, sides), Vector3(0, 0.004, 0), ground)
 if kind != "gas": add(hub, drum(0.29, 0.25, 0.4, sides), Vector3(0, -0.202, 0), ground)
 # Streets out from the square, lit once there is something to light them with.
 for k in 6:
  var way = BoxMesh.new()
  way.size = Vector3(0.012, 0.004, 0.2)
  var m = add(hub, way, Vector3(sin(TAU * k / 6.0) * 0.13, 0.0105, cos(TAU * k / 6.0) * 0.13), lamp if age >= 10 and k % 2 == 0 else trim)
  m.rotation.y = TAU * k / 6.0
 add(hub, hoop(0.245, 0.004), Vector3(0, 0.011, 0), lamp if age >= 9 else trim)
 # On ice the ground is kept warm: a ring of fires at first, then pipes, then light alone.
 if kind == "ice":
  if age < 8: for k in 5 + int(age / 2): add(hub, drum(0.006, 0.001, 0.018, 7), Vector3(sin(k * TAU / (5 + int(age / 2))) * 0.18, 0.019, cos(k * TAU / (5 + int(age / 2))) * 0.18), lamp)
  else: for r in [0.118, 0.182]: add(hub, hoop(r, 0.0035), Vector3(0, 0.012, 0), paint("ff8a4a" if age < 12 else look[2], 1.8))
 for e in plan(scape, age, kind, people, seed_):
  var m = add(hub, scape.meshes[e[0]], e[1] + Vector3(0, 0.0095, 0), scape.lone_mat)
  m.basis = Basis(Vector3.UP, e[2]).scaled(Vector3.ONE * BIG * e[3])
 # The colours of whoever lives here fly over the square.
 add(hub, drum(0.0016, 0.0016, 0.09, 6), Vector3(0.045, 0.055, 0.045), ground)
 var cloth = BoxMesh.new()
 cloth.size = Vector3(0.03, 0.017, 0.0012)
 add(hub, cloth, Vector3(0.0605, 0.09, 0.045), paint(tone))

## A city of the clouds. Its raft goes with the age as well: timber under balloons, iron under airships, and shells of light.
static func afloat(town, age):
 age = clampi(age, 0, 14)
 var look = AGES[age]
 town.position += town.transform.basis.y * 0.16
 var hull = paint(["6b4a2e", "5f666c", "aeb8c4", "dfe6ee"][0 if age < 6 else (1 if age < 10 else (2 if age < 13 else 3))], 0.0, 0.4 if age >= 6 else 0.0)
 var lamp = paint(look[2], 1.6)
 add(town, drum(0.18 if age >= 6 else 0.29, 0.33, 0.05, 12 if age < 6 else 36), Vector3(0, -0.035, 0), hull)
 add(town, hoop(0.332, 0.012 if age >= 6 else 0.007), Vector3(0, -0.012, 0), lamp if age >= 9 else hull)
 var cells = 5 + age % 5
 if age < 13:
  for k in cells:
   var a = TAU * k / cells
   var lift = SphereMesh.new()
   lift.radius = 0.075 if age < 10 else 0.065
   lift.height = 0.17 if age < 6 else (0.11 if age < 10 else 0.09)
   var high = age < 10
   # Balloons and airships hang the raft from above; lifting cells bear it from below.
   var at = Vector3(cos(a) * (0.4 if high else 0.25), 0.13 if high else -0.09, sin(a) * (0.4 if high else 0.25))
   var skin = paint(look[1]) if high else paint("ebf2ff", 0.0, 0.0, 0.55)
   var m = add(town, lift, at, skin)
   if age in range(6, 10): m.scale = Vector3(1.0, 1.0, 1.7)
   m.rotation.y = -a
   if high: for q in [-1, 1]:
    var foot = Vector3(cos(a + q * 0.12) * 0.32, -0.01, sin(a + q * 0.12) * 0.32)
    var rope = add(town, drum(0.0014, 0.0014, foot.distance_to(at), 5), (foot + at) * 0.5, hull)
    rope.basis = Basis(Quaternion(Vector3.UP, (at - foot).normalized()))
 else: for r in [[0.3, -0.08], [0.22, -0.13], [0.13, -0.175]].slice(0, 2 + age - 13): add(town, hoop(r[0], 0.009), Vector3(0, r[1], 0), lamp)
 if age >= 8: for k in 3:
  var a = TAU * k / 3.0 + 0.5
  add(town, drum(0.004, 0.008, 0.22, 8), Vector3(cos(a) * 0.12, -0.17, sin(a) * 0.12), hull)

## Where nobody can breathe, a town keeps under a roof: hides on poles, then glass in ribs, and in the end only light.
## A shell of glass at its full size, with whatever would reach past a shared wall drawn back onto that wall.
static func trim(mesh, turned, cuts):
 var a = mesh.get_mesh_arrays()
 var at = a[Mesh.ARRAY_VERTEX]
 for i in at.size():
  var v = turned * at[i]
  for e in cuts:
   var far = v.dot(e[0])
   if far > e[1] * 0.996: v *= e[1] * 0.996 / far
  at[i] = v
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for v in at: st.add_vertex(v)
 for i in a[Mesh.ARRAY_INDEX]: st.add_index(i)
 st.generate_normals()
 return st.commit()

## `cuts` are the walls it shares with the domes beside it, [which way, how far as a length], seen from its own middle.
static func roof(town, wide, age, cuts = []):
 age = clampi(age, 0, 14)
 var shell = SphereMesh.new()
 shell.radius = 1.0
 shell.height = 1.0
 shell.is_hemisphere = true
 shell.radial_segments = 48
 shell.rings = 16
 var pane = paint(Color("9edcff").lerp(Color(AGES[age][2]), 0.25 if age < 12 else 0.5), 0.12 if age < 13 else 0.3, 0.0, 0.16 if age >= 6 else 0.26)
 pane.roughness = 0.08
 pane.rim_enabled = true
 pane.rim = 1.0
 if cuts:
  shell.radial_segments = 144
  shell.rings = 40
 var dome = add(town, trim(shell, Basis.from_scale(Vector3.ONE * wide), cuts), Vector3.ZERO, pane)
 dome.cast_shadow = 0
 var ribs = [6, 6, 5, 5, 5, 4, 4, 4, 4, 3, 3, 3, 2, 1, 0][age]
 for k in ribs:
  var turned = (Basis(Vector3.UP, PI * k / ribs) * Basis(Vector3.RIGHT, PI / 2)).scaled(Vector3.ONE * wide * 1.002)
  add(town, trim(hoop(1.0, 0.012 if age < 9 else 0.006), turned, cuts), Vector3.ZERO, paint(AGES[age][0], 0.0, 0.3 if age >= 6 else 0.0) if age < 12 else paint(AGES[age][2], 1.2))
