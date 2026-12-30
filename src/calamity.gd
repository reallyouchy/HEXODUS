extends Node3D
## What a disaster looks like: ground that splits, water that climbs, fire that runs, things that fall from
## the sky. Each one is a small stage that plays for some seconds over the real land and clears itself away.
var g
var live = []
## Disasters that are still there when the scene is over, and stay for the whole turn. They stand at the height of their strength.
var held = []
const PEAK = 0.45
const LENGTH = {"Meteorite": 9.0, "Tornado": 11.0, "Tsunami": 9.0, "Hurricane": 10.0, "Wildfire": 10.0, "Eruption": 10.0}
const MOST = 5
## How wide, how thick and how violent each of the three grades is.
const BIG = [0.72, 1.0, 1.5]
const DENSE = [0.55, 1.0, 1.7]
const SHOCK = [0.4, 1.0, 2.1]
const FLAME = [0.8, 0.95, 1.1]
const GROUND = preload("res://art/omen.gdshader")
const BURN = preload("res://src/disasters.gd").BURN
const Motes = preload("res://src/motes.gd")
const PUFF = preload("res://art/omenpuff.gdshader")
const AIR = preload("res://art/omenair.gdshader")

static func length(kind): return LENGTH.get(kind, 8.5)
## How far off the eye stands: a greater one is watched from farther away, so that the land round it stays in sight.
static func stand_off(kind, grade):
 var far = {"Hurricane": 5.4, "Meteorite": 4.4, "Eruption": 4.6, "Tornado": 3.9, "Sandstorm": 4.2}.get(kind, 3.6)
 return far * ([0.95, 1.1, 1.45] if kind == "Hurricane" else [1.0, 1.0, 1.2] if kind in ["Meteorite", "Eruption", "Sandstorm", "Tornado"] else [1.0, 1.0, 1.0])[grade]

func clear():
 for e in live: if is_instance_valid(e.node): e.node.queue_free()
 live.clear()

## Put up what is going on in the country the player can see: water, fire, ash and drought where they lie, and every storm
## and swarm where it has got to.
func stand_by():
 for e in held: if is_instance_valid(e.node): e.node.queue_free()
 held.clear()
 if g.title or not g.sim: return
 var sim = g.sim
 var shown = sim.hazards.live.filter(func(e): return e.kind != "Ash" and (e.at in sim.p.vision or e.kind not in sim.Perils.ROVE and e.at in sim.p.seen) and g.laid(e.at) and not (e.kind == "Drought" and e.born != sim.turn))
 shown.sort_custom(func(a, b): return a.grade > b.grade)
 for e in shown.slice(0, 6 if g.quality >= 2 else 3): play({"kind": e.kind, "at": e.at, "path": [e.at] if e.kind in sim.Perils.ROVE else e.path, "grade": e.grade, "sev": e.grade + 1, "hold": true})

func _process(delta):
 # While a scene plays, what it shows is not also standing there.
 for e in held:
  e.node.visible = live.is_empty()
  if live.is_empty(): advance(e, delta)
 for e in live.duplicate():
  e.t += minf(delta, 0.1)
  var age = e.t / e.len
  if age >= 1.0:
   e.node.queue_free()
   live.erase(e)
   continue
  run(e, age, 1.0)

func advance(e, delta):
 e.t += minf(delta, 0.1)
 run(e, minf(PEAK, e.t / e.len), PEAK)
 # What stands there for the turn opens before the eye like every other cloud.
 var sky = g.clouds.mats[0]
 for k in ["focus", "clear"]:
  var v = sky.get_shader_parameter(k)
  if v != null: for m in e.airs: m.set_shader_parameter(k, v)

func run(e, age, most):
 for m in e.mats: m.set_shader_parameter("age", clampf((e.t - m.get_meta("from", 0.0)) / m.get_meta("span", e.len), 0.0, most))
 for q in e.parts:
  if q.has("on") and e.t >= q.on:
   q.node.emitting = true
   q.erase("on")
  if q.has("off") and e.t >= q.off and not e.hold:
   q.node.emitting = false
   q.erase("off")
 for f in e.steps: f.call(e.t, age)

## Play one event. `at` is the tile struck, `path` every tile it crossed.
func play(ev):
 var hold = ev.get("hold", false)
 if live.size() >= MOST and not hold or not g.w: return
 if ev.kind == "Meteorite" and ev.get("path"): ev = ev.merged({"at": ev.path[0]}, true)
 var w = g.w
 var u = g.R * w.spacing
 var tile = w.tiles[ev.at]
 var grade = clampi(ev.get("grade", ev.get("sev", 1) - 1), 0, 2)
 # A funnel, a wave and a fire line grow by their own measures; the rest grow as a whole.
 var big = BIG[grade] if ev.kind not in ["Tornado", "Tsunami", "Wildfire", "Avalanche"] else 1.0
 u *= big
 var e = {"hold": hold, "grade": grade, "big": big, "t": 0.0, "len": length(ev.kind), "node": Node3D.new(), "mats": [], "airs": [], "parts": [], "steps": [], "u": u, "at": ev.at, "n": tile.p, "sev": ev.get("sev", 1), "path": ev.get("path", [ev.at])}
 add_child(e.node)
 e.stage = Node3D.new()
 e.stage.transform = Transform3D(g.pose(tile.p), tile.p * (g.R + ground(tile.p, ev.at)))
 e.node.add_child(e.stage)
 match ev.kind:
  "Earthquake": quake(e)
  "Eruption": eruption(e)
  "Flood": flood(e)
  "Hurricane": hurricane(e)
  "Tsunami":
   if hold: flood(e)
   else: tsunami(e)
  "Drought": drought(e)
  "Wildfire": wildfire(e)
  "Blizzard": blizzard(e)
  "Tornado": tornado(e)
  "Meteorite": meteorite(e)
  "Avalanche": avalanche(e)
  "Sandstorm": sandstorm(e)
  "Locusts": locusts(e)
  "Plague": plague(e)
 (held if hold else live).append(e)

# Building blocks -----------------------------------------------------------------------------

func ground(v, near): return maxf(0.0, g.w.landscape(v, g.w.locate(v, near))[0])

func shade(e, shader, values, from = 0.0, span = 0.0):
 var m = ShaderMaterial.new()
 m.shader = shader
 for k in values: m.set_shader_parameter(k, values[k])
 m.set_shader_parameter("night", g.night_now())
 m.set_meta("from", from)
 m.set_meta("span", span if span > 0.0 else e.len - from)
 e.mats.append(m)
 if shader != GROUND: e.airs.append(m)
 return m

func body(e, parent, mesh, mat):
 var m = MeshInstance3D.new()
 m.mesh = mesh
 m.material_override = mat
 m.cast_shadow = 0
 m.extra_cull_margin = 3.0
 parent.add_child(m)
 return m

## How far inside a set of tiles a point lies: 1 well within, one half on their border, 0 beyond it. It has no steps.
func inside(q, li, has):
 var w = g.w
 var own = INF
 var other = INF
 for j in [li] + w.tiles[li].adj:
  var d = q.distance_to(w.tiles[j].p)
  if has.call(j): own = minf(own, d)
  else: other = minf(other, d)
 if own == INF: return 0.0
 return 1.0 if other == INF else clampf(0.5 + (other - own) / w.spacing * 1.6, 0.0, 1.0)

## The height of flood water at a point, eased from tile to tile.
func surface(q, levels):
 var sum = 0.0
 var share = 0.0
 for j in levels:
  var d = q.distance_to(g.w.tiles[j].p) / g.w.spacing
  var k = exp(-d * d * 5.0) + 1e-9
  sum += levels[j] * k
  share += k
 return sum / share

