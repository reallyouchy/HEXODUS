extends RefCounted
const GOLD = Color("ecc889")
const PALE = Color("ffe9b6")
const TEXT = Color("ecf2f2")
const MUTED = Color("b4d2cf")
const SEA = Color("7deedb")
## One look everywhere: teal panels with a gold rim, carved gold titles and solid gold for the main action.
const INK = Color("174d51f4")
const DARK = Color("142133")
const LINE = Color("b99b62")
const BLUE = Color("10393e")
const CLEAR = Color(0, 0, 0, 0)
const ROMAN = preload("res://art/Cinzel.ttf")
const BODY = preload("res://art/Lato.ttf")
var trace: Callable
var sound: Callable
var icons = {}

func box(c, edge = LINE, r = 3, w = 1):
 var s = StyleBoxFlat.new()
 s.bg_color = c
 s.border_color = edge
 s.set_border_width_all(w)
 s.set_corner_radius_all(r)
 s.content_margin_left = 5
 s.content_margin_right = 5
 s.anti_aliasing = true
 return s



func accent(st, under = GOLD, press = false):
 st.border_width_bottom = 2
 if under != CLEAR: st.border_color = under
 if press:
  st.content_margin_top = 2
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
 if h > 65 and mouse:
  st.shadow_color = Color(0, 0, 0, 0.4)
  st.shadow_size = 12
  st.shadow_offset = Vector2(0, 3)
 p.add_theme_stylebox_override("panel", st)
 return p

func block(parent, x, y, w, h, c):
 var el = put(parent, ColorRect.new(), x, y, w, h)
 el.color = c
 return el

## Shrink a one-line label until its text fits the width.
func fit(label, w):
 var size = label.get_theme_font_size("font_size")
 while size > 9 and label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w: size -= 1
 label.add_theme_font_size_override("font_size", size)
 return label

func txt(parent, s, x, y, w, h = 28, size = 18, color = TEXT, roman = false, align = 0, wrap = false):
 var a = Label.new()
 a.text = str(s)
 a.add_theme_font_override("font", ROMAN if roman else BODY)
 a.add_theme_font_size_override("font_size", size)
 a.add_theme_color_override("font_color", color)
 a.horizontal_alignment = align
 a.vertical_alignment = 1
 a.clip_text = true
 if wrap: a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 return put(parent, a, x, y, w, h)

func icon(parent, k, x, y, width = 24, c = GOLD):
 var el = TextureRect.new()
 if k not in icons: icons[k] = load("res://art/crest.svg" if k == "Crest" else "res://art/icons/" + k + ".svg")
 el.texture = icons[k]
 el.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 el.modulate = c
 return put(parent, el, x, y, width, width)

func btn(parent, s, x, y, w, h, action, mode = 0, tip = "", size = 17, roman = false):
 var b = Button.new()
 b.text = s
 b.tooltip_text = tip
 b.focus_mode = Control.FOCUS_NONE
 b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 b.add_theme_font_override("font", ROMAN if roman else BODY)
 b.add_theme_font_size_override("font_size", size)
 # A chosen tab or option turns gold like the main action. Rows that carry their own labels stay teal.
 var gold = mode == 1 or (mode == 3 and s != "")
 var c = [BLUE, Color("dfbc7e"), CLEAR, Color("dfbc7e") if gold else Color("23716d"), Color("0f3337"), Color("5a2733")][mode]
 var border = [Color("8f8258"), PALE, CLEAR, PALE if gold else GOLD, Color("4b6a5c"), Color("d0716f")][mode]
 b.add_theme_stylebox_override("normal", box(c, border))
 b.add_theme_stylebox_override("hover", accent(box(Color("f9dba3") if gold else Color("22666a"), GOLD)))
 b.add_theme_stylebox_override("pressed", accent(box(Color("c9a565") if gold else Color("2a7f7a"), PALE), PALE, true))
 b.add_theme_stylebox_override("disabled", box(Color("143f43"), Color("3c6562")))
 b.add_theme_color_override("font_color", DARK if gold else (GOLD if roman else TEXT))
 b.add_theme_color_override("font_hover_color", DARK if gold else PALE)
 b.add_theme_color_override("font_pressed_color", DARK if gold else PALE)
 b.add_theme_color_override("font_disabled_color", Color("8fb0ac"))
 if action is Callable and action.is_valid():
  b.pressed.connect(func():
   if trace.is_valid(): trace.call(s if s else tip)
   if sound.is_valid(): sound.call("tap")
   action.call())
 else: b.disabled = true
 b.clip_text = true
 return put(parent, b, x, y, w, h, true)

func glyph(parent, k, x, y, w, h, action, tip, mode = 0, px = 26):
 var b = btn(parent, "", x, y, w, h, action, mode, tip)
 icon(b, k, (w - px) / 2.0, (h - px) / 2.0, px, DARK if mode == 1 else GOLD)
 return b

## A red mark that asks for attention, centered on (x, y).
func alert(parent, x, y):
 var d = put(parent, Control.new(), x - 10, y - 10, 20, 20)
 d.mouse_filter = Control.MOUSE_FILTER_IGNORE
 d.draw.connect(func():
  d.draw_circle(Vector2(10, 10), 10, Color("ffe9b6"))
  d.draw_circle(Vector2(10, 10), 8.6, Color("d2342c")))
 txt(d, "!", 0, -1, 20, 20, 14, Color.WHITE, false, 1)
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
 block(parent, x, y, w, 4, Color("0d3135"))
 block(parent, x, y, w * clamp(ratio, 0.0, 1.0), 4, col)

## The same, sideways: one row that the wheel and the bar move left and right.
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
