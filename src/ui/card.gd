extends Control
## The one hover box of the game. Whatever the pointer rests on, its words are laid out here: a gold title, then labelled rows,
## on the same teal glass as every panel. Words come from the tooltip of the control under the pointer, or from the map.
##
## Tooltips are plain text. The first line is the title, a tab parts a label from what it says ("Costs\t25 industry"),
## and older sentences are read for the same shape, so nothing has to be written twice.
const WIDE = 384.0
const LABEL = 116.0
const PAD = 13.0
const WAIT = 0.22
var ui
var app
var info = {}
var rows = []
var last = null
var held = null
var still = 0.0
var tall = 0.0
var across = 0.0
var pane = Panel.new()
var words = Control.new()

func _ready():
 mouse_filter = MOUSE_FILTER_IGNORE
 pane.mouse_filter = MOUSE_FILTER_IGNORE
 words.mouse_filter = MOUSE_FILTER_IGNORE
 add_child(pane)
 add_child(words)
 words.draw.connect(ink)
 visible = false
 dress()

func dress():
 var st = ui.box(Color("0f3f47f7"), ui.GOLD, 5, 1)
 st.shadow_color = Color(0, 0, 0, 0.4)
 st.shadow_size = 8
 pane.add_theme_stylebox_override("panel", st)

## ---- reading

const LEADS = {"Costs ": "Costs", "Needs ": "Still needs", "Better on ": "Placement bonus", "Stands on ": "Placement", "Price ": "Price", "Requires ": "Requires", "To act: ": "To act", "While they wait: ": "While waiting", "Once they have served: ": "Afterwards"}
## Break a tooltip into {title, rows: [[label, words, color]]}.
static func read(text, caption = ""):
 var out = {"title": caption, "rows": []}
 var lines = Array(str(text).strip_edges().split("\n", false))
 if lines.is_empty(): return out
 if caption == "" and lines.size() == 1 and "\t" not in lines[0]:
  var parts = Array(lines[0].split("   ·   ", false))
  if parts.size() == 1:
   # A short name is a title. Anything longer is said as it is.
   if lines[0].length() <= 30 and not lines[0].ends_with("."): out.title = lines[0]
   else: out.rows.append(["", lines[0], null])
   return out
  if parts[0].length() <= 40:
   out.title = parts.pop_front()
   for part in parts: out.rows.append(told(part))
  else: out.rows.append(["", "  ·  ".join(parts), null])
  return out
 if caption == "" and "\t" not in lines[0] and lines[0].length() <= 46 and lines.size() > 1:
  var head = Array(lines.pop_front().split("   ·   ", false))
  out.title = head.pop_front()
  if head: out.rows.append(["", "  ·  ".join(head), null])
 for l in lines: out.rows.append(told(l))
 return out

static func told(l):
 if "\t" in l:
  var two = l.split("\t", true, 1)
  return [two[0], tidy(two[1]), null]
 for k in LEADS: if l.begins_with(k): return [LEADS[k], tidy(cap(l.trim_prefix(k))), null]
 var at = l.find(": ")
 if at > 1 and at <= 24 and l.count(" ", 0, at) <= 2 and "." not in l.left(at): return [l.left(at), tidy(cap(l.substr(at + 2))), null]
 return ["", tidy(l), null]

static func cap(s): return s.left(1).to_upper() + s.substr(1)
## Several short gains in a row read better one under the other.
static func tidy(s):
 s = s.replace("   ·   ", "  ·  ").replace("\r", "\n")
 var bits = s.split(". ", false)
 if "\n" in s or bits.size() < 2 or not Array(bits).all(func(b): return b.length() <= 64) or Array(bits).filter(func(b): return b.left(1) in ["+", "−", "-"]).size() * 2 < bits.size(): return s
 return "\n".join(bits)

## ---- laying out

func paragraph(s, font, px, wide):
 var par = TextParagraph.new()
 par.width = wide
 par.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
 par.add_string(s, font, px)
 return par