## A sheet laid over the land around a point, `reach` tile widths from the middle to its edge.
func drape(e, at, reach, kind, values = {}, from = 0.0, span = 0.0, cuts = 30, up = 0.01, toward = Vector3.ZERO, flat = -1.0):
 var w = g.w
 reach *= e.big
 var v = PackedVector3Array()
 var uv = PackedVector2Array()
 var uv2 = PackedVector2Array()
 var idx = PackedInt32Array()
 var z = toward.slide(at).normalized() if toward.length() > 0.001 else g.pose(at).z
 var x = z.cross(at).normalized()
 var cell = w.locate(at, e.at)
 var wet_too = kind in [2, 5, 7] and not values.has("only")
 # The tiles it may lie on, and the height of the water in each.
 var held_to = values.get("tiles", {})
 var levels = values.get("levels", {})
 # Ground that cracks is level ground: nothing of it climbs a mountain.
 var level_only = kind in [0, 1]
 var only = values.get("only", [])
 values = values.duplicate()
 for k in ["only", "tiles", "levels"]: values.erase(k)
 var tops = PackedFloat32Array()
 for a in cuts + 1:
  for b in cuts + 1:
   var p = Vector2(a, b) / cuts * 2.0 - Vector2.ONE
   var q = (at + (x * p.x + z * p.y) * reach * w.spacing).normalized()
   var top = ground(q, cell) if flat < 0.0 or level_only else flat
   if levels: top = surface(q, levels)
   tops.append(top)
   v.append(q * (g.R + top + up))
   uv.append(p * reach)
   # Fire keeps to what burns, and cracks, snow and rubble keep to dry land.
   var fits = 1.0
   if not wet_too:
    var li = w.locate(q, cell)
    var t = w.tiles[li]
    fits = float(not t.water or kind == 4 and t.bio == "Ice")
    # Ground at or below the water line (shores, lakes and river beds) is water to the eye, whatever its tile is.
    if fits > 0.0 and kind != 4 and w.landscape(q, li)[0] <= 0.004: fits = 0.0
    # What burns gives way to what does not over a stretch of ground, not along the side of a tile.
    if only: fits *= inside(q, li, func(j): return w.tiles[j].bio in only and not w.tiles[j].water)
    if level_only: fits *= inside(q, li, func(j): return w.tiles[j].kind not in ["Mountains", "Volcano"])
   if held_to: fits *= inside(q, w.locate(q, cell), func(j): return held_to.has(j))
   uv2.append(Vector2(ground(q, cell) - (top - 0.004 if levels else 0.0) if values.has("shoal") else 0.0, fits))
   if a and b: 
    var k = a * (cuts + 1) + b
    idx.append_array([k, k - 1, k - cuts - 1, k - 1, k - cuts - 2, k - cuts - 1])
 if level_only:
  # It fades as the land steepens.
  var step = 2.0 * reach * w.spacing * g.R / cuts
  for a in cuts + 1: for b in cuts + 1:
   var k = a * (cuts + 1) + b
   var rise = Vector2(tops[mini(a + 1, cuts) * (cuts + 1) + b] - tops[maxi(a - 1, 0) * (cuts + 1) + b], tops[a * (cuts + 1) + mini(b + 1, cuts)] - tops[a * (cuts + 1) + maxi(b - 1, 0)]).length() / (2.0 * step)
   uv2[k].y *= 1.0 - smoothstep(0.22, 0.5, rise)
 var arr = []
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX] = v
 arr[Mesh.ARRAY_TEX_UV] = uv
 arr[Mesh.ARRAY_TEX_UV2] = uv2
 arr[Mesh.ARRAY_INDEX] = idx
 var mesh = ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
 var mat = shade(e, GROUND, {"kind": kind, "reach": reach}.merged(values), from, span)
 mat.render_priority = 1
 body(e, e.node, mesh, mat)
 return mat

## Billows, flames, specks or lumps thrown from a point. Sizes and speeds are in tile widths.
func spray(e, parent, o):
 var u = e.u
 var fx = CPUParticles3D.new()
 fx.local_coords = o.get("local", true)
 fx.amount = maxi(2, int(o.get("n", 40) * (0.4 if e.hold else 1.0) * DENSE[e.grade] * (1.0 if g.quality >= 2 else 0.6)))
 Motes.still(fx)
 fx.lifetime = o.get("life", 2.0)
 fx.one_shot = o.get("once", false)
 fx.explosiveness = o.get("burst", 0.0)
 fx.randomness = 0.5
 fx.direction = o.get("dir", Vector3.UP)
 fx.spread = o.get("spread", 25.0)
 fx.initial_velocity_min = o.get("speed", 0.4) * u * 0.55
 fx.initial_velocity_max = o.get("speed", 0.4) * u
 fx.gravity = Vector3(0, -o.get("fall", 0.0) * u, 0) + o.get("push", Vector3.ZERO) * u
 fx.damping_min = o.get("drag", 0.0) * u
 fx.damping_max = o.get("drag", 0.0) * u
 if o.has("points"):
  fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINTS
  fx.emission_points = o.points
 elif o.has("box"):
  fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
  fx.emission_box_extents = o.box * u
 elif o.has("ring"):
  fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
  fx.emission_ring_axis = Vector3.UP
  fx.emission_ring_radius = o.ring * u
  fx.emission_ring_inner_radius = o.get("inner", o.ring * 0.6) * u
  fx.emission_ring_height = o.get("tall", 0.02) * u
 else:
  fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
  fx.emission_sphere_radius = o.get("from", 0.04) * u
 if o.has("whirl"):
  fx.orbit_velocity_min = o.whirl
  fx.orbit_velocity_max = o.whirl
 if o.has("around"):
  fx.tangential_accel_min = o.around * u * 0.7
  fx.tangential_accel_max = o.around * u
  fx.radial_accel_min = -o.around * u * 1.6
  fx.radial_accel_max = -o.around * u
 fx.scale_amount_min = o.get("size", 0.2) * 0.6
 fx.scale_amount_max = o.get("size", 0.2)
 var grow = Curve.new()
 grow.add_point(Vector2(0, o.get("start", 0.35)))
 grow.add_point(Vector2(1, o.get("end", 1.0)))
 fx.scale_amount_curve = grow
 var ramp = Gradient.new()
 var tints = o.get("tint", [Color(0.6, 0.5, 0.4, 0.8), Color(0.6, 0.5, 0.4, 0.0)])
 ramp.offsets = PackedFloat32Array(range(tints.size()).map(func(k): return float(k) / (tints.size() - 1)))
 ramp.colors = PackedColorArray(tints)
 fx.color_ramp = ramp
 if o.has("lump"):
  # Solid pieces: rock, timber, hail.
  var flat = o.lump.y < o.lump.x * 0.5 or o.lump.y > o.lump.x * 2.0
  fx.mesh = BoxMesh.new() if flat else boulder(o.lump * u)
  if flat: fx.mesh.size = o.lump * u
  fx.particle_flag_align_y = o.get("align", false)
  fx.angle_min = -180.0
  fx.angle_max = 180.0
  fx.angular_velocity_min = -400.0 if not o.get("align", false) else 0.0
  fx.angular_velocity_max = 400.0 if not o.get("align", false) else 0.0
  var mat = StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo = true
  mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if o.get("bright", false) else BaseMaterial3D.SHADING_MODE_PER_VERTEX
  if o.get("faint", false): mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  fx.material_override = mat
 else:
  var m = QuadMesh.new()
  m.size = Vector2.ONE * u
  fx.mesh = m
  var mat = ShaderMaterial.new()
  mat.shader = PUFF
  mat.set_shader_parameter("look", o.get("look", 0))
  mat.set_shader_parameter("vapor", preload("res://art/vapor.png"))
  mat.set_shader_parameter("night", g.night_now())
  # Where the ground lies under it, so that it thins out there. Nothing is read back from the picture for that: some
  # graphics cards spoil the whole picture when it is.
  mat.set_shader_parameter("foot", parent.position.length() if parent.position.length() > g.R * 0.5 else 0.0)
  mat.render_priority = o.get("order", 3)
  e.airs.append(mat)
  fx.material_override = mat
 fx.cast_shadow = 0
 fx.extra_cull_margin = 4.0
 fx.emitting = false
 fx.position = o.get("at", Vector3.ZERO)
 parent.add_child(fx)
 var q = {"node": fx, "on": o.get("on", 0.0)}
 if o.has("off"): q.off = o.off
 e.parts.append(q)
 return fx

## A broken rock, no two of its faces alike.
var rocks = {}
func boulder(size):
 if rocks.has(size): return rocks[size]
 var ball = SphereMesh.new()
 ball.radial_segments = 7
 ball.rings = 3
 ball.radius = 0.5
 ball.height = 1.0
 var arr = ball.get_mesh_arrays()
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(-1)
 for i in arr[Mesh.ARRAY_INDEX]:
  var v = arr[Mesh.ARRAY_VERTEX][i]
  var k = 0.78 + 0.5 * fposmod(sin(v.x * 41.0 + v.y * 73.0 + v.z * 19.0) * 437.5, 1.0)
  st.add_vertex(v * k * size * 1.2)
 st.generate_normals()
 rocks[size] = st.commit()
 return rocks[size]

## Firelight that falls on the land about it and flickers. It is painted on the ground and not a lamp, since every lamp
## makes the land be drawn in another way, which not all graphics cards do well.
func blaze(e, v, tint, power, reach, from = 0.0, until = 99.0):
 var mat = drape(e, v, reach, 8, {"tone": tint}, 0.0, 0.0, 14, 0.014)
 e.steps.append(func(t, _a): mat.set_shader_parameter("rise", 0.0 if t < from else power * smoothstep(from, from + 0.5, t) * (1.0 - smoothstep(until - 1.5, until, 0.0 if e.hold else t)) * (0.8 + 0.2 * sin(t * 17.0) * sin(t * 7.3))))

