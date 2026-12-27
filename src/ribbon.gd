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
 fence.mesh = enclose(area)
 fence.cast_shadow = 0
 var light = ShaderMaterial.new()
 light.shader = preload("res://art/reach.gdshader")
 light.render_priority = 3
 # Where hills or woods stand in front, a faint trace shows through, so that the line never seems broken.
 if not through:
  through = Shader.new()
  through.code = light.shader.code.replace("depth_draw_never", "depth_draw_never, depth_test_disabled").replace("ghost=1.", "ghost=.3")
 light.next_pass = ShaderMaterial.new()
 light.next_pass.shader = through
 light.next_pass.render_priority = 3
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

## Territory: a low, steady curtain in each people's colour. It is woven anew only when land changes hands.
var realms = {}
var still = null
func borders(areas):
 for k in realms.keys():
  if not areas.has(k):
   realms[k][1].queue_free()
   realms.erase(k)
 for k in areas:
  var key = [areas[k][2], g.surface_heights.size()]
  if realms.has(k):
   if realms[k][0] == key: continue
   realms[k][1].queue_free()
  if not still:
   still = Shader.new()
   still.code = preload("res://art/reach.gdshader").code.replace("//STILL", "climb=0.;ring=0.;shimmer=1.;foot=min(1.,exp(-y*10.)*1.25+exp(-y*3.6)*.4);fade=min(1.,fade*1.3);").replace("(1.+glow*.9)", "1.3")
  var node = curtain(areas[k][0], still, areas[k][1], 0.2, 0.045)
  node.material_override.set_shader_parameter("born", 1.0)
  add_child(node)
  realms[k] = [key, node]

## The chosen tile: the same rounded outline in glowing gold.
var chosen = null
func select(id):
 if chosen: chosen.queue_free()
 chosen = null
 if id < 0: return
 chosen = curtain({id: true}, preload("res://art/reach.gdshader"), Color("ffc53d"), 0.2, 0.05)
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
  var row = []
  for j in n:
   var v = line[j].normalized()
   var h = g.R + maxf(crest(v, loop[j][1]), crest(v, loop[j][2])) + 0.012 * size
   row.append([v * h, v * (h + height * size)])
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
