extends Control
## Flat map of explored land. The small one sits in the corner; the large one opens centre screen.
var atlas
var big = false
var on_pick = Callable()
var land
## How far each map is drawn in and where its middle lies, from 0 to 1 across and down. Kept apart from the page, which is
## laid out anew at every turn.
static var frames = {}
const DEEPEST = 8.0
var holding = false
var moved = false
var from = Vector2.ZERO
func frame():
 var k = ("big" if big else "small") + ("" if atlas and "mini_mid" in atlas else " out")
 if not frames.has(k): frames[k] = {"zoom": 1.0, "goal": 1.0, "mid": Vector2(0.5, 0.5), "view": Vector2(-1, -1)}
 return frames[k]
func _ready():
 land = Control.new()
 land.show_behind_parent = true
 land.mouse_filter = Control.MOUSE_FILTER_IGNORE
 # A corner of the picture says which part of the world it shows, so that the shader needs to know nothing of it.
 land.draw.connect(func():
  var f = frame()
  var half = Vector2.ONE * 0.5 / f.zoom
  var a = f.mid - half
  var b = f.mid + half
  land.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]), PackedColorArray([Color.WHITE]), PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)])))
 add_child(land)
var last = []
## The map is turned so that the first home of whoever looks at it lies in the middle, whatever its longitude.
func middle(): return atlas.mini_mid if "mini_mid" in atlas else 0.0
func spot(v): return Vector2(fposmod(atan2(v.x, v.z) / TAU + 0.5 - middle(), 1.0), (1.0 - v.y) * 0.5)
## From the whole map to this picture of it. Going round the world it is never more than half of it away.
func shown(u):
 var f = frame()
 return Vector2(((fposmod(u.x - f.mid.x + 0.5, 1.0) - 0.5) * f.zoom + 0.5) * size.x, ((u.y - f.mid.y) * f.zoom + 0.5) * size.y)
func place(v): return shown(spot(v))
func whole(at):
 var f = frame()
 return Vector2(f.mid.x + (at.x / size.x - 0.5) / f.zoom, clampf(f.mid.y + (at.y / size.y - 0.5) / f.zoom, 0.0, 1.0))
## `at`: the spot that stays where it is while the map grows or shrinks.
func zoom(step, at = null):
 var f = frame()
 f.goal = clampf(f.goal * step, 1.0, DEEPEST)
 f.held = whole(at if at != null else shown(f.view if f.view.x >= 0.0 else f.mid))
 f.at = at if at != null else size / 2.0
func settle(f):
 var edge = 0.5 / f.zoom
 f.mid = Vector2(fposmod(f.mid.x, 1.0), clampf(f.mid.y, edge, 1.0 - edge)) if f.zoom > 1.001 else Vector2(0.5, 0.5)
func _process(delta):
 land.size = size
 land.material = atlas.mini_mat if atlas else null
 if not atlas: return
 var f = frame()
 var k = 1.0 - exp(-delta * 12.0)
 if absf(f.goal - f.zoom) > 0.002:
  f.zoom = lerpf(f.zoom, f.goal, k)
  f.mid = Vector2(f.held.x - (f.at.x / size.x - 0.5) / f.zoom, f.held.y - (f.at.y / size.y - 0.5) / f.zoom)
 elif f.zoom != f.goal: f.zoom = f.goal
 var g = atlas.globe
 var now_at = Vector2(fposmod(0.5 + g.lon / TAU - middle(), 1.0), (1.0 - sin(g.lat)) * 0.5)
 if holding and moved: lead(get_local_mouse_position(), delta)
 elif f.zoom > 1.01 and absf(f.goal - f.zoom) <= 0.002 and f.view.distance_to(now_at) > 0.0005:
  # Drawn in, the map keeps what you look at inside its middle half.
  var off = (shown(now_at) / size - Vector2.ONE * 0.5)
  var past = Vector2(off.x - clampf(off.x, -0.25, 0.25), off.y - clampf(off.y, -0.25, 0.25))
  f.mid += past / f.zoom * k
 if not (holding and moved) : f.view = now_at if f.zoom <= 1.01 or absf(now_at.x - f.view.x) + absf(now_at.y - f.view.y) > 0.0005 and Rect2(size * 0.24, size * 0.52).has_point(shown(now_at)) else f.view
 settle(f)
 # It waits until something on it moves.
 var hover = get_local_mouse_position()
 var now = [size, g.lon, g.lat, g.range_now, key(), hover if Rect2(Vector2.ZERO, size).has_point(hover) else null]
 if now != last:
  queue_redraw()
  land.queue_redraw()
 last = now
