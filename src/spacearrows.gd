extends Control
## The arrows of the space maps, drawn as on the ground: a line of dots along the way with the turns at each stop, a
## bold arrow for fleets under way and for attacks, and arrows both ways along trade and supply routes. Every point is
## found again each frame from where the worlds stand, so the arrows stay on them while they go round their suns.
var app
var ui

func _ready():
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 name = "SpaceArrows"

func _process(_d):
 visible = app != null and app.mode in ["solar", "galaxy", "cosmos"] and app.modal == ""
 if visible: queue_redraw()

func at(view, k):
 if not view.nodes.has(k): return null
 var v = view.spot_at(k)
 if view.cam.is_position_behind(v): return null
 return view.cam.unproject_position(v)

func screen(view, v):
 if view.cam.is_position_behind(v): return null
 return view.cam.unproject_position(v)

## A curved arrow between two points on the screen, bowed a little to one side, as the routes on the ground are.
func bow(a, b, tone, wide, head = true, both = false, dotted = false):
 # Two places that fall on the same spot of the screen have no way between them to draw.
 if a.distance_to(b) < 2.0: return
 var side = (b - a).orthogonal().normalized() * a.distance_to(b) * 0.08
 var line = PackedVector2Array()
 for k in 33:
  var f = k / 32.0
  line.append(a.lerp(b, f) + side * sin(f * PI))
 if dotted:
  for k in range(2, 31, 2): draw_circle(line[k], wide * 0.75, tone)
 else:
  draw_polyline(line, Color(0.02, 0.05, 0.08, 0.7), wide + 3.0, true)
  draw_polyline(line, tone, wide, true)
 var big = 9.0 + wide
 for end in ([0, 1] if both else [1]):
  if not head: break
  var tip = line[-1] if end else line[0]
  # A place almost beside the eye falls so far off the screen that no shape can be drawn there.
  if absf(tip.x) + absf(tip.y) > 20000.0: continue
  var way = (tip - (line[-4] if end else line[3])).normalized()
  if way == Vector2.ZERO: way = Vector2.DOWN
  draw_colored_polygon(PackedVector2Array([tip + way * big * 0.5, tip - way * big + way.orthogonal() * big * 0.62, tip - way * big - way.orthogonal() * big * 0.62]), tone)

## The number of turns in a dark disc ringed in the colour of the way, as at the end of a march on the ground.
func stop(pt, words, tone):
 draw_circle(pt, 11, ui.INK)
 draw_arc(pt, 11, 0, TAU, 24, tone, 2.0, true)
 var w = ui.BODY.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
 draw_string(ui.BODY, pt + Vector2(-w / 2.0, 5), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, tone)

func _draw():
 var view = app.space_view()
 if view == null or not view.visible: return
 var sim = app.sim
 var scale = {"solar": "planetary", "galaxy": "stellar"}.get(app.mode, "galactic")
 # Only the craft in hand and the one under the pointer show where they are bound.
 var shown = [app.fleet_sel, view.pick_ship(get_local_mouse_position())]
 if view.plates.pointed_at != null: shown.append(view.plates.pointed_at.uid)
 # Fleets under way: their own people's colour, red when they go to attack. Merchants on routes go both ways.
 for f in sim.players:
  if not f.has("realm"): continue
  var mine = f.id == sim.p.id
  if not mine and not (f.id in sim.p.war or sim.met(sim.p, f)): continue
  var tone = sim.hue(f).lightened(0.25)
  for s in f.realm.fleet:
   if s.scale != scale or s.unit.uid not in shown: continue
   if s.has("route") and mine:
    var a = at(view, s.route.a)
    var b = at(view, s.route.b)
    if a != null and b != null and a.distance_to(b) > 12.0: bow(a, b, Color("ffdc78", 0.85), 2.5, true, true)
    continue
   if not s.to: continue
   var from = at(view, s.at)
   var to = at(view, s.to)
   if from == null or to == null: continue
   var done = clampf(float(sim.turn - s.since) / maxf(1.0, s.due - s.since), 0.0, 1.0)
   var here = from.lerp(to, done)
   # It starts at the craft itself, wherever that is drawn.
   var craft = view.crew.get(s.unit.uid)
   if is_instance_valid(craft) and craft.is_inside_tree():
    var p = screen(view, craft.global_position)
    if p != null: here = p
   var col = Color("ff6a50") if s.get("strike", false) or f.id in sim.p.war else tone
   if here.distance_to(to) > 10.0: bow(here, to, col, 3.0 if mine else 2.0)
   var last = to
   for e in s.get("path", []):
    var nxt = at(view, e[0])
    if nxt == null: break
    bow(last, nxt, Color(col, 0.7), 2.0, true, false, true)
    last = nxt
 # The way a fleet in hand would take: dots along each leg and the turns at each stop.
 var plan = view.get_meta("charted", {})
 if plan.is_empty(): return
 var stops = plan.stops
 for n in range(1, stops.size()):
  var a = at(view, stops[n - 1])
  var b = at(view, stops[n])
  if a == null or b == null: continue
  var last = n == stops.size() - 1
  bow(a, b, plan.col, 3.0, last, false, not last)
  var t = plan.turns[n - 1]
  if t: stop(b, str(t), plan.col)
  if last and plan.words:
   var w = ui.BODY.get_string_size(plan.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
   draw_rect(Rect2(b + Vector2(-w / 2.0 - 8, 16), Vector2(w + 16, 24)), Color(ui.INK, 0.9))
   draw_string(ui.BODY, b + Vector2(-w / 2.0, 33), plan.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, plan.col.lightened(0.35))
