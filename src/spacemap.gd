extends Control
## The small map beyond the planet: orbits from above, the disc of the galaxy, or the web. Click it to choose a place.
const Lens = preload("res://src/ui/skylens.gd")
var app
var spots = []

func _ready(): mouse_filter = Control.MOUSE_FILTER_STOP
func _process(_d): queue_redraw()

## The deep sky behind the small map: dark at the edges and a little lighter in the middle, with faint stars.
func backdrop(mid):
 draw_rect(Rect2(Vector2.ZERO, size), Color("070f1c"))
 for k in 6:
  var f = 1.0 - k / 6.0
  draw_circle(mid, size.y * 0.62 * f, Color(0.16, 0.24, 0.4, 0.07))
 var rng = RandomNumberGenerator.new()
 rng.seed = 77
 for k in int(size.x * size.y / 900.0): draw_circle(Vector2(rng.randf() * size.x, rng.randf() * size.y), 0.6 + rng.randf() * 0.5, Color(0.8, 0.86, 1.0, 0.12 + rng.randf() * 0.25))

## Land held by each people, as a soft field of its colour round each place it has settled, edged in a brighter line.
func territory(scale):
 var sim = app.sim
 var view = app.space_view()
 var u = minf(size.y / 118.0, 2.2)
 var seats = preload("res://src/domains.gd").seats(sim, view, scale)
 # Fields of one people that touch melt into one, with a single line round the whole.
 var key = [scale, u]
 var all = []
 for s in seats: for e in spots: if e[1] == s[0]:
  all.append([e[0], s[1], s[2]])
  key.append_array([Vector2i(e[0]), s[1], s[2]])
  break
 if hash(key) != melted_for:
  melted_for = hash(key)
  melted = melt(all, (9.0 if scale == "planetary" else 7.5) * u)
 for m in melted:
  if m[1]: RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), PackedInt32Array(range(m[1].size())), m[1], PackedColorArray([Color(m[0], 0.13)]))
  for line in m[2]: draw_polyline(line, Color(m[0].lightened(0.25), 0.9), 1.2 * u, true)

## The joined fields: [colour, triangles, closed outlines]. Each spot belongs to whoever has the nearest place, and a field
## swells a little toward its own neighbours, so that near ones run together.
var melted = []
var melted_for = 0
func melt(all, r):
 var out = []
 var g = maxf(2.0, r / 4.0)
 var by = {}
 for e in all:
  # A player is known by a number and a people of the stars by a name.
  e[1] = str(e[1])
  if not by.has(e[1]): by[e[1]] = []
  by[e[1]].append(e)
 var pull = func(list, p):
  var sum = 0.0
  for e in list: sum += pow(r * r / maxf(1.0, e[0].distance_squared_to(p)), 1.6)
  return sum
 for who in by:
  var mine = by[who]
  var rest = all.filter(func(e): return e[1] != who)
  var grid = {}
  for e in mine:
   var c = Vector2i((e[0] / g).floor())
   for y in range(-8, 9): for x in range(-8, 9):
    var q = c + Vector2i(x, y)
    if grid.has(q): continue
    var p = Vector2(q) * g
    # Several peoples at one place each keep a share of it.
    var twin = rest.filter(func(o): return o[0].distance_to(p) < r * 1.8)
    grid[q] = minf(pull.call(mine, p) - 1.0, pull.call(mine, p) - pull.call(twin, p) + (0.01 if twin.is_empty() else 0.0))
  var tris = PackedVector2Array()
  var bits = []
  for q in grid:
   var at = [q, q + Vector2i(1, 0), q + Vector2i(1, 1), q + Vector2i(0, 1)]
   if not at.all(func(c): return grid.has(c)): continue
   var poly = PackedVector2Array()
   var cut = []
   for k in 4:
    var a = grid[at[k]]
    var b = grid[at[(k + 1) % 4]]
    var pa = Vector2(at[k]) * g
    var pb = Vector2(at[(k + 1) % 4]) * g
    if a > 0.0: poly.append(pa)
    if (a > 0.0) != (b > 0.0):
     var v = pa.lerp(pb, a / (a - b))
     poly.append(v)
     cut.append(v)
   if poly.size() >= 3 and cut.size() < 4 and Rect2(Vector2.ZERO, size).has_point(poly[0]):
    for k in range(1, poly.size() - 1): tris.append_array([poly[0], poly[k], poly[k + 1]])
   if cut.size() == 2 and Rect2(Vector2.ZERO, size).has_point(cut[0]): bits.append(PackedVector2Array(cut))
  out.append([mine[0][2], tris, bits])
 return out

