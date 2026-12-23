extends Node3D
## Trade and supply routes: translucent ribbons of light that lie over the land, bend smoothly from tile
## to tile and follow the curve of the planet.
var g
var shader = preload("res://art/ribbon.gdshader")
var live = {}

## `routes` maps a name to [path, colour].
func sync(routes):
 for k in live.keys():
  if not routes.has(k):
   live[k][1].queue_free()
   live.erase(k)
 for k in routes:
  var path = routes[k][0]
  var sig = [path.duplicate(), routes[k][1], g.surface_heights.size(), is_same(g.built_tiles, g.w.tiles)]
  if live.has(k):
   if live[k][0] == sig: continue
   live[k][1].queue_free()
  var node = MeshInstance3D.new()
  node.mesh = weave(path)
  node.cast_shadow = 0
  node.material_override = ShaderMaterial.new()
  node.material_override.shader = shader
  node.material_override.render_priority = 4
  node.material_override.set_shader_parameter("tint", routes[k][1])
  add_child(node)
  live[k] = [sig, node]

## The ground a unit can cover this turn, fenced with light. `area` holds the tiles, `key` tells one from another.
var fence = null
var fence_key = null
var fence_age = 0.0
func ring(area, key):
 if key == fence_key: return
 fence_key = key
 if fence:
  fence.queue_free()
  fence = null
 if area.size() < 2: return
 fence = MeshInstance3D.new()
 fence.mesh = enclose(area)
 fence.cast_shadow = 0
 fence.material_override = ShaderMaterial.new()
 fence.material_override.shader = preload("res://art/reach.gdshader")
 fence.material_override.render_priority = 3
 fence_age = 0.0
 add_child(fence)

func _process(delta):
 if not fence: return
 fence_age += delta if g.motion else 9.0
 if fence_age < 1.0 + 2.0 * delta or not g.motion: fence.material_override.set_shader_parameter("born", fence_age * 1.8)

const CUTS = 5
func enclose(area):
 var w = g.w
 var size = g.cell_scale()
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in area:
  var t = w.tiles[i]
  for k in t.corners.size():
   var a = t.corners[k]
   var b = t.corners[k - 1]
   var other = g.neighbor(t, (a + b).normalized())
   var outer = not area.has(other)
   if not outer and other < i: continue
   var last = null
   for s in CUTS + 1:
    var f = s / float(CUTS)
    var v = g.edge_point(a, b, f)
    var h = g.R + (0.0 if t.water else level(v, i)) + 0.012 * size
    # The curtain stands a little inside the edge, so that it hugs the tiles it belongs to.
    var inward = (t.p - v).normalized()
    var row
    if outer: row = [(v + inward * 0.03 * w.spacing).normalized() * h, (v + inward * 0.03 * w.spacing).normalized() * (h + 0.2 * size)]
    else: row = [v * (h + 0.01 * size) + inward * 0.008 * size, v * (h + 0.01 * size) - inward * 0.008 * size]
    if last:
     for q in [[last, 0, f - 1.0 / CUTS], [last, 1, f - 1.0 / CUTS], [row, 1, f], [last, 0, f - 1.0 / CUTS], [row, 1, f], [row, 0, f]]:
      st.set_color(Color.WHITE if outer else Color.BLACK)
      st.set_uv(Vector2(q[2], q[1]))
      st.add_vertex(q[0][q[1]])
    last = row
 return st.commit()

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

func weave(path):
 var stamp = [g.w.get_instance_id(), g.surface_heights.size()]
 if stamp != known_for:
  known_for = stamp
  known.clear()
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
 var run = [0.0]
 for i in line.size():
  pts.append(line[i] * (g.R + top[i] + 0.06 * g.cell_scale()))
  if i > 0: run.append(run[-1] + pts[i].distance_to(pts[i - 1]))
 var half = 0.1 * g.cell_scale()
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
 for i in pts.size():
  var along = pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
  var side = along.cross(line[i]).normalized() * half
  for e in [0.0, 1.0]:
   st.set_uv(Vector2(e, run[i] / half))
   st.set_uv2(Vector2((run[-1] - run[i]) / half, 0.0))
   st.add_vertex(pts[i] + side * (e * 2.0 - 1.0))
 return st.commit()
