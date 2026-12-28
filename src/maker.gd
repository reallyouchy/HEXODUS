extends Control
## The map maker: one world, painted on a flat map or on a plain globe. Both show the same picture of the tiles, one texel a
## tile, so a stroke on either is a stroke on both. What the brushes do to a tile is in src/paint.gd.
const Planet = preload("res://src/planet.gd")
const Paint = preload("res://src/paint.gd")
const ROW = 128
const STEPS = {"Deep ocean": 0, "Shallow ocean": 1, "Lake": 2, "Plains": 3, "Hills": 4, "Mountains": 5, "Volcano": 6}
const RIVER = Color("4fb8e8")
var app
var ui
var w = Planet.new()
var size_now = {"freq": 11}
var title = "New map"
## The Earth as the game itself makes it, by its settings, until something is painted over it.
var pure = {}
var tale
var globe_on = false
## The brush in hand: [tool, choice], and how many rings it covers. -1 fills a whole region of one kind.
var tool = "Land"
var choice = "Plains"
var reach = 2
var keep_scroll = 0
## Called with each tile a click lands on in place of painting, for tools that belong to another part of the maker.
var on_tile = Callable()
## Called at the end of each drawing with this control, to put more on the map: cities, borders, armies.
var on_draw = []
## Called whenever the map has changed.
var on_change = Callable()

var data: Image
var picture: ImageTexture
var flat = MeshInstance2D.new()
var twins = []
var flat_mat = ShaderMaterial.new()
var sub = SubViewport.new()
var screen_ = TextureRect.new()
var cam = Camera3D.new()
var ball = MeshInstance3D.new()
var ball_mat = ShaderMaterial.new()
var marks = Control.new()
# The view of the flat map: what lies in the middle, and how many pixels one radian takes. And the globe's own.
var middle = Vector2.ZERO
var scale_ = 226.0
var turn = Vector2(0.0, 0.3)
var far = 3.0
var hovered = -1
var painting = false
var moving = false
var last = -1
var course = []
var upstream = false
var before = {}
var past = []
var future = []

func _ready():
 tale = preload("res://src/tale.gd").new(app, self)
 on_draw.append(tale.draw)
 mouse_filter = Control.MOUSE_FILTER_STOP
 clip_contents = true
 var back = ColorRect.new()
 back.color = Color("06111c")
 ui.put(self, back, 0, 0, 1440, 810)
 flat_mat.shader = Shader.new()
 flat_mat.shader.code = "shader_type canvas_item;\nuniform sampler2D tiles : filter_nearest;\nvarying float rim;\nvoid vertex() { rim = COLOR.r; }\nvoid fragment() { vec3 c = texture(tiles, UV).rgb; COLOR = vec4(c * mix(1.0, 0.72, smoothstep(0.86, 1.0, rim)), 1.0); }"
 flat.material = flat_mat
 add_child(flat)
 for k in 2:
  var twin = MeshInstance2D.new()
  twin.material = flat_mat
  twin.position.x = TAU * (k * 2 - 1)
  flat.add_child(twin)
  twins.append(twin)
 sub.own_world_3d = true
 sub.transparent_bg = false
 sub.msaa_3d = Viewport.MSAA_4X
 sub.render_target_update_mode = SubViewport.UPDATE_DISABLED
 add_child(sub)
 var env = WorldEnvironment.new()
 env.environment = Environment.new()
 env.environment.background_mode = Environment.BG_COLOR
 env.environment.background_color = Color("06111c")
 sub.add_child(env)
 cam.fov = 40.0
 cam.near = 0.02
 sub.add_child(cam)
 ball_mat.shader = Shader.new()
 # COLOR.r is how near the rim a point lies, and COLOR.g is 0 at the foot of a wall. The fourth channel of the picture is the step
 # the tile stands on, so a tile rises and sinks without its mesh being built again.
 ball_mat.shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tiles : filter_nearest;
