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
func _process(_delta):
 land.size = size
 land.material = atlas.mini_mat if atlas else null
 # The small map only has the view to show, so it waits until that moves.
 var now = [size, atlas.globe.lon, atlas.globe.lat, atlas.globe.range_now] if atlas else []
 if big or now != last: queue_redraw()
 last = now
func _draw():
 if not atlas: return
 var s = size
 var k = s.x / atlas.SIZE.x
 var g = atlas.globe
 var p = Vector2(fposmod(0.5 + g.lon / TAU, 1.0) * s.x, (1.0 - sin(g.lat)) * 0.5 * s.y)
 draw_arc(p, clamp(g.range_now * 1.9, 6, 35) * (k * 0.6 if big else 1.0), 0, TAU, 40, Color("f4d698"), 1.4 * (2.0 if big else 1.0), true)
 draw_circle(p, 2 * (2.0 if big else 1.0), Color.WHITE)
 if big:
  var game = atlas.game
  for c in game.cities:
   if c.at not in game.p.seen: continue
   var v = game.world.tiles[c.at].p
   var q = Vector2(atan2(v.x, v.z) / TAU + 0.5, (1.0 - v.y) * 0.5) * s
   draw_circle(q, 5, Color(game.CIVS[game.players[c.owner].civ][7]))
   draw_string(atlas.ui.BODY, q + Vector2(8, 5), c.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("f0e6c8"))
func _gui_input(event):
 if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
  var g = atlas.globe
  g.focus_lat = asin(clamp(1.0 - 2 * event.position.y / size.y, -1.0, 1.0))
  g.focus_lon = (event.position.x / size.x - 0.5) * TAU
  g.glide = 3.2
  g.auto_orbit = true
  if on_pick.is_valid(): on_pick.call()
