extends RefCounted
const GOLD = Color("ecc889")
const PALE = Color("ffe9b6")
const TEXT = Color("f8fcfb")
const MUTED = Color("c9e2df")
const SEA = Color("7deedb")
## One look everywhere: deep teal panels with a thin gold rim, carved gold titles, solid gold for the main action, and
## bright teal for what is chosen or running.
const INK = Color("0f3d42c4")
const ACTIVE = Color("2a8f87e6")
const DARK = Color("142133")
const LINE = Color("b99b6299")
## How much of its fill each kind of ground keeps: large panels, small ones, and buttons and boxes. The world shows through the
## rest. Every panel takes it from here. Pale menus keep more, or their dark words would sink into the land.
const GLASS = [0.67, 0.62, 0.8]
const PALER = 0.86
const BLUE = Color("1d6266d8")
const CLEAR = Color(0, 0, 0, 0)
const ROMAN = preload("res://art/Cinzel.ttf")
const BODY = preload("res://art/Lato.ttf")
var trace: Callable
var sound: Callable
var icons = {}

## Each menu of the top row has a colour of its own: three quiet stops of its glass, from the lit corner down.
## Knowledge keeps the teal of everything else.
const TONES = {
 "Culture": ["705d81e0", "58486de6", "3f3453ee"],
 "Religion": ["f8f7f4f4", "efede8f4", "e0e1e4f4"],
 "Space": ["5f628ce0", "4d4f7be6", "37395eee"],
 "Environment": ["506e51e0", "3b5b42e6", "284331ee"],
 "Victory": ["fff3c9f4", "f8e2a2f4", "efd084f4"],
 "Defeat": ["6c6f73ea", "505357ee", "35373af2"],
 "Diplomacy": ["1e5a48ea", "0c4434f0", "05291ff4"],
 "Economy": ["85743ee4", "75653aea", "615331f0"],
 "Knowledge": ["1f6d70f0", "124a4ef4", "092d33f8"],
 "Government": ["7c506de0", "683d5be6", "4d2b43ee"],
 "Legends": ["467a88e4", "376272ec", "2a4a59f2"],
}
## Menus reached from one of those wear the same colour.
const KIN = {"Currency": "Economy", "World coin": "Economy", "Stock market": "Economy", "Warlord": "Diplomacy", "Chronicle": "Victory", "Intelligence": "Diplomacy", "Congress": "Diplomacy", "Museum": "Legends", "Person": "Legends"}
var tone = ""

func wear(name):
 name = KIN.get(name, name)
 tone = name if TONES.has(name) else ""

func pale(): return tone in ["Religion", "Victory"]

## The ground of a chart.
func well(): return Color("8a6a2c30") if pale() else Color("0a2b3080")

## A field to write in, in the colours of a pale menu.
func ink(field):
 if not pale(): return
 for k in ["normal", "focus"]: field.add_theme_stylebox_override(k, box(Color("fffaf0e0"), Color("8a6a2c90")))
 for k in ["font_color", "caret_color"]: field.add_theme_color_override(k, word(TEXT))
 field.add_theme_color_override("font_placeholder_color", Color(word(MUTED), 0.6))

## The dark teals that single screens name for their grounds, a shade deeper, so that words stand out on them.
static func dusk(c):
 if c.a < 0.45 or c.s < 0.35 or c.h < 0.43 or c.h > 0.57 or c.v > 0.5: return c
 return Color(c.darkened(0.2), c.a)

## A teal from the common kit, in the colour of the open menu.
func tint(c):
 if tone == "": return dusk(c)
 if c == INK or c == BLUE: c = Color(Color("174e52"), c.a)
 if tone == "" or c.a == 0.0 or c.s < 0.35 or c.h < 0.43 or c.h > 0.57: return c
 if pale(): return Color.from_hsv(0.6 if tone == "Religion" else 0.125, 0.05 if tone == "Religion" else 0.24, lerpf(0.84, 0.99, minf(c.v * 1.6, 1.0)), maxf(c.a, 0.6))
 var to = Color(TONES[tone][1])
 return Color.from_hsv(to.h, to.s * (0.4 if c.v > 0.8 else 0.95), minf(c.v * 1.12, 1.0), c.a)

