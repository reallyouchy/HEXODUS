extends Control
## Animated map of who held which land, turn by turn, for the end-of-game menu.
var game
var ui
var frame = 0.0
var pts = []
var land = []
var playing = true
var dragging = false
func _ready():
 for t in game.world.tiles:
  var v = t.p
  pts.append(Vector2(atan2(v.x, v.z) / TAU + 0.5, (1.0 - v.y) * 0.5))
  land.append(not t.water)
func _process(delta):
 if playing and game.history.size():
  frame = fmod(frame + delta * max(4.0, game.history.size() / 12.0), game.history.size() + 8.0)
 queue_redraw()
func _draw():
 var s = size
 draw_rect(Rect2(Vector2.ZERO, s), Color("0b1d2b"))
 if not game.history.size():
  draw_string(ui.BODY, Vector2(20, s.y / 2), "No turns recorded", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8aa0b0"))
  return
 var k = mini(int(frame), game.history.size() - 1)
 var snap = game.history[k]
 var owners = snap[1]
 var r = max(1.6, s.x / 236.0 * 1.6)
 for i in pts.size():
  var o = owners[i] - 1 if i < owners.size() else -1
  var c
  if o >= 0 and o < game.players.size(): c = Color(game.CIVS[game.players[o].civ][7])
  elif o >= 0: c = Color("a89a78")
  elif land[i]: c = Color("31404a")
  else: continue
  draw_circle(pts[i] * s, r, c)
 draw_rect(Rect2(0, s.y - 28, s.x, 28), Color("071520d0"))
 draw_string(ui.BODY, Vector2(10, s.y - 9), "Turn %d" % snap[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f0e6c8"))
 draw_rect(Rect2(90, s.y - 16, s.x - 110, 4), Color("1c3849"))
 draw_rect(Rect2(90, s.y - 16, (s.x - 110) * float(k + 1) / game.history.size(), 4), Color("f0c464"))
func _gui_input(e):
 if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
  if e.position.y > size.y - 30 and e.position.x > 90:
   dragging = true
   frame = clamp((e.position.x - 90) / (size.x - 110), 0.0, 1.0) * game.history.size()
   playing = false
  else: playing = not playing
 if e is InputEventMouseButton and not e.pressed: dragging = false
 if e is InputEventMouseMotion and dragging:
  frame = clamp((e.position.x - 90) / (size.x - 110), 0.0, 1.0) * game.history.size()