## The view follows the pointer. Held against the rim of a map that is drawn in, the map runs on under it.
func lead(at, delta):
 var f = frame()
 var rim = Vector2.ZERO
 if f.zoom > 1.01:
  for j in 2:
   var v = at[j] / size[j]
   rim[j] = clampf((v - 0.88) / 0.12, 0.0, 1.0) - clampf((0.12 - v) / 0.12, 0.0, 1.0)
  f.mid += rim * delta * 0.9 / f.zoom
  settle(f)
 look(at, 7.0)
func look(at, glide):
 var g = atlas.globe
 var u = whole(Vector2(at.x, clampf(at.y, 0.0, size.y)))
 g.focus_lat = asin(clampf(1.0 - 2.0 * u.y, -1.0, 1.0))
 g.focus_lon = (u.x - 0.5 + middle()) * TAU
 g.glide = glide
 g.auto_orbit = true
## The land in sight, as a ring on the map: as wide as the picture of the world is from where the eye stands.
func sight():
 var g = atlas.globe
 var wide = clampf(g.range_now * 0.045, 0.05, 1.35)
 var up = Vector3(sin(g.lon) * cos(g.lat), sin(g.lat), cos(g.lon) * cos(g.lat))
 var e1 = Vector3(cos(g.lon), 0, -sin(g.lon))
 var e2 = up.cross(e1)
 var out = []
 var line = PackedVector2Array()
 for j in 65:
  var a = TAU * j / 64.0
  # The screen is wider than it is high.
  var way = e1 * cos(a) * 1.7 + e2 * sin(a)
  var far = minf(wide * way.length(), 1.5)
  var p = place(up * cos(far) + way.normalized() * sin(far))
  # A line that leaves on one side comes in again on the other.
  if line.size() and absf(line[-1].x - p.x) > size.x * frame().zoom * 0.5:
   if line.size() > 1: out.append(line)
   line = PackedVector2Array()
  line.append(p)
 if line.size() > 1: out.append(line)
 return out
func _draw():
 if not atlas: return
 var g = atlas.globe
 var k = 2.0 if big else 1.0
 graticule()
 for line in sight():
  draw_polyline(line, Color(0.03, 0.08, 0.1, 0.55), 3.4 * k, true)
  draw_polyline(line, Color("f4d698"), 1.5 * k, true)
 var p = place(Vector3(sin(g.lon) * cos(g.lat), sin(g.lat), cos(g.lon) * cos(g.lat)))
 for way in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(p + way * 2.5 * k, p + way * 6.0 * k, Color("fff6da"), 1.4 * k, true)
 if chart_key != key(): chart()
 if not big:
  # The small map has room for dots. The name of a place shows under the pointer, and city states tell theirs wherever it fits.
  var here = under(get_local_mouse_position())
  for m in marks: dot(m)
  for m in marks: if (m.state or near()) and m != here and m.box != null and (here == null or not name_box(here).intersects(m.box)): write(m, m.box, Color("f0e6c8"))
  if here: write(here, name_box(here), Color("fff6da"))
  rim()
 else:
  var font = atlas.ui.BODY
  var near = under(get_local_mouse_position())
  var told = place_name(near, []) if near and near.box == null else null
  for m in marks: dot(m)
  for m in marks:
   # The name of a city under the pointer takes the room of those it would lie on.
   var box = told if m == near and told != null else m.box
   if box == null or told != null and m != near and told.intersects(box): continue
   var foot = Vector2(box.position.x, box.position.y + font.get_ascent(m.px))
   draw_string_outline(font, foot, m.name, HORIZONTAL_ALIGNMENT_LEFT, -1, m.px, 5, Color("0c2226d0"))
   draw_string(font, foot, m.name, HORIZONTAL_ALIGNMENT_LEFT, -1, m.px, Color("fff6da") if m == near else Color("f0e6c8"))
  rim()