## A dome of cloud with a well down the middle, `wide` tile widths across.
## A turned or curtained surface, `rows` of [radius or offset, height].
func funnel_mesh(u, tall, foot, head, sides = 28, rows = 18):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for r in rows + 1:
  var h = float(r) / rows
  var rad = lerpf(foot, head, pow(h, 2.4)) + minf(foot * 0.6, 0.03) * exp(-h * 14.0)
  for s in sides + 1:
   var a = TAU * s / sides
   st.set_uv(Vector2(float(s) / sides, h))
   st.set_normal(Vector3(cos(a), 0.2, sin(a)).normalized())
   st.add_vertex(Vector3(cos(a) * rad, h * tall, sin(a) * rad) * u)
 for r in rows:
  for s in sides:
   var k = r * (sides + 1) + s
   for i in [k, k + 1, k + sides + 1, k + 1, k + sides + 2, k + sides + 1]: st.add_index(i)
 return st.commit()

func wall_mesh(u, wide, tall, bow, lean, cuts = 40, rows = 12, curl = 0.0):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for r in rows + 1:
  var h = float(r) / rows
  for s in cuts + 1:
   var x = (float(s) / cuts - 0.5) * wide
   # The face of a wave is hollow and its crest hangs forward.
   var z = lean * h + curl * (pow(h, 3.0) * 1.5 - sin(h * PI) * 0.55) - bow * x * x
   var y = h * tall if curl == 0.0 else tall * sin(h * PI * 0.56) / sin(PI * 0.5)
   st.set_uv(Vector2(float(s) / cuts, h))
   st.set_normal(Vector3(0, 0.3, 1).normalized())
   st.add_vertex(Vector3(x, y - x * x * u / (2.0 * g.R), z) * u)
 for r in rows:
  for s in cuts:
   var k = r * (cuts + 1) + s
   for i in [k, k + 1, k + cuts + 1, k + 1, k + cuts + 2, k + cuts + 1]: st.add_index(i)
 return st.commit()

## How the eye leans over the land for each kind.
static func lean(kind): return 0.82 if kind in ["Hurricane", "Flood", "Earthquake", "Drought", "Wildfire"] else 1.0

## Which way to watch from, as a heading: from the south as always, unless a mountain stands in front of what is to be seen.
## A wave is watched from the land it runs up, with the sea it comes from in sight.
func vantage(kind, spot, grade, path = []):
 var w = g.w
 var n = w.tiles[spot].p
 var east = Vector3.UP.cross(n).normalized()
 var north = n.cross(east).normalized()
 var tilt = lean(kind)
 var far = stand_off(kind, grade)
 var base = n * (g.R + ground(n, spot))
 var out = Vector3.ZERO
 if kind == "Tsunami":
  var mid = epicentre({"at": spot, "n": n})
  if mid != null: out = (mid - n).slide(n).normalized()
 var best = 0.0
 var least = INF
 for k in 24:
  var h = wrapf(k * TAU / 24.0, -PI, PI)
  if out == Vector3.ZERO and absf(h) > (3.2 if kind == "Tornado" else 1.2): continue
  var back = east * sin(h) - north * cos(h)
  var hidden = 0.0
  for s in range(1, 14):
   var q = base + (back * sin(tilt) + n * cos(tilt)) * far * s / 13.0
   hidden += maxf(0.0, ground(q.normalized(), spot) + 0.12 - (q.length() - g.R))
  # Nothing that travels should run into the eye.
  if kind == "Tornado": for i in path: hidden += 0.3 * maxf(0.0, 3.4 - (base + (back * sin(tilt) + n * cos(tilt)) * far).distance_to(w.tiles[i].p * g.R))
  # The country behind counts too: what the wave comes over.
  if out != Vector3.ZERO: for s in range(1, 7): hidden += 0.5 * maxf(0.0, ground((n - back * 0.03 * s).normalized(), spot) - 0.2)
  var cost = hidden * 4.0 + absf(h) * 0.12 + (1.0 + out.dot(back)) * 0.7 * float(out != Vector3.ZERO)
  if cost < least - 0.001:
   least = cost
   best = h
 return best

## The way the open sea lies from a tile, or any way at all.
func seaward(i):
 var w = g.w
 var out = Vector3.ZERO
 for a in w.tiles[i].adj: if w.tiles[a].water: out += w.tiles[a].p - w.tiles[i].p
 out = out.slide(w.tiles[i].p)
 return out.normalized() if out.length() > 0.01 else g.pose(w.tiles[i].p).x

## Stand a node on the land, facing along `way`.
func stand(node, v, way, near, up = 0.0):
 var z = way.slide(v).normalized()
 node.transform = Transform3D(Basis(v.cross(z).normalized(), v, z), v * (g.R + ground(v, near) + up))

func tremble(e, much, from = 0.0, over = 3.0):
 if e.hold: return
 much *= SHOCK[e.grade]
 e.steps.append(func(t, a): if t >= from: g.shake = maxf(g.shake, much * exp(-(t - from) / over * 2.0) * (1.0 - smoothstep(0.7, 0.92, a))))

func rain(e, n, slant, from = 0.0):
 spray(e, e.stage, {"n": n, "life": 0.55, "box": Vector3(1.5, 0.05, 1.5), "at": Vector3(0, 0.95 * e.u, 0), "dir": Vector3(slant, -1, 0), "spread": 2.0, "speed": 2.6, "lump": Vector3(0.0035, 0.075, 0.0035), "align": true, "faint": true, "bright": true, "size": 1.0, "start": 1.0, "tint": [Color(0.75, 0.83, 0.92, 0.5), Color(0.75, 0.83, 0.92, 0.35)], "on": from, "off": e.len - 1.4})

const DUST = Color(0.62, 0.53, 0.41)
func soil(i, k = 1.0):
 var c = g.w.landscape(g.w.tiles[i].p, i)[1]
 return Color(c.r, c.g, c.b).lerp(DUST, 0.65) * k

static func fade(c, a): return Color(c.r, c.g, c.b, a)

# The disasters -------------------------------------------------------------------------------

func quake(e):
 var tone = soil(e.at)
 drape(e, e.n, 1.15, 0, {"tone": tone}, 0.3, 0.0, 44, 0.006)
 # The great ones open more ground, burst their gas mains and send a ripple out through the land.
 if e.grade == 2: for k in 2: drape(e, e.n, 2.0, 5, {"tone": tone.lightened(0.2)}, 0.3 + 0.7 * k, 2.6, 34, 0.016)
 if e.grade == 2:
  for k in 4:
   var fire = Vector3(sin(k * 2.2) * 0.42, 0.02, cos(k * 2.2) * 0.42) * e.u
   if g.w.tiles[g.w.locate((e.n * g.R + g.pose(e.n) * fire).normalized(), e.at)].water: continue
   spray(e, e.stage, {"n": 14, "life": 0.7, "look": 1, "from": 0.05, "speed": 0.25, "spread": 14.0, "size": 0.24, "start": 0.8, "end": 0.2, "at": fire, "tint": [Color(1, 0.8, 0.35, 0.9), Color(1, 0.3, 0.05, 0.0)], "on": 1.6 + 0.4 * k})
   spray(e, e.stage, {"n": 10, "life": 2.8, "from": 0.05, "speed": 0.35, "spread": 12.0, "size": 0.5, "start": 0.3, "at": fire, "tint": [Color(0.2, 0.18, 0.17, 0.7), Color(0.25, 0.23, 0.22, 0.0)], "on": 1.8 + 0.4 * k})
 for k in 3 + 2 * e.grade:
  var a = k * 2.4
  var r = 0.15 + 0.095 * (k % 6)
  var v = (e.n + (g.pose(e.n).x * cos(a) + g.pose(e.n).z * sin(a)) * r * g.w.spacing).normalized()
  if g.w.tiles[g.w.locate(v, e.at)].water: continue
  var spot = Node3D.new()
  e.node.add_child(spot)
  stand(spot, v, g.pose(e.n).z, e.at)
  spray(e, spot, {"n": 7, "life": 2.6, "speed": 0.2, "spread": 40.0, "size": 0.22, "from": 0.07, "drag": 0.06, "tint": [fade(tone, 0.0), fade(tone, 0.4), fade(tone.lightened(0.15), 0.0)], "on": 0.35 + k * 0.13, "off": 3.8})
  if k % 2 == 0: spray(e, spot, {"n": 6, "life": 0.9, "once": true, "burst": 0.9, "speed": 0.5, "fall": 1.6, "spread": 35.0, "lump": Vector3(0.015, 0.012, 0.014), "size": 1.0, "start": 1.0, "tint": [tone.darkened(0.45), tone.darkened(0.45)], "on": 0.4 + k * 0.12})
 tremble(e, 0.9, 0.2, 4.5)