func _draw():
 spots = []
 var sim = app.sim
 var mid = size / 2.0
 # Opened large, marks grow a little, never as much as the map does.
 var u = minf(size.y / 118.0, 2.2)
 backdrop(mid)
 var f = sim.p
 var r = sim.Realms.state(f)
 var view = app.space_view()
 match app.mode:
  "solar":
   var sys = app.orrery.system
   var far = 1.0
   for b in sys.bodies: far = maxf(far, app.orrery.scale_au(b.a))
   var k = (size.y / 2.0 - 5.0) / far
   var flat = Vector2(size.x / size.y, 1.0)
   draw_circle(mid, 7.0 * u, Color(1.0, 0.85, 0.5, 0.18))
   draw_circle(mid, 3.5 * u, Color("ffd98a"))
   spots.append([mid, sys.key])
   for b in sys.bodies:
    var p = app.orrery.body_pos(b, app.orrery.shown_turn)
    if b.kind == "Belt":
     draw_polyline(oval(mid, flat * app.orrery.scale_au(b.a) * k), Color(0.7, 0.62, 0.5, 0.45), 2.5)
     spots.append([mid + Vector2(app.orrery.scale_au(b.a) * k * flat.x, 0), b.name])
     continue
    if not b.has("ecc"): draw_polyline(oval(mid, flat * app.orrery.scale_au(b.a) * k), Color(0.5, 0.7, 0.85, 0.22), 1.0)
    var at = mid + Vector2(p.x, p.z) * k * flat
    draw_circle(at, (3.4 if b.radius > 0.5 else 2.4) * u, Color("7deedb") if b.home else Color(sys.KINDS.get(b.kind, "b7aea4")))
    if u > 1.5: draw_string(app.ui.BODY, at + Vector2(6, -4) * u, b.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.85, 0.9, 1.0, 0.7))
    spots.append([at, b.name])
  "galaxy":
   var k = size.y / 2.0 / 50000.0
   var flat = Vector2(size.x / size.y * 0.92, 1.0)
   for s in sim.galaxy.inside(view.gal):
    var p = view.at_star(s) * 1000.0
    var at = mid + Vector2(p.x, p.z) * k * flat
    var own = sim.Realms.held(sim, f, s.name)
    draw_circle(at, (2.6 if own else 1.3) * minf(u, 2.0), Color("7deedb") if own else (Color(0.9, 0.94, 1.0, 0.85) if f.stars.probed.has(s.name) else Color(0.6, 0.7, 0.85, 0.4)))
    spots.append([at, s.name])
  _:
   var far = 1.0
   for g in sim.cosmos.galaxies: far = maxf(far, Vector2(g.pos.x, g.pos.z).length())
   var k = (size.y / 2.0 - 4.0) / far
   var flat = Vector2(size.x / size.y, 1.0)
   for e in sim.cosmos.filaments: draw_line(mid + Vector2(sim.cosmos.nodes[e[0]].x, sim.cosmos.nodes[e[0]].z) * k * flat, mid + Vector2(sim.cosmos.nodes[e[1]].x, sim.cosmos.nodes[e[1]].z) * k * flat, Color(0.6, 0.5, 0.9, 0.3), 1.0)
   for g in sim.cosmos.galaxies:
    var at = mid + Vector2(g.pos.x, g.pos.z) * k * flat
    draw_circle(at, 1.5 * minf(u, 2.0), Color("7deedb") if g.name == "Home galaxy" else Color(0.9, 0.86, 1.0, 0.7))
    spots.append([at, g.name])
 var tone = Lens.tints(sim, view, view.realm_scale())
 for e in spots: if tone.has(e[1]):
  draw_circle(e[0], 6.5 * minf(u, 1.6), Color(tone[e[1]], 0.35))
  draw_circle(e[0], 3.2 * minf(u, 1.6), tone[e[1]])
 if Lens.show.borders: territory({"solar": "planetary", "galaxy": "stellar"}.get(app.mode, "galactic"))
 # Your fleets, and whoever you are fighting.
 if Lens.show.units: for o in sim.players: if o.has("realm") and (o.id == f.id or o.id in f.war): for s in o.realm.fleet:
  if s.scale != {"solar": "planetary", "galaxy": "stellar"}.get(app.mode, "galactic"): continue
  for e in spots: if e[1] == s.at: draw_rect(Rect2(e[0] + Vector2(4, -6), Vector2(4, 4)), Color("ffdc78") if o.id == f.id else Color("ff6a50"))
 var scale_ = {"solar": "planetary", "galaxy": "stellar"}.get(app.mode, "galactic")
 for n in sim.Starfolk.ours(sim, scale_): if sim.Starfolk.known(sim, f, n):
  var row = sim.Starfolk.row(sim, n)
  for e in spots: if e[1] in row.stars or e[1] == row.seat: draw_circle(e[0], 2.6, Color(row.color))
 if Lens.show.storms: for t in sim.Tempests.all(sim): if t.scale == scale_ and sim.Tempests.seen(sim, f, t): for e in spots: if e[1] == t.place: draw_arc(e[0], 8.0, 0, TAU, 24, Color(sim.Tempests.KINDS[t.kind][10]), 2.0, true)
 for e in spots: if e[1] == view.selected: for j in 4:
  # The same four pointers as on the map itself.
  var way = Vector2.from_angle(j * PI / 2.0 + PI / 4.0)
  draw_colored_polygon(PackedVector2Array([e[0] + way * 4.0, e[0] + way * 9.0 + way.orthogonal() * 2.8, e[0] + way * 9.0 - way.orthogonal() * 2.8]), Color("ffdc78"))
 for k in r.raid: for e in spots: if e[1] == k: draw_arc(e[0], 9.0, 0, TAU, 24, Color("ff5a40"), 1.5, true)

func oval(mid, r):
 var out = PackedVector2Array()
 for k in 49: out.append(mid + Vector2(cos(TAU * k / 48.0) * r.x, sin(TAU * k / 48.0) * r.y))
 return out

func _gui_input(e):
 if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
 var best = ""
 var dist = 24.0
 for s in spots:
  var d = s[0].distance_to(e.position)
  if d < dist:
   dist = d
   best = s[1]
 if best: app.pick_place(best)
 accept_event()
