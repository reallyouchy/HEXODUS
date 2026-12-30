extends Control
## Flat map of explored land. The small one sits in the corner; the large one opens centre screen.
var atlas
var big = false
var on_pick = Callable()
var land
func _ready():
 land = ColorRect.new()
 land.show_behind_parent = true
 land.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(land)
var last = []
## The map is turned so that the first home of whoever looks at it lies in the middle, whatever its longitude.
func middle(): return atlas.mini_mid if "mini_mid" in atlas else 0.0
func place(v): return Vector2(fposmod(atan2(v.x, v.z) / TAU + 0.5 - middle(), 1.0), (1.0 - v.y) * 0.5) * size
func _process(_delta):
 land.size = size
 land.material = atlas.mini_mat if atlas else null
 # The small map only has the view to show, so it waits until that moves.
 var hover = get_local_mouse_position()
 var now = [size, atlas.globe.lon, atlas.globe.lat, atlas.globe.range_now, key(), hover if Rect2(Vector2.ZERO, size).has_point(hover) else null] if atlas else []
 if big or now != last: queue_redraw()
 last = now
func _draw():
 if not atlas: return
 var s = size
 var k = s.x / atlas.SIZE.x
 var g = atlas.globe
 var p = Vector2(fposmod(0.5 + g.lon / TAU - middle(), 1.0) * s.x, (1.0 - sin(g.lat)) * 0.5 * s.y)
 draw_arc(p, clamp(g.range_now * 1.9, 6, 35) * (k * 0.6 if big else 1.0), 0, TAU, 40, Color("f4d698"), 1.4 * (2.0 if big else 1.0), true)
 draw_circle(p, 2 * (2.0 if big else 1.0), Color.WHITE)
 if chart_key != key(): chart()
 if not big:
  # The small map has room for dots. The name of a place shows under the pointer, and city states tell theirs wherever it fits.
  var here = under(get_local_mouse_position())
  for m in marks:
   draw_circle(m.at, m.r, Color("0c2226"))
   draw_circle(m.at, m.r - 0.8, m.tone)
  for m in marks: if m.state and m != here and m.box != null and (here == null or not name_box(here).intersects(m.box)): write(m, m.box, Color("f0e6c8"))
  if here: write(here, name_box(here), Color("fff6da"))
 else:
  var font = atlas.ui.BODY
  var near = under(get_local_mouse_position())
  var told = place_name(near, []) if near and near.box == null else null
  for m in marks:
   draw_circle(m.at, m.r + 1.2, Color("0c2226"))
   draw_circle(m.at, m.r, m.tone)
  for m in marks:
   # The name of a city under the pointer takes the room of those it would lie on.
   var box = told if m == near and told != null else m.box
   if box == null or told != null and m != near and told.intersects(box): continue
   var foot = Vector2(box.position.x, box.position.y + font.get_ascent(m.px))
   draw_string_outline(font, foot, m.name, HORIZONTAL_ALIGNMENT_LEFT, -1, m.px, 5, Color("0c2226d0"))
   draw_string(font, foot, m.name, HORIZONTAL_ALIGNMENT_LEFT, -1, m.px, Color("fff6da") if m == near else Color("f0e6c8"))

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
 if not "game" in atlas or atlas.game == null: return [size]
 var game = atlas.game
 return [size, middle(), game.turn, game.active, game.p.seen.size(), hash(game.cities.map(func(c): return [c.at, c.name, c.owner])), hash(states().map(func(q): return [q.at, q.label]))]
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
   "r": (4.5 if main else 3.0) if big else 2.2, "px": (14 if main or c.owner == game.active else 12) if big else 10, "box": null, "state": false})
 for q in states():
  var v = game.world.tiles[q.at].p
  marks.append({"at": place(v), "name": q.label, "tone": Color("f0e6c8"), "r": 3.0 if big else 2.2, "px": 12 if big else 10, "box": null, "state": true})
 var full = []
 for m in marks:
  if not big and not m.state: continue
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
 for m in marks: if m.at.distance_to(at) < 12.0 and (best == null or m.at.distance_to(at) < best.at.distance_to(at)): best = m
 return best
func _gui_input(event):
 if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
  var g = atlas.globe
  g.focus_lat = asin(clamp(1.0 - 2 * event.position.y / size.y, -1.0, 1.0))
  g.focus_lon = (event.position.x / size.x - 0.5 + middle()) * TAU
  g.glide = 3.2
  g.auto_orbit = true
  if on_pick.is_valid(): on_pick.call()