func eruption(e):
 var ash = Color(0.17, 0.155, 0.15)
 var top = Vector3(0, 0.02 * e.u, 0)
 for i in [e.at] + g.w.tiles[e.at].adj: if g.w.tiles[i].kind == "Volcano":
  stand(e.stage, g.w.tiles[i].p, g.pose(e.n).z, i)
  break
 # A column of ash climbs, spreads, and snows out over the country round it.
 spray(e, e.stage, {"n": 90, "life": 4.2, "speed": 0.85, "spread": 9.0, "drag": 0.13, "size": 1.0, "start": 0.16, "from": 0.05, "at": top, "push": Vector3(0.05, 0, 0.02), "tint": [Color(0.95, 0.4, 0.1, 0.95), fade(ash, 0.97), fade(ash.lightened(0.14), 0.85), fade(ash.lightened(0.25), 0.0)], "off": 7.0})
 spray(e, e.stage, {"n": 34, "life": 3.6, "speed": 0.55, "spread": 90.0, "ring": 0.12, "drag": 0.12, "size": 0.55, "fall": 0.05, "at": top, "tint": [fade(ash.lightened(0.1), 0.9), fade(ash.lightened(0.2), 0.0)], "on": 0.6, "off": 5.0, "dir": Vector3(1, 0.05, 0)})
 spray(e, e.stage, {"n": 60, "life": 1.5, "speed": 1.15, "spread": 24.0, "fall": 1.25, "look": 3, "size": 0.09, "start": 1.0, "end": 0.4, "at": top, "tint": [Color(1, 0.85, 0.45, 1), Color(1, 0.35, 0.05, 1), Color(0.5, 0.06, 0.02, 0)], "off": 7.5, "order": 5})
 spray(e, e.stage, {"n": 26, "life": 1.9, "speed": 1.35, "spread": 34.0, "fall": 1.35, "lump": Vector3(0.03, 0.026, 0.028), "bright": true, "size": 1.0, "start": 1.0, "at": top, "tint": [Color(1, 0.6, 0.2), Color(0.6, 0.12, 0.04), Color(0.1, 0.06, 0.05)], "off": 7.0})
 spray(e, e.stage, {"n": 110, "life": 3.2, "box": Vector3(1.2, 0.02, 1.2), "dir": Vector3.DOWN, "speed": 0.35, "spread": 12.0, "size": 0.022, "start": 1.0, "at": Vector3(0, 1.0 * e.u, 0), "tint": [Color(0.4, 0.39, 0.38, 0.0), Color(0.42, 0.41, 0.4, 0.9), Color(0.42, 0.41, 0.4, 0.0)], "on": 2.0, "off": 7.6})
 # In the greatest the column falls back on itself and glowing cloud runs down every side.
 if e.grade == 2:
  for k in 3: drape(e, e.n, 1.3 + 0.35 * k, 5, {"tone": ash.lightened(0.25)}, 1.6 + 1.1 * k, 2.4, 34, 0.02)
  spray(e, e.stage, {"n": 60, "life": 2.6, "ring": 0.16, "dir": Vector3.UP, "spread": 88.0, "speed": 0.8, "drag": 0.2, "fall": 0.2, "size": 0.55, "start": 0.35, "at": top, "tint": [Color(0.9, 0.4, 0.15, 0.9), fade(ash.lightened(0.15), 0.85), fade(ash.lightened(0.25), 0.0)], "on": 1.6})
 blaze(e, e.n, Color(1.0, 0.45, 0.15), 0.55, 1.3, 0.1, 8.5)
 tremble(e, 1.1, 0.0, 6.0)

## A wave runs up the low ground behind a shore, so its water stands higher there than the sea.
static func drowned(h): return clampf(h - 0.015, 0.004, 0.13)

func flood(e):
 var w = g.w
 var tile = w.tiles[e.at]
 var sea = tile.river < 0 and not w.riverside(tile)
 # The water stands in the tiles it has reached and in no others, at the height of the river there.
 var wet = {}
 var levels = {}
 var far = 0.0
 var low = INF
 for i in e.path:
  var t = w.tiles[i]
  if t.water: continue
  wet[i] = true
  far = maxf(far, t.p.distance_to(e.n) / w.spacing)
  var h = ground(t.p, i)
  if sea: h = drowned(h)
  elif t.river >= 0: h = minf(h, ground(w.river_at(i, 0.25)[0], i) + 0.012)
  else:
   for a in t.adj: if w.tiles[a].get("navigable", false) and not w.tiles[a].water: h = minf(h, ground(w.river_at(a, 0.25)[0], a) + 0.02)
  levels[i] = h
  low = minf(low, h) if i != e.at else h
 if wet.is_empty(): return
 if sea: for i in e.path: for a in w.tiles[i].adj: if w.tiles[a].water:
  wet[a] = true
  levels[a] = 0.004
 far += 0.75
 var high = 0.03 + 0.036 * e.grade
 var mat = drape(e, e.n, far / e.big, 2, {"tone": Color(0.30, 0.25, 0.17) if not sea else Color(0.16, 0.34, 0.37), "tiles": wet, "levels": levels, "whole": 1.0}, 0.4, 0.0, clampi(int(far * 16.0), 26, 72), -0.01)
 e.steps.append(func(_t, age): mat.set_shader_parameter("rise", high * smoothstep(0.03, 0.42, age) * (1.0 - 0.8 * smoothstep(0.72, 1.0, age))))
 if not e.hold: rain(e, 260, 0.15)
 if not e.hold: clouds_over(e, Color(0.44, 0.47, 0.51).darkened(0.2 * e.grade), 16)
 # Timber and thatch turn over in the current.
 spray(e, e.stage, {"n": 12, "life": 3.4, "box": Vector3(0.3, 0.0, 0.2), "dir": Vector3(1, 0, 0.35), "speed": 0.12, "spread": 12.0, "lump": Vector3(0.05, 0.01, 0.014), "size": 1.0, "start": 1.0, "at": Vector3(0, (low if low < INF else 0.0) - ground(tile.p, e.at) + high * 0.8, 0), "tint": [Color(0.33, 0.24, 0.15), Color(0.4, 0.3, 0.18)], "on": 2.8, "off": 6.0})

## Heavy cloud round the place that is struck, and not over it, where it would hide everything.
func clouds_over(e, tone, n):
 spray(e, e.stage, {"n": n, "life": 4.0, "ring": 2.0 / e.big, "inner": 1.25 / e.big, "at": Vector3(0, 1.05 * e.u / e.big, 0), "speed": 0.07, "spread": 180.0, "size": 1.1 / sqrt(e.big), "start": 0.7, "tint": [fade(tone, 0.0), fade(tone, 0.7), fade(tone, 0.0)], "off": e.len - 2.6, "order": 4})

