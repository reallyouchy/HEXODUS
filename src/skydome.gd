extends Node3D
## Sky domes as they look from above: no roof and no wall, only air of another kind. It is deepest over the building and
## thins to nothing three tiles out, with slow clouds of its own. A slim mast at the middle holds it in place.
const REACH = 3
static var air
static var masts = {}

static func shader():
 if air == null:
  air = Shader.new()
  air.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;
uniform vec3 tone : source_color = vec3(.62, .84, 1.);
varying vec3 at;
varying float rim;
float hash(vec3 p) { p = fract(p * .3183099 + .1); p *= 17.; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float noise(vec3 x) {
 vec3 i = floor(x), f = fract(x);
 f = f * f * (3. - 2. * f);
 return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
  mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() { at = VERTEX; rim = UV.x; }
void fragment() {
 float side = 1. - abs(dot(normalize(NORMAL), normalize(VIEW)));
 vec3 q = at * 5.5 + vec3(TIME * .035, 0., TIME * .02);
 float puff = noise(q) * .6 + noise(q * 2.3 + 7.) * .28 + noise(q * 4.9) * .12;
 // The edge wanders and fades over a whole tile, so no line can be drawn where the dome ends.
 float edge = 1. - smoothstep(.42, .98, rim + (puff - .5) * .3);
 float wisp = smoothstep(.56, .82, puff) * .34;
 ALBEDO = mix(tone, vec3(1.), wisp * 1.6);
 ALPHA = clamp(edge * (.07 + .3 * pow(side, 2.2) + wisp), 0., .62);
}"""
 return air

## The skin of the air: high over the middle, lying down along the ground at the rim.
static func skin(globe, v, spread):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var east = v.cross(Vector3.UP if absf(v.y) < 0.9 else Vector3.RIGHT).normalized()
 var north = east.cross(v)
 var tall = globe.R * globe.w.spacing * 1.15
 var rings = 26
 var around = 72
 for r in rings + 1:
  var t = float(r) / rings
  var a = t * spread
  for k in around + 1:
   var b = TAU * k / around
   var d = (v * cos(a) + (east * cos(b) + north * sin(b)) * sin(a)).normalized()
   st.set_uv(Vector2(t, float(k) / around))
   st.add_vertex(d * (globe.R * 1.006 + tall * pow(1.0 - t * t, 1.5)))
 for r in rings: for k in around:
  var a = r * (around + 1) + k
  for j in [a, a + around + 1, a + 1, a + 1, a + around + 1, a + around + 2]: st.add_index(j)
 st.generate_normals()
 return st.commit()

## The domes that stand on a globe now: {tile: colour of whoever keeps it, or nothing where a town hides the mast}. Only what has changed is made anew.
var key = 0
func lay(globe, domes):
 var now = hash([domes, globe.w.get_instance_id(), globe.R])
 if now == key and domes: return
 key = now
 for c in get_children(): c.queue_free()
 for i in domes:
  if i >= globe.w.tiles.size(): continue
  var v = globe.w.tiles[i].p
  var m = MeshInstance3D.new()
  m.mesh = skin(globe, v, globe.w.spacing * (REACH + 0.75))
  m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var mat = ShaderMaterial.new()
  mat.shader = shader()
  mat.render_priority = 3
  m.material_override = mat
  add_child(m)
  # A town on the same tile is the building itself.
  if domes[i] is Color: raise(globe, i, domes[i])

## The building itself: a ringed mast on a round hall.
func raise(globe, i, tone):
 var hub = Node3D.new()
 add_child(hub)
 var v = globe.w.tiles[i].p
 hub.transform = Transform3D(globe.pose(v), globe.place(i))
 hub.scale = Vector3.ONE * globe.w.spacing * globe.R * 0.95
 var steel = StandardMaterial3D.new()
 steel.albedo_color = Color("d5dde6")
 steel.metallic = 0.35
 steel.roughness = 0.36
 var trim = StandardMaterial3D.new()
 trim.albedo_color = tone
 trim.roughness = 0.5
 var lamp = StandardMaterial3D.new()
 lamp.albedo_color = Color("bff0ff")
 lamp.emission_enabled = true
 lamp.emission = Color("8fe2ff")
 lamp.emission_energy_multiplier = 0.8
 var put = func(mesh, y, mat):
  var m = MeshInstance3D.new()
  m.mesh = mesh
  m.material_override = mat
  m.position.y = y
  hub.add_child(m)
  return m
 var drum = func(low, high, h):
  var c = CylinderMesh.new()
  c.bottom_radius = low
  c.top_radius = high
  c.height = h
  c.radial_segments = 24
  return c
 var hoop = func(r, thick):
  var c = TorusMesh.new()
  c.inner_radius = r - thick
  c.outer_radius = r + thick
  return c
 put.call(drum.call(0.22, 0.2, 0.2), -0.06, steel)
 put.call(drum.call(0.17, 0.13, 0.05), 0.065, trim)
 put.call(drum.call(0.035, 0.014, 0.5), 0.33, steel)
 for e in [[0.12, 0.16], [0.09, 0.3], [0.06, 0.43]]: put.call(hoop.call(e[0], 0.008), e[1], lamp)
 for k in 6:
  var a = TAU * k / 6.0
  var vane = put.call(drum.call(0.016, 0.01, 0.13), 0.1, steel)
  vane.position += Vector3(cos(a), 0, sin(a)) * 0.17
 var ball = SphereMesh.new()
 ball.radius = 0.028
 ball.height = 0.056
 put.call(ball, 0.6, lamp)
