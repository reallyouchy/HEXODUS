extends RefCounted
## What each button and key does, and the player's own choices for them. The left button gives orders unless the player
## says otherwise; the other button then looks at a tile, and dragging never does either.
const KEYS = [
 ["next", "Next thing to do", KEY_SPACE, "Goes to the next unit or choice that waits, and ends the turn once nothing does. Hold Shift to end the turn at once"],
 ["cycle", "Next unit", KEY_TAB, "Takes the next unit that can still move"],
 ["home", "Go to the capital", KEY_H, ""],
 ["knowledge", "Knowledge tree", KEY_K, ""],
 ["map", "World map", KEY_M, ""],
 ["lens", "Next map lens", KEY_L, "Terrain, borders, population, trade and the rest"],
 ["photo", "Photo mode", KEY_P, ""],
 ["save", "Save the game", KEY_F5, "Makes a new save"],
 ["load", "Load the newest save", KEY_F9, "The newest save of the game you are in"]]
const BUTTONS = {"Left": MOUSE_BUTTON_LEFT, "Right": MOUSE_BUTTON_RIGHT, "Middle": MOUSE_BUTTON_MIDDLE}
const MASKS = {"Right": MOUSE_BUTTON_MASK_RIGHT, "Middle": MOUSE_BUTTON_MASK_MIDDLE}
static var keys = defaults()
static var order = "Left"
static var turn = "Middle"
## The action whose new key is awaited.
static var asking = ""

static func defaults():
 var out = {}
 for k in KEYS: out[k[0]] = k[2]
 return out

static func reset():
 keys = defaults()
 order = "Left"
 turn = "Middle"

static func save(cf):
 for k in keys: cf.set_value("controls", k, keys[k])
 cf.set_value("controls", "order", order)
 cf.set_value("controls", "turn", turn)

static func load_from(cf):
 for k in keys:
  keys[k] = int(cf.get_value("controls", k, keys[k]))
  if keys[k] == KEY_QUOTELEFT: keys[k] = defaults()[k]
 order = cf.get_value("controls", "order", order)
 turn = cf.get_value("controls", "turn", turn)
 if order not in ["Left", "Right"]: order = "Left"
 if not MASKS.has(turn): turn = "Middle"

## The testing tools answer to ~ and F12. No menu lists them, and no other action can take ~.
## What a key press asks for, or nothing. Enter goes on doing what Space does until it is given another task.
static func action(e):
 for code in [e.keycode, e.physical_keycode]:
  for k in keys: if keys[k] == code: return k
 if e.keycode in [KEY_ENTER, KEY_KP_ENTER]: return "next"
 if e.keycode in [KEY_F12, KEY_ASCIITILDE, KEY_QUOTELEFT] or e.physical_keycode == KEY_QUOTELEFT: return "debug"
 return ""

static func name_of(k): return {KEY_ESCAPE: "Esc"}.get(keys[k], OS.get_keycode_string(keys[k]))

## Gives an action another key. Whatever had that key takes the old one.
static func bind(k, code):
 if code in [KEY_ESCAPE, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_NONE, KEY_QUOTELEFT, KEY_ASCIITILDE]: return false
 for other in keys: if keys[other] == code and other != k: keys[other] = keys[k]
 keys[k] = code
 return true

static func orders(button): return button == BUTTONS[order]
## The button that only looks: it opens what stands on a tile and gives no order.
static func looks(button): return button == (MOUSE_BUTTON_RIGHT if order == "Left" else MOUSE_BUTTON_LEFT)
static func turning(e): return e.button_mask & MASKS[turn]
static func word(start = true): return ("Click" if start else "click") if order == "Left" else ("Right-click" if start else "right-click")