func hurricane(e):
 # A small eye of clear sky in the middle, a standing wall of cloud all round it, and a roof that falls away in arms.
 # It hangs where thunderheads and rain cloud do, clear of the hills.
 var lie = maxf(0.44, ground(e.n, e.at) + 0.2)
 # Thunderheads stand about 0.8 above their base. The storm is wider than they are, and grows toward their height as far as its eye can still be seen from above.
 var tall = clampf(0.8 / (0.36 * e.u), 1.0, 1.65)
 var mat = lathe(e, 0, e.n, {"seed": 3.0, "lie": lie, "lofty": tall})
 mat.render_priority = 3
 # Over that body stand the same balls of vapour that every other cloud is made of.
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_custom_data = true
 mm.mesh = coil(e.u / g.R * 0.5, tall)
 mm.instance_count = 1
 mm.set_instance_transform(0, Transform3D())
 var node = MultiMeshInstance3D.new()
 node.multimesh = mm
 node.cast_shadow = 0
 node.custom_aabb = AABB(Vector3.ONE * -4.0, Vector3.ONE * 8.0)
 var air = ShaderMaterial.new()
 air.shader = preload("res://art/clouds.gdshader")
 air.set_shader_parameter("vapor", preload("res://art/vapor.png"))
 air.set_shader_parameter("clear", 0.0)
 air.set_shader_parameter("curve", e.u / g.R * 0.5)
 air.render_priority = 4
 if e.hold: e.airs.append(air)
 node.material_override = air
 e.node.add_child(node)
 var way = g.pose(e.n)
 var sky = g.clouds.mats[0]
 var wind = func(t):
  var spin = 0.45 * t
  node.transform = Transform3D(way * Basis(Vector3.UP, spin) * Basis.from_scale(Vector3.ONE * e.u), e.n * (g.R + lie))
  mm.set_instance_custom_data(0, Color(0.16, 0.37, smoothstep(0.0, 1.3, t) * (1.0 - smoothstep(8.4, 9.9, 0.0 if e.hold else t)), 0.0))
  mat.set_shader_parameter("turn", spin)
  for k in ["night", "golden", "sun_dir", "flash"]:
   var v = sky.get_shader_parameter(k)
   if v != null: air.set_shader_parameter(k, v)
  var gold = sky.get_shader_parameter("golden")
  if gold != null: mat.set_shader_parameter("golden", gold)
 e.steps.append(func(t, _a): wind.call(t))
 wind.call(0.0)
 drape(e, e.n, 2.9, 7, {"tone": Color(0.03, 0.05, 0.09)}, 0.0, 0.0, 18, 0.02)
 rain(e, 260, 0.95, 0.6)
 # Leaves and roof tiles go round the foot of the wall, and spray is torn off the ground.
 spray(e, e.stage, {"n": 60, "life": 1.3, "ring": 0.6, "inner": 0.25, "tall": 0.2, "dir": Vector3(0, 1, 0), "speed": 0.2, "whirl": 0.0, "around": 1.9, "lump": Vector3(0.026, 0.007, 0.012), "size": 1.0, "start": 1.0, "at": Vector3(0, 0.14 * e.u, 0), "tint": [Color(0.4, 0.33, 0.22), Color(0.3, 0.38, 0.2)], "on": 1.0, "off": 8.4})
 spray(e, e.stage, {"n": 48, "life": 1.6, "ring": 0.6, "inner": 0.25, "around": 1.5, "speed": 0.1, "size": 0.36, "at": Vector3(0, 0.07 * e.u, 0), "tint": [Color(0.8, 0.86, 0.92, 0.0), Color(0.82, 0.88, 0.94, 0.5), Color(0.85, 0.9, 0.95, 0.0)], "on": 0.8, "off": 8.4})
 # Tornadoes spin out of the wall of the strongest.
 for k in 4 if e.grade == 2 else 0:
  var whirl = Node3D.new()
  e.node.add_child(whirl)
  var gale = shade(e, AIR, {"part": 0, "tone": Color(0.4, 0.42, 0.45), "seed": 3.0 * k})
  gale.render_priority = 3
  body(e, whirl, funnel_mesh(e.u, 0.3, 0.012, 0.08, 16, 12), gale)
  e.steps.append(func(t, _a):
   var a = t * 0.45 + k * TAU / 4.0
   var v = (e.n + (g.pose(e.n).x * cos(a) - g.pose(e.n).z * sin(a)) * 0.62 * e.big * g.w.spacing).normalized()
   stand(whirl, v, g.pose(e.n).z, e.at))
 tremble(e, 0.3, 0.5, 9.0)

## The heads of a cyclone, in tile widths: a ring of towers round the eye, a crowded shield, and arms that thin into tufts.
const GOLDEN = 2.399963
var coiled = {}
func coil(bend, tall = 1.0):
 var key = [snappedf(bend, 0.0001), snappedf(tall, 0.01)]
 if coiled.has(key): return coiled[key]
 var rng = RandomNumberGenerator.new()
 rng.seed = 41
 var puffs = []
 for k in 34:
  var a = k * TAU / 34.0
  var r = rng.randf_range(0.07, 0.095)
  puffs.append([Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.42, 0.48) + Vector3(0, rng.randf_range(0.24, 0.3), 0), Vector3(r, r, r), 0.55 + 0.45 * rng.randf()])
 # Shaded heads climb the inside of the ring, so the eye has depth.
 for k in 44:
  var a = k * GOLDEN
  var f = k / 43.0
  puffs.append([Vector3(cos(a), 0, sin(a)) * lerpf(0.43, 0.41, f) + Vector3(0, lerpf(0.06, 0.2, f), 0), Vector3.ONE * rng.randf_range(0.06, 0.085), 0.1 + 0.45 * f])
 while puffs.size() < 600:
  var q = 0.5 + 2.12 * pow(rng.randf(), 0.9)
  var a = rng.randf() * TAU
  var arm = 0.5 + 0.5 * sin(2.0 * a + 6.4 * log(q + 0.12))
  var thick = 1.0 - smoothstep(0.45, 1.1, q)
  # Most heads stand along the arms; between them the sky shows.
  if rng.randf() > maxf(thick, smoothstep(0.55, 0.95, arm) * (1.0 - smoothstep(1.6, 2.6, q))): continue
  # Bands of the shield: bright crests that curl in to the eye, with blue shade in the furrows between them.
  var band = 0.5 + 0.5 * sin(3.0 * a + 9.6 * log(q + 0.12) + 0.8)
  band = lerpf(arm, band, thick)
  if band < 0.42 and rng.randf() < 0.8: continue
  var r = lerpf(0.13, 0.055, smoothstep(0.6, 2.6, q)) * rng.randf_range(0.65, 1.3) * lerpf(0.75, 1.0, arm)
  var y = lerpf(0.27, 0.12, smoothstep(0.3, 2.4, q)) + 0.1 * (band - 0.5) + 0.02 * rng.randf()
  puffs.append([Vector3(cos(a) * q, y, sin(a) * q), Vector3(r * 1.1, r * 0.75, r), clampf(smoothstep(0.1, 0.9, band) + rng.randf_range(-0.15, 0.15), 0.0, 1.0)])
 # Stretched to the height of the other clouds, with more heads stacked in the wall to fill it.
 if tall > 1.2:
  for p in puffs.duplicate():
   var q = Vector2(p[0].x, p[0].z).length()
   if q > 1.7 or q < 0.4: continue
   for k in 1 if q > 0.9 else 2: puffs.append([p[0] * Vector3(1.0 + rng.randf_range(-0.03, 0.05), rng.randf_range(0.35, 0.8), 1.0 + rng.randf_range(-0.03, 0.05)), p[1] * 1.1, p[2] * rng.randf_range(0.3, 0.75)])
  for p in puffs:
   p[0].y *= tall
   # The furrows between the bands lie deeper, and the wall leans back from the eye.
   var q = Vector2(p[0].x, p[0].z).length()
   p[0].y -= 0.1 * tall * (1.0 - p[2]) * smoothstep(0.55, 0.8, q)
   var lean = 1.0 + 0.3 * smoothstep(0.7, 0.4, q) * p[0].y
   p[0].x *= lean
   p[0].z *= lean
   p[1].y *= lerpf(1.0, tall, 0.45)
 puffs.sort_custom(func(a, b): return a[0].y < b[0].y)
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for p in puffs:
  var flat = Vector2(p[0].x, p[0].z).length()
  var at = p[0] - Vector3(0, bend * flat * flat, 0)
  var out = (Vector3(p[0].x, 0, p[0].z).normalized() * 0.55 + Vector3(0, lerpf(-0.5, 0.8, p[2]), 0)).normalized()
  for c in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]:
   st.set_normal(out)
   st.set_color(Color(0.0, p[2] * 0.95 - 0.2, fposmod(p[0].x * 7.3 + p[0].z * 13.7, 1.0), 1.0))
   st.set_uv(Vector2(c[0], c[1]))
   st.set_uv2(Vector2((p[1].x + p[1].z) * 0.5, p[1].y))
   st.add_vertex(at)
 coiled[key] = st.commit()
 return coiled[key]

## A surface that runs all the way round a point on the globe. The shader gives it its shape.
const LATHE = preload("res://art/cyclone.gdshader")
var turned
## The same shader for vapour: it hides nothing behind it, so the heads of the storm are not cut along its edge.
var airy
func lathe(e, part, at, values, from = 0.0, span = 0.0):
 if not turned:
  var st = SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  for q in 61: for s in 181:
   st.set_uv(Vector2(s / 180.0, q / 60.0))
   st.add_vertex(Vector3(s, q, 0) * 0.01)
  for q in 60: for s in 180:
   var k = q * 181 + s
   for i in [k, k + 1, k + 181, k + 1, k + 182, k + 181]: st.add_index(i)
  turned = st.commit()
 if part == 0 and airy == null:
  airy = Shader.new()
  airy.code = LATHE.code.replace("depth_draw_always", "depth_draw_never")
 var way = g.pose(at)
 var mat = shade(e, airy if part == 0 else LATHE, {"part": part, "up_": at, "ax": way.x, "az": way.z, "ball": g.R, "tile": e.u}.merged(values), from, span)
 var m = body(e, e.node, turned, mat)
 m.custom_aabb = AABB(Vector3.ONE * -g.R * 1.3, Vector3.ONE * g.R * 2.6)
 return mat

## Open water a little way off the struck shore, where the sea floor gave way.
func epicentre(e):
 var w = g.w
 var best = -1
 var most = -INF
 for i in w.patch(e.at, 3):
  var t = w.tiles[i]
  if not t.water or t.kind == "Lake": continue
  var off = t.p.distance_to(e.n) / w.spacing
  var score = t.adj.filter(func(a): return w.tiles[a].water).size() - 2.2 * absf(off - 1.9)
  if score > most:
   most = score
   best = i
 return w.tiles[best].p if best >= 0 else null

