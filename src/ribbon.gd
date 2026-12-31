extends Node3D
## Trade and supply routes: translucent ribbons of light that lie over the land, bend smoothly from tile
## to tile and follow the curve of the planet.
var g
var shader = preload("res://art/ribbon.gdshader")
var live = {}

## `routes` maps a name to [path, colour], or to [[from, to], colour, plane] for a flight through the air.
func sync(routes):
 for k in live.keys():
  if not routes.has(k):
   live[k][1].queue_free()
   live.erase(k)
 for k in routes:
  var path = routes[k][0]
  var air = routes[k].size() > 2
  var sig = [path.duplicate(), routes[k].slice(1), g.surface_heights.size(), is_same(g.built_tiles, g.w.tiles)]
  if live.has(k):
   if live[k][0] == sig: continue
   live[k][1].queue_free()
  var node = MeshInstance3D.new()
  node.mesh = soar(path[0], path[1], routes[k][2]) if air else weave(path)
  node.cast_shadow = 0
  node.material_override = ShaderMaterial.new()
  node.material_override.shader = shader
  node.material_override.render_priority = 4
  node.material_override.set_shader_parameter("tint", routes[k][1])
  add_child(node)
  live[k] = [sig, node]

## The ground a unit can cover this turn, with one unbroken curtain of light round the outside.
var fence = null
var fence_key = null
var fence_age = 0.0
func ring(area, key):
 if key == fence_key: return
 # The same unit in the same place: its outline changes without rising from the ground again.
 var same = fence != null and key != null and fence_key != null and key[0] == fence_key[0]
 fence_key = key
 if fence:
  fence.queue_free()
  fence = null
 if area.size() < 2: return
 fence = MeshInstance3D.new()
 # A little inside its tiles, clear of any border that runs along them.
 fence.mesh = enclose(area, 0.32, 0.13)
 fence.cast_shadow = 0
 var light = ShaderMaterial.new()
 light.shader = preload("res://art/range.gdshader")
 light.render_priority = 3
 # Where hills or woods stand in front, a faint trace shows through, so that the line never seems broken.
 if not through:
  through = Shader.new()
  through.code = light.shader.code.replace("depth_draw_never", "depth_draw_never, depth_test_disabled").replace("ghost=1.", "ghost=.3")
 light.next_pass = ShaderMaterial.new()
 light.next_pass.shader = through
 light.next_pass.render_priority = 3
 for m in [light, light.next_pass]: m.set_shader_parameter("reach", CLEAR * g.w.spacing * g.R)
 fence.material_override = light
 fence_age = 9.0 if same else 0.0
 add_child(fence)
 grow()

var through = null
func grow():
 for m in [fence.material_override, fence.material_override.next_pass]: m.set_shader_parameter("born", minf(1.0, fence_age * 1.8))

func _process(delta):
 if not fence or fence_age > 1.0: return
 fence_age += delta if g.motion else 9.0
 grow()

## Territory: one thin line, each people's first colour inside and their second outside, with a soft tint of the first. It is woven anew only when land changes hands.
var realms = {}
var laid = null
## Whether borders are drawn at all, on every world. Set from the options of the small map.
static var bordered = true
func show_borders(on):
 bordered = on
 for k in realms: realms[k][1].visible = on

## Land of one people that is ruled in different ways has a key for each part: 3, "3~governor". Only the dotted side draws
## the line between them.
static func root(k): return str(k).get_slice("~", 0)
static func mute(k, other):
 if other == null or root(k) != root(other): return false
 return "~" not in str(k) or "~" in str(other) and str(other) < str(k)

