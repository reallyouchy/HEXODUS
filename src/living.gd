extends TextureRect
## A card picture that moves: a loop filmed in the person's own scene by tools/cards.gd, 32 frames on one sheet.
## Sheets are fetched only while the card is in sight, and let go when it is scrolled away.
const COLS = 8
const ROWS = 4
const RATE = 8.0
const SHEET = "res://art/cards/%s.webp"
static var film = null
var path = ""
var mode = 2      # 0 still, 1 while pointed at, 2 always
var row = null    # the scrolling strip it stands in
var sheet = null
var clock = 0.0
var asked = false
var still = null

static func has(key): return key != "" and ResourceLoader.exists(SHEET % key.to_lower())

func begin(key, how, strip):
 path = SHEET % key.to_lower()
 mode = how
 row = strip
 still = texture

func seen():
 if not is_visible_in_tree(): return false
 var r = get_global_rect()
 if is_instance_valid(row) and not row.get_global_rect().intersects(r): return false
 return mode == 2 or get_parent().get_global_rect().has_point(get_global_mouse_position())

func _process(delta):
 if mode == 0 or path == "": return
 if not seen():
  if sheet: rest()
  return
 if not sheet:
  if not asked:
   asked = ResourceLoader.load_threaded_request(path) == OK
   return
  var at = ResourceLoader.load_threaded_get_status(path)
  if at == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
  if at != ResourceLoader.THREAD_LOAD_LOADED:
   path = ""
   return
  sheet = ResourceLoader.load_threaded_get(path)
  asked = false
  clock = 0.0
  if film == null: film = load("res://art/living.gdshader")
  material = ShaderMaterial.new()
  material.shader = film
  texture = sheet
  # The sheet is wider than the card. The shader picks out one square frame of it.
  stretch_mode = STRETCH_SCALE
 clock += delta
 material.set_shader_parameter("at", fposmod(clock * RATE, COLS * ROWS))

func rest():
 material = null
 sheet = null
 texture = still
 stretch_mode = STRETCH_KEEP_ASPECT_COVERED
