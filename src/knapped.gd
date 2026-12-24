extends RefCounted
## Stone Age finds, chipped out in code: each is an outline with a thickness, broken into flat scars like struck flint.
## Outline rows are [how far up, half width]; then thickness, colour, height and how glossy the stone is.
const FORMS = {
"hoxne_hand_axe": [[[0.0, 0.18], [0.08, 0.42], [0.22, 0.56], [0.42, 0.52], [0.65, 0.36], [0.85, 0.18], [1.0, 0.03]], 0.3, Color("8a6f4d"), 1.75, 0.5],
"clovis_point": [[[0.0, 0.2], [0.05, 0.25], [0.3, 0.29], [0.55, 0.29], [0.78, 0.19], [0.92, 0.08], [1.0, 0.01]], 0.13, Color("a8785a"), 1.85, 0.42],
"flint_arrowhead": [[[0.0, 0.1], [0.16, 0.12], [0.2, 0.14], [0.21, 0.5], [0.3, 0.44], [0.6, 0.26], [0.85, 0.1], [1.0, 0.01]], 0.12, Color("6b6a6c"), 1.55, 0.45],
"laurel_leaf_of_volgu": [[[0.0, 0.02], [0.08, 0.12], [0.25, 0.25], [0.45, 0.3], [0.65, 0.25], [0.85, 0.12], [1.0, 0.01]], 0.08, Color("c2a878"), 2.05, 0.4],
"antler_harpoon": [[[0.0, 0.08], [0.06, 0.13], [0.1, 0.08], [0.5, 0.075], [0.85, 0.055], [1.0, 0.008]], 0.14, Color("b89a6c"), 2.0, 0.75],
"polished_jade_axe": [[[0.0, 0.42], [0.04, 0.47], [0.3, 0.4], [0.7, 0.28], [0.94, 0.19], [1.0, 0.1]], 0.2, Color("3f7a57"), 1.7, 0.16],
"obsidian_blade": [[[0.0, 0.1], [0.06, 0.17], [0.4, 0.19], [0.75, 0.16], [0.92, 0.08], [1.0, 0.01]], 0.09, Color("16171b"), 2.0, 0.08]}
static func has(slug): return FORMS.has(slug) or slug == "stone_club_head"

static func half(rows, t):
 for k in range(1, rows.size()):
  if t <= rows[k][0]: return lerpf(rows[k - 1][1], rows[k][1], (t - rows[k - 1][0]) / maxf(0.001, rows[k][0] - rows[k - 1][0]))
 return 0.0
static func chance(a, b): return fposmod(sin(a * 91.7 + b * 47.3) * 4375.85, 1.0)

static func build(slug):
 var root = Node3D.new()
 if slug == "stone_club_head":
  var ring = TorusMesh.new()
  ring.inner_radius = 0.2
  ring.outer_radius = 0.82
  ring.rings = 40
  ring.ring_segments = 20
  add(root, ring, stone(Color("6d6f6a"), 0.55, 9.0), Transform3D(Basis(Vector3.RIGHT, 1.15).scaled(Vector3(1, 1, 1)), Vector3(0, 0.82, 0)))
 else:
  var form = FORMS[slug]
  var smooth = slug in ["polished_jade_axe", "antler_harpoon"]
  add(root, blade(form, smooth, hash(slug) % 97), stone(form[2], form[4], 3.0 if smooth else 6.0), Transform3D(Basis(), Vector3(0, 0.1, 0)))
  if slug == "antler_harpoon":
   for k in 5:
    var barb = CylinderMesh.new()
    barb.top_radius = 0.008
    barb.bottom_radius = 0.06
    barb.height = 0.34
    add(root, barb, stone(form[2].darkened(0.05), 0.75, 3.0), Transform3D(Basis(Vector3.BACK, PI * 0.8), Vector3(0.13, 0.75 + k * 0.24, 0)))
 # A small dark foot and a thin pin hold it upright.
 var foot = BoxMesh.new()
 foot.size = Vector3(0.62, 0.08, 0.4)
 add(root, foot, plain(Color("1b1c1f"), 0.35), Transform3D(Basis(), Vector3(0, 0.04, 0)))
 return root

static func add(root, mesh, mat, tr):
 var m = MeshInstance3D.new()
 m.mesh = mesh
 m.material_override = mat
 m.transform = tr
 root.add_child(m)
static func plain(c, rough):
 var mat = StandardMaterial3D.new()
 mat.albedo_color = c
 mat.roughness = rough
 return mat
static func stone(c, rough, grain):
 var mat = plain(Color.WHITE, rough)
 var noise = FastNoiseLite.new()
 noise.frequency = 0.012
 noise.fractal_octaves = 4
 var tex = NoiseTexture2D.new()
 tex.width = 256
 tex.height = 256
 tex.seamless = true
 tex.noise = noise
 tex.color_ramp = Gradient.new()
 tex.color_ramp.colors = PackedColorArray([c.darkened(0.45), c.lightened(0.22)])
 mat.albedo_texture = tex
 mat.uv1_triplanar = true
 mat.uv1_scale = Vector3.ONE * grain * 0.12
 return mat

static func blade(form, smooth, luck):
 var rows = 26
 var cols = 10
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 if not smooth: st.set_smooth_group(-1)
 var spot = func(r, c, side):
  var t = float(r) / rows
  var x = float(c) / cols * 2.0 - 1.0
  var w = half(form[0], t)
  var rim = 1.0 - absf(x)
  # Chips along the edge, and long shallow scars across the face.
  var chip = 0.0 if smooth else 0.05 * (chance(r + luck, side) - 0.5) * float(absf(x) > 0.99)
  var face = 0.0 if smooth else 0.28 * (chance(floorf(r / 2.0) + luck, floorf(c / 2.0) * side + 3.0) - 0.5)
  var z = form[1] * pow(maxf(0.0, 1.0 - x * x), 0.6) * (1.0 + face) * minf(1.0, w / 0.12) if rim > 0.001 else 0.0
  return Vector3(x * w + chip * w * 2.0, t * form[3], z * side)
 for side in [1.0, -1.0]:
  for r in rows:
   for c in cols:
    var q = [spot.call(r, c, side), spot.call(r, c + 1, side), spot.call(r + 1, c + 1, side), spot.call(r + 1, c, side)]
    for k in ([0, 2, 1, 0, 3, 2] if side > 0.0 else [0, 1, 2, 0, 2, 3]): st.add_vertex(q[k])
 if smooth: st.index()
 st.generate_normals()
 return st.commit()
