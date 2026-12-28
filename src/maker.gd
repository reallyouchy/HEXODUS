extends Control
## The map maker: one world, painted on a flat map or on a plain globe. Both show the same picture of the tiles, one texel a
## tile, so a stroke on either is a stroke on both. What the brushes do to a tile is in src/paint.gd.
const Planet = preload("res://src/planet.gd")
const Paint = preload("res://src/paint.gd")
const ROW = 128
const STEPS = {"Deep ocean": 0, "Shallow ocean": 1, "Lake": 2, "Plains": 3, "Hills": 4, "Mountains": 5, "Volcano": 6}
const RIVER = Color("4fb8e8")
const SHIPS = Color("2f7fd6")
const DRY = Color("e8955a")
## Laid over the ground by both views.
const DRESS = """
uniform sampler2D tiles : filter_nearest;
uniform sampler2D lands : filter_nearest;
uniform sampler2D edges : filter_nearest;
// `at` runs from the middle of a tile to the two ends of one of its sides. Land ends in a band along the sides, and round the
// corners, where the tile beside it is someone else's.
vec3 dress(vec3 c, vec2 uv, vec2 at, int side) {
 vec4 land = texture(lands, uv);
 vec4 ends = texture(edges, uv);
 if (land.a > 0.0) {
  c = mix(c, land.rgb, 0.4);
  if (side < 6) {
   int m = int(ends.r * 255.0 + 0.5);
   int k = int(ends.g * 255.0 + 0.5);
   float h = 1.0 - at.x - at.y;
   float x = (at.y - at.x) * 0.57735;
   float d = 9.0;
   if (((m >> side) & 1) == 1) d = h;
   if (((k >> side) & 1) == 1) d = min(d, length(vec2(x + 0.57735, h)));
   if (((k >> (side + 1)) & 1) == 1) d = min(d, length(vec2(x - 0.57735, h)));
   float w = clamp(fwidth(h), 0.01, 0.3);
   c = mix(c, land.rgb, 1.0 - smoothstep(0.34 - w, 0.34 + w, d));
   c = mix(c, land.rgb * 0.28, 0.9 * (1.0 - smoothstep(0.09 - w, 0.09 + w, d)));
  }
 }
 return ends.b > 0.5 ? mix(c, vec3(0.05, 0.08, 0.13), 0.8) : c;
}
"""
const HILL = """<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 32 32"><g stroke="#17180f" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" fill="#ffffff"><path d="M12.5 24C12.5 15.5 17 11.5 21.5 11.5 26.5 11.5 30.5 16.5 30.5 24Z" fill="#d9d9d9"/><path d="M1.5 24C1.5 14 6.5 8 12 8 17.5 8 22.5 14 22.5 24Z"/><path d="M6 17.5C6.8 14 8.8 12 11 11.6" fill="none" stroke="#00000055"/></g></svg>"""
const PEAK = """<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 32 32"><g stroke="#17180f" stroke-width="1.6" stroke-linejoin="round"><path d="M13 26 21.5 11 31 26Z" fill="#a9a49c"/><path d="M1 26 12 5 23 26Z" fill="#c9c4bb"/><path d="M12 5 7.6 13.4 10 12.2 12 15 14.2 12.4 16.4 13.4Z" fill="#ffffff"/></g></svg>"""
const VENT = """<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 32 32"><g stroke="#17180f" stroke-width="1.6" stroke-linejoin="round"><path d="M1.5 27 12 9H20L30.5 27Z" fill="#8a6a60"/><path d="M12 9H20L21.6 12 19.6 16 17.6 12.6 15.6 18.5 13.6 12.8 11.6 14.6 10.4 11.8Z" fill="#ff7a2e"/><path d="M14 6C12 4 14.5 2.5 16 3.5 17.5 1.5 20.5 3 19 5.5" fill="none" stroke="#e8e2d8"/></g></svg>"""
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
## Whose land each tile is, as colours, and beside it the sides and corners where that land ends and the tiles nobody has found.
var lands: Image
var lands_tex: ImageTexture
var edges: Image
var edges_tex: ImageTexture
var owners = {}
var sides = {}
var flat = MeshInstance2D.new()
var twins = []
var flat_mat = ShaderMaterial.new()
var sub = SubViewport.new()
var screen_ = TextureRect.new()
var cam = Camera3D.new()
var ball = MeshInstance3D.new()
var ball_mat = ShaderMaterial.new()
var marks = Control.new()
## The ring round the tile under the pointer has a layer of its own, so that the rest need not be drawn again as it moves.
var hand = Control.new()
var water = {"dry": {}, "ships": {}}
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
 flat_mat.shader.code = "shader_type canvas_item;" + DRESS + "varying vec3 at;\nvoid vertex() { at = COLOR.rgb; }\nvoid fragment() { vec3 c = texture(tiles, UV).rgb * mix(1.0, 0.8, smoothstep(0.9, 1.0, at.x + at.y)); COLOR = vec4(dress(c, UV, at.xy, int(at.z * 8.0 + 0.5)), 1.0); }"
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
uniform float cell = 0.07;
""" + DRESS + """
varying vec3 in_tile;
varying float wall;
varying vec3 at;
void vertex() {
 int k = int(texture(tiles, UV).a * 255.0 / 20.0 + 0.5);
 float edge = k < 3 ? 0.0 : (k == 3 ? 0.10 : (k == 4 ? 0.22 : 0.42));
 float peak = k == 4 ? 0.30 : (k == 5 ? 0.98 : (k == 6 ? 0.62 : edge));
 in_tile = COLOR.rgb;
 wall = 1.0 - COLOR.a;
 VERTEX *= 1.0 + cell * mix(peak, edge, COLOR.r + COLOR.g) * COLOR.a;
 at = VERTEX;
}
void fragment() {
 vec3 n = normalize(cross(dFdx(at), dFdy(at)));
 vec3 up = normalize(at);
 if (dot(n, up) < 0.0) n = -n;
 float light = 0.62 + 0.42 * max(0.0, dot(n, normalize(up + vec3(-0.5, 0.45, 0.35))));
 vec3 c = texture(tiles, UV).rgb * mix(1.0, 0.82, smoothstep(0.9, 1.0, in_tile.x + in_tile.y));
 ALBEDO = dress(c, UV, in_tile.xy, int(in_tile.z * 8.0 + 0.5)) * light * (1.0 - 0.35 * wall);
}"""
 ball.material_override = ball_mat
 sub.add_child(ball)
 screen_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 screen_.texture = sub.get_texture()
 ui.put(self, screen_, 0, 0, 1440, 810)
 ui.put(self, marks, 0, 0, 1440, 810)
 marks.draw.connect(draw_marks)
 ui.put(self, hand, 0, 0, 1440, 810)
 hand.draw.connect(draw_hand)
 if w.tiles.is_empty(): blank(size_now)

func fresh(world, size):
 if tale and w.tiles and size != size_now: tale.resize(w, world)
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
 how.merge({"type": "terra" if earth else "earth", "wonders": range(Planet.NATURALS.size()) if earth else [], "seats": 0, "minors": 0, "sketch": true})
 next.generate(seed_, how)
 # Only what a map can say is kept, so that what is shown is what a saved map would hold.
 var map = Paint.read(next, size, true)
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
 if t.kind == "Mountains": return c.lerp(Color("8f8c88"), 0.4).darkened(0.12)
 if t.kind == "Volcano": return c.lerp(Color("5a3a34"), 0.7)
 return c.darkened(0.1) if t.kind == "Hills" else c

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
 lands = Image.create(ROW, data.get_height(), false, Image.FORMAT_RGBA8)
 edges = Image.create(ROW, data.get_height(), false, Image.FORMAT_RGB8)
 lands_tex = ImageTexture.create_from_image(lands)
 edges_tex = ImageTexture.create_from_image(edges)
 owners = {}
 sides = {}
 for m in [flat_mat, ball_mat]:
  m.set_shader_parameter("lands", lands_tex)
  m.set_shader_parameter("edges", edges_tex)
 water = Paint.streams(w)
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
   var s = k / 8.0
   c.append_array([Color(0, 0, s), Color(1, 0, s), Color(0, 1, s), Color(1, 0, 0.875), Color(1, 0, 0.875), Color(1, 0, 0.875, 0), Color(1, 0, 0.875), Color(1, 0, 0.875, 0), Color(1, 0, 0.875, 0)])
   for j in 9: u.append(at)
   var pa = plan(a, 0.0 if pole else mid.x)
   var pb = plan(b, pa.x)
   if pole or absf(pa.x - mid.x) > PI * 0.5 or absf(pb.x - mid.x) > PI * 0.5 or around_pole(t):
    # The tile at a pole is a band along the edge of a flat map.
    var top = -PI * 0.5 if t.p.y > 0 else PI * 0.5
    fv.append_array([pa, pb, Vector2(pa.x, top), pb, Vector2(pb.x, top), Vector2(pa.x, top)])
    for j in 6:
     fu.append(at)
     fc.append(Color(0, 0, 0.875))
   else:
    fv.append_array([mid, pa, pb])
    for j in 3: fu.append(at)
    fc.append_array([Color(0, 0, s), Color(1, 0, s), Color(0, 1, s)])
 ball.mesh = mesh_of(v, c, u)
 flat.mesh = mesh_of(fv, fc, fu)
 for twin in twins: twin.mesh = flat.mesh
 if tale: tale.measure()
 look()

## The neighbour across each side of a tile, in the order of its corners.
func across(i):
 if not sides.has(i):
  var t = w.tiles[i]
  var out = []
  for k in t.corners.size():
   var m = t.corners[k] + t.corners[(k + 1) % t.corners.size()]
   var best = t.adj[0]
   for a in t.adj: if w.tiles[a].p.dot(m) > w.tiles[best].p.dot(m): best = a
   out.append(best)
  sides[i] = out
 return sides[i]

## Shows whose land is whose: {tile: owner}, with the colour of each owner. Only what has changed is drawn anew.
func show_land(now, tone):
 var stale = {}
 for i in owners: if now.get(i) != owners[i][0] or tone.call(owners[i][0]) != owners[i][1]: stale[i] = true
 for i in now: if not owners.has(i): stale[i] = true
 for i in stale:
  if now.has(i): owners[i] = [now[i], tone.call(now[i])]
  else: owners.erase(i)
 land_ends(stale)

func give(i, who, col):
 if who == null: owners.erase(i)
 else: owners[i] = [who, col]
 land_ends({i: true})

func land_ends(stale):
 if stale.is_empty(): return
 var near = {}
 for i in stale:
  near[i] = true
  for a in w.tiles[i].adj: near[a] = true
  lands.set_pixel(i % ROW, i / ROW, Color(owners[i][1], 1.0) if owners.has(i) else Color(0, 0, 0, 0))
 for i in near:
  var m = 0
  var c = 0
  if owners.has(i):
   var by = across(i)
   var n = by.size()
   for k in n: if not owners.has(by[k]) or owners[by[k]][0] != owners[i][0]:
    m |= 1 << k
    c |= 1 << k
    c |= 1 << (k + 1)
   if c & 1 or c & (1 << n): c |= 1 | 1 << n
  var had = edges.get_pixel(i % ROW, i / ROW)
  edges.set_pixel(i % ROW, i / ROW, Color8(m, c, had.b8))
 lands_tex.update(lands)
 edges_tex.update(edges)
 again()

## Darkens every tile that is not among those found, or none when `found` is null.
var veiled = false
func show_sight(found):
 if found == null and not veiled: return
 veiled = found != null
 for i in w.tiles.size():
  var c = edges.get_pixel(i % ROW, i / ROW)
  c.b8 = 0 if found == null or found.has(i) else 255
  edges.set_pixel(i % ROW, i / ROW, c)
 edges_tex.update(edges)
 again()

func again():
 if globe_on: sub.render_target_update_mode = SubViewport.UPDATE_ONCE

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
 hand.queue_redraw()

## Where a tile or any point of the sphere stands on the screen, or null when it is out of sight.
func spot(p, lift = 0.0):
 if globe_on:
  if p.dot(cam.position) < 1.0 + 0.02: return null
  return cam.unproject_position(p * (1.0 + lift)) * (size.x / sub.size.x)
 var x = wrapf(atan2(p.x, p.z) - middle.x, -PI, PI)
 return Vector2(x, -asin(clampf(p.y, -1.0, 1.0)) - middle.y) * scale_ + size * 0.5

func lift_of(t): return w.spacing * [0.0, 0.0, 0.0, 0.1, 0.3, 0.98, 0.62][STEPS.get(t.kind, 3)]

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

## Pictures drawn from the game's own icons, each kept once it is read.
var pics = {}
func pic(k):
 if k not in pics: pics[k] = load("res://art/icons/%s.svg" % k)
 return pics[k]
func shape(k):
 if k not in pics:
  var im = Image.new()
  im.load_svg_from_string({"Hills": HILL, "Mountains": PEAK, "Volcano": VENT}[k])
  im.generate_mipmaps()
  pics[k] = ImageTexture.create_from_image(im)
 return pics[k]
func stamp(tex, at, px, col = Color.WHITE): marks.draw_texture_rect(tex, Rect2(at - Vector2.ONE * px * 0.5, Vector2.ONE * px), false, col)

## A round badge: a dark ground, a rim in a colour that tells whose it is, and a picture.
func badge(at, r, rim, tex, ink = Color.WHITE, ground = Color("0d2129")):
 marks.draw_circle(at + Vector2(0, r * 0.12), r + 1.5, Color(0, 0, 0, 0.45), true, -1.0, true)
 marks.draw_circle(at, r, ground, true, -1.0, true)
 marks.draw_arc(at, r - 0.5, 0, TAU, 32, rim, maxf(1.5, r * 0.18), true)
 if tex: stamp(tex, at, r * 1.32, ink)

## The two ends of a side on the screen, drawn a little into the tile, or [].
func by_sea(i): return not w.tiles[i].water and (w.tiles[i].has("shore") or Paint.by_sea(w, i))
func side(i, k, inset):
 var t = w.tiles[i]
 var out = []
 for c in [t.corners[k], t.corners[(k + 1) % t.corners.size()]]:
  var at = spot(c.lerp(t.p, inset), w.spacing * 0.1 if globe_on else 0.0)
  if at == null: return []
  out.append(at)
 return out if absf(out[0].x - out[1].x) < size.x * 0.5 else []

func draw_marks():
 var px = cell()
 var view = Rect2(Vector2.ZERO, size).grow(px)
 var T = w.tiles
 var lines = {RIVER: PackedVector2Array(), SHIPS: PackedVector2Array(), DRY: PackedVector2Array()}
 var bends = []
 var high = []
 var goods = []
 var great = {}
 var cliffs = PackedVector2Array()
 var beaches = PackedVector2Array()
 var coasts = px > 9.0 or not on_tile.is_valid()
 for i in T.size():
  var t = T[i]
  var tall = t.kind == "Hills" or not globe_on and t.kind in ["Mountains", "Volcano"]
  if t.river < 0 and t.res == "" and not (tall and px > 12.0) and not t.has("marvel") and not (coasts and by_sea(i)): continue
  var at = spot(t.p, lift_of(t))
  if at == null or not view.has_point(at): continue
  if t.river >= 0:
   var q = T[t.river]
   var end = (t.p + q.p).normalized() if q.water else q.p
   var to = spot(end, 0.0 if q.water else lift_of(q))
   # On the flat map a river over the date line is drawn at the edge it leaves by.
   if to != null and absf(to.x - at.x) < size.x * 0.5:
    var col = DRY if water.dry.has(i) or t.has("wide") and not water.ships.has(i) else (SHIPS if t.has("wide") else RIVER)
    lines[col].append_array([at, to])
    if t.has("wide"): bends.append([at, col])
  if tall and px > 12.0: high.append([at, t])
  if t.res: goods.append([at + (Vector2(px * 0.2, px * 0.2) if tall and px > 12.0 else Vector2.ZERO), t.res, tall])
  if t.has("marvel"): great.get_or_add(t.marvel[0], []).append([t.marvel[1], at, i])
  if coasts and by_sea(i):
   var by = across(i)
   # The game's own rule says which is which.
   for k in by.size(): if T[by[k]].water and T[by[k]].kind != "Lake": (cliffs if t.has("shore") and w.edge_cliff(i, by[k]) else beaches).append_array(side(i, k, 0.08))
 var wide = clampf(px * 0.12, 1.4, 6.0)
 if beaches: marks.draw_multiline(beaches, Color("ffe9a8"), clampf(px * 0.12, 1.0, 5.0), true)
 if cliffs:
  marks.draw_multiline(cliffs, Color("2b1d14"), clampf(px * 0.2, 1.4, 9.0), true)
  if px > 12.0: marks.draw_multiline(cliffs, Color("b89a7c"), clampf(px * 0.07, 1.0, 3.0), true)
 if lines[RIVER]: marks.draw_multiline(lines[RIVER], RIVER, wide, true)
 if lines[SHIPS]:
  marks.draw_multiline(lines[SHIPS], Color("0f3566"), wide * 3.4)
  for b in bends: marks.draw_circle(b[0], wide * 1.7, Color("0f3566"))
  marks.draw_multiline(lines[SHIPS], SHIPS, wide * 2.4)
 if lines[DRY]: marks.draw_multiline(lines[DRY], DRY, wide)
 for b in bends: marks.draw_circle(b[0], wide * 1.2 if b[1] == SHIPS else wide, b[1])
 for h in high:
  var k = h[1].kind
  var ink = Color.WHITE if k == "Volcano" else colour(h[1]).lightened(0.22 if k == "Hills" else 0.5)
  stamp(shape(k), h[0], px * (0.66 if k == "Hills" else 0.86), ink)
 var r = clampf(px * 0.3, 2.2, 17.0)
 for g in goods:
  if r <= 6.0:
   if not tale.open: marks.draw_circle(g[0], r, Color("f4d698"))
   continue
  var n = r * (0.78 if g[2] else 1.0)
  marks.draw_circle(g[0], n, Color("1f6d70e8"))
  marks.draw_arc(g[0], n, 0, TAU, 20, Color("c9a565"), 1.0, true)
  marks.draw_texture_rect(icon(g[1]), Rect2(g[0] - Vector2.ONE * n * 0.72, Vector2.ONE * n * 1.44), false)
 for k in great:
  for e in great[k]:
   var by = across(e[2])
   for n in by.size(): if not T[by[n]].has("marvel") or T[by[n]].marvel[0] != k:
    var line = side(e[2], n, 0.06)
    if line: marks.draw_line(line[0], line[1], Color("ffd76a"), clampf(px * 0.08, 1.2, 3.5), true)
  great[k].sort()
  var at = great[k][0][1]
  badge(at, clampf(px * 0.32, 4.5, 15.0), Color("ffd76a"), pic("Star") if px > 9.0 else null, Color("ffd76a"), Color("3a2a10"))
  if px > 13.0:
   var long = app.ui.BODY.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 12
   var box = Rect2(at + Vector2(-long * 0.5, clampf(px * 0.32, 4.5, 15.0) + 4), Vector2(long, 19))
   marks.draw_style_box(tale.plate(Color("b98a2c")), box)
   marks.draw_string(app.ui.BODY, box.position + Vector2(6, 14), k, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("ffe9b6"))
 for more in on_draw: more.call(self)

## Words with a dark edge, their middle at a point.
func caption(at, words, px, col):
 var font = app.ui.BODY
 var from = at + Vector2(-150, px * 0.35)
 marks.draw_string_outline(font, from, words, HORIZONTAL_ALIGNMENT_CENTER, 300, px, 5, Color(0, 0, 0, 0.85))
 marks.draw_string(font, from, words, HORIZONTAL_ALIGNMENT_CENTER, 300, px, col)

func draw_hand():
 if hovered < 0 or moving: return
 var one = reach < 0 or tool in ["Rivers", "Resources", "Wonders", "Move"] and not erasing()
 if on_tile.is_valid(): one = not tale.brushing()
 for i in ([hovered] if one else w.patch(hovered, maxi(reach, 1) - 1)): ring_tile(i, Color(1, 0.93, 0.72, 0.8), 1.5, hand)

func erasing(): return choice == "Erase"
func ring_tile(i, col, wide = 1.5, on = marks):
 var line = PackedVector2Array()
 var t = w.tiles[i]
 for k in t.corners.size() + 1:
  var at = spot(t.corners[k % t.corners.size()], w.spacing * 0.1 if globe_on else 0.0)
  if at == null or line and absf(at.x - line[-1].x) > size.x * 0.5: return
  line.append(at)
 on.draw_polyline(line, col, wide, true)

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
   hand.queue_redraw()

func zoom(by, at):
 if globe_on: far = 1.0 + (far - 1.0) / by
 else:
  var held = (at - size * 0.5) / scale_ + middle
  scale_ = clampf(scale_ * by, 200.0, 2600.0)
  middle = held - (at - size * 0.5) / scale_
 look()

func _unhandled_key_input(e):
 if not visible or app.modal or not e.pressed or not (e.ctrl_pressed or e.meta_pressed): return
 if tale.open: 
  if e.keycode == KEY_Z: tale.undo()
  else: return
 elif e.keycode == KEY_Z: undo() if not e.shift_pressed else redo()
 elif e.keycode == KEY_Y: redo()
 else: return
 get_viewport().set_input_as_handled()

func begin(i):
 if i < 0: return
 if on_tile.is_valid():
  if not tale.brushing(): return on_tile.call(i)
  painting = true
  last = -1
  tale.mark()
  return drag(i)
 painting = true
 before = {}
 last = -1
 course = [i]
 # A river may be drawn from its spring down, or from the sea up.
 upstream = w.tiles[i].water
 if tool == "Rivers" and not erasing():
  last = i
  # A river that is there already grows, or shrinks, from the tile that is pressed.
  if w.tiles[i].river >= 0 and choice == "Ships" and not w.tiles[i].has("wide"): Paint.widen(w, i, keep)
  elif choice == "Draw" and w.tiles[i].has("wide"): Paint.narrow(w, i, keep)
  if before: refresh()
 elif tool == "Wonders":
  painting = false
  marvel(i)
 else: drag(i)

func drag(i):
 if i < 0: return
 var steps = way(last, i) if last >= 0 else [i]
 if on_tile.is_valid():
  for j in steps: tale.brush(w.patch(j, reach - 1) if reach > 1 else [j])
  last = i
  tale.fresh_marks()
  return
 for j in steps:
  if tool == "Rivers" and not erasing(): run_river(j)
  else: dab(j)
 last = i
 refresh()

func end():
 if not painting: return
 painting = false
 if on_tile.is_valid(): return tale.lift()
 if before.is_empty(): return
 shape_coasts()
 past.append(before)
 if past.size() > 60: past.pop_front()
 future.clear()
 before = {}
 changed()

## Once a stroke is done every coast it touched is a cliff or a beach.
func shape_coasts():
 var near = {}
 for j in before:
  near[j] = true
  for a in w.tiles[j].adj: near[a] = true
 Paint.settle(w, func(j): if not before.has(j): before[j] = state(j), near.keys())
 marks.queue_redraw()

func marvel(i):
 before = {}
 var here = w.tiles[i].get("marvel", [""])[0]
 var name = here if erasing() else choice
 if name == "": return
 var area = [] if erasing() else Paint.marvel_ground(w, i, name)
 if area is String: return app.toast(area)
 for j in area: if tale.towns_at.has(j): return app.toast("A city stands there")
 for j in w.tiles.size(): if j in area or w.tiles[j].has("marvel") and w.tiles[j].marvel[0] == name: keep(j)
 if erasing(): Paint.clear_marvel(w, name)
 else: Paint.set_marvel(w, i, name, area)
 for j in before: show_tile(j)
 painting = true
 refresh()
 end()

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
const EXTRA = ["wide", "shore", "marvel"]
func state(i): return [w.tiles[i].kind, w.tiles[i].bio, w.tiles[i].res, w.tiles[i].river, w.tiles[i].water] + EXTRA.map(func(k): return w.tiles[i].get(k))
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
  for k in EXTRA.size():
   if was[i][5 + k] == null: t.erase(EXTRA[k])
   else: t[EXTRA[k]] = was[i][5 + k]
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
 # One tile of the sea stands for the shore about it.
 if tool == "Coasts" and all.size() == 1 and w.tiles[i].water: all = w.tiles[i].adj
 for j in all:
  # The ground under a city stays dry and level enough to live on.
  if tale.towns_at.has(j) and (tool == "Land" and choice != "Plains" or tool == "Height" and choice in ["Raise", "Lower", "Mountains", "Volcano"]): continue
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
   "Coasts": Paint.set_shore(w, j, "c" if choice == "Cliffs" else "b")
   "Rivers":
    w.tiles[j].river = -1
    w.tiles[j].erase("wide")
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
   w.tiles[gone].erase("wide")
  if not upstream:
   w.tiles[j].river = -1
   w.tiles[j].erase("wide")
  return
 keep(i)
 keep(j)
 var t = w.tiles[j]
 if upstream:
  if w.tiles[i].water and t.water: course = [j]
  elif t.water or not Paint.flow(w, j, i): course = []
  else:
   course.append(j)
   if choice == "Ships": Paint.widen(w, j, keep)
  return
 # A stroke that begins on land ends at the first water or river it meets.
 var met = t.water or t.river >= 0
 var went = Paint.flow(w, i, j)
 # A river that carries ships makes the one it joins as great as itself.
 if went and choice == "Ships":
  if t.river >= 0: Paint.widen(w, i, keep)
  else:
   if w.tiles[i].kind == "Hills": Paint.set_kind(w, i, "Plains")
   w.tiles[i].wide = true
 for q in [i, j]: show_tile(q)
 if not went or met: course = []
 else: course.append(j)

func refresh():
 if before: for j in before: if w.tiles[j].has("wide"): show_tile(j)
 water = Paint.streams(w)
 picture.update(data)
 if globe_on: sub.render_target_update_mode = SubViewport.UPDATE_ONCE
 marks.queue_redraw()
