extends RefCounted
const GOLD = Color("ecc889")
const PALE = Color("ffe9b6")
const TEXT = Color("ecf2f2")
const MUTED = Color("a4bdc7")
const SEA = Color("67d8c4")
const INK = Color("0a1a26ea")
const LINE = Color("786c52")
const BLUE = Color("132e40")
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
 parent.add_child(obj)
 obj.position = Vector2(x, y)
 obj.size = Vector2(w, h)
 if not mouse: obj.mouse_filter = Control.MOUSE_FILTER_IGNORE
 return obj

func panel(parent, x, y, w, h, bg = INK, border = LINE, r = 3, mouse = true):
 var p = put(parent, Panel.new(), x, y, w, h, mouse)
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
 var c = [BLUE, Color("dfbc7e"), CLEAR, Color("174d51"), Color("101f2b"), Color("4a2330")][mode]
 var border = [Color("385364"), PALE, CLEAR, SEA, Color("293d4a"), Color("ae5862")][mode]
 b.add_theme_stylebox_override("normal", box(c, border))
 b.add_theme_stylebox_override("hover", accent(box(Color("f9dba3") if mode == 1 else Color("274859"), GOLD)))
 b.add_theme_stylebox_override("pressed", accent(box(Color("17616b"), PALE), PALE, true))
 b.add_theme_stylebox_override("disabled", box(Color("0b1b26"), Color("203340")))
 b.add_theme_color_override("font_color", Color("142133") if mode == 1 else (GOLD if roman else TEXT))
 b.add_theme_color_override("font_hover_color", INK if mode == 1 else PALE)
 b.add_theme_color_override("font_disabled_color", Color("7993a3"))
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
 icon(b, k, (w - px) / 2.0, (h - px) / 2.0, px, INK if mode == 1 else GOLD)
 return b

func diamond(parent, x, y, c = GOLD, r = 4.0):
 var d = block(parent, x, y - r * 1.414, r * 2, r * 2, c)
 d.rotation = PI / 4.0
 return d

func rule(parent, x, y, w, c = LINE):
 block(parent, x, y, w, 1, c)
 diamond(parent, x + w * 0.5, y, GOLD, 3.5)

func meter(parent, x, y, w, ratio, col = SEA):
 block(parent, x, y, w, 4, Color("263c4a"))
 block(parent, x, y, w * clamp(ratio, 0.0, 1.0), 4, col)

func scroll(parent, x, y, w, h, content_h):
 var sc = put(parent, ScrollContainer.new(), x, y, w, h, true)
 sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 var body = put(sc, Control.new(), 0, 0, w - 18, content_h)
 body.custom_minimum_size = Vector2(w - 18, content_h)
 return body