func tsunami(e):
 var mid = epicentre(e)
 # Away from the open sea there is no wave to draw, only the water it leaves.
 if mid == null: return flood(e)
 var off = mid.distance_to(e.n) / g.w.spacing
 # The wave runs to every shore that it drowned, and a little past them.
 var wet = {}
 var far = off + 1.25
 for i in e.path:
  if g.w.tiles[i].water: continue
  wet[i] = true
  far = maxf(far, mid.distance_to(g.w.tiles[i].p) / g.w.spacing + 0.7)
 var tall = 0.075 + 0.07 * e.grade
 var node = Node3D.new()
 e.node.add_child(node)
 stand(node, mid, (e.n - mid), e.at)
 # The sea heaves up over the break, and falls back into a ring that runs out to every shore at once.
 for k in 2: drape(e, mid, far, 5, {"tone": Color(0.82, 0.93, 0.95)}, 0.3 + 0.8 * k, 4.6, 40, 0.012, Vector3.ZERO, 0.004)
 spray(e, node, {"n": 50, "life": 1.5, "ring": 0.3, "inner": 0.02, "dir": Vector3(0, 1, 0), "speed": 0.75, "fall": 0.9, "spread": 34.0, "size": 0.26, "tint": [Color(0.95, 0.98, 1, 0.85), Color(0.9, 0.96, 1, 0.0)], "on": 0.1, "off": 1.0, "order": 5})
 # How far off the shore lies in every direction, and how far inland the ground is low enough to drown.
 var home = ground(e.n, e.at)
 var level = clampf(home + 0.01 + 0.035 * e.grade, 0.03, 0.17)
 var frame_ = g.pose(mid)
 var img = Image.create(128, 1, false, Image.FORMAT_RGF)
 var shore = []
 var cell = g.w.locate(mid, e.at)
 for k in 128:
  var a = TAU * k / 128.0
  var way = frame_.x * cos(a) + frame_.z * sin(a)
  var hit = far
  var stop = far
  for s in range(4, 41):
   var r = far * s / 40.0
   var h = ground((mid + way * r * g.w.spacing).normalized(), cell)
   if hit == far and h > 0.004: hit = r
   if h > level:
    stop = r
    break
  shore.append(minf(hit, stop))
  img.set_pixel(k, 0, Color(minf(hit, stop) / far, minf(stop, minf(hit, stop) + 0.6) / far, 0))
 var mat = lathe(e, 1, mid, {"seed": 2.0, "coast": ImageTexture.create_from_image(img), "far": far}, 0.0, 6.2)
 mat.render_priority = 3
 var run = func(t): return clampf((t - 0.5) / 5.0, 0.0, 1.0)
 e.steps.append(func(t, _a):
  var x = run.call(t)
  mat.set_shader_parameter("ring", far * (0.75 * x + 0.25 * x * x))
  mat.set_shader_parameter("tall", tall * (0.35 + 0.65 * smoothstep(0.15, 0.6, x)) * smoothstep(0.0, 0.5, t) * (1.0 - 0.75 * smoothstep(0.8, 1.0, x))))
 # Foam blows off the crest all the way round.
 for k in 14:
  var spot = Node3D.new()
  e.node.add_child(spot)
  spray(e, spot, {"n": 12, "life": 0.9, "box": Vector3(0.3, 0.02, 0.03), "at": Vector3(0, tall * 0.85, 0.05) * e.u, "dir": Vector3(0, 1, 0.8), "speed": 0.2, "fall": 0.7, "spread": 32.0, "size": 0.09, "tint": [Color(0.95, 0.98, 1, 0.85), Color(0.9, 0.96, 1, 0.0)], "on": 1.5, "off": 5.0, "order": 5})
  var turn = k * TAU / 14.0
  var way = frame_.x * cos(turn) + frame_.z * sin(turn)
  var edge = shore[int(k * 128 / 14.0)]
  e.steps.append(func(t, _a):
   var x = run.call(t)
   var v = (mid + way * minf(edge, far * (0.75 * x + 0.25 * x * x)) * g.w.spacing).normalized()
   var z = way.slide(v).normalized()
   spot.transform = Transform3D(Basis(v.cross(z).normalized(), v, z), v * g.R))
 # Then the sea stands over the lowlands, white where it meets the slopes,, and drains back the way it came.
 var levels = {}
 for i in wet.keys():
  levels[i] = drowned(ground(g.w.tiles[i].p, i))
  for a in g.w.tiles[i].adj: if g.w.tiles[a].water:
   wet[a] = true
   levels[a] = 0.004
 var sheet = drape(e, mid, far, 2, {"tone": Color(0.16, 0.36, 0.38), "lie": 0.004, "shoal": 1.0, "tiles": wet, "levels": levels, "whole": 1.0}, 2.6, 0.0, clampi(int(far * 16.0), 40, 80), 0.0, Vector3.ZERO, 0.004)
 e.steps.append(func(t, _a): sheet.set_shader_parameter("rise", level * smoothstep(2.8, 4.9, t) * (1.0 - smoothstep(6.4, 8.8, t))))
 spray(e, e.stage, {"n": 24, "life": 2.6, "box": Vector3(0.5, 0.0, 0.5), "dir": g.pose(e.n).inverse() * (mid - e.n).slide(e.n).normalized(), "speed": 0.2, "spread": 16.0, "lump": Vector3(0.05, 0.01, 0.014), "size": 1.0, "start": 1.0, "at": Vector3(0, 0.04, 0), "tint": [Color(0.36, 0.27, 0.17), Color(0.36, 0.27, 0.17)], "on": 5.0, "off": 6.8})
 tremble(e, 0.7, 2.6, 4.0)

func drought(e):
 # The cracked ground is the parched tiles themselves, and only where they are level.
 var dry = {}
 for i in e.path: if g.w.tiles[i].kind == "Plains": dry[i] = true
 if dry: drape(e, e.n, (1.7 if e.path.size() < 8 else 2.7) / e.big, 1, {"tiles": dry}, 0.0, 0.0, 44, 0.007)
 for k in 2 + 2 * e.grade:
  # Dust devils wander over the cracked ground.
  var devil = Node3D.new()
  e.node.add_child(devil)
  var mat = shade(e, AIR, {"part": 0, "tone": Color(0.76, 0.62, 0.42), "seed": k * 3.0})
  mat.render_priority = 3
  body(e, devil, funnel_mesh(e.u, 0.42 + 0.1 * k, 0.012, 0.06, 16, 12), mat)
  spray(e, devil, {"n": 14, "life": 1.0, "ring": 0.05, "around": 0.4, "speed": 0.12, "size": 0.14, "tint": [fade(DUST, 0.0), fade(DUST, 0.6), fade(DUST, 0.0)], "off": 7.0})
  var a0 = k * 2.1
  e.steps.append(func(t, _a):
   var way = g.pose(e.n).x * cos(a0 + t * 0.22) + g.pose(e.n).z * sin(a0 + t * 0.31)
   stand(devil, (e.n + way * (0.3 + 0.55 * k / (2.0 + 2.0 * e.grade)) * e.big * g.w.spacing).normalized(), way, e.at))
 spray(e, e.stage, {"n": 34, "life": 3.0, "box": Vector3(1.0, 0.01, 1.0), "dir": Vector3(1, 0.12, 0.2), "speed": 0.2, "spread": 14.0, "size": 0.5, "tint": [Color(0.85, 0.72, 0.5, 0.0), Color(0.85, 0.72, 0.5, 0.3), Color(0.85, 0.72, 0.5, 0.0)], "off": 6.4})