## Drawn in far enough there is room for the name of every city.
func near(): return frame().zoom >= 2.0
## A city is a round seal in the colour of its people, a capital a star, a company a small pennant.
func dot(m):
 if not Rect2(Vector2.ZERO, size).grow(8.0).has_point(m.at): return
 if m.get("army", false):
  var h = m.r
  draw_colored_polygon(PackedVector2Array([m.at + Vector2(0, -h - 1.2), m.at + Vector2(h + 1.2, 0), m.at + Vector2(0, h + 1.2), m.at + Vector2(-h - 1.2, 0)]), Color("0c2226"))
  draw_colored_polygon(PackedVector2Array([m.at + Vector2(0, -h), m.at + Vector2(h, 0), m.at + Vector2(0, h), m.at + Vector2(-h, 0)]), m.tone)
  return
 draw_circle(m.at, m.r + 1.3, Color("0c2226"), true, -1.0, true)
 draw_circle(m.at, m.r, m.tone, true, -1.0, true)
 if not m.main: return
 var star = PackedVector2Array()
 for j in 10: star.append(m.at + Vector2.from_angle(-PI / 2.0 + PI * j / 5.0) * m.r * (1.75 if j % 2 == 0 else 0.8))
 draw_polyline(star + PackedVector2Array([star[0]]), Color("0c2226"), 2.2, true)
 draw_colored_polygon(star, Color("ffe9a8"))
## The equator, the tropics, the polar circles and every sixth of the way round, as on a sheet of an atlas.
func graticule():
 var f = frame()
 for lat in [0.0, 0.398, -0.398, 0.917, -0.917]:
  var y = shown(Vector2(0.5, (1.0 - lat) * 0.5)).y
  draw_line(Vector2(0, y), Vector2(size.x, y), Color(1, 0.95, 0.8, 0.16 if lat == 0.0 else 0.08), 1.0)
 for j in 6 * (1 if f.zoom < 2.5 else 2):
  var x = shown(Vector2(j / (6.0 * (1 if f.zoom < 2.5 else 2)), 0.5)).x
  if x > 0.0 and x < size.x: draw_line(Vector2(x, 0), Vector2(x, size.y), Color(1, 0.95, 0.8, 0.08), 1.0)
## A frame: shade that gathers at the edge, and a fine line of gold inside it.
func rim():
 var n = 10 if big else 6
 for j in n: draw_rect(Rect2(Vector2.ONE * j, size - Vector2.ONE * 2.0 * j), Color(0.02, 0.07, 0.09, 0.42 * pow(1.0 - j / float(n), 1.6)), false, 1.0)
 draw_rect(Rect2(Vector2.ONE * 0.5, size - Vector2.ONE), Color("b9a56e", 0.75), false, 1.0)

## The cities of the large map: where each dot stands and the room its name was given, or null where there was none.
func name_box(m):
 var box = place_name(m, [])
 return box if box != null else Rect2(m.at, Vector2.ZERO)
func write(m, box, tone):
 var font = atlas.ui.BODY
 var foot = Vector2(box.position.x, box.position.y + font.get_ascent(m.px))
 draw_string_outline(font, foot, m.name, HORIZONTAL_ALIGNMENT_LEFT, -1, m.px, 4, Color("0c2226d0"))
 draw_string(font, foot, m.name, HORIZONTAL_ALIGNMENT_LEFT, -1, m.px, tone)

var marks = []
var chart_key = []
func key():
 # The ground of another world keeps its towns on the globe itself.
 var f = frame()
 if not "game" in atlas or atlas.game == null: return [size, f.zoom, f.mid]
 var game = atlas.game
 return [size, f.zoom, f.mid, hash(armies().map(func(u): return [u.at, u.owner])), middle(), game.turn, game.active, game.p.seen.size(), hash(game.cities.map(func(c): return [c.at, c.name, c.owner])), hash(states().map(func(q): return [q.at, q.label]))]