uniform float cell = 0.07;
varying float rim;
varying float wall;
varying vec3 at;
void vertex() {
 int k = int(texture(tiles, UV).a * 255.0 / 20.0 + 0.5);
 float edge = k < 3 ? 0.0 : (k == 3 ? 0.10 : (k == 4 ? 0.26 : 0.42));
 float peak = k == 4 ? 0.36 : (k == 5 ? 0.98 : (k == 6 ? 0.62 : edge));
 rim = COLOR.r;
 wall = 1.0 - COLOR.g;
 VERTEX *= 1.0 + cell * mix(peak, edge, COLOR.r) * COLOR.g;
 at = VERTEX;
}
void fragment() {
 vec3 n = normalize(cross(dFdx(at), dFdy(at)));
 vec3 up = normalize(at);
 if (dot(n, up) < 0.0) n = -n;
 float light = 0.62 + 0.42 * max(0.0, dot(n, normalize(up + vec3(-0.5, 0.45, 0.35))));
 vec3 c = texture(tiles, UV).rgb * light * mix(1.0, 0.76, smoothstep(0.88, 1.0, rim)) * (1.0 - 0.35 * wall);
 ALBEDO = c;
}"""
 ball.material_override = ball_mat
 sub.add_child(ball)
 screen_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 screen_.texture = sub.get_texture()
 ui.put(self, screen_, 0, 0, 1440, 810)
 ui.put(self, marks, 0, 0, 1440, 810)
 marks.draw.connect(draw_marks)
 if w.tiles.is_empty(): blank(size_now)

func fresh(world, size):
 w = world
 size_now = size.duplicate()
 past.clear()
 future.clear()
 before.clear()
 hovered = -1
 last = -1
 build()

func blank(size):
 pure = {}
 var next = Planet.new()
 Paint.blank(next, size)
 fresh(next, size)

## A map of the Earth, or of a world the game makes up, to be changed from there.
func grown(size, seed_, earth):
 pure = {"type": "terra", "seed": seed_}.merged(size) if earth else {}
 var next = Planet.new()
 var how = size.duplicate()
 how.merge({"type": "terra" if earth else "earth", "wonders": [], "seats": 0, "minors": 0, "sketch": true})
 next.generate(seed_, how)
 # Only what a map can say is kept, so that what is shown is what a saved map would hold.
 var map = Paint.read(next, size)
 Paint.write(next, map)
 fresh(next, size)

func load_map(map):
 pure = {}
 var next = Planet.new()
 var size = Paint.size_of(map)
 Paint.blank(next, size)
 Paint.write(next, map)
 fresh(next, size)

func map(): return Paint.read(w, size_now)

# --- the picture ---------------------------------------------------------------------------------------------------------

func colour(t):
 if t.water: return Color(Planet.PALETTE.get(t.bio, "14477c"))
 var c = Color(Planet.PALETTE.get(t.bio, "86893c"))
 if t.kind == "Mountains": return c.lerp(Color("a9a6a2"), 0.62)
 if t.kind == "Volcano": return Color("5a3a34")
 return c.darkened(0.14) if t.kind == "Hills" else c

func show_tile(i):
 var c = colour(w.tiles[i])
 c.a8 = STEPS.get(w.tiles[i].kind, 3) * 20
 data.set_pixel(i % ROW, i / ROW, c)

func build():
 var T = w.tiles
 data = Image.create(ROW, ceili(T.size() / float(ROW)), false, Image.FORMAT_RGBA8)
 for i in T.size(): show_tile(i)
 picture = ImageTexture.create_from_image(data)
 flat_mat.set_shader_parameter("tiles", picture)
 ball_mat.set_shader_parameter("tiles", picture)
 ball_mat.set_shader_parameter("cell", w.spacing)
 var v = PackedVector3Array()
 var c = PackedColorArray()
 var u = PackedVector2Array()
 var fv = PackedVector2Array()
 var fc = PackedColorArray()
 var fu = PackedVector2Array()
 for i in T.size():
  var t = T[i]
  var at = Vector2((i % ROW + 0.5) / ROW, (i / ROW + 0.5) / data.get_height())
  var n = t.corners.size()
  var mid = plan(t.p)
  var pole = absf(t.p.y) > 0.9999
  for k in n:
   var a = t.corners[k]
   var b = t.corners[(k + 1) % n]
   v.append_array([t.p, a, b, a, b, b, a, b, a])
   c.append_array([Color(0, 1, 0), Color(1, 1, 0), Color(1, 1, 0), Color(1, 1, 0), Color(1, 1, 0), Color(1, 0, 0), Color(1, 1, 0), Color(1, 0, 0), Color(1, 0, 0)])
   for j in 9: u.append(at)
   var pa = plan(a, 0.0 if pole else mid.x)
   var pb = plan(b, pa.x)
   if pole or absf(pa.x - mid.x) > PI * 0.5 or absf(pb.x - mid.x) > PI * 0.5 or around_pole(t):
    # The tile at a pole is a band along the edge of a flat map.
    var top = -PI * 0.5 if t.p.y > 0 else PI * 0.5
    fv.append_array([pa, pb, Vector2(pa.x, top), pb, Vector2(pb.x, top), Vector2(pa.x, top)])
    for j in 6:
     fu.append(at)
     fc.append(Color(0, 0, 0))
   else:
    fv.append_array([mid, pa, pb])
    for j in 3: fu.append(at)
    fc.append_array([Color(0, 0, 0), Color(1, 0, 0), Color(1, 0, 0)])
 ball.mesh = mesh_of(v, c, u)
 flat.mesh = mesh_of(fv, fc, fu)
 for twin in twins: twin.mesh = flat.mesh
 look()

func mesh_of(v, c, u):
 var a = []
 a.resize(Mesh.ARRAY_MAX)
 a[Mesh.ARRAY_VERTEX] = v
 a[Mesh.ARRAY_COLOR] = c
 a[Mesh.ARRAY_TEX_UV] = u
 var m = ArrayMesh.new()
 m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
 return m

func around_pole(t):
 var y = signf(t.p.y)
 if absf(t.p.y) < 0.9: return false
 return w.locate(Vector3(0, y, 0), w.tiles.find(t)) == w.tiles.find(t)

## Where a point of the sphere lies on the flat map, on the side of the date line that is nearer to `beside`.
func plan(p, beside = 0.0):
 var x = atan2(p.x, p.z)
 return Vector2(beside + wrapf(x - beside, -PI, PI), -asin(clampf(p.y, -1.0, 1.0)))

func look():
 flat.visible = not globe_on
 screen_.visible = globe_on
 if globe_on:
  turn.y = clampf(turn.y, -1.5, 1.5)
  far = clampf(far, 1.35, 3.6)
  var p = Vector3(sin(turn.x) * cos(turn.y), sin(turn.y), cos(turn.x) * cos(turn.y))
  cam.look_at_from_position(p * far, Vector3.ZERO, Vector3.UP)
  sub.size = Vector2i(size * get_viewport().get_screen_transform().get_scale().x)
  sub.render_target_update_mode = SubViewport.UPDATE_ONCE
 else:
  scale_ = clampf(scale_, 200.0, 2600.0)
  middle.x = wrapf(middle.x, -PI, PI)
  var over = maxf(0.0, PI * 0.5 - size.y * 0.5 / scale_ + 90.0 / scale_)
  middle.y = clampf(middle.y, -over, over)
  flat.scale = Vector2.ONE * scale_
  flat.position = size * 0.5 - middle * scale_
 marks.queue_redraw()

## Where a tile or any point of the sphere stands on the screen, or null when it is out of sight.
func spot(p, lift = 0.0):
 if globe_on:
  if p.dot(cam.position) < 1.0 + 0.02: return null
  return cam.unproject_position(p * (1.0 + lift)) * (size.x / sub.size.x)
 var x = wrapf(atan2(p.x, p.z) - middle.x, -PI, PI)
 return Vector2(x, -asin(clampf(p.y, -1.0, 1.0)) - middle.y) * scale_ + size * 0.5

func lift_of(t): return w.spacing * [0.0, 0.0, 0.0, 0.1, 0.36, 0.98, 0.62][STEPS.get(t.kind, 3)]

## The width of a tile on the screen, in the middle of the view.
func cell(): return w.spacing * (size.y * 0.5 / tan(deg_to_rad(20.0)) / (far - 1.0) if globe_on else scale_)

func tile_at(at):
 if not globe_on:
  var q = (at - size * 0.5) / scale_ + middle
  if absf(q.y) > PI * 0.5: return -1
  return w.locate(Vector3(sin(q.x) * cos(q.y), -sin(q.y), cos(q.x) * cos(q.y)), maxi(hovered, 0))
 var k = sub.size.x / size.x
 var from = cam.project_ray_origin(at * k)
 var hit = Geometry3D.segment_intersects_sphere(from, from + cam.project_ray_normal(at * k) * 9.0, Vector3.ZERO, 1.0 + w.spacing * 0.1)
 return w.locate(hit[0].normalized(), maxi(hovered, 0)) if hit else -1

# --- what lies on the tiles --------------------------------------------------------------------------------------------

func draw_marks():
 var px = cell()
 var view = Rect2(Vector2.ZERO, size).grow(px)
 var T = w.tiles
 var wet = PackedVector2Array()
 var dry = PackedVector2Array()
 var peaks = PackedVector2Array()
 var goods = []
 for i in T.size():
  var t = T[i]
  var hilly = not globe_on and t.kind in ["Hills", "Mountains", "Volcano"] and px > 7.0
  if t.river < 0 and t.res == "" and not hilly: continue
  var at = spot(t.p, lift_of(t))
  if at == null or not view.has_point(at): continue
  if t.river >= 0:
   var q = T[t.river]
   var end = (t.p + q.p).normalized() if q.water else q.p
   var to = spot(end, 0.0 if q.water else lift_of(q))
   # On the flat map a river over the date line is drawn at the edge it leaves by.
   if to != null and absf(to.x - at.x) < size.x * 0.5: (dry if Paint.runs_dry(w, i) else wet).append_array([at, to])
  if hilly:
   var s = px * (0.17 if t.kind == "Hills" else 0.3)
   peaks.append_array([at + Vector2(-s, s * 0.6), at + Vector2(0, -s * 0.7), at + Vector2(0, -s * 0.7), at + Vector2(s, s * 0.6)])
  if t.res: goods.append([at, t.res])
 var wide = clampf(px * 0.13, 1.4, 7.0)
 if peaks: marks.draw_multiline(peaks, Color(0.08, 0.08, 0.08, 0.6), clampf(px * 0.06, 1.0, 3.0))
 if wet: marks.draw_multiline(wet, RIVER, wide)
 if dry: marks.draw_multiline(dry, Color("e8955a"), wide)
 var r = clampf(px * 0.3, 2.2, 17.0)
 for g in goods:
  marks.draw_circle(g[0], r, Color("1f6d70e8") if r > 6.0 else Color("f4d698"))
  if r <= 6.0: continue
  marks.draw_arc(g[0], r, 0, TAU, 20, Color("c9a565"), 1.0, true)
  marks.draw_texture_rect(icon(g[1]), Rect2(g[0] - Vector2.ONE * r * 0.72, Vector2.ONE * r * 1.44), false)
 for more in on_draw: more.call(self)
 if hovered >= 0 and not moving:
  for i in ([hovered] if reach < 0 or tool in ["Rivers", "Resources", "Move"] and not erasing() or on_tile.is_valid() else w.patch(hovered, reach - 1)): ring_tile(i, Color(1, 0.93, 0.72, 0.8))

func erasing(): return choice == "Erase"
func ring_tile(i, col, wide = 1.5):
 var line = PackedVector2Array()
 var t = w.tiles[i]
 for k in t.corners.size() + 1:
  var at = spot(t.corners[k % t.corners.size()], w.spacing * 0.1 if globe_on else 0.0)
  if at == null or line and absf(at.x - line[-1].x) > size.x * 0.5: return
  line.append(at)
 marks.draw_polyline(line, col, wide, true)

## The painted coin of a resource, the same one the game shows.
var coins = {}
func icon(k):
 if k not in coins:
  var file = "res://art/icons/res/%s.svg" % k
  coins[k] = load(file if ResourceLoader.exists(file) else "res://art/icons/Mine.svg")
 return coins[k]

# --- the hand ------------------------------------------------------------------------------------------------------------

func _gui_input(e):
 if e is InputEventMouseButton:
  if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and e.pressed: zoom(1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12, e.position)
  elif e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE] or tool == "Move" and not on_tile.is_valid(): moving = e.pressed
  elif e.button_index == MOUSE_BUTTON_LEFT:
   if e.pressed: begin(tile_at(e.position))
   else: end()
  accept_event()
 elif e is InputEventMagnifyGesture: zoom(e.factor, e.position)
 elif e is InputEventMouseMotion:
  if moving:
   if globe_on: turn += Vector2(-e.relative.x, e.relative.y) * (far - 1.0) * 0.0011
   else: middle -= e.relative / scale_
   look()
  else:
   var i = tile_at(e.position)
   if i == hovered: return
   hovered = i
   if painting: drag(i)
   marks.queue_redraw()

func zoom(by, at):
 if globe_on: far = 1.0 + (far - 1.0) / by
 else:
  var held = (at - size * 0.5) / scale_ + middle
  scale_ = clampf(scale_ * by, 200.0, 2600.0)
  middle = held - (at - size * 0.5) / scale_
 look()

func _unhandled_key_input(e):
 if not visible or app.modal or not e.pressed or not (e.ctrl_pressed or e.meta_pressed): return
 if e.keycode == KEY_Z: undo() if not e.shift_pressed else redo()
 elif e.keycode == KEY_Y: redo()
 else: return
 get_viewport().set_input_as_handled()

func begin(i):
 if i < 0: return
 if on_tile.is_valid(): return on_tile.call(i)
 painting = true
 before = {}
 last = -1
 course = [i]
 # A river may be drawn from its spring down, or from the sea up.
 upstream = w.tiles[i].water
 if tool == "Rivers" and not erasing(): last = i
 else: drag(i)

func drag(i):
 if i < 0: return
 var steps = way(last, i) if last >= 0 else [i]
 for j in steps:
  if tool == "Rivers" and not erasing(): run_river(j)
  else: dab(j)
 last = i
 refresh()

func end():
 if not painting: return
 painting = false
 if before.is_empty(): return
 past.append(before)
 if past.size() > 60: past.pop_front()
 future.clear()
 before = {}
 changed()

func changed():
 pure = {}
 marks.queue_redraw()
 if on_change.is_valid(): on_change.call()

## The tiles from one to another, each beside the last, without the first.
func way(from, to):
 var out = []
 while from != to and out.size() < 400:
  var goal = w.tiles[to].p
  var next = w.tiles[from].adj[0]
  for a in w.tiles[from].adj: if w.tiles[a].p.dot(goal) > w.tiles[next].p.dot(goal): next = a
  from = next
  out.append(from)
 return out

## Remembers a tile and those round it as they were before this stroke.
func keep(i): for j in [i] + w.tiles[i].adj: if not before.has(j): before[j] = state(j)
func state(i): return [w.tiles[i].kind, w.tiles[i].bio, w.tiles[i].res, w.tiles[i].river, w.tiles[i].water]
func put_back(was):
 var now = {}
 for i in was:
  now[i] = state(i)
  var t = w.tiles[i]
  t.kind = was[i][0]
  t.bio = was[i][1]
  t.res = was[i][2]
  t.river = was[i][3]
  t.water = was[i][4]
  show_tile(i)
 refresh()
 changed()
 return now
func undo(): if past: future.append(put_back(past.pop_back()))
func redo(): if future: past.append(put_back(future.pop_back()))

func dab(i):
 var all
 if reach < 0:
  if last >= 0: return
  all = region(i)
 else: all = [i] if tool == "Resources" and not erasing() else w.patch(i, reach - 1)
 for j in all:
  keep(j)
  match tool:
   "Land":
    if choice != "Plains" or w.tiles[j].water: Paint.set_kind(w, j, choice)
   "Height":
    # Raising goes one step for each stroke, however often the brush passes.
    if choice in ["Raise", "Lower"]:
     if before[j][0] == w.tiles[j].kind: Paint.step(w, j, 1 if choice == "Raise" else -1)
    else: Paint.set_kind(w, j, choice)
   "Biome": Paint.set_bio(w, j, "" if choice == "By latitude" else choice)
   "Rivers": w.tiles[j].river = -1
   "Resources": Paint.set_res(w, j, "" if erasing() else choice)
  show_tile(j)
 # Land that rises out of the deep has a coast round it.
 for j in all:
  if w.tiles[j].water: continue
  for a in w.tiles[j].adj:
   if w.tiles[a].kind != "Deep ocean": continue
   keep(a)
   Paint.set_kind(w, a, "Shallow ocean")
   show_tile(a)

## All tiles that hang together with this one and are of its kind and country.
func region(i):
 var out = [i]
 var met = {i: true}
 for j in out:
  for a in w.tiles[j].adj:
   if met.has(a) or w.tiles[a].kind != w.tiles[i].kind or w.tiles[a].bio != w.tiles[i].bio: continue
   met[a] = true
   out.append(a)
 return out

func run_river(j):
 if course.is_empty() or j == course[-1]: return
 var i = course[-1]
 # Going back along the stroke takes it up again.
 if j in course:
  while course[-1] != j:
   var gone = course.pop_back()
   keep(gone)
   w.tiles[gone].river = -1
  if not upstream: w.tiles[j].river = -1
  return
 keep(i)
 keep(j)
 var t = w.tiles[j]
 if upstream:
  if w.tiles[i].water and t.water: course = [j]
  elif t.water or not Paint.flow(w, j, i): course = []
  else: course.append(j)
  return
 # A stroke that begins on land ends at the first water or river it meets.
 var met = t.water or t.river >= 0
 if not Paint.flow(w, i, j) or met: course = []
 else: course.append(j)

func refresh():
 picture.update(data)
 if globe_on: sub.render_target_update_mode = SubViewport.UPDATE_ONCE
 marks.queue_redraw()