## Words and pictures: light on every menu but the white one, where they turn to ink.
func word(c):
 if tone == "": return c
 if tone == "Defeat" and c == GOLD: return Color("e3e6e9")
 if not pale(): return tint(c) if c == SEA else c
 if c.v < 0.55: return c
 return Color.from_hsv(c.h, clampf(c.s * 1.7, 0.12, 0.9), 0.5 - 0.26 * smoothstep(0.45, 0.05, c.s), c.a)

## Every corner of the interface is rounded by as much.
const ROUND = 4
func box(c, edge = LINE, r = ROUND, w = 1):
 c = tint(c)
 if c.a > 0.5 and c.a < 0.99 and not pale(): c.a *= GLASS[2]
 edge = Color(Color("b4b9be"), edge.a) if tone == "Defeat" and Color(edge, 1.0) == GOLD else tint(edge)
 var s = StyleBoxFlat.new()
 s.bg_color = c
 s.border_color = edge
 s.set_border_width_all(w)
 s.set_corner_radius_all(r)
 s.content_margin_left = 5
 s.content_margin_right = 5
 # Fixed, or a thicker line on hover would push the words up and down.
 s.content_margin_top = 2
 s.content_margin_bottom = 2
 s.anti_aliasing = true
 # Clear fills show wherever the soft edges of the fill and its line overlap, so theirs are kept narrow.
 if c.a > 0.0 and c.a < 0.99: s.anti_aliasing_size = 0.3
 return s



func accent(st, under = GOLD, press = false):
 st.border_width_bottom = 2
 if under != CLEAR: st.border_color = under
 if press:
  st.shadow_size = 0
 return st

func put(parent, obj, x, y, w, h, mouse = false):
 if parent: parent.add_child(obj)
 obj.position = Vector2(x, y)
 obj.size = Vector2(w, h)
 if not mouse: obj.mouse_filter = Control.MOUSE_FILTER_IGNORE
 return obj

func panel(parent, x, y, w, h, bg = INK, border = LINE, r = 3, mouse = true):
 var p = put(parent, Panel.new(), x, y, w, h, mouse)
 if border == LINE and h > 65 and mouse: border = GOLD
 var st = box(bg, border, maxi(r, 4))
 p.add_theme_stylebox_override("panel", st)
 if bg == INK or teal(bg):
  st.bg_color = Color(bg, 0.0)
  st.draw_center = false
  wash(p, h > 65 and mouse)
 return p

static var washes = {}
static func teal(c): return c.a > 0.3 and c.v < 0.5 and c.g > c.r * 1.45 and c.b > c.r * 1.45

## Panels are dark glass: a deep teal that deepens from the top corner down, with a little of the world showing through.
func wash(p, big):
 var key = [tone, big]
 if not washes.has(key):
  var g = Gradient.new()
  g.offsets = PackedFloat32Array([0.0, 0.32, 1.0])
  var stops = [Color("1f6d70ec"), Color("124a4ef2"), Color("082a30f7")] if big else [Color("1d6669e0"), Color("124a4ee8"), Color("0b343af0")]
  if tone: stops = TONES[tone].map(func(c): return Color(c))
  var keep = PALER if pale() else GLASS[0 if big else 1]
  g.colors = PackedColorArray(stops.map(func(c): return Color(c, c.a * keep)))
  var t = GradientTexture2D.new()
  t.gradient = g
  t.width = 128
  t.height = 128
  t.fill_from = Vector2(0.1, 0.0)
  t.fill_to = Vector2(0.75, 1.0)
  var m = ShaderMaterial.new()
  m.shader = preload("res://art/glass.gdshader")
  m.set_shader_parameter("pane", t)
  washes[key] = m
 # The pane has the frame's own corners and ends beneath the middle of its line, so nothing shows outside
 # the outline and no gap opens within it, whatever the size of the window.
 var frame = p.get_theme_stylebox("panel")
 var cut = StyleBoxFlat.new()
 cut.bg_color = Color.WHITE
 cut.set_corner_radius_all(frame.corner_radius_top_left)
 cut.corner_detail = frame.corner_detail
 cut.set_expand_margin_all(-0.5 * frame.border_width_left)
 var r = Panel.new()
 r.add_theme_stylebox_override("panel", cut)
 r.material = washes[key]
 r.mouse_filter = Control.MOUSE_FILTER_IGNORE
 r.set_anchors_preset(Control.PRESET_FULL_RECT)
 r.show_behind_parent = true
 p.add_child(r, false, Node.INTERNAL_MODE_FRONT)

