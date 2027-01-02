extends Control
## The names on the space maps, drawn like the name plates of cities on the ground: one plate for each place, with its signs
## in a row behind the name. A plate never covers another. The more a place means to you, the sooner its plate is set.
const Lens = preload("res://src/ui/skylens.gd")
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

func clear():
 rows = {}
 guests = []
 hubs = {}

# ---- settled places and the units over them, shown as cities and units are on the ground

const Arms = preload("res://src/heraldry.gd")
const ENEMY = Color("ff5a4e")
## Ships of peoples who are not players: {node, kind, name, col, foe, hp, place}.
var guests = []
## Your own stations on this map: {place: the craft that stands for it, or null at home}.
var hubs = {}
## What can be clicked: [{at, uid, hub, place, icon, col, deep, hp, n, words}], as last drawn.
var badges = []
var plates_at = {}

## Every settled place wears the plate of a city: its people before the name, and what is being made after it.
func settle(scale):
 var sim = map.sim
 if sim == null: return
 var R = sim.Realms
 var T = sim.Townships
 for f in [sim.p] + sim.players.filter(func(o): return o != sim.p and o.has("realm")):
  if not f.has("space") or not f.has("stars"): continue
  var mine = f == sim.p
  var spots = {}
  if mine: spots[R.home_of(sim, scale)] = true
  if f.has("realm"): for k in R.stations(f): spots[k] = true
  if f.has("realm"): for e in T.places(sim, f): if e[0] == scale: spots[e[1]] = true
  for k in spots:
   if not map.nodes.has(k) or not mine and not R.probed(sim, sim.p, scale, k) or rows.has(k) and rows[k].has("city"): continue
   if mine and not f.has("realm"): R.state(f)
   var n = T.people(sim, f, scale, k)
   if R.home(sim, k): n = sim.towns(f.id).reduce(func(a, c): return a + c.pop, 0)
   var line = R.queue(f, k).filter(func(j): return j.due >= 0) if mine else []
   if not rows.has(k): put(k, k, sim.hue(f).lightened(0.3), 1)
   rows[k].rank = mini(rows[k].rank, 1 if mine else 2)
   rows[k].city = {"who": f.id, "folk": int(n), "part": 1.0 if R.home(sim, k) else n - floorf(n), "job": line[0] if line else null, "mine": mine}
   if mine and not hubs.has(k): hubs[k] = null

## Where a unit or a station stands on the screen, or null behind the camera.
func spot_of(node):
 if not is_instance_valid(node) or not node.is_inside_tree() or not node.visible or map.cam.is_position_behind(node.global_position): return null
 return map.cam.unproject_position(node.global_position)

func room(at): return Rect2(10, 100, 1420, 690).has_point(at) and (map.bare or not UNDER.any(func(q): return q.grow(14).has_point(at))) and not badges.any(func(b): return b.at.distance_to(at) < 34.0)