func borders(areas):
 for k in realms.keys():
  if not areas.has(k):
   realms[k][1].queue_free()
   realms.erase(k)
 # Whose land each tile is, so that two peoples who meet share one line.
 var whose = {}
 for k in areas: for i in areas[k][0]: whose[i] = k
 var edges = {}
 var late = []
 for k in areas:
  var rim = []
  var sides = []
  for i in areas[k][0]:
   var t = g.w.tiles[i]
   for n in t.corners.size():
    var a = t.corners[n - 1]
    var b = t.corners[n]
    var other = g.neighbor(t, (a + b).normalized())
    if str(whose.get(other, "")) == str(k): continue
    var hush = mute(k, whose.get(other))
    rim.append([a, b, i, other, whose.has(other), hush])
    sides.append([i, other, whose.get(other, -1), openness(i, other), hush])
  edges[k] = rim
  var key = [hash([sides, areas[k].slice(1)]), g.surface_heights.size()]
  if realms.has(k) and realms[k][0] == key: continue
  late.append([k, key])
 if late.is_empty(): return
 fresh()
 var at = curve(edges)
 if not laid:
  laid = Shader.new()
  laid.code = preload("res://art/border.gdshader").code
 for e in late:
  var k = e[0]
  if realms.has(k): realms[k][1].queue_free()
  var node = MeshInstance3D.new()
  var dotted = areas[k].size() > 6 and areas[k][6]
  node.mesh = realm_mesh(edges[k], at, CORE * (1.25 if dotted else 1.0))
  node.cast_shadow = 0
  node.visible = bordered
  var m = ShaderMaterial.new()
  m.shader = laid
  m.next_pass = ShaderMaterial.new()
  m.next_pass.shader = faint(laid)
  for l in [m, m.next_pass]:
   l.render_priority = 2
   l.set_shader_parameter("tint", areas[k][1])
   if areas[k].size() > 4: l.set_shader_parameter("rim", areas[k][4])
   l.set_shader_parameter("reach", CLEAR * g.w.spacing * g.R)
   l.set_shader_parameter("core", CORE * (1.25 if dotted else 1.0) * g.w.spacing * g.R)
   if dotted:
    l.set_shader_parameter("dots", 1.0)
    l.set_shader_parameter("between", areas[k][7])
  node.material_override = m
  add_child(node)
  realms[k] = [e[1], node]

var faints = {}
func faint(from):
 if not faints.has(from):
  var f = Shader.new()
  # The trace that shows through hills and woods must not show through the clouds over unknown country.
  f.code = from.code.replace("depth_draw_never", "depth_draw_never, depth_test_disabled").replace("ghost=1.", "ghost=.2").replace("*COLOR.a", "*COLOR.a*COLOR.r")
  faints[from] = f
 return faints[from]

## How far a border between two tiles lies from country nobody has seen: 0 in it, 1 clear of its clouds.
func openness(a, b):
 if g.title or g.full_sight or not g.sim: return 1.0
 var seen = g.sim.p.seen
 if not seen.has(a) or b >= 0 and not seen.has(b): return 0.0
 var far = 1.0
 for i in [a, b]:
  if i < 0: continue
  for j in g.w.tiles[i].adj:
   if not seen.has(j): return 0.25
   if far > 0.6: for k in g.w.tiles[j].adj: if not seen.has(k): far = 0.6
 return far

const FINE = 6
## How far before the land a border is drawn, in tiles: past turf, rocks and trees, short of hills and units further on.
const CLEAR = 0.65
## How wide the line of a border is, in tiles.
const CORE = 0.044
## From one dot to the next along the border of a place that is held but not ruled in person, in tiles.
const DOT = 0.19
## How far inland its soft tint reaches, in tiles.
const WASH = 0.38
## One smooth line through every border at once: {point: where it comes to lie}. Peoples who meet read the same points,
## so their lines run side by side and never cross, also where three countries touch.
func curve(edges):
 var beside = {}
 var at = {}
 for k in edges:
  for e in edges[k]:
   var last = null
   for s in FINE + 1:
    var v = e[0].lerp(e[1], s / float(FINE))
    var key = Vector3i(v * 9000.0)
    if not at.has(key):
     # The other side of the same edge may round the last digit the other way.
     for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
      if at.has(key + d):
       key += d
       break
    if not at.has(key):
     at[key] = v
     beside[key] = {}
    if last != null:
     beside[key][last] = true
     beside[last][key] = true
    last = key
 var keys = at.keys()
 for pass_ in 14:
  var soft = {}
  for key in keys:
   var sum = Vector3.ZERO
   for o in beside[key]: sum += at[o]
   var n = beside[key].size()
   soft[key] = (at[key] + sum / n) * 0.5 if n > 1 else at[key]
  at = soft
 return at