func block(parent, x, y, w, h, c):
 var el = put(parent, ColorRect.new(), x, y, w, h)
 el.color = tint(c) if c.a < 0.99 or c.v < 0.4 else c
 return el

## Shrink a one-line label until its text fits the width.
func fit(label, w):
 var size = label.get_theme_font_size("font_size")
 while size > 9 and label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w: size -= 1
 label.add_theme_font_size_override("font_size", size)
 label.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
 return label

## Small words are set a step larger wherever the longer line still fits its place.
const SMALLEST = 15
func legible(s, font, size, w, h, wrap = false):
 for n in range(mini(SMALLEST, size + 2), size, -1):
  if wrap:
   if font.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, n).y <= h: return n
  elif font.get_height(n) <= h + 3 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x <= w - 1: return n
 return size

func txt(parent, s, x, y, w, h = 28, size = 18, color = TEXT, roman = false, align = 0, wrap = false):
 var a = Label.new()
 a.text = str(s)
 size = legible(a.text, ROMAN if roman else BODY, size, w, h, wrap)
 a.add_theme_font_override("font", ROMAN if roman else BODY)
 a.add_theme_font_size_override("font_size", size)
 a.add_theme_color_override("font_color", word(color))
 # On see-through ground a soft shadow holds pale words together.
 if not pale() and color.v > 0.5:
  a.add_theme_color_override("font_shadow_color", Color(0.0, 0.05, 0.07, 0.5))
  a.add_theme_constant_override("shadow_offset_x", 1)
  a.add_theme_constant_override("shadow_offset_y", 1)
 a.horizontal_alignment = align
 a.vertical_alignment = 1
 a.clip_text = true
 if wrap: a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 return put(parent, a, x, y, w, h)

## The name of the game, centred on a point, with a hexagon for its O. It is cut like Cinzel's own letters:
## full stems for the uprights, a lighter stroke for slopes that fall to the right, hairlines for those that rise.
func wordmark(parent, x, y, size, col = Color("f2d79b")):
 var el = Control.new()
 el.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var cap = size * 0.7
 var wide = cap * 0.95
 var gap = size * 0.055
 var a = ROMAN.get_string_size("HEX", 0, -1, size).x
 var b = ROMAN.get_string_size("DUS", 0, -1, size).x
 var all = a + b + wide + gap * 2.0
 el.draw.connect(func():
  el.draw_string(ROMAN, Vector2(0, cap), "HEX", 0, -1, size, col)
  el.draw_string(ROMAN, Vector2(a + wide + gap * 2.0, cap), "DUS", 0, -1, size, col)
  var mid = Vector2(a + gap + wide * 0.5, cap * 0.5)
  var outer = []
  for k in 6: outer.append(Vector2(sin(k * PI / 3.0) / 0.8660254 * wide * 0.5, -cos(k * PI / 3.0) * cap * 0.54))
  # Each side is moved inward by its own weight; the inner corners are where the moved sides meet.
  var weight = [0.05, 0.078, 0.026, 0.05, 0.078, 0.026]
  var lines = []
  for k in 6:
   var d = (outer[(k + 1) % 6] - outer[k]).normalized()
   lines.append([outer[k] + Vector2(-d.y, d.x) * weight[k] * size, d])
  var inner = []
  for k in 6: inner.append(Geometry2D.line_intersects_line(lines[k][0], lines[k][1], lines[(k + 5) % 6][0], lines[(k + 5) % 6][1]))
  var close = func(ring): return PackedVector2Array((ring + [ring[0], ring[1]]).map(func(v): return mid + v))
  for k in 6:
   var n = (k + 1) % 6
   el.draw_colored_polygon(PackedVector2Array([mid + outer[k], mid + outer[n], mid + inner[n], mid + inner[k]]), col)
  for ring in [outer, inner]: el.draw_polyline(close.call(ring), col, 1.0, true))
 return put(parent, el, x - all * 0.5, y - cap * 0.5, all, cap)

## Every picture of the interface, with smaller copies of itself, so that it stays clean at the size of a word. Null if there is none.
func art(k):
 if k not in icons:
  var path = "res://art/crest.svg" if k == "Crest" else "res://art/icons/" + k + ".svg"
  icons[k] = load(path) if ResourceLoader.exists(path) else null
  if icons[k] and DisplayServer.get_name() != "headless":
   var img = icons[k].get_image()
   if img and not img.is_compressed():
    img.generate_mipmaps()
    icons[k] = ImageTexture.create_from_image(img)
 return icons[k]