func wildfire(e):
 var smoke = Color(0.36, 0.34, 0.325)
 # A greater fire burns more tiles, and each of them no more fiercely.
 var few = 1.0 / DENSE[e.grade]
 var k = 0
 var flame = FLAME[e.grade]
 # Fire in country nobody has seen stays under its cloud.
 for i in e.path.filter(func(i): return g.knows(i)).slice(0, 9 if g.quality >= 2 else 6):
  var t0 = 0.55 * k
  k += 1
  var p = g.w.tiles[i].p
  drape(e, p, 0.72, 3, {"only": BURN, "tone": Color(0.1, 0.085, 0.07), "thin": 0.6}, t0, maxf(3.0, e.len - t0), 16, 0.012)
  var spot = Node3D.new()
  e.node.add_child(spot)
  stand(spot, p, g.pose(p).z, i)
  # Flames stand on burning ground alone, at its own height: none over the water or past the edge of a cliff.
  var fuel = PackedVector3Array()
  var back = spot.transform.affine_inverse()
  for j in 90:
   var q = (p + (g.pose(p).x * cos(j * 2.4) + g.pose(p).z * sin(j * 2.4)) * sqrt(j / 90.0) * 0.5 * g.w.spacing).normalized()
   if g.w.tiles[g.w.locate(q, i)].bio in BURN and not g.w.tiles[g.w.locate(q, i)].water: fuel.append(back * (q * (g.R + ground(q, i))))
  if fuel.is_empty(): continue
  if k < 5: blaze(e, p, Color(1.0, 0.48, 0.16), 0.3, 0.7, t0, minf(e.len, t0 + 7.0))
  spray(e, spot, {"n": 26 * few, "life": 0.75, "look": 1, "points": fuel, "speed": 0.1, "spread": 16.0, "size": 0.15 * flame, "start": 0.8, "end": 0.25, "at": Vector3(0, 0.03 * e.u, 0), "tint": [Color(1, 1, 1, 1), Color(1, 1, 1, 0.6)], "on": t0 + 0.3, "off": minf(8.2, t0 + 4.8), "order": 5})
  spray(e, spot, {"n": 12 * few, "life": 3.4, "box": Vector3(0.25, 0.0, 0.25), "speed": 0.2 * flame, "spread": 12.0, "push": Vector3(0.07, 0, 0.03), "size": 0.34 * flame, "start": 0.25, "at": Vector3(0, 0.07 * e.u, 0), "tint": [Color(0.55, 0.35, 0.2, 0.15), fade(smoke, 0.34), fade(smoke.lightened(0.2), 0.0)], "on": t0 + 0.4, "off": 7.2})
  spray(e, spot, {"n": 10 * few, "life": 1.8, "look": 3, "box": Vector3(0.3, 0.0, 0.3), "speed": 0.3, "spread": 25.0, "push": Vector3(0.1, 0, 0), "size": 0.03, "start": 1.0, "tint": [Color(1, 0.7, 0.25, 1), Color(1, 0.25, 0.05, 0)], "on": t0 + 0.5, "off": 8.0, "order": 6})

func blizzard(e):
 drape(e, e.n, 1.6, 4, {}, 0.0, 0.0, 48, 0.016)
 spray(e, e.stage, {"n": 420, "life": 1.1, "box": Vector3(1.4, 0.5, 1.2), "at": Vector3(-0.5, 0.45, 0) * e.u, "dir": Vector3(1, -0.3, 0.2), "speed": 1.5, "spread": 7.0, "look": 3, "size": 0.034, "start": 1.0, "tint": [Color(1, 1, 1, 0.9), Color(0.95, 0.98, 1, 0.8)], "off": 7.0, "order": 6})
 spray(e, e.stage, {"n": 30, "life": 2.2, "box": Vector3(1.3, 0.12, 1.2), "at": Vector3(-0.6, 0.16, 0) * e.u, "dir": Vector3(1, 0, 0.2), "speed": 0.85, "spread": 6.0, "size": 0.85, "start": 0.7, "tint": [Color(0.9, 0.94, 0.99, 0.0), Color(0.9, 0.94, 0.99, 0.5), Color(0.92, 0.95, 1, 0.0)], "off": 6.4})
 clouds_over(e, Color(0.62, 0.67, 0.74), 14)

const FOOT = [0.014, 0.05, 0.19]
const HEAD = [0.13, 0.31, 0.6]
func tornado(e):
 var storm = Node3D.new()
 e.node.add_child(storm)
 var points = e.path.map(func(i): return g.w.tiles[i].p)
 # One that holds its place for the turn only sways about it.
 if e.hold: points = [e.n, (e.n + g.pose(e.n).x * 0.1 * g.w.spacing).normalized()]
 if points.size() < 2: points.append((e.n + g.pose(e.n).x * g.w.spacing).normalized())
 var tone = Color(0.36, 0.35, 0.35)
 var dirt = soil(e.at, 0.8)
 # A thin rope for EF1, a cone for EF3 and a wedge wider than it is tall for EF5.
 var foot = FOOT[e.grade]
 var head = HEAD[e.grade]
 tone = [tone.lightened(0.18), tone, tone.darkened(0.4)][e.grade]
 # Smaller vortices circle inside the most violent.
 for k in 4 if e.grade == 2 else 0:
  var child = Node3D.new()
  storm.add_child(child)
  var mat = shade(e, AIR, {"part": 0, "tone": tone.lightened(0.18), "seed": 7.0 + k})
  mat.render_priority = 5
  body(e, child, funnel_mesh(e.u, 0.42, 0.014, 0.05, 14, 12), mat)
  var a0 = k * TAU / 4.0
  e.steps.append(func(t, _a): child.position = Vector3(sin(a0 + t * 3.4), 0.0, cos(a0 + t * 3.4)) * (foot + 0.07) * e.u)
 for k in 2:
  var mat = shade(e, AIR, {"part": 0, "tone": tone.lightened(0.12 * k), "seed": 4.0 * k})
  mat.render_priority = 3 + k
  body(e, storm, funnel_mesh(e.u, 0.8, foot * (1.0 - 0.3 * k), head * (1.0 - 0.3 * k), 32, 22), mat)
 # The parent storm turns slowly overhead, a collar of cloud round the top of the funnel.
 spray(e, storm, {"n": 40, "life": 2.6, "ring": 0.3 + head * 0.8, "inner": 0.12, "tall": 0.06, "around": 0.35, "at": Vector3(0, 0.79, 0.1) * e.u, "speed": 0.05, "spread": 180.0, "size": 0.52, "start": 0.7, "tint": [fade(tone, 0.0), fade(tone.lightened(0.1), 0.8), fade(tone, 0.0)], "off": e.len - 2.4, "order": 6})
 spray(e, storm, {"n": 46, "life": 1.1, "ring": 0.09 + foot * 1.4, "inner": foot, "around": 1.5, "speed": 0.28, "spread": 60.0, "size": 0.27, "tint": [fade(dirt, 0.0), fade(dirt, 0.85), fade(dirt.lightened(0.12), 0.0)], "off": e.len - 1.6})
 spray(e, storm, {"n": 54, "life": 1.5, "ring": 0.1 + foot * 1.4, "inner": foot, "around": 3.2, "speed": 0.6, "spread": 16.0, "lump": Vector3(0.03, 0.007, 0.012), "size": 1.0, "start": 1.0, "tint": [Color(0.42, 0.32, 0.2), Color(0.25, 0.34, 0.16)], "off": e.len - 1.6})
 e.steps.append(func(_t, age):
  var x = clampf(age * 1.04, 0.0, 0.9999) * (points.size() - 1)
  var k = int(x)
  var v = points[k].slerp(points[k + 1], x - k)
  var way = (points[k + 1] - points[k]).normalized()
  v = (v + way.cross(v) * 0.13 * g.w.spacing * sin(age * 19.0)).normalized()
  stand(storm, v, -way, e.at)
  storm.basis = storm.basis.scaled_local(Vector3(1, smoothstep(0.0, 0.08, age) * (1.0 - 0.4 * smoothstep(0.92, 1.0, age)) + 0.001, 1)))
 tremble(e, 0.35, 0.5, 10.0)

func meteorite(e):
 var u = e.u
 var land = 1.9
 var n = e.n
 var hit = n * (g.R + maxf(0.0, ground(n, e.at)))
 var from = hit + (n * 4.6 + g.pose(n).x * 4.4 - g.pose(n).z * 2.0) * u
 var star = Node3D.new()
 e.node.add_child(star)
 var away = (from - hit).normalized()
 star.basis = Basis(away.cross(n).normalized(), away, away.cross(n).normalized().cross(away))
 star.position = from
 var ball = SphereMesh.new()
 ball.radius = (0.035 + 0.035 * e.grade) * u
 ball.height = 2.0 * ball.radius
 var hot = StandardMaterial3D.new()
 hot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 hot.albedo_color = Color(1, 0.96, 0.82)
 body(e, star, ball, hot)
 var tail = shade(e, AIR, {"part": 4})
 tail.render_priority = 5
 body(e, star, funnel_mesh(u, 1.2 + 0.6 * e.grade, 0.034 + 0.034 * e.grade, 0.12 + 0.09 * e.grade, 20, 14), tail)
 spray(e, star, {"n": 40, "life": 0.35, "look": 3, "size": 0.42, "start": 1.0, "end": 0.6, "speed": 0.1, "tint": [Color(1, 0.8, 0.45, 0.8), Color(1, 0.45, 0.12, 0.0)], "off": land, "order": 6})
 # Smoke stays behind where it has passed.
 spray(e, star, {"n": 70, "life": 2.6, "local": false, "size": 0.32, "start": 0.4, "speed": 0.05, "spread": 180.0, "tint": [Color(1, 0.7, 0.4, 0.9), Color(0.5, 0.46, 0.44, 0.7), Color(0.5, 0.48, 0.47, 0.0)], "off": land})
 e.steps.append(func(t, _a):
  star.position = from.lerp(hit, minf(1.0, t / land))
  if t >= land: star.visible = false)
 var tone = soil(e.at)
 var size = 0.9 + 0.25 * e.grade
 var once = [false]
 e.steps.append(func(t, _a):
  if t >= land and not once[0]:
   once[0] = true
   g.sorties.burst(hit, 0.3 * size * e.big)
   blaze(e, e.n, Color(1.0, 0.6, 0.28), 0.8, 1.8, land, land + 3.5)
   if hit_sound.is_valid(): hit_sound.call())
 for k in 2: drape(e, n, 1.7, 5, {"tone": tone.lightened(0.35)}, land + 0.12 * k, 1.5, 34, 0.02)
 drape(e, n, 0.95 * size, 3, {}, land, 5.0, 24, 0.012)
 spray(e, e.stage, {"n": 60, "life": 2.0, "once": true, "burst": 0.97, "speed": 1.5, "spread": 48.0, "fall": 1.5, "lump": Vector3(0.036, 0.03, 0.033), "bright": true, "size": size, "start": 1.0, "tint": [Color(1, 0.75, 0.35), Color(0.36, 0.15, 0.08), Color(0.14, 0.1, 0.09), Color(0.12, 0.09, 0.08)], "on": land})
 spray(e, e.stage, {"n": 52, "life": 3.6, "once": true, "burst": 0.9, "speed": 1.15, "spread": 20.0, "drag": 0.3, "size": 0.8 * size, "start": 0.25, "from": 0.1, "tint": [Color(1, 0.6, 0.25, 1), fade(tone.darkened(0.45), 0.95), fade(tone.darkened(0.2), 0.0)], "on": land})
 spray(e, e.stage, {"n": 54, "life": 2.8, "once": true, "burst": 0.95, "ring": 0.15, "dir": Vector3.UP, "spread": 88.0, "speed": 1.2, "drag": 0.42, "size": 0.62 * size, "start": 0.35, "tint": [fade(tone, 0.95), fade(tone.lightened(0.1), 0.0)], "on": land})
 tremble(e, 2.2, land, 3.2)