func point_key(at, v):
 var key = Vector3i(v * 9000.0)
 if at.has(key): return key
 for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]: if at.has(key + d): return key + d
 return key

## The land of one people outlined: a thin line laid on the ground and the tint that fades inland from it.
func realm_mesh(rim, at, core = CORE):
 var size = g.cell_scale()
 var ground = SurfaceTool.new()
 ground.begin(Mesh.PRIMITIVE_TRIANGLES)
 var from = {}
 for e in rim:
  var key = point_key(at, e[0])
  if not from.has(key): from[key] = []
  from[key].append(e)
 while from:
  var here = from.keys()[0]
  var loop = []
  while from.has(here):
   var e = from[here].pop_back()
   if from[here].is_empty(): from.erase(here)
   for s in FINE: loop.append([at.get(point_key(at, e[0].lerp(e[1], s / float(FINE))), e[0]), e[2], e[3], 0.0 if e[4] else 1.0, e.size() > 5 and e[5]])
   here = point_key(at, e[1])
  var n = loop.size()
  if n < FINE * 3: continue
  # Where the clouds of unknown country begin the line fades out, and close to them nothing of it shines through.
  var open = range(n).map(func(j): return 0.0 if loop[j][4] else openness(loop[j][1], loop[j][2]))
  if open.max() <= 0.0: continue
  var fade = open.map(func(x): return float(x > 0.0))
  for pass_ in 4: fade = range(n).map(func(j): return (fade[j - 1] + fade[j] * 2.0 + fade[(j + 1) % n]) * 0.25)
  var ink = range(n).map(func(j): return Color(1.0 if open[j] >= 1.0 else (0.4 if open[j] > 0.5 else 0.0), 1.0, 1.0, clampf(fade[j] * 2.0 - 1.0, 0.0, 1.0)))
  var rows = []
  # Inland is the side its own tiles lie on, and that is the same all the way round.
  var turn = 0.0
  for j in range(0, n, FINE):
   var m = loop[j + FINE / 2]
   var ahead = loop[(j + FINE / 2 + 1) % n][0] - m[0]
   turn += signf(m[0].cross(ahead).dot(g.w.tiles[m[1]].p - m[0]))
  turn = 1.0 if turn >= 0.0 else -1.0
  for j in n:
   var v = loop[j][0].normalized()
   var along = loop[(j + 1) % n][0] - loop[j - 1][0]
   var side = v.cross(along).normalized() * turn
   var row = []
   for o in [0.0, core, WASH]:
    var q = (v + side * o * g.w.spacing).normalized()
    # The line keeps the height of the shared point itself, so that both peoples' lines lie in one plane and
    # neither can stand before the other. Only the wash follows its own ground.
    if o < 0.1: row.append([q, row[0][1] if row else maxf(crest(q, loop[j][1]), crest(q, loop[j][2]))])
    else: row.append([q, crest(q, loop[j][1])])
   rows.append([row, side])
  # The line bends gently over broken ground. It need not clear every bump: the shader draws it before whatever stands
  # within a short reach of it, so neither turf, rock nor tree cuts in.
  for c in 3:
   var tops = range(n).map(func(j): return rows[j][0][c][1])
   for pass_ in 4: tops = range(n).map(func(j): return (tops[j - 1] + tops[j] * 2.0 + tops[(j + 1) % n]) * 0.25)
   for j in n: rows[j][0][c] = rows[j][0][c][0] * (g.R + tops[j] + 0.012 * size)
  # How far along the line each point lies, counted in dots. Their number is made to fit, so that no dot is cut in two.
  var run = [0.0]
  for j in n: run.append(run[-1] + loop[j][0].distance_to(loop[(j + 1) % n][0]))
  var fit = maxf(8.0, roundf(run[-1] / (DOT * g.w.spacing) / 8.0) * 8.0) / maxf(run[-1], 1e-6)
  for j in n:
   if open[j] <= 0.0: continue
   var a = rows[j]
   var b = rows[(j + 1) % n]
   var ends = [ink[j], ink[(j + 1) % n]]
   for c in 2:
    for q in [[a, c], [a, c + 1], [b, c + 1], [a, c], [b, c + 1], [b, c]]:
     ground.set_color(ends[int(is_same(q[0], b))])
     ground.set_uv(Vector2(run[j + int(is_same(q[0], b))] * fit, q[1] * 0.5))
     ground.set_normal(q[0][1])
     ground.add_vertex(q[0][0][q[1]])
 return ground.commit()