func icon(parent, k, x, y, width = 24, c = GOLD):
 var el = TextureRect.new()
 el.texture = art(k)
 el.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 el.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 el.modulate = word(c)
 return put(parent, el, x, y, width, width)

func btn(parent, s, x, y, w, h, action, mode = 0, tip = "", size = 17, roman = false):
 var b = Button.new()
 b.text = s
 b.tooltip_text = tip
 b.focus_mode = Control.FOCUS_NONE
 b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 b.add_theme_font_override("font", ROMAN if roman else BODY)
 b.add_theme_font_size_override("font_size", legible(s, ROMAN if roman else BODY, size, w - 12, h))
 # Gold is for the main action alone. A chosen tab or option turns bright teal with dark words. Rows that carry their
 # own light labels take a middle teal and a bright edge.
 var gold = mode == 1
 var on = mode == 3
 var lit = on and s != ""
 var c = [BLUE, Color("dfbc7e"), CLEAR, Color("62dccb") if lit else ACTIVE, Color("12444a90"), Color("5a2733c8")][mode]
 var border = [Color("b9a56ea0"), Color("fff1ce99"), CLEAR, Color("c4fff5"), Color("5f8a8490"), Color("d0716f99")][mode]
 var normal = box(c, border)
 if on and not pale():
  normal.bg_color = c
  normal.border_color = border
 b.add_theme_stylebox_override("normal", normal)
 b.add_theme_stylebox_override("hover", accent(box(Color("f9dba3") if gold else (Color("86ecde") if lit else Color("36a399ee")), GOLD)))
 b.add_theme_stylebox_override("pressed", accent(box(Color("c9a565") if gold else (Color("4fc4b4") if lit else Color("37a39cee")), PALE), PALE, true))
 b.add_theme_stylebox_override("disabled", box(Color("0a262be0"), Color("4b7c7870")))
 b.add_theme_color_override("font_color", DARK if gold or lit else word(GOLD if roman else TEXT))
 b.add_theme_color_override("font_hover_color", DARK if gold or lit else word(PALE))
 b.add_theme_color_override("font_pressed_color", DARK if gold or lit else word(PALE))
 b.add_theme_color_override("font_disabled_color", word(Color("9dbdb9")))
 if action is Callable and action.is_valid():
  b.pressed.connect(func():
   if trace.is_valid(): trace.call(s if s else tip)
   if sound.is_valid(): sound.call("tap")
   action.call())
 else:
  # What cannot be done stands back, words and pictures with it.
  b.disabled = true
  b.modulate = Color(0.78, 0.84, 0.84, 0.7)
 b.clip_text = true
 return put(parent, b, x, y, w, h, true)

func glyph(parent, k, x, y, w, h, action, tip, mode = 0, px = 26):
 var b = btn(parent, "", x, y, w, h, action, mode, tip)
 icon(b, k, (w - px) / 2.0, (h - px) / 2.0, px, DARK if mode == 1 else GOLD)
 return b

## A square button in the colours of the menu it opens.
var skins = {}
## Where it leads to a victory its picture wears that victory's colour, on a deeper shade so that it stands out.
const ROADS = {"Gold": Color("ffc84a"), "Economy": Color("ffc84a"), "Knowledge": Color("6fb8ff"), "Culture": Color("cda0ff"), "Religion": Color("ffffff"), "Diplomacy": Color("62e596"), "Military": Color("ff7d6b")}
func square(parent, k, pic, x, y, w, h, action, tip, px = 26):
 var b = glyph(parent, pic, x, y, w, h, action, tip, 0, px)
 var road = k in ROADS and pic == k
 if TONES.has(k): dress(b, TONES[k].map(func(c): return Color(Color(c).darkened(0.35 if road else 0.0), 0.96)), w, h)
 if road: b.get_child(0).modulate = ROADS[k]
 elif k in ["Religion", "Victory"]: b.get_child(0).modulate = Color("8a6a2c")
 return b

## A square button with a people's crest: their first colour for the crest and the edge, their second behind it.
func arms(parent, art, main, second, x, y, w, h, action, tip):
 var b = btn(parent, "", x, y, w, h, action, 0, tip)
 var px = minf(w, h) - 12.0
 dress(b, field(second), w, h, Color(main, 0.95))
 crest(b, art, main, second, (w - px) / 2.0, (h - px) / 2.0, px)
 return b