## Each unit has its badge over it. Where the ships lie too close together the badges stand in rows under the place, so
## that every one of them can be clicked. A crowd far off is one badge with a number until its place is chosen.
func lay_badges():
 badges = []
 var sim = map.sim
 if sim == null: return
 var by = {}
 var add = func(e):
  var k = e.place if e.place != "" else "·%d" % e.uid
  if not by.has(k): by[k] = []
  by[k].append(e)
 for k in hubs: if map.nodes.has(k): add.call({"node": hubs[k] if hubs[k] else map.nodes[k], "uid": -1, "hub": true, "place": k, "icon": sim.Emblems.of(sim.Armada.STATIONS[map.realm_scale()]), "col": Color("ffdc78"), "deep": Arms.deep(sim, sim.p.id), "hp": 100, "n": 1, "force": 1, "who": sim.p.id,
  "words": "%s   ·   click to open it" % preload("res://src/ui/bodyinfo.gd").station(sim, map.realm_scale(), k)})
 for f in sim.players: if f.has("realm"): for s in sim.Realms.state(f).fleet:
  if not map.crew.has(s.unit.uid) or not Lens.show.units and s.unit.uid != map.held: continue
  var foe = f.id != sim.p.id and (f.id in sim.p.war or sim.p.id in f.war)
  # Whoever is fighting is seen and not labelled.
  if is_instance_valid(map.watched) and not map.crew[s.unit.uid].visible: continue
  add.call({"node": map.crew[s.unit.uid], "unit": s.unit, "uid": s.unit.uid, "hub": false, "place": "" if s.to else s.at, "icon": sim.Emblems.of(sim.title(s.unit.kind)), "col": ENEMY if foe else sim.hue(f), "deep": Color("5a1814") if foe else Arms.deep(sim, f.id), "hp": s.unit.hp, "n": 1, "force": s.unit.get("force", 1), "who": f.id,
   "words": "%s%s   ·   %d HP%s" % [sim.unit_name(s.unit), "" if f.id == sim.p.id else "   ·   " + sim.label(f.id), s.unit.hp, "   ·   to " + sim.Armada.goal_of(s) if s.to else ""]})
 if Lens.show.units: for g in guests: if not is_instance_valid(map.watched) or is_instance_valid(g.node) and g.node.visible: add.call({"node": g.node, "unit": g.get("unit"), "uid": -2, "hub": false, "place": g.place, "icon": sim.Emblems.of(g.kind), "col": ENEMY if g.foe else g.col, "deep": Color("5a1814") if g.foe else g.col.darkened(0.7), "hp": g.hp, "n": 1, "force": 1, "who": g.name, "words": "%s   ·   %s   ·   %d HP" % [sim.title(g.kind), g.name, g.hp]})
 var order = by.keys()
 order.sort_custom(func(a, b): return int(a == map.selected) > int(b == map.selected))
 for k in order:
  var all = by[k]
  var hub = spot_of(map.nodes[k]) if map.nodes.has(k) else null
  var wide = map.clearance(k) if hub != null else 0.0
  var close_ = hub != null
  if hub != null: for e in all:
   var v = spot_of(e.node)
   if v != null and e.node != map.nodes[k] and v.distance_to(hub) > 66.0: close_ = false
  if close_:
   if all.size() > 4 and k != map.selected and not all.any(func(e): return e.uid == map.held and map.held >= 0):
    var one = {}
    for e in all:
     var key = [e.who, e.hub]
     if one.has(key): one[key].n += 1
     else: one[key] = e
    all = one.values()
   var row = 7
   for j in all.size():
    var here = mini(row, all.size() - row * (j / row))
    set_badge(all[j], hub + Vector2(35.0 * (j % row - (here - 1) / 2.0), wide + 20.0 + 35.0 * (j / row)), null)
  else:
   for e in all:
    var v = spot_of(e.node)
    if v == null: continue
    # At home the station has no craft of its own on the map: its badge stands beside the world.
    var from = hub + Vector2(0, wide + 20.0) if e.hub and e.node == map.nodes.get(k) else v - Vector2(0, 28)
    set_badge(e, from, v)

const PLACES = [Vector2(0, 0), Vector2(35, 0), Vector2(-35, 0), Vector2(0, -35), Vector2(35, -35), Vector2(-35, -35), Vector2(70, 0), Vector2(-70, 0), Vector2(0, 62), Vector2(35, 62), Vector2(-35, 62), Vector2(70, -35), Vector2(-70, -35)]
func set_badge(e, from, foot):
 for d in PLACES: if room(from + d):
  e.at = from + d
  e.foot = foot if d != Vector2.ZERO else null
  badges.append(e)
  return

## A badge stands for a model too small to read, and fades once the camera is close enough to see the thing itself.
func faint(e):
 if e.uid >= 0 and e.uid == map.held or pointed_at == e or e.n > 1 or e.node == map.nodes.get(e.place) or not is_instance_valid(e.node): return 1.0
 return 1.0 - 0.85 * smoothstep(34.0, 80.0, map.seen_as(e.node))