## The chosen tile: the same rounded outline in glowing gold.
var chosen = null
func select(id):
 if chosen: chosen.queue_free()
 chosen = null
 if id < 0: return
 chosen = curtain({id: true}, preload("res://art/reach.gdshader"), Color("ffc53d"), 0.32, 0.05)
 for m in [chosen.material_override, chosen.material_override.next_pass]:
  m.set_shader_parameter("born", 1.0)
  m.set_shader_parameter("glow", 1.0)
 add_child(chosen)

func curtain(area, light, tint, height, inset):
 var node = MeshInstance3D.new()
 node.mesh = enclose(area, height, inset)
 node.cast_shadow = 0
 var m = ShaderMaterial.new()
 m.shader = light
 m.render_priority = 3
 m.set_shader_parameter("tint", tint)
 m.next_pass = ShaderMaterial.new()
 m.next_pass.shader = Shader.new()
 m.next_pass.shader.code = light.code.replace("depth_draw_never", "depth_draw_never, depth_test_disabled").replace("ghost=1.", "ghost=.3")
 m.next_pass.render_priority = 3
 m.next_pass.set_shader_parameter("tint", tint)
 for l in [m, m.next_pass]: l.set_shader_parameter("reach", CLEAR * g.w.spacing * g.R)
 node.material_override = m
 return node

const CUTS = 6
## One unbroken curtain round the outside of an area, its corners rounded off. Tiles nobody has seen carry none.
func enclose(area, height = 0.2, inset = 0.0):
 fresh()
 var w = g.w
 var size = g.cell_scale()
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 # Every edge between inside and outside, by the corner it starts from.
 var from = {}
 for i in area:
  var t = w.tiles[i]
  for k in t.corners.size():
   var a = t.corners[k - 1]
   var b = t.corners[k]
   var other = g.neighbor(t, (a + b).normalized())
   if area.has(other): continue
   var key = Vector3i(a * 9000.0)
   if not from.has(key): from[key] = []
   from[key].append([a, b, i, other])
 while from:
  var at = from.keys()[0]
  var loop = []
  while from.has(at):
   var e = from[at].pop_back()
   if from[at].is_empty(): from.erase(at)
   var mid = w.tiles[e[2]].p
   for s in CUTS: loop.append([e[0].lerp(e[1], s / float(CUTS)).lerp(mid, inset), e[2], e[3]])
   at = Vector3i(e[1] * 9000.0)
  if loop.size() < CUTS * 3: continue
  var n = loop.size()
  var line = loop.map(func(q): return q[0])
  for pass_ in 5:
   var soft = line.duplicate()
   for j in n: soft[j] = (line[j - 1] + line[j] * 2.0 + line[(j + 1) % n]) * 0.25
   line = soft
  # The curtain stands straight up. The least lean inland keeps its foot in sight from straight above.
  var turn = 0.0
  for j in range(0, n, CUTS): turn += signf(line[j].cross(line[(j + 1) % n] - line[j]).dot(w.tiles[loop[j][1]].p - line[j]))
  turn = 1.0 if turn >= 0.0 else -1.0
  var tops = range(n).map(func(j): return maxf(crest(line[j].normalized(), loop[j][1]), crest(line[j].normalized(), loop[j][2])))
  for pass_ in 3: tops = range(n).map(func(j): return (tops[j - 1] + tops[j] * 2.0 + tops[(j + 1) % n]) * 0.25)
  var row = []
  for j in n:
   var v = line[j].normalized()
   var h = g.R + tops[j] + 0.012 * size
   var side = v.cross(line[(j + 1) % n] - line[j - 1]).normalized() * turn
   row.append([v * h, (v + side * 0.02 * w.spacing).normalized() * (h + height * size)])
  for j in n:
   if not g.title and not g.full_sight and g.sim and not g.sim.p.seen.has(loop[j][1]): continue
   var a = row[j]
   var b = row[(j + 1) % n]
   var u = float(j % CUTS) / CUTS
   var z = u + 1.0 / CUTS
   for q in [[a, 0, u], [a, 1, u], [b, 1, z], [a, 0, u], [b, 1, z], [b, 0, z]]:
    st.set_uv(Vector2(q[2], q[1]))
    st.add_vertex(q[0][q[1]])
 return st.commit()