func field(second): return [Color(second).lightened(0.12), Color(second), Color(second).darkened(0.5)]

## The crest in its first colour. Where the two colours are close in light the crest itself is made lighter or darker, so it
## reads without any line around it.
func crest(parent, art, main, second, x, y, px): return icon(parent, art, x, y, px, apart(Color(main), Color(second)))

static func apart(main, ground):
 var under = ground.get_luminance()
 for n in 8:
  if absf(main.get_luminance() - under) >= 0.3: break
  main = main.lightened(0.18) if main.get_luminance() >= under and under < 0.68 or under < 0.3 else main.darkened(0.18)
 return main

## The same plate without a button.
func badge(parent, art, main, second, x, y, px):
 var p = put(parent, Panel.new(), x, y, px, px)
 p.mouse_filter = Control.MOUSE_FILTER_IGNORE
 p.add_theme_stylebox_override("panel", skin(field(second), px, px, 0.0, Color(main, 0.95)))
 crest(p, art, main, second, px * 0.13, px * 0.13, px * 0.74)
 return p

func dress(b, tones, w, h, edge = Color(GOLD, 0.7)):
 for j in 3: b.add_theme_stylebox_override(["normal", "hover", "pressed"][j], skin(tones, w, h, [0.0, 0.16, 0.3][j], edge))

## A gradient cut to the round corners of the interface, with its edge. Drawn twice as fine as it is shown.
func skin(tones, w, h, lift, edge):
 var key = str([tones, int(w), int(h), lift, edge])
 if not skins.has(key):
  var g = Gradient.new()
  g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
  g.colors = PackedColorArray(tones.map(func(c): return Color(c.lightened(lift), c.a)))
  var size = Vector2i(int(w), int(h)) * 2
  var img = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
  var half = Vector2(size) / 2.0
  for y in size.y: for x in size.x:
   var at = Vector2(x + 0.5, y + 0.5)
   var q = (at - half).abs() - half + Vector2.ONE * ROUND * 2.0
   var d = q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - ROUND * 2.0
   if d > 0.5: continue
   var c = g.sample(clampf(at.x / size.x * 0.42 + at.y / size.y * 0.58, 0.0, 1.0))
   c = c.lerp(Color(edge, 1.0), edge.a * clampf(d + 2.5, 0.0, 1.0))
   c.a *= clampf(0.5 - d, 0.0, 1.0)
   img.set_pixel(x, y, c)
  var s = StyleBoxTexture.new()
  s.texture = ImageTexture.create_from_image(img)
  skins[key] = s
 return skins[key]

func ring(parent, x, y, r, ratio, col = SEA, wide = 4.0, more = 0.0):
 var d = put(parent, Control.new(), x - r - 4, y - r - 4, r * 2 + 8, r * 2 + 8)
 var f = clampf(ratio, 0.0, 1.0)
 d.draw.connect(func():
  var c = Vector2.ONE * (r + 4)
  d.draw_arc(c, r, 0, TAU, 64, Color("061c20d8"), wide + 1.5, true)
  if f > 0.0: d.draw_arc(c, r, -PI / 2, -PI / 2 + TAU * f, maxi(6, int(64 * f)), col, wide, true)
  if more > 0.0: d.draw_arc(c, r + wide * 0.5 + 1.5, -PI / 2, -PI / 2 + TAU * minf(1.0, more), 48, GOLD, 1.6, true))
 return d

## A mark centered on (x, y): a small gold dot for news, or a red one for what needs the player this turn.
func alert(parent, x, y, urgent = false):
 var d = put(parent, Control.new(), x - 10, y - 10, 20, 20)
 d.mouse_filter = Control.MOUSE_FILTER_IGNORE
 d.draw.connect(func():
  d.draw_circle(Vector2(10, 10), 10.0 if urgent else 6.0, PALE if urgent else Color("14171b"), true, -1.0, true)
  d.draw_circle(Vector2(10, 10), 8.6 if urgent else 4.5, Color("d2342c") if urgent else Color("ffc94d"), true, -1.0, true))
 if urgent: txt(d, "!", 0, -1, 20, 20, 14, Color.WHITE, false, 1)
 # Nothing drawn later may cover it. Marks on the HUD itself are raised once the HUD is complete.
 d.set_meta("alert", true)
 if parent is Button or parent is Panel: d.move_to_front.call_deferred()
 return d