func draw_badge(e_):
 var see = faint(e_)
 var e = e_
 if see < 1.0:
  e = e_.duplicate()
  for k in ["deep", "col"]: e[k] = Color(e[k], e[k].a * see)
 var pos = e.at
 if e.foot != null: draw_line(pos, e.foot, Color(e.col, 0.55), 1.4, true)
 var lit = e.uid >= 0 and e.uid == map.held
 if e.hub:
  # A station is a settlement and not a unit, so it is square.
  draw_style_box(ui.box(e.deep, Color("fff0b8") if pointed_at == e_ else e.col, 7, 2), Rect2(pos - Vector2.ONE * 16.0, Vector2.ONE * 32.0))
 else:
  draw_circle(pos, 16, e.deep)
  draw_arc(pos, 15, 0, TAU, 30, Color(e.col, 0.28), 2.4, true)
  draw_arc(pos, 15, -PI / 2, TAU * e.hp * 0.01 - PI / 2, 30, e.col, 2.4, true)
 picture(e.icon, pos, 22, Color(ui.PALE, see))
 if e.force > 1: for j in int(e.force):
  var dot = pos + Vector2((j - (e.force - 1) * 0.5) * 8.0, 16)
  draw_circle(dot, 4.2, ui.INK)
  draw_circle(dot, 3.0, ui.GOLD)
 if lit:
  draw_arc(pos, 18.5, 0, TAU, 30, ui.PALE, 1.8, true)
  draw_colored_polygon([pos + Vector2(-5, 19), pos + Vector2(5, 19), pos + Vector2(0, 26)], ui.PALE)
 if e.n > 1:
  draw_circle(pos + Vector2(12, 11), 8.5, ui.INK)
  draw_arc(pos + Vector2(12, 11), 8.5, 0, TAU, 20, e.col, 1.4, true)
  draw_string(ui.BODY, pos + Vector2(3, 15.5), str(e.n), HORIZONTAL_ALIGNMENT_CENTER, 18, 12, ui.PALE)

func picture(k, at, px, tone):
 if ui.art(k): draw_texture_rect(ui.art(k), Rect2(at - Vector2.ONE * px / 2.0, Vector2.ONE * px), false, tone)

## The badge under a point, or null.
var pointed_at = null
func badge_at(pt):
 for j in range(badges.size() - 1, -1, -1): if badges[j].at.distance_to(pt) < 18.0: return badges[j]
 return null