## The ground, or the face of a lake lying over it.
func crest(v, id):
 var t = g.w.tiles[id]
 return maxf(level(v, id), g.vis_h(t.level)) if t.kind == "Lake" else level(v, id)

const STEPS = 10
## Ground heights already worked out, so that a route which follows the mouse only pays for its new end.
var known = {}
var known_for = null
func level(v, id):
 if g.w.tiles[id].water: return 0.0
 var key = Vector3i(v * 6000.0)
 if not known.has(key):
  if known.size() > 20000: known.clear()
  known[key] = maxf(0.0, g.scape.level(v, id))
 return known[key]

## Forgets the heights of a world that has gone.
func fresh():
 var stamp = [g.w.get_instance_id(), g.surface_heights.size()]
 if stamp != known_for:
  known_for = stamp
  known.clear()

func weave(path):
 fresh()
 var tiles = g.w.tiles
 # Ease the zigzag of tile centres first, then run one curve through what is left.
 var knots = []
 for i in path.size():
  var v = tiles[path[i]].p
  if i > 0 and i < path.size() - 1: v = (v * 2.0 + tiles[path[i - 1]].p + tiles[path[i + 1]].p).normalized()
  knots.append(v)
 var line = []
 var rise = []
 var id = path[0]
 for i in knots.size() - 1:
  var a = knots[maxi(0, i - 1)]
  var d = knots[mini(knots.size() - 1, i + 2)]
  for s in STEPS + int(i == knots.size() - 2):
   var v = knots[i].cubic_interpolate(knots[i + 1], a, d, s / float(STEPS)).normalized()
   id = g.w.locate(v, id)
   line.append(v)
   rise.append(level(v, id))
 # Clear the highest ground nearby, and climb to it gently.
 var top = []
 for i in rise.size():
  var h = 0.0
  for j in range(-3, 4): h = maxf(h, rise[clampi(i + j, 0, rise.size() - 1)])
  top.append(h)
 for pass_ in 3:
  var soft = top.duplicate()
  for i in range(1, top.size() - 1): soft[i] = (top[i - 1] + top[i] * 2.0 + top[i + 1]) * 0.25
  top = soft
 var pts = []
 for i in line.size(): pts.append(line[i] * (g.R + top[i] + 0.06 * g.cell_scale()))
 return strip(pts)

## The same ribbon thrown in an arc, for whatever flies.
func soar(from, to, plane):
 var pts = []
 for k in 41: pts.append(g.arc_point(from, to, k / 40.0, plane))
 return strip(pts)

func strip(pts):
 var run = [0.0]
 for i in range(1, pts.size()): run.append(run[-1] + pts[i].distance_to(pts[i - 1]))
 var half = 0.1 * g.cell_scale()
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
 for i in pts.size():
  var along = pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
  var side = along.cross(pts[i].normalized()).normalized() * half
  for e in [0.0, 1.0]:
   st.set_uv(Vector2(e, run[i] / half))
   st.set_uv2(Vector2((run[-1] - run[i]) / half, 0.0))
   st.add_vertex(pts[i] + side * (e * 2.0 - 1.0))
 return st.commit()