func lay():
 rows = []
 var y = PAD - 2
 across = 0.0
 var labelled = info.rows.any(func(r): return r[0] != "")
 if info.get("title", ""):
  var head = paragraph(info.title, ui.ROMAN, 17, WIDE - 2 * PAD - (30 if info.get("icon", "") else 0))
  rows.append(["head", head, y, null])
  across = head.get_size().x + (30 if info.get("icon", "") else 0)
  y += maxf(head.get_size().y, 24.0 if info.get("icon", "") else 0.0) + 5
  if info.rows:
   rows.append(["rule", null, y, null])
   y += 8
 for r in info.rows:
  var inset = LABEL if r[0] else 0.0
  var par = paragraph(r[1], ui.BODY, 15, WIDE - 2 * PAD - inset)
  rows.append([r[0], par, y, r[2] if r.size() > 2 else null])
  across = maxf(across, inset + par.get_size().x)
  y += par.get_size().y + 5
 tall = y + PAD - 7
 across = clampf(across + 2 * PAD, 90.0 if not labelled else 240.0, WIDE)
 pane.size = Vector2(across, tall)
 words.size = pane.size
 words.queue_redraw()

func ink():
 for r in rows:
  if r[0] == "head":
   var x = PAD
   if info.get("icon", ""):
    var art = picture(info.icon)
    if art: words.draw_texture_rect(art, Rect2(PAD, r[2], 23, 23), false, Color.WHITE if ui.painted(info.icon, info.get("tone", ui.GOLD)) else info.get("tone", ui.GOLD))
    x += 30
   r[1].draw(words.get_canvas_item(), Vector2(x, r[2]), ui.GOLD)
  elif r[0] == "rule": words.draw_line(Vector2(PAD, r[2] + 1), Vector2(across - PAD, r[2] + 1), Color(ui.GOLD, 0.4), 1.0)
  else:
   if r[0]: words.draw_string(ui.BODY, Vector2(PAD, r[2] + 15), r[0], HORIZONTAL_ALIGNMENT_LEFT, LABEL - 8, 13, ui.SEA)
   r[1].draw(words.get_canvas_item(), Vector2(PAD + (LABEL if r[0] else 0.0), r[2]), r[3] if r[3] != null else ui.TEXT)

func picture(k):
 var full = ui.painted(k, info.get("tone", ui.GOLD))
 return full if full else ui.art(k)

func tell(what):
 if typeof(what) == typeof(last) and what == last: return
 last = what
 info = what if what is Dictionary else read(what)
 lay()

## Beside the pointer, and always whole on the page.
func settle_by(at, gap = Vector2(18, 20)):
 var page = Vector2(1440, 810)
 var spot = at + gap
 if spot.x + across > page.x - 8: spot.x = at.x - across - 12
 if spot.y + tall > page.y - 8: spot.y = at.y - tall - 12
 position = Vector2(clampf(spot.x, 8, maxf(8, page.x - across - 8)), clampf(spot.y, 8, maxf(8, page.y - tall - 8)))

## ---- what lies under the pointer

func words_of(node):
 while node is Control:
  var s = node.get_tooltip(node.get_local_mouse_position())
  # What has a box of its own says more than a line of words.
  if s: return [node, node.get_meta("card").call() if node.has_meta("card") else s]
  if node.mouse_filter == MOUSE_FILTER_STOP and not node.get_parent() is Button: return []
  node = node.get_parent()
 return []

func _process(delta):
 var at = get_global_mouse_position()
 # The lines of an open list have words of their own.
 for win in get_viewport().get_embedded_subwindows():
  if win is PopupMenu and win.visible:
   var j = win.get_focused_item()
   var s = win.get_item_tooltip(j) if j >= 0 else ""
   visible = s != ""
   if s:
    tell(s if s != win.get_item_text(j) else {"title": "", "rows": [["", s, null]]})
    var free = win.position.x + win.size.x + 8.0
    settle_by(Vector2(free if free + across < 1430 else win.position.x - across - 8.0, at.y), Vector2(0, -20))
   return
 var node = get_viewport().gui_get_hovered_control()
 var found = words_of(node) if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else []
 if found:
  if held != found[0]:
   held = found[0]
   still = 0.0 if not visible else WAIT
  still += delta
  visible = still >= WAIT
  if visible:
   tell(found[1])
   settle_by(at)
  return
 held = null
 still = 0.0
 var ground = app.atlas.told if app and app.atlas.visible and node == null else {}
 visible = not ground.is_empty()
 if visible:
  tell(ground)
  settle_by(at, Vector2(22, 26))
