extends Control
## Animated map of who held which land, turn by turn, for the end-of-game menu.
var game
var ui
var frame = 0.0
var atlas
var map
var holders
var shown = -1
var playing = true
var dragging = false
## The same drawing as the minimap, with the whole world on it and every people's land in its colour.
func _ready():
 atlas.smooth_minimap()
 map = ColorRect.new()
 map.show_behind_parent = true
 map.mouse_filter = Control.MOUSE_FILTER_IGNORE
 map.material = atlas.mini_mat.duplicate()
 map.material.set_shader_parameter("political", 1.0)
 atlas.paint_minimap(map.material, range(game.world.tiles.size()))
 add_child(map)

func hold(k):
 if k == shown: return
 shown = k
 var owners = game.history[k][1]
 var rows = ceili(game.world.tiles.size() / 64.0)
 var colors = game.players.map(func(f): return Color(game.CIVS[f.civ][7]))
 var img = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 for i in owners.size():
  var o = owners[i] - 1
  if o >= 0: img.set_pixel(i % 64, int(i / 64), colors[o] if o < colors.size() else Color("a89a78"))
 if holders: holders.update(img)
 else:
  holders = ImageTexture.create_from_image(img)
  map.material.set_shader_parameter("holders", holders)

func _process(delta):
 if playing and game.history.size():
  frame = fmod(frame + delta * max(4.0, game.history.size() / 12.0), game.history.size() + 8.0)
 map.size = size
 queue_redraw()
func _draw():
 var s = size
 if not game.history.size():
  draw_string(ui.BODY, Vector2(20, s.y / 2), "No turns recorded", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8aa0b0"))
  return
 var k = mini(int(frame), game.history.size() - 1)
 var snap = game.history[k]
 hold(k)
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