## The place whose name plate lies under a point, or "".
func plate_at(pt):
 for k in plates_at: if plates_at[k].has_point(pt): return k
 return ""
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
 var shut = map.hidden.is_valid() and map.hidden.call(pt)
 pointed_at = null if shut else badge_at(pt)
 pointed = "" if shut or pointed_at != null else map.pick(pt)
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
 if r.has("city"):
  var w = ui.BODY.get_string_size(r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 18
  for s in signs: w += 25 + (ui.BODY.get_string_size(str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 3 if s[2] > 1 else 0.0)
  return w
 var w = ui.BODY.get_string_size(r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15 if r.rank < 5 else 13).x + 18
 for s in signs: w += 23 + (ui.BODY.get_string_size(str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 3 if s[2] > 1 else 0.0)
 return w

func _draw():
 set_down = []
 plates_at = {}
 if ui == null: return
 # The colours of the chosen lens lie round the places themselves.
 var tone = Lens.tints(map.sim, map, map.realm_scale()) if map.sim else {}
 for k in tone: if map.nodes.has(k) and not map.cam.is_position_behind(map.nodes[k].global_position):
  var mid = map.cam.unproject_position(map.nodes[k].global_position)
  if not Rect2(-40, -40, 1520, 890).has_point(mid): continue
  var r_ = map.clearance(k) - 4.0
  draw_circle(mid, r_, Color(tone[k], 0.12))
  draw_arc(mid, r_, 0, TAU, 40, Color(tone[k], 0.9), 2.4, true)
 lay_badges()
 for e in badges: set_down.append(Rect2(e.at - Vector2.ONE * 17.0, Vector2.ONE * 34.0))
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
  if not Lens.show.names and k != chosen and k != pointed: continue
  for signs in [r.signs, []] if r.signs and Lens.show.signs else [[]]:
   var w = wide(r, signs)
   for d in [Vector2(0, -off - 16), Vector2(0, off + 16), Vector2(off + w / 2 + 6, 0), Vector2(-off - w / 2 - 6, 0), Vector2(off + w / 2, -off - 30), Vector2(-off - w / 2, -off - 30), Vector2(off + w / 2, off + 30), Vector2(-off - w / 2, off + 30)]:
    var box = Rect2(pt + d - Vector2(w / 2, 13), Vector2(w, 26))
    if not map.bare and UNDER.any(func(q): return q.has_point(box.get_center())): continue
    # Room for the ring with its people before the name and the ring of its work behind it.
    var whole = Rect2(box.position - Vector2(36, 0), box.size + Vector2(36 + (56 if r.city.job else 0), 0)) if r.has("city") else box
    if set_down.any(func(q): return q.grow(4).intersects(whole)): continue
    if r.has("city"): show_city(r, box, signs, pt, k == chosen)
    else: show_(r, box, signs, pt, k == chosen)
    set_down.append(whole)
    plates_at[k] = whole
    done = true
    break
   if done: break
 for e in badges: draw_badge(e)
 if pointed_at != null:
  var w = ui.BODY.get_string_size(pointed_at.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 20
  var at_ = Vector2(clampf(pointed_at.at.x - w / 2.0, 8, 1432 - w), pointed_at.at.y + 24)
  draw_style_box(ui.box(Color(ui.INK, 0.96), ui.LINE, 5, 1), Rect2(at_, Vector2(w, 25)))
  draw_string(ui.BODY, at_ + Vector2(10, 17), pointed_at.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ui.PALE)

## The plate of a settled place, the same as a city's on the ground.
func show_city(r, box, signs, pt, chosen):
 var sim = map.sim
 var c = r.city
 var rim = Arms.main(sim, c.who)
 if absf(box.get_center().x - pt.x) > 4.0: draw_line(Vector2(clampf(pt.x, box.position.x, box.end.x), clampf(pt.y, box.position.y, box.end.y)), pt, Color(rim, 0.55), 1.2, true)
 draw_style_box(ui.box(Color(Arms.deep(sim, c.who), 0.94), Color("ffdc78") if chosen else rim, 6, 2), box)
 for j in r.hues.size() if r.hues.size() > 1 else 0:
  var part = (box.size.x - 10.0) / r.hues.size()
  draw_rect(Rect2(box.position.x + 5 + j * part, box.end.y - 4, part - 1.5, 3), r.hues[j])
 var x = box.position.x + 9
 draw_string(ui.BODY, Vector2(x, box.position.y + 18), r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ui.PALE)
 x += ui.BODY.get_string_size(r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 5
 for s in signs:
  picture(s[0], Vector2(x + 10, box.get_center().y), 20, s[1])
  x += 23
  if s[2] > 1:
   draw_string(ui.BODY, Vector2(x - 1, box.position.y + 18), str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, s[1])
   x += ui.BODY.get_string_size(str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 3
  x += 2
 var hub = Vector2(box.position.x - 17, box.get_center().y)
 ring_(hub, c.part, Color("aed776"))
 draw_string(ui.BODY, hub + Vector2(-13, 5), str(c.folk) if c.folk < 1000 else "%dk" % (c.folk / 1000), HORIZONTAL_ALIGNMENT_CENTER, 26, 13 if c.folk < 100 else 11, ui.PALE)
 if c.job:
  hub.x = box.end.x + 19
  ring_(hub, float(sim.turn - c.job.since) / maxf(1.0, c.job.due - c.job.since), ui.SEA)
  picture(sim.Emblems.of(sim.Realms.STRUCTURES[c.job.kind][7] if sim.Realms.STRUCTURES.has(c.job.kind) else c.job.kind), hub, 17, ui.PALE)
  draw_string(ui.BODY, hub + Vector2(18, 5), str(maxi(1, c.job.due - sim.turn)), HORIZONTAL_ALIGNMENT_LEFT, 30, 13, ui.SEA)
func ring_(hub, part, tone):
 draw_circle(hub, 15, Color("0d2b30e8"))
 draw_arc(hub, 13, 0, TAU, 40, Color(0, 0, 0, 0.5), 3.5, true)
 draw_arc(hub, 13, -PI / 2, -PI / 2 + TAU * clampf(part, 0.0, 1.0), 40, tone, 3.5, true)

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
  if ui.art(s[0]): draw_texture_rect(ui.art(s[0]), Rect2(x, y + 4, 18, 18), false, s[1])
  x += 21
  if s[2] > 1:
   draw_string(ui.BODY, Vector2(x - 1, y + 18), str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, s[1])
   x += ui.BODY.get_string_size(str(s[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 3
  x += 2