func diamond(parent, x, y, c = GOLD, r = 4.0):
 var d = block(parent, x, y - r * 1.414, r * 2, r * 2, c)
 d.rotation = PI / 4.0
 return d

func rule(parent, x, y, w, c = LINE):
 block(parent, x, y, w, 1, c)
 diamond(parent, x + w * 0.5, y, GOLD, 3.5)

func meter(parent, x, y, w, ratio, col = SEA):
 block(parent, x, y, w, 4, Color("8a6a2c50") if pale() else Color("0a2b30b0"))
 block(parent, x, y, w * clamp(ratio, 0.0, 1.0), 4, word(col) if pale() else col)

## The same, sideways: one row that the wheel and the bar move left and right.
## A bar to drag, with its value written at the end. `live` hears every change; `done` only the last one.
## A list that drops open: names to show, which is chosen now, and what to do with a new choice.
func choose(parent, x, y, w, h, names, now, act, tip = "", tips = []):
 var b = put(parent, OptionButton.new(), x, y, w, h, true)
 for i in names.size():
  b.add_item(names[i])
  if i < tips.size(): b.get_popup().set_item_tooltip(i, tips[i])
 b.selected = now
 b.tooltip_text = tip
 b.fit_to_longest_item = false
 b.clip_text = true
 b.focus_mode = Control.FOCUS_NONE
 for look in ["normal", "hover", "pressed"]:
  var skin = box(Color("0b2029") if look != "hover" else Color("174450"), LINE, 5)
  skin.content_margin_left = 10
  b.add_theme_stylebox_override(look, skin)
 for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, word(PALE))
 b.add_theme_font_size_override("font_size", 14)
 var list = b.get_popup()
 list.add_theme_stylebox_override("panel", box(Color("0b2029"), LINE, 5))
 list.add_theme_font_size_override("font_size", 15)
 b.item_selected.connect(func(i): act.call(i))
 return b

func slider(parent, x, y, w, low, high, step, now, live, done, tip = ""):
 var s = put(parent, HSlider.new(), x, y, w - 62, 30, true)
 s.min_value = low
 s.max_value = high
 s.step = step
 s.value = now
 s.scrollable = false
 s.tooltip_text = tip
 var rail = box(Color("0b2029"), LINE, 5)
 rail.content_margin_top = 5
 rail.content_margin_bottom = 5
 var fill = box(SEA, SEA, 5, 0)
 fill.content_margin_top = 5
 fill.content_margin_bottom = 5
 s.add_theme_stylebox_override("slider", rail)
 s.add_theme_stylebox_override("grabber_area", fill)
 s.add_theme_stylebox_override("grabber_area_highlight", fill)
 var word = txt(parent, "%d%%" % roundi(now * 100), x + w - 56, y + 1, 56, 28, 16, PALE, false, 2)
 s.value_changed.connect(func(v):
  word.text = "%d%%" % roundi(v * 100)
  if live.is_valid(): live.call(v))
 s.drag_ended.connect(func(_c): done.call(s.value))
 return s

func strip(parent, x, y, w, h, content_w):
 var sc = put(parent, ScrollContainer.new(), x, y, w, h, true)
 sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 var body = put(sc, Control.new(), 0, 0, content_w, h - 18)
 body.custom_minimum_size = Vector2(content_w, h - 18)
 body.mouse_filter = Control.MOUSE_FILTER_PASS
 return body

func scroll(parent, x, y, w, h, content_h):
 var sc = put(parent, ScrollContainer.new(), x, y, w, h, true)
 sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 var body = put(sc, Control.new(), 0, 0, w - 18, content_h)
 body.custom_minimum_size = Vector2(w - 18, content_h)
 return body

## Lets a card be picked up and carried. What it carries is handed to whatever it is dropped on.
func carry(b, load_, caption):
 b.set_drag_forwarding(func(_at):
  var card = panel(null, 0, 0, 170, 46, BLUE, GOLD, 5, false)
  txt(card, caption, 4, 6, 162, 34, 15, PALE, true, 1)
  b.set_drag_preview(card)
  return load_, Callable(), Callable())

func welcome(b, takes, act):
 b.set_drag_forwarding(Callable(), func(_at, what): return takes.call(what), func(_at, what): act.call_deferred(what))
