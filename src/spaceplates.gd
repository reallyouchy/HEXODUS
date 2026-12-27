extends Control
## The names on the space maps, drawn like the name plates of cities on the ground: one plate for each place, with its signs
## in a row behind the name. A plate never covers another. The more a place means to you, the sooner its plate is set.
var map
var ui
## Each place: name, colour of its owner, rank (the lowest is set first, 5 and over is a bare name) and signs [icon, colour, count].
var rows = {}
var set_down = []
## Where panels stand. A name there could not be read.
const UNDER = [Rect2(18, 116, 340, 504), Rect2(1082, 114, 340, 520)]
const FREE = Rect2(366, 112, 708, 520)

func _ready():
 size = Vector2(1440, 810)
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 name = "Plates"

func clear(): rows = {}
func put(k, words, col, rank):
 if rows.has(k) and rows[k].rank <= rank: return
 rows[k] = {"name": words, "col": col, "rank": rank, "signs": rows[k].signs if rows.has(k) else [], "hues": []}
## Another sign behind the name. The same sign twice becomes a number.
func sign_(k, icon, col, n = 1):
 if not rows.has(k): put(k, k, Color("d9e4ee"), 4)
 for s in rows[k].signs: if s[0] == icon and s[1] == col:
  s[2] += n
  return
 rows[k].signs.append([icon, col, n])
 rows[k].rank = mini(rows[k].rank, 4)

func _process(_delta):
 visible = map.visible and map.names_on()
 if not visible: return
 var pt = get_local_mouse_position()
 pointed = "" if map.hidden.is_valid() and map.hidden.call(pt) else map.pick(pt)
 queue_redraw()

## Four small triangles that circle a place and point at it: the place the pointer is close to, and the fleet in hand.
var pointed = ""
func pointers(pt, near, size, col):
 if not get_viewport_rect().grow(60.0).has_point(pt): return
 var turn = Time.get_ticks_msec() * 0.0012
 for j in 4:
  var way = Vector2.from_angle(turn + j * PI / 2.0)
  var side = way.orthogonal() * size * 0.55
  var tip = pt + way * near
  var shape = PackedVector2Array([tip, tip + way * size + side, tip + way * size - side])
  draw_colored_polygon(shape, col)
  shape.append(tip)
  draw_polyline(shape, Color(0.02, 0.04, 0.08, 0.8), 1.0, true)

func wide(r, signs):
 var w = ui.BODY.get_string_size(r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15 if r.rank < 5 else 13).x + 18
 for s in signs: w += 23 + (ui.BODY.get_string_size(str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 3 if s[2] > 1 else 0.0)
 return w

func _draw():
 set_down = []
 if ui == null: return
 if map.nodes.has(pointed) and not map.cam.is_position_behind(map.nodes[pointed].global_position):
  pointers(map.cam.unproject_position(map.nodes[pointed].global_position), map.clearance(pointed) - 7.0, 10.0, Color("ffe08a"))
 var ship = map.crew.get(map.held)
 if is_instance_valid(ship) and ship.is_visible_in_tree() and not map.cam.is_position_behind(ship.global_position):
  pointers(map.cam.unproject_position(ship.global_position), 13.0, 8.0, Color("86f2e0"))
 var order = rows.keys().filter(func(k): return map.nodes.has(k) and (rows[k].rank < 5 or map.near(k)))
 var at = {}
 var chosen = map.selected
 for k in order:
  var v = map.nodes[k].global_position
  if map.cam.is_position_behind(v): continue
  var pt = map.cam.unproject_position(v)
  if Rect2(0, 60, 1440, 750).has_point(pt): at[k] = pt
 order = at.keys()
 order.sort_custom(func(a, b):
  var ra = -1 if a == chosen else rows[a].rank
  var rb = -1 if b == chosen else rows[b].rank
  return ra < rb if ra != rb else at[a].distance_squared_to(FREE.get_center()) < at[b].distance_squared_to(FREE.get_center()))
 for k in order:
  var r = rows[k]
  var pt = at[k]
  var off = map.clearance(k)
  var done = false
  # With its signs if there is room, else the name alone, else nothing until the camera comes nearer.
  for signs in [r.signs, []] if r.signs else [[]]:
   var w = wide(r, signs)
   for d in [Vector2(0, -off - 16), Vector2(0, off + 16), Vector2(off + w / 2 + 6, 0), Vector2(-off - w / 2 - 6, 0), Vector2(off + w / 2, -off - 30), Vector2(-off - w / 2, -off - 30), Vector2(off + w / 2, off + 30), Vector2(-off - w / 2, off + 30)]:
    var box = Rect2(pt + d - Vector2(w / 2, 13), Vector2(w, 26))
    if not map.bare and UNDER.any(func(q): return q.has_point(box.get_center())): continue
    if set_down.any(func(q): return q.grow(4).intersects(box)): continue
    show_(r, box, signs, pt, k == chosen)
    set_down.append(box)
    done = true
    break
   if done: break

func show_(r, box, signs, pt, chosen):
 var x = box.position.x + 9
 var y = box.position.y
 if r.rank < 5 or chosen:
  if absf(box.get_center().x - pt.x) > 4.0: draw_line(Vector2(clampf(pt.x, box.position.x, box.end.x), clampf(pt.y, y, box.end.y)), pt, Color(r.col, 0.55), 1.2, true)
  draw_style_box(ui.box(Color(ui.INK, 0.94), Color("ffdc78") if chosen else r.col, 6, 2 if chosen else 1), box)
  # Along its foot, the colour of everyone who holds part of the place.
  for j in r.hues.size():
   var part = (box.size.x - 10.0) / r.hues.size()
   draw_rect(Rect2(box.position.x + 5 + j * part, box.end.y - 4, part - (1.5 if j < r.hues.size() - 1 else 0.0), 3), r.hues[j])
 else: draw_string_outline(ui.BODY, Vector2(x, y + 18), r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color(0.01, 0.03, 0.06, 0.85))
 draw_string(ui.BODY, Vector2(x, y + 18), r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15 if r.rank < 5 else 13, ui.PALE if r.rank < 5 else Color(r.col, 0.9))
 x += ui.BODY.get_string_size(r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15 if r.rank < 5 else 13).x + 5
 for s in signs:
  if not ui.icons.has(s[0]): ui.icons[s[0]] = load("res://art/icons/%s.svg" % s[0])
  if ui.icons[s[0]]: draw_texture_rect(ui.icons[s[0]], Rect2(x, y + 4, 18, 18), false, s[1])
  x += 21
  if s[2] > 1:
   draw_string(ui.BODY, Vector2(x - 1, y + 18), str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, s[1])
   x += ui.BODY.get_string_size(str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 3
  x += 2