## Your companies, and those of others in sight, once there is room for them.
func armies():
 if not near() or big and frame().zoom < 2.0: return []
 var game = atlas.game
 return game.units.filter(func(u): return game.UNITS[u.kind][2] > 0 and (u.owner == game.active or u.at in game.p.vision and not game.Warfare.unseen(game, game.p, u)))
## City states this people has found, still standing.
func states(): return atlas.game.posts.filter(func(q): return q.type in ["Envoy", "Free"] and q.at >= 0 and not q.get("fallen", false) and q.at in atlas.game.p.seen)
## Your own cities choose their room first, then capitals, then the largest.
func chart():
 chart_key = key()
 marks.clear()
 if not "game" in atlas or atlas.game == null: return
 var game = atlas.game
 for c in atlas.by_weight():
  if c.at not in game.p.seen: continue
  var v = game.world.tiles[c.at].p
  var main = game.is_capital(c)
  marks.append({"at": place(v), "name": c.name, "tone": game.hue(game.players[c.owner]),
   "r": (4.5 if main else 3.2) if big else ((2.8 if main else 2.2) + 0.5 * minf(2.0, frame().zoom - 1.0)), "px": (14 if main or c.owner == game.active else 12) if big else 10, "box": null, "state": false, "main": main})
 for q in states():
  var v = game.world.tiles[q.at].p
  marks.append({"at": place(v), "name": q.label, "tone": Color("f0e6c8"), "r": 3.0 if big else 2.2, "px": 12 if big else 10, "box": null, "state": true, "main": false})
 for u in armies(): marks.push_front({"at": place(game.world.tiles[u.at].p) + Vector2(5, -5), "name": "", "tone": game.hue(game.players[u.owner]) if u.owner < game.players.size() else Color("d8d2c0"), "r": 3.0 if big else 2.2, "px": 10, "box": null, "state": false, "main": false, "army": true})
 var full = []
 for m in marks:
  if m.name == "" or not big and not m.state and not near(): continue
  m.box = place_name(m, full)
  if m.box != null: full.append(m.box)
## Room for a name on one of the sides of its dot, clear of other names and dots and inside the map.
func place_name(m, full):
 var s = atlas.ui.BODY.get_string_size(m.name, HORIZONTAL_ALIGNMENT_LEFT, -1, m.px)
 var gap = m.r + 3.0
 var spots = [Vector2(gap, -s.y / 2), Vector2(-gap - s.x, -s.y / 2), Vector2(-s.x / 2, -gap - s.y + 3), Vector2(-s.x / 2, gap - 3),
  Vector2(gap - 2, -s.y), Vector2(gap - 2, 0), Vector2(-gap - s.x + 2, -s.y), Vector2(-gap - s.x + 2, 0)]
 var fits = null
 for v in spots:
  var box = Rect2(m.at + v, s)
  if not Rect2(Vector2.ZERO, size).encloses(box) or full.any(func(q): return q.intersects(box)): continue
  if not marks.any(func(o): return o != m and box.grow(-1).has_point(o.at)): return box
  if fits == null: fits = box
 # Under the pointer a name may cover dots. Otherwise a dot is worth more than a name.
 return fits if full.is_empty() else null
func under(at):
 var best = null
 for m in marks: if m.name != "" and m.at.distance_to(at) < 12.0 and (best == null or m.at.distance_to(at) < best.at.distance_to(at)): best = m
 return best
## The wheel draws the map in and out. A click goes there; held and moved, the view comes along with the pointer.
func _gui_input(event):
 if event is InputEventMouseButton:
  if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
   if event.pressed: zoom(1.25 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8, event.position)
   accept_event()
  elif event.button_index == MOUSE_BUTTON_LEFT:
   if event.pressed:
    holding = true
    moved = false
    from = event.position
   elif holding:
    holding = false
    if not moved:
     look(event.position, 3.2)
     if on_pick.is_valid(): on_pick.call()
   accept_event()
 elif event is InputEventMouseMotion and holding:
  if not moved and event.position.distance_to(from) > 4.0: moved = true
  accept_event()
 elif event is InputEventMagnifyGesture:
  zoom(event.factor, event.position)
  accept_event()