var hit_sound = Callable()

func avalanche(e):
 var cold = g.w.tiles[e.at].heat < 0.42
 var tone = Color(0.88, 0.92, 0.97) if cold else Color(0.36, 0.28, 0.2)
 var goal = g.w.tiles[e.path[1]].p if e.path.size() > 1 else (e.n + g.pose(e.n).z * g.w.spacing).normalized()
 var way = (goal - e.n).slide(e.n).normalized()
 var mid = e.n.slerp(goal, 0.55).normalized()
 var bulk = BIG[e.grade]
 drape(e, mid, 0.85 * bulk, 6, {"tone": tone}, 0.5, 0.0, 52, 0.012, way)
 var front = Node3D.new()
 e.node.add_child(front)
 e.steps.append(func(t, _a):
  var x = clampf((t - 0.3) / 3.2, 0.0, 1.0)
  stand(front, e.n.slerp(goal, x * x * 1.05), way, e.at))
 spray(e, front, {"n": 80, "life": 2.0, "local": false, "box": Vector3(0.2 * bulk, 0.03, 0.04), "speed": 0.35, "spread": 65.0, "size": 0.46 * bulk, "start": 0.35, "drag": 0.1, "tint": [fade(tone, 0.95), fade(tone.lightened(0.08), 0.8), fade(tone, 0.0)], "on": 0.3, "off": 3.9})
 spray(e, front, {"n": 40, "life": 1.1, "box": Vector3(0.2 * bulk, 0.02, 0.04), "dir": Vector3(0, 0.7, 1), "speed": 0.6, "spread": 30.0, "fall": 1.2, "lump": Vector3(0.036, 0.03, 0.034), "size": bulk, "start": 1.0, "tint": [tone.darkened(0.25), tone.darkened(0.4)], "on": 0.4, "off": 3.4})
 tremble(e, 1.0, 0.4, 4.5)

func sandstorm(e):
 # It comes rolling toward whoever is watching.
 var way = (g.shell.to_local(g.cam.global_position) - e.n * g.R).slide(e.n).normalized() if g.cam.is_inside_tree() else g.pose(e.n).x
 if way.length() < 0.5: way = g.pose(e.n).x
 way = way.rotated(e.n, 0.35)
 var tone = Color(0.86, 0.68, 0.45).lerp(Color(0.42, 0.25, 0.14), e.grade / 2.0)
 var front = Node3D.new()
 e.node.add_child(front)
 for k in 2:
  var mat = shade(e, AIR, {"part": 1, "tone": tone.darkened(0.05 * k), "seed": 5.0 * k})
  mat.render_priority = 3
  body(e, front, wall_mesh(e.u, 3.3 - 0.25 * k, 0.85 - 0.08 * k, 0.1, 0.06, 40, 12), mat).position.z = (-0.2 * k) * e.u
 spray(e, front, {"n": 170, "life": 1.9, "box": Vector3(1.45, 0.3, 0.3), "at": Vector3(0, 0.3, 0.0) * e.u, "dir": Vector3(0, 0.8, 1), "speed": 0.22, "spread": 40.0, "size": 0.62, "start": 0.5, "tint": [fade(tone, 0.0), fade(tone, 0.85), fade(tone, 0.0)], "off": 6.8, "order": 5})
 spray(e, front, {"n": 160, "life": 0.9, "box": Vector3(1.4, 0.3, 0.5), "at": Vector3(0, 0.3, 0.1) * e.u, "dir": Vector3(0.2, 0, 1), "speed": 1.2, "spread": 8.0, "look": 3, "size": 0.02, "start": 1.0, "tint": [Color(0.95, 0.78, 0.5, 0.9), Color(0.9, 0.7, 0.45, 0.4)], "off": 7.0, "order": 6})
 e.steps.append(func(_t, age): stand(front, (e.n + way * lerpf(-1.7, 1.5, age) * g.w.spacing).normalized(), way, e.at, -0.03))
 drape(e, e.n, 1.8, 7, {"tone": Color(0.42, 0.28, 0.13)}, 0.6, 0.0, 16, 0.018)

func locusts(e):
 var dark = Color(0.2, 0.17, 0.08)
 drape(e, e.n, 1.3, 7, {"tone": Color(0.1, 0.09, 0.03)}, 0.0, 0.0, 16, 0.016)
 var swarm = Node3D.new()
 e.node.add_child(swarm)
 spray(e, swarm, {"n": 34, "life": 2.2, "box": Vector3(0.62, 0.14, 0.5), "at": Vector3(0, 0.26, 0) * e.u, "speed": 0.16, "spread": 180.0, "look": 2, "size": 0.85, "start": 0.9, "tint": [fade(dark, 0.0), fade(dark, 1.0), fade(dark, 0.0)], "off": 6.6, "order": 4})
 spray(e, swarm, {"n": 240, "life": 1.4, "box": Vector3(0.7, 0.16, 0.6), "at": Vector3(0, 0.2, 0) * e.u, "speed": 0.45, "spread": 180.0, "around": 0.8, "lump": Vector3(0.011, 0.0035, 0.005), "size": 1.0, "start": 1.0, "tint": [Color(0.42, 0.36, 0.14), Color(0.26, 0.22, 0.08)], "off": 7.0})
 e.steps.append(func(t, _a):
  var way = g.pose(e.n).x * sin(t * 0.7) * 0.5 + g.pose(e.n).z * sin(t * 0.5 + 1.0) * 0.45
  stand(swarm, (e.n + way * g.w.spacing).normalized(), g.pose(e.n).z, e.at))

## A sickly haze creeps through the streets while carrion birds wheel above it.
func plague(e):
 var sick = Color(0.47, 0.45, 0.32)
 drape(e, e.n, 1.5, 7, {"tone": Color(0.13, 0.11, 0.07)}, 0.0, 0.0, 16, 0.014)
 var air = Node3D.new()
 e.node.add_child(air)
 stand(air, e.n, g.pose(e.n).z, e.at)
 spray(e, air, {"n": 46, "life": 4.0, "box": Vector3(0.6, 0.03, 0.6), "at": Vector3(0, 0.05, 0) * e.u, "speed": 0.05, "spread": 180.0, "look": 2, "size": 0.75, "start": 0.5, "tint": [fade(sick, 0.0), fade(sick, 0.5), fade(sick, 0.0)], "off": 6.4, "order": 4})
 var birds = Node3D.new()
 e.node.add_child(birds)
 spray(e, birds, {"n": 34, "life": 3.0, "box": Vector3(0.42, 0.08, 0.42), "at": Vector3(0, 0.42, 0) * e.u, "speed": 0.2, "spread": 180.0, "around": 0.9, "lump": Vector3(0.016, 0.003, 0.007), "size": 1.0, "start": 1.0, "tint": [Color(0.05, 0.05, 0.06), Color(0.08, 0.08, 0.09)], "off": 7.0})
 e.steps.append(func(t, _a): stand(birds, e.n, g.pose(e.n).z.rotated(e.n, t * 0.5), e.at))
