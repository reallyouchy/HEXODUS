extends Node3D
## Sky domes as they look from above: no roof and no wall, only air of another kind. It is deepest over the building and
## thins to nothing three tiles out, with slow clouds of its own. A domed hall at the middle holds it in place.
const REACH = 3
const HALL = 3.2
static var air

static func shader():
 if air == null:
  air = Shader.new()
  air.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;
uniform vec3 me;
uniform vec3 others[12];
uniform int near = 0;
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
 // Where two domes meet each keeps its own side, so their air is one sheet and never lies twice over the same ground.
 vec3 way = normalize(at);
 for (int k = 0; k < near; k++) if (dot(way, others[k]) > dot(way, me)) discard;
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

## The domes that stand on a globe now: {tile: whether its hall must be built here, as a town or the land itself may show it already}. Only what has changed is made anew.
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
  var close = domes.keys().filter(func(j): return j != i and j < globe.w.tiles.size() and globe.w.tiles[j].p.angle_to(v) < 2.0 * globe.w.spacing * (REACH + 0.75)).map(func(j): return globe.w.tiles[j].p)
  close.sort_custom(func(a, b): return a.dot(v) > b.dot(v))
  close = close.slice(0, 12)
  mat.set_shader_parameter("me", v)
  mat.set_shader_parameter("near", close.size())
  mat.set_shader_parameter("others", PackedVector3Array(close))
  m.material_override = mat
  add_child(m)
  # A town on the same tile is the building itself.
  if domes[i]: raise(globe, i)

## The building itself: a domed hall with its air tanks round it, in the same stone and metal as the towns.
func raise(globe, i):
 var hub = Node3D.new()
 add_child(hub)
 var v = globe.w.tiles[i].p
 hub.transform = Transform3D(globe.pose(v), globe.place(i))
 hub.scale = Vector3.ONE * globe.scape.width()
 var put = func(k, at, size):
  var m = MeshInstance3D.new()
  m.mesh = globe.scape.meshes[k]
  m.material_override = globe.scape.lone_mat
  m.position = at
  m.scale = Vector3.ONE * size
  hub.add_child(m)
 put.call("Observatory", Vector3.ZERO, HALL)
 for k in 5:
  var a = TAU * (k + 0.3) / 5.0
  put.call("Tank", Vector3(cos(a), 0, sin(a)) * 0.27, 1.4)
