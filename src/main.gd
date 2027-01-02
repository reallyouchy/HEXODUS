extends Node
const Anthem = preload("res://src/anthem.gd")
const Shared = preload("res://src/anthem_book_3.gd")
const Menu = preload("res://src/ui/menu.gd")
const Almanac = preload("res://src/almanac.gd")
const Controls = preload("res://src/controls.gd")
const Sim = preload("res://src/simulation.gd")
const Globe = preload("res://src/globe.gd")
const UI = preload("res://src/ui.gd")
const Atlas = preload("res://src/atlas.gd")
const Mini = preload("res://src/minimap.gd")
const Replay = preload("res://src/replay.gd")
const Orrery = preload("res://src/orrery.gd")
const Starmap = preload("res://src/starmap.gd")
const Webmap = preload("res://src/webmap.gd")
const Netplay = preload("res://src/netplay.gd")
const Climate = preload("res://src/climate.gd")
const SYSTEMS = ["Knowledge", "Culture", "Religion", "Economy", "Government", "Diplomacy", "Space", "Environment"]
const SEASONS = ["Spring", "Summer", "Autumn", "Winter"]
const LENSES = ["Terrain", "Borders", "Climate", "Resources", "Hazards", "Population", "Culture", "Religion", "Trade", "Diplomacy", "Environment", "Settling"]
var ui = UI.new()
var g = Globe.new()
var sim = Sim.new()
var hud = Control.new()
var layer = CanvasLayer.new()
var bg = CanvasLayer.new()
var backplate
var atlas = Atlas.new()
var card = preload("res://src/ui/card.gd").new()
var film
const Opening = preload("res://src/opening.gd")
var opener = Opening.new()
var mode = "intro"
var modal = ""
var page = 0
var actor = null
var settle = null
var chosen = -1
var drag_start = Vector2.ZERO
var dragging = false
var dragged = false
var clock = 0.0
var choice = 0
var count = 1
var pace = 1
var world_seed = 78
var muted = false
var music = AudioStreamPlayer.new()
var anthem = Anthem.new()
var field = preload("res://src/soundfields.gd").new()
var landscape_quality = 1 if OS.has_feature("web") else 2
var photo = false
var photo_hour = 0
var previous_grid = 0.28
const HOURS = [-1.0, -1.26, 0.0, 1.21, 1.64, 3.14]
var notice
var expire = 0.0
var court
var director
var court_anim
var stage_cam
var stage_time = 0.0
var talk_left = 0.0
var opening = 0.0       # seconds left before whoever is at work looks up
var court_mood = ""
var close_up = 0.0
var bars = []
var tune = "anthem"
var vol_music = 1.0
var vol_fx = 1.0
var vol_amb = 1.0
var calm = false
var turn_ms = 0
var camera_shake = true
var cine = null
var cine_t = 0.0
var cine_len = 5.8
var cine_then = Callable()
var cine_dist = 1.9
var cine_mode = ""
var cine_kind = ""
var cine_keep = 6.4
var reaction = 0.0
var partner = 0
var response = ""
var treaty = null
var list_offset = 0
var skip
var weather_on = true
var map_opts = false
var mini_shut = false
## A small map of the space maps opened large.
var mini_big = false
var debug_on = false
var dbg_unit = 0
var dbg_path = 0
var dbg_hazard = 0
var guided = true
var effect_pool = []
var orrery = Orrery.new()
var starmap = Starmap.new()
var webmap = Webmap.new()
var web_sel = ""
var net = Netplay.new()
var join_address = ""
var net_note = ""
var net_yours = false
var chat_open = false
var join_seen = -1
var chat_text = ""
var surface
var star_sel = ""
var body_sel = ""
var setup_tab = 0
var civ_offset = 0
var seats = [0, 1, 2, 3, 4, 5]
## Who leads each seat: "Historic", "Random" or one of Temperament.KINDS.
## Peoples drawn at random for a seat. Their names stay hidden until the campaign begins.
var veiled = []
var characters = ["Historic", "Historic", "Historic", "Historic", "Historic", "Historic"]
var controllers = ["Human", "AI", "AI", "AI", "AI", "AI"]
var difficulty = 1
var minors = 12
var aliens = true
var true_time = false
var quick = false
var quick_fight = false
## The others' turns pass at once: nobody is seen walking and no fight is shown.
var quick_turns = false
## Whether the next unit with moves is taken in hand as soon as the last one has its orders.
var auto_next = true
## The row that shows whose turn it is, while the others move. Tests play a round in one go unless they ask for it.
const Turnbar = preload("res://src/ui/turnbar.gd")
var off_turn = null
var staged_turns = null
func stages_turns():
 if staged_turns == null: staged_turns = DisplayServer.get_name() != "headless" and get_tree().get_script() == null
 return staged_turns and not net.active() and not cine
## The turns every age gets, the age a campaign begins in, the one it is won in, and whether it goes on past the last turn.
var age_turns = 40
var start_age = 0
var win_age = 12
var endless = false
var turn_limit:
 get: return 0 if endless else ceili((win_age + 1 + Sim.GRACE) * age_turns)
var disasters = 1
var reveal = false
var victories = ["Domination", "Cultural", "Religious", "Economic", "Scientific", "Diplomatic"]
var map_land = 1
var map_heat = 1
var map_wet = 1
var map_plates = 1
var map_shape = 0
var map_size = 2
var map_world = 0
var tsl = true
var tree_sel = ""
var tree_zoom = 0.78
var tree_pan = null
var tree_query = ""
var tree_cards = {}
var tree_canvas
var tree_map
var tree_dialog
var tree_ctx
var tech_box
var click_id = 0

func _ready():
 ui.trace = func(label): get_node("/root/Log").action(sim, label)
 get_tree().auto_accept_quit = false
 net.name = "Net"
 add_child(net)
 net.peers_changed.connect(func(): if modal == "Lobby": rebuild())
 net.connected.connect(func(ok):
  net_note = "Connected. Waiting for the host to begin." if ok else "Could not connect."
  if modal == "Join": rebuild())
 net.got_state.connect(_net_state)
 net.returned_state.connect(_net_returned)
 net.rejoined.connect(func(seat):
  if sim: net.broadcast(sim.to_bytes(), sim.active)
  if modal == "Remote": rebuild())
 net.chat.connect(func(line):
  toast(line)
  if chat_open: rebuild())
 add_child(bg)
 bg.layer = -1
 bg.visible = false
 var pic = TextureRect.new()
 backplate = pic
 pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 pic.texture = preload("res://art/firmament.jpg")
 ui.put(bg, pic, 0, 0, 1440, 810)
 add_child(g)
 add_child(orrery)
 orrery.visible = false
 add_child(starmap)
 starmap.visible = false
 add_child(webmap)
 webmap.visible = false
 for v in [orrery, starmap, webmap]:
  v.plates.ui = ui
  v.hidden = func(pt): return modal != "" or over_hud(pt)
 add_child(layer)
 ui.put(layer, atlas, 0, 0, 1440, 810)
 var arrows = preload("res://src/spacearrows.gd").new()
 arrows.app = self
 arrows.ui = ui
 ui.put(layer, arrows, 0, 0, 1440, 810)
 ui.put(layer, hud, 0, 0, 1440, 810)
 var over = CanvasLayer.new()
 over.layer = 60
 add_child(over)
 card.ui = ui
 card.app = self
 over.add_child(card)
 # Icons are drawn far smaller than they are kept, so everything flat reads the smaller copies made for that.
 get_tree().root.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 atlas.visible = false
 atlas.globe = g
 atlas.ui = ui
 add_child(music)
 add_child(anthem)
 add_child(field)
 music.volume_db = -60.0
 for i in 6:
  var a = AudioStreamPlayer.new()
  a.bus = "Foley"
  effect_pool.append(a)
  add_child(a)
 ui.sound = sfx
 load_settings()
 # Rows nobody has touched start where the preset puts them.
 var usual = Globe.preset(landscape_quality)
 for k in usual: if g.visuals[k] < 0: g.visuals[k] = usual[k]
 visuals = g.visuals
 g.set_quality(landscape_quality)
 setup_title()
 film = ui.block(layer, 0, 0, 1440, 810, Color.BLACK)
 var shader = ShaderMaterial.new()
 shader.shader = preload("res://art/bang.gdshader")
 film.material = shader
 opener.begin(self)
 skip = ui.txt(layer, "CLICK TO SKIP", 1210, 744, 190, 30, 15, ui.MUTED, true, 2)
 if OS.is_debug_build() and "--capture" in OS.get_cmdline_user_args(): capture.call_deferred()
 for a in OS.get_cmdline_user_args(): if a.begins_with("--check-globe="): check_globe.call_deferred(a.trim_prefix("--check-globe="))

func setup_title():
 g.streaming = DisplayServer.get_name() != "headless"
 if is_instance_valid(notice): notice.queue_free()
 sim = Sim.new()
 sim.setup(1847, 0, 1)
 g.w = sim.world
 g.sim = sim
 g.set_fronts(sim.skies.packed())
 g.title = true
 g.lens = 0
 g.mark(-1)
 g.actors.visible = false
 g.lat = 0.22
 g.lon = -0.33
	# The title renders the galaxy. Defer the spherical mesh until descent.
 g.grove_band = -1
 title_galaxy()

## The height of the name on the title screen. The name and its buttons stand as one block in the middle of the page.
func title_line(): return 213.0 if not OS.has_feature("web") else 240.0

## The title screen shows only the galaxy, the same one players explore later.
func title_galaxy():
 g.visible = false
 backplate.texture = load("res://art/firmament.jpg")
 starmap.selected = ""
 if not starmap.plain or starmap.galaxy != sim.galaxy:
  starmap.plain = true
  starmap.build(sim.galaxy, sim)
 # Close and low, with the heart of the galaxy in the middle of the O of the name.
 starmap.pitch = 0.42
 starmap.distance = 72.0
 starmap.cam.h_offset = 0.0
 starmap.cam.v_offset = (title_line() / 405.0 - 1.0) * starmap.distance * tan(deg_to_rad(starmap.cam.fov / 2.0))
 starmap.visible = true
 starmap.cam.current = true

## The disaster itself, played out over the land it struck.
func disaster_fx(ev):
 g.calamity.hit_sound = sfx.bind("impact")
 g.calamity.play(ev)

const DISASTER_SOUND = {"Earthquake": "quake", "Eruption": "quake", "Flood": "surf", "Hurricane": "gale", "Tsunami": "surf", "Drought": "gale", "Wildfire": "blaze", "Blizzard": "gale", "Tornado": "gale", "Meteorite": "meteor", "Avalanche": "quake", "Sandstorm": "gale", "Locusts": "swarm", "Plague": "swarm"}
var staged = null
## Where to look: the crater, or the middle of the track.
func stage_spot(ev):
 if ev.kind == "Meteorite": return ev.path[0]
 return ev.path[int(ev.path.size() / 2.0)] if ev.kind in ["Tornado", "Avalanche"] else ev.at

func sfx(k):
 click_id = (click_id + 1) % effect_pool.size()
 var a = effect_pool[click_id]
 a.stream = load("res://audio/" + k + ".ogg")
 a.volume_db = (-14.0 if k in ["tap", "footfall", "tentpeg", "brushwood"] else -6.0) + linear_to_db(max(vol_fx, 0.001))
 a.play()

## Music follows the moment: title theme, the age you live in, space, or a leader's motif.
## Whose theme is heard, and in which age: the ruler on screen, otherwise your own, and the main theme outside a game. Empty where the people has none yet.
func anthem_now():
 if mode == "intro": return ["", 0]
 if mode not in ["play", "solar", "galaxy", "cosmos", "surface", "zoom"]: return ["HEXODUS", 0]
 if sim == null: return ["", 0]
 var now = clampi(sim.p.age, 0, 14)
 if modal == "Warlord":
  var kin = sim.Hordes.KIN.get(warlord.get("tribe", ""), warlord.uid % sim.Clans.CLANS.size()) if warlord else 0
  return [Shared.of({"type": "Warden"}, sim.Clans.CLANS[kin][0]), now]
 var f = sim.p
 if modal in ["Audience", "Self"] and partner >= 0:
  if partner >= sim.statecraft.FAR: return ["", 0]
  if partner >= sim.players.size():
   var post = sim.posts[partner - sim.players.size()]
   return [Shared.of(post, sim.Clans.row(post)[0]), now]
  f = sim.players[partner]
 var key = sim.CIVS[f.civ][6]
 return [key, clampi(f.age, 0, 14)] if Anthem.has(key) else ["", 0]

func score():
 var whose = ["", 0] if music.stream_paused else anthem_now()
 anthem.loud = vol_music
 anthem.cue(whose[0], whose[1])
 if whose[0]:
  if tune != "anthem":
   tune = "anthem"
   create_tween().tween_property(music, "volume_db", -60.0, 0.8)
  return
 # Before the first light there is no music.
 if mode == "intro" or tune == "anthem" and music.stream_paused: return
 var want = "orbits"
 if mode in ["solar", "galaxy", "cosmos", "surface"]: want = "age_space"
 elif mode == "play":
  var age = sim.p.age
  want = ["age_stone", "age_stone", "age_stone", "age_bronze", "age_bronze", "age_bronze", "age_medieval", "age_medieval", "age_medieval", "age_renaissance", "age_industrial", "age_modern", "age_space", "age_space", "age_space"][clamp(age, 0, 14)]
  if modal == "Warlord": want = "leader_Warden" if ResourceLoader.exists("res://audio/leader_Warden.ogg") else want
  elif modal in ["Audience", "Self"] and partner >= 0:
   var key = sim.CIVS[sim.players[partner].civ][6] if partner < sim.players.size() else ("Foreign" if partner >= sim.statecraft.FAR else sim.Clans.guise(sim.posts[partner - sim.players.size()]))
   if ResourceLoader.exists("res://audio/leader_%s.ogg" % key): want = "leader_" + key
 if want == tune: return
 tune = want
 var tw = create_tween()
 tw.tween_property(music, "volume_db", -40.0, 0.8)
 tw.tween_callback(func():
  music.stream = load("res://audio/%s.ogg" % want)
  music.stream.loop = not want.begins_with("leader_")
  music.play())
 tw.tween_property(music, "volume_db", (-7.0 if want == "orbits" else -10.0) + linear_to_db(max(vol_music, 0.001)), 1.2)

func soundscape(delta):
 score()
 var active = mode == "play" and modal not in ["Pass", "Victory", "Remote"]
 g.motion = not calm
 g.steady = calm or not camera_shake
 g.quick = quick or off_turn != null and off_turn.fast()
 g.quick_fight = quick_fight or off_turn != null and off_turn.fast()
 if not is_instance_valid(presence):
  presence = preload("res://src/presence.gd").new()
  g.land.add_child(presence)
 if active: presence.update(g, sim, delta)
 field.voice = "workyard" if (is_instance_valid(site_works) or is_instance_valid(megawork)) and cine_t < RAISE else presence.bed
 if mode in ["solar", "galaxy", "cosmos", "surface"] and modal not in ["Pass", "Victory", "Remote"]: field.mix_strange(mode, surface if mode == "surface" else null, vol_amb, delta)
 else: field.mix_field(g, sim, active, vol_amb, delta)

func _process(delta):
 thin_life()
 soundscape(delta)
 keep_going(delta)
 if push_dir: push_on(delta)
 if map_due and Time.get_ticks_msec()>map_due and off_turn == null:
  map_due=0
  if mode=="play":g.rebuild()
 if modal == "Join" and Engine.get_process_frames() % 30 == 0:
  var n = net.games().size()
  if n != join_seen:
   join_seen = n
   rebuild()
 clock += delta
 if watching() and watch_on and not skipping and modal == "" and not cine:
  watch_due += delta * Watch.RATES[watch_rate]
  if watch_due > 1.3: watch_step()
 # Whoever comes into view on the map is introduced there and then.
 if mode == "play" and sim and sim.humans == 1 and not cine and modal == "" and not watching() and off_turn == null:
  meet_due += delta
  if meet_due > 0.8:
   meet_due = 0.0
   play_scenes(meet_news())
 if is_instance_valid(notice):
  expire -= delta
  notice.modulate.a = clamp(expire * 2, 0.0, 1.0)
 if cine:
  # A piece in someone's hands is not taken away.
  if grip: grip_hold = 5.0
  elif grip_hold > 0.0: grip_hold -= delta
  if grip_hold <= 0.0 or cine_t < 2.0 or cine_mode != "work": cine_t += delta
  var q = cine_t * 5.8 / cine_len
  if cine_mode == "":
   sweep(delta)
   g.distance = lerp(cine_keep, cine_keep * cine_dist + 6.0 * sign(cine_dist - 1.0), smoothstep(0.0, 1.0, min(cine_t / (2.0 * cine_len / 5.8), 1.0)) * (1.0 - smoothstep(4.0, 5.5, q)))
  else: scene_step()
  var k = smoothstep(0.0, 0.8, cine_t) * (1.0 - smoothstep(5.0, 5.8, q))
  for node in cine.get_children():
   if node.has_meta("bar"): node.size.y = 60.0 * k
   if node.has_meta("bar_bottom"): node.position.y = 810.0 - node.size.y
  var text = cine.get_node_or_null("Words")
  if text: text.modulate.a = smoothstep(0.8, 1.8, cine_t) * (1.0 - smoothstep(4.6, 5.4, q))
  var hall = cine.get_node_or_null("Gallery")
  if hall: hall.modulate.a = smoothstep(0.3, 1.4, cine_t) * (1.0 - smoothstep(4.8, 5.6, q))
  if hall: get_viewport().disable_3d = hall.modulate.a > 0.98
  var tint = cine.get_node_or_null("Tint")
  if tint: tint.modulate.a = smoothstep(0.0, 1.5, cine_t) * (1.0 - smoothstep(5.0, 5.8, q))
  if cine_t >= cine_len: end_cinematic()
 if is_instance_valid(court):
  stage_time += delta
  # As long as they are in sight they need no entrance when the window is drawn again.
  if stages.has(stage_want): stages[stage_want].shown = Time.get_ticks_msec()
  director.flicker(clock)
  keep_pace(delta)
  if opening > 0.0:
   opening -= delta
   if opening <= 0.0: greet_visitor()
  Foley.keep(self, delta)
  if talk_left > 0.0:
   talk_left -= delta
   if talk_left <= 0.0 and court_anim: court_anim.play(bearing("Idle"), 0.6)
  close_up = move_toward(close_up, 1.0 if talk_left > 0.0 else 0.0, delta * 0.8)
  var t = smoothstep(0.0, 1.0, clamp(stage_time / 3.2, 0.0, 1.0))
  var drift = Vector3.ZERO if calm else Vector3(0.03 * sin(clock * 0.37), 0.02 * sin(clock * 0.53), 0.02 * sin(clock * 0.29))
  if "temper" in director: director.temper = "" if court_mood in ["Idle", "Work"] else court_mood
  if "busy" in director: director.busy = 1.0 if court_anim and court_anim.current_animation == "Work" else 0.0
  director.process_stage(court, stage_time, modal == "Setup", calm, modal != "Setup" and sim.p != null and partner in sim.p.war)
  director.shot(stage_cam, modal == "Setup", 1.0 if modal == "Setup" or calm else t, close_up, drift)
  for b in bars:
   if is_instance_valid(b):
    b.size.y = lerp(0.0, float(b.get_meta("full")), smoothstep(0.0, 1.0, clamp(stage_time / 1.2, 0.0, 1.0)))
    if b.has_meta("bottom"): b.position.y = b.get_meta("bottom") - b.size.y
 if mode in ["intro", "title"]: starmap.yaw += delta * 0.05
 if mode == "loading" and is_instance_valid(gauge) and not gate:
  gauge.scale.x = move_toward(gauge.scale.x, Pace.progress, delta * 0.5)
  if Pace.note and gauge_note.text != Pace.note: gauge_note.text = Pace.note
 if mode == "intro":
  if opener.birth(self, delta): show_title()
 if mode == "zoom":
  # A lost second while shaders are made ready must not swallow the flight, so slow frames count for less.
  clock -= maxf(0.0, delta - 0.1)
  var t = opener.fly(self)
  if t >= 1.0: arrive()

func clear_ui():
 bars.clear()
 if not (cine and cine_mode == "war"): leave_war()
 for child in hud.get_children():
  hud.remove_child(child)
  child.queue_free()
 hud.modulate = Color.WHITE

func show_title(back = false):
 ui.trace.call("title")
 var born = mode == "intro"
 opener.close(self)
 if photo: set_photo(false)
 mode = "title"
 modal = ""
 clock = 0
 clear_ui()
 # The title keeps the common teal, whatever menu or ending came before it.
 ui.wear("")
 atlas.visible = false
 film.visible = false
 skip.visible = false
 if not g.title: setup_title()
 else: title_galaxy()
 if not back: title_text()
 # Out of the opening the name rises over the galaxy that has just come to rest.
 if born and DisplayServer.get_name() != "headless":
  hud.modulate.a = 0.0
  create_tween().tween_property(hud, "modulate:a", 1.0, 0.9)

## The name and the ways in, as one block in the middle of the screen. They step aside while a window is open.
func title_text():
 # The name in light gold, with a dark oval behind the whole word so it stands clear of the galaxy.
 var halo = GradientTexture2D.new()
 halo.fill = GradientTexture2D.FILL_RADIAL
 halo.fill_from = Vector2(0.5, 0.5)
 halo.fill_to = Vector2(1.0, 0.5)
 halo.width = 256
 halo.height = 256
 halo.gradient = Gradient.new()
 halo.gradient.offsets = PackedFloat32Array([0.0, 0.5, 0.8, 1.0])
 halo.gradient.colors = PackedColorArray([Color(0.0, 0.01, 0.02, 0.3), Color(0.0, 0.01, 0.02, 0.22), Color(0.0, 0.01, 0.02, 0.07), Color(0.0, 0.01, 0.02, 0.0)])
 var glow = ui.put(hud, TextureRect.new(), 230, title_line() - 140, 980, 280)
 glow.texture = halo
 glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 glow.name = "TitleHalo"
 ui.wordmark(hud, 720, title_line(), 150)
 var can = Sim.Saves.any()
 # One column under the name, from the newest game down to the way out.
 var web = OS.has_feature("web")
 var y = title_line() + 114
 ui.btn(hud, "New Civilization", 539, y, 362, 56, open.bind("Setup"), 1, "", 24, true)
 ui.btn(hud, "Continue", 539, y + 64, 177, 46, load_campaign if can else Callable(), 0, "Resume your last turn", 20, true)
 ui.btn(hud, "Load", 724, y + 64, 177, 46, func(): open("Saves"), 0, "Saved games", 20, true)
 ui.btn(hud, "Scenarios", 539, y + 118, 177, 46, func(): open("Scenarios"), 0, "Begin at a real moment of history, or make one of your own", 20, true)
 ui.btn(hud, "Multiplayer", 724, y + 118, 177, 46, func(): open("Join"), 0, "Join a game hosted on another computer. To host one, start a new civilization and set a seat to Online", 20, true)
 ui.btn(hud, "Settings", 539, y + 172, 362, 46, func(): open("Settings"), 0, "", 20, true)
 ui.btn(hud, "Map and Scenario Maker", 539, y + 226, 362, 46, open_maker.bind(""), 0, "Draw a world of your own, on a flat map or on a globe, and play on it", 20, true)
 if not web:
  # The way out is a word, not one more box.
  var out = ui.btn(hud, "Exit", 660, y + 284, 120, 40, shutdown, 2, "Quit HEXODUS", 20, true)
  for style in ["normal", "hover", "pressed"]: out.add_theme_stylebox_override(style, StyleBoxEmpty.new())
 ui.txt(hud, "ALPHA   /   " + str(ProjectSettings.get_setting("application/config/version", "0.3")), 35, 764, 325, 30, 14, ui.MUTED, true)

## The map maker lies over the title and holds its map until the game is left.
const MakerUI = preload("res://src/ui/maker.gd")
var maker
## The map a new game is played on when the world is set to My map: what `Paint.read` gave, and its name.
var drawn_map = null
var drawn_name = ""
func open_maker(path = ""):
 if not maker:
  maker = preload("res://src/maker.gd").new()
  maker.app = self
  maker.ui = ui
  ui.put(layer, maker, 0, 0, 1440, 810, true)
  layer.move_child(maker, hud.get_index())
 maker.visible = true
 starmap.visible = false
 get_viewport().disable_3d = true
 mode = "maker"
 modal = ""
 maker.look()
 rebuild()
 if path:
  toast("Drawing the world")
  for k in 3: await get_tree().process_frame
  if maker.tale.take(path): MakerUI.turn_to(self, true)
  else: toast("This file cannot be read")

func save_tale():
 var path = maker.tale.save()
 toast("Saved. It waits under Scenarios, Yours" if path else "It could not be saved")
 return path
func play_tale():
 var path = save_tale()
 if not path: return
 hide_maker()
 show_title()
 Tales.tab = 1
 Tales.picked = path
 open("Scenarios")
func new_tale():
 maker.tale.blank()
 maker.tale.measure()
 maker.marks.queue_redraw()
 modal = ""
 rebuild.call_deferred()

func hide_maker():
 get_viewport().disable_3d = false
 if maker: maker.visible = false

func leave_maker():
 hide_maker()
 show_title()

func play_map():
 drawn_map = maker.map()
 drawn_name = maker.title
 if not maker.w.tiles.any(func(t): return t.kind == "Plains" and t.bio not in ["Ice", "Tundra"]):
  toast("There is no open land to begin on")
  return
 hide_maker()
 show_title()
 open("Setup")
 map_world = 2
 map_size = SIZE_OPTS.map(func(x): return x[1]).find(maker.size_now)
 if map_size < 0: map_size = SIZE_OPTS.size() - 1
 set_count(SEATS[map_size])
 setup_tab = 2
 rebuild()

func toggle_audio():
 muted = not muted
 AudioServer.set_bus_mute(0, muted)
 rebuild()

func choose(i):
 choice = i
 rebuild()

const LAND_OPTS = [["Archipelago", 0.26], ["Standard", 0.36], ["Continents", 0.44], ["Pangaea", 0.52]]
const SIZE_OPTS = [["Tiny · 642", {"freq": 8}], ["Small · 1,212", {"freq": 11}], ["Standard · 2,562", {"depth": 4}], ["Large · 5,762", {"freq": 24}], ["Huge · 10,242", {"depth": 5}]]
const HEAT_OPTS = [["Ice age", -0.12], ["Temperate", 0.0], ["Hothouse", 0.1]]
const WET_OPTS = [["Arid", -0.12], ["Normal", 0.0], ["Lush", 0.12]]
const SHAPE_OPTS = [["Natural", {}], ["Broken coasts", {"fray": 1.9, "rifts": 1.5}], ["Island chains", {"arcs": 3.0, "fray": 1.3}], ["Inland seas", {"rifts": 2.0, "basins": 2.4}]]
const PLATE_OPTS = [["Few plates", 6], ["Normal plates", 10], ["Many plates", 16]]
const DIFFICULTY = ["Gentle", "Standard", "Hard", "Brutal"]
func sim_levels(): return preload("res://src/rival.gd").LEVELS.map(func(r): return r.text)

var editing_seat = 0
func hidden(i): return seats[i] in veiled
## Gives a seat a people nobody else has, drawn at random and kept secret.
func draw_seat(i, quiet = false):
 var spare = range(sim.RULERS.size()).filter(func(k): return k not in seats or k == seats[i])
 # One whose homelands nobody else at the table claims, as long as there is one.
 var home = func(k): return sim.world.from_latlon(sim.HOMELANDS[k][0], sim.HOMELANDS[k][1])
 var near = seats.filter(func(k): return k != seats[i]).map(home)
 var roomy = spare.filter(func(k): return not near.any(func(v): return v.dot(home.call(k)) > 0.98))
 veiled.erase(seats[i])
 seats[i] = (roomy if roomy else spare).pick_random()
 veiled.append(seats[i])
 choice = seats[0]
 if not quiet: rebuild()
## A seat takes a people by name. A secret seat that held it draws another, and nobody hears of it.
func name_seat(i, k):
 var other = seats.find(k)
 var secret = other >= 0 and other != i and k in veiled
 veiled.erase(seats[i])
 veiled.erase(k)
 if other >= 0 and other != i: seats[other] = seats[i]
 seats[i] = k
 if k not in named: named.append(k)
 if secret: draw_seat(other, true)
 choice = seats[0]
 rebuild()
## Until someone picks a leader, the first seat is a surprise.
var unpicked = true
## Peoples chosen by name for a seat.
var named = []

## The seed of the last game begun here, so the next one never repeats it unless the player types it in.
var last_seed = -1
func roll_seed():
 world_seed = 1 + (world_seed - 1 + randi_range(1, 999998)) % 999999

func setup_panel():
 var d = frame("A new civilization", 1150, 770)
 var tabs = ["Civilization", "Players", "Map", "Game", "Space"]
 for i in tabs.size():
  ui.btn(d, tabs[i], 38 + i * 176, 85, 166, 42, func(): setup_tab = i; rebuild(), 3 if setup_tab == i else 0, "", 18, true)
 ui.rule(d, 38, 140, 1074)
 if setup_tab == 0:
  setup_civilization(d)
 else:
  var page_body = ui.put(d, Control.new(), 75, 31, 1000, 600)
  match setup_tab:
   1: setup_players(page_body)
   2: setup_map(page_body)
   3: setup_game(page_body)
   4: setup_space(page_body)
 var world = drawn_name if map_world == 2 else ("Earth, true starts" if tsl else "Earth") if map_world == 1 else LAND_OPTS[map_land][0]
 ui.rule(d, 38, 667, 1074)
 ui.txt(d, "%s   ·   %d human, %d AI   ·   %s   ·   %s   ·   seed %d" % ["Random leader" if hidden(0) else sim.CIVS[seats[0]][0], controllers.count("Human"), controllers.count("AI"), world, DIFFICULTY[difficulty], world_seed], 40, 691, 760, 40, 16, ui.MUTED, false, 0, true)
 var gone = absent_text()
 if gone: ui.txt(d, gone, 40, 722, 770, 40, 14, Color("ffb09a"), false, 0, true).tooltip_text = gone
 ui.btn(d, "Begin", 822, 683, 290, 60, embark, 1, "", 24, true)

## Another seat takes this people. Whoever held it takes the seat's old one.
func seat_civ(i, k): name_seat(i, k)

func edit_civ(i):
 editing_seat = i
 setup_tab = 0
 rebuild()

func select_civ(index):
 unpicked = false
 name_seat(editing_seat, index)

## Every people by name, and those that share a name by leader.
var civ_ranks = []
func civ_order():
 if civ_ranks.size() != sim.RULERS.size():
  civ_ranks = range(sim.RULERS.size())
  civ_ranks.sort_custom(func(a, b): return (sim.CIVS[a][0] + " " + sim.CIVS[a][1]).naturalnocasecmp_to(sim.CIVS[b][0] + " " + sim.CIVS[b][1]) < 0)
 return civ_ranks

func setup_civilization(d):
 # This page is for your own people. The others are chosen on the page of players.
 editing_seat = 0
 var index = seats[0]
 var list = ui.scroll(d, 38, 154, 482, 501, 42 * (sim.RULERS.size() + 1))
 var scroll = list.get_parent()
 scroll.name = "Civilizations"
 scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
 var bar = scroll.get_v_scroll_bar()
 bar.custom_minimum_size.x = 14.0
 bar.add_theme_stylebox_override("scroll", ui.box(ui.BLUE, ui.LINE))
 bar.add_theme_stylebox_override("grabber", ui.box(ui.GOLD, ui.PALE))
 bar.add_theme_stylebox_override("grabber_highlight", ui.box(ui.PALE, ui.GOLD))
 bar.value_changed.connect(func(v): civ_offset = int(v))
 var lucky = hidden(0)
 var line = 0 if lucky else 42 * (civ_order().find(index) + 1)
 scroll.set_deferred("scroll_vertical", clampi(civ_offset, line + 39 - 501, line))
 var dice = ui.btn(list, "", 0, 0, 462, 39, func(): unpicked = true; draw_seat(0), 3 if lucky else 0, "Any leader who is not in play yet. You find out who when the campaign begins")
 dice.name = "RandomLeader"
 mystery(dice, 12, 4, 31)
 ui.txt(dice, "Random", 54, 1, 148, 36, 18, ui.PALE if lucky else ui.TEXT, true)
 ui.txt(dice, "A surprise", 205, 1, 205, 36, 17, ui.TEXT if lucky else ui.MUTED)
 if lucky:
  ui.block(dice, 0, 2, 3, 35, ui.GOLD)
  ui.diamond(dice, 437, 20, ui.GOLD, 5.0)
 var ranks = civ_order()
 for at in ranks.size():
  var i = ranks[at]
  var civ = sim.CIVS[i]
  var mine = i == index and not lucky
  var taken = -1 if i in veiled else seats.find(i)
  var tip = "Swap civilizations with seat %d" % (taken + 1) if taken >= 0 and not mine else civ[1]
  var b = ui.btn(list, "", 0, 42 * (at + 1), 462, 39, select_civ.bind(i), 3 if mine else 0, tip)
  ui.badge(b, "../civilizations/" + civ[6], Color(hues_of(i)[0]), Color(hues_of(i)[1]), 12, 4, 31)
  ui.txt(b, civ[0], 54, 1, 148, 36, 18, ui.PALE if mine else ui.TEXT, true)
  ui.txt(b, civ[1], 205, 1, 205, 36, 17, ui.TEXT if mine else ui.MUTED)
  if mine:
   ui.block(b, 0, 2, 3, 35, ui.GOLD)
   ui.diamond(b, 437, 20, ui.GOLD, 5.0)
  elif taken >= 0: ui.txt(b, "P%d" % (taken + 1), 417, 1, 40, 36, 14, ui.MUTED, false, 1)
  var note = start_note(i)
  if note:
   ui.alert(b, 400, 19)
   b.tooltip_text = tip + "\n" + note
 if lucky:
  var blank = ui.panel(d, 524, 154, 588, 501, Color("164447"), ui.LINE)
  mystery(blank, 214, 96, 160)
  ui.txt(blank, "Random leader", 22, 286, 544, 44, 30, ui.PALE, true, 1)
  ui.txt(blank, "One of the %d leaders, drawn anew each time you begin. Choose a name on the left to lead a people of your own choice." % sim.RULERS.size(), 84, 338, 420, 72, 16, ui.MUTED, false, 1, true)
  return
 var row = sim.CIVS[index]
 var accent = Color(hues_of(index)[0])
 var card = ui.panel(d, 524, 154, 588, 501, Color("164447"), ui.LINE)
 var portrait = ui.put(card, Control.new(), 2, 2, 584, 176)
 portrait.clip_contents = true
 stage_view(portrait, 584, 176, row[6], accent)
 var grad = GradientTexture2D.new()
 grad.fill_from = Vector2(0.0, 0.0)
 grad.fill_to = Vector2(0.52, 0.0)
 grad.gradient = Gradient.new()
 grad.gradient.colors = PackedColorArray([Color("124a4ee6"), Color("124a4e00")])
 var veil = ui.put(portrait, TextureRect.new(), 0, 0, 584, 176)
 veil.texture = grad
 ui.badge(portrait, "../civilizations/" + row[6], accent, Color(hues_of(index)[1]), 22, 14, 56)
 ui.txt(portrait, row[0], 22, 74, 280, 44, 30, ui.PALE, true)
 ui.txt(portrait, row[1], 23, 117, 270, 32, 22, Color.WHITE)
 ui.block(card, 2, 178, 584, 2, accent)
 ui.txt(card, sim.Civics.TITLES[index].to_upper(), 22, 185, 545, 24, 14, ui.GOLD)
 # The rule nobody else plays by comes first. What it adds to that is told in small print, and in full on hover.
 var creed = ui.txt(card, sim.Creeds.text(index), 22, 206, 544, 38, 14, ui.TEXT, false, 0, true)
 creed.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 var all = ui.txt(card, sim.Gifts.words("CIVS", index), 22, 246, 544, 18, 11, ui.MUTED)
 all.clip_text = true
 all.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
 all.tooltip_text = row[3].replace(". ", "\n")
 all.mouse_filter = Control.MOUSE_FILTER_STOP
 var bias = sim.world.START_BIASES[index][0]
 ui.txt(card, "Preferred start    ·    " + bias, 22, 262, 546, 27, 16, accent)
 ui.rule(card, 22, 297, 544)
 var unit = sim.UNITS[row[4]]
 var building = sim.BUILD[row[5]]
 for j in 2:
  var x = 22 + j * 278
  signature(card, row, j, x, 312, 120)
  ui.txt(card, ["UNIQUE UNIT", "UNIQUE STRUCTURE"][j], x + 130, 311, 140, 20, 12, ui.GOLD)
  ui.txt(card, row[4 + j], x + 130, 332, 140, 46, 17, ui.PALE, true, 0, true)
  var data = unit if j == 0 else building
  ui.txt(card, "%s\n%d industry" % [data[0], 2 * data[1]], x + 130, 382, 140, 50, 14, ui.MUTED, false, 0, true)
  var stats = "%d power   ·   %d range   ·   %d moves" % [unit[2], unit[3], unit[4]] if j == 0 else building[2]
  ui.txt(card, stats, x, 442, 266, 48, 15, ui.TEXT, false, 0, true)

## The sign of a leader nobody knows yet.
func mystery(parent, x, y, px):
 var p = ui.put(parent, Panel.new(), x, y, px, px)
 p.mouse_filter = Control.MOUSE_FILTER_IGNORE
 p.add_theme_stylebox_override("panel", ui.skin(ui.field("1f5f66"), px, px, 0.0, Color(ui.GOLD, 0.95)))
 ui.txt(p, "?", 0, -px * 0.02, px, px, int(px * 0.68), ui.GOLD, true, 1)
 return p

## A picture of a civilization's own unit (j = 0) or building (j = 1), from tools/gallery.gd.
func signature(parent, row, j, x, y, size):
 var edge = ui.panel(parent, x, y, size, size, ui.INK, Color(row[7]), 3)
 edge.tooltip_text = row[4 + j]
 var pic = ui.put(edge, TextureRect.new(), 2, 2, size - 4, size - 4)
 pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
 pic.texture = load("res://art/signature/%s_%s.webp" % [row[6].to_lower(), ["unit", "seat"][j]])

## Take a people out of the coming campaign, or bring in one more. The first seat is your own and stays.
func remove_seat(i):
 if i <= 0 or i >= seats.size() or seats.size() <= 2: return
 veiled.erase(seats[i])
 for line in [seats, controllers, characters]: line.remove_at(i)
 tinting = -1
 editing_seat = 0
 rebuild()

## The colours chosen for a civilization, by its number: [first, second]. Without a choice it wears its own.
var hues = {}
## The seat whose colours are being chosen, or -1.
var tinting = -1
func hues_of(k): return hues.get(k, [sim.CIVS[k][7], Arms.SECOND[k % Arms.SECOND.size()]])
func tint_seat(i):
 tinting = -1 if tinting == i else i
 rebuild()
func paint(k, j, c):
 var two = hues_of(k).duplicate()
 two[j] = c
 hues[k] = two
 rebuild()
func plain(k):
 hues.erase(k)
 rebuild()

func paint_box(d):
 var k = seats[tinting]
 var row = sim.CIVS[k]
 var two = hues_of(k)
 ui.block(d, 234, 264, 556, 330, Color("0e3a40"))
 var box = ui.panel(d, 232, 262, 560, 334, Color("0f3336fa"), ui.GOLD, 6)
 box.name = "Colors"
 ui.badge(box, "../civilizations/" + row[6], Color(two[0]), Color(two[1]), 22, 18, 64)
 ui.txt(box, row[0], 100, 18, 260, 34, 22, ui.PALE, true)
 ui.txt(box, "%s wears these on borders, badges and crests" % row[1], 100, 50, 440, 24, 14, ui.MUTED)
 for j in 2:
  var y = 98 + j * 92
  ui.txt(box, ["First color", "Second color"][j], 22, y, 200, 24, 15, ui.GOLD, true)
  ui.txt(box, ["the crest, the line of the border", "behind the crest, beside the line"][j], 160, y, 380, 24, 13, ui.MUTED)
  for n in Arms.SWATCHES.size():
   var c = Arms.SWATCHES[n]
   var b = ui.btn(box, "", 22 + (n % 13) * 40, y + 27 + int(n / 13) * 29, 36, 25, paint.bind(k, j, c), 0, "#" + c)
   var on = c == two[j]
   for style in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(style, ui.box(Color(c), ui.PALE if on or style != "normal" else Color(0, 0, 0, 0.5), 4, 3 if on else (2 if style != "normal" else 1)))
 ui.btn(box, "Its own colors", 22, 286, 170, 36, plain.bind(k) if hues.has(k) else Callable(), 0, "Back to the colors this people always had", 15)
 ui.btn(box, "Done", 418, 286, 120, 36, tint_seat.bind(tinting), 1, "", 16)

func set_count(n):
 tinting = -1
 var spare = range(sim.RULERS.size()).filter(func(k): return k not in seats)
 while seats.size() < n:
  seats.append(spare.pop_front())
  controllers.append("AI")
  # Whoever joins a table of surprises is one too.
  if veiled:
   draw_seat(seats.size() - 1, true)
   spare = range(sim.RULERS.size()).filter(func(k): return k not in seats)
 while characters.size() < n: characters.append(characters.back())
 characters.resize(n)
 seats.resize(n)
 veiled = veiled.filter(func(k): return k in seats)
 controllers.resize(n)
 # Two city states for every people, unless someone asks for another number.
 minors = mini(Sim.Clans.share(n), pool.size() if pool else Sim.Clans.STATES.size())
 editing_seat = mini(editing_seat, n - 1)
 rebuild()

func set_minors(n):
 minors = clampi(n, 0, pool.size() if pool else Sim.Clans.STATES.size())
 rebuild()

## The city states that may appear in the next world. With none named, all of them may.
var pool = []
var gathering = false
func toggle_state(j):
 if pool.is_empty(): pool = range(Sim.Clans.STATES.size())
 if j not in pool: pool.append(j)
 elif pool.size() > 1: pool.erase(j)
 if pool.size() == Sim.Clans.STATES.size(): pool = []
 elif minors > pool.size(): minors = pool.size()
 rebuild()

## What the true start holds for a city state: "" when its own ground is free.
func state_note(j):
 if not true_places(): return ""
 return {"gone": "Will not appear: every place it truly stood is taken in this world", "moved": "Its own ground is taken, so it begins at another seat it truly had"}.get(berths().clash.get(j, ""), "")

func setup_states(d):
 var list = Sim.Clans.STATES
 var chosen = pool if pool else range(list.size())
 ui.txt(d, "City states", 44, 122, 300, 34, 22, ui.GOLD, true)
 ui.txt(d, "%d of %d may appear   ·   this world holds %d of them" % [chosen.size(), list.size(), mini(minors, chosen.size())], 300, 128, 660, 28, 16, ui.MUTED)
 var a = ui.scroll(d, 44, 162, 926, 380, ceili(list.size() / 5.0) * 50)
 var order = range(list.size())
 order.sort_custom(func(x, y): return list[x][0] < list[y][0])
 for n in order.size():
  var j = order[n]
  var b = ui.btn(a, list[j][0], (n % 5) * 180, int(n / 5.0) * 50, 172, 43, toggle_state.bind(j), 3 if j in chosen else 0, "%s   ·   %s   ·   %s" % [Arms.Archetypes.named(list[j][0]), list[j][1], Sim.Clans.words(list[j])])
  # Its icon on the black that city states wear, and the name in the room beside it.
  ui.badge(b, Arms.Archetypes.icon(list[j][0]), Arms.Archetypes.hue(Arms.Archetypes.named(list[j][0])), Arms.BLACK, 6, 6, 31)
  b.text = "       " + b.text
  if list[j][0].length() > 12: b.add_theme_font_size_override("font_size", 15)
  if j not in chosen: b.modulate.a = 0.62
  var note = state_note(j)
  if note:
   ui.alert(b, 162, 10)
   b.tooltip_text = note + "\n" + b.tooltip_text
 ui.btn(d, "All", 44, 552, 130, 44, func(): pool = []; rebuild(), 0, "Any of them may appear")
 ui.btn(d, "Clear", 182, 552, 130, 44, func(): pool = [Sim.Clans.RAPA]; minors = 1; rebuild(), 0, "Start from one and add those you want")
 ui.btn(d, "Without conflicts", 320, 552, 230, 44, func(): pool = chosen.filter(func(j): return state_note(j) == ""); minors = mini(minors, pool.size()); rebuild(), 0, "Leaves out every one whose own ground is taken")
 ui.btn(d, "Place all chosen", 558, 552, 168, 44, func(): minors = chosen.size(); rebuild(), 0, "Everyone chosen here appears, as far as there is room")
 ui.btn(d, "Done", 734, 552, 222, 44, func(): gathering = false; rebuild(), 3)

func setup_players(d):
 if gathering:
  setup_states(d)
  return
 ui.txt(d, "Peoples", 44, 124, 120, 34, 18, ui.GOLD, true)
 var most = sim.RULERS.size()
 ui.btn(d, "−", 170, 122, 46, 38, set_count.bind(maxi(2, seats.size() - 1)), 0, "One people fewer", 20)
 ui.txt(d, str(seats.size()), 216, 128, 52, 28, 20, ui.PALE, true, 1)
 ui.btn(d, "+", 268, 122, 46, 38, set_count.bind(mini(most, seats.size() + 1)), 0, "One people more, up to all %d" % most, 20)
 var presets = [2, 3, 4, 6, 8, 12, 16, 24, most]
 for j in presets.size():
  var n = presets[j]
  ui.btn(d, "All %d" % n if n == most else str(n), 330 + j * 69, 122, 92 if n == most else 63, 38, set_count.bind(n), 3 if n == seats.size() else 0, "%d peoples share the world%s" % [n, ". A crowded world suits a large map, and turns take longer" if n > 12 else ""], 16)
 ui.txt(d, "City states", 44, 170, 120, 34, 18, ui.GOLD, true)
 var full = pool.size() if pool else Sim.Clans.STATES.size()
 ui.btn(d, "−", 170, 168, 46, 38, set_minors.bind(minors - 1) if minors > 0 else Callable(), 0, "One city state fewer", 20).name = "FewerStates"
 ui.txt(d, str(minors), 216, 174, 52, 28, 20, ui.PALE, true, 1)
 ui.btn(d, "+", 268, 168, 46, 38, set_minors.bind(minors + 1) if minors < full else Callable(), 0, "One city state more, up to %d" % full, 20).name = "MoreStates"
 var towns = [0, 4, 8, 12, 18, 24, Sim.Clans.STATES.size()]
 for j in towns.size():
  var n = towns[j]
  ui.btn(d, str(n), 330 + j * 69, 168, 63, 38, set_minors.bind(n), 3 if n == minors else 0, "%d independent city states. Barbarian clans depend on the size of the world" % n, 16)
 var all_of = range(Sim.Clans.STATES.size()) if pool.is_empty() else pool
 var choose = ui.btn(d, "Choose   ›" if pool.is_empty() else "%d chosen   ›" % pool.size(), 826, 168, 148, 38, func(): gathering = true; rebuild(), 0, "Choose which city states may appear", 15)
 var clashing = all_of.filter(func(j): return state_note(j) != "")
 if clashing:
  ui.alert(choose, 138, 8)
  choose.tooltip_text = "%d of them find their own ground taken in this world" % clashing.size()
 ui.txt(d, "Characters", 44, 216, 124, 34, 18, ui.GOLD, true)
 var kinds = Sim.Temperament.choices()
 for j in 2:
  var all = [["Historic", "Every ruler behaves as history remembers them"], ["Random", "Every ruler gets a character at random, settled when the campaign begins"]][j]
  ui.btn(d, all[0], 170 + j * 144, 214, 138, 38, set_characters.bind(all[0]), 3 if characters.all(func(k): return k == all[0]) else 0, all[1], 16)
 ui.txt(d, "or choose for each ruler below", 466, 216, 366, 34, 15, ui.MUTED)
 var two = seats.size() > 6
 var step = 98 if two else 64
 var places = seats.size() + int(seats.size() < most)
 var body = ui.scroll(d, 42, 264, 934, 338, step * (ceili(places / 2.0) if two else places))
 for i in seats.size():
  var row = sim.CIVS[seats[i]]
  var w = 452 if two else 910
  var b = ui.panel(body, (i % 2) * 458 if two else 0, step * (int(i / 2.0) if two else i), w, step - 6, ui.BLUE, Color(hues_of(seats[i])[0]) if controllers[i] == "Human" else ui.LINE)
  if hidden(i): b.add_theme_stylebox_override("panel", ui.box(ui.BLUE, ui.GOLD if controllers[i] == "Human" else ui.LINE))
  var worn = hues_of(seats[i])
  var secret = hidden(i)
  if secret: mystery(b, 7, 9, 38)
  else: ui.arms(b, "../civilizations/" + row[6], Color(worn[0]), Color(worn[1]), 7, 9, 38, 38, tint_seat.bind(i), "Choose the two colors of %s" % row[0])
  ui.fit(ui.txt(b, "Random" if secret else row[0], 53, 5, 156, 28, 18, ui.PALE, true), 156)
  ui.fit(ui.txt(b, "A surprise" if secret else row[1], 53, 30, 156, 22, 14, ui.MUTED), 156)
  var note = "" if secret else start_note(seats[i])
  if note:
   ui.alert(b, 44, 12)
   b.tooltip_text = note
  if not two and not secret: ui.fit(ui.txt(b, row[4] + "   ·   " + row[5], 250, 14, 220, 28, 14, ui.TEXT), 220)
  if controllers[i] == "AI":
   var born = Sim.Temperament.past(seats[i])
   var names = kinds.map(func(k): return "Historic: " + born[0] if k == "Historic" and not secret else k)
   var tips = kinds.map(func(k): return "%s. Admires %s" % [Sim.Temperament.KINDS[born[0]][7], Sim.Temperament.VALUES[born[1]][0]] if k == "Historic" and not secret else ("As history remembers them" if k == "Historic" else ("Settled when the campaign begins" if k == "Random" else Sim.Temperament.KINDS[k][7])))
   var now = maxi(0, kinds.find(characters[i]))
   ui.choose(b, 50 if two else 478, 55 if two else 10, w - 60 if two else 186, 32 if two else 38, names, now, func(j): characters[i] = kinds[j]; rebuild.call_deferred(), tips[now], tips)
  if i == 0: ui.btn(b, "Change   ›", w - 240, 10, 98, 38, edit_civ.bind(0), 0, "Choose your own civilization" + ("" if secret else ". " + row[3]), 14)
  else:
   var pick = ui.choose(b, w - 240, 10, 98, 38, ["?   ·   Random"] + civ_order().map(func(k): return "%s   ·   %s%s" % [sim.CIVS[k][0], sim.CIVS[k][1], "   ·   seat %d" % (seats.find(k) + 1) if k in seats and k not in veiled else ""]), 0 if secret else civ_order().find(seats[i]) + 1, func(j): (draw_seat.call_deferred(i) if j == 0 else seat_civ.call_deferred(i, civ_order()[j - 1])), "Choose this seat’s civilization. One already in play changes seats")
   pick.text = "Change"
  ui.btn(b, controllers[i], w - 136, 10, 88, 38, toggle_seat.bind(i), 3 if controllers[i] != "AI" else 0, "Human plays on this device, Online plays from another computer, AI is the computer", 14)
  if i > 0: ui.btn(b, "×", w - 42, 10, 34, 38, remove_seat.bind(i) if seats.size() > 2 else Callable(), 5, "Take %s out of the campaign" % ("this seat" if secret else row[0]) if seats.size() > 2 else "Two peoples are the fewest", 20)
 if seats.size() < most:
  var i = seats.size()
  ui.btn(body, "+   Add a civilization", (i % 2) * 458 if two else 0, step * (int(i / 2.0) if two else i), 452 if two else 910, step - 6, set_count.bind(i + 1), 0, "One more people. Change it to any of the %d afterwards" % most, 18)
 if tinting >= 0 and tinting < seats.size(): paint_box(d)

func set_characters(how):
 for i in characters.size(): characters[i] = how
 rebuild()

func toggle_seat(i):
 if i == 0:
  toast("The first seat is always a human player")
  return
 var cycle = ["AI", "Human"] if OS.has_feature("web") else ["AI", "Human", "Online"]
 controllers[i] = cycle[(cycle.find(controllers[i]) + 1) % cycle.size()]
 var ordered = controllers.slice(1)
 var rank = {"Human": 0, "Online": 1, "AI": 2}
 ordered.sort_custom(func(a, b): return rank[a] < rank[b])
 controllers = ["Human"] + ordered
 rebuild()

func cell_count():
 var o = SIZE_OPTS[map_size][1]
 return 10 * o.freq * o.freq + 2 if o.has("freq") else 10 * int(pow(4, o.get("depth", 4))) + 2

## Chosen wonders that the real Earth has no room for, because a people starts there or another wonder holds the ground.
func lost_wonders():
 if map_world != 1: return {}
 return Sim.Planet.Heritage.survey(cell_count(), wanted, seats if tsl else []).lost

func lost_text(why):
 var names = why.map(func(j): return sim.CIVS[j][0] if j >= 0 else Sim.Planet.NATURALS[-1 - j][1])
 return "Left out of this world: %s %s on the same ground" % [", ".join(names), "begins" if why[0] >= 0 and names.size() == 1 else ("begin" if why[0] >= 0 else "stands")]

## Where everybody will begin, worked out as the world itself will do it.
var berthed = [null, null]
func berths():
 var now = [seats.duplicate(), map_size, world_seed, minors, controllers.count("Human") + controllers.count("Online"), true_time, pool.duplicate()]
 if berthed[0] != now: berthed = [now, Sim.Clans.berths(sim, world_seed, seats, SIZE_OPTS[map_size][1], minors, now[4], now[5], pool)]
 return berthed[1]
func true_places(): return map_world == 1 and tsl

## What the true start holds for a people at the table: "" when it begins on its own ground.
func start_note(civ):
 if not true_places() or civ not in seats: return ""
 var b = berths()
 if true_time:
  var hour = func(k): return Sim.Scenario.HOUR.get(sim.RULERS[k][6], 9999)
  var elder = seats.filter(func(k): return k != civ and sim.RULERS[k][0] == sim.RULERS[civ][0] and hour.call(k) < hour.call(civ))
  if elder: return "Takes over from %s in %s" % [sim.RULERS[elder[0]][1], Sim.Scenario.say({"step": 12}, {"year": hour.call(civ)})]
 if civ in b.waiting: return "Its homelands are taken. It enters when some of that ground comes free, or takes over an unloyal city there"
 if civ in b.moved: return "Its first homeland is taken, so it begins at another place its people held"
 return ""

## Who has to wait for a place in a world with true starts, in words.
func absent_text():
 if not true_places(): return ""
 var b = berths()
 var out = []
 var late = b.waiting.filter(func(k): return k not in veiled)
 if late: out.append("Waiting for room in their homelands: %s" % ", ".join(late.map(func(k): return "%s of %s" % [sim.CIVS[k][1], sim.CIVS[k][0]])))
 if b.minors < minors: out.append("%d city states found their ground taken" % (minors - b.minors))
 return "   ·   ".join(out)

func option_row(d, y, label, names, current, setter, tip = ""):
 ui.txt(d, label, 44, y + 8, 220, 30, 18, ui.GOLD, true)
 var step = 172 if names.size() < 5 else 688 / names.size()
 for j in names.size():
  var b = ui.btn(d, names[j], 270 + j * step, y, step - 8, 44, setter.bind(j), 3 if j == current else 0, tip[j] if tip is Array else tip)
  if names.size() > 4: b.add_theme_font_size_override("font_size", 14)

## The natural wonders the next world may hold.
var wanted = []
# At random until someone turns that off: `wanted` then holds only those picked by hand, and the rest of the usual number is
# drawn when the campaign begins.
var wonders_drawn = true
var picking = false
func wonder_words():
 if wonders_drawn: return "Random" + ("   ·   %d chosen" % wanted.size() if wanted else "")
 return "All %d" % wanted.size() if wanted.size() == Sim.Planet.NATURALS.size() else ("None" if wanted.is_empty() else "%d of %d chosen" % [wanted.size(), Sim.Planet.NATURALS.size()])
func toggle_wonder(k):
 if k in wanted: wanted.erase(k)
 else: wanted.append(k)
 rebuild()

## How many natural wonders suit a world of the chosen size.
func usual_wonders(): return [2, 4, 7, 12, 18][map_size]

func some_wonders():
 wonders_drawn = true
 wanted = []
 rebuild()

## The wonders of the coming world: those picked by hand and, at random, others up to the usual number. The seed decides, so
## the same choices make the same world. On the real Earth it keeps to wonders that have room beside each other and the peoples.
func draw_wonders():
 var out = wanted.duplicate()
 if not wonders_drawn: return out
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([world_seed, "wonders"])
 var all = range(Sim.Planet.NATURALS.size()).filter(func(k): return k not in out)
 while all and out.size() < usual_wonders():
  var k = all.pop_at(rng.randi() % all.size())
  out.append(k)
  if map_world == 1 and Sim.Planet.Heritage.survey(cell_count(), out, seats if tsl else []).lost.has(k): out.erase(k)
 return out

func setup_wonders(d):
 var list = Sim.Planet.NATURALS
 ui.txt(d, "Natural wonders", 44, 122, 300, 34, 22, ui.GOLD, true)
 ui.txt(d, wonder_words() + "   ·   " + ("each one stands where it does on Earth" if map_world == 1 else "each one appears where its own kind of country is found"), 300, 128, 660, 28, 16, ui.MUTED)
 var lost = lost_wonders()
 var a = ui.scroll(d, 44, 162, 926, 380, ceili(list.size() / 5.0) * 50)
 for j in list.size():
  var e = list[j]
  var b = ui.btn(a, e[1], (j % 5) * 180, int(j / 5.0) * 50, 172, 43, toggle_wonder.bind(j), 3 if j in wanted else 0, "%s   ·   %s   ·   +%d food   ·   +%d industry   ·   +%d0%% influence" % [Sim.Planet.HABITAT[j], "%d tiles" % e[0] if e[0] > 1 else "1 tile", e[4], e[5], e[6]], 14)
  if j not in wanted: b.modulate.a = 0.62
  if lost.has(j):
   ui.alert(b, 162, 10)
   b.tooltip_text = lost_text(lost[j]) + "\n" + b.tooltip_text
 ui.btn(d, "All", 44, 552, 130, 44, func(): wonders_drawn = false; wanted = range(list.size()); rebuild())
 ui.btn(d, "None", 182, 552, 130, 44, func(): wonders_drawn = false; wanted = []; rebuild())
 ui.btn(d, "Random", 320, 552, 230, 44, some_wonders, 3 if wonders_drawn else 0, "%d wonders drawn when the campaign begins, the usual number for a world of this size. Those you pick are certain to be among them" % usual_wonders())
 if wonders_drawn: ui.txt(d, "Pick any to be sure of it", 560, 556, 168, 40, 13, ui.MUTED, false, 1, true)
 ui.btn(d, "Done", 734, 552, 222, 44, func(): picking = false; rebuild(), 3)

func wonder_row(d, y):
 ui.txt(d, "Natural wonders", 44, y + 8, 220, 30, 18, ui.GOLD, true)
 var b = ui.btn(d, wonder_words() + "   ›", 270, y, 336, 44, func(): picking = true; rebuild(), 0, "Choose which natural wonders this world may hold")
 var lost = lost_wonders()
 if lost.is_empty(): return
 ui.alert(b, 326, 10)
 b.tooltip_text = "\n".join(lost.keys().map(func(k): return Sim.Planet.NATURALS[k][1] + "   ·   " + lost_text(lost[k])))
 ui.txt(d, "%d left out by start locations" % lost.size(), 622, y + 11, 340, 28, 15, ui.MUTED)

func setup_map(d):
 if picking:
  setup_wonders(d)
  return
 if map_world == 2: ui.txt(d, "World size", 44, 126, 220, 30, 18, ui.GOLD, true)
 if map_world == 2: ui.txt(d, "As you drew it", 270, 126, 400, 30, 16, ui.MUTED)
 else: option_row(d, 118, "World size", SIZE_OPTS.map(func(x): return x[0]), map_size, pick_size, size_tips())
 option_row(d, 168, "World", ["Generated", "Earth"] + (["My map"] if drawn_map else []), map_world, func(j): map_world = j; rebuild(), "A new planet from plates, wind and water, the real Earth, or the map you drew")
 if map_world == 2:
  disaster_row(d, 218)
  ui.txt(d, drawn_name, 44, 286, 900, 34, 24, ui.PALE, true)
  ui.txt(d, "The land, rivers and resources are as you drew them. Each people begins in the country that suits it, and wood, stone and pasture are added beside the first camps where there are none.", 44, 326, 900, 60, 16, ui.MUTED, false, 0, true)
  return
 if map_world == 1:
  option_row(d, 218, "True starts", ["On", "Off"], 0 if tsl else 1, func(j): tsl = j == 0; rebuild(), "Each people begins in its historical homeland")
  option_row(d, 268, "True time", ["On", "Off"], 0 if true_time else 1, func(j): true_time = j == 0; rebuild(), "Peoples and city states enter the world in the year they did in ours")
  rich_row(d, 318)
  disaster_row(d, 368)
  wonder_row(d, 418)
  ui.txt(d, "Real coastlines, mountain ranges, plateaus and ocean floors. Climate, rivers and biomes come from the same models as generated worlds. With true starts, Egypt begins on the Nile, the Inca in the Andes, the Tang in the Yellow River valley and the Norse in Scandinavia.", 44, 480, 900, 80, 16, ui.MUTED, false, 0, true)
  return
 option_row(d, 218, "Land", LAND_OPTS.map(func(x): return x[0]), map_land, func(j): map_land = j; rebuild(), "Share of the surface above the sea")
 option_row(d, 268, "Climate", HEAT_OPTS.map(func(x): return x[0]), map_heat, func(j): map_heat = j; rebuild(), "Shifts temperature everywhere")
 option_row(d, 318, "Rainfall", WET_OPTS.map(func(x): return x[0]), map_wet, func(j): map_wet = j; rebuild(), "Shifts rainfall everywhere")
 option_row(d, 368, "Tectonics", PLATE_OPTS.map(func(x): return x[0]), map_plates, func(j): map_plates = j; rebuild(), "More plates raise more mountain ranges")
 option_row(d, 418, "Shape", SHAPE_OPTS.map(func(x): return x[0]), map_shape, func(j): map_shape = j; rebuild(), "Leans the coastlines toward fjords and gulfs, long island arcs, or great lakes and inland seas")
 rich_row(d, 468)
 disaster_row(d, 518)
 wonder_row(d, 568)

func disaster_row(d, y): option_row(d, y, "Disasters", ["Off", "Normal", "Frequent"], disasters, func(j): disasters = j; rebuild(), "Earthquakes on faults, eruptions at volcanoes, floods on rivers, storms and tsunamis on coasts, tornadoes, wildfires, droughts, sandstorms, locusts, blizzards, avalanches and the rare meteorite. Each does harm, and each leaves something useful behind")

func rich_row(d, y): option_row(d, y, "Resources", RICH_OPTS.map(func(x): return x[0]), riches, func(j): riches = j; rebuild(), ["Half as many deposits, herds and crops as usual", "Small clusters, spread as they are on Earth", "Half as many again"])

## How many peoples each size of world is made for. Choosing a size seats that many, and more or fewer can still be set.
const SEATS = [2, 3, 6, 12, 24]
func size_tips(): return range(5).map(func(j): return "Made for %d peoples and %d city states%s" % [SEATS[j], Sim.Clans.share(SEATS[j]), [". A duel", "", "", ". Islands and coasts in finer detail", ". Takes the longest to build, and turns take longer"][j]])
func pick_size(j):
 map_size = j
 set_count(SEATS[j])

const RICH_OPTS = [["Scarce", 0.5], ["Standard", 1.0], ["Abundant", 1.5]]
var riches = 1
var observing = false
## Whether the Economy menu shows its trade routes instead of its money.
var econ_routes = false
func setup_game(d):
 option_row(d, 118, "Difficulty", DIFFICULTY, difficulty, func(j): difficulty = j; rebuild(), sim_levels())
 # Any age can be the first one played, and any from there on the one it is won in.
 var ages = sim.AGES.map(func(k): return k + " Age")
 ui.txt(d, "Begin in", 44, 182, 220, 30, 18, ui.GOLD, true)
 ui.choose(d, 270, 174, 248, 44, ages, start_age, func(k): start_age = k; space.outset = maxi(0, k - 11); win_age = maxi(win_age, k); rebuild(), "Every people begins with what the ages before this one knew, and with the towns and troops of its time")
 ui.txt(d, "Win in", 540, 182, 100, 30, 18, ui.GOLD, true)
 ui.choose(d, 690, 174, 268, 44, ages.slice(start_age), win_age - start_age, func(k): win_age = start_age + k; rebuild(), "The age in which the paths to victory open")
 ui.txt(d, "Length", 44, 238, 220, 30, 18, ui.GOLD, true)
 var paces = Sim.LENGTHS.keys()
 for j in paces.size(): ui.btn(d, Sim.LENGTHS[paces[j]], 270 + j * 104, 230, 98, 44, func(): age_turns = paces[j]; rebuild(), 3 if paces[j] == age_turns else 0, ["For one sitting", "A war in every age", "The usual game: enough for a war or two in every age", "Long ages, and time for everything in them"][j] + "   ·   %d turns an age, %d from first to last" % [paces[j], (win_age + 1 - start_age) * paces[j]])
 ui.txt(d, "Last turn", 706, 238, 110, 30, 18, ui.GOLD, true)
 for j in 2: ui.btn(d, ["Yes", "Never"][j], 812 + j * 75, 230, 71, 44, func(): endless = j == 1; rebuild(), 3 if endless == (j == 1) else 0, ["Turn %d. Half an age after the winning one ends, the highest legacy score wins" % ceili((win_age + 1 + Sim.GRACE) * age_turns), "The campaign goes on until somebody wins"][j])
 ui.txt(d, "Every age lasts as long as the others. A longer game gives each of them more turns.", 270, 284, 690, 26, 14, ui.MUTED)
 ui.txt(d, "Victories", 44, 338, 220, 30, 18, ui.GOLD, true)
 var all = ["Domination", "Cultural", "Religious", "Economic", "Scientific", "Diplomatic"]
 for j in all.size():
  var k = all[j]
  ui.btn(d, k, 270 + (j % 3) * 228, 330 + int(j / 3.0) * 48, 220, 42, toggle_victory.bind(k), 3 if k in victories else 0, "Turn this path to victory on or off")
 var words = "With every path turned off, the campaign runs to its last turn, or as a sandbox if there is none."
 if victories: words = "Paths open when three quarters of the %s age are over. Only the last people left can win sooner.%s" % [sim.AGES[win_age], ["", " Culture, religion, economy and diplomacy also need a home on another world.", " Culture, religion, economy and diplomacy also need homes at 2 other stars.", " Culture, religion, economy and diplomacy also need a home in another galaxy."][clampi(win_age - 11, 0, 3)]]
 ui.txt(d, words, 270, 430, 690, 44, 14, ui.MUTED, false, 0, true)
 option_row(d, 494, "Observer mode", ["Off", "On"], int(observing), func(j): observing = j == 1; rebuild(), ["You lead the first people in the list", "Nobody plays. Every people is led by the computer, and you watch the whole world, turn by turn or at any speed"])
 ui.txt(d, "Seed", 44, 560, 220, 30, 18, ui.GOLD, true)
 var field = ui.put(d, LineEdit.new(), 270, 552, 240, 44, true)
 field.text = str(world_seed)
 field.add_theme_font_override("font", ui.BODY)
 field.add_theme_font_size_override("font_size", 18)
 field.text_submitted.connect(func(t):
  if t.is_valid_int(): world_seed = clampi(int(t), 1, 999999)
  rebuild())
 # Taken as it is typed. Reading it when the window closes would put an old seed back over a new one.
 field.text_changed.connect(func(t):
  if t.is_valid_int():
   world_seed = clampi(int(t), 1, 999999)
   last_seed = -1)
 ui.btn(d, "Reroll", 526, 552, 150, 44, func(): roll_seed(); rebuild(), 0, "Draw another number. The same seed and choices always make the same world")

## Everything about the world beyond the ground: where and when the peoples begin, and who else is out there.
var space = {"outset": 0, "spread": 0, "home_look": 0, "ports": 2, "corsairs": 1}
func setup_space(d):
 var row = func(y, label, key, all):
  ui.txt(d, label, 44, y + 8, 220, 30, 18, ui.GOLD, true)
  for j in all.size(): ui.btn(d, all[j][0], 270 + j * 172, y, 164, 44, func(): space[key] = j; rebuild(), 3 if space[key] == j else 0, all[j][1])
  ui.txt(d, all[space[key]][1], 270, y + 45, 690, 22, 14, ui.MUTED)
 var O = Sim.Outset
 ui.txt(d, "Begin in the", 44, 126, 220, 30, 18, ui.GOLD, true)
 ui.txt(d, "%s Age   ·   chosen under Game" % sim.AGES[start_age], 270, 126, 690, 30, 16, ui.PALE)
 if space.outset: row.call(196, "Living", "spread", O.SPREADS)
 else: ui.txt(d, "Begin in a space age to choose where among the worlds each people lives.", 270, 206, 690, 24, 15, ui.MUTED)
 row.call(274, "Home world", "home_look", O.LAND)
 option_row(d, 352, "Alien peoples", ["None", "Many"], int(aliens), func(j): aliens = j == 1; rebuild(), "Empires of other species live among the stars, each somewhere between the stone age and the galactic one, with rulers of their own")
 ui.txt(d, "Empires with rulers, fleets and treaties. Without them the stars are empty.", 270, 397, 690, 22, 14, ui.MUTED)
 if aliens:
  row.call(430, "Free ports", "ports", [["None", "No city states among the stars"], ["Few", "3 city states among the stars"], ["Some", "5 city states among the stars. They ask favors and take a suzerain, like those on the ground"], ["Many", "7 city states among the stars"]])
  row.call(508, "Corsairs", "corsairs", [["Off", "Nobody raids the lanes"], ["Normal", "3 barbarian clans raid the lanes until they are paid, befriended or their dens are broken"], ["Fierce", "6 clans, and they launch more ships"]])

func toggle_victory(k):
 if k in victories: victories.erase(k)
 else: victories.append(k)
 rebuild()

## Raising a planet takes a while. The player's own ruler receives them meanwhile, with everything
## their people are good at, and the builders pause between bites so the scene stays alive.
const Pace = preload("res://src/pace.gd")
var gate = false
var gauge
var gauge_note
## A scenario, as a story or as a sandbox. The world is built behind the ruler who will lead it.
const Tales = preload("res://src/ui/scenarios.gd")
func play_scenario(path, how, plain = false, who = ""):
 var s = Tales.whole(self, path)
 if s == null: return
 var fresh = Sim.new()
 var args = fresh.Scenario.terms(s, how, fresh, Tales.hard, who)
 sim.CIVS = fresh.RULERS.duplicate(true)
 var row = Tales.row_of(self, args[4].scenario, args[4].scenario.you)
 if args[4].scenario.has("await"): row = sim.RULERS.filter(func(r): return r[6] == args[4].scenario.await.key)[0].duplicate()
 sim.CIVS[args[1]] = row
 if not plain: loading_view(row)
 if Pace.on: await fresh.callv("setup", args)
 else: fresh.callv("setup", args)
 sim = fresh
 if sim.options.get("observe", false):
  sim.humans = 0
  sim.open_eyes()
 if Pace.on: await begin_campaign()
 else: begin_campaign()

func share_scenario(path):
 var s = Tales.whole(self, path)
 var name = path.get_file()
 if OS.has_feature("web"):
  JavaScriptBridge.download_buffer(JSON.stringify(s, " ", false).to_utf8_buffer(), name, "application/json")
  return
 DisplayServer.file_dialog_show("Save the scenario", OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS), name, false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, ["*.json;Scenario"], func(ok, files, _i):
  if not ok or files.is_empty(): return
  var f = FileAccess.open(files[0], FileAccess.WRITE)
  if f: f.store_string(JSON.stringify(s, " ", false))
  toast("Saved to " + files[0].get_file() if f else "It could not be saved there"))

func open_scenario_file():
 DisplayServer.file_dialog_show("Open a scenario", OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS), "", false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, ["*.json;Scenario"], func(ok, files, _i):
  if not ok or files.is_empty(): return
  var s = sim.Scenario.open(files[0])
  if s == null or not s.get("peoples") is Dictionary: toast("That file is not a scenario")
  else:
   Tales.picked = sim.Scenario.keep(s)
   Tales.tab = 1
   rebuild())

func embark():
 if "Online" in controllers:
  launch()
  return
 loading_view(sim.CIVS[seats[0]])
 await start_campaign()

func loading_view(row):
 modal = ""
 clear_ui()
 mode = "loading"
 gate = false
 partner = 0
 var d = ui.panel(hud, 0, 0, 1440, 810, Color.BLACK, Color(0, 0, 0, 0), 0)
 leader_sheet(d, row, 62)
 ui.block(d, 68, 762, 1304, 3, Color(1, 1, 1, 0.14))
 gauge = ui.block(d, 68, 762, 1304, 3, Color(row[7]).lightened(0.2))
 gauge.scale.x = 0.0
 gauge_note = ui.txt(d, "Shaping the world", 68, 771, 1304, 26, 16, ui.MUTED, false, 1)
 Pace.begin()

## Hold on the finished scene until the player is ready to go down.
func hold_gate():
 gauge.scale.x = 1.0
 gauge_note.text = "Press any key to begin"
 gauge_note.add_theme_color_override("font_color", ui.GOLD)
 gate = true
 while gate and is_inside_tree(): await get_tree().process_frame

func launch():
 if world_seed == last_seed: roll_seed()
 last_seed = world_seed
 if "Online" in controllers and not net.hosting:
  var msg = net.host()
  if msg:
   toast(msg)
   return
 if "Online" in controllers:
  modal = "Lobby"
  rebuild()
  return
 start_campaign()

func online_seats():
 var out = []
 for i in controllers.size():
  if controllers[i] == "Online": out.append(i)
 return out

func start_campaign():
 ui.trace.call("launch")
 var fresh = Sim.new()
 var humans = controllers.count("Human") + controllers.count("Online")
 var map = {"land": LAND_OPTS[map_land][1], "heat": HEAT_OPTS[map_heat][1], "wet": WET_OPTS[map_wet][1], "plates": PLATE_OPTS[map_plates][1]}
 map.merge(SHAPE_OPTS[map_shape][1])
 if map_world == 1: map = {"type": "terra", "tsl": tsl}
 if map_world != 2: map.merge(SIZE_OPTS[map_size][1])
 map.wonders = draw_wonders()
 map.plenty = RICH_OPTS[riches][1]
 if map_world == 2: map = Sim.Planet.Paint.settings(drawn_map)
 var args = [world_seed, seats[0], humans, pace, {"civs": seats.duplicate(), "characters": characters.duplicate(), "hues": hues.duplicate(true), "difficulty": difficulty, "turn_limit": turn_limit, "span": 15 * age_turns, "begin": start_age, "win_age": win_age, "years": 15 * age_turns, "victories": victories.duplicate(), "reveal": reveal, "map": map, "disasters": disasters, "minors": minors, "pool": pool.duplicate(), "observe": observing and not net.hosting, "true_time": true_time and map_world == 1, "aliens": aliens}.merged(space)]
 if Pace.on: await fresh.callv("setup", args)
 else: fresh.callv("setup", args)
 sim = fresh
 # Chosen colours belong to the game that has just begun, and the next one starts with everyone's own.
 hues = {}
 tinting = -1
 if sim.options.get("observe", false):
  sim.humans = 0
  sim.open_eyes()
 if Pace.on: await begin_campaign()
 else: begin_campaign()
 if net.hosting:
  net.assign(online_seats())
  net.broadcast(sim.to_bytes(), sim.active)

## The newest save of the game in hand, or of any game from the title.
func load_campaign():
 var slot = Sim.Saves.newest(sim.options.get("campaign", "") if mode == "play" else "")
 var loaded = Sim.new()
 if not slot or not loaded.load_game(slot):
  toast("Unable to read campaign")
  return
 sim = loaded
 if DisplayServer.get_name() != "headless" and mode != "play": loading_view(sim.CIVS[sim.p.civ])
 begin_campaign()

func begin_campaign():
 sim.Outset.dress(sim)
 if photo: set_photo(false)
 var waiting = mode == "loading"
 if not waiting: clear_ui()
 g.title = false
 g.shell.visible = true
 g.visible = not waiting
 starmap.visible = false
 starmap.cam.h_offset = 0.0
 g.cam.current = true
 backplate.texture = load("res://art/firmament.jpg")
 g.lens = 0
 g.set_fronts(sim.skies.packed() if weather_on else sim.skies.packed_empty())
 g.zooming = true
 g.auto_orbit = false
 g.range_now = 78
 g.distance = 4.9 * g.cell_scale()
 g.phase = 0.0
 g.season = Almanac.season(sim.turn)
 g.actors.visible = true
 g.sim = sim
 g.w = sim.world
 atlas.game = sim
 atlas.flash_until = 0
 atlas.last_lanes.clear()
 atlas.visible = false
 if waiting:
  await g.rebuild()
  Pace.done()
 else: g.rebuild()
 atlas.rebuild()
 if waiting:
  await hold_gate()
 # From the loading screen the way leads through the galaxy. A game opened from the map goes straight down.
 var voyage = waiting and not calm and DisplayServer.get_name() != "headless"
 if waiting and not voyage: clear_ui()
 g.visible = not voyage
 mode = "zoom"
 modal = ""
 clock = 0
 watch_from = sim.turn
 watch_on = true
 skipping = false
 headlines.clear()
 var at = home()
 g.focus(at, true)
 select(at, false)
 opener.depart(self, voyage)

func arrive():
 ui.trace.call("arrive")
 opener.land(self)
 mode = "play"
 clock = 0.0
 film.visible = false
 skip.visible = false
 g.range_now = g.distance
 g.lon = g.focus_lon
 g.lat = g.focus_lat
 g.zooming = false
 if sim.winner >= 0: modal = "Victory"
 elif net.active() and not net.hosting: modal = "" if net_yours else "Remote"
 elif net.hosting and net.peer_for(sim.active) >= 0: modal = "Remote"
 elif sim.humans > 1 and (sim.turn > 1 or sim.active > 0): modal = "Pass"
 rebuild()

func home():
 var towns = sim.towns(sim.active)
 if towns: return towns[0].at
 var army = sim.troops(sim.active)
 return army[0].at if army else sim.p.home

func toast(msg):
 if is_instance_valid(notice): notice.queue_free()
 var w = clamp(str(msg).length() * 9.3 + 54.0, 300.0, 790.0)
 notice = ui.panel(layer, 720 - w / 2.0, 116, w, 44, ui.INK, ui.GOLD, 3, false)
 ui.txt(notice, msg, 7, 3, w - 14, 37, 18, ui.PALE, false, 1)
 expire = 3.3

func open(name):
 ui.trace.call(name)
 # A notice from before would lie over the words of the new window.
 if is_instance_valid(notice) and expire < 3.0: notice.queue_free()
 if watching() and name not in ["Menu", "Settings", "Visuals", "Controls", "Report", "Saves", "Field Guide", "Map"]: return
 if name == "Setup":
  roll_seed()
  if unpicked and 0 < seats.size(): draw_seat(0, true)
  # So are all the others, but for those someone chose by name.
  for i in range(1, seats.size()): if hidden(i) or unpicked and seats[i] not in named: draw_seat(i, true)
  editing_seat = 0
  setup_tab = 0
 seating = null
 # The policies and the council hall always open at the top.
 if name in ["Government", "Diplomacy", "Congress"]: city_scroll = 0
 if name == "Knowledge":
  tree_map = null
  tree_sel = ""
  tree_last = ""
  tree_pan = null
  tree_query = ""
 if photo: set_photo(false)
 modal = name
 expire=minf(expire,.5)
 page = sim.p.age if name in ["Knowledge", "Culture"] else 0
 if name == "Culture":
  for age in sim.p.age + 1:
   if not sim.p.trad.has(age):
    page = age
    break
 list_offset = 0
 rebuild()

func close():
 if modal == "Audience" and bargaining:
  bargaining = false
  table = null
  rebuild()
  return
 if modal == "Victory": show_title(); return
 if modal == "Proposal": respond(false); return
 modal = ""
 rebuild()

func frame(caption, w = 860, h = 614):
 var shade = ui.put(hud, Control.new(), 0, 0, 1440, 810, true)
 var d = ui.panel(shade, (1440 - w) / 2.0, (810 - h) / 2.0, w, h, ui.INK, ui.GOLD, 5)
 ui.block(d, 2, 2, w - 4, 68, Color("2f9a955c"))
 ui.txt(d, caption, 70, 11, w - 140, 46, 30, ui.PALE, true, 1)
 ui.rule(d, 1, 70, w - 2, ui.GOLD)
 if caption not in ["Victory", "Defeat"]: ui.glyph(d, "Close", w - 58, 13, 43, 42, close, "Close  ·  Esc", 2)
 return d

func rebuild():
 # Wherever the way leads, the ground of another world is left behind.
 if mode != "surface" and surface and surface.visible: lift_off()
 clear_ui()
 ui.wear("Defeat" if modal == "Victory" and not (sim.winner >= 0 and sim.winner < sim.humans) else modal if modal else ("Space" if mode in ["solar", "galaxy", "cosmos", "surface"] else ""))
 atlas.books.clear()
 atlas.visible = mode == "play" and modal == "" and not cine
 if mode != "title" and sim and not cine and sim.sparked and not watching(): tell_sparks.call_deferred()
 if mode == "play" and modal == "" and not cine and sim.Scenario.on(sim) and sim.options.scenario.get("mail", []): (func(): if modal == "" and not cine and mode == "play": open("Dispatch")).call_deferred()
 if mode == "title": show_title_back()
 elif mode == "maker": MakerUI.show(self)
 elif mode == "solar": solar_panel()
 elif mode == "galaxy": galaxy_panel()
 elif mode == "cosmos": cosmos_panel()
 elif mode == "surface": surface_panel()
 elif watching(): Watch.show(self)
 else: heads_up()
 # An open menu stands alone: nothing of the map's own panels shows through or around it.
 if modal and mode not in ["title", "maker"]: for part in hud.get_children(): if part is CanvasItem: part.visible = false
 match modal:
  "": pass
  "Setup": setup_panel()
  "New map": MakerUI.start(self)
  "Maps": MakerUI.files(self)
  "Tales": MakerUI.tales(self)
  "New scenario": new_tale()
  "Knowledge": knowledge()
  "Culture": culture()
  "Religion": religion()
  "Government": government()
  "Diplomacy": diplomacy()
  "Audience": audience()
  "Warlord": preload("res://src/ui/warlord.gd").draw(self)
  "Self": self_view()
  "Production": production()
  "Field Guide": guide()
  "Settings", "Menu": Menu.settings(self)
  "Visuals": Menu.visuals(self)
  "Controls": Menu.controls(self)
  "Report": Menu.report(self)
  "Chronicle": chronicle()
  "Map": big_map()
  "Intelligence": intelligence()
  "Congress": Realm.council(self)
  "Verdict": Realm.verdict(self)
  "War": Realm.war_prompt(self)
  "Reshape": preload("res://src/ui/reshape.gd").show(self)
  "Companies": companies()
  "Taxes": preload("res://src/ui/economy.gd").show(self)
  "Saves": saves_view()
  "Scenarios": Tales.show(self)
  "Dispatch": Tales.dispatch(self)
  "Lobby": lobby()
  "Join": join_view()
  "Remote": remote_wait()
  "Legends": legends()
  "Person": preload("res://src/ui/legends.gd").arrive(self)
  "Museum": preload("res://src/ui/museum.gd").visit(self)
  "Environment": preload("res://src/ui/environment.gd").show(self)
  "World coin": preload("res://src/ui/crypto.gd").show(self)
  "Stock market": preload("res://src/ui/stocks.gd").show(self)
  "Economy": preload("res://src/ui/economy.gd").show(self)
  "Currency": preload("res://src/ui/mint.gd").show(self)
  "Pass": handoff()
  "Proposal": proposal()
  "Victory": victory()
 if mode in ["solar", "galaxy", "cosmos", "surface"] and debug_on and modal == "": SpaceDebug.show(self)
 plot_space()

func show_title_back():
 var last = modal
 show_title(last != "")
 modal = last
 ui.wear(last)

func select(i, refresh = true):
 ui.trace.call("select " + str(i))
 chosen = i
 seating = null
 renaming=-1
 confirming=-1
 actor = null
 settle = null
 placing = ""
 if mode == "play": shaping = []
 aiming = ""
 if i >= 0 and i in sim.p.seen:
  actor = sim.unit_at(i, sim.active)
  var city = sim.city_at(i)
  var post = sim.post_at(i)
  if watching():
   g.mark(i)
   return
  if refresh and not actor and post:
   audience_for(post.id)
   return
  var den = sim.beast_at(i) if i in sim.p.vision else null
  if refresh and not actor and den and den.kind == sim.Hordes.CAMP:
   meet_warlord(den)
   return
  if city and city.owner == sim.active:
   settle = city
   actor = null
  elif refresh and city and city.owner != sim.active and city.owner < sim.players.size():
   audience_for(city.owner)
   return
 g.mark(i)
 if refresh:
  sfx("select")
  rebuild()

## A click on the tile that is already selected brings up whatever else of yours is there, one after another: the
## settlement, then each unit. When all have had their turn, or there is nothing, the tile is let go.
var rounds = [-1, []]
func pick_again(i):
 if i != chosen or i < 0:
  rounds = [i, []]
  return select(i)
 var city = sim.city_at(i)
 var post = sim.post_at(i)
 var den = sim.beast_at(i) if i in sim.p.vision else null
 # What stands here belongs to others and answers when it is spoken to.
 if city and city.owner != sim.active or post or den and den.kind == sim.Hordes.CAMP: return select(i)
 if rounds[0] != i: rounds = [i, []]
 var all = ([city] if city else []) + sim.troops(sim.active).filter(func(u): return u.at == i and u.get("aboard", -1) < 0)
 var now = actor if actor else settle
 if now and now not in rounds[1]: rounds[1].append(now)
 for x in all:
  if x in rounds[1]: continue
  if x.has("pop"): focus_city(x)
  else: focus_unit(x)
  return
 rounds = [-1, []]
 select(-1)

func point_at(i):
 g.focus(i)
 modal = ""
 select(i)

## A short cinematic: letterbox, a slow sweep around the planet and a title card.
## The work itself, framed in the middle of the screen. Music plays its opening while it is shown.
var song
const Pedestal = preload("res://src/pedestal.gd")
var stand = null
var grip = false
var gripped = 0.0
var grip_hold = 0.0
func gallery(w):
 var T = sim.Treasures
 var hall = Control.new()
 hall.name = "Gallery"
 hall.modulate.a = 0.0
 hall.mouse_filter = Control.MOUSE_FILTER_IGNORE
 cine.add_child(hall)
 cine.move_child(hall, 0)
 var words = T.words(w)
 var vp = SubViewport.new()
 vp.size = Vector2i(Vector2(1440, 810) * clampf(get_viewport().get_screen_transform().get_scale().x, 0.6, 1.5))
 vp.own_world_3d = true
 vp.msaa_3d = Viewport.MSAA_2X if OS.has_feature("web") else Viewport.MSAA_4X
 vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 hall.add_child(vp)
 stand = Pedestal.new(T.slug(w), T.kind(w), load(T.shown(w)))
 vp.add_child(stand)
 stand.compose(words != "")
 grip = false
 grip_hold = 0.0
 var pic = ui.put(hall, TextureRect.new(), 0, 0, 1440, 810)
 pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 pic.texture = vp.get_texture()
 var low = GradientTexture2D.new()
 low.fill_to = Vector2(0, 1)
 low.gradient = Gradient.new()
 low.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.01, 0.01, 0.02, 0.93)])
 low.gradient.offsets = PackedFloat32Array([0.0, 0.5])
 ui.put(hall, TextureRect.new(), 0, 470, 1440, 340).texture = low
 if words: ui.txt(hall, "“" + words + "”", 780, 120, 540, 380, 30 if words.length() < 130 else 23, ui.PALE, true, 1, true)
 cine.get_node("Hint").text = "Drag to turn it   ·   Click to skip"
 var about = "   ·   ".join([T.dated(w), T.size(w)].filter(func(x): return x != ""))
 ui.txt(cine.get_node("Words"), about, 120, 682, 1200, 44, 16, ui.TEXT, false, 1, true)
 if not sim.Treasures.SONGS.has(w): return
 music.stream_paused = true
 song = AudioStreamPlayer.new()
 add_child(song)
 song.stream = load("res://audio/%s.ogg" % sim.Treasures.SONGS[w])
 song.stream.loop = false
 song.volume_db = -3.0 + linear_to_db(maxf(vol_music, 0.001))
 song.play()
 cine_len = song.stream.get_length() + 1.0

func cinematic(title, line, sound = "sting", force = false):
 if calm and not force:
  toast(title + "   ·   " + line)
  sfx(sound)
  return
 if cine: end_cinematic()
 cine = Control.new()
 g.lines_off(true)
 cine.mouse_filter = Control.MOUSE_FILTER_STOP
 cine.size = Vector2(1440, 810)
 layer.add_child(cine)
 for top in [true, false]:
  var bar = ColorRect.new()
  bar.color = Color.BLACK
  bar.size = Vector2(1440, 0)
  bar.position = Vector2(0, 0 if top else 810)
  bar.set_meta("bar_bottom" if not top else "bar", true)
  if not top: bar.set_meta("bar", true)
  cine.add_child(bar)
 var words = Control.new()
 words.name = "Words"
 words.modulate.a = 0.0
 cine.add_child(words)
 ui.txt(cine, "Click or press any button to skip", 980, 756, 408, 28, 15, ui.MUTED, false, 2).name = "Hint"
 ui.txt(words, title.to_upper(), 0, 560, 1440, 80, 56 if title.length() < 32 else 40, ui.PALE, true, 1)
 ui.txt(words, line, 0, 640, 1440, 40, 22 if line.length() < 90 else 17, ui.GOLD, false, 1)
 cine_t = 0.0
 sweep_run = []
 cine_keep = g.distance
 hud.visible = false
 atlas.visible = false
 sfx(sound)
 sfx("whoosh")

## The general scene looks over the world while it turns, but only over country its people have seen: it swings between the ends of
## the known land at this latitude, and where there is too little of it the view turns on the spot instead.
var sweep_run = []
func sweep(delta):
 if sweep_run.is_empty(): sweep_run = sweep_room()
 var room = sweep_run
 g.auto_orbit = false
 g.lat = lerpf(g.lat, room[2], minf(1.0, delta * 1.5))
 var wide = absf(room[1] - room[0])
 if wide > 0.02:
  # Slowing toward either end, so that it never stops short.
  var k = clampf(room[3] + delta * 0.18 / wide, 0.0, 1.0)
  room[3] = k
  g.lon = lerp_angle(g.lon, room[0] + (room[1] - room[0]) * (0.5 - 0.5 * cos(PI * k)), minf(1.0, delta * 3.0))
 else: g.lon = lerp_angle(g.lon, room[0], minf(1.0, delta * 1.5))
 g.heading += delta * 0.18 * clampf(1.0 - wide / 1.2, 0.0, 1.0)

## [first longitude, last longitude, latitude, how far along the sweep is]: the widest run of known land and sea round the view.
func sweep_room():
 var w = sim.world
 var seen = sim.p.seen
 var open = func(lon, lat):
  var i = w.locate(Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat)), 0)
  return seen.has(i) and w.patch(i, 2).all(func(j): return seen.has(j))
 var lat = g.lat
 var lon = g.lon
 if not open.call(lon, lat):
  # The view stands over the unknown, so it goes to the known tile with the most known country around it.
  var best = -1
  var top = -1
  var known = seen.keys()
  for n in range(0, known.size(), maxi(1, int(known.size() / 60.0))):
   var i = known[n]
   var count = w.patch(i, 3).filter(func(j): return seen.has(j)).size()
   if count > top:
    top = count
    best = i
  if best < 0: return [lon, lon, lat, 0.0]
  lat = asin(clampf(w.tiles[best].p.y, -1.0, 1.0))
  lon = atan2(w.tiles[best].p.x, w.tiles[best].p.z)
 var ends = [lon, lon]
 for side in 2:
  while absf(ends[side] - lon) < 1.44 and open.call(ends[side] + (0.03 if side else -0.03), lat): ends[side] += 0.03 if side else -0.03
 # Up to as far as it always went, onward from where it stands, and backward only where there is no more ahead.
 var last = minf(ends[1], lon + 1.44)
 return [lon, last, lat, 0.0] if last - lon >= lon - ends[0] or last - lon > 0.7 else [lon, ends[0], lat, 0.0]

func end_cinematic():
 # A disaster that is skipped stops there, rather than playing on over the next scene.
 if cine and cine_mode == "disaster" and cine_t < cine_len: g.calamity.clear()
 if cine and cine_mode == "war": leave_war()
 var was_megawork = cine_mode == "megawork"
 if is_instance_valid(doomsday):
  doomsday.finish()
  doomsday = null
  # After it the player stands where they stood before, unless they were on this map already.
  if megawork_from and megawork_from[0] != mode: was_megawork = true
  else:
   megawork_from = []
   refresh_space.call_deferred()
 if is_instance_valid(megawork): megawork.finish()
 megawork = null
 if is_instance_valid(site_works): site_works.finish()
 site_works = null
 if cine_mode in ["wonder", "eclipse"]: g.fixed_hour = -1.0
 g.omen_show = ""
 g.omen_slide = 0.0
 g.gaze = 0.0
 g.fixed_year = -99.0
 if cine: cine.queue_free()
 g.lines_off(false)
 if is_instance_valid(song): song.queue_free()
 music.stream_paused = false
 cine = null
 stand = null
 get_viewport().disable_3d = false
 g.distance = cine_keep
 hud.visible = true
 atlas.visible = mode == "play" and modal == ""
 cine_len = 5.8
 cine_dist = 1.9
 cine_mode = ""
 g.heading = 0.0
 g.shake = 0.0
 g.night_override = -1.0
 g.tilt_override = -1.0
 g.range_now = g.distance
 g.world_env.environment.adjustment_saturation = 1.02
 if was_megawork: megawork_back()
 if cine_then.is_valid():
  var after = cine_then
  cine_then = Callable()
  after.call()

## A scene made for its subject: wonders orbit through a day and night; natural wonders get a slow
## reveal; disasters shake or darken; a great person gets a close, warm shot. Any key or click skips.
## Seconds of building at the start of a wonder's scene.
const RAISE = 5.6
var site_works = null
var presence = null
var hammer = 0.0
var cine_grade = 1
var cine_from = 0.0
const SCENE_LEN = {"wonder": 17.0, "natural": 7.0, "disaster": 4.5, "person": 5.0, "work": 8.0, "nuke": 9.0, "eclipse": 13.0}
func scene(kind, at, title, line, sound = "sting", sub = ""):
 # A find is unveiled the same way whichever world it came from.
 if (calm and kind != "work") or sim.humans != 1 or mode != "play" and not (kind == "work" and mode in ["solar", "galaxy", "cosmos"]):
  if kind == "disaster" and staged:
   disaster_fx(staged)
   staged = null
  toast(title + "   ·   " + (sim.Treasures.kind(title) if kind == "work" else line))
  sfx(sound)
  return
 cinematic(title, line, sound, kind == "work")
 cine_mode = kind
 cine_kind = sub
 cine_len = SCENE_LEN[kind]
 cine_grade = clampi(staged.get("grade", 1), 0, 2) if kind == "disaster" and staged else 1
 cine_from = g.calamity.vantage(sub, at, cine_grade, staged.path if staged else []) if kind == "disaster" and at >= 0 else 0.0
 if kind == "disaster" and staged and sim.hazards.GRADES.has(sub):
  # Where it stands on its own scale, from the least to the worst.
  var words = cine.get_node("Words")
  var grade = staged.get("grade", 0)
  for j in 3: ui.block(words, 600 + j * 82, 548, 76, 9, Color(sim.hazards.SHADES[j], 1.0 if j <= grade else 0.2))
  ui.txt(words, sim.hazards.grade_name(sub, grade), 420, 510, 600, 34, 24, Color(sim.hazards.SHADES[grade]), true, 1)
 if kind == "disaster":
  var low = GradientTexture2D.new()
  low.fill_to = Vector2(0, 1)
  low.gradient = Gradient.new()
  low.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.01, 0.02, 0.02, 0.86)])
  var ground = ui.put(cine.get_node("Words"), TextureRect.new(), 0, 430, 1440, 380)
  ground.texture = low
  ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
  cine.get_node("Words").move_child(ground, 0)
  cine_len = g.calamity.length(sub) - 0.6
  # The camera needs a moment to arrive before the show begins.
  if staged:
   var ev = staged
   staged = null
   var here = cine
   get_tree().create_timer(0.7).timeout.connect(func(): if is_instance_valid(here) and here == cine: disaster_fx(ev))
 if kind == "disaster":
  var row = sim.hazards.KINDS.get(sub, {})
  if row:
   # The longer ones run to a second line instead of off both sides.
   var fine_print = ui.txt(cine.get_node("Words"), "%s   ·   %s" % [row.harm.capitalize() if row.harm.length() < 20 else row.harm[0].to_upper() + row.harm.substr(1), "Your people know how to soften the blow" if sim.has(row.guard) else row.guard + " would soften the blow"], 120, 682, 1200, 70, 16, ui.TEXT, false, 1)
   fine_print.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
   fine_print.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 if kind == "work": gallery(sub)
 if kind == "eclipse":
  var sky = ui.put(cine, ColorRect.new(), 0, 0, 1440, 810)
  sky.name = "Omen"
  sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
  sky.modulate.a = 0.0
  sky.material = ShaderMaterial.new()
  sky.material.shader = preload("res://art/eclipse.gdshader")
  sky.material.set_shader_parameter("lunar", 1.0 if sub == "Lunar eclipse" else 0.0)
  sky.material.set_shader_parameter("aspect", 1440.0 / 810.0)
  sky.material.set_shader_parameter("vapour", g.sky_mat.get_shader_parameter("vapour"))
  cine.move_child(sky, 0)
 if kind == "wonder":
  site_works = preload("res://src/raising.gd").new()
  g.land.add_child(site_works)
  site_works.setup(g, at, title)
  hammer = 0.8
 g.focus(at)
 g.glide = 4.0
 var tint = {"disaster": {"Eruption": Color(0.6, 0.15, 0.02, 0.22), "Wildfire": Color(0.6, 0.2, 0.02, 0.2), "Flood": Color(0.05, 0.2, 0.4, 0.22), "Tsunami": Color(0.05, 0.25, 0.45, 0.22), "Hurricane": Color(0.1, 0.12, 0.18, 0.3), "Blizzard": Color(0.8, 0.85, 0.95, 0.25), "Drought": Color(0.55, 0.4, 0.1, 0.2), "Earthquake": Color(0.3, 0.22, 0.12, 0.12), "Tornado": Color(0.12, 0.14, 0.16, 0.22), "Meteorite": Color(0.35, 0.15, 0.03, 0.12), "Sandstorm": Color(0.5, 0.33, 0.12, 0.2), "Locusts": Color(0.24, 0.19, 0.1, 0.12), "Avalanche": Color(0.6, 0.68, 0.78, 0.12), "Plague": Color(0.16, 0.13, 0.12, 0.26)}.get(sub, Color(0, 0, 0, 0.2)),
  "person": Color(0.95, 0.75, 0.35, 0.12), "wonder": Color(1, 0.85, 0.55, 0.06), "natural": Color(0.4, 0.7, 0.9, 0.06), "work": Color(0.02, 0.03, 0.06, 0.62), "nuke": Color(0.5, 0.18, 0.04, 0.14), "eclipse": Color(0, 0, 0, 0)}
 var c = tint[kind]
 var rect = ColorRect.new()
 rect.name = "Tint"
 rect.color = c
 rect.size = Vector2(1440, 810)
 rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
 cine.add_child(rect)
 cine.move_child(rect, 0)

## Wars declared on this player since they last looked, ready to be shown.
func war_news():
 var news = sim.p.get("war_news", []).filter(func(id): return id in sim.p.war)
 sim.p.erase("war_news")
 return news.map(func(id): return ["war", id, "", "", "", ""])

## Peace is sworn in person too.
func peace_news():
 var news = sim.p.get("peace_news", []).filter(func(id): return id not in sim.p.war)
 sim.p.erase("peace_news")
 return news.map(func(id): return ["peace", id, "", "", "", ""])

const WAR_LINES = ["Words have failed us. Let iron speak.", "Your borders end where my army begins.", "Bar your gates. We are already marching.", "I came to talk once. I will not come to talk again."]
var war_hold = 0.0
var meet_due = 0.0
var court_wish = "Angry"
const MEET_LINES = ["We saw your smoke from the hills. Sit, and tell me who you are.", "Strangers at my border, and no spears in their hands. A good beginning.", "Every road ends at someone's door. Today it ended at mine.", "My people say you count the same stars. Then we have something to talk about."]

## Peoples this player has met since they were last introduced. Whoever was known before introductions were kept needs none.
func meet_news():
 if sim == null or not sim.p or sim.p.get("space_only", false) or watching(): return []
 var known = sim.players.filter(func(f): return f.id != sim.p.id and not f.has("dormant") and sim.towns(f.id) and sim.met(sim.p, f)).map(func(f): return f.id)
 if not sim.p.has("hailed"):
  sim.p.hailed = known
  return []
 var fresh = known.filter(func(id): return id not in sim.p.hailed)
 sim.p.hailed.append_array(fresh)
 # On a map that hides nothing everyone is met at once, and two introductions are enough.
 if fresh.size() > 2: toast("You also know of " + ", ".join(fresh.slice(2).map(func(id): return sim.label(id))))
 return fresh.slice(0, 2).map(func(id): return ["meet", id, "", "", "", ""])

## The ruler who has declared war, sworn peace or been met for the first time appears in their own court to say so.
## After a first meeting the game goes on: whoever wants to talk opens the leader screen.
func war_scene(id, what = "war"):
 var peace = what == "peace"
 var meet = what == "meet"
 var yours = what == "attack"
 var row = sim.CIVS[sim.players[id].civ]
 var line = {"peace": "%s makes peace with you", "meet": "You have met the people of %s", "attack": "You are at war with %s"}.get(what, "%s declares war on you") % row[0]
 if calm:
  toast(row[1] + "   ·   " + line)
  sfx("trade" if peace or meet else "battle")
  return
 partner = id
 cinematic(row[1], line, "trade" if peace else ("discover" if meet else "battle"))
 cine_mode = "war"
 court_wish = "Pleased" if peace or meet else "Angry"
 cine_len = 9.0
 war_hold = 0.0
 court = null
 var words = cine.get_node("Words")
 var said = Stages.line(row[6], "greet" if meet else court_wish) if Stages.has(row[6]) else (MEET_LINES[id % MEET_LINES.size()] if meet else "Let the fields grow over it." if peace else WAR_LINES[id % WAR_LINES.size()])
 ui.txt(words, "“" + said + "”", 120, 684, 1200, 40, 21, ui.TEXT, false, 1)
 stage_view(cine, 1440, 810, row[6], Color(row[7]))
 cine.move_child(stage_host, 0)
 var low = GradientTexture2D.new()
 low.fill_to = Vector2(0, 1)
 low.gradient = Gradient.new()
 low.gradient.colors = PackedColorArray([Color(0.1, 0.08, 0.02, 0.05), Color(0.02, 0.05, 0.05, 0.94)] if peace or meet else [Color(0.25, 0.02, 0.01, 0.12), Color(0.06, 0.01, 0.01, 0.94)])
 var shade = ui.put(cine, TextureRect.new(), 0, 430, 1440, 380)
 shade.texture = low
 cine.move_child(shade, 1)

## Put the ruler's court away before the scene that borrowed it is freed.
func leave_war():
 rest_stages()
 court = null
 director = null
 court_anim = null
 stage_want = ""

func scene_step():
 var f = clamp(cine_t / cine_len, 0.0, 1.0)
 match cine_mode:
  "war":
   # A court that is still loading holds the scene until its ruler has arrived.
   if not is_instance_valid(court) and war_hold < 25.0:
    war_hold += get_process_delta_time()
    cine_t = minf(cine_t, 1.8)
   elif is_instance_valid(court) and court_mood == "": court_mood = court_wish
  "wonder":
   if is_instance_valid(site_works) and not site_works.ready(get_process_delta_time()): cine_t = minf(cine_t, 0.5)
   # Days rush past while it goes up, then the camera circles the finished work from dawn, through noon and dusk, to dawn.
   var done = clampf(cine_t / RAISE, 0.0, 1.0)
   var orbit = clampf((cine_t - RAISE) / (cine_len - RAISE), 0.0, 1.0)
   g.distance = lerpf(lerpf(cine_keep, 1.3, smoothstep(0.0, 0.16, f)), 1.85, smoothstep(0.32, 0.75, f))
   g.tilt_override = lerpf(0.6, 1.0, smoothstep(0.0, 0.2, f)) - 0.1 * sin(orbit * PI)
   g.heading = 0.05 * cine_t + TAU * smoothstep(0.0, 1.0, orbit) - 0.5
   g.fixed_hour = -1.3 + (TAU * 2.0 * done if done < 1.0 else (TAU + 0.9) * smoothstep(0.0, 1.0, orbit))
   # A year of building, then a year around the finished work, ending in today's season.
   g.fixed_year = Almanac.angle(sim.turn) + TAU * (done if done < 1.0 else smoothstep(0.0, 0.96, orbit))
   if is_instance_valid(site_works): site_works.progress(done)
   if done < 0.9 and cine_t > hammer:
    hammer = cine_t + randf_range(0.45, 0.9)
    sfx("tentpeg")
  "natural":
   var far = 1.5 if cine_kind == "0" else 1.0
   g.distance = lerp(5.5, 3.6, smoothstep(0.0, 1.0, f)) * far
   g.tilt_override = 0.95 if cine_kind != "0" else 0.78
   g.heading = lerp(-0.5, 0.5, smoothstep(0.0, 1.0, f))
   if cine_kind == "0": g.night_override = smoothstep(0.0, 0.3, f) * 0.95
  "eclipse":
   # One disc slides over the other, holds, and lets the light go again.
   g.omen_show = cine_kind
   # The camera tips up from the land until the sky fills the frame, and comes back down as the light returns.
   var look = smoothstep(0.04, 0.26, f) * (1.0 - smoothstep(0.86, 1.0, f))
   g.gaze = 0.95 * look
   var sky = cine.get_node_or_null("Omen")
   if sky:
    sky.material.set_shader_parameter("slide", g.omen_slide)
    sky.material.set_shader_parameter("look", look)
    sky.modulate.a = smoothstep(0.0, 0.1, f) * (1.0 - smoothstep(0.94, 1.0, f))
   g.omen_slide = -1.15 * (1.0 - smoothstep(0.1, 0.5, f)) + 1.15 * smoothstep(0.7, 1.0, f)
   g.fixed_hour = 0.35 if cine_kind == "Solar eclipse" else PI
   g.distance = lerp(2.3, 1.9, smoothstep(0.0, 1.0, f)) * g.cell_scale()
   g.tilt_override = lerp(1.0, 1.24, smoothstep(0.0, 0.2, f))
   g.heading = lerp(-0.12, 0.12, f)
  "disaster":
   # Wide enough to see it come, then in close.
   g.distance = lerp(cine_keep, g.calamity.stand_off(cine_kind, cine_grade), smoothstep(0.0, 0.18, f)) - 0.35 * f
   g.tilt_override = g.calamity.lean(cine_kind)
   g.heading = cine_from * smoothstep(0.0, 0.16, f) + lerp(-0.18, 0.18, f)
   if cine_kind in ["Hurricane", "Blizzard", "Flood", "Tornado", "Plague"]: g.night_override = 0.25 * smoothstep(0.0, 0.15, f)
  "nuke":
   g.distance = lerp(4.6, 6.4, smoothstep(0.0, 1.0, f))
   g.tilt_override = 1.05
   g.heading = lerp(-0.25, 0.3, f)
   g.shake = maxf(0.0, 1.0 - cine_t / 3.5) * 1.6
   g.world_env.environment.adjustment_brightness = 1.0 + 1.6 * exp(-cine_t * 2.4)
  "person":
   g.distance = lerp(3.0, 2.2, smoothstep(0.0, 1.0, f))
   g.tilt_override = 1.06
   g.heading = lerp(0.25, 0.05, f)

const ENDINGS = {"Domination": ["Dominion", "Every rival capital now answers to %s", "battle", Color(0.55, 0.08, 0.05, 0.16), 2.4],
 "Cultural": ["A golden age", "The whole world tells the stories of %s", "dawn", Color(0.5, 0.25, 0.65, 0.15), 2.2],
 "Religious": ["One faith", "The faith of %s is kept in every land", "signal", Color(0.85, 0.65, 0.2, 0.14), 2.2],
 "Economic": ["Masters of trade", "The wealth of the world flows through %s", "trade", Color(0.8, 0.55, 0.15, 0.14), 2.2],
 "Scientific": ["The exodus", "The people of %s set out for the stars", "age_space", Color(0.2, 0.35, 0.8, 0.15), 3.4],
 "Diplomatic": ["A world united", "The nations gather under the banner of %s", "gavel", Color(0.15, 0.6, 0.6, 0.14), 2.2],
 "Story": ["The story is told", "%s has met every goal", "dawn", Color(0.85, 0.65, 0.2, 0.14), 2.2],
 "Legacy": ["A legacy for the ages", "History remembers %s above all others", "sting", Color(0.9, 0.85, 0.7, 0.12), 2.2]}

## The end of the campaign: a cinematic for the winning path or for defeat, then the end menu.
func end_game():
 var won = sim.winner >= 0 and sim.winner < sim.humans and sim.humans == 1 or (sim.humans > 1 and sim.winner >= 0 and sim.winner < sim.humans)
 var lost_out = sim.humans == 1 and sim.eliminated(sim.players[0])
 var path = sim.win_path if sim.win_path else "Legacy"
 if won:
  var e = ENDINGS.get(path, ENDINGS.Legacy)
  cinematic(e[0], e[1] % sim.label(sim.winner), e[2], true)
  cine_len = 8.0
  cine_dist = e[4]
  var tint = ColorRect.new()
  tint.name = "Tint"
  tint.color = e[3]
  tint.size = Vector2(1440, 810)
  tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
  cine.add_child(tint)
  cine.move_child(tint, 0)
 else:
  var why = sim.ending if path == "Story" else (sim.label(sim.players[0].id) + " has passed into history") if lost_out else ("%s won by %s" % [sim.label(sim.winner), path.to_lower()])
  cinematic("Defeat", why, "quake", true)
  cine_len = 8.0
  cine_dist = 1.25
  g.world_env.environment.adjustment_saturation = 0.12
  var tint = ColorRect.new()
  tint.name = "Tint"
  tint.color = Color(0.12, 0.02, 0.02, 0.3)
  tint.size = Vector2(1440, 810)
  tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
  cine.add_child(tint)
  cine.move_child(tint, 0)
 cine_then = func(): open("Victory")

func set_photo(enabled):
 photo = enabled
 dragging = false
 if enabled: previous_grid = g.grid
 else:
  g.grid = previous_grid
  g.fixed_hour = -1.0
  g.heading = 0.0
  g.distance = maxf(g.distance, 1.75 * g.cell_scale())
  g.tilt_override = -1.0
  photo_hour = 0
  g.terrain_mat.set_shader_parameter("grid", g.grid)
 hud.visible = not photo
 atlas.visible = not photo

func inspect_world(e):
 if e is InputEventKey and e.pressed:
  match e.keycode:
   KEY_P, KEY_ESCAPE: set_photo(false)
   KEY_Q: g.heading -= 0.095
   KEY_E: g.heading += 0.095
   KEY_R: g.tilt_override = clampf((g.STEEPEST if g.tilt_override < 0.0 else g.tilt_override) + 0.045, 0.0, 1.26)
   KEY_F: g.tilt_override = clampf((g.STEEPEST if g.tilt_override < 0.0 else g.tilt_override) - 0.045, 0.0, 1.26)
   KEY_G:
    g.grid = 0.0 if g.grid > 0.0 else 0.28
    g.terrain_mat.set_shader_parameter("grid", g.grid)
   KEY_T:
    photo_hour = (photo_hour + 1) % HOURS.size()
    g.fixed_hour = HOURS[photo_hour]
 if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
  g.distance = clamp(g.distance * (1.13 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0.885), 1.36 * g.cell_scale(), 34.0)
 if e is InputEventMouseMotion:
  if e.button_mask & MOUSE_BUTTON_MASK_LEFT: g.drag(e.relative)
  if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
   g.heading += e.relative.x * 0.006
   g.tilt_override = clampf((g.STEEPEST if g.tilt_override < 0.0 else g.tilt_override) + e.relative.y * 0.004, 0.0, 1.26)

## Intercept before Control nodes eat the click or activate an underlying button.
## Lists, panels and the like can be dragged as well as scrolled. A press that turns into a drag is not a click.
var pull = null
var pulling = false
var pull_from = Vector2.ZERO
func drag_lists(e):
 if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
  if e.pressed:
   pull = null
   pulling = false
   pull_from = e.position
   var over = get_viewport().gui_get_hovered_control()
   while over:
    if over is ScrollBar or over is LineEdit or over is Slider: return false
    if over is ScrollContainer:
     pull = over
     return false
    over = over.get_parent() as Control
  elif pulling:
   pulling = false
   pull = null
   # The button under the pointer hears that it was let go somewhere else.
   var away = e.duplicate()
   away.position = Vector2(-9999, -9999)
   away.global_position = away.position
   get_viewport().set_input_as_handled()
   get_viewport().push_input.call_deferred(away, true)
   return true
  else: pull = null
 elif e is InputEventMouseMotion and pull != null:
  if not is_instance_valid(pull) or not e.button_mask & MOUSE_BUTTON_MASK_LEFT:
   pull = null
   pulling = false
   return false
  if not pulling and pull_from.distance_to(e.position) > 7.0: pulling = true
  if pulling:
   pull.scroll_vertical -= int(e.relative.y)
   pull.scroll_horizontal -= int(e.relative.x)
   get_viewport().set_input_as_handled()
   return true
 return false

func _input(e):
 if catch_key(e) or off_turn: return
 if mode not in ["loading", "intro", "zoom"] and not cine and (drag_order(e) or drag_lists(e)): return
 if mode == "loading":
  if (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton or e is InputEventScreenTouch) and e.pressed:
   get_viewport().set_input_as_handled()
   gate = false
  return
 if not cine and mode not in ["intro", "zoom"]: return
 if e is InputEventKey and e.echo: return
 if cine and is_instance_valid(stand):
  # Dragging turns the piece on its stand. A click that does not move still skips.
  if e is InputEventMouseMotion:
   if grip:
    gripped += absf(e.relative.x) + absf(e.relative.y)
    if gripped > 6.0: stand.drag(e.relative.x)
   get_viewport().set_input_as_handled()
   return
  if e is InputEventScreenTouch or e is InputEventScreenDrag: return
  if e is InputEventMouseButton:
   get_viewport().set_input_as_handled()
   if e.button_index != MOUSE_BUTTON_LEFT: return
   if e.pressed:
    grip = true
    gripped = 0.0
   elif grip:
    grip = false
    stand.release()
    if gripped <= 6.0: end_cinematic()
   return
 if not (e is InputEventKey or e is InputEventJoypadButton or e is InputEventMouseButton or e is InputEventScreenTouch) or not e.pressed: return
 get_viewport().set_input_as_handled()
 dragging = false
 if cine: end_cinematic()
 elif mode == "intro": show_title()
 else: arrive()

## Whether a visible panel or button of the interface lies under this point.
func over_hud(at, n = null):
 for c in (n if n else hud).get_children():
  if not c is Control or not c.visible: continue
  var r = c.get_global_rect()
  if c.mouse_filter == Control.MOUSE_FILTER_STOP and r.has_point(at) and r.size.x < 1300: return true
  if (not c.clip_contents or r.has_point(at)) and over_hud(at, c): return true
 return false

## Whether the map itself lies under this point, and neither the bar along the top nor a panel.
func on_map(at): return at.y > 56 and not over_hud(at)

## The controls window waits for a key: the next one pressed is the answer.
func catch_key(e):
 if Controls.asking == "" or modal != "Controls" or not e is InputEventKey or not e.pressed or e.echo: return false
 get_viewport().set_input_as_handled()
 if e.keycode in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]: return true
 var code = e.keycode if e.keycode else e.physical_keycode
 if e.physical_keycode == KEY_QUOTELEFT: code = KEY_QUOTELEFT
 if code != KEY_ESCAPE:
  Controls.bind(Controls.asking, code)
  sfx("select")
  save_settings()
 Controls.asking = ""
 rebuild()
 return true

func set_control(k, v):
 # What the two buttons do always differs, so turning the camera with the button that acts is out of the question.
 if k == "order": Controls.order = v
 else: Controls.turn = v
 save_settings()
 rebuild()

## A click of the button that gives orders, with a unit in hand. It goes to the tile, unless the click is for something
## else: another unit's badge, the name of a town, or the unit's own tile, which puts it down.
func command(at, i):
 if i < 0: return true
 if i == actor.at:
  pick_again(i)
  return true
 var town = atlas.plate_at(at)
 if town >= 0 and Controls.order == "Left":
  var c = sim.city_at(town)
  var foe = c != null and c.owner in sim.p.war
  if not foe:
   select(town)
   return true
  i = town
 order(i)
 return true

## Where the other button went down, and whether it has turned the camera since.
var other_from = Vector2.ZERO
var other_moved = false
func _unhandled_input(e):
 # A button that redraws the interface is gone before its click is marked as used. The land below must not hear it.
 if mode == "play" and not photo and e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and over_hud(e.position):
  dragging = false
  return
 if photo:
  inspect_world(e)
  return
 if cine or mode in ["intro", "zoom", "loading"]: return
 if raid_box or off_turn:
  if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER]:
   if off_turn: off_turn.skip()
   else: skip_raids()
   get_viewport().set_input_as_handled()
  return
 if e is InputEventKey and e.pressed and not e.echo:
  if mode == "maker" and e.keycode == KEY_ESCAPE and modal == "": return leave_maker()
  if e.keycode == KEY_ESCAPE and dropping:
   dropping = null
   return toast("It stays in orbit")
  if e.keycode == KEY_ESCAPE and modal not in ["Pass", "Victory"]:
   if aiming:
    aiming = ""
    rebuild()
   elif seating != null: leave_seat()
   elif renaming!=-1 or lens_open:
    renaming=-1
    lens_open=false
    rebuild()
   elif modal in ["Controls", "Visuals"]: open("Menu" if mode == "play" else "Settings")
   elif modal:close()
   elif views_open: toggle_views()
   elif mode == "surface" and shaping: shaping = []; rebuild()
   elif mode == "surface" and town_sel >= 0: pick_town(-1)
   elif mode in ["solar", "galaxy", "cosmos"] and (fleet_aim or doom_aim): fleet_aim = false; doom_aim = false; rebuild()
   elif mode in ["solar", "galaxy", "cosmos", "surface"] and fleet_here(): pick_fleet(-1)
   elif mode == "solar" and system_in: open_galaxy()
   elif mode == "solar": leave_solar()
   elif mode == "galaxy" and starmap.gal != "Home galaxy": open_cosmos()
   elif mode == "galaxy": open_solar()
   elif mode == "cosmos": open_galaxy()
   elif mode == "surface": close_surface()
   elif mode == "play": open("Menu")
  var asked = Controls.action(e)
  # The debug panel opens on every map, the space maps too.
  if mode in ["solar", "galaxy", "cosmos"] and asked == "debug" and modal == "":
   debug_on = not debug_on
   rebuild()
   get_viewport().set_input_as_handled()
   return
  if not modal and mode in ["solar", "galaxy", "cosmos"] and asked == "next":
   if e.shift_pressed: space_turn()
   else: space_next()
   get_viewport().set_input_as_handled()
   return
  if not modal and mode in ["solar", "galaxy", "cosmos"] and asked == "cycle":
   next_fleet()
   get_viewport().set_input_as_handled()
   return
  if not modal and mode == "surface":
   match asked:
    "next":
     if e.shift_pressed: space_turn()
     else: ground_next()
    "cycle": next_settler()
    "home": space_home()
    "knowledge": open("Knowledge")
    "debug":
     debug_on = not debug_on
     rebuild()
   get_viewport().set_input_as_handled()
   return
  if modal or mode != "play": return
  if seating != null and asked in ["next", "cycle"]: return
  match asked:
   "next":
    if e.shift_pressed: next_turn()
    else: act_next()
   "photo": set_photo(true)
   "knowledge": open("Knowledge")
   "home": point_at(home())
   "cycle": cycle_unit()
   "save": save()
   "load": load_campaign()
   "lens": change_lens()
   "map": open("Map")
   "debug":
    debug_on = not debug_on
    rebuild()
 if mode in ["solar", "galaxy", "cosmos"] and not modal:
  solar_input(e)
  return
 if mode == "surface" and not modal: ground_input(e); return
 if mode != "play" or modal: return

 if e is InputEventMouseButton and e.button_index == Controls.BUTTONS[Controls.turn]:
  g.orbit_return = not e.pressed
  if Controls.turn == "Middle": return
 if e is InputEventMouseMotion and Controls.turning(e):
  if other_from.distance_to(e.position) > 5: other_moved = true
  g.orbit_return = false
  g.heading += e.relative.x * 0.006
  g.tilt_override = clampf((g.STEEPEST if g.tilt_override < 0.0 else g.tilt_override) + e.relative.y * 0.004, 0.0, 1.26)
  return
 if e is InputEventMouseButton:
  if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and e.pressed:
   var was_ = g.distance
   g.distance = clamp(g.distance * (1.16 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0.86), 1.75 * g.cell_scale(), farthest())
   scale_wheel(e.button_index == MOUSE_BUTTON_WHEEL_DOWN, was_ == g.distance)
  if e.button_index == MOUSE_BUTTON_LEFT:
   if e.pressed:
    drag_start = e.position
    dragging = true
    dragged = false
   elif dragging:
    dragging = false
    if not dragged:
     if seating != null:
      var spot = atlas.plate_at(e.position)
      take_seat(spot if spot >= 0 else g.pick(e.position))
      return
     if atlas.swap_marks:
      var id = atlas.swap_at(e.position)
      if id >= 0:
       var from = atlas.swap_marks[id]
       var why = sim.swap_tile(settle, id)
       toast(why if why else "%s takes the tile over from %s" % [settle.name, from])
       sfx("select")
       update_map(true)
       rebuild()
       return
     if buying():
      var id = atlas.price_at(e.position)
      if id >= 0:
       if sim.p.stock.Gold < sim.land_price(settle, id): toast("Not enough gold")
       else: purchase_land(id)
       return
     if atlas.people_marks:
      var seat = atlas.person_at(e.position)
      if seat >= 0:
       toggle_tile(seat)
       return
     if aiming and (actor or settle):
      var goal_at = g.pick(e.position)
      if goal_at >= 0: aim_at(goal_at)
      return
     if dropping:
      var spot_ = g.pick(e.position)
      if spot_ >= 0: drop_at(spot_)
      return
     var mine = atlas.badge_at(e.position)
     if mine and mine.owner == sim.active:
      # Several units can share a badge: each click brings up the next.
      var stack = atlas.stack_of(mine)
      # After the last of them the badge, like a tile, is let go.
      if actor and actor in stack and stack.back() == actor:
       if stack.all(func(v): return v.at == actor.at): pick_again(actor.at)
       else: select(-1)
       return
      focus_unit(stack[(stack.find(actor) + 1) % stack.size()])
      return
     var market = atlas.route_at(e.position)
     if market >= 0: return start_route(market)
     var free = Controls.order == "Left" and actor and actor.owner == sim.active and actor.mp > 0 and not actor.has("trade")
     var den = atlas.camp_under(e.position)
     if den and not placing and not free: return meet_warlord(den)
     var i = g.pick(e.position)
     if shaping and settle:
      if i in atlas.site_marks: engineer(shaping[0], shaping[1], i)
      else:
       shaping = []
       rebuild()
      return
     if placing and settle:
      if i in atlas.site_marks: place_at(i)
      else:
       placing = ""
       rebuild()
      return
     if free and not sim.Strike.flies(sim, actor): command(e.position, i)
     elif i >= 0:
      if settle and actor == null and settle.owner == sim.active and i in sim.bombard_targets(settle): fire_city(i)
      elif actor and actor.owner == sim.active and actor.mp and not sim.Strike.flies(sim, actor) and sim.prey(actor, i): order(i)
      elif actor and actor.owner == sim.active and peaceful_target(i) >= 0: order(i)
      else: pick_again(i)
  if e.button_index == MOUSE_BUTTON_RIGHT:
   if e.pressed:
    other_from = e.position
    other_moved = false
   elif seating == null and not other_moved and other_from.distance_to(e.position) <= 5 and not over_hud(e.position):
    var i = g.pick(e.position)
    if i < 0: return
    if Controls.order == "Right":
     if actor: order(i)
    else:
     var den = sim.beast_at(i) if i in sim.p.vision else null
     if den and den.kind == sim.Hordes.CAMP: meet_warlord(den)
     else: pick_again(i)
 if e is InputEventMouseMotion and dragging:
  if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): dragging = false; return
  if drag_start.distance_to(e.position) > 5: dragged = true
  if dragged: g.drag(e.relative)

## A merchant standing in one of its own settlements can be sent anywhere marked on the map: see Atlas.draw_deal.
func can_route():
 return actor and actor.kind == "Merchant" and actor.owner == sim.active and not actor.has("trade") and sim.Trade.home_of(sim, actor) != null and sim.Trade.running(sim, sim.p).size() < sim.Trade.capacity(sim, sim.p)

func start_route(id):
 var msg = sim.Trade.establish(sim, actor, id)
 if msg: toast(msg); return
 sfx("trade")
 toast("%s   →   %s" % [actor.trade.a, actor.trade.b])
 select(-1, false)
 rebuild()

func stop_route():
 sim.Trade.cancel(sim, actor)
 toast("Trade route cancelled")
 let_go()
 update_map()

func excavate():
 var msg = sim.Treasures.excavate(sim, actor)
 if msg: toast(msg); return
 sfx("discover")
 if actor not in sim.units: select(-1, false)
 let_go()
 update_map(true)
 play_scenes(work_scenes())

func fleet_dig():
 var s = fleet_now()
 if s == null: return
 var why = sim.Strata.sky_dig(sim, sim.p, s)
 if why: toast(why); return
 sfx("discover")
 if s not in sim.Realms.state(sim.p).fleet: fleet_sel = -1
 rebuild()
 var shown = work_scenes()
 if shown: play_scenes(shown)
 else: toast(str(sim.p.events[0]))

func pillage():
 var msg = sim.pillage(actor)
 toast(msg if msg else sim.p.events[0])
 if msg: return
 sfx("battle")
 atlas.battle(actor.at)
 let_go()
 update_map(true)

func retrain():
 var msg = sim.upgrade(actor)
 toast(msg if msg else sim.p.events[0])
 if not msg:
  sfx("camp")
  let_go()
 update_map()

## Choosing a tile for the selected aircraft or missile: "strike", "patrol", "rebase" or nothing.
var aiming = ""
func aim_for(k):
 aiming = "" if aiming == k else k
 if aiming and aiming != "move" and actor: g.distance = clampf(sim.Strike.platform(sim, actor).get("range", 8) * sim.world.spacing * 13.0, 5.0, 21.0)
 rebuild()

func aim_spots():
 match aiming:
  "strike": return sim.Strike.targets(sim, actor)
  "patrol": return sim.Strike.patrol_tiles(sim, actor)
  "rebase": return sim.bases(actor)
  "bombard": return sim.bombard_targets(settle)
 return []

func aim_at(i):
 var k = aiming
 aiming = ""
 if k == "move":
  order(i)
  return
 if k == "bombard":
  fire_city(i)
  return
 var from = actor.at
 var msg = ""
 match k:
  "strike": msg = sim.Strike.launch(sim, actor, i)
  "patrol": msg = sim.Strike.patrol(sim, actor, i)
  "rebase": msg = sim.rebase(actor, i)
 if msg:
  toast(msg)
  rebuild()
  return
 if k == "strike":
  show_strike(sim.strikes.pop_back())
  return
 sfx("whoosh")
 g.sorties.fly({"from": from, "to": i, "kind": actor.kind, "nuke": false, "back": k == "patrol", "bomb": "", "stopped": false})
 toast("%s   ·   %s" % [sim.unit_name(actor), "patrol set. It rises to meet aircraft nearby" if k == "patrol" else "based in " + sim.label_city(i)])
 if k == "rebase":
  chosen = i
  g.mark(i)
 let_go()
 update_map()

## A shot in an arc: arrows, stones and shells.
func volley(from, to, kind):
 if g.quick_fight: return atlas.battle(to)
 g.sorties.fly({"from": from, "to": to, "kind": kind, "nuke": false, "back": false, "bomb": "", "stopped": false}, func(): atlas.battle(to))

func fire_city(i):
 var msg = sim.bombard(settle, i)
 toast(msg if msg else sim.p.events[0])
 if not msg:
  sfx("battle")
  volley(settle.at, i, "Catapult" if sim.p.age < 8 else "Artillery")
 update_map()

## Fly it on the globe, then show what it did. A nuclear strike takes the whole screen.
func show_strike(s):
 var note = str(sim.p.events[0])
 var alive = actor in sim.units
 if not alive: actor = null
 let_go()
 rebuild()
 sfx("whoosh")
 var land = func():
  sfx("quake" if s.nuke and not s.stopped else "battle")
  atlas.battle(s.to)
  if s.nuke and not s.stopped:
   sim.refresh_vision(sim.p)
   update_map(true)
   nuke_scene(s, note)
   return
  toast(note)
  sim.refresh_vision(sim.p)
  update_map(true)
 g.focus(s.to)
 g.distance = maxf(g.distance, 5.0)
 g.sorties.fly(s, land)

func nuke_scene(s, line):
 var c = sim.city_at(s.to)
 g.sorties.mushroom(s.to, 1.35 if s.bomb == "Nuclear missile" else 1.0)
 scene("nuke", s.to, c.name if c else "Detonation", line, "quake", "")

func guard_air():
 var msg = sim.Strike.guard_home(sim, actor)
 toast(msg if msg else ("Defending the skies over this city" if actor.defend else "Standing down"))
 if not msg: let_go()
 rebuild()

func load_missile():
 var msg = sim.Strike.load_up(sim, actor)
 toast(msg if msg else "Missile aboard. It sails with the submarine")
 if not msg: let_go()
 update_map()

## The people or city state a soldier would strike on a tile without being at war with it, or -1.
var war_on = []
func peaceful_target(i):
 if actor == null or actor.mp <= 0 or sim.UNITS[actor.kind][2] <= 0 or sim.civilian(actor) or i not in sim.p.vision or sim.Strike.flies(sim, actor): return -1
 if sim.world.near(actor.at, i) > sim.Warfare.reach(sim, actor) + 0.44: return -1
 # Hired men need no declaration, and neither does striking back at them.
 if sim.city_at(i) == null and sim.prey(actor, i): return -1
 var who = -1
 var c = sim.city_at(i)
 var q = sim.post_at(i)
 var u = sim.unit_at(i)
 if u and sim.Warfare.unseen(sim, sim.p, u) or sim.Warfare.mends(actor.kind): return -1
 if c: who = c.owner
 elif q and not q.get("fallen", false): who = q.id
 elif u and u.owner != sim.active: who = u.owner
 return who if who >= 0 and who != sim.active and who not in sim.p.war else -1

func go_to_war():
 var id = war_on[0]
 var at = war_on[1]
 var msg = sim.diplomacy(id, "Declare war")
 modal = ""
 if id not in sim.p.war:
  toast(msg if msg else "They could not be challenged")
  rebuild()
  return
 sfx("battle")
 if actor and actor in sim.units and sim.prey(actor, at): order(at)
 else: update_map(true)

## A neighbouring tile that cannot be stepped onto at once: another channel, the far side of a cliff, a crossing too
## dear for the moves that are left. The unit then follows the way that the map shows.
func roundabout(i):
 if sim.unit_at(i) or sim.city_at(i) or sim.beast_at(i) or sim.post_at(i): return false
 return not sim.can_move(actor, i) or actor.mp < mini(sim.moves(actor.owner, actor.kind), sim.move_cost(actor, actor.at, i))

## A warship in orbit that waits to be told where to come down. A click on the ground sends it there.
var dropping = null
var drop_sure = -1
func fleet_descend():
 var s = fleet_now()
 if s == null: return
 var why = sim.Descent.check(sim, sim.p, s)
 if why: return realm_done(why, "")
 leave_solar()
 actor = null
 dropping = s
 toast("Click where %s should come down" % sim.unit_name(s.unit))
 update_map(true)
## Down among the enemy's towns on another world, shown from its ground, and back to the stars.
func fleet_raid():
 var s = fleet_now()
 if s == null: return
 var out = sim.Descent.raid(sim, sim.p, s)
 if out.why: return realm_done(out.why, "")
 fleet_free()
 if quick_fight or calm or DisplayServer.get_name() == "headless" or not sim.surface_open(sim.p, out.place): return realm_done("", out.words, "impact")
 open_surface(out.place)
 surface.focus(out.at)
 surface.distance = 5.0
 sfx("whoosh")
 sim.Descent.show_raid(surface, out, sim.hue(sim.p), func():
  if mode == "surface": close_surface()
  realm_done("", out.words, "impact"))
func drop_at(i):
 var s = dropping
 var why = sim.Descent.check(sim, sim.p, s, i)
 if why: return toast(why)
 var risk = sim.Descent.warning(sim, sim.p, s.unit, i)
 if risk and drop_sure != i:
  drop_sure = i
  return toast(risk + "   ·   click again to come down")
 dropping = null
 drop_sure = -1
 fleet_sel = -1
 var got = sim.Descent.drop(sim, sim.p, s, i)
 sim.refresh_vision(sim.p)
 update_map()
 g.focus(i)
 sfx("whoosh")
 if g.motion and not g.quick_fight: sim.Descent.arrive(g, s.unit, i, got.fire)
 if s.unit in sim.units: focus_unit(s.unit)
 toast(str(sim.p.events[0]))

func order(i):
 if actor.has("trade"):
  toast("On a trade route. Cancel it to give other orders")
  return
 var origin = actor.at
 var calm = peaceful_target(i)
 if calm >= 0:
  war_on = [calm, i]
  open("War")
  return
 if sim.Strike.flies(sim, actor):
  if aiming: aim_at(i)
  elif i in sim.bases(actor):
   aiming = "rebase"
   aim_at(i)
  elif actor.kind in sim.Strike.NUKES or sim.Strike.wronged(sim, actor, i): toast("Press Launch, then choose the tile")
  else:
   aiming = "strike"
   aim_at(i)
  return
 if i != actor.at and not sim.prey(actor, i) and (i not in sim.world.tiles[actor.at].adj or roundabout(i)):
  var path = sim.find_path(actor, i)
  if not path:
   var why = sim.step(actor, i) if i in sim.world.tiles[actor.at].adj else ""
   toast(why if why else "No known route there")
   return
  actor.path = path
  sim.follow(actor)
  sfx("footfall" if actor.kind in ["Hunter-gatherer", "Scout"] else "step")
  if actor in sim.units:
   chosen = actor.at
   g.mark(chosen)
  else: select(-1, false)
  sim.refresh_vision(sim.p)
  update_map()
  if actor and actor.at != origin: g.walk(actor, origin)
  elif actor and sim.halted: toast(sim.halted)
  elif actor and actor.has("path"): toast("The way is set. The unit goes on when it has the moves")
  # A tile too far for this turn ends the order, whatever is left of the moves: the unit goes on by itself.
  if actor and actor.has("path"):
   seek_next()
   select(-1, false)
   rebuild()
  elif let_go(): rebuild()
  play_scenes(natural_scenes())
  return
 actor.erase("path")
 var enemy = sim.unit_at(i) if sim.unit_at(i) else sim.city_at(i)
 var wild = sim.beast_at(i) if i in sim.p.vision else null
 var fight = wild != null or (enemy != null and enemy.owner != sim.active)
 var msg = sim.step(actor, i)
 if msg: toast(msg); return
 sfx("battle" if fight else ("footfall" if actor.kind in ["Hunter-gatherer", "Scout"] else "step"))
 if actor in sim.units:
  chosen = actor.at
  g.mark(chosen)
  if not fight: g.focus(chosen)
 else: select(i, false)
 sim.refresh_vision(sim.p)
 update_map()
 if sim.Siege.awaiting(sim, sim.p): open.call_deferred("Verdict")
 if fight:
  var notes = sim.last_combat.slice(0, 3)
  if wild: notes = []
  var ranged = actor and sim.UNITS[actor.kind][3] > 1
  if ranged and sim.Descent.ship(sim, actor): sim.Descent.lances(g, actor, origin, i, atlas.battle.bind(i))
  elif ranged:
   g.troops.fight(actor.uid, origin, i, actor.kind)
   volley(origin, i, actor.kind)
  elif actor: g.clash.fight(actor.uid, origin, i, actor.kind, atlas.battle.bind(i))
  toast(str(sim.p.events[0]) + ("   ·   " + ", ".join(notes) if notes else ""))
  if not ranged and not actor: atlas.battle(i)
 elif actor: g.walk(actor, origin)
 if let_go(): rebuild()
 play_scenes(natural_scenes())

var map_due=0
func update_map(full = false):
 if full or g.cached.size() != sim.p.seen.size() or g.cached_vision != sim.p.vision:
  if full:
   g.rebuild()
   lay_domes(g, sim.system.bodies[2].name)
   atlas.rebuild()
   map_due=0
  else:
   # Lift the clouds now. Trees and props can wait until the unit has finished walking.
   g.refresh_fog()
   atlas.rebuild(false)
   map_due=Time.get_ticks_msec()+420
 else: g.refresh_units()
 rebuild()

func save():
 var kept = sim.save_game(Sim.Saves.fresh(sim))
 toast("Game saved   ·   turn %d" % sim.turn if kept else "Save failed")

const AGE_LINES = ["Fire, stone and the long walk", "Tools sharpen and bands settle", "Fields, herds and the first villages", "Metal glows in the kiln", "Bronze, cities and written law", "Iron, roads and empires", "Faith and kingdoms rise from the ruins", "Castles, guilds and great cathedrals", "Plague, print and new horizons", "Sails circle the world", "Steam and steel remake the land", "Signals race around the planet", "The planet becomes one system", "The stars come within reach", "A people of many worlds"]

## True for the few pictures between the last side's turn and the new one.
var landing = false
func next_turn():
 if off_turn or landing: return
 ui.trace.call("end turn")
 seating = null
 var age_before = sim.p.age
 var who_before = sim.p.id
 var contacts_before = sim.ties.contacts(sim.p).size() if sim.p.has("stars") else 0
 if net.active() and not net.hosting:
  net.give_back(sim.to_bytes())
  modal = "Remote"
  rebuild()
  return
 var old = sim.p.tech.size()
 var before = sim.p.people.size()
 var asked_before = sim.asks(sim.p.id)
 var wonders_before = sim.wonders.duplicate()
 var space_before = sim.Realms.wonders(sim.p)
 sim.arrivals.clear()
 sim.natural_finds.clear()
 sim.strikes.clear()
 sim.clashes.clear()
 sim.sky_fights.clear()
 var began = Time.get_ticks_msec()
 var staged_ = stages_turns()
 if staged_: off_turn = Turnbar.start(self)
 await sim.next_turn()
 if off_turn:
  await off_turn.finish()
  off_turn = null
 turn_ms = Time.get_ticks_msec() - began
 ui.trace.call("turn ready")
 g.season = Almanac.season(sim.turn)
 g.set_fronts(sim.skies.packed() if weather_on else sim.skies.packed_empty())
 if net.hosting and net.peer_ids().size():
  net.broadcast(sim.to_bytes(), sim.active)
  if net.peer_for(sim.active) >= 0 and sim.winner < 0:
   modal = "Remote"
   update_map(true)
   return
 for e in sim.remade: if e.by == sim.p.id or e.lost.any(func(x): return x.owner == sim.p.id):
  toast("%s is remade%s" % [e.place, "" if e.lost.is_empty() else "   ·   lost: " + ", ".join(e.lost.slice(0, 3).map(func(x): return x.name))])
  sfx("quake")
 sim.remade.clear()
 var struck = sim.hazards.recent.filter(func(ev): return ev.at in sim.p.seen and sim.p.id in ev.get("hit", [sim.p.id]))
 g.reground(struck.filter(func(ev): return ev.kind == "Meteorite").map(func(ev): return ev.path[0]))
 redraw_land()
 var mine = struck.filter(func(ev): return ev.owner == sim.p.id)
 mine.sort_custom(func(a, b): return a.sev > b.sev)
 # Every disaster in sight has its own scene: the player's own first, the worst of them leading.
 mine.append_array(struck.filter(func(ev): return ev not in mine))
 var queue = []
 # The sky has its own: one scene for each thing that struck, however many places it touched.
 var told = {}
 for ev in sim.hazards.recent:
  if ev.at == -1 and ev.has("scale") and ev.owner == sim.p.id and not told.has(ev.kind) and told.size() < 3:
   told[ev.kind] = true
   queue.append(["skyfall", ev])
 staged = null
 for ev in mine:
  if sim.humans == 1 and sim.active < sim.humans: queue.append(["disaster", stage_spot(ev), ev.kind, ev.msg, DISASTER_SOUND[ev.kind], ev.kind, ev])
  else: disaster_fx(ev)
 if sim.eclipsed and home() >= 0: queue.push_front(["eclipse", home(), sim.eclipsed, sim.Gifts.words("SKY", sim.eclipsed), "signal", sim.eclipsed])
 for k in sim.wonders:
  if not wonders_before.has(k) and sim.wonders[k] == sim.p.id:
   var home_city = sim.towns(sim.p.id).filter(func(c): return k in c.built)
   if home_city: queue.append(["wonder", home_city[0].get("sites", {}).get(k, home_city[0].at), k, "Completed in " + home_city[0].name, "dawn", ""])
 for u in sim.units:
  if u.get("uid", -1) in sim.arrivals and u.owner == sim.p.id:
   queue.append(["person", u.at, u.person, sim.PEOPLE[u.person][0] + "   ·   " + sim.Greats.gives(sim, u.person) + "   ·   Once they have served: " + sim.Gifts.words("PEOPLE", u.person), "discover", ""])
 for s in sim.strikes.slice(-10):
  if sim.humans != 1 or s.owner == sim.p.id or not (s.get("victim", -1) == sim.p.id or s.to in sim.p.vision or s.nuke and s.to in sim.p.seen): continue
  if s.victim == sim.p.id and not s.nuke:
   sim.clashes.append({"victim": s.victim, "from": s.from, "to": s.to, "uid": -1, "kind": s.kind, "text": "%s of %s attacked%s" % [s.kind, sim.label(s.owner), "   ·   shot down" if s.stopped else ""], "strike": s})
   continue
  if s.nuke and not s.stopped:
   g.sorties.mushroom(s.to, 1.35 if s.bomb == "Nuclear missile" else 1.0)
   queue.push_front(["nuke", s.to, sim.city_at(s.to).name if sim.city_at(s.to) else "Detonation", "%s used a %s" % [sim.label(s.owner), s.bomb.to_lower()], "quake", ""])
  else: g.sorties.fly(s, atlas.battle.bind(s.to))
 sim.strikes.clear()
 for e in sim.dooms.slice(-3):
  if e.at < 0 and sim.humans == 1 and e.by != sim.p.id and sim.p.has("realm") and (sim.Realms.stands(sim.p, e.place) or sim.p.get("stars", {}).get("charted", {}).has(e.place)): queue.append(["doom", e])
  if sim.humans != 1 or e.at < 0 or not (e.victim == sim.p.id or e.at in sim.p.vision): continue
  if e.storm: continue
  g.sorties.ray(e.at, e.kind)
  if e.kind == "Antimatter bomb": g.sorties.mushroom(e.at, 1.9)
  queue.push_front(["nuke", e.at, sim.city_at(e.at).name if sim.city_at(e.at) else e.kind, "%s   ·   %s" % [sim.label(e.by), e.kind], "quake", e.kind])
 sim.dooms.clear()
 queue.append_array(work_scenes())
 queue.append_array(natural_scenes())
 if sim.humans == 1 and sim.p.id == who_before:
  for e in sim.Realms.wonders(sim.p): if e not in space_before: queue.append(["megawork", e[1], e[0], "", "", ""])
  # Attacks beyond the planet, the ones that cost a ship first.
  var fights = sim.sky_fights.filter(func(e): return e[0] == sim.p.id).map(func(e): return e[1])
  fights.sort_custom(func(a, b): return mini(a.ours.now, a.theirs.now) < mini(b.ours.now, b.theirs.now))
  if not quick_turns and not quick_fight: for e in fights.slice(0, 2): queue.push_front(["skybattle", e])
 if sim.p.events.size() and "Council   ·" in str(sim.p.events[0]): sfx("gavel")
 if sim.humans == 1 and sim.p.id == who_before:
  if sim.era_of(sim.p.age) > sim.era_of(age_before) and sim.winner < 0:
   cinematic("The %s Era" % sim.ERAS[sim.era_of(sim.p.age)][0], "%s Age   ·   %s" % [sim.AGES[sim.p.age], AGE_LINES[sim.p.age]])
  elif sim.p.has("stars") and sim.ties.contacts(sim.p).size() > contacts_before:
   var names = sim.ties.contacts(sim.p).keys()
   cinematic("First contact", "The " + names[names.size() - 1] + " answered across the dark", "signal")
 if sim.winner >= 0 or (sim.humans == 1 and sim.eliminated(sim.players[0])):
  if sim.winner < 0: sim.ending = "Eliminated"
  end_game()
  return
 if sim.humans > 1:
  select(home(), false)
  g.focus(chosen, true)
  modal = "Pass"
 elif actor and actor not in sim.units: select(home(), false)
 elif settle and settle.owner != sim.active: select(home(), false)
 if sim.humans == 1 and sim.p.tech.size() > old:
  sfx("discover")
  var key = sim.p.tech.back()
  var opens=sim.lore.unlocks(sim,key).slice(0,1 if sim.p.age > age_before else 3)
  toast(("The %s Age begins   ·   " % sim.AGES[sim.p.age] if sim.p.age > age_before else "")+key+" learned"+("   ·   "+", ".join(opens) if opens else "")+("" if sim.p.tech.size()-old<2 else "   ·   +%d more"%(sim.p.tech.size()-old-1)))
 else: sfx("turn")
 if before < sim.p.people.size() and sim.humans == 1 and not sim.arrivals: toast(sim.p.people.back() + " joins you   ·   Great people")
 if sim.humans == 1:
  if sim.p.id == who_before: queue = war_news() + queue + meet_news()
  var callers = sim.asks(sim.p.id).filter(func(o): return o not in asked_before)
  if callers: toast("%s seeks an audience" % sim.label(callers[0].from))
 # Saving, the country and the panels each have a picture of their own, with a sheet of glass over the old buttons.
 var glass
 if staged_:
  landing = true
  glass = ui.put(layer, Control.new(), 0, 0, 1440, 810)
  glass.mouse_filter = Control.MOUSE_FILTER_STOP
  await get_tree().process_frame
 sim.save_game()
 if staged_:
  g.scape.gentle = true
  await get_tree().process_frame
  await g.rebuild_spread()
  await get_tree().process_frame
  lay_domes(g, sim.system.bodies[2].name)
  await get_tree().process_frame
  # Weighing the rivals is kept for the turn, so that the panels below find it done.
  news("Victory")
  await get_tree().process_frame
  atlas.rebuild()
  map_due = 0
  rebuild()
  glass.queue_free()
  landing = false
 else: update_map(true)
 # Merchants are seen going the way they went.
 if sim.active < sim.humans:
  for u in sim.troops(sim.active): if u.has("trade") and u.get("trail", []).size() > 1: g.walk(u, u.trail[0])
 if sim.humans == 1 and sim.p.id == who_before: play_raids([] if quick_turns else sim.clashes.filter(func(e): return e.victim == sim.p.id), queue)

## Great works, relics and artifacts that this people has just gained.
func work_scenes():
 var out = []
 for e in sim.unveiled:
  if e[0] == sim.p.id and sim.active < sim.humans: out.append(["work", home(), e[1], work_line(e[1]), "discover", e[1]])
 sim.unveiled.clear()
 return out

func work_line(w): return "%s   ·   %s   ·   %s\n%s" % [sim.Treasures.kind(w), sim.Treasures.maker(w), sim.Treasures.about(w), sim.Treasures.gives(w)]

func natural_scenes():
 var out = []
 for f in sim.natural_finds:
  if f[0] != sim.p.id: continue
  var t = sim.world.tiles[f[1]]
  var e = sim.Planet.NATURALS[t.natural_id]
  out.append(["natural",f[1],t.natural,"   ·   ".join([0, 1, 2].filter(func(j): return e[4 + j] > 0).map(func(j): return "+%d %s" % [e[4 + j], ["food", "production", "culture"][j]]) + [sim.Gifts.words("NATURALS", t.natural)]),"dawn",str(t.natural_id)])
 sim.natural_finds.clear()
 return out

## Goes through everything that attacked you while the others moved: the map turns to each place in turn and shows it.
var raid_box = null
var raid_run = 0
var raid_go = false
func play_raids(list, queue):
 end_raids()
 if list.is_empty() or DisplayServer.get_name() == "headless" or not g.motion or g.quick_fight or cine: return play_scenes(queue)
 raid_skip = false
 var far = g.distance
 g.distance = clampf(g.distance, 3.6, 7.5)
 raid_screen()
 if not await show_raids(list): return
 g.distance = far
 end_raids()
 if chosen >= 0: g.focus(chosen)
 play_scenes(queue)

## False if something else took the screen meanwhile.
func show_raids(list):
 raid_run += 1
 var run = raid_run
 # One blow after another on the same place reads best together.
 list = list.slice(0, 14)
 for n in list.size():
  if raid_skip: break
  var e = list[n]
  raid_go = false
  g.focus(e.to)
  await raid_wait(0.7, run)
  if run != raid_run: return false
  sfx("whoosh" if e.has("strike") else "battle")
  var land = func(): atlas.battle(e.to)
  if e.has("strike"): g.sorties.fly(e.strike, land)
  elif sim.UNITS.has(e.kind): g.clash.fight(e.uid, e.from, e.to, e.kind, land)
  else: land.call()
  await raid_wait(1.9, run)
  if run != raid_run: return false
 return true

func raid_wait(time, run):
 var left = time
 while left > 0.0 and run == raid_run and not raid_go:
  await get_tree().process_frame
  left -= get_process_delta_time()

func end_raids():
 raid_run += 1
 if raid_box:
  raid_box.queue_free()
  raid_box = null

## Nothing covers the map while it shows an attack. A click goes on to the next, Escape, Space or Enter passes over the rest.
func raid_screen():
 raid_box = Control.new()
 raid_box.size = Vector2(1440, 810)
 raid_box.mouse_filter = Control.MOUSE_FILTER_STOP
 raid_box.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: raid_go = true)
 layer.add_child(raid_box)

func skip_raids():
 # Every wait ends at once, and what was to follow still follows.
 raid_go = true
 raid_skip = true
var raid_skip = false

## Play scenes one after another; each starts when the last one ends or is skipped.
func play_scenes(queue):
 if queue.is_empty(): return
 if cine:
  var rest = queue
  cine_then = func(): play_scenes(rest)
  return
 var s0 = queue.pop_front()
 if s0.size() > 6: staged = s0[6]
 if s0[0] in ["war", "peace", "meet", "attack"]: war_scene(s0[1], s0[0])
 elif s0[0] == "skyfall": sky_scene(s0[1])
 elif s0[0] == "doom": doom_show(s0[1])
 elif s0[0] == "megawork": megawork_scene(s0[1], s0[2])
 elif s0[0] == "skybattle": return sky_show(s0[1], func(): play_scenes(queue))
 else: scene(s0[0], s0[1], s0[2], s0[3], s0[4], s0[5])
 if queue.is_empty():
  return
 if cine: cine_then = func(): play_scenes(queue)
 else: play_scenes(queue)

func cycle_unit():
 var army = idle_units()
 if not army: army = sim.troops(sim.active)
 if not army: return
 var u = army[(army.find(actor) + 1) % army.size()]
 focus_unit(u)

## Sends the unit in hand on patrol ("beat") or out to explore ("roam"), or calls it back.
func on_duty(k):
 var u = actor
 if not u: return
 if k: sim.Stewards.begin(sim, u, k)
 else: sim.Stewards.touch(u)
 sfx("select")
 if u not in sim.units: actor = null
 update_map(true)

## Units still waiting for orders this turn: moves left, not fortified, not skipped.
func idle_units(): return sim.troops(sim.active).filter(waits)
## Whether this unit still waits for orders: some moves left, and nothing it has been told to do.
func waits(u):
  return u.mp > 0 and not u.has("steward") and not u.has("beat") and not u.has("roam") and (not u.get("fortified", false) or u.get("alert", -1) == sim.turn) and u.get("skip", -1) != sim.turn and not u.has("path") and not u.has("trade") and not u.defend and u.get("patrol", -1) < 0 and sim.UNITS[u.kind][7] != "Missile"

var seen_todo = {}
## Everything the player should look at before ending the turn, in order.
## Choices other than units come up once a turn; units until each has acted or been skipped.
func pending():
 var p = sim.p
 var key = "%d:%d:" % [sim.turn, sim.active]
 var out = []
 if sim.winner >= 0 or modal == "Pass": return out
 if sim.Siege.awaiting(sim, p) and not seen_todo.has(key + "fell"): out.append(["Decide a city's fate", key + "fell", open.bind("Verdict")])
 for c in sim.towns(sim.active):
  if not c.job and not sim.Siege.puppet(c) and not sim.Stewards.run(c) and not c.has("razing") and not c.has("fell") and not seen_todo.has(key + "city" + c.name) and sim.has_choice(c): out.append(["Choose production", key + "city" + c.name, focus_city.bind(c)])
 var can_rule=sim.GOVS.keys().any(func(k):return sim.has(sim.GOVS[k][0]))
 # Both are settled in the same window, so one prompt a turn covers them.
 var rule_due = can_rule and (not p.gov or new_govs())
 var law_due = p.gov and sim.policy_window() and (p.policies.size() < sim.policy_slots(p) or p.policy_free > sim.turn - 1) and sim.POLICIES.keys().any(func(k): return k not in p.policies and sim.policy_open(k))
 if (rule_due or law_due) and not seen_todo.has(key + "gov"): out.append(["Government and policies" if rule_due and law_due else ("Choose government" if rule_due else "Review policies"), key + "gov", to_government])
 if sim.has("Language") and sim.trad_due(p) >= 0 and not seen_todo.has(key + "trad"): out.append(["Choose a tradition", key + "trad", open.bind("Culture")])
 if p.get("claims", []) and not seen_todo.has(key + "claims"): out.append(["Greet " + p.claims[0] if p.claims[0].length() < 14 else "A great person waits", key + "claims", func(): open("Legends")])
 for q in [["relic_deeds", "relic", "Seek a relic", "Religion"]]:
  if sim.Greats.wanted(sim, p, q[0]) and not seen_todo.has(key + q[1]) and sim.towns(p.id) and sim.Greats.choices(sim, p, q[0]): out.append([q[2], key + q[1], func(): faith_tab = 1; open(q[3])])
 if Faiths.prophet(sim, p) and not Faiths.closed(sim, p) and not seen_todo.has(key + "faith"): out.append(["Your prophet waits", key + "faith", use_person.bind(Faiths.prophet(sim, p))])
 if sim.Ledger.ready(sim, p) and not seen_todo.has(key + "crypto"): out.append(["Launch the world coin", key + "crypto", open.bind("World coin")])
 if sim.Economy.Bank.full(sim, p) and not seen_todo.has("bank%d:%d" % [p.id, p.bank]): out.append(["Bank full", "bank%d:%d" % [p.id, p.bank], open.bind("Economy")])
 if sim.Money.ready(sim, p) and not seen_todo.has(key + "coin"): out.append(["Issue a currency", key + "coin", open.bind("Currency")])
 if not seen_todo.has(key + "tech") and not sim.studying(p) and not ready_techs().is_empty(): out.append(["Choose tech", key + "tech", open.bind("Knowledge")])
 if sim.Governors.waiting(sim, p) and p.gov and sim.towns(p.id) and not seen_todo.has(key + "governor"): out.append(["Governor waiting", key + "governor", to_government.bind("Governors")])
 if p.war or p.has("wronged"):
  for c in sim.towns(sim.active): if not sim.Stewards.run(c) and not seen_todo.has(key + "fire" + c.name) and sim.bombard_targets(c): out.append(["%s can bombard" % c.name if c.name.length() < 12 else "City can bombard", key + "fire" + c.name, ready_fire.bind(c)])
 var idle = idle_units()
 if idle: out.append(["Unit needs orders", "", cycle_unit])
 return out

## Watching history before one's own people enter it.
const Watch = preload("res://src/ui/watch.gd")
var watch_on = true
var watch_rate = 0
var watch_due = 0.0
var watch_from = 1
var skipping = false
var headlines = []
func watching(): return mode == "play" and sim.p != null and sim.watched()
func look(i):
 g.focus(i)
 modal = ""
 if watching(): g.mark(i)
 else: select(i)

func watch_pause():
 watch_on = not watch_on
 rebuild()

## One turn, and then the world waits.
func watch_once():
 if skipping: return
 watch_on = false
 watch_step()

func watch_pace(j):
 watch_rate = j
 watch_on = true
 rebuild()

func watch_turn():
 var old = [sim.cities.map(func(c): return c.name), sim.wonders.duplicate(), sim.players.filter(func(f): return f.has("dormant")).map(func(f): return f.id), sim.cities.map(func(c): return c.owner)]
 var owner_of = {}
 for c in sim.cities: owner_of[c.name] = c.owner
 sim.watch_round()
 sim.arrivals.clear()
 sim.natural_finds.clear()
 sim.unveiled.clear()
 sim.strikes.clear()
 for f in sim.players: if f.id in old[2] and not f.has("dormant") and f.id != sim.p.id: headline("%s enters history" % sim.CIVS[f.civ][0])
 for c in sim.cities:
  if c.name not in old[0]: headline("%s founded by %s" % [c.name, sim.CIVS[sim.players[c.owner].civ][0]])
  elif owner_of[c.name] != c.owner: headline("%s takes %s" % [sim.CIVS[sim.players[c.owner].civ][0], c.name])
 for k in sim.wonders: if not old[1].has(k) and sim.wonders[k] >= 0: headline("%s: %s" % [sim.CIVS[sim.players[sim.wonders[k]].civ][0], k])
 return sim.cities.size() != old[0].size() or sim.wonders.size() != old[1].size()

func headline(text):
 headlines.append([sim.date(), text])
 if headlines.size() > 7: headlines.pop_front()

func watch_step():
 watch_due = 0.0
 var grown = watch_turn()
 if sim.options.get("observe", false) and sim.turn % 10 == 0: sim.save_game()
 if sim.options.get("observe", false) and sim.winner >= 0: return end_game()
 if not watching() or sim.winner >= 0: return enter_history()
 g.season = Almanac.season(sim.turn)
 if grown: update_map(true)
 else:
  g.refresh_units()
  rebuild()

func watch_skip():
 if skipping: return
 skipping = true
 rebuild()
 var last = Time.get_ticks_msec()
 while watching() and sim.winner < 0:
  watch_turn()
  if Time.get_ticks_msec() - last > 90:
   rebuild()
   await get_tree().process_frame
   if not is_inside_tree() or mode != "play": return
   last = Time.get_ticks_msec()
 skipping = false
 enter_history()

func enter_history():
 headlines.clear()
 modal = ""
 g.season = Almanac.season(sim.turn)
 select(home(), false)
 update_map(true)
 g.focus(home(), true)
 sim.save_game()
 if sim.winner >= 0: return end_game()
 cinematic("%s enters history" % sim.CIVS[sim.p.civ][0], "%s   ·   %s" % [sim.date(), sim.Civics.TITLES[sim.p.civ]], "dawn")
 # The camera circles during the scene, then comes back to the people's first camp.
 if cine: cine_then = func(): g.focus(home(), true)

## A city whose guns are loaded, with every tile it can fire on marked.
func ready_fire(c):
 focus_city(c)
 aiming = "bombard"
 g.distance = clampf(g.distance, 3.6, 9.0)
 rebuild()

func act_next():
 if watching(): return watch_once()
 if aiming == "bombard": aiming = ""
 var todo = pending()
 if not todo:
  next_turn()
  return
 if todo[0][1]: seen_todo[todo[0][1]] = true
 todo[0][2].call()

## Put off whatever is asked for this turn, without doing it.
func skip_todo(item):
 if item[1]: seen_todo[item[1]] = true
 else:
  var idle = idle_units()
  if idle:
   idle[0].skip = sim.turn
   if actor == idle[0]:
    actor = null
    select(-1, false)
 sfx("tap")
 rebuild()

## A unit that has just acted and has no moves left is let go. One that can still set out on a trade route
## stays in hand.
func let_go():
 if actor == null or actor not in sim.units or actor.mp > 0 or actor.owner != sim.active or can_route(): return false
 select(-1, false)
 seek_next()
 return true

func skip_unit():
 actor.skip = sim.turn
 seek_next()
 actor = null
 select(-1, false)
 rebuild()

## ---- the next unit by itself
## Counts down from the moment a unit or a craft has its orders. Below zero nobody is looked for.
var next_wait = -1.0
var next_from = -1
func seek_next():
 if not auto_next or sim == null or sim.active >= sim.humans: return
 next_wait = 0.3
 if actor: next_from = actor.at
 elif chosen >= 0: next_from = chosen
var in_hand = -1
var in_hand_idle = false
## Looks every frame whether the unit in hand has just been given something to do, and takes up the next one once the walk or
## the fight is over and no window or choice stands open.
func keep_going(delta):
 if sim == null or mode not in ["play", "solar", "galaxy", "cosmos"]:
  next_wait = -1.0
  return
 if mode == "play" and actor:
  var idle = waits(actor)
  if in_hand == actor.uid and in_hand_idle and not idle: seek_next()
  in_hand = actor.uid
  in_hand_idle = idle
 elif mode == "play": in_hand = -1
 if next_wait < 0.0: return
 if not auto_next or settle != null or actor and in_hand_idle: 
  next_wait = -1.0
  return
 if modal != "" or cine or aiming or fleet_aim or doom_aim or dropping or off_turn != null or is_instance_valid(megawork) or is_instance_valid(space_view().film) or not fights_over(): return
 next_wait -= delta
 if next_wait >= 0.0: return
 next_wait = -1.0
 if mode == "play":
  var rest = idle_units()
  if rest.is_empty():
   if actor: select(-1, false)
   return rebuild()
  # The nearest one to where the last one stood, so that the camera travels as little as it can.
  if next_from >= 0: rest.sort_custom(func(a, b): return sim.world.near(a.at, next_from) < sim.world.near(b.at, next_from))
  focus_unit(rest[0])
 elif idle_fleets(): next_fleet()
## Whether every walk and every fight on the ground has been played to its end.
func fights_over(): return mode != "play" or g.troops == null or not g.troops.under_way()

func focus_unit(u):
 renaming=-1
 select(u.at, false)
 settle = null
 actor = u
 g.focus(u.at)
 modal = ""
 rebuild()

func focus_city(c):
 city_tab = "Production"
 select(c.at, false)
 actor = null
 settle = c
 g.focus(c.at)
 modal = ""
 rebuild()

var lens_open=false
## Where the menus and color keys of the small map stand: above it, or to its right while a city or the research list
## fills that place. The second is how far down they reach.
func beside():
 if actor: return 18
 return 366 if settle or study_open else 18
func foot():
 if beside() == 18: return 746 if mini_shut else 620
 return 644 if actor else 792

func lens_menu():
 var h=LENSES.size()*31+10
 var d=ui.panel(hud,beside(),foot()-h,256,h,ui.INK,ui.GOLD)
 for j in LENSES.size():
  ui.btn(d,LENSES[j],6,6+j*31,244,28,pick_lens.bind(j),3 if j==g.lens else 0,"",15)

func pick_lens(j):
 g.lens=j
 lens_open=false
 update_map(true)

func change_lens():
 if mode in ["solar", "galaxy", "cosmos", "surface"]: return RealmUI.Lens.next(self)
 g.lens = (g.lens + 1) % LENSES.size()
 update_map(true)

func turns_left(remaining, per_turn):
 if per_turn <= 0.0: return "Estimating"
 var n = max(1, ceili(float(remaining) / per_turn))
 return str(n) + (" turn" if n == 1 else " turns")

## HUD buttons and counters appear only once the system behind them is part of the game.
func unlocked(k):
 var p = sim.p
 match k:
  "Culture":return sim.has("Language")
  "Religion": return sim.has("Ritual") or p.faith != ""
  "Gold": return sim.has("Currency")
  "Economy": return sim.has("Currency") or sim.has("Trade")
  "Government":return p.gov!="" or sim.GOVS.keys().any(func(k):return sim.has(sim.GOVS[k][0]))
  "Diplomacy": return not sim.asks(p.id).is_empty() or sim.posts.any(func(q): return q.at in p.seen) or sim.players.any(func(o): return o.id != p.id and sim.towns(o.id).any(func(c): return c.at in p.seen))
  "Space": return sim.Projects.stargazing(p)
 return true

## Discoveries that could be learned this turn.
func ready_techs():
 var out = []
 # Whoever has a book open need not be asked what to read next.
 if sim.p.target not in sim.p.tech and sim.lore.begun(sim.p, sim.p.target): return out
 var ctx = sim.lore.context(sim, sim.p)
 for name in sim.lore.order:
  if name in sim.p.tech or not sim.lore.nodes[name].needs.all(func(x): return x in sim.p.tech): continue
  if sim.lore.status(sim, sim.p, name, ctx)[0]: out.append(name)
 return out

const Study = preload("res://src/ui/study.gd")
var study_open = false
var study_scroll = 0
func research_box(ready): Study.box(self, ready)

## The date, age, turn and hour share one block with the turn button. A click anywhere on it goes on.
var realm_key = ""
var realm_sum = []
## The same city by city, and the hover boxes made from it when somebody points.
var realm_from = []
var realm_told = {}
## The figures that belong to the whole realm, grouped and spread evenly. Goods live in each city's own stores.
const Figures = preload("res://src/ui/figures.gd")
func realm_bar(bar):
 var p = sim.p
 var mine = sim.towns(p.id)
 var key = str([sim.turn, p.id, mode, mine.size(), p.tech.size(), p.gov, p.policies.size(), mine.map(func(c): return [c.pop, c.built.size(), c.focus, c.locked.size()]), sim.population(p.id)])
 if key != realm_key:
  realm_key = key
  realm_sum = [0, 0, 0, 0, 0, 0, 0, 0]
  realm_told = {}
  realm_from = []
  for c in mine:
   var v = sim.income(c)
   realm_from.append([c, v])
   realm_sum[0] += v[3]
   realm_sum[1] += v[2]
   realm_sum[3] += sim.city_influence(c, v)
  realm_sum[0] += sim.Money.flow(sim, p)
  realm_sum[0] -= sim.Economy.Bank.due(p, realm_sum[0])
  realm_sum[1] = sim.science()
  realm_sum[7] = culture_share()
  if p.faith:
   realm_sum[2] = sim.cities.filter(func(c): return c.faith.get(p.id, 0) * 2 >= maxi(1, c.pop)).size()
   realm_sum[4] = sim.cities.reduce(func(n, c): return n + int(c.faith.get(p.id, 0)), 0)
  if sim.statecraft.congress_open(sim):
   realm_sum[5] = sim.statecraft.votes_of(sim, p.id)
   realm_sum[6] = sim.statecraft.total_votes(sim)
 var coin = sim.Money.issued(p)
 var rows = []
 if sim.has("Currency"): rows.append(["Gold", p.coin.name if coin else "Gold", (p.coin.sign if coin else "") + big(p.stock.Gold), "%+d" % realm_sum[0], "%s   ·   %+d a turn%s" % [sim.Money.sum(p, p.stock.Gold), realm_sum[0], "\nExchange rate %.2f" % p.coin.rate if coin else "\nGold is the one thing every city shares"], ""])
 var goal = Study.goal(sim)
 rows.append(["Knowledge", "Science", "%+d" % roundi(realm_sum[1]), "", "Science %+d a turn   ·   one for every resident, and more from libraries, schools, specialists and trade%s" % [roundi(realm_sum[1]), "
%s learned in %d turns" % [goal, sim.lore.turns(sim, p, goal)] if goal else "
Nothing is being researched"], "Knowledge"])
 if unlocked("Culture"): rows.append(["Culture", "Your culture", culture_words(realm_sum[7]), "", "%s of all residents in the world follow your culture. Influence %d a turn from every city, %+d%% against the average people. It wins residents over to your culture
+%d%% and the lead in most settlements bring a cultural victory" % [culture_words(realm_sum[7]), roundi(realm_sum[3]), sim.influence_lead(p), sim.Life.DATA.influence_lead], ""])
 # The other roads to victory, each from the turn it opens.
 if unlocked("Religion"): rows.append(["Religion", "Followers", big(realm_sum[4]), "", ("%s leads in %d of the world's settlements, and %d residents follow it. Faith wins once it leads in most settlements of several peoples" % [p.faith, realm_sum[2], realm_sum[4]]) if p.faith else "Nobody follows a faith of yours yet. A great prophet founds one", ""])
 if sim.statecraft.congress_open(sim): rows.append(["Diplomacy", "Votes", str(realm_sum[5]), "", "%d of %d votes in the %s, your own and those of the city states you protect. More than half in a world election wins the game" % [realm_sum[5], realm_sum[6], sim.statecraft.title(sim).to_lower()], ""])
 if sim.has("Stone Tools"):
  var arms = roundi(sim.might(p.id))
  rows.append(["Military", "Strength", big(arms), "", "Army strength %d   ·   what all your troops together bring to a fight. Domination takes the capitals of your rivals" % arms, ""])
 # What a settlement beyond the planet makes and uses stands in its own panel, and the bar keeps to the whole people.
 var step = minf(872.0 / rows.size(), 170.0)
 for i in rows.size():
  var r = rows[i]
  # Figures to read, not buttons.
  var cell = ui.put(bar, Control.new(), 224 + i * step, 4, step - 8, 46)
  cell.mouse_filter = Control.MOUSE_FILTER_STOP
  cell.tooltip_text = r[4]
  cell.name = "Realm" + r[0]
  cell.set_meta("card", func():
   if not realm_told.has(r[0]): realm_told[r[0]] = Figures.card(self, r[0], realm_sum, realm_from)
   return realm_told[r[0]])
  # With many figures side by side each keeps to its number, and only the store of gold still tells what a turn adds.
  var tight = step < 110.0
  var wide = minf(step - 8, 150)
  var left = (step - 8 - wide) / 2.0
  var px = 20 if tight else 26
  # Each wears the colour of the victory it leads to: gold, blue, violet, white, green and red.
  ui.icon(cell, r[0], left, 13 if tight else 10, px, ui.ROADS.get(r[0], ui.GOLD))
  ui.fit(ui.txt(cell, r[2] + ("  " + r[3] if r[3] and not tight else ""), left + px + 6, 3, wide - px - 6, 24, 16, ui.PALE), wide - px - 7)
  ui.fit(ui.txt(cell, r[3] if tight and r[3] and r[3][0] in "+-" else r[1], left + px + 6, 24, wide - px - 6, 17, 11, ui.MUTED), wide - px - 7)

## The share of the world's residents who follow your culture, in percent.
func culture_share():
 var all = 0.0
 var mine = 0.0
 for c in sim.cities:
  all += c.pop
  mine += minf(c.pop, c.culture.get(sim.p.id, 0))
 return 100.0 * mine / all if all > 0.0 else 0.0
func culture_words(n): return "%d%%" % roundi(n) if n >= 10.0 or n == 0.0 else "%.1f%%" % n

func big(n): return str(int(n)) if absi(int(n)) < 10000 else "%.1fk" % (n / 1000.0)

## Every ruler you have met, as the emblem of their people in a row at the top right. A red mark means they want something.
## Where the row of systems on the left ends.
var row_end = 640.0
var ruler_at = 0
func leader_row():
 var ids = sim.players.filter(func(f): return f.id != sim.active and not f.has("dormant") and sim.towns(f.id) and sim.met(sim.p, f)).map(func(f): return f.id)
 # Peoples of other stars stand in the same row once you have met them.
 for name in sim.Starfolk.ours(sim, "stellar"): if sim.Starfolk.row(sim, name).kind == "empire" and sim.Starfolk.known(sim, sim.p, name): ids.append(sim.Starfolk.id_of(sim, name))
 if ids.is_empty(): return
 # As large as the squares of the systems across from them. A few too many and they draw in a little; more than
 # that and the row slides, by the wheel, by a drag or by the arrows at its ends.
 var room = 1422.0 - row_end - 16.0
 var px = clampf(room / ids.size() - 4.0, 38.0, 48.0)
 var high = px - 2.0
 var onto = hud
 var x = 1422 - ids.size() * (px + 4) + 4
 var top = 61
 if ids.size() * (px + 4) - 4 > room + 1.0:
  # Whoever wants something, is at war with you or stands by you comes first.
  var weight = func(id): return 0 if ask_of(id) or sim.offers.any(func(o): return o.to == sim.active and o.from == id) else (1 if id < sim.players.size() and treaty_with(id, false) in ["At war", "Allied"] else 2)
  var ranks = {}
  for id in ids: ranks[id] = weight.call(id) * 1000 + ids.find(id)
  ids.sort_custom(func(a, b): return ranks[a] < ranks[b])
  var holds = int((room - 52.0) / (px + 4))
  var wide = holds * (px + 4) - 4
  var left = 1422 - 26 - wide
  onto = ui.strip(hud, left, 53, wide, high + 26, ids.size() * (px + 4) - 4)
  var slide = onto.get_parent()
  slide.name = "Rulers"
  slide.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
  var bar = slide.get_h_scroll_bar()
  var last = int(ids.size() * (px + 4) - 4 - wide)
  ruler_at = clampi(ruler_at, 0, last)
  slide.set_deferred("scroll_horizontal", ruler_at)
  var ends = []
  for way in [-1, 1]: ends.append(ui.glyph(hud, "Next", left - 26 if way < 0 else 1422 - 22, 61, 22, high, func(): slide.scroll_horizontal = clampi(ruler_at + way * int(3 * (px + 4)), 0, last), "Earlier rulers" if way < 0 else "More rulers   ·   %d met" % ids.size(), 0, 15))
  for n in ends[0].get_children(): if n is Control and n.size.x > 0.0:
   n.pivot_offset = n.size / 2.0
   n.scale.x = -1.0
  var fade = func():
   ends[0].modulate.a = 1.0 if ruler_at > 0 else 0.35
   ends[1].modulate.a = 1.0 if ruler_at < last else 0.35
  fade.call()
  bar.value_changed.connect(func(v):
   if not slide.is_inside_tree() or slide.is_queued_for_deletion(): return
   ruler_at = int(v)
   fade.call())
  x = 0
  top = 8
 for id in ids:
  var far = sim.Starfolk.called(sim, id)
  var e = sim.Starfolk.row(sim, far) if far else null
  var row = [far, e.leader, "", "", "", "", "", e.color] if e else sim.CIVS[sim.players[id].civ]
  var state = ("At war" if sim.Starfolk.at_war(sim, sim.p, far) else "Met") if e else treaty_with(id, sim.players[id].get("overlord", -1) == sim.p.id)
  var main = Color(row[7]) if e else Arms.main(sim, id)
  var b = ui.arms(onto, "Star" if e else "../civilizations/" + row[6], main, Color(row[7]).darkened(0.65) if e else Arms.second(sim, id), x, top, px, high, audience_for.bind(id), "%s of %s   ·   %s%s" % [row[1], row[0], state, "" if e else "   ·   relations %+d" % sim.p.opinion[id]])
  b.name = "Ruler%d" % id
  if state in ["At war", "Allied"]: ui.block(b, 5, high - 5, px - 10, 3, Color("e2574c") if state == "At war" else Color("67d87a"))
  if ask_of(id) or sim.offers.any(func(o): return o.to == sim.active and o.from == id): ui.alert(onto, x + px - (3 if onto == hud else 9), top + 4, true)
  x += px + 4

func turn_dock(todo, label):
 var hint = "Space or Enter" + ("   ·   Shift+Enter ends the turn now" if todo else "")
 var b = ui.btn(hud, label, 1186, 722, 182 if todo else 236, 70, act_next, 1, hint, 25 if not todo else (17 if label.length() < 16 else 15), true)
 if todo: ui.glyph(hud, "Skip", 1372, 722, 50, 70, skip_todo.bind(todo[0]), "Skip   ·   " + todo[0][0].to_lower(), 0, 24)
 if not todo: ui.icon(b, "Next", 194, 20, 30, ui.DARK)

## The bar along the top: your people, the state of the realm in a few well spaced figures, then the
## date and the menu. The systems stand in a row of their own below it.
## The Space button lets down the four maps to choose from.
var views_open = false
func toggle_views():
 views_open = not views_open
 rebuild()

func top_bar():
 var p = sim.p
 var bar = ui.panel(hud, 0, 0, 1440, 54, ui.INK, ui.LINE, 0)
 ui.arms(bar, "../civilizations/" + sim.CIVS[p.civ][6], Arms.main(sim, p.id), Arms.second(sim, p.id), 6, 4, 48, 46, open.bind("Self"), "%s   ·   %s Age   ·   your leader and civilization" % [sim.label(p.id), sim.AGES[p.age]])
 ui.fit(ui.txt(bar, sim.CIVS[p.civ][1], 62, 5, 142, 24, 17, ui.PALE, true), 142)
 ui.fit(ui.txt(bar, sim.CIVS[p.civ][0], 62, 28, 142, 20, 13, ui.apart(sim.hue(p), Color("124a4e"))), 142)
 ui.block(bar, 212, 11, 1, 32, Color(ui.LINE, 0.8))
 var shown = SYSTEMS.filter(unlocked)
 if mode in ["solar", "galaxy", "cosmos", "surface"] and "Space" not in shown: shown.append("Space")
 shown.append("Legends")
 shown.append("Victory")
 var tips = {"Economy": "Economy   ·   %s, prices, the bank and what may go wrong" % sim.Economy.STAGES[sim.Economy.stage(sim, p)][0].to_lower(), "Environment": "Environment   ·   %s, carbon and disasters" % (sim.Climate.Epochs.ICE_AGE[0].to_lower() if sim.Climate.Epochs.icy(sim) else sim.Climate.Epochs.spell(sim)[0].to_lower() if sim.Climate.Epochs.spell(sim) else "climate"), "Legends": "Great people and the museum"}
 var x = 18
 for k in shown:
  ui.square(hud, k, k, x, 61, 48, 46, toggle_views if k == "Space" else open.bind("Chronicle" if k == "Victory" else k), tips.get(k, k), 27)
  if k == "Space" and views_open: RealmUI.views(self, x)
  if news(k): ui.alert(hud, x + 45, 65, k == "Diplomacy" and not sim.asks(sim.active).is_empty())
  var kept = p.people.size() if k == "Legends" else 0
  if kept: ui.txt(hud, str(kept), x + 26, 86, 20, 20, 12, ui.PALE, false, 2)
  x += 52
 row_end = x
 realm_bar(bar)
 # A fine line parts the stockpile from the date.
 ui.block(bar, 1104, 11, 1, 32, Color(ui.LINE, 0.8))
 var phase = Almanac.moon(sim.turn)
 var local = Almanac.season(sim.turn, sim.world.tiles[p.home].p.y)
 var clock = ui.put(bar, Control.new(), 1116, 4, 262, 46)
 clock.name = "Clock"
 clock.mouse_filter = Control.MOUSE_FILTER_STOP
 # The season as the capital feels it, and what its fields give in it.
 var felt = sim.Seasons.season_words(sim, sim.capital(p.id)).split("   ·   ") if sim.capital(p.id) else []
 clock.tooltip_text = "%s\nAge\t%s\nTurn\t%d\nSeason\t%s  ·  one moon cycle, 8 turns%s\nMoon\t%s  ·  %d of 8\nYear\t%d  ·  32 turns" % [sim.date(), sim.AGES[p.age], sim.turn, felt[0] if felt.size() > 1 else SEASONS[local], "\nHarvest\t" + felt[1].left(1).to_upper() + felt[1].substr(1) if felt.size() > 1 else "", Almanac.eclipse(sim.turn, sim.world.world_seed) if Almanac.eclipse(sim.turn, sim.world.world_seed) else Almanac.MOONS[phase], Almanac.season_turn(sim.turn) + 1, Almanac.year(sim.turn)]
 var moon = ui.put(clock, Control.new(), 2, 3, 40, 40)
 moon.mouse_filter = Control.MOUSE_FILTER_IGNORE
 moon.draw.connect(func():
  moon.draw_circle(Vector2(20, 20), 15, ui.BLUE)
  for y in range(-14, 15):
   var w = sqrt(225.0 - y * y) * (1 if phase <= 4 else -1)
   moon.draw_line(Vector2(20 + w * cos(phase * PI / 4.0), 20 + y), Vector2(20 + w, 20 + y), Color("fff1ce"), 1.1)
  moon.draw_arc(Vector2(20, 20), 15, 0, TAU, 48, ui.MUTED, 1.0, true))
 for e in [[sim.date(), 46, 0, 130, 17, ui.PALE, true, 0], ["Turn %d" % sim.turn, 176, 1, 82, 15, ui.GOLD, false, 2], ["%s Age  ·  %s  ·  Day %d  ·  %s" % [sim.AGES[p.age], SEASONS[local], Almanac.day(sim.turn) + 1, Almanac.HOURS[Almanac.hour(sim.turn)]], 46, 24, 214, 12, ui.SEA, false, 0]]:
  ui.fit(ui.txt(clock, e[0], e[1], e[2], e[3], 22, e[4], e[5], e[6], e[7]), e[3]).mouse_filter = Control.MOUSE_FILTER_IGNORE
 ui.glyph(bar, "Menu", 1386, 4, 48, 46, open.bind("Menu"), "Game menu   ·   Esc", 0, 26)

## What has happened in a system that its people should look at. Shown as a red mark on its button.
var rival_near = {}
## The court may move for free, and there is more than one city to choose from.
func capital_waits(): return sim.p.get("choose_capital", false) and sim.capital_free() and sim.towns(sim.active).size() > 1
func news(k):
 var p = sim.p
 match k:
  "Diplomacy": return not sim.asks(sim.active).is_empty() or sim.posts.any(func(q): return sim.Clans.waiting(q, sim.active) and sim.Clans.found(sim, p, q))
  "Knowledge": return not p.target or p.target in p.tech or not ready_techs().is_empty()
  "Government":
   if capital_waits(): return true
   if not p.gov: return sim.GOVS.keys().any(func(g): return sim.has(sim.GOVS[g][0]))
   return not new_govs().is_empty() or (sim.policy_window() and p.policies.size() < sim.policy_slots(p) and sim.POLICIES.keys().any(func(q): return q not in p.policies and sim.policy_open(q)))
  "Culture": return sim.has("Language") and sim.trad_due(p) >= 0
  "Economy": return sim.Money.ready(sim, p) or sim.Ledger.ready(sim, p) or not p.get("crisis", {}).is_empty() or sim.Economy.Bank.full(sim, p) or p.get("strain", 0) > 0
  "Religion": return Faiths.prophet(sim, p) != "" and not Faiths.closed(sim, p)
  "Museum": return not p.works.is_empty() and sim.towns(p.id).any(func(c): return p.works.any(func(w): return sim.Treasures.fits(c, w)))
  "Environment": return sim.world.tiles.any(func(t): return t.owner == p.id and t.has("sinking"))
  "Legends": return news("Museum") or not p.people.is_empty() or not p.get("claims", []).is_empty()
  "Victory":
   var key = "%d:%d" % [sim.turn, sim.active]
   if not rival_near.has(key): rival_near = {key: sim.players.any(func(f): return f.id != p.id and not f.has("dormant") and sim.towns(f.id).size() > 0 and sim.standings(f).any(func(row): return row[1] >= 0.8 and row[1] < 1.0))}
   return rival_near[key]
 return false

## Loose buttons along the top: your people first, then each system. The menu keeps the right corner.
## The small map with its lens and its options. It stays on the page while the world is only watched.
func mini_panel():
 var m = ui.panel(hud, 18, 628 if not mini_shut else 754, 256, 164 if not mini_shut else 38, ui.INK, ui.LINE)
 var picker=ui.btn(m,"",6,3,150,30,func():lens_open=not lens_open;map_opts=false;rebuild(),3 if lens_open else 2,"Choose a map lens   ·   L for the next one",16)
 ui.txt(picker,"Settling" if actor and actor.owner==sim.active and actor.kind in atlas.SETTLERS else LENSES[g.lens],10,1,108,28,16,ui.TEXT)
 picker.draw.connect(func():picker.draw_polyline([Vector2(126,18),Vector2(132,12),Vector2(138,18)] if not lens_open else [Vector2(126,12),Vector2(132,18),Vector2(138,12)],ui.GOLD,2.,true))
 ui.glyph(m,"Options",164,2,39,32,func():map_opts=not map_opts;lens_open=false;rebuild(),"Map options",3 if map_opts else 2,20)
 ui.glyph(m, "Atlas", 209, 2, 39, 32, func(): mini_shut = not mini_shut; rebuild(), "Collapse or expand the minimap", 2, 21)
 if not mini_shut:
  var mini = ui.put(m, Mini.new(), 10, 38, 236, 118, true)
  mini.atlas = atlas
  mini.clip_contents = true
  zoomers(m, mini, 217, 41)
  ui.glyph(m, "Expand", 13, 128, 26, 24, open.bind("Map"), "Open the large map   ·   M", 2, 16)
  ui.glyph(m, "Target", 217, 128, 26, 24, func(): point_at(home()), "Center on your capital   ·   H", 0, 18)
 if map_opts: map_options()
 if lens_open:lens_menu()

## Two small buttons on a map, for those who have no wheel.
func zoomers(m, map, x, y, side = 24):
 for e in [["+", 1.5, "Draw the map in   ·   or turn the wheel over it"], ["−", 1.0 / 1.5, "Draw the map out"]]:
  var b = ui.btn(m, e[0], x, y, 26, side, func(): if is_instance_valid(map): map.zoom(e[1]), 0, e[2], 18)
  b.name = "Zoom" + ("In" if e[1] > 1.0 else "Out")
  y += side + 1

func heads_up():
 var p = sim.p
 top_bar()
 leader_row()
 atlas.swap_marks.clear()
 if settle and actor == null and settle.owner == sim.active and placing == "" and not shaping and not aiming and seating == null and city_tab == "Population":
  var near = sim.swap_choices(settle)
  for i in near: atlas.swap_marks[i] = near[i].name
 atlas.land_marks.clear()
 atlas.site_marks.clear()
 atlas.site_notes.clear()
 atlas.site_dim.clear()
 atlas.placing = placing
 atlas.people_marks = settle if settle and city_tab == "Population" and actor == null else null
 atlas.route_marks.clear()
 atlas.strike_marks = [[], []]
 atlas.aim = null
 atlas.strike_from = -1
 g.glow(-1)
 if settle and actor == null and settle.owner == sim.active:
  var grow = sim.border_choices(settle)
  if grow: g.glow(grow[0])
 if aiming and aiming != "move" and (actor or settle):
  var spots = {}
  for i in aim_spots(): spots[i] = true
  atlas.aim = {"from": sim.Strike.platform(sim, actor).get("at", actor.at) if aiming == "strike" else (actor.at if actor else settle.at), "spots": spots, "mode": aiming, "plane": actor != null and sim.UNITS[actor.kind][7] == "Air"}
 if settle and actor == null and settle.owner == sim.active:
  atlas.strike_marks[0] = sim.bombard_targets(settle)
  atlas.strike_from = settle.at
 if actor and actor.owner == sim.active and not sim.Strike.flies(sim, actor):
  if sim.p.war and sim.UNITS[actor.kind][3] > 0: atlas.strike_marks[0] = (sim.cities + sim.units + sim.posts).map(func(v): return v.at).filter(func(i): return sim.prey(actor, i) != null)
  if sim.UNITS[actor.kind][3] > 1: atlas.strike_from = actor.at
 atlas.dig_marks = sim.Treasures.sites(sim, p) if actor and actor.kind == "Archeologist" and actor.owner == sim.active else []
 if can_route():
  for t in sim.Trade.targets(sim, actor): atlas.route_marks[t.at] = t
 if shaping and settle and actor == null:
  var under = sim.Terraform.cover(sim, sim.p, shaped_place())
  for i in under: if sim.region_check(shaped_place(), shaping[0], shaping[1], i, sim.world) == "": atlas.site_marks[i] = RealmUI.named(shaping[0], shaping[1], true)
 elif placing == "City centre" and settle:
  for i in sim.Works.core_tiles(sim, settle): atlas.site_marks[i] = placing
 elif placing in sim.Works.INFRA and settle:
  for i in sim.improve_sites(settle, placing): if sim.world.tiles[i].get("broken", "") != placing: atlas.site_marks[i] = placing
  # What the ground holds, or what sky and water give, at each place it could stand.
  for i in atlas.site_marks:
   var told = sim.Works.tells(sim, i, placing)
   if not told: continue
   atlas.site_notes[i] = told[0]
   atlas.site_dim[i] = not told[1]
  if sim.Highways.link(placing): for i in atlas.site_marks:
   var tiles = sim.Highways.missing(sim, settle, placing, i).size()
   atlas.site_notes[i] = "%s   ·   %d tile%s   ·   %s" % [sim.city_at(i).name if sim.city_at(i) and placing not in sim.Highways.Dykes.KINDS else "The river", tiles, "" if tiles == 1 else "s", turns_left(sim.city_cost(settle, "%s@%d" % [placing, i]), max(1, sim.income(settle)[1]))]
 elif placing and settle:
  var spots = sim.Works.wonder_sites(sim, settle, placing) if placing in sim.WONDERS else sim.Works.building_sites(sim, settle, placing)
  for i in spots: atlas.site_marks[i] = placing
  # Buildings that gain from a tile of their own can also stand in the center.
  if placing in sim.Works.PAIRS and placing not in sim.Works.TIED and placing not in sim.WONDERS: atlas.site_marks[settle.at] = placing
 atlas.mover = actor if actor and actor.owner == sim.active else null
 preload("res://src/ui/notes.gd").show(self)
 research_box(ready_techs())
 atlas.trade_city = settle if settle and city_tab == "Trade" and actor == null else null
 var legends = {8: [["f0c464", "Your settlements"], ["67d8c4", "Trading partners"], ["e07060", "Under sanctions"], ["4a5560", "No trade"]], 9: [["e04a3a", "At war"], ["67d87a", "Allies"], ["5fb6ff", "Your vassals"], ["c8d86a", "Treaty partners"], ["b0a080", "At peace"], ["8a8a8a", "Free peoples"]], 5: [["3a2a5a", "Small"], ["ffd27a", "Sixteen or more residents"]], 6: [["f0e6c8", "Leading culture, fainter when mixed"]], 7: [["f0e6c8", "Leading faith, grey without one"]], 10: [["67d87a", "Clean"], ["8a3a2a", "Heavily polluted"], ["e0a040", "Deposits nearly exhausted"], ["5fb6ff", "Low coast the sea may take"], ["ff5fa8", "Flooding within turns"], ["2a6ab8", "Under the sea"]]}
 # What the colors mean gives way to a menu opened from the small map.
 var keyed = not map_opts and not lens_open
 if keyed and legends.has(g.lens) and not (actor and actor.kind in atlas.SETTLERS):
  var rows = legends[g.lens]
  var leg = ui.panel(hud, beside(), foot() - rows.size() * 24 - 12, 256, rows.size() * 24 + 12, ui.INK, ui.LINE)
  for j in rows.size():
   var dot = ui.put(leg, ColorRect.new(), 12, 10 + j * 24, 14, 14)
   dot.color = Color(rows[j][0])
   ui.txt(leg, rows[j][1], 34, 4 + j * 24, 214, 24, 13, ui.TEXT)
 if keyed and (g.lens == atlas.SETTLING or actor and actor.owner == sim.active and actor.kind in atlas.SETTLERS):
  var rows = [["best", "Recommended"], ["water", "Fresh water"], ["dry", "Can settle, no fresh water"], ["far", "Too far from the capital"], ["no", "Cannot settle"]]
  var leg = ui.panel(hud, beside(), foot() - rows.size() * 24 - 36, 256, rows.size() * 24 + 36, ui.INK, ui.LINE)
  leg.name = "SettleKey"
  for j in rows.size():
   ui.put(leg, ColorRect.new(), 12, 10 + j * 24, 14, 14).color = atlas.GROUND[rows[j][0]]
   ui.txt(leg, rows[j][1], 34, 4 + j * 24, 214, 24, 13, ui.TEXT)
  ui.txt(leg, "−24%", 6, 4 + rows.size() * 24, 30, 24, 12, Color("ffd9c2"))
  ui.txt(leg, "Loyalty lost to distance", 38, 4 + rows.size() * 24, 212, 24, 13, ui.TEXT)
 elif keyed and g.lens == 4:
  var keys = g.HAZARD_COLORS.keys()
  var leg = ui.panel(hud, beside(), foot() - keys.size() * 24 - 12, 256, keys.size() * 24 + 12, ui.INK, ui.LINE)
  var exposed = sim.hazards.summary(sim, p.id)
  for j in keys.size():
   var k = keys[j]
   var dot = ui.put(leg, ColorRect.new(), 12, 10 + j * 24, 14, 14)
   dot.color = g.HAZARD_COLORS[k]
   ui.txt(leg, k + ("   ·   %d settlements" % exposed[k] if exposed.has(k) else ""), 34, 4 + j * 24, 214, 24, 14, ui.TEXT)
 mini_panel()
 Tales.box(self)
 if debug_on: debug_panel()
 if seating != null: seat_marks()
 var todo = pending()
 var label = todo[0][0] if todo else "End Turn"
 if seating == null: turn_dock(todo, label)
 if net.active():
  ui.btn(hud,"Chat",1186,676,236,40,func():chat_open=not chat_open;rebuild(),3 if chat_open else 0,"Talk with the other players")
  if chat_open: chat_box(hud, 596, 390)
 atlas.guiding = actor != null
 atlas.cloud = weather_on
 if actor: preload("res://src/ui/unit.gd").show(self)
 elif settle: preload("res://src/ui/city.gd").show(self)
 for mark in hud.get_children(): if mark.has_meta("alert"): mark.move_to_front()

## The opening's next step, until the people has three settlements, a government and a tradition.
func goal(p):
 var towns = sim.towns(p.id)
 if not sim.has("Fire"):return "Explore with your hunters while your people learn Stone Tools and Fire."
 if not towns: return "Select your hunters and found a camp. It lasts %d turns." % sim.camp_life(p)
 if not towns[0].job and not towns[0].built: return "Open your settlement and choose what to make."
 if sim.has("Language") and sim.trad_due(p) >= 0: return "Choose a tradition in Culture."
 if not sim.has("Agriculture"): return "Camp near forest and hills, and learn your way to Agriculture: a farm makes a camp a village."
 if towns.all(sim.nomadic): return "Build a farm at your camp: it becomes a village for good."
 if towns.size() < 2: return "Train a Settler and found a second settlement."
 if unlocked("Government") and not p.gov:return "Choose a government."
 if towns.size() < 3: return "Spread out: three settlements steady the early game."
 if sim.turn < 40 and not sim.has("Writing"): return "Writing opens Libraries. Keep growing."
 return ""

var renaming=-1
var confirming=-1
func name_unit(text,u):
 text=text.strip_edges()
 if text and text!=u.kind:u.name=text
 else:u.erase("name")
 renaming=-1
 rebuild()

func name_city(text, c):
 text = text.strip_edges().left(18)
 if text: c.name = text
 renaming = -1
 rebuild()

func escort_unit():
 var msg = sim.Trade.escort(sim, actor)
 toast(msg if msg else ("It travels with the merchant from now on" if actor.has("escort") else "The escort has ended"))
 if not msg:
  sfx("select")
  let_go()
 rebuild()
func link_unit():
 var msg = sim.Siege.link(sim, actor)
 toast(msg if msg else ("Linked. They move together" if actor.has("link") else "Unlinked"))
 if not msg:
  sfx("select")
  let_go()
 rebuild()

func delete_unit():
 if confirming!=actor.uid:
  confirming=actor.uid
  toast("Press again to disband "+sim.unit_name(actor))
  rebuild()
  return
 confirming=-1
 var msg=sim.disband(actor)
 if msg:toast(msg);return
 sfx("tentpeg")
 toast(sim.p.events[0])
 select(-1,false)
 update_map()

func strike_camp():
 var key=-10-settle.at
 if confirming!=key:
  confirming=key
  toast("Press again to disband %s. %s"%[settle.name,"Its people move to your other settlements." if sim.towns(settle.owner).size()>1 else "One band sets out, and anyone else moves to other peoples."])
  rebuild()
  return
 confirming=-1
 var msg=sim.disband_camp(settle)
 if msg:toast(msg);return
 sfx("tentpeg")
 toast(sim.p.events[0])
 select(-1,false)
 update_map(true)

func free_town():
 var key = -20 - settle.at
 if confirming != key:
  confirming = key
  toast("Press again to set %s free. You lose it, and it becomes a free city." % settle.name)
  rebuild()
  return
 confirming = -1
 var msg = sim.Loyalty.set_free(sim, settle)
 if msg: toast(msg); return
 sfx("gavel")
 toast(sim.p.events[0])
 select(-1, false)
 update_map(true)

func preach():
 var msg = sim.preach(actor)
 toast(msg if msg else sim.p.events[0])
 if msg == "":
  sfx("camp")
  if actor not in sim.units or not let_go(): select(chosen, false)
 update_map()

func harvest():
 var who = actor.uid
 var msg=sim.harvest(actor)
 if msg: toast(msg); return
 sfx("gather")
 toast(sim.p.events[0])
 let_go()
 update_map(true)
 g.troops.toil(who)

func tame():
 var msg = sim.Wildlife.tame(sim, actor)
 toast(msg if msg else sim.p.events[0])
 if not msg:
  sfx("gather")
  let_go()
 update_map(true)

func merge_cities():
 var msg = sim.Works.form_megalopolis(sim, settle)
 toast(msg if msg else sim.p.events[0])
 if msg: return
 sfx("dawn")
 update_map(true)
 rebuild()

func planet_city():
 var msg = sim.Works.form_planet_city(sim, settle)
 if msg: toast(msg); return
 sfx("dawn")
 update_map(true)
 rebuild()
 cinematic("Ecumenopolis", "One city now circles the world", "dawn")

## A megacity grows over the tile its ruler picks.
func widen_city():
 placing = "" if placing == "City centre" else "City centre"
 if placing: toast("Click a marked tile. The city centre will spread over it")
 rebuild()

## Choosing the tile where a wonder or sited building will stand.
var placing = ""
func sited(k): return rural(k) or k in sim.WONDERS or k in sim.Works.PAIRS and (k in sim.Works.TIED or not sim.Works.building_sites(sim, settle, k).is_empty())

var placing_only = false
func begin_site(k, only = false):
 shaping = []
 placing_only = only
 placing = "" if placing == k else k
 if placing and k in sim.Highways.Dykes.KINDS: toast("Click a river tile. Every tile of that river in your land gets a %s, for %d industry each" % [k.to_lower(), sim.item_cost(k)])
 elif placing and sim.Highways.link(k): toast("Click the city this %s should reach. Each tile takes %d industry" % [k.to_lower(), sim.item_cost(k)])
 elif placing: toast("Click a marked tile for the %s%s" % [sim.title(k).to_lower(), "   ·   " + sim.Works.demand(k) if k in sim.WONDERS else ""])
 rebuild()

func place_at(id):
 var k = placing
 if k == "City centre":
  placing = ""
  if id in sim.Works.core_tiles(sim, settle): sim.Works.urbanize(sim, settle, id)
  sim.work_cache.clear()
  sim.shifts.clear()
  sfx("dawn")
  update_map(true)
  return
 if rural(k):
  var name = "%s@%d" % [k, id]
  if buying():
   var why = sim.buy_check(settle, name)
   if why: toast(why); return
   sim.buy(settle, name)
   sfx("trade")
   placing = ""
   update_map(true)
   return
  if not sim.shortage(settle, name).is_empty(): toast("Not enough materials for another %s" % k.to_lower())
  elif not (sim.order_only(name, settle) if placing_only else sim.enqueue(name, settle)): toast("Already ordered there")
  else: sfx("select")
  if not Input.is_key_pressed(KEY_SHIFT) and not sim.shortage(settle, name).size():
   placing = ""
   # What was added with + leaves the list open for more.
   return ordered() if placing_only else rebuild()
  placing_only = false
  rebuild()
  return
 if not sim.set_site(settle, k, -1 if id == settle.at else id): return
 placing = ""
 if buying():
  var why = sim.buy_check(settle, k)
  if why: toast(why)
  elif sim.buy(settle, k): sfx("trade")
  update_map(true)
  return
 if placing_only: sim.order_only(k, settle)
 elif sim.can_queue(k, settle): sim.enqueue(k, settle)
 sfx("select")
 if placing_only: ordered()
 else: rebuild()

## The home world is cut afresh where its land has changed.
func redraw_land():
 var done = sim.society.changed
 if done.is_empty(): return
 if done.size() > 12 and g.streaming: g.renew(done)
 else: g.redraw_shores(done)
 done.clear()

func found():
 ui.trace.call("found city")
 var msg = sim.found(actor)
 redraw_land()
 if msg: toast(msg); return
 sfx("camp")
 sfx("tentpeg")
 focus_city(sim.city_at(chosen))
 update_map(true)

func promote(k):
 var msg = sim.Warfare.promote(sim, actor, k)
 if msg: toast(msg); return
 sfx("discover")
 toast("%s   ·   %s" % [k, sim.Gifts.say(sim.Gifts.Data.PROMOTIONS[k][1])])
 let_go()
 rebuild()

func blockade():
 var msg = sim.Intrigue.blockade(sim, actor)
 toast(msg if msg else (str(sim.p.events[0]) if actor.has("blockade") else "The route is open again"))
 if msg == "":
  sfx("step")
  let_go()
 update_map()

func rob():
 var msg = sim.Intrigue.rob(sim, actor)
 toast(msg if msg else str(sim.p.events[0]))
 if msg: return
 sfx("battle")
 let_go()
 update_map(true)

func hire(kind):
 var msg = sim.Intrigue.hire(sim, sim.p, kind, partner if partner < sim.players.size() else -1)
 toast(msg if msg else str(sim.p.events[0]))
 if msg: return
 sfx("trade")
 update_map(true)
 decided()

## Who will fight for gold, from a ruler's audience.
func companies():
 var I = sim.Intrigue
 var d = frame("Hired swords", 820, 470)
 ui.txt(d, "They fight for you and fly no flag, so they may strike any people's units, merchants and land without a declared war. They will not storm a city. The people they harm will know who paid, and it costs less regard after sanctions and a denouncement.", 40, 84, 740, 84, 16, ui.TEXT, false, 0, true)
 var says = {"Mercenaries": "The best foot soldiers your age can offer, mustered in your town nearest to them", "Pirates": "A ship and a crew with no scruples, for closing sea routes and robbing merchants"}
 for j in 2:
  var k = I.COMPANIES[j]
  var why = I.hire_check(sim, sim.p, k)
  var b = ui.panel(d, 40, 180 + j * 118, 740, 106, ui.BLUE, ui.LINE)
  ui.icon(b, "Military" if j == 0 else "Pillage", 18, 28, 48, ui.GOLD)
  var arm = I.soldier(sim, sim.p) if j == 0 else I.vessel(sim, sim.p)
  ui.txt(b, k + ("   ·   " + arm if arm else ""), 84, 14, 440, 32, 21, ui.PALE, true)
  ui.txt(b, says[k], 84, 48, 440, 48, 15, ui.TEXT, false, 0, true)
  ui.btn(b, "Hire   ·   %d gold" % I.price(sim, sim.p, k), 540, 30, 184, 46, hire.bind(k) if not why else Callable(), 1, why, 17)

func fortify_unit():
 hold_ground(sim.fortify(actor))

func guard_unit(): hold_ground(sim.stand_guard(actor))

## A unit that digs in has its orders, so it is let go.
func hold_ground(msg):
 if msg: toast(msg); return
 sfx("step")
 seek_next()
 select(-1, false)
 rebuild()

func combine():
 var msg = sim.merge(actor)
 if msg: toast(msg)
 else: let_go()
 update_map()

## Leave the planet. The unit goes on in the solar system view.
func orbit_unit():
 var u = actor
 var why = sim.Realms.orbit(sim, sim.p, u)
 if why: return toast(why)
 sfx("whoosh")
 select(-1, false)
 update_map(true)
 if u.hp <= 0:
  atlas.battle(u.at)
  return toast(str(sim.p.events[0]))
 toast(sim.unit_name(u) + " is in orbit" + ("   ·   " + str(sim.p.events[1]) if sim.p.events.size() > 1 and "lifted off" in str(sim.p.events[1]) else ""))
 open_solar()

func supply():
 if actor.supply!=-1:
  actor.supply=-1
  let_go()
 else:
  var msg=sim.establish(actor)
  toast(msg if msg else ("Supplied from %s"%sim.label_city(actor.supply) if sim.supply_wait(actor)==0 else "Supply from %s arrives in %d turn%s"%[sim.label_city(actor.supply),sim.supply_wait(actor),"" if sim.supply_wait(actor)==1 else "s"]))
  if not msg: let_go()
 rebuild()

var city_tab = "Production"
## Which kind of thing the production list shows: All, or one kind.
var prod_tab = "All"
## Production pays in industry over time, or at once in money while this is on.
var paying = false
## In a city that runs itself: whether the player is adding orders of their own.
var ordering = false
func buying(): return paying and settle != null and settle.owner == sim.active and city_tab == "Production" and sim.has("Currency")
var city_scroll = 0
## Which figures of the population tab are unfolded.
var folk_open = {"Population growth": true}
func keep_scroll(body):
 var sc = body.get_parent()
 sc.get_v_scroll_bar().value_changed.connect(func(x): city_scroll = x)
 (func(): sc.scroll_vertical = city_scroll).call_deferred()

const Emblems = preload("res://src/emblems.gd")

## Icon of a unit, building or wonder, tinted by what it is.
func emblem(parent, k, x, y, px, dim = false):
 if sim.title(k) not in Emblems.ICONS and sim.Works.INFRA.has(k): return ui.icon(parent, "Mine", x, y, px, ui.MUTED if dim else Color("b9e88c"))
 # Troops red, civilians teal, wonders gold, projects violet, work on the land green and buildings blue.
 var c = Color("ff9f85") if k in sim.UNITS and k not in sim.CIVIL else (ui.SEA if k in sim.UNITS else (Color("ffd98a") if k in sim.WONDERS else (Color("d3bcff") if k in sim.Projects.ROWS else (Color("b9e88c") if rural(k) else Color("bfe2ff")))))
 if dim: c = ui.MUTED
 return ui.icon(parent, Emblems.of(sim.title(k)), x, y, px, c)

func job_cost(k):
 return sim.item_cost(k)

func counsel(k):
 var say = sim.Warfare.COUNSEL.get(k, [])
 return "\nRaise it when: %s\nBeaten by: %s\n%s" % [say[0].left(1).to_lower() + say[0].substr(1), say[1].left(1).to_lower() + say[1].substr(1), say[2]] if say else ""

func production_groups(c):
 var arms = sim.Lines.ROWS.keys()
 var ranks = {}
 for r in arms: ranks[r] = []
 for k in sim.UNITS: if k not in sim.CIVIL and sim.allowed(k, c) and (buying() or not sim.Instead.for_hire(sim, k)): ranks[sim.Lines.of(sim, k)].append(k)
 for r in arms: ranks[r].sort_custom(func(a, b): return sim.UNITS[a][2] > sim.UNITS[b][2])
 var groups = [["Civilian units", []], ["Military units", []], ["Infrastructure   ·   on the land", []], ["Buildings", []], ["Wonders", []], ["Projects", []]]
 for k in sim.UNITS.keys() + sim.Works.INFRA.keys() + sim.BUILD.keys():
  if k in sim.UNITS and k not in sim.CIVIL or not (sim.allowed(k, c) or sim.short_handed(k, c)): continue
  if k in sim.Works.INFRA and k not in sim.BUILD:
   if sim.improve_sites(c, k): groups[2][1].append(k)
   continue
  groups[0 if k in sim.UNITS else (4 if k in sim.WONDERS else 3)][1].append(k)
 for k in sim.Projects.ROWS: if sim.allowed(k, c): groups[5][1].append(k)
 groups.remove_at(1)
 for j in arms.size(): groups.insert(1 + j, [arms[j], ranks[arms[j]]])
 # What lies broken comes first, at half its price.
 var broken = []
 for g in groups:
  for k in g[1].duplicate():
   if rural(k):
    var spots = sim.improve_sites(c, k)
    var fallen = spots.filter(func(i): return sim.world.tiles[i].get("broken", "") == k)
    if fallen: broken.append("%s@%d" % [k, fallen[0]])
    if fallen.size() == spots.size(): g[1].erase(k)
   elif sim.Instead.repairs(sim, c, k):
    g[1].erase(k)
    broken.append(k)
 if broken: groups.push_front(["Repairs   ·   half price", broken])
 return groups

## A repair of something on the land is an order of its own, for the place where it lies in ruins.
func rural(k): return k in sim.Works.INFRA and k not in sim.BUILD

func about(k):
 var text = ""
 if k in sim.UNITS:
  var as_ = sim.Instead.stand_in(sim, k, sim.p)
  var d = sim.UNITS[as_]
  text = "%s\nClass\t%s" % [k, sim.Warfare.arm(k) if sim.Warfare.arm(k) else d[7]]
  if d[2] > 0: text += "\nStrength\tpower %d   ·   range %d   ·   armor %d%%\nMovement\t%d tiles a turn" % [d[2], d[3], sim.Warfare.ARMS.get(as_, ["", 0])[1], d[4]]
  else: text += "\nMovement\t%d tiles a turn" % d[4]
  if d[2] > 0 and sim.Warfare.NOTES.has(sim.Warfare.arm(k)): text += "\nIn battle\t" + sim.Warfare.NOTES[sim.Warfare.arm(k)]
  if as_ != k: text += "\nComes as\t%s, under a name and colors of its own. For gold alone" % as_
  if sim.Gifts.Data.UNITS.has(k): text += "\n%s\t%s" % [sim.Gifts.title(sim.Gifts.Data.UNITS[k]), sim.Gifts.words("UNITS", k)]
  if sim.Siege.craft(k): text += "\nAgainst walls\t" + sim.Siege.craft(k)
  text += counsel(k)
 elif rural(k): text = "%s\nBonus\t%s" % [k, sim.RURAL[k][1]]
 elif k in sim.Projects.ROWS: text = "%s\nProject\t%s" % [k, sim.Projects.ROWS[k][2]]
 else: text = "%s\n%s\t%s" % [k, "Wonder" if k in sim.WONDERS else "Bonus", sim.about(k)]
 if k not in sim.UNITS and k not in sim.Projects.ROWS:
  var till = sim.until(k)
  if till[0]: text += "\nCan be begun\tUntil %s%s" % [till[0], "   ·   then the %s takes its place" % sim.title(till[1]).to_lower() if till[1] else ""]
 var bill = sim.bill_text(k)
 return text + "\nCosts\t%d industry%s" % [sim.item_cost(k), "   ·   %s, paid when it is ordered" % bill if bill else ""]

## Wonders a people knows how to build but whose ground this settlement lacks.
func groundless(c):
 return sim.WONDERS.filter(func(k): return not sim.wonders.has(k) and k not in c.built and sim.has(sim.BUILD[k][0]) and sim.Works.wonder_sites(sim, c, k).is_empty())

func purchase(k):
 if sited(k) and not sim.Instead.repairs(sim, settle, k):
  begin_site(k)
  return
 var why = sim.buy_check(settle, k)
 if why: toast(why); return
 if not sim.buy(settle, k): return
 sfx("trade")
 update_map(true)

func purchase_land(id):
 if not buying() or not sim.buy_land(settle, id): return
 sfx("trade")
 update_map(true)
 play_scenes(natural_scenes())

const Bearing = preload("res://src/bearing.gd")
const StewardUI = preload("res://src/ui/steward.gd")
func city_production(d, c, v):
 if sim.Siege.puppet(c) or c.has("razing") or c.has("fell"):
  ui.icon(d, "Pillage" if c.has("razing") else "Diplomacy", 140, 160, 60, ui.GOLD)
  ui.txt(d, "This city is being razed" if c.has("razing") else ("Its fate is not decided" if c.has("fell") else "A puppet state"), 14, 226, 312, 34, 21, ui.PALE, true, 1)
  ui.txt(d, "Residents leave and buildings come down each turn." if c.has("razing") else ("Decide what becomes of it." if c.has("fell") else "It chooses its own work, pays you half its income and votes with you in the council."), 24, 262, 292, 60, 15, ui.TEXT, false, 1, true)
  if c.has("razing"): ui.btn(d, "Put out the fires", 50, 330, 240, 42, (func(): sim.Siege.stop_razing(sim, c); rebuild()) if sim.Siege.usual(sim, c) != "raze" else Callable(), 1, {"annex": "Keep what is left. The city revolts for a while", "puppet": "Keep what is left as a puppet state", "raze": "Requires Government"}[sim.Siege.usual(sim, c)])
  elif c.has("fell"): ui.btn(d, "Decide", 50, 330, 240, 42, open.bind("Verdict"), 1)
  else:
   ui.btn(d, "Annex", 50, 330, 240, 42, (func(): sim.Siege.decide(sim, c, "annex"); update_map(true)) if sim.Siege.lacks(sim, c, "annex") == "" else Callable(), 1, "Rule it directly after a brief revolt" if sim.Siege.lacks(sim, c, "annex") == "" else "Requires Laws")
   ui.btn(d, "Raze", 50, 380, 240, 42, func(): sim.Siege.decide(sim, c, "raze"); update_map(true), 5, "Burn it down over several turns")
  return
 if sim.Stewards.run(c) and not buying() and not ordering: return StewardUI.show(self, d, c, v)
 var queue = c.get("queue", [])
 var rate = sim.city_means(c)
 var minted = sim.has("Currency")
 var cash = buying()
 var base = "%d residents × %d means = %d industry   ·   %+d bonus" % [c.pop, rate, c.pop * rate, v[1] - c.pop * rate]
 # One switch: work for it, or pay for it.
 # In a city that runs itself there is a third: back to whoever runs it, who goes on after your orders.
 var ruled = sim.Stewards.run(c) != ""
 if ruled: ui.btn(d, "Governor" if sim.Stewards.chief(sim, c) else "Colony", 14, 144, 100, 28, func(): paying = false; ordering = false; rebuild(), 0, "Who runs this city and what they aim for", 14)
 if ruled: ui.btn(d, "Queue", 118, 144, 100 if minted else 208, 28, func(): paying = false; ordering = true; rebuild(), 3 if not cash else 0, "Your orders come before the governor's own   ·   " + base, 14)
 if ruled and minted: ui.btn(d, "Buy   ·   " + sim.Money.sum(sim.p, sim.p.stock.Gold), 222, 144, 104, 28, func(): paying = true; ordering = false; rebuild(), 3 if cash else 0, "Pay with money and have it at once, no materials needed", 13)
 if minted and not ruled: ui.btn(d, "Industry", 14, 144, 154, 28, func(): paying = false; rebuild(), 3 if not cash else 0, base, 14)
 if minted and not ruled: ui.btn(d, "Buy   ·   " + sim.Money.sum(sim.p, sim.p.stock.Gold) if minted else "Buy", 172, 144, 154, 28, (func(): paying = true; rebuild()) if minted else Callable(), 3 if cash else 0, "Pay with money and have it at once, no materials needed. Prices on the map buy land" if minted else "Needs Currency", 14)
 if cash:
  var choices = sim.border_choices(c)
  var eta = maxi(1, ceili((sim.border_cost(c) - c.get("border", 0.0)) / sim.border_rate(c)))
  for id in choices: atlas.land_marks[id] = [sim.land_price(c, id), eta if id == choices[0] else 0]
 var y = 178 if minted or ruled else 146
 y += StewardUI.offer(self, d, c, y)
 if c.job:
  var now = ui.panel(d, 14, y, 312, 52, ui.BLUE, ui.SEA)
  grab_order(now, 0)
  var short = sim.lacking(c, c.job) if not sim.paid(c, c.job) else {}
  var doing = sim.order_name(c.job)
  var bound = " to " + sim.city_at(sim.order_site(c.job)).name if sim.Highways.link(doing) and doing not in sim.Highways.Dykes.KINDS and sim.city_at(sim.order_site(c.job)) else ""
  emblem(now, doing, 8, 3, 28)
  ui.fit(ui.txt(now, sim.title(doing), 42, 3, 140, 26, 17, ui.PALE, true), 140)
  ui.meter(now, 10, 36, 292, float(sim.progress(c)) / maxf(1.0, sim.city_cost(c, c.job)))
  if short: ui.txt(d, "Needs " + ", ".join(short.keys().map(func(m): return "%d more %s" % [short[m], m.to_lower()])), 14, y + 51, 312, 20, 12, Color("ff9783"), false, 1)
  ui.txt(now, turns_left(sim.city_cost(c, c.job) - sim.progress(c), max(1, v[1])) + " left", 184, 5, 90, 24, 14, ui.SEA, false, 2)
  ui.glyph(now, "Close", 278, 4, 28, 24, func(): sim.cancel_order(c); rebuild(), "Cancel this order   ·   its materials come back", 2, 14)
  y += 58 + 14 * int(c.job != "" and not sim.paid(c, c.job) and not sim.lacking(c, c.job).is_empty())
 if queue:
  var h = min(104, queue.size() * 26)
  var list = ui.scroll(d, 8, y, 330, h, queue.size() * 26)
  for j in queue.size():
   grab_order(ui.put(list, Control.new(), 8, j * 26, 266, 26, true), j + 1)
   ui.txt(list, "%d." % (j + 2), 14, j * 26, 24, 24, 14, ui.MUTED)
   emblem(list, sim.order_name(queue[j]), 38, j * 26 + 1, 22)
   ui.txt(list, sim.title(sim.order_name(queue[j])), 68, j * 26, 200, 24, 14, ui.TEXT)
   ui.glyph(list, "Close", 278, j * 26, 26, 24, func(): sim.cancel_order(c, j); rebuild(), "Remove from queue   ·   its materials come back", 2, 14)
  y += h
 var groups = production_groups(c)
 # Tabs along the top sort the list by what is made.
 var sorts = [["All", "Everything this city can make"], ["Civil", "Civilian units"], ["Army", "Combat units"], ["Land", "Infrastructure on the land"], ["Build", "Buildings"], ["Wonder", "Wonders"], ["Project", "Projects"]]
 if prod_tab not in sorts.map(func(e): return e[0]): prod_tab = "All"
 for j in sorts.size():
  var k = sorts[j][0]
  ui.btn(d, k, 14 + [0, 37, 80, 125, 168, 213, 266][j], y + 4, [34, 40, 42, 40, 42, 50, 49][j], 26, func(): prod_tab = k; city_scroll = 0; rebuild(), 3 if prod_tab == k else 0, sorts[j][1], 11)
 y += 32
 var kind_of = func(name):
  if name == "Civilian units": return "Civil"
  if name.begins_with("Infrastructure"): return "Land"
  return {"Buildings": "Build", "Wonders": "Wonder", "Projects": "Project"}.get(name, "Army")
 if prod_tab != "All": groups = groups.filter(func(grp): return kind_of.call(grp[0]) == prod_tab)
 var rows = 0
 for grp in groups: if grp[1]: rows += 1 + grp[1].size()
 var barren = groundless(c) if prod_tab in ["All", "Wonder"] else []
 if barren: rows += 1 + barren.size()
 # A city with a sky dome of its own shapes the land under it.
 var shapes = RealmUI.remaking(self, shaped_place(), true) if prod_tab in ["All", "Land"] and not cash and sim.territory(c).any(func(i): return sim.world.tiles[i].improvement == sim.Terraform.DOME) else []
 if shapes: rows += 2 + shapes.size()
 var a = ui.scroll(d, 8, y + 4, 330, d.size.y - 12 - y, max(10, rows * 44))
 keep_scroll(a)
 var ry = 0
 if shapes:
  ui.txt(a, "UNDER THE SKY DOME", 8, ry + 12, 280, 24, 13, ui.GOLD)
  ry += 40
  for m in shapes:
   RealmUI.work_row(ui, a, m, ry)
   ry += 48
 for grp in groups:
  if not grp[1]: continue
  ui.txt(a, grp[0].to_upper(), 8, ry + 12, 280, 24, 13, ui.GOLD)
  ry += 44
  for order in grp[1]:
   # A repair names its tile. A new one is placed on the map.
   var k = sim.order_name(order)
   var unit = k in sim.UNITS
   var land = rural(k)
   var short = sim.shortage(c, order)
   # Bought with money, a thing comes ready made.
   var missing = not short.is_empty() and not cash
   var tip = about(k)
   var spots = [] if unit else (sim.improve_sites(c, k) if land else (sim.Works.wonder_sites(sim, c, k) if k in sim.WONDERS else sim.Works.building_sites(sim, c, k)))
   var mends = sim.Instead.repairs(sim, c, order)
   var kc = order
   if k in sim.Bands.FOUNDERS:
    var made = sim.p.get("sent", {}).get(k, 0)
    tip += "\nLeaves with\tOne resident\nWork\t%d industry" % sim.city_cost(c, k) + (", %d%% more than the first" % roundi(100 * sim.CAMP.dearer * made) if made else "") + "\nEvery one made\tAdds %d%% of the first one's work to the next. Made so far: %d" % [roundi(100 * sim.CAMP.dearer), made]
   if sim.nomadic(c) and sim.keeps(k) and not mends:
    tip += "\nKeeps the camp here\t" + sim.keep_words(k).capitalize()
   if mends: tip = "REPAIR\nIt lies damaged or in ruins. Mending it takes half the work and materials of a new one%s\n" % ("" if not land else ", at the marked place") + tip
   if missing: tip += "\nStill needs\t" + ", ".join(short.keys().map(func(m): return "%d more %s" % [short[m], m.to_lower()])) + " in this city's stores"
   if k in sim.WONDERS: tip += "\nPlacement\t" + preload("res://src/ui/card.gd").cap(sim.Works.demand(k))
   elif sim.Works.PAIRS.has(k): tip += "\nPlacement\t%s\nPlacement bonus\t%s" % ["On a %s only" % " or ".join(sim.Works.PAIRS[k].map(func(r): return r[0].to_lower())) if k in sim.Works.TIED else "In the city center or on its land", "\r".join(sim.Works.PAIRS[k].map(func(r): return "+%d %s on a %s" % [r[2], r[1], r[0].to_lower()]))]
   var count = (queue + [c.job]).filter(func(x): return x == order if mends else sim.order_name(x) == k and not sim.Instead.repairs(sim, c, x)).size()
   var action = (begin_site.bind(k) if sited(k) and not mends else queue_job.bind(order)) if not missing and (land and not mends or sim.can_queue(order, c)) else Callable()
   var refused = ""
   # Whoever leaves is a resident less, so a place with too few people shows it and cannot make it.
   var few = sim.short_handed(k, c)
   if few:
    action = Callable()
    tip += "\nNeeds %d residents   ·   %d live here" % [sim.CAMP.order, c.pop]
   var full = k == "Merchant" and sim.Trade.full(sim, sim.p)
   if full:
    action = Callable()
    tip += "\n%s\t%d of %d" % [sim.Trade.FULL, sim.Trade.traders(sim, sim.p), sim.Trade.capacity(sim, sim.p)]
   if cash:
    refused = "Wonders cannot be bought" if k in sim.WONDERS else ("Needs %d residents" % sim.CAMP.order if few else sim.buy_check(c, order))
    action = purchase.bind(order) if refused == "" else Callable()
    var up = sim.Market.words(sim, sim.p, k)
    if up: tip += "\nPrice " + up
    if refused: tip += "\n" + refused
   # A click on the row makes this and nothing else. The + puts it at the end of the line.
   var only = action
   if not cash:
    if sited(k) and not mends and (land or not count): only = begin_site.bind(k, true) if action.is_valid() else action
    elif action.is_valid() or count and not land and not full and order != c.job: only = make_only.bind(order)
    if only.is_valid(): tip += "\nClick to make this in place of everything ordered here. + adds it to the end"
   var b = ui.btn(a, "", 4, ry, 258, 40, only, 3 if count or placing == k else 0, tip)
   emblem(b, k, 6, 6, 28)
   if mends:
    var mark = ui.panel(b, 20, 19, 19, 19, ui.INK, Color("ffc48a"), 9)
    mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui.icon(mark, "Repair", 2, 2, 15, Color("ffc48a"))
   var named_ = ("Repair " if mends else "") + sim.title(k)
   ui.txt(b, named_, 42, 1, 130, 22, 14 if named_.length() < 15 else 12, Color("ffc48a") if mends else ui.PALE)
   if few or full: b.modulate = Color(1, 1, 1, 0.55)
   ui.txt(b, "Needs %d residents, has %d" % [sim.CAMP.order, c.pop] if few else sim.Trade.FULL if full else "No materials needed" if cash and k not in sim.WONDERS and sim.bill_text(kc, ", ", c) else ("" if cash else sim.bill_text(kc, ", ", c)), 42, 20, 150, 18, 11, Color("ff9783") if missing or few or full else ui.MUTED)
   var status = "%d a tile" % sim.item_cost(k) if sim.Highways.link(k) else turns_left(sim.city_cost(c, kc) - sim.progress(c, kc), max(1, v[1]))
   if count: status = ("Ordered ×%d" % count) if unit or land else ("Building" if k == c.job else "Queued")
   var climb = roundi((sim.Market.surge(sim, sim.p, k) - 1.0) * 100.0) if cash and k not in sim.WONDERS else 0
   if cash: status = "—" if k in sim.WONDERS else sim.Money.sum(sim.p, sim.gold_cost(kc, c))
   ui.txt(b, status, 172, 1, 80, 22, 13 if cash else 11, ui.SEA if not cash or refused == "" else Color("ff9783"), false, 2)
   if cash:
    b.size.x = 302
    b.get_child(b.get_child_count() - 1).position.x = 214
    if climb: ui.txt(b, "+%d%% demand" % climb, 194, 20, 100, 18, 11, ui.GOLD, false, 2)
    ry += 44
    continue
   if mends and action.is_valid(): ui.glyph(a, "Repair", 266, ry, 40, 40, action, "Repair " + sim.title(k), 0, 22)
   else: ui.btn(a, "+" if action.is_valid() or missing or few or full else "✓", 266, ry, 40, 40, action, 0, "Add to the end of the queue" if action.is_valid() else ("Needs %d residents" % sim.CAMP.order if few else sim.Trade.FULL if full else "Not enough materials" if missing else "Already ordered"), 18)
   ry += 44
 if barren:
  ui.txt(a, "WONDERS WITH UNMET CONDITIONS", 8, ry + 12, 300, 24, 13, ui.MUTED)
  ry += 40
  for k in barren:
   var b = ui.btn(a, "", 4, ry, 302, 36, Callable(), 0, "%s   ·   needs %s" % [sim.about(k), sim.Works.demand(k)])
   emblem(b, k, 5, 4, 28, true)
   ui.txt(b, k, 38, 5, 116, 26, 14, ui.MUTED)
   ui.txt(b, sim.Works.demand(k), 154, 6, 142, 24, 11, ui.MUTED, false, 2)
   ry += 40

## The order is given, so the panel folds away. Shift keeps it open for more.
func ordered():
 if Input.is_key_pressed(KEY_SHIFT): rebuild()
 else: select(-1)

## The last choice of a window has been made, so it closes. Shift keeps it open here as well.
func decided():
 if not Input.is_key_pressed(KEY_SHIFT):
  modal = ""
  study_open = false
 rebuild()

func make_only(k):
 if sim.order_only(k, settle): ordered()

## Orders can be taken by hand and dropped at another place in line.
var order_rows = []
var order_grip = null
func grab_order(row, place):
 row.mouse_filter = Control.MOUSE_FILTER_STOP
 row.mouse_default_cursor_shape = Control.CURSOR_DRAG
 row.tooltip_text = "Drag to change the order of work"
 row.set_meta("order", place)
 if place == 0 or order_rows.is_empty() or not is_instance_valid(order_rows[0]) or order_rows[0].is_queued_for_deletion(): order_rows = []
 order_rows.append(row)

## The place in line that a pointer at this height drops an order into.
func order_place(from, y):
 var n = 0
 for row in order_rows: if is_instance_valid(row) and row.get_meta("order") != from and row.get_global_rect().get_center().y < y: n += 1
 return n

func drag_order(e):
 if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
  if e.pressed:
   order_grip = null
   var over = get_viewport().gui_get_hovered_control()
   while over and not over is BaseButton:
    if over.has_meta("order"):
     order_grip = {"row": over, "from": over.get_meta("order"), "y": e.position.y, "ghost": null, "city": settle}
     return true
    over = over.get_parent() as Control
   return false
  if order_grip == null: return false
  var grip_ = order_grip
  order_grip = null
  if grip_.ghost == null: return true
  if is_instance_valid(grip_.ghost): grip_.ghost.queue_free()
  var to = order_place(grip_.from, e.position.y)
  if to != grip_.from and settle == grip_.city:
   sim.move_order(settle, grip_.from, to)
   sfx("select")
  rebuild()
  return true
 if e is InputEventMouseMotion and order_grip != null:
  if not e.button_mask & MOUSE_BUTTON_MASK_LEFT or not is_instance_valid(order_grip.row) or order_grip.city != settle:
   if is_instance_valid(order_grip.ghost): order_grip.ghost.queue_free()
   order_grip = null
   return false
  if order_grip.ghost == null and absf(e.position.y - order_grip.y) > 5.0:
   var line = [settle.job] + settle.get("queue", [])
   if order_grip.from >= line.size(): return true
   var k = sim.order_name(line[order_grip.from])
   order_grip.row.modulate.a = 0.35
   order_grip.ghost = ui.panel(hud, order_grip.row.get_global_rect().position.x, e.position.y - 15, 280, 30, ui.BLUE, ui.GOLD, 4, false)
   emblem(order_grip.ghost, k, 8, 3, 24)
   ui.txt(order_grip.ghost, sim.title(k), 40, 2, 230, 26, 15, ui.PALE)
  if is_instance_valid(order_grip.ghost): order_grip.ghost.position.y = e.position.y - 15
  return true
 return false

## + adds to the end of the line, and the list stays open for more.
func queue_job(k):
 if sim.enqueue(k, settle): sfx("select")
 rebuild()

var legend_filter = 0
var visiting = ""
var legend_pick = ""
func work_home(w):
 for c in sim.Treasures.homes(sim, sim.p): if w in c.works: return c
 return null

## A place in space, on the map where it can be seen.
func focus_place(k):
 close()
 match sim.Heavens.scale_of(sim, k):
  "galactic": open_cosmos()
  "stellar": open_galaxy()
  _:
   if sim.sky_of(k).own: open_solar()
   else:
    open_galaxy()
    k = sim.star_of(k)
 pick_place(k)

func welcome_people(k):
 var why = sim.Heavens.invite(sim, sim.p, k)
 toast(why if why else "The %s join your people" % k)
 if not why: sfx("dawn")
 rebuild()

func store_work(w):
 var c = work_home(w)
 if c: sim.Treasures.take_down(sim.p, c, w)
 rebuild()

func house_work(c):
 var from = work_home(legend_pick)
 if from: sim.Treasures.take_down(sim.p, from, legend_pick)
 if sim.Treasures.place(sim, sim.p, c, legend_pick): sfx("select")
 rebuild()

func show_piece(w):
 legend_pick = w
 rebuild()

func show_work(w):
 close()
 scene("work", home(), w, work_line(w), "select", w)

func production():
 var c = settle
 var d = frame("Production   /   " + c.name, 905, 642)
 ui.txt(d, "+%d industry per turn" % sim.income(c)[1], 37, 88, 410, 28, 19, ui.GOLD)
 ui.btn(d, "Stop work", 709, 84, 158, 37, set_job.bind(""))
 var keys = (sim.UNITS.keys() + sim.BUILD.keys()).filter(func(k): return sim.allowed(k, c) and not rural(k))
 var a = ui.scroll(d, 35, 136, 840, 398, max(360, keys.size() * 57))
 for j in keys.size():
  var k = keys[j]
  var unit = k in sim.UNITS
  var data = sim.UNITS[k] if unit else sim.BUILD[k]
  var detail = "%s   ·   %d power   ·   %s" % [data[7], data[2] + sim.Faiths.growth(sim.p, k), sim.bill_text(k)] if unit else sim.about(k)
  var missing = not sim.lacking(c, k).is_empty()
  var b = ui.btn(a, "", 0, j * 57, 811, 50, set_job.bind(k) if sim.can_queue(k, c) else Callable(), 3 if c.job == k else 0)
  var count = c.get("queue", []).count(k) + int(c.job == k)
  emblem(b, k, 10, 8, 34)
  ui.fit(ui.txt(b, sim.title(k) + (" ×%d" % count if count else ""), 54, 8, 185, 32, 19, ui.PALE, true), 183)
  ui.txt(b, detail, 242, 8, 411, 32, 17, Color("ff9783") if missing else ui.TEXT)
  ui.txt(b, str(sim.item_cost(k)) + " industry", 646, 8, 151, 32, 17, ui.SEA, false, 2)
 ui.txt(d, "Built here   /   " + (", ".join(c.built.map(func(b): return sim.title(b))) if c.built else "No buildings yet"), 37, 545, 816, 69, 17, ui.MUTED, false, 0, true)

func set_job(k):
 if k: sim.enqueue(k, settle)
 else: settle.job = ""
 if modal == "Production": close()
 else: rebuild()

func set_focus(k):
 settle.focus = k
 sim.work_cache.clear()
 sim.shifts.clear()
 rebuild()

func toggle_tile(id):
 sim.pin_tile(settle, id)
 sfx("select")
 rebuild()

func toggle_desk(k, more):
 sim.pin_desk(settle, k, more)
 rebuild()

func unpin_all():
 settle.locked.clear()
 settle.desks = {}
 sim.work_cache.clear()
 sim.shifts.clear()
 rebuild()

## A release proves itself: `HEXODUS.exe -- --check-globe=<folder>` opens the menu, starts a campaign, plays
## one turn, leaves two pictures in the folder and closes. The build runs it on Windows on the very files it ships.
func check_globe(folder):
 for i in 5: await get_tree().process_frame
 show_title()
 for i in 3: await get_tree().process_frame
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_jpg(folder.path_join("menu.jpg"))
 print("CHECK menu")
 await check_theme("HEXODUS", "the title theme plays")
 open("Setup")
 await get_tree().process_frame
 start_campaign()
 while mode != "play": await get_tree().process_frame
 for i in 4: await get_tree().process_frame
 print("CHECK globe of %d tiles, %d units, turn %d" % [sim.world.tiles.size(), sim.units.size(), sim.turn])
 var turn = sim.turn
 await next_turn()
 for i in 400:
  if sim.turn > turn: break
  await get_tree().process_frame
 for i in 4: await get_tree().process_frame
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_jpg(folder.path_join("globe.jpg"))
 print("CHECK turn %d" % sim.turn)
 if sim.turn > turn: print("CHECK the globe can be played")
 await check_theme(sim.CIVS[sim.p.civ][6], "the ruler's theme plays")
 # Then a scenario: Washington in 1775, as a story.
 play_scenario("res://scenarios/washington.json", "story", true)
 while mode != "play": await get_tree().process_frame
 for i in 4: await get_tree().process_frame
 print("CHECK scenario of %d tiles, %d peoples, %d units, turn %d" % [sim.world.tiles.size(), sim.players.size(), sim.units.size(), sim.turn])
 turn = sim.turn
 await next_turn()
 for i in 400:
  if sim.turn > turn: break
  await get_tree().process_frame
 for i in 4: await get_tree().process_frame
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_jpg(folder.path_join("scenario.jpg"))
 if sim.Scenario.on(sim) and sim.turn > turn: print("CHECK a scenario can be played")
 # The heaviest world there is: Saladin in 1187, with how long the others take over their turns.
 play_scenario("res://scenarios/saladin.json", "story", true)
 while mode != "play": await get_tree().process_frame
 for i in 4: await get_tree().process_frame
 print("CHECK Saladin's world: %d peoples, %d units" % [sim.players.size(), sim.units.size()])
 var first = sim.turn
 for k in 2:
  turn = sim.turn
  var began = Time.get_ticks_msec()
  await next_turn()
  for i in 2000:
   if sim.turn > turn: break
   await get_tree().process_frame
  print("CHECK a turn took %.1f seconds" % ((Time.get_ticks_msec() - began) / 1000.0))
  for i in 4: await get_tree().process_frame
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_jpg(folder.path_join("saladin.jpg"))
 if sim.turn > first + 1: print("CHECK the largest scenario can be played")
 # The first world of history: Sumer alone in 2700 BCE, as a sandbox, until others have come.
 play_scenario("res://scenarios/gilgamesh.json", "sandbox", true)
 while mode != "play": await get_tree().process_frame
 for i in 4: await get_tree().process_frame
 var here = func(): return sim.players.filter(func(f): return not f.has("dormant") and sim.towns(f.id)).size()
 var alone = here.call()
 for k in 8:
  turn = sim.turn
  await next_turn()
  for i in 2000:
   if sim.turn > turn: break
   await get_tree().process_frame
  if here.call() > alone: break
 for i in 4: await get_tree().process_frame
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_jpg(folder.path_join("sumer.jpg"))
 print("CHECK Sumer's world: %d people at first, %d by turn %d, %s" % [alone, here.call(), sim.turn, sim.date()])
 if alone == 1 and here.call() > 1: print("CHECK Sumer starts alone and others follow")
 show_title()
 for i in 5: await get_tree().process_frame
 open_maker()
 for i in 600:
  if maker and maker.visible: break
  await get_tree().process_frame
 for i in 30: await get_tree().process_frame
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_jpg(folder.path_join("maker.jpg"))
 if maker and maker.visible: print("CHECK the map maker opens")
 shutdown()

func check_theme(key, words):
 for i in 600:
  if anthem.playing[0] == key and anthem.ringing.size() > 0:
   print("CHECK ", words)
   return
  await get_tree().process_frame
 print("CHECK no theme: ", anthem.asked, " ", anthem.playing)

func capture():
 var folder = OS.get_environment("HEXODUS_CAPTURES")
 if folder.is_empty(): folder = "user://"
 show_title()
 await snap(folder + "menu.png")
 open("Setup")
 await snap(folder + "setup.png")
 launch()
 arrive()
 await snap(folder + "hud.png")
 open("Knowledge")
 await snap(folder + "tree.png")
 audience_for(1)
 await snap(folder + "audience.png")
 close()
 harvest()
 for i in 3: await next_turn()
 found()
 await snap(folder + "camp.png")
 for i in 17: await next_turn()
 focus_city(sim.towns(0)[0])
 open("Production")
 await snap(folder + "buildings.png")
 close()
 sim.p.tech = sim.TREE.reduce(func(a, b): return a + b, [])
 sim.p.age = 14
 var c = sim.towns(0)[0]
 c.built = sim.BUILD.keys().filter(func(k): return k != "Basilikoi" and k != "Kurgan" and k != "Caravanserai")
 c.pop = 19
 for i in 8: sim.see(sim.p, c.at, i)
 c.prod = 1219
 g.distance = 5.1
 g.range_now = 5.1
 g.phase = 3.1
 if is_instance_valid(notice): notice.queue_free()
 sim.p.target = ""
 update_map(true)
 await snap(folder + "future.png")
 g.phase = 0.0
 sim.p.projects = ["Satellite", "Moon landing", "Orbital station", "Lunar port", "Star ark"]
 sim.refresh_vision(sim.p)
 g.distance = 29.0
 g.range_now = 29.0
 g.lens = 1
 select(-1, false)
 update_map(true)
 await snap(folder + "atlas.png")
 open_solar()
 await snap(folder + "launch.png")
 shutdown()

func snap(path):
 for i in 3: await get_tree().process_frame
 get_viewport().get_texture().get_image().save_png(path)

# Councils
func to_page(i):
 page = i
 rebuild()

func knowledge():
 var d = frame("The Knowledge Tree", 1380, 760)
 var p = sim.p
 var lore = sim.lore
 tree_map = lore.layout()
 var side = lore.CARD
 var ctx = lore.context(sim, p)
 # It opens on what is being researched, or else on something new in the age you live in.
 if not tree_map.pos.has(tree_sel):
  var fresh = lore.order.filter(func(k): return k not in p.tech and lore.status(sim, p, k, ctx)[1])
  fresh.sort_custom(func(a, b): return absi(lore.nodes[a].age - p.age) < absi(lore.nodes[b].age - p.age))
  tree_sel = p.target if tree_map.pos.has(p.target) else (fresh[0] if fresh else lore.order[-1])
 ui.txt(d, "%d / %d   KNOWN" % [p.tech.size(), lore.order.size()], 28, 23, 230, 24, 15, ui.GOLD)
 ui.btn(d, "Fit", 1130, 17, 84, 36, fit_tree, 0, "Show the whole tree, or go back to reading size")
 var search = ui.put(d, LineEdit.new(), 250, 17, 240, 36, true)
 search.placeholder_text = "Search every technology"
 search.text = tree_query
 search.add_theme_font_override("font", ui.BODY)
 search.add_theme_font_size_override("font_size", 16)
 search.text_changed.connect(func(t):
  tree_query = t
  tint_tree(ctx))
 search.text_submitted.connect(func(t):
  for name in lore.order:
   if t != "" and t.to_lower() in name.to_lower():
    tree_query = ""
    find_tech(name)
    return)
 ui.btn(d, "−", 1220, 17, 40, 36, zoom_tree.bind(-0.12), 0, "Zoom out")
 ui.btn(d, "+", 1266, 17, 40, 36, zoom_tree.bind(0.12), 0, "Zoom in")
 # The names of the ages have a strip of their own above the tree, so no card passes behind them.
 var strip = ui.put(d, Control.new(), 24, 82, 1020, TREE_HEAD)
 strip.clip_contents = true
 var view = ui.put(d, Control.new(), 24, 82 + TREE_HEAD, 1020, TREE_TALL, true)
 view.clip_contents = true
 ui.panel(view, 0, 0, 1020, TREE_TALL, Color("12363966"), ui.LINE, 3, false)
 var canvas = ui.put(view, Control.new(), 0, 0, tree_map.size.x, tree_map.size.y)
 tree_canvas = canvas
 if tree_pan == null:
  # At reading size, with the chosen card in the middle.
  tree_zoom = TREE_ZOOM
  var out = tree_map.size * tree_zoom
  tree_pan = Vector2(510, TREE_TALL * 0.5) - (tree_map.pos[tree_sel] + Vector2.ONE * side * 0.5) * tree_zoom
  tree_pan = Vector2(clampf(tree_pan.x, 1020 - out.x, 0), clampf(tree_pan.y, TREE_TALL - out.y, 0))
 canvas.scale = Vector2.ONE * tree_zoom
 canvas.position = tree_pan
 canvas.draw.connect(func(): draw_links(canvas, p))
 tree_cards = {}
 var road = lore.itinerary(p)
 tree_road = road
 tree_hover = ""
 tree_touches.clear()
 tree_pinching = false
 tree_press = null
 for name in tree_map.pos:
  var n = lore.nodes[name]
  var at = tree_map.pos[name]
  var known = name in p.tech
  var st = lore.status(sim, p, name, ctx)
  # Gold is learned, bright teal can be learned now, and dark teal waits on its requirements. Those that can be learned now glow.
  var look = "gold" if known else ("ready" if st[0] else ("open" if st[1] else "future"))
  # What is being researched now has a brighter square, a thick gold edge and its name on gold, with its progress and the turns left.
  var going = name == p.target and not known and lore.begun(p, name)
  var card = ui.btn(canvas, "", at.x, at.y, side, side, select_tech.bind(name), 0)
  card.mouse_filter = Control.MOUSE_FILTER_IGNORE
  var fill = {"gold": Color("dfba79"), "ready": Color("369ba1"), "open": Color("1a4b4d"), "future": Color("1a4b4d")}[look]
  if going: fill = Color("369ba1")
  var edge = {"gold": Color("fce5b1"), "ready": Color("8cdbdf"), "open": Color("5c7460"), "future": Color("446053")}[look]
  # The card that is picked glows gold behind its square. What can be researched now glows a faint teal, and what is being
  # researched a stronger one that breathes.
  if going or look == "ready" or name == tree_sel:
   var glow = ui.put(canvas, Panel.new(), at.x, at.y, side, side)
   canvas.move_child(glow, card.get_index())
   glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
   var halo = StyleBoxFlat.new()
   halo.bg_color = Color(0, 0, 0, 0)
   halo.set_corner_radius_all(8)
   halo.shadow_color = Color(ui.GOLD, 0.75) if name == tree_sel else Color(ui.SEA, 0.6 if going else 0.32)
   halo.shadow_size = 16 if name == tree_sel else (12 if going else 9)
   glow.add_theme_stylebox_override("panel", halo)
   if going and not calm:
    var pulse = glow.create_tween().set_loops()
    pulse.tween_property(glow, "modulate:a", 0.6, 1.6).set_trans(Tween.TRANS_SINE)
    pulse.tween_property(glow, "modulate:a", 1.0, 1.6).set_trans(Tween.TRANS_SINE)
  var found = not known and sim.Sparks.made(p, name)
  ui.icon(card, "../knowledge/" + n.icon, 7, 7, side - 14, ui.DARK if known else (Color("84afaa") if look in ["open", "future"] and not going else ui.PALE))
  if going:
   # One line, since the next row stands close below.
   var left = lore.turns(sim, p, name)
   var words = "%s  ·  %d turn%s" % [name, left, "" if left == 1 else "s"]
   var wide = minf(176.0, ceilf(ui.BODY.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x) + 18)
   # Its name in plain text, as under every other card: the glow marks it, not the words.
   ui.fit(ui.txt(card, words, (side - wide) / 2.0, side + 7, wide, 22, 15, ui.PALE, false, 1), wide)
   ui.meter(card, 5, side - 9, side - 10, lore.done(p, name), ui.PALE)
  else: ui.txt(card, name, side * 0.5 - 90, side + 7, 180, 48, 17, {"gold": ui.GOLD, "ready": ui.PALE, "open": Color("a3c4bf"), "future": Color("84afaa")}[look], false, 1, true).vertical_alignment = VERTICAL_ALIGNMENT_TOP
  # Gold belongs to what is known: a square whose discovery is made is half filled with it. What is being researched has the
  # teal glow, and the card you have picked has a gold one.
  var rim = Color("8cdbdf") if going or name == p.target and not known else edge
  if found:
   var half = ui.put(card, ColorRect.new(), 3, side * 0.5, side - 6, side * 0.5 - 3)
   half.color = Color("dfba79c0")
   half.mouse_filter = Control.MOUSE_FILTER_IGNORE
   half.show_behind_parent = false
   card.move_child(half, 0)
  # Its place in the queue, on the corner of the square. What was asked for itself is in gold.
  if name in road:
   var aim = name in p.get("ahead", [])
   var tag = ui.panel(card, side - 14, -11, 28, 24, ui.GOLD if aim else Color("1d585b"), ui.PALE if aim else ui.SEA, 12)
   tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
   ui.txt(tag, str(road.find(name) + 1), 0, 0, 28, 24, 13, ui.DARK if aim else ui.PALE, false, 1)
  # A lamp on the corner once its discovery is made, by its own deeds or by word from others.
  if found:
   var lamp = ui.panel(card, -11, -11, 26, 26, ui.GOLD, ui.PALE, 13)
   lamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
   ui.icon(lamp, "Idea", 4, 4, 18, ui.DARK).mouse_filter = Control.MOUSE_FILTER_IGNORE
  if not known and sim.Sparks.ROWS.has(name) and lore.open(p, name):
   if not going and lore.done(p, name) > 0.0: ui.meter(card, 5, side - 9, side - 10, lore.done(p, name), ui.PALE)
  tree_cards[name] = [card, known, st[1], fill, rim, 4 if going else (3 if name == p.target else (2 if known or look == "ready" else 1)), going]
  trim_card(name)
 # The outline under the pointer lies exactly on the edge of the square.
 tree_rim = ui.put(canvas, Panel.new(), 0, 0, side, side)
 tree_rim.visible = false
 tree_heads = []
 for lane in tree_map.lanes:
  # An age stays shut until everything from the age before the last is known. Its heading says how far that is.
  var shut = lane[0] - 2 >= lore.unfinished(p)
  var have = lore.tally(p, lane[0] - 2 if shut else lane[0])
  var words = "%s   ·   %s" % [sim.AGES[lane[0]].to_upper(), "OPENS AFTER THE %s AGE, %d OF %d" % [sim.AGES[lane[0] - 2].to_upper(), have[0], have[1]] if shut else "%d OF %d" % have]
  var head = ui.block(strip, 0, 24, 10, TREE_HEAD - 24, Color("dfba79") if lane[0] == p.age else (Color("2a2f33") if shut else Color("123b41")).lightened(0.06 * (lane[0] % 2)))
  head.clip_contents = true
  tree_heads.append([head, lane, ui.txt(head, words, 0, 3, 10, 20, 12, ui.DARK if lane[0] == p.age else (Color("9fb0ae") if shut else ui.GOLD), true, 1), sim.AGES[lane[0]].to_upper(), words])
 # Above the ages stand the eras, each in a colour of its own.
 for e in sim.ERAS.size():
  var mine = tree_map.lanes.filter(func(l): return sim.era_of(l[0]) == e)
  if mine.is_empty(): continue
  var span_ = [0, mine[0][1], mine[-1][1] + mine[-1][2] - mine[0][1]]
  var head = ui.block(strip, 0, 0, 10, 22, ERA_INK[e])
  head.clip_contents = true
  var label = ui.txt(head, sim.ERAS[e][0].to_upper() + " ERA", 0, 0, 10, 22, 14, Color("10201f"), true, 1)
  tree_heads.append([head, span_, label, sim.ERAS[e][0].to_upper(), sim.ERAS[e][0].to_upper() + " ERA"])
 place_heads()
 view.gui_input.connect(tree_input.bind(view))
 view.mouse_exited.connect(func(): tree_focus(""))
 tint_tree(ctx)
 tree_dialog = d
 tree_ctx = ctx
 show_detail(tree_sel)

## How tall the window on the tree is, and the size at which the tree opens.
const TREE_TALL = 578.0
const TREE_HEAD = 50.0
## Stone, bronze, parchment, steam and starlight.
const ERA_INK = [Color("b3a58c"), Color("d79a4e"), Color("8fae6a"), Color("6fa6c9"), Color("a48be0")]
var tree_road = []
const TREE_ZOOM = 0.66

func find_tech(name):
 tree_pan = null
 select_tech(name)

## The name plates of the ages, which move sideways with the tree. A name shows where there is room for it.
var tree_heads = []
func place_heads():
 for h in tree_heads:
  var wide = h[1][2] * tree_zoom
  h[0].position.x = tree_pan.x + h[1][1] * tree_zoom
  h[0].size.x = wide
  h[2].size.x = wide
  h[2].visible = wide > 100
  h[2].text = h[4] if wide > ui.ROMAN.get_string_size(h[4], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 12 else h[3]

var tree_hover = ""
var tree_rim
var tree_press = null
var tree_touches = {}
var tree_pinching = false
var tree_drag = false

## All of history at once, and back to the size it opens at.
func fit_tree():
 var whole = minf(988.0 / tree_map.size.x, TREE_TALL / tree_map.size.y)
 if is_equal_approx(tree_zoom, whole):
  tree_pan = null
  rebuild()
  return
 tree_zoom = whole
 tree_pan = Vector2(510, TREE_TALL * 0.5) - tree_map.size * tree_zoom * 0.5
 rebuild()

func tree_focus(name):
 if name == tree_hover: return
 tree_hover = name
 tree_canvas.queue_redraw()
 tree_rim.visible = name != ""
 if name:
  var line = ui.box(Color.TRANSPARENT, ui.GOLD, 6, 2)
  line.draw_center = false
  tree_rim.add_theme_stylebox_override("panel", line)
  tree_rim.position = tree_cards[name][0].position
 tree_note(name)

## What a technology is, beside its card while the pointer rests on it.
var tree_tip
func tree_note(name):
 if is_instance_valid(tree_tip): tree_tip.queue_free()
 tree_tip = null
 if name == "" or not is_instance_valid(tree_dialog): return
 var p = sim.p
 var lore = sim.lore
 var n = lore.nodes[name]
 var known = name in p.tech
 var turns = lore.turns(sim, p, name)
 var rows = [["%s Age   ·   %d science%s" % [sim.AGES[n.age], lore.price(name), "   ·   known" if known else "   ·   %d turn%s" % [turns, "" if turns == 1 else "s"]], ui.SEA], [n.opens, ui.TEXT]]
 var opens = lore.unlocks(sim, name)
 if opens: rows.append(["Unlocks  " + ", ".join(opens), ui.GOLD])
 var toll = sim.Life.effect(sim, name)
 if toll: rows.append(["In all your settlements " + toll, ui.GOLD])
 if lore.early_words(sim, name): rows.append([lore.early_words(sim, name), Color("f0a464")])
 if n.needs: rows.append(["Requires  " + ", ".join(n.needs), Color("f0c464")])
 var next = lore.leads_to(name)
 if next: rows.append(["Leads to  " + ", ".join(next), TREE_NEXT])
 if sim.Sparks.ROWS.has(name):
  var c = sim.Sparks.count(sim, p, name, tree_ctx)
  rows.append(["Discovery  " + sim.Sparks.words(sim, name) + ("   ·   made" if sim.Sparks.made(p, name) else ("" if known or c[1] < 2 else "   ·   %d of %d" % c)), ui.PALE])
 if not known and name not in p.get("ahead", []):
  var road = lore.road_to(p, name)
  if road.size() > 1: rows.append(["Click to queue %d technologies, cheapest first" % road.size(), ui.MUTED])
 var wide = 330.0
 var tall = 38.0
 for r in rows:
  r.append(ceilf(ui.BODY.get_multiline_string_size(r[0], HORIZONTAL_ALIGNMENT_LEFT, wide - 28, 14).y * 1.12) + 6)
  tall += r[2]
 var at = Vector2(24, 82 + TREE_HEAD) + tree_pan + tree_map.pos[name] * tree_zoom
 var side = lore.CARD * tree_zoom
 var x = at.x + side + 14 if at.x + side + 14 + wide < 1044 else at.x - wide - 14
 tree_tip = ui.panel(tree_dialog, clampf(x, 24, 1044 - wide), clampf(at.y + side * 0.5 - tall * 0.5, 84, 746 - tall), wide, tall + 8, Color("0b2226f7"), ui.GOLD, 4, false)
 tree_tip.name = "TechTip"
 ui.txt(tree_tip, name, 14, 6, wide - 28, 28, 18, ui.PALE, true)
 var y = 36.0
 for r in rows:
  ui.txt(tree_tip, r[0], 14, y, wide - 28, r[2], 14, r[1], false, 0, true).vertical_alignment = VERTICAL_ALIGNMENT_TOP
  y += r[2]
const TREE_NEXT = Color("6db9ff")

## The square of a card. The chosen one has a pale edge.
func trim_card(name):
 var e = tree_cards[name]
 e[0].add_theme_stylebox_override("normal", ui.box(e[3], e[4], 6, e[5]))

## A click brings a discovery to the middle. A second click on the same one, with none on another between, researches it.
var tree_last = ""
var tree_spot = Vector2.INF
var tree_when = 0
var tree_slide
func click_tech(hit, at):
 # The card slides away from under the pointer, so a quick second click in the same place still means the same card.
 if tree_last and Time.get_ticks_msec() - tree_when < 700 and at.distance_to(tree_spot) < 10.0: hit = tree_last
 if not hit:
  tree_last = ""
  return
 if hit == tree_last and hit not in sim.p.tech:
  tree_last = ""
  # It is in the queue already, so a second click only closes the window.
  if hit in sim.p.get("ahead", []): return decided()
  # What lies further off is queued with everything on the way to it, the cheapest first, and the window stays.
  if sim.lore.road_to(sim.p, hit).size() > 1:
   sim.queue_study(hit, not Input.is_key_pressed(KEY_SHIFT))
   sfx("select")
   toast("%d technologies queued on the way to %s   ·   first %s" % [sim.lore.itinerary(sim.p).size(), hit, sim.p.target])
   return rebuild()
  return learn_tech(hit)
 tree_last = hit
 tree_spot = at
 tree_when = Time.get_ticks_msec()
 var old = tree_sel
 tree_sel = hit
 for name in [old, hit]: if tree_cards.has(name): trim_card(name)
 tree_canvas.queue_redraw()
 tree_note("")
 tree_hover = ""
 # One click only looks. A second one researches it, or queues it with everything on the way.
 sfx("select")
 show_detail(hit)
 var to = Vector2(510, TREE_TALL * 0.5) - (tree_map.pos[hit] + Vector2.ONE * sim.lore.CARD * 0.5) * tree_zoom
 halt_tree()
 if calm: return slide_tree(to)
 tree_slide = tree_canvas.create_tween()
 tree_slide.tween_method(slide_tree, tree_pan, to, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func halt_tree(): if tree_slide and tree_slide.is_valid(): tree_slide.kill()

func slide_tree(to):
 tree_pan = to
 tree_canvas.position = to
 place_heads()

func tree_input(e, view):
 if e is InputEventScreenTouch:
  if e.pressed:
   tree_touches[e.index] = e.position
   if tree_touches.size() > 1:
    tree_pinching = true
    tree_press = null
  else:
   tree_touches.erase(e.index)
   if tree_touches.is_empty(): tree_pinching = false
  return
 if e is InputEventScreenDrag and tree_touches.has(e.index):
  var before = tree_touches.values()
  tree_touches[e.index] = e.position
  if before.size() == 2:
   var after = tree_touches.values()
   var distance = before[0].distance_to(before[1])
   if distance > 1: scale_tree(tree_zoom * after[0].distance_to(after[1]) / distance, (after[0] + after[1]) * 0.5)
  return
 if tree_pinching: return
 if e is InputEventMagnifyGesture:
  scale_tree(tree_zoom * e.factor, e.position)
  return
 if not (e is InputEventMouseMotion or e is InputEventMouseButton): return
 var local = (e.position - tree_pan) / tree_zoom
 var hit = ""
 for name in tree_cards:
  if Rect2(tree_cards[name][0].position - Vector2(12, 0), Vector2(sim.lore.CARD + 24, sim.lore.CARD + 20)).has_point(local):
   hit = name
   break
 if e is InputEventMouseMotion:
  if tree_press != null and e.button_mask:
   if tree_drag or tree_press.distance_to(e.position) > 6:
    tree_drag = true
    halt_tree()
    tree_pan += e.relative
    tree_canvas.position = tree_pan
    place_heads()
    tree_focus("")
  else:
   view.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hit else Control.CURSOR_ARROW
   tree_focus(hit)
 elif e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
  if e.pressed: scale_tree(tree_zoom * (1.14 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.14), e.position)
 elif e.pressed:
  tree_press = e.position
  tree_drag = false
 else:
  var click = tree_press != null and not tree_drag
  tree_press = null
  if click and hit and e.button_index == MOUSE_BUTTON_RIGHT and hit not in sim.p.tech: learn_tech(hit)
  elif click: click_tech(hit, e.position)

func scale_tree(value, mid):
 halt_tree()
 var old = tree_zoom
 tree_zoom = clampf(value, minf(0.35, minf(988.0 / tree_map.size.x, TREE_TALL / tree_map.size.y)), 2.0)
 tree_pan = mid - (mid - tree_pan) * (tree_zoom / old)
 tree_canvas.scale = Vector2.ONE * tree_zoom
 tree_canvas.position = tree_pan
 place_heads()

func show_detail(name):
 if not is_instance_valid(tree_dialog): return
 if is_instance_valid(tech_box): tech_box.queue_free()
 tech_detail(tree_dialog, tree_ctx, name)

func draw_links(canvas, p):
 if canvas != tree_canvas: return
 var focus = tree_hover if tree_hover else tree_sel
 for lane in tree_map.lanes:
  var era = sim.era_of(lane[0])
  canvas.draw_rect(Rect2(lane[1], 0, lane[2], tree_map.size.y), Color(ERA_INK[era], 0.13 if lane[0] % 2 else 0.085))
  if lane[0] == p.age: canvas.draw_rect(Rect2(lane[1], 0, lane[2], tree_map.size.y), Color("2f7f8450"))
  if lane[1] <= 0: continue
  # A thin line between two ages, and a broad one where two eras meet, half in the colour of each.
  var fresh = era != sim.era_of(lane[0] - 1)
  if not fresh:
   canvas.draw_line(Vector2(lane[1], 0), Vector2(lane[1], tree_map.size.y), Color(ui.GOLD, 0.4), 2.0)
   continue
  canvas.draw_rect(Rect2(lane[1] - 7, 0, 7, tree_map.size.y), Color(ERA_INK[era - 1], 0.9))
  canvas.draw_rect(Rect2(lane[1], 0, 7, tree_map.size.y), Color(ERA_INK[era], 0.9))
 # The whole way that leads to the chosen card goes on top.
 var way = {}
 var step = focus
 while step != "":
  way[step] = true
  step = sim.lore.nodes[step].needs[0] if sim.lore.nodes[step].needs else ""
 for lit in [false, true]:
  for name in tree_cards:
   for src in sim.lore.nodes[name].needs.slice(0, 1):
    if (name == focus or src == focus or way.has(name)) != lit: continue
    var col = ui.PALE if lit else (ui.GOLD if name in p.tech or name in tree_road else (ui.SEA if src in p.tech else Color("649f9f")))
    if tree_filter_hidden(name) and tree_filter_hidden(src): col.a *= 0.25
    canvas.draw_polyline(tree_map.paths[name], col, 3.0 if lit else 2.0, true)
 # Under the pointer, dots run straight to the card: gold from all that it requires, blue to all that it leads to.
 # Its first requirement needs none, since the drawn line already joins the two.
 if not tree_hover: return
 for e in sim.lore.nodes[tree_hover].needs.map(func(k): return [k, tree_hover, ui.GOLD, k]) + sim.lore.leads_to(tree_hover).map(func(k): return [tree_hover, k, TREE_NEXT, k]):
  if sim.lore.nodes[e[1]].needs[0] != e[0]: canvas.draw_multiline(sim.lore.straight(e[0], e[1]), e[2], 4.0)
  canvas.draw_style_box(ui.box(Color.TRANSPARENT, e[2], 9, 2), Rect2(tree_cards[e[3]][0].position, Vector2.ONE * sim.lore.CARD).grow(4))

func tree_filter_hidden(name):
 var p = sim.p
 var entry = tree_cards.get(name)
 if entry == null: return false
 var n = sim.lore.nodes[name]
 if tree_query and not (tree_query.to_lower() in name.to_lower() or tree_query.to_lower() in n.opens.to_lower()): return true
 return false

func tint_tree(_ctx):
 for name in tree_cards:
  tree_cards[name][0].modulate.a = 0.2 if tree_filter_hidden(name) else 1.0
 if is_instance_valid(tree_canvas): tree_canvas.queue_redraw()

func zoom_tree(step):
 scale_tree(tree_zoom * (1.2 if step > 0 else 1.0 / 1.2), Vector2(510, TREE_TALL * 0.5))

func select_tech(name):
 tree_sel = name
 rebuild()

func tree_text_height(label):
 var font = label.get_theme_font("font")
 var size = label.get_theme_font_size("font_size")
 var lines = font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, 250, size, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
 label.size.y = ceilf(lines.y * 1.18) + 4
 return label.size.y

## What gives the technology away, how far that has come, and what others have told of it. Returns the next free row.
func discovery_detail(body, name, ctx, row):
 var S = sim.Sparks
 var p = sim.p
 if not S.ROWS.has(name): return row
 var made = S.made(p, name)
 var known = name in p.tech
 ui.rule(body, 5, row, 258)
 ui.txt(body, "DISCOVERY", 6, row + 6, 120, 22, 13, ui.GOLD)
 ui.txt(body, "Made" if made else ("Never made" if known else "Worth %d science" % roundi(sim.lore.price(name) * 0.5)), 126, row + 6, 138, 22, 13, ui.GOLD if made else ui.SEA, false, 2)
 if made: ui.icon(body, "Idea", 96, row + 6, 20, ui.GOLD)
 row += 30
 if made:
  # What it asked for stays on the card, with the way it was made.
  var via = p.found[name].get("via", "")
  var asked = ui.txt(body, ("✓  " if not via else "") + S.words(sim, name), 6, row, 258, 0, 14, ui.MUTED if via else ui.TEXT, false, 0, true)
  row += tree_text_height(asked)
  ui.txt(body, ("BY TRANSMISSION" if via else "BY YOUR OWN DISCOVERY") + "   ·   TURN %d" % p.found[name].get("turn", 0), 6, row, 258, 22, 12, ui.GOLD if via else ui.SEA)
  row += 22
  var how = ui.txt(body, via.left(1).to_upper() + via.substr(1) if via else "Your own people did it", 6, row, 258, 0, 14, ui.SEA, false, 0, true)
  return row + tree_text_height(how) + 8
 var c = S.count(sim, p, name, ctx)
 var ask = ui.txt(body, S.words(sim, name) + ("" if c[1] == 1 or known else "   ·   %d of %d" % c), 6, row, 258, 0, 14, ui.MUTED if known else ui.TEXT, false, 0, true)
 row += tree_text_height(ask)
 if not known and c[1] > 1:
  ui.meter(body, 6, row, 252, float(c[0]) / c[1], ui.SEA)
  row += 10
 if known: return row + 6
 # What other peoples have passed on of it, from the first turn on.
 var word = sim.lore.contact(p, name)
 var now = S.stream(sim, p).filter(func(r): return r.k == name)
 var rate = now.reduce(func(n, r): return n + r.n, 0.0) / S.FULL * 100.0
 var line_ = ui.txt(body, "Transmission   ·   %d%%%s" % [int(word * 100.0), "   ·   +%d%% a turn" % maxi(1, roundi(rate)) if rate > 0.0 else ""], 6, row, 258, 0, 14, ui.GOLD, false, 0, true)
 line_.mouse_filter = Control.MOUSE_FILTER_STOP
 var tip = "Peoples who know %s pass its discovery on through trade, migrants, faith, culture, alliances, embassies, open borders, near borders and war. City states do too, by trade or to their suzerain" % name
 for r in now: tip += "\n%s   ·   +%d%% a turn   ·   %s" % [sim.label(r.other.id), maxi(1, roundi(r.n / S.FULL * 100.0)), ", ".join(r.all.map(func(k): return S.TIES[k]))]
 line_.tooltip_text = tip
 row += tree_text_height(line_)
 ui.meter(body, 6, row, 252, word, ui.GOLD)
 row += 10
 if not sim.lore.open(p, name):
  var line = ui.txt(body, "It can be made once this age is open", 6, row, 258, 0, 14, ui.MUTED, false, 0, true)
  row += tree_text_height(line)
 return row + 6

## Tell of discoveries just made, all of them in one line.
func tell_sparks():
 var fresh = sim.sparked.filter(func(e): return e[0] == sim.p.id)
 if fresh.is_empty() or sim.active >= sim.humans: return
 sim.sparked.clear()
 toast("Discovery: half of %s is learned" % fresh[0][1] if fresh.size() == 1 else "%d discoveries   ·   %s" % [fresh.size(), ", ".join(fresh.map(func(e): return e[1]))])

func tech_detail(d, ctx, name = ""):
 var p = sim.p
 var lore = sim.lore
 if name == "": name = tree_sel
 var n = lore.nodes[name]
 var box = ui.panel(d, 1056, 82, 300, 656, Color("12363966"), ui.LINE, 3)
 tech_box = box
 ui.block(box, 1, 1, 298, 4, ui.SEA)
 ui.icon(box, "../knowledge/" + n.icon, 16, 16, 48, ui.SEA)
 ui.txt(box, name, 74, 5, 220, 48, 16 if name.length() > 15 else 19, ui.PALE, true, 0, true)
 ui.txt(box, sim.AGES[n.age] + " Age", 74, 51, 216, 22, 14, ui.SEA)
 var scroll = ui.put(box, ScrollContainer.new(), 10, 78, 284, 474, true)
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 var body = Control.new()
 scroll.add_child(body)
 body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 var description = ui.txt(body, n.opens, 6, 0, 258, 0, 14, ui.TEXT, false, 0, true)
 var row = tree_text_height(description) + 8
 var known = name in p.tech
 var st = lore.status(sim, p, name, ctx)
 var going = lore.begun(p, name) and not known
 var span_ = lore.turns(sim, p, name)
 var lasts = "%d turn%s" % [span_, "" if span_ == 1 else "s"]
 ui.txt(body, "Known" if known else ("Researched %d%%   ·   %s left" % [roundi(100 * lore.done(p, name)), lasts]) if going else ("Ready to research" if st[0] else ("Needs an earlier technology" if st[1] else ("In the future" if lore.open(p, name) else "Opens after the %s Age" % sim.AGES[lore.gate_age(name)]))), 6, row, 258, 24, 16, ui.SEA if known or going or st[0] else ui.MUTED)
 row += 30
 ui.rule(body, 5, row, 258)
 ui.txt(body, "COST", 6, row + 6, 120, 22, 13, ui.GOLD)
 if not known: ui.txt(body, "%s of research" % lasts, 126, row + 6, 138, 22, 13, ui.SEA, false, 2)
 ui.txt(body, "%d science" % lore.price(name) if known or not going else "%d of %d science" % [roundi(lore.done(p, name) * lore.price(name)), lore.price(name)], 6, row + 28, 258, 24, 14, ui.TEXT)
 row += 58
 if lore.early_words(sim, name):
  var early = ui.txt(body, lore.early_words(sim, name), 6, row - 4, 258, 0, 13, Color("f0a464"), false, 0, true)
  row += tree_text_height(early) + 4
 row = discovery_detail(body, name, ctx, row)
 ui.rule(body, 5, row, 258)
 ui.txt(body, "REQUIRES", 6, row + 6, 258, 22, 13, ui.GOLD)
 row += 30
 var lines = lore.explain(sim, p, name, ctx)
 if lines.is_empty(): lines = [[true, "Nothing: this is where knowledge begins"]]
 if known: lines = lines.map(func(l): return [true, l[1]])
 for line in lines:
  var label = ui.txt(body, ("✓  " if line[0] else "✗  ") + line[1], 6, row, 258, 24, 14, ui.SEA if line[0] else Color("e9a9a0"), false, 0, true)
  row += maxf(24, tree_text_height(label)) + 2
 ui.rule(body, 5, row + 4, 258)
 ui.txt(body, "LEADS TO", 6, row + 10, 258, 22, 13, ui.GOLD)
 var next = lore.leads_to(name)
 var list = ui.txt(body, ", ".join(next) if next else "The last technology of all", 6, row + 32, 258, 0, 14, ui.TEXT, false, 0, true)
 row += tree_text_height(list) + 44
 var opens = lore.unlocks(sim, name)
 if opens:
  ui.rule(body, 5, row, 258)
  ui.txt(body, "UNLOCKS", 6, row + 6, 258, 22, 13, ui.GOLD)
  var items = ui.txt(body, ", ".join(opens), 6, row + 31, 258, 0, 14, ui.TEXT, false, 0, true)
  row += tree_text_height(items) + 40
 var effect = n.effect
 if effect[0] in ["land", "sea", "pow"] and effect[1]:
  var names={"food":"food per settlement","prod":"production per settlement","gold":"gold per settlement","cult":"0% influence per settlement","sch":"science per settlement","pow":"power for every combat unit","sea":"movement at sea","land":"movement on land"}
  ui.txt(body,"Lasting  +%d%s%s"%[effect[1],"" if effect[0]=="cult" else " ",names.get(effect[0],effect[0])],6,row,268,36,14,ui.PALE,false,0,true)
  row += 40
 body.custom_minimum_size = Vector2(264, row + 8)
 if not known and not (st[0] or going):
  # Out of reach today, yet it can be aimed at: everything on the way to it is researched first.
  var road = lore.road_to(p, name)
  if name in p.get("ahead", []): ui.btn(box, "Remove from the queue", 11, 606, 278, 38, queue_tech.bind(name), 0, "Research goes on with what is in hand")
  else: ui.btn(box, "Queue   ·   %d technolog%s" % [road.size(), "y" if road.size() == 1 else "ies"], 11, 606, 278, 38, queue_tech.bind(name), 1, "Researches in turn:\n" + "  ›  ".join(road.slice(0, 12)) + ("  › …" if road.size() > 12 else ""))
 elif not known:
  var goal = p.target == name
  var can = st[0] or going
  ui.btn(box, "Researching" if going and goal else ("Take it up again" if going else "Research"), 11, 606, 278, 38, learn_tech.bind(name) if can and not (going and goal) else Callable(), 1 if can else 4, "Your cities' science goes into it each turn" if can else "Its requirements are not met yet")

## Put a discovery at the end of the road, or take it off again.
func queue_tech(k):
 if k in sim.p.get("ahead", []):
  sim.unqueue_study(k)
  toast(k + " is out of the queue")
 else:
  var msg = sim.queue_study(k)
  if msg: return toast(msg)
  sfx("select")
  toast("Queued: %s   ·   first %s" % [k, sim.p.target])
 tree_sel = k
 decided()

func learn_tech(k):
 # What cannot be studied yet goes into the queue, with all that leads to it.
 if not sim.lore.begun(sim.p, k) and not sim.lore.status(sim, sim.p, k, sim.lore.context(sim, sim.p))[0] and sim.lore.nodes.has(k): return queue_tech(k)
 var msg = sim.study(k)
 if msg: toast(msg); return
 sfx("select")
 toast("Research begins: " + k)
 tree_pan = null
 tree_sel = k
 decided()

func pick_tech(k):
 sim.p.target = k
 sim.p.suggested = ""
 toast("Goal: " + k)
 decided()

const Arms = preload("res://src/heraldry.gd")
const State = preload("res://src/ui/state.gd")
var culture_tab = 0
var victory_tab = 0
func culture(): State.culture(self)

func adopt(kind):
 sim.p.trad[page] = kind
 sfx("camp")
 decided()

func legends(): preload("res://src/ui/legends.gd").show(self)

func person_act():
 use_person(actor.person)
 if actor and actor not in sim.units: select(-1)

## Answer someone who has been earned: welcome them, or let them go for gold.
func welcome_person(k):
 sim.Greats.claim(sim, sim.p, k)
 sfx("discover")
 update_map(true)
 # They arrive in a scene of their own, and the cards come back after it.
 visiting = k
 open("Person")

func pass_person(k):
 var gold = sim.Greats.pass_on(sim, sim.p, k)
 sfx("trade")
 toast("%s goes on their way%s" % [k, "   ·   +%d gold" % gold if gold else ""])
 rebuild()

func use_person(k):
 if sim.PEOPLE[k][0] == "Prophet":
  if not Faiths.closed(sim, sim.p):
   # Only the prophet's own ability opens the rites, on ground where it can be used.
   for u in sim.troops(sim.active): if u.get("person", "") == k and actor != u: return focus_unit(u)
   if actor and actor.get("person", "") == k and sim.person_ready(actor): return toast(sim.person_ready(actor))
   ordaining = k
   faith_tab = 0
   return open("Religion")
  if actor and actor.get("person", "") == k: return preach()
  for u in sim.troops(sim.active): if u.get("person", "") == k: return focus_unit(u)
  return
 sim.use_person(k)
 sfx("discover")
 decided()
 var shown = work_scenes()
 if shown:
  close()
  play_scenes(shown)

const Faiths = preload("res://src/religion.gd")
## The rites being chosen for a new religion, and how far each list is scrolled.
var rite = {}
## The prophet whose ability was used, until the choice is made or the window closes.
var ordaining = ""
## The prophet who may found or reform now, or "".
func ordained():
 if ordaining == "" or ordaining not in sim.p.people or Faiths.closed(sim, sim.p): return ""
 for u in sim.troops(sim.active): if u.get("person", "") == ordaining and sim.person_ready(u): return ""
 return ordaining
var rite_scroll = {}

func religion():
 if sim.p.faith: faith_view()
 else: faith_founding()

func pick_rite(key, value):
 rite[key] = value
 if key == "mark": rite.name = value if Faiths.MARKS[value][1] else ""
 rebuild()

## A scrolling column of choices: [name, effect, icon key or "", state]. States: 0 open, 1 chosen, 2 unavailable.
func rite_list(d, key, x, y, w, h, rows, act):
 # Every row is as tall as the longest words in the list ask for.
 var tall = 74
 for r in rows:
  var high = ui.BODY.get_multiline_string_size(r[1], HORIZONTAL_ALIGNMENT_LEFT, w - (86 if r[2] else 38), 13).y
  # A label leaves 3 between its lines.
  tall = maxi(tall, ceili(high + 3 * roundi(high / ui.BODY.get_height(13))) + 38)
 var body = ui.scroll(d, x, y, w, h, rows.size() * tall)
 var sc = body.get_parent()
 sc.get_v_scroll_bar().value_changed.connect(func(v): rite_scroll[key] = v)
 (func(): sc.scroll_vertical = rite_scroll.get(key, 0)).call_deferred()
 for j in rows.size():
  var row = rows[j]
  var b = ui.btn(body, "", 0, j * tall, w - 20, tall - 5, act.bind(row[0]) if row[3] == 0 and act.is_valid() else Callable(), 3 if row[3] == 1 else 0, row[1])
  var left = 10
  if row[2]:
   ui.icon(b, Emblems.of(row[2]), 9, 14, 40, ui.GOLD if row[3] == 1 else ui.PALE)
   left = 58
  ui.txt(b, row[0], left, 3, w - 28 - left, 25, 15, ui.PALE, false)
  ui.txt(b, row[1], left, 27, w - 28 - left, tall - 36, 13, ui.SEA if row[3] == 1 else ui.MUTED, false, 0, true)

func faith_founding():
 var d = frame("Found a Religion", 1260, 740)
 var who = ordained()
 var waits = Faiths.prophet(sim, sim.p)
 if not rite: rite = {"mark": "", "name": "", "belief": "", "site": "", "unit": ""}
 if rite.mark and Faiths.holder(sim, rite.mark) >= 0: rite.mark = ""
 ui.txt(d, "%s will carry your word. Choose a symbol, a belief, a house of worship and a holy unit." % who if who else ("Plan your faith now, then use the ability of %s to found it." % waits if waits else "Plan your faith now. A great prophet must join your people to found it."), 30, 82, 1200, 30, 17, ui.SEA if who else ui.GOLD, false, 1)
 ui.txt(d, "SYMBOL AND NAME", 28, 118, 340, 26, 14, ui.GOLD)
 var j = 0
 for real in [true, false]:
  ui.txt(d, "Historical" if real else "Your own creation   ·   you choose the name", 28, 144 if real else 368, 340, 22, 13, ui.MUTED)
  j = 0
  for k in Faiths.MARKS:
   if Faiths.MARKS[k][1] != real: continue
   var owner = Faiths.holder(sim, k)
   var on = rite.mark == k
   var b = ui.btn(d, "", 28 + (j % 5) * 68, (168 if real else 392) + int(j / 5) * 66, 62, 60, pick_rite.bind("mark", k) if owner < 0 else Callable(), 3 if on else 0, k + ("   ·   kept by " + sim.label(owner) if owner >= 0 else ""))
   ui.icon(b, Emblems.of(k), 11, 10, 40, ui.LINE if owner >= 0 else (ui.GOLD if on else ui.PALE))
   j += 1
 var own = rite.mark != "" and not Faiths.MARKS[rite.mark][1]
 ui.txt(d, "NAME OF YOUR RELIGION" if own else "RELIGION", 28, 530, 336, 24, 13, ui.GOLD)
 if own:
  var line = ui.put(d, LineEdit.new(), 28, 556, 334, 42, true)
  line.placeholder_text = rite.mark
  line.tooltip_text = "Leave it empty to call your faith %s" % rite.mark
  line.max_length = 28
  line.text = rite.name
  line.add_theme_font_override("font", ui.BODY)
  line.add_theme_font_size_override("font_size", 18)
  line.text_changed.connect(func(t): rite.name = t)
 else: ui.txt(d, rite.mark if rite.mark else "Choose a symbol", 28, 556, 336, 42, 23, ui.PALE, true)
 var state = func(key, k): return 1 if rite[key] == k else 0
 ui.txt(d, "FIRST BELIEF   ·   TIER I", 388, 118, 270, 26, 14, ui.GOLD)
 rite_list(d, "belief", 388, 146, 274, 514, Faiths.BELIEFS.keys().filter(func(k): return Faiths.tier(k) == 1).map(func(k): return [k, Faiths.BELIEFS[k][0] + ". " + sim.Gifts.words("BELIEFS", k), k, state.call("belief", k)]), func(k): pick_rite("belief", k))
 ui.txt(d, "HOUSE OF WORSHIP", 674, 118, 270, 26, 14, ui.GOLD)
 rite_list(d, "site", 674, 146, 280, 514, Faiths.SITES.keys().map(func(k): return [k, Faiths.SITES[k][0], k, state.call("site", k)]), func(k): pick_rite("site", k))
 ui.txt(d, "HOLY UNIT", 966, 118, 270, 26, 14, ui.GOLD)
 rite_list(d, "unit", 966, 146, 280, 514, Faiths.UNITS.keys().map(func(k): return [k, Faiths.UNITS[k][0], k, state.call("unit", k)]), func(k): pick_rite("unit", k))
 ui.btn(d, "Found this religion" if who else ("Go to " + waits if waits else "Awaiting a prophet"), 430, 676, 400, 48, found_faith if who else (use_person.bind(waits) if waits else Callable()), 1 if who or waits else 0, "", 20, true)

func found_faith():
 var why = Faiths.check(sim, sim.p, rite)
 if not why: why = sim.use_person(ordained(), "", rite) if ordained() else "Use the ability of a great prophet to found a religion"
 if why:
  toast(why)
  return
 rite = {}
 ordaining = ""
 sfx("dawn")
 toast(sim.p.faith + " is founded")
 update_map(true)
 decided()

func faith_view():
 var p = sim.p
 var d = frame(p.faith, 1180, 720)
 var who = ordained()
 var waits = Faiths.prophet(sim, p)
 var all = sim.cities.filter(func(c): return c.owner < sim.players.size() and c.faith.get(p.id, 0) * 2 >= c.pop)
 var souls = 0
 for c in sim.cities: souls += c.faith.get(p.id, 0)
 # Worlds and alien peoples who keep the faith are counted with the settlements.
 var far = sim.Heavens.places(sim, p).filter(func(k): return sim.Heavens.faithful(p, k)) if sim.Heavens.away(sim, p) else []
 var kin = sim.Heavens.state(p).flock.keys().filter(func(k): return sim.Heavens.state(p).flock[k] >= 50.0) if sim.Heavens.away(sim, p) else []
 souls += sim.Heavens.followers(sim, p)
 ui.icon(d, Emblems.of(p.mark) if p.mark else "Religion", 122, 92, 110, ui.GOLD)
 ui.fit(ui.txt(d, "%d followers   ·   leads in %d settlement%s%s" % [souls, all.size() + far.size(), "" if all.size() + far.size() == 1 else "s", " and %d alien people%s" % [kin.size(), "" if kin.size() == 1 else "s"] if kin else ""], 24, 208, 310, 26, 15, ui.TEXT, false, 1), 306)
 var cards = [["HOUSE OF WORSHIP", p.site, Faiths.SITES.get(p.site, [""])[0]], ["HOLY UNIT", p.holy, Faiths.UNITS.get(p.holy, [""])[0]]]
 for i in 2:
  if not cards[i][1]: continue
  var box = ui.panel(d, 24, 244 + i * 104, 312, 96, ui.BLUE, ui.LINE)
  ui.icon(box, Emblems.of(cards[i][1]), 12, 24, 48, ui.PALE)
  ui.txt(box, cards[i][0], 74, 4, 230, 20, 12, ui.GOLD)
  ui.txt(box, cards[i][1], 74, 22, 230, 26, 16, ui.PALE)
  ui.txt(box, cards[i][2], 74, 47, 230, 44, 13, ui.MUTED, false, 0, true)
 ui.txt(d, "BELIEFS   ·   %d OF %d" % [p.belief.size(), Faiths.LIMIT], 24, 454, 312, 24, 14, ui.GOLD)
 for i in Faiths.LIMIT:
  var held = p.belief[i] if i < p.belief.size() else ""
  var box = ui.panel(d, 24, 482 + i * 72, 312, 66, ui.BLUE if held else ui.INK, ui.SEA if held else ui.LINE, 3, false)
  box.mouse_filter = Control.MOUSE_FILTER_PASS
  if held: box.tooltip_text = Faiths.BELIEFS.get(held, [""])[0]
  ui.icon(box, Emblems.of(held) if held else "Lock", 14, 17, 32, ui.GOLD if held else ui.MUTED)
  ui.txt(box, held if held else "Tier " + Faiths.TIERS[i], 62, 0, 244, 66, 16, ui.PALE if held else ui.MUTED)
 for j in 2: ui.btn(d, ["Beliefs", "Relics"][j], 356 + j * 146, 80, 138, 36, func(): faith_tab = j; rebuild(), 3 if faith_tab == j else 0, "", 16)
 if faith_tab == 1:
  relics(d)
  return
 var full = Faiths.closed(sim, p)
 var next = Faiths.next_tier(p)
 var note = full if full else ("%s can add a belief of tier %s" % [who, Faiths.TIERS[next - 1]] if who else ("Use the ability of %s to add a belief" % waits if waits else "A great prophet brings the next belief   ·   one each era"))
 ui.txt(d, note, 660, 84, 496, 32, 15 if note.length() < 70 else 13, ui.SEA if who and not full else ui.MUTED, false, 2)
 var shown = faith_tier if faith_tier >= 0 else next - 1
 for i in Faiths.LIMIT: ui.btn(d, "Tier " + Faiths.TIERS[i], 356 + i * 268, 124, 262, 34, func(): faith_tier = i; rebuild(), 3 if i == shown else 0, "", 15)
 var can = who and not full and shown == next - 1
 rite_list(d, "reform%d" % shown, 356, 168, 800, 524, Faiths.BELIEFS.keys().filter(func(k): return Faiths.tier(k) == shown + 1).map(func(k): return [k, Faiths.BELIEFS[k][0] + ". " + sim.Gifts.words("BELIEFS", k), k, 1 if k in p.belief else 0]), believe if can else Callable())

## Every relic and its quest. One can be followed at a time; the first people to finish keeps the relic.
var faith_tab = 0
var faith_tier = -1
func relics(d):
 var p = sim.p
 var T = sim.Treasures
 var done = T.finished(p)
 var now = sim.Greats.quest(p, "relic_deeds")
 ui.txt(d, "%d of %d relics   ·   %s" % [done.size(), T.RELICS.size(), "your quest: " + now if now else "seek one if you like"], 660, 84, 496, 32, 16, ui.GOLD, false, 2)
 var keys = T.RELICS.keys()
 var band = func(k): return 0 if k == now else (1 if not sim.legends.has(k) else (2 if sim.legends[k] == p.id else 3))
 var place = {}
 for k in keys: place[k] = band.call(k) * 100 + place.size()
 keys.sort_custom(func(x, y): return place[x] < place[y])
 var a = ui.scroll(d, 356, 126, 800, 520, ceili(keys.size() / 2.0) * 172)
 keep_scroll(a)
 for j in keys.size():
  var k = keys[j]
  var owner = sim.legends.get(k, -1)
  var mine = owner == p.id
  var b = ui.panel(a, j % 2 * 392, int(j / 2) * 172, 384, 164, ui.BLUE if mine or k == now else ui.INK, ui.GOLD if mine or k == now else ui.LINE, 3, false)
  var pic = ui.put(b, TextureRect.new(), 10, 10, 144, 144)
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
  pic.texture = load(T.shown(k))
  if not mine: pic.modulate = Color(0.55, 0.6, 0.62)
  b.mouse_filter = Control.MOUSE_FILTER_PASS
  b.tooltip_text = T.about(k)
  ui.fit(ui.txt(b, k, 166, 8, 210, 26, 16, ui.PALE, true, 0), 206)
  var got = sim.Greats.peek(p, "relic_deeds", k)
  var plan = sim.Greats.plan(sim, p, "relic_deeds", k)
  for s in 3:
   var far = sim.Greats.count(sim, p, "relic_deeds", plan[s]) if k == now and s == got.find(false) else []
   ui.fit(ui.txt(b, ("✓  " if got[s] or mine else "%d  " % (s + 1)) + sim.Greats.words(plan[s]) + ("   ·   %d of %d" % far if far else ""), 166, 36 + s * 25, 210, 24, 13, ui.SEA if got[s] or mine else (ui.TEXT if s == got.find(false) or k != now else ui.MUTED)), 206)
  var home = work_home(k) if mine else null
  if not mine and owner < 0:
   if k == now:
    ui.txt(b, "Your quest", 166, 120, 104, 32, 15, ui.GOLD, true)
    ui.btn(b, "Cancel", 274, 120, 98, 34, preload("res://src/ui/legends.gd").leave.bind(self, "relic_deeds"), 5, "Give up this quest. Steps already done are kept if you take it up again", 15)
   else:
    var why = sim.Greats.refuse(sim, p, "relic_deeds", k)
    ui.btn(b, "Seek", 166, 120, 206, 34, preload("res://src/ui/legends.gd").seek.bind(self, "relic_deeds", k) if not why else Callable(), 1 if not now and not why else 0, why if why else "Follow this quest" + (" instead of " + now if now else ""), 15)
   continue
  var state = ("Kept in " + home.name if home else "In storage   ·   build a temple or museum") if mine else "Held by " + sim.label(owner)
  ui.txt(b, state, 166, 114, 210, 42, 13, ui.SEA if mine else ui.MUTED, false, 0, true)

## A later prophet reforms the faith with this belief.
func believe(key):
 var why = sim.use_person(ordained(), key) if ordained() else "Use the ability of a great prophet to add a belief"
 if not why: ordaining = ""
 toast(why if why else "Reformation   ·   your faith now holds " + key)
 if not why: sfx("discover")
 update_map(true)
 if not why: decided()

var bank_sum = 20
func bank(n):
 var why = sim.Economy.Bank.move(sim, sim.p, n)
 if why: toast(why)
 else: sfx("trade" if n else "tap")
 rebuild()
func loan(n):
 var why = sim.Economy.Bank.borrow(sim, sim.p, n) if n > 0 else sim.Economy.Bank.repay(sim, sim.p, -n)
 if why: toast(why)
 else: sfx("trade")
 rebuild()

func government():
 if gov_tab=="Governors":
  var d=frame("Government",1120,782)
  gov_tabs(d)
  Realm.governors(self,d)
  return
 State.government(self)

func gov_tabs(d):
 for j in 2:
  var k=["Government","Governors"][j]
  var tab=ui.btn(d,k,28+j*142,18,136,34,func():gov_tab=k;rebuild(),3 if gov_tab==k else 0,"",15)
  if k=="Governors" and sim.Governors.waiting(sim,sim.p):ui.alert(tab,126,6)

func slots_text(k):
 var n=sim.policy_slots(sim.p,k)
 return "%d policy slot%s"%[n,"" if n==1 else "s"]

## New governments still on offer. They wait in the Government window; the turn button asks for the choice.
func new_govs():
 var p=sim.p
 return p.get("gov_offer",[]).filter(func(k):return k!=p.gov and not sim.gov_past(k)) if p.gov else []

func to_government(tab="Government"):
 gov_tab=tab
 open("Government")

func keep_government():
 sim.keep_gov()
 toast("The %s stands"%sim.p.gov)
 rebuild()

func early_policies():
 var msg=sim.open_policies()
 if msg:toast(msg)
 rebuild()

func set_gov(k):
 # A reform that would bring turmoil asks for a second press.
 if not sim.gov_is_free(k) and confirming!=-1000-sim.GOVS.keys().find(k):
  confirming=-1000-sim.GOVS.keys().find(k)
  toast("Changing now brings turmoil. Press %s again to go ahead."%k)
  return
 confirming=-1
 var msg = sim.change_gov(k)
 if msg: toast(msg)
 else:
  sfx("gavel")
  return governed()
 rebuild()

## A government is settled once no policy slot waits for a choice.
func governed():
 modal = "Government"
 if news("Government"): rebuild()
 else: decided()

## A seat waiting for a city to be clicked on the map: "capital", or the governor to be posted. Nothing otherwise.
var seating=null
func pick_seat(who):
 if mode=="surface":lift_off()
 if mode!="play":leave_solar()
 modal=""
 study_open=false
 select(-1,false)
 seating=who
 # The middle of all the cities, from far enough out to see every one, as far as the globe allows.
 var mine=seat_towns(who)
 var mid=mine.reduce(func(v,c):return v+sim.world.tiles[c.at].p,Vector3.ZERO)
 var heart=home()
 if mid.length()>.2:
  mid=mid.normalized()
  for i in sim.world.tiles.size():if sim.world.tiles[i].p.dot(mid)>sim.world.tiles[heart].p.dot(mid):heart=i
 var far=mine.reduce(func(n,c):return maxf(n,sim.world.near(heart,c.at)),0.)
 g.focus(heart)
 g.distance=clampf((far+3.)*sim.world.spacing*26.,6.,30.)
 rebuild()

func seat_towns(who):
 return sim.towns(sim.p.id).filter(func(c):return (sim.is_capital(c) or sim.capital_check(c)=="") if who is String else not sim.Siege.puppet(c) and not c.has("razing"))

func leave_seat():
 var who=seating
 seating=null
 if who is String:rebuild()
 else:to_government("Governors")

func take_seat(at):
 var near=seat_towns(seating).filter(func(c):return c.at==at or at in c.get("urban",[]))
 if near.is_empty() and at>=0:near=seat_towns(seating).filter(func(c):return c.at in sim.world.tiles[at].adj)
 if near.is_empty():
  var c=sim.city_at(at) if at>=0 else null
  toast(sim.capital_check(c) if seating is String and c and c.owner==sim.p.id else "Click one of your marked cities")
  return
 if seating is String:return settle_capital(near[0].at)
 var who=seating
 seating=null
 Realm.post(self,who,near[0])
 if who.city==near[0].at:toast("%s governs %s%s"%[who.name,near[0].name,"" if who.ready<=sim.turn else "   ·   in office in %d turns"%(who.ready-sim.turn)])

## The cities to choose from, each with what speaks for it, and a line that says what the click will do.
func seat_marks():
 for c in seat_towns(seating):
  atlas.site_marks[c.at]=""
  var v=sim.income(c)
  var chief=sim.Governors.of(sim,c)
  atlas.site_notes[c.at]=c.name+"   ·   "+(("%d residents   ·   %d industry   ·   %d science"%[c.pop,v[1],v[2]]+("   ·   capital" if sim.is_capital(c) else "")) if seating is String else "%d resident%s   ·   %s"%[c.pop,"" if c.pop==1 else "s",chief.name if chief else "no governor"])
 var bar=ui.panel(hud,420,726,600,64,ui.INK,ui.GOLD,4)
 bar.name="Seating"
 ui.txt(bar,"Click a city to make it the capital" if seating is String else "Click a city for %s to govern"%seating.name,18,5,440,30,20,ui.PALE,true)
 ui.txt(bar,sim.capital_terms() if seating is String else "Now in "+sim.Governors.post_name(sim,seating) if seating is String or sim.Governors.post_name(sim,seating) else "Waiting for a post",18,34,450,22,13,ui.MUTED)
 ui.btn(bar,"Cancel",482,13,104,38,leave_seat,0,"Esc",16)

func settle_capital(at):
 var c=sim.city_at(at)
 if c==null or c.owner!=sim.p.id:return
 if sim.is_capital(c):
  if sim.capital_free():sim.crown(c)
  sim.p.erase("choose_capital")
  seating=null
  close()
  return
 # A move that costs loyalty asks for a second press.
 if not sim.capital_free() and confirming!=-500000-at:
  confirming=-500000-at
  toast("%s. Click %s again to go ahead."%[sim.capital_terms(),c.name])
  return
 confirming=-1
 var msg=sim.move_capital(c)
 if msg:toast(msg);return
 seating=null
 sfx("dawn")
 close()
 g.focus(at)
 toast("%s is your capital"%c.name)
 update_map(true)
 rebuild()

func set_policy(k):
 var msg = sim.policy(k)
 if msg: toast(msg)
 if k in sim.p.policies and not msg: governed()
 else: rebuild()

## The star system on show, by its name in the galaxy. Empty for our own.
var system_in = ""
func enter_system(k):
 system_in = k if sim.galaxy.find(k) != sim.galaxy.home else ""
 mode = "galaxy"
 show_system()

func open_solar():
 system_in = ""
 show_system()

func show_system():
 if not sim.Projects.stargazing(sim.p): return
 var from_ground = mode != "solar"
 modal = ""
 mode = "solar"
 starmap.visible = false
 webmap.visible = false
 orrery.build(sim.sky(system_in), sim)
 orrery.held = fleet_sel
 orrery.visible = true
 orrery.cam.current = true
 g.visible = false
 atlas.visible = false
 if from_ground:
  body_sel = orrery.system.home_body()
  orrery.distance = 7.0
  orrery.eased = 1.2
  orrery.middle = orrery.nodes[body_sel].position
 orrery.selected = body_sel
 orrery.face_light()
 rebuild()

func open_galaxy(of = ""):
 if of == "": of = starmap.gal if mode == "solar" and system_in and sim.galaxy.place_of(system_in) == starmap.gal and starmap.galaxy == sim.galaxy else "Home galaxy"
 if of != "Home galaxy": sim.enter_galaxy(of)
 mode = "galaxy"
 g.visible = false
 atlas.visible = false
 orrery.visible = false
 webmap.visible = false
 starmap.plain = false
 starmap.build(sim.galaxy, sim, of)
 starmap.cam.h_offset = 0.0
 starmap.cam.v_offset = 0.0
 starmap.pitch = 0.95
 starmap.distance = 46.0
 starmap.visible = true
 starmap.cam.current = true
 if sim.galaxy.find(star_sel) < 0 or sim.galaxy.place_of(star_sel) != of: star_sel = sim.galaxy.systems[sim.galaxy.home].name if of == "Home galaxy" else sim.galaxy.heart(of)
 starmap.held = fleet_sel
 starmap.selected = star_sel
 rebuild()

func leave_solar():
 mode = "play"
 orrery.visible = false
 webmap.visible = false
 starmap.visible = false
 g.visible = true
 g.cam.current = true
 rebuild()

var sky_from = Vector2.ZERO
var sky_turn = false
var sky_turned = false
## With a warship in hand, a click on an enemy is an order to attack it: at once if the guns reach, and otherwise it sets
## out to fight there. Says whether the click was such an order.
func ship_attack(view, pt):
 var s = fleet_here()
 if s == null or doom_aim or not sim.Armada.warship(sim, s): return false
 var place = ""
 var unit = null
 var who = null
 var mark = view.plates.badge_at(pt)
 if mark != null and not mark.hub and not (mark.who is int and mark.who == sim.p.id):
  place = mark.place
  unit = mark.get("unit")
  who = mark.who
 elif mark == null:
  # The nearest foreign ship under the pointer, whoever keeps it.
  var close = 34.0
  var far = func(n): return INF if not is_instance_valid(n) or view.cam.is_position_behind(n.global_position) else view.cam.unproject_position(n.global_position).distance_to(pt)
  for f in sim.players: if f.id != sim.p.id and f.has("realm"): for x in f.realm.fleet: if view.crew.has(x.unit.uid) and far.call(view.crew[x.unit.uid]) < close:
   close = far.call(view.crew[x.unit.uid])
   place = "" if x.to else x.at
   unit = x.unit
   who = f.id
  for g in view.plates.guests: if far.call(g.node) < close:
   close = far.call(g.node)
   place = g.place
   unit = g.unit
   who = g.name
  # One's own ship that lies nearer is meant instead.
  for x in sim.Realms.state(sim.p).fleet: if x != s and view.crew.has(x.unit.uid) and far.call(view.crew[x.unit.uid]) < close: return false
 if unit == null: return false
 var hostile = who in sim.p.war if who is int else sim.Starfolk.hostile(sim, sim.p, who)
 if not hostile:
  toast("You are at peace with %s. Declare war in diplomacy first" % (sim.label(who) if who is int else who))
  return true
 if place == "":
  toast("It is under way. Meet it where it is bound")
  return true
 sim.Armada.aimed = unit.uid
 if s.at == place or sim.Armada.in_guns(sim, s, place): fleet_strike(place)
 else: send_fleet_to(place)
 sim.Armada.aimed = -1
 return true

func solar_input(e):
 if e is InputEventMouseButton and e.pressed and over_hud(e.position): return
 var view = starmap if mode == "galaxy" else (webmap if mode == "cosmos" else orrery)
 if e is InputEventMouseButton:
  if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and e.pressed:
   var was_ = view.distance
   view.zoom(1.12 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0.89)
   scale_wheel(e.button_index == MOUSE_BUTTON_WHEEL_DOWN, is_equal_approx(was_, view.distance))
  # The other button turns the view while it is held, and gives its orders when it is let go without having moved.
  if e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE] and e.pressed:
   sky_from = e.position
   sky_turn = true
   sky_turned = false
  if e.button_index == MOUSE_BUTTON_LEFT:
   if e.pressed:
    drag_start = e.position
    dragging = true
    dragged = false
   elif dragging:
    dragging = false
    if not dragged:
     var ship = view.pick_ship(e.position) if not fleet_aim and not doom_aim else -1
     var mark = view.plates.badge_at(e.position) if not fleet_aim and not doom_aim else null
     if ship_attack(view, e.position): return
     if mark != null and not (mark.hub and mark.place in trade_ends()) and (mark.uid >= 0 or mark.hub) and mark.who == sim.p.id: return pick_badge(mark)
     var plate = view.plates.plate_at(e.position)
     # A click on the disc of a world means the world, though a ship may pass before it.
     if ship >= 0 and mark == null and view.pick(e.position) != "" and view.on_disc(e.position, view.pick(e.position)): ship = -1
     if ship >= 0 and sim.Realms.state(sim.p).fleet.any(func(s): return s.unit.uid == ship):
      pick_fleet(ship)
      return
     var k = plate if plate else (mark.place if mark != null and mark.place else view.pick(e.position))
     if k and k in trade_ends():
      route_to(k)
      return
     if k and doom_aim:
      doom_aim = false
      doom_fire(k)
      return
     if k and (fleet_aim or Controls.order == "Left" and fleet_now() and not fleet_now().to and (k != fleet_now().at or fleet_here() and sim.Armada.warship(sim, fleet_now()) and fleet_now().get("spent", -1) != sim.turn and not sim.Armada.foes(sim, sim.p, fleet_now(), k).is_empty())):
      send_fleet_to(k)
      return
     # A click on empty sky puts the ship down.
     if not k and Controls.order == "Left" and fleet_now(): return pick_fleet(-1)
     if k:
      view.chase = false
      view.post = k if plate == "" and view.near_post(k, e.position) else ""
      place_shut = false
      hub = k if (plate or view.post) and view.plates.hubs.has(k) else ""
      if mode == "galaxy": star_sel = k
      elif mode == "cosmos": web_sel = k
      else: body_sel = k
      view.selected = k
      rebuild()
 if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE] and not e.pressed:
  var still = sky_turn and not sky_turned
  sky_turn = false
  if not still or e.button_index == MOUSE_BUTTON_MIDDLE or ship_attack(view, e.position): return
  var k = view.pick(e.position)
  if k and Controls.order == "Left": pick_place(k)
  elif k and fleet_now(): send_fleet_to(k)
 if e is InputEventMouseMotion and sky_turn:
  if not e.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
   sky_turn = false
   return
  if sky_from.distance_to(e.position) > 5: sky_turned = true
  if sky_turned: view.drag(e.relative)
  return
 if e is InputEventMouseMotion and dragging:
  if drag_start.distance_to(e.position) > 5: dragged = true
  if dragged:
   if e.shift_pressed: view.drag(e.relative)
   else: view.carry(e.relative)
 elif e is InputEventMouseMotion and fleet_now(): weigh_course(view, "" if over_hud(e.position) else view.pick(e.position))

## Down to the capital, from wherever the map stands.
func go_home():
 views_open = false
 if mode != "play": leave_solar()
 if home() >= 0:
  select(home(), false)
  g.focus(chosen)
 rebuild()

## What the travel button does with the place in hand.
func travel_words():
 match mode:
  "solar":
   var kind = sim.Realms.kind(sim, "planetary", body_sel)
   return "Down to your own cities" if kind == "Home" else ("Down to the ground there" if kind in ["Terrestrial", "Moon", "Dwarf"] else "Fly up close")
  "galaxy": return "In among its worlds" if star_way() else "Fly up close. Its worlds show once a probe has surveyed it"
 return "Into its stars" if galaxy_way() else "Fly up close. Its stars show once it has been charted"

## Any galaxy that has been charted can be gone into, star by star.
func galaxy_way(): return not sim.Doom.ruin(sim, web_sel) and (web_sel == "Home galaxy" or sim.p.get("stars", {}).get("charted", {}).has(web_sel) or sim.Armada.holds(sim, sim.p, "galactic", web_sel) or not sim.Realms.fleet_at(sim.p, "galactic", web_sel).is_empty())
func star_way():
 var i = sim.galaxy.find(star_sel)
 return i == sim.galaxy.home or i >= 0 and sim.p.stars.probed.has(star_sel) and sim.sky(star_sel).bodies.size() > 0

## Fly to the chosen body, system or galaxy, and go in where there is somewhere to go.
## Nobody has seen the whole world until something of theirs circles it.
func farthest(): return 34.0 if sim == null or "Satellite" in sim.p.projects else 11.0
## Scrolling on past the farthest a map zooms out rises to the map above; past the nearest it goes down to the one below.
## It takes a steady turn of the wheel at the limit for a second. A ring fills while it goes on; letting go or turning back
## empties it, and only reaching the limit never goes anywhere.
const PUSH = 1.0
const PUSH_GAP = 320      # how long the wheel may rest between two notches, in milliseconds
var push_dir = 0          # 1 out, -1 in
var push_time = 0.0
var push_last = 0
var push_ring
func scale_wheel(out, stuck):
 var way = 1 if out else -1
 if not stuck or push_dir and push_dir != way:
  push_dir = 0
  push_time = 0.0
  draw_push()
  if not stuck: return false
 if not scale_goal(out).is_valid(): return false
 if push_dir == 0: push_time = 0.0
 push_dir = way
 push_last = Time.get_ticks_msec()
 return false
## Where the wheel would lead from here, or an empty call.
func scale_goal(up):
 var R = sim.Realms
 match mode:
  "play": if up and sim.Projects.stargazing(sim.p): return open_solar
  "surface": if up: return close_surface
  "solar":
   if up and R.open(sim, sim.p, "stellar"): return open_galaxy
   elif not up:
    if R.kind(sim, "planetary", body_sel) == "Home": return go_home
    elif sim.surface_open(sim.p, body_sel): return open_surface.bind(body_sel)
  "galaxy":
   if up and R.open(sim, sim.p, "galactic"): return open_cosmos
   elif not up and star_way(): return enter_system.bind(star_sel)
  "cosmos": if not up and galaxy_way(): return open_galaxy.bind(web_sel)
 return Callable()
func push_on(delta):
 var goal = scale_goal(push_dir > 0)
 if Time.get_ticks_msec() - push_last > PUSH_GAP or not goal.is_valid() or modal != "" or cine: push_dir = 0
 else: push_time += delta
 if push_dir and push_time >= PUSH:
  push_dir = 0
  push_time = 0.0
  draw_push()
  return goal.call()
 if push_dir == 0: push_time = 0.0
 draw_push()
## The ring stands round the pointer, out of the way of whatever is being looked at.
func draw_push():
 if push_dir == 0 and not is_instance_valid(push_ring): return
 if not is_instance_valid(push_ring):
  var over = CanvasLayer.new()
  over.layer = 90
  add_child(over)
  push_ring = Control.new()
  push_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
  over.add_child(push_ring)
  push_ring.draw.connect(func():
   var k = clampf(push_time / PUSH, 0.0, 1.0)
   if k < 0.04: return
   var fade = smoothstep(0.04, 0.2, k)
   push_ring.draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 64, Color(0.02, 0.05, 0.09, 0.55 * fade), 6.0, true)
   push_ring.draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 64, Color(0.75, 0.88, 1.0, 0.25 * fade), 2.0, true)
   push_ring.draw_arc(Vector2.ZERO, 34.0, -PI / 2.0, -PI / 2.0 + TAU * k, 64, Color(1.0, 0.92, 0.7, fade), 3.0, true))
 push_ring.position = push_ring.get_viewport().get_mouse_position()
 push_ring.queue_redraw()

func travel():
 var to = place_now()
 var was = mode
 sfx("whoosh")
 pick_place(to)
 match mode:
  "solar": orrery.distance = maxf(0.5, orrery.size_of(to) * 2.5)
  "galaxy": starmap.distance = 5.0
  "cosmos": webmap.distance = 18.0
 if g.motion and DisplayServer.get_name() != "headless": await get_tree().create_timer(0.95).timeout
 if mode != was or place_now() != to: return
 match mode:
  "solar":
   var kind = sim.Realms.kind(sim, "planetary", to)
   if kind == "Home": go_home()
   elif sim.surface_open(sim.p, to): open_surface(to)
  "galaxy": if star_way(): enter_system(to)
  "cosmos": if galaxy_way(): open_galaxy(to)

func space_view(): return starmap if mode == "galaxy" else (webmap if mode == "cosmos" else orrery)
func space_home():
 if mode == "surface":
  var mine = sim.outposts(sim.p, body_sel)
  return surface.focus(mine[0] if mine else maxi(0, surf_tile))
 if mode == "solar" and system_in: open_solar()
 if mode == "galaxy" and starmap.gal != "Home galaxy": open_galaxy("Home galaxy")
 pick_place({"solar": sim.system.bodies[2].name, "galaxy": sim.galaxy.systems[sim.galaxy.home].name}.get(mode, "Home galaxy"))

## A fleet taken in hand shows its orders at the bottom. The map goes to where it is.
var fleet_aim = false
var bomb_pick = 0
func pick_fleet(id):
 fleet_sel = id
 fleet_aim = false
 gate_open = false
 var s = fleet_now()
 for v in [orrery, starmap, webmap]: v.held = id
 doom_aim = false
 if s == null or mode == "surface" and fleet_here(): return rebuild()
 var want = MAPS[s.scale]
 if want == "solar" and (mode != "solar" or sim.sky_of(s.at) != orrery.system): enter_system(sim.star_of(s.at))
 elif want == "galaxy" and (mode != "galaxy" or sim.galaxy.place_of(s.at) != starmap.gal): open_galaxy(sim.galaxy.place_of(s.at))
 elif want == "cosmos" and mode != "cosmos": open_cosmos()
 sfx("tap")
 pick_place(s.at)
 # The map keeps to the craft itself, wherever it is on its way.
 for v in [orrery, starmap, webmap]: v.chase = true
## To a place on any of the maps beyond the planet.
func fly_to(scale, place):
 match scale:
  "planetary": if mode != "solar" or sim.sky_of(place) != orrery.system: enter_system(sim.star_of(place))
  "stellar": if mode != "galaxy" or starmap.gal != sim.galaxy.place_of(place): open_galaxy(sim.galaxy.place_of(place))
  _: if mode != "cosmos": open_cosmos()
 pick_place(place)
var gate_open = false
func gate_step():
 gate_open = not gate_open
 rebuild()
func gate_to(k):
 gate_open = false
 var s = fleet_now()
 if s: realm_done(sim.Realms.send(sim, sim.p, s, k), "Into the gate. %s next turn" % k, "whoosh")
func fleet_aiming():
 fleet_aim = not fleet_aim
 doom_aim = false
 rebuild()
func send_fleet_to(k):
 var s = fleet_now()
 if s == null: return
 fleet_aim = false
 var A = sim.Armada
 # Sent at an enemy, it opens fire if its guns carry that far, and otherwise goes there to fight.
 var enemy = A.warship(sim, s) and not A.foes(sim, sim.p, s, k).is_empty()
 if enemy and A.in_guns(sim, s, k): return fleet_strike(k)
 var why = A.send(sim, sim.p, s, k, enemy)
 if why == "": fleet_free()
 realm_done(why, ("Bound for the enemy at " if enemy else "Course set for ") + k, "whoosh")
func fleet_halt():
 var s = fleet_now()
 if s: sim.Armada.halt(s)
 realm_done("", "It will stop at " + s.to if s else "", "tap")
## Rebuilt as what took its place, for gold.
func fleet_refit():
 var s = fleet_now()
 var msg = sim.Armada.refit(sim, sim.p, s) if s else "No craft in hand"
 realm_done(msg, "Rebuilt as %s" % s.unit.kind if s else "", "tap")
func fleet_guard():
 var s = fleet_now()
 if s:
  s.guard = not s.get("guard", false)
  s.hunt = false
  if s.guard: fleet_free()
 realm_done("", "On guard" if s and s.guard else "Guard stands down", "tap")
func fleet_combine():
 var s = fleet_now()
 if s: realm_done(sim.Bands.convoy(sim, sim.p, s), sim.unit_name(s.unit) + " formed", "select")
func fleet_disband():
 var s = fleet_now()
 if s == null: return
 if confirming != s.unit.uid:
  confirming = s.unit.uid
  return rebuild()
 confirming = -1
 sim.Realms.close_route(sim, sim.p, s)
 sim.Realms.state(sim.p).fleet.erase(s)
 pick_fleet(-1)
 redraw_realm()
func fleet_found():
 var s = fleet_now()
 if s == null: return
 var at = s.at
 var why = sim.Armada.found(sim, sim.p, s)
 if why == "":
  fleet_sel = -1
  city_tab = "Population"
 realm_done(why, "Your people settled " + at, "dawn")
const MAPS = {"planetary": "solar", "stellar": "galaxy", "galactic": "cosmos"}
## The unit in hand if it lies on the map that is open.
func fleet_here():
 var s = fleet_now()
 # On the ground of another world only settlers who came down to it take orders.
 if mode == "surface": return s if s and s.at == body_sel and s.scale == "planetary" and not s.to and sim.Realms.settler(s) else null
 if s == null or MAPS[s.scale] != mode or mode == "solar" and sim.sky_of(s.at) != orrery.system: return null
 return s
## Rings on every place one leg away, red ones on enemies, and the edge of what it can reach.
func plot_space():
 space_hover = ""
 if mode not in ["solar", "galaxy", "cosmos"]: return
 var v = space_view()
 v.clear_marks()
 var s = fleet_here()
 if s == null or modal: return
 var A = sim.Armada
 if s.to:
  if not s.has("route"): v.chart([s.at, s.to] + s.get("path", []).map(func(e): return e[0]), [maxi(1, s.due - sim.turn)] + s.get("path", []).map(func(e): return e[1] - sim.turn), Color("7deedb"))
  return
 if doom_aim:
  for k in sim.Doom.prey(sim, sim.p, s): v.mark_place(k, Color("ff5a40"), 0.00032)
  return
 v.edge(s.at, A.leap(sim, s), Color(0.49, 0.93, 0.86, 0.4))
 if A.warship(sim, s) and A.gun(sim, s) > 0.0: v.edge(s.at, A.gun(sim, s), Color(1.0, 0.4, 0.3, 0.45))
 for k in A.within(sim, s): v.mark_place(k, Color(0.49, 0.93, 0.86, 0.8), 0.00022)
 if A.warship(sim, s) and sim.p.war: for k in A.hostile(sim, sim.p, s): v.mark_place(k, Color("ff5a40"), 0.0003)
 for k in trade_ends(): v.mark_place(k, Color("ffdc78"), 0.0003)

## The way to the place under the pointer, with the turns it takes and what would come of it.
var space_hover = ""
func weigh_course(v, k):
 if k == space_hover: return
 space_hover = k
 if is_instance_valid(deal_box): deal_box.queue_free()
 deal_box = null
 var s = fleet_here()
 if s == null or s.to: return
 v.clear_trail()
 if k in trade_ends():
  deal_box = RealmUI.deal(self, s, k)
  return v.chart([s.at, k], [sim.Realms.haul(sim, s.at, k)], Color("ffdc78"))
 if k == "" or k == s.at: return
 var A = sim.Armada
 if doom_aim:
  var bar = sim.Doom.check(sim, sim.p, s, k)
  return v.chart([s.at, k], [0], Color("ff6a50") if bar == "" else Color("ffb27a"), bar if bar else "Fire on " + k)
 var enemy = A.warship(sim, s) and not A.foes(sim, sim.p, s, k).is_empty()
 if enemy and A.in_guns(sim, s, k): return v.chart([s.at, k], [0], Color("ff6a50"), A.odds(sim, sim.p, s, k))
 var path = A.way(sim, sim.p, s, k)
 var why = A.send_check(sim, sim.p, s, k, path)
 if path.is_empty(): return
 var words = why if why else ("" if sim.Realms.money(s.scale) in sim.Realms.CHARGE else "%d %s" % [A.fuel(sim, s, path.size()), sim.Realms.money(s.scale).to_lower()])
 if enemy and why == "": words = "Attack   ·   " + A.odds(sim, sim.p, s, k)
 v.chart([s.at] + path.map(func(e): return e[0]), path.map(func(e): return e[1]), Color("ffb27a") if why else (Color("ff6a50") if enemy else Color("7deedb")), words)

## A battle on the map that is open, over whatever place it is fought for. Menus and camera stay with the player.
const Skybattle = preload("res://src/skybattle.gd")
var skyfight = null
func sky_battle(row, after):
 if is_instance_valid(skyfight): skyfight.finish()
 if row == null or quick_fight or DisplayServer.get_name() == "headless": return after.call()
 skyfight = Skybattle.new()
 row.sound = sfx
 if not skyfight.setup(space_view(), row):
  skyfight.free()
  skyfight = null
  return after.call()
 sfx("whoosh")
 skyfight.then = func():
  skyfight = null
  after.call()
## One that befell the player while the others moved: there, and back again.
func sky_show(row, after):
 if DisplayServer.get_name() == "headless" or mode not in ["play", "solar", "galaxy", "cosmos", "surface"]: return after.call()
 var from = [mode, system_in, body_sel, modal, starmap.gal]
 if mode == "surface": surface.visible = false
 modal = ""
 fly_to(row.scale, row.place)
 sky_battle(row, func():
  megawork_from = from
  megawork_back()
  after.call())

func fleet_strike(at = ""):
 var s = fleet_now()
 if s == null: return
 if at == "": at = s.at
 var row = Skybattle.brief(sim, sim.p, s, at)
 if row and not quick_fight: Skybattle.note(space_view(), row)
 var why = sim.Armada.strike(sim, sim.p, s, at)
 if why == "" and row and not quick_fight:
  Skybattle.close(sim, sim.p, row)
  fleet_free()
  redraw_realm()
  rebuild()
  return sky_battle(row, func(): toast(row.words))
 if why == "":
  space_view().arms = sim.Armada.role(s.unit.kind)
  space_view().strike(at)
 realm_done(why, "The guns open up at " + at, "impact")
func fleet_bombard(c):
 var s = fleet_now()
 if s == null: return
 var at = s.at
 var why = sim.Realms.bombard(sim, sim.p, s, c)
 if why == "":
  orrery.arms = "Siege"
  orrery.strike(at, true)
 realm_done(why, "%s burns under fire from the sky" % c.name, "impact")
## Where an idle merchant in hand could open a route to. It has to stand in a settlement of its own people.
var deal_box = null
func trade_ends():
 var s = fleet_here()
 if s == null or s.to or s.has("route") or fleet_aim or not sim.Realms.trader(s) or not sim.Realms.settlement(sim, sim.p, s.scale, s.at): return []
 return sim.Realms.markets(sim, sim.p, s)
## A click on such a place starts the route, and the merchant goes about its business.
func route_to(k):
 var s = fleet_now()
 var why = sim.Realms.open_route(sim, sim.p, s, k)
 if why: return realm_done(why, "")
 var words = "%s   ↔   %s" % [s.route.a, s.route.b]
 pick_fleet(-1)
 realm_done("", words, "trade")
func route_stop():
 var s = fleet_now()
 if s: sim.Realms.close_route(sim, sim.p, s)
 realm_done("", "Trade route ended", "tap")
func realm_ship(k): realm_done(sim.Realms.ship(sim, sim.p, k, place_now(), scale_now()), sim.title(k) + " laid down")
func realm_buy(k): realm_done(sim.Realms.buy(sim, sim.p, k, place_now(), scale_now()), sim.title(k) + " is ready", "trade")
func realm_rush(j): realm_done(sim.Realms.rush(sim, sim.p, j), sim.title(j.kind) + " is ready", "trade")
func scale_now(): return {"solar": "planetary", "surface": "planetary", "galaxy": "stellar"}.get(mode, "galactic")

const RealmUI = preload("res://src/ui/realms.gd")
const SpaceDebug = preload("res://src/ui/spacedebug.gd")
var fleet_sel = -1
func solar_panel(): RealmUI.solar(self)
func galaxy_panel(): RealmUI.galaxy(self)

## The menus of the chosen place can be put away to see the sky. Choosing a place brings them back.
var place_shut = false
## The place whose settlement is open. Otherwise the menus tell of the place itself.
var hub = ""
func shut_place():
 if mode == "surface": return pick_town(-1)
 if hub == place_now():
  hub = ""
  return rebuild()
 place_shut = true
 rebuild()

func open_station(k):
 pick_place(k)
 hub = k
 # The camera keeps to the station itself as it goes round its world.
 space_view().post = k
 sfx("tap")
 rebuild()
## A badge on the map: the station opens its settlement, a unit is taken in hand. Where one badge stands for several
## units, the place is chosen first and each has a badge of its own.
func pick_badge(e):
 if e.hub: return open_station(e.place)
 if e.n > 1: return pick_place(e.place)
 pick_fleet(e.uid)
func visit_town(place, t):
 open_surface(place)
 if mode != "surface": return
 surface.focus(t)
 pick_town(t)
func visit_place(scale, k): fly_to(scale, k)

func pick_place(k):
 for v in [orrery, starmap, webmap]:
  v.chase = false
  v.post = ""
 place_shut = false
 hub = ""
 if mode == "surface":
  if k == body_sel: return rebuild()
  close_surface()
 match mode:
  "solar":
   body_sel = k
   orrery.selected = k
   orrery.face_light()
  "galaxy":
   star_sel = k
   starmap.selected = k
   starmap.distance = minf(starmap.distance, 30.0)
  "cosmos":
   web_sel = k
   webmap.selected = k
 rebuild()

func place_now(): return body_sel if mode in ["solar", "surface"] else (star_sel if mode == "galaxy" else web_sel)

## Say how an order went, then draw the realm afresh.
func realm_done(why, words, sound = "discover"):
 toast(why if why else words)
 sfx("tap" if why else sound)
 redraw_realm()
 rebuild()

func redraw_realm():
 match mode:
  "solar":
   # A new ringworld or Dreadmoon moves the worlds to other lanes, and their orbits have to be drawn again.
   sim.Realms.lanes(sim, orrery.system)
   if orrery.drawn == orrery.system.laid: orrery.furnish()
   else: orrery.build(orrery.system, sim)
  "galaxy": starmap.refresh()
  "cosmos": webmap.refresh()
  "surface": renew_ground()

func realm_build(k): realm_done(sim.Realms.build(sim, sim.p, k, place_now()), k + " ordered")
func realm_begin(k): realm_done(sim.Realms.begin(sim, sim.p, k, place_now()), k + " begins")
func claim_system(): realm_done(sim.Realms.claim(sim, sim.p, star_sel), star_sel + " is yours")
## A probe surveys where it lies, and a station settles there.
func fleet_survey():
 var s = fleet_now()
 if s == null: return
 var at = s.at
 fleet_sel = -1
 realm_done(sim.Realms.survey(sim, sim.p, s), at + " surveyed")
func fleet_establish():
 var s = fleet_now()
 if s == null: return
 var at = s.at
 fleet_sel = -1
 realm_done(sim.Realms.establish(sim, sim.p, s), "Station established at " + at)
func fleet_now():
 for s in sim.Realms.state(sim.p).fleet: if s.unit.uid == fleet_sel: return s
 return null
func fleet_send():
 var s = fleet_now()
 if s: realm_done(sim.Realms.send(sim, sim.p, s, place_now()), "Course set for " + place_now(), "whoosh")
func fleet_shift(up = true):
 var s = fleet_now()
 if not s: return
 var why = sim.Realms.shift(sim, sim.p, s, up)
 if why == "": pick_fleet(s.unit.uid)
 realm_done(why, sim.unit_name(s.unit) + " crosses over", "whoosh")
func fleet_land():
 var s = fleet_now()
 if not s: return
 var why = sim.Realms.land(sim, sim.p, s)
 if why: return realm_done(why, "")
 leave_solar()
 update_map(true)
 focus_unit(s.unit)

## A turn can pass without leaving the stars. What happens on the ground is told in passing.
## What waits for the player on the maps beyond the planet: craft without orders, then places without work.
func idle_fleets(): return sim.Realms.state(sim.p).fleet.filter(func(s): return not s.to and not s.has("route") and not s.get("guard", false) and not s.get("hunt", false) and s.get("spent", -1) != sim.turn and s.get("skip", -1) != sim.turn and s.get("berth", -1) != sim.turn and not (sim.Realms.trader(s) and sim.Realms.markets(sim, sim.p, s).is_empty()))
func space_todo():
 var key = "%d:%d:yard:" % [sim.turn, sim.active]
 var idle = idle_fleets()
 if idle: return ["Craft needs orders", "", next_fleet]
 var R = sim.Realms
 for place in R.stations(sim.p):
  if seen_todo.has(key + place) or sim.Stewards.far_self(sim, sim.p, place) or sim.Stewards.far_chief(sim, sim.p, place) or not R.lane(sim.p, place, false).is_empty(): continue
  return ["Choose production", key + place, func():
   fly_to(sim.Heavens.scale_of(sim, place), place)
   city_tab = "Production"
   place_shut = false
   rebuild()]
 return []
func next_fleet():
 var idle = idle_fleets()
 if idle: pick_fleet(idle[(idle.find(fleet_now()) + 1) % idle.size()].unit.uid)
func space_next():
 var todo = space_todo()
 if not todo: return await space_turn()
 if todo[1]: seen_todo[todo[1]] = true
 todo[2].call()
func space_skip():
 var todo = space_todo()
 if todo and todo[1]: seen_todo[todo[1]] = true
 elif todo:
  var s = fleet_now() if fleet_now() in idle_fleets() else idle_fleets()[0]
  s.skip = sim.turn
  fleet_free()
 sfx("tap")
 rebuild()
## A craft that has its orders is let go, so that the next one can be taken in hand.
func fleet_free():
 if fleet_sel >= 0: seek_next()
 fleet_sel = -1
 fleet_aim = false
 for v in [orrery, starmap, webmap]:
  v.held = -1
  v.chase = false
func fleet_hunt():
 var s = fleet_now()
 if s == null: return
 s.hunt = not s.get("hunt", false)
 s.guard = false
 if s.hunt:
  sim.Stewards.hunt(sim, sim.p)
  fleet_free()
 realm_done("", "It hunts the enemy by itself" if s.hunt else "Back under your orders", "tap")

func space_turn():
 if sim.p.has("dormant"): return
 var view = mode
 await next_turn()
 # A wonder that is being shown must not be redrawn under the camera. The map is drawn anew when the scene ends.
 if mode != view or modal != "" or is_instance_valid(megawork): return
 redraw_realm()
 rebuild()

func grant_charter(col):
 var msg = sim.ties.charter(sim, sim.p, col)
 toast(msg if msg else "Charter granted to " + col)
 rebuild()

## Interstellar contacts: relations, treaties and messages in flight at light speed.
## A word with one of the powers out there: gifts, envoys, war, peace and the rest.
func open_cosmos():
 mode = "cosmos"
 g.visible = false
 atlas.visible = false
 starmap.visible = false
 orrery.visible = false
 webmap.build_web(sim.cosmos, sim)
 webmap.visible = true
 webmap.cam.current = true
 web_sel = "Home galaxy"
 webmap.selected = web_sel
 rebuild()

func cosmos_panel(): RealmUI.cosmos(self)

func launch_expedition():
 var msg = sim.cosmos.launch(sim, sim.p, web_sel)
 toast(msg if msg else "Expedition launched toward " + web_sel)
 webmap.refresh()
 rebuild()

func send_voyage(k):
 var msg = sim.launch_voyage(k, star_sel)
 toast(msg if msg else k + " launched toward " + star_sel)
 sfx("discover" if msg == "" else "tap")
 starmap.refresh()
 rebuild()

const Worldface = preload("res://src/worldface.gd")
const WORLD_TYPES = Worldface.TYPES
func open_surface(name):
 # Nobody goes down to a world that no probe has looked at.
 if not sim.surface_open(sim.p, name): return toast("Send a probe to %s first" % name)
 views_open = false
 # The ground comes from the same hand that paints the ball on the map of the star system.
 var made_ = Worldface.make(sim, name)
 var planet = made_.planet
 var plan = made_.plan
 var alive = made_.alive
 var strange = made_.strange
 var giant = made_.giant
 var n = made_.nature
 var b = made_.body
 var host = made_.host
 if strange and not n.get("sterile", false):
  for k in sim.Marvels.find(sim, sim.p, name):
   sim.honor(sim.p, 5)
   sim.log_event(sim.p.id, "Discovered %s on %s" % [k, name])
 surf_tile = -1
 town_sel = -1
 shaping = []
 ground_key = land_key()
 if surface == null:
  surface = Globe.new()
  add_child(surface)
 surface.visible = true
 if surface.quality != landscape_quality:
  surface.built_tiles = null
  surface.visuals = g.visuals
  surface.set_quality(landscape_quality)
 surface.sim = sim
 surface.w = planet
 surface.title = true
 surface.abroad = true
 surface.streaming = true
 surface.showcase = true
 surface.halo.visible = plan.clouds > 0.0 or alive or giant
 surface.cycle = false
 surface.turning = b if b and b.has("turning") else (sim.sky_of(name).parent_of(name) if host else null)
 surface.lat = 0.3
 surface.lon = 0.0
 surface.distance = 22.0
 surface.range_now = 22.0
 # A living world is first seen over its green country.
 if alive:
  var best = -1.0
  for t in planet.tiles:
   var green = 0.0
   for j in t.adj: green += float(not planet.tiles[j].water and planet.tiles[j].bio in ["Jungle", "Rainforest", "Forest", "Grassland", "Savannah"])
   if not t.water: green += 0.5
   if green > best and absf(t.p.y) < 0.6:
    best = green
    surface.lat = asin(t.p.y)
    surface.lon = atan2(t.p.x, t.p.z)
  surface.distance = 12.0
  surface.range_now = 12.0
 surface.rebuild()
 if planet.palette.is_empty() and made_.air.a > 0.0: surface.halo.material_override.set_shader_parameter("air", Color(made_.air, 1.0))
 surface.cam.current = true
 # Two globes stand in one scene, and only one sky can rule it. The camera brings the sky of the world it looks at.
 # The sun of home must not shine here as well.
 g.visible = false
 surface.cam.environment = surface.world_env.environment
 orrery.visible = false
 body_sel = name
 place_habitats()
 if is_instance_valid(life): life.queue_free()
 if strange and not n.get("sterile", false): sow_life(name)
 # Its own fronts of rain, snow and storm cross it, taken a few turns on so that some are always about.
 surface.heavens = null
 if alive:
  surface.heavens = sim.skies.get_script().new()
  var rng = RandomNumberGenerator.new()
  rng.seed = hash([name, sim.turn])
  for k in 12: surface.heavens.step(planet, rng, sim.turn)
  surface.set_fronts(surface.heavens.packed() if weather_on else surface.heavens.packed_empty())
 else: surface.set_fronts(sim.skies.packed_empty())
 surface.sun.light_color = Color("fff2dc")
 mode = "surface"
 rebuild()

## The plants, beasts and people of another star, set down over the land.
const Biota = preload("res://src/biota.gd")
var life = null
var biota = null
func sow_life(name):
 if is_instance_valid(life): life.queue_free()
 life = Node3D.new()
 surface.shell.add_child(life)
 var w = sim.Aliens.wild(sim, name)
 var A = sim.Aliens
 var q = A.of(sim, sim.star_of(name))
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(name)
 var pal = surface.w.palette
 # [mesh, size, places, how many, how high it flies] for the plants of every kind of country, then beasts and people.
 # The woods themselves are sown by the globe, as at home. These are the giants among them, and the flowers.
 var sets = []
 var cell = surface.cell_scale()
 for k in A.LANDS.size():
  var tiles = range(surface.w.tiles.size()).filter(func(i): var t = surface.w.tiles[i]; return not t.water and t.kind in ["Plains", "Hills"] and t.bio not in ["Ice", "Glacier"] and A.land_of(t.bio) == k)
  if tiles.is_empty(): continue
  # How many of each to a tile, thick in woods and thin on sand.
  sets.append([A.plant(w, k), 1.0, tiles, mini(int(tiles.size() * [0.9, 0.7, 0.2, 0.14, 0.35][k]), 460)])
  sets.append([A.plant(w, k, true), 1.0, tiles, mini(int(tiles.size() * [1.8, 1.8, 3.0, 0.7, 2.0][k]), 1700)])
  if w.stage > 0: for n in 2: sets.append([A.tuft(w, k, n), 1.0, tiles, mini(int(tiles.size() * [1.5, 1.5, 1.3, 0.35, 1.4][k]), 900)])
 # From the age of giants on, some of the great floating kinds ride the wind above the land.
 if w.stage > 1:
  var open = range(surface.w.tiles.size()).filter(func(i): return surface.w.tiles[i].kind in ["Plains", "Coast"] and absf(surface.w.tiles[i].p.y) < 0.8)
  if open: for k in 2:
   var kind = [["Drifter", "Glider"], ["Glider", "Drifter"]][w.seed % 2][k]
   sets.append([A.dress(kind, A.apart(w.bloom if k else w.hide, w.open), w.bloom2, w.air), [1.5, 2.6][k], open, [60, 26][k], [0.3, 0.55][k]])
 spores(w, rng)
 if q:
  var folk = range(surface.w.tiles.size()).filter(func(i): var t = surface.w.tiles[i]; return not t.water and t.kind == "Plains" and A.land_of(t.bio) in [1, 2])
  if folk: sets.append([A.figure(A.species(sim, q)).mesh, 1.15, folk, mini(80, folk.size() * 2)])
 var built = strange_towns(name, q) if q else {}
 if q: companies_out(A.species(sim, q), A.age(sim, q), built.keys(), w)
 # Woods, meadows, herds and what lies in the land, as thick as at home wherever the camera comes near.
 var taken = built.duplicate()
 for i in surface.w.marvels: taken[i] = true
 for f in sim.players: for i in sim.outposts(f, name) + Groundworks.spots(f, name).keys(): taken[i] = true
 biota = Biota.new()
 life.add_child(biota)
 biota.set_meta("way", Vector3.ZERO)
 for m in life.get_children(): if m.has_meta("company"): taken[m.get_meta("company")[1]] = true
 if q and built:
  for at in built: for i in surface.w.tiles[at].adj: if not taken.has(i): biota.farms[i] = at
  var style = "Town %s 0" % A.species(sim, q).base
  var tone_ = lands.get(q.name, [null, Color(q.color)])[1]
  biota.house = func(): return orrery.craft(style, tone_)
 biota.plant(surface, w, taken, [0.55, 0.8, 1.0, 1.15][clampi(landscape_quality, 0, 3)])
 for i in surface.w.marvels:
  var k = surface.w.marvels[i]
  var v = surface.w.tiles[i].p
  var site = surface.site_data(i)
  var size = surface.w.spacing * surface.R * 1.12
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.use_custom_data = true
  mm.use_colors = true
  mm.mesh = sim.Marvels.model(k, w)
  mm.instance_count = 1
  mm.set_instance_transform(0, Transform3D((surface.pose(v) * Basis(Vector3.UP, rng.randf() * TAU)).scaled_local(Vector3.ONE * size), v * (surface.R + surface.scape.level(v, i))))
  mm.set_instance_custom_data(0, Color(float(2 * site[0] + 64 * int(i / 2048)), 0.0, float(i % 2048), site[1]))
  mm.set_instance_color(0, Color.WHITE)
  var m = MultiMeshInstance3D.new()
  m.multimesh = mm
  m.material_override = surface.scape.mat
  m.set_meta("way", v)
  life.add_child(m)
  var tag = orrery.title(sim.Marvels.ALL[k][0], Color("ffe9b6"), 20)
  tag.position = v * (surface.R + surface.scape.level(v, i) + size * 0.95)
  tag.no_depth_test = false
  tag.set_meta("way", v)
  life.add_child(tag)
 for e in sets:
  # Cut into eight parts, so that the far side of the world need not be drawn.
  var parts = {}
  # Beasts and people keep together in bands, as they do at home.
  var band = 1 if e[3] > 100 else 4
  var i = 0
  var heart = Vector3.UP
  for j in e[3]:
   if j % band == 0:
    i = e[2][rng.randi() % e[2].size()]
    heart = surface.w.tiles[i].p + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * surface.w.spacing * 0.22
   var v = (heart + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * surface.w.spacing * (0.3 if band == 1 else 0.13)).normalized()
   var at = surface.w.locate(v, i)
   if built.has(at): continue
   var high = e[4] * cell * rng.randf_range(0.8, 1.3) if e.size() > 4 else 0.0
   if surface.w.tiles[at].water and not high: continue
   var b = surface.pose(v) * Basis(Vector3.UP, rng.randf() * TAU)
   var o = int(v.x > 0) + 2 * int(v.y > 0) + 4 * int(v.z > 0)
   if not parts.has(o): parts[o] = []
   var site = surface.site_data(at)
   # The same word the globe packs for its own woods and herds: whose ground this is, so that light, soil and snow agree.
   parts[o].append([Transform3D(b.scaled_local(Vector3.ONE * e[1] * cell * rng.randf_range(0.82, 1.14)), v * (surface.R + maxf(0.0, surface.scape.level(v, at)) * float(high > 0.0) + surface.scape.level(v, at) * float(high == 0.0) + high)), Color(float(2 * site[0] + 4 * (rng.randi() % 16) + 64 * int(at / 2048)), 0.0, float(at % 2048), site[1])])
  for o in parts:
   var mm = MultiMesh.new()
   mm.transform_format = MultiMesh.TRANSFORM_3D
   mm.use_custom_data = true
   mm.use_colors = true
   mm.mesh = e[0]
   mm.instance_count = parts[o].size()
   for j in parts[o].size():
    mm.set_instance_transform(j, parts[o][j][0])
    mm.set_instance_custom_data(j, parts[o][j][1])
    # An alpha of two tells the shader that this lives, and not by our rules.
    mm.set_instance_color(j, Color(1, 1, 1, 2))
   var m = MultiMeshInstance3D.new()
   m.multimesh = mm
   m.material_override = surface.scape.mat
   m.set_meta("way", Vector3(1 if o & 1 else -1, 1 if o & 2 else -1, 1 if o & 4 else -1).normalized())
   life.add_child(m)

## The companies a people keeps about its towns, in the dress and with the tools of its age: each town shows some of them,
## and ships lie off the shore.
const Legions = preload("res://src/legions.gd")
func companies_out(sp, age, towns_, wild_):
 var roles = Legions.ROLES.keys()
 var used = {}
 var next = 0
 var cell = surface.cell_scale()
 for at in towns_.slice(0, 8):
  var near = surface.w.patch(at, 2).filter(func(i): return i not in towns_ and not used.has(i))
  for n in 5:
   var r = roles[next % roles.size()]
   next += 1
   var spots = near.filter(func(i): return not used.has(i) and (surface.w.tiles[i].water == (r == "Fleet")) and surface.w.tiles[i].kind not in ["Mountains", "Volcano"])
   if spots.is_empty(): continue
   var i = spots[absi(hash([at, r])) % spots.size()]
   used[i] = true
   var mesh = Legions.unit(sp, r, age, int(wild_.seed))
   var big = r in ["Riders", "Siege", "Flyers", "Fleet"]
   var count = 2 if big else 5
   var mm = MultiMesh.new()
   mm.transform_format = MultiMesh.TRANSFORM_3D
   mm.use_custom_data = true
   mm.use_colors = true
   mm.mesh = mesh
   mm.instance_count = count
   var v0 = surface.w.tiles[i].p
   var pose = surface.pose(v0) * Basis(Vector3.UP, float(hash([i, r]) % 628) * 0.01)
   var site = surface.site_data(i)
   var size = 2.5 * cell
   for j in count:
    var off = Vector3((j - 0.5) * 0.34, 0, (j - 0.5) * 0.1) if big else Vector3((j % 3 - 1) * 0.14, 0, -int(j / 3) * 0.17)
    var v = (v0 * surface.R + pose * off * cell).normalized()
    var high = maxf(0.0, surface.scape.level(v, i)) + (0.004 * cell if r == "Fleet" else (0.08 * cell if r == "Flyers" else 0.0))
    mm.set_instance_transform(j, Transform3D(pose.scaled_local(Vector3.ONE * size), v * (surface.R + high)))
    mm.set_instance_custom_data(j, Color(float(2 * site[0] + 64 * int(i / 2048)), 0.0, float(i % 2048), site[1]))
    mm.set_instance_color(j, Color(1, 1, 1, 2))
   var m = MultiMeshInstance3D.new()
   m.multimesh = mm
   m.material_override = surface.scape.mat
   m.set_meta("way", v0)
   m.set_meta("company", [r, i])
   life.add_child(m)

## The towns of the people born on this world, in their own way of building: the first of them the greatest, and all of
## them larger the further that people has come. Gives back the tiles they stand on.
func strange_towns(name, q):
 var out = {}
 var row = orrery.realm.lands(sim, surface.w, name).get(q.name)
 if not row: return out
 var far = sim.Aliens.age(sim, q)
 var top = 0 if far < 4 else (1 if far < 12 else 2)
 var base = sim.Aliens.species(sim, q).base
 for i in row[3]:
  if out.has(i) or not row[0].has(i): continue
  var town = orrery.craft("Town %s %d" % [base, top if out.is_empty() else maxi(0, top - 1)], row[1])
  out[i] = true
  # Nothing else grows where they have built.
  surface.scatter[i] = []
  surface.wood_cache.erase(i)
  var v = surface.w.tiles[i].p
  var low = surface.scape.level(v, i)
  town.transform = Transform3D((surface.pose(v) * Basis(Vector3.UP, hash(i) % 7)).scaled_local(Vector3.ONE * surface.w.spacing * surface.R * (0.86 if out.size() == 1 else 0.66)), v * (surface.R + low))
  town.set_meta("way", v)
  life.add_child(town)
  # Every age between two ways of building adds quarters round the first, and the last of them hang lights over the roofs.
  var step_ = far - [0, 4, 12][top]
  for k in step_:
   var more = orrery.craft("Town %s %d" % [base, maxi(0, top - 1 - k % 2)], row[1])
   var a = k * 2.39996 + hash(i) % 5
   more.position = Vector3(cos(a), 0, sin(a)) * (0.36 + 0.02 * k)
   more.scale = Vector3.ONE * (0.42 + 0.03 * (k % 3))
   more.rotation.y = a
   town.add_child(more)
  if far >= 12: for k in far - 11: Outposts.add(town, Outposts.hoop(0.5 - 0.1 * k, 0.006), Vector3(0, 0.12 + 0.12 * k, 0), Outposts.paint(Outposts.AGES[far][2], 1.6))
 return out

## The small things that hang in the air over living country, thickest above woods and wet ground.
func spores(w, rng):
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/spores.gdshader")
 var cell = surface.cell_scale()
 mat.set_shader_parameter("tone", w.bloom.lightened(0.25))
 mat.set_shader_parameter("tone2", w.bloom2.lightened(0.35))
 mat.set_shader_parameter("size", 0.034 * cell)
 var parts = {}
 for i in surface.w.tiles.size():
  var t = surface.w.tiles[i]
  if t.water or t.kind == "Mountains": continue
  var n = [7, 6, 3, 1, 6][sim.Aliens.land_of(t.bio)]
  if surface.w.tiles.size() > 2500: n = ceili(n * 0.5)
  var o = int(t.p.x > 0) + 2 * int(t.p.y > 0) + 4 * int(t.p.z > 0)
  if not parts.has(o): parts[o] = []
  for j in n:
   var v = (t.p + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * surface.w.spacing * 0.35).normalized()
   parts[o].append([Transform3D(surface.pose(v), v * (surface.R + surface.scape.level(v, surface.w.locate(v, i)) + 0.02 * cell)), Color(rng.randf(), rng.randf_range(0.5, 1.4), rng.randf(), rng.randf_range(0.1, 0.32) * cell)])
 for o in parts:
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.use_custom_data = true
  mm.mesh = QuadMesh.new()
  mm.instance_count = parts[o].size()
  for j in parts[o].size():
   mm.set_instance_transform(j, parts[o][j][0])
   mm.set_instance_custom_data(j, parts[o][j][1])
  var m = MultiMeshInstance3D.new()
  m.multimesh = mm
  m.material_override = mat
  m.cast_shadow = 0
  m.set_meta("way", Vector3(1 if o & 1 else -1, 1 if o & 2 else -1, 1 if o & 4 else -1).normalized())
  life.add_child(m)

## Whatever stands behind the curve of the world is left out of the picture.
func thin_life():
 if not is_instance_valid(life) or not surface.visible: return
 var axis = life.global_basis.inverse() * (surface.cam.global_position - life.global_position).normalized()
 for m in life.get_children(): m.visible = m.get_meta("way").dot(axis) > -0.35

func close_surface():
 lift_off()
 var back = body_sel
 enter_system(sim.star_of(back))
 body_sel = back
 orrery.selected = body_sel
 rebuild()

func lift_off():
 surface.visible = false
 if is_instance_valid(life): life.queue_free()
 town_sel = -1
 shaping = []

## The ground of another world is played like the ground at home: the same bar, city menu, unit orders and turn button.
func surface_panel(): preload("res://src/ui/ground.gd").show(self)

var surf_tile = -1
## The town whose menu is open, the change to the land that waits for a tile, and who holds what here.
var town_sel = -1
var shaping = []
var lands = {}
var outland

func pick_town(t):
 town_sel = t
 shaping = []
 renaming = -1
 if t >= 0:
  fleet_sel = -1
  surf_tile = -1
  city_scroll = 0
 surface.mark(t)
 rebuild()

func ground_input(e):
 if e is InputEventMouseButton and e.pressed and over_hud(e.position): return
 if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
  var was_ = surface.distance
  surface.distance = clamp(surface.distance * (1.16 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0.86), 1.9, 34.0)
  scale_wheel(e.button_index == MOUSE_BUTTON_WHEEL_DOWN, was_ == surface.distance)
 if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
  if e.pressed:
   drag_start = e.position
   dragging = true
   dragged = false
  elif dragging:
   dragging = false
   if not dragged: ground_click(e.position)
 if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
  var i = surface.pick(e.position)
  if i >= 0 and Controls.order == "Left": surface.mark(i)
  elif i >= 0 and fleet_here(): camp_at(i)
 if e is InputEventMouseMotion and dragging:
  if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
   dragging = false
   return
  if drag_start.distance_to(e.position) > 5: dragged = true
  if dragged: surface.drag(e.relative)

func ground_click(pt):
 var i = surface.pick(pt)
 for t in outland.boxes: if outland.boxes[t].has_point(pt): i = t
 if i < 0: return
 if shaping:
  if outland.marks.has(i): return engineer(shaping[0], shaping[1], i)
  shaping = []
  return rebuild()
 for f in sim.players: if i in sim.outposts(f, body_sel):
  if f.id == sim.p.id: return pick_town(i)
  return audience_for(f.id)
 if fleet_here(): return camp_at(i)
 for who in lands: if who is String and lands[who][0].has(i): return audience_for(sim.Starfolk.id_of(sim, who)) if sim.Starfolk.known(sim, sim.p, who) else null
 surface.mark(i)
 if town_sel >= 0: pick_town(-1)

## The settlers in hand walk to a tile. They settle when they are told to.
func camp_at(i):
 var why = sim.settle_check(fleet_here(), i)
 if why == "" and surface.w.tiles[i].water: why = "A settlement needs dry ground"
 if why: return toast(why)
 surf_tile = i
 surface.mark(i)
 sfx("tap")
 rebuild()

## The best dry tile near the middle of the view, for settlers who have just come down.
func landing_tile(s):
 var to = Vector3(sin(surface.lon) * cos(surface.lat), sin(surface.lat), cos(surface.lon) * cos(surface.lat))
 var best = -1
 var near = -2.0
 for i in surface.w.tiles.size():
  var t = surface.w.tiles[i]
  var close_ = t.p.dot(to) - (0.02 if t.kind != "Plains" else 0.0)
  if close_ > near and not t.water and t.kind not in ["Mountains", "Volcano"] and sim.settle_check(s, i) == "":
   near = close_
   best = i
 return best

func waiting_settlers(): return sim.Realms.state(sim.p).fleet.filter(func(s): return sim.Realms.settler(s) and s.scale == "planetary" and s.at == body_sel and not s.to and s.get("skip", -1) != sim.turn and sim.settle_check(s) == "")

func next_settler():
 var idle = waiting_settlers()
 if idle: take_settler(idle[(idle.find(fleet_here()) + 1) % idle.size()])

func take_settler(s):
 town_sel = -1
 shaping = []
 fleet_sel = s.unit.uid
 surf_tile = landing_tile(s)
 if surf_tile >= 0: surface.mark(surf_tile)
 sfx("tap")
 rebuild()

func skip_settler():
 var s = fleet_here()
 if s: s.skip = sim.turn
 fleet_sel = -1
 surf_tile = -1
 rebuild()

## What should be looked at here before the turn ends, asked for as at home.
func ground_todo():
 var key = "%d:%d:%s" % [sim.turn, sim.active, body_sel]
 if waiting_settlers(): return ["Unit needs orders", "", next_settler]
 var mine = sim.outposts(sim.p, body_sel)
 if mine and sim.Realms.lane(sim.p, body_sel, true).is_empty() and Groundworks.list(sim, body_sel).any(func(k): return sim.Realms.plan_check(sim, sim.p, k, body_sel) == "") and not sim.worlds(sim.p).get(body_sel, {}).get("tasks", []) and not seen_todo.has(key): return ["Choose production", key, func():
  surface.focus(mine[0])
  city_tab = "Production"
  pick_town(mine[0])]
 return []

func ground_next():
 var todo = ground_todo()
 if not todo: return await space_turn()
 if todo[1]: seen_todo[todo[1]] = true
 todo[2].call()

func ground_skip():
 var todo = ground_todo()
 if todo and todo[1]: seen_todo[todo[1]] = true
 elif todo: waiting_settlers()[0].skip = sim.turn
 rebuild()

func name_outpost(words):
 words = words.strip_edges()
 var wd = sim.worlds(sim.p)[body_sel]
 if not wd.has("names"): wd.names = {}
 if words: wd.names[town_sel] = words
 renaming = -1
 rebuild()

## After a turn or an order: towns and borders are drawn again, and the land itself if work on it has been finished.
var ground_key = 0
func land_key(): return hash([body_sel, sim.active, sim.players.map(func(f): return f.age), sim.made(sim.p, body_sel), sim.Terraform.patches(sim, body_sel)])
func renew_ground():
 if land_key() == ground_key: return place_habitats()
 var view = [surface.lat, surface.lon, surface.distance]
 var held = [town_sel, surf_tile, shaping]
 open_surface(body_sel)
 surface.lat = view[0]
 surface.lon = view[1]
 surface.distance = view[2]
 surface.range_now = view[2]
 town_sel = held[0]
 surf_tile = held[1]
 shaping = held[2]

func place_habitats():
 if surface == null: return
 surface.ribbons.visible = true
 lands = orrery.realm.lands(sim, surface.w, body_sel)
 surface.ribbons.borders(lands)
 if outland == null:
  outland = preload("res://src/outland.gd").new()
  outland.app = self
  outland.ui = ui
  add_child(outland)
  move_child(outland, atlas.get_index() if atlas.get_parent() == self else 0)
 outland.globe = surface
 outland.party_at = -1
 outland.chart()
 for c in surface.actors.get_children(): c.queue_free()
 var wd = sim.worlds(sim.p).get(body_sel, {})
 var floating = sim.Realms.kind(sim, "planetary", body_sel) in ["Gas giant", "Ice giant"]
 for t in wd.get("habitats", []): 
  if not floating:
   grow_town(t, sim.p)
   continue
  var town = new_town(t, wd.habitats.find(t))
  Outposts.afloat(town, sim.p.age)
 # The towns of other peoples on the same world.
 for f in sim.players: if f.id != sim.p.id: for t in f.get("space", {}).get("worlds", {}).get(body_sel, {}).get("habitats", []):
  if floating: Outposts.afloat(new_town(t, 0, f.id), f.age)
  else: grow_town(t, f)
 glaze()
 lay_domes(surface, body_sel)
 # The works of the towns, each on its own tile.
 Groundworks.tidy(sim, body_sel, surface.w)
 for f in sim.players: for t in Groundworks.spots(f, body_sel):
  var work = Node3D.new()
  surface.actors.add_child(work)
  work.transform = Transform3D(surface.pose(surface.w.tiles[t].p), surface.place(t))
  var hall = orrery.craft(Groundworks.spots(f, body_sel)[t], sim.tone(f.id))
  work.add_child(hall)
  # Whatever its size on paper, a work covers half a tile.
  var bulk = Groundworks.bulk(hall)
  hall.scale *= surface.w.spacing * surface.R * 0.5 / maxf(0.01, bulk.size.length())
  hall.position.y -= bulk.position.y * hall.scale.y

## The controlled air over every sky dome of a world, whoever keeps it.
const Skydome = preload("res://src/skydome.gd")
func lay_domes(globe, place):
 var stand = {}
 var home_ = sim.Terraform.standing(sim) if sim.Terraform.home(sim, place) else null
 for f in sim.players: for i in (home_.get(f.id, []) if home_ != null else sim.Terraform.domes(sim, f, place)): if f.id == sim.p.id or mode == "surface" or i in sim.p.seen: stand[i] = globe == surface and i not in sim.outposts(f, place)
 var air = globe.shell.get_node_or_null("Skydomes")
 if air == null:
  if stand.is_empty(): return
  air = Skydome.new()
  air.name = "Skydomes"
  globe.shell.add_child(air)
 air.lay(globe, stand)

## What a town on another world has built by the time it has so many people.
const FAR_HALLS = ["Monument", "Library", "Market", "Temple", "School", "Hospital", "Theater", "University", "Bank", "Museum"]
## A town on solid ground is laid out by the same hand as a city at home, on the land as it lies: streets, homes and halls of
## its people's age and land, spreading as more people come. Where nobody can breathe a sky dome of glass stands round it.
func grow_town(t, f):
 var scape = surface.scape
 var many = sim.Townships.people(sim, f, "planetary", body_sel) / maxf(1.0, sim.Townships.towns(sim, f, body_sel))
 var pop = clampi(roundi(3.0 + many * 1.6), 4, 36)
 # Where another town stands close by, it grows towards the open side only and stays within its own half.
 var gap = INF
 for k in sim.players:
  for i in k.get("space", {}).get("worlds", {}).get(body_sel, {}).get("habitats", []):
   if i != t: gap = minf(gap, (surface.w.tiles[i].p - surface.w.tiles[t].p).length() * surface.R / scape.width())
 if gap < 2.0: pop = clampi(int((gap * 0.5 + 0.06 - 0.37) / 0.031), 4, pop)
 var c = {"at": t, "owner": f.id, "name": "", "pop": pop, "people": float(pop), "built": FAR_HALLS.slice(0, pop / 3), "land": surface.w.tiles[t].adj.duplicate(), "urban": [], "works": [], "locked": [], "culture": {}, "faith": {}, "sites": {}, "hp": 100}
 var reach = sim.Works.reach(sim, c)
 # The woods give way to it, as they do round a city.
 for i in [t] + surface.w.tiles[t].adj:
  var wide = 1.0 if i == t else clampf((reach - 0.42) * 0.72, 0.0, 0.8)
  if wide <= 0.0 or scape.towns.get(i, 0.0) >= wide: continue
  scape.towns[i] = wide
  surface.scatter[i] = []
  surface.wood_cache.erase(i)
 var out = []
 scape.town(c, out)
 var kinds = {}
 for e in out:
  if not scape.meshes.has(e[0]): continue
  if not kinds.has(e[0]): kinds[e[0]] = []
  kinds[e[0]].append([e[1], t, 0, 0.0])
 for k in kinds:
  var many_ = scape.swarm(k, kinds[k], scape.mat)
  many_.set_meta("town", t)
  surface.actors.add_child(many_)
 if sim.breathable(f, body_sel) or sim.Terraform.dome_over(sim, f, body_sel, t) >= 0: return
 # The glass goes down into the ground all the way round, however the land falls.
 var hub = Node3D.new()
 surface.actors.add_child(hub)
 hub.transform = Transform3D(surface.pose(surface.w.tiles[t].p), surface.place(t))
 var wide = (reach + 0.1) * scape.width()
 var low = 0.0
 for k in 24:
  var v = (hub.transform * (Vector3(cos(k * TAU / 24.0), 0, sin(k * TAU / 24.0)) * wide)).normalized()
  var foot = hub.transform.affine_inverse() * (v * (surface.R + maxf(0.0, surface.w.landscape(v, surface.w.locate(v, t))[0])))
  low = minf(low, foot.y)
 hub.position += hub.transform.basis.y * (low - 0.01)
 glass.append([hub, sqrt(wide * wide + low * low), f.age])

## The glass over the towns, once all of them stand. Two domes that would run into each other share one flat wall where they meet.
var glass = []
func glaze():
 for e in glass:
  var cuts = []
  for o in glass:
   if is_same(o, e): continue
   var q = e[0].transform.affine_inverse() * o[0].transform.origin
   var d = q.length()
   if d < 0.001 or d >= e[1] + o[1]: continue
   cuts.append([q / d, clampf((d * d + e[1] * e[1] - o[1] * o[1]) / (2.0 * d), 0.1 * e[1], e[1])])
  Outposts.roof(e[0], e[1], e[2], cuts)
 glass = []

## A town of ours, or of a rival, that floats in the clouds of a giant.
func new_town(t, _order, who = sim.p.id):
 var hub = Node3D.new()
 surface.actors.add_child(hub)
 hub.transform = Transform3D(surface.pose(surface.w.tiles[t].p), surface.place(t))
 # It stands on a plinth as high as the highest ground under it.
 var up = hub.transform.origin.normalized()
 var crest = 0.0
 for k in 16:
  var v = (hub.transform * (Vector3(cos(k * TAU / 16.0), 0, sin(k * TAU / 16.0)) * (0.25 if k % 2 else 0.14))).normalized()
  crest = maxf(crest, surface.R + surface.w.landscape(v, t)[0] - hub.transform.origin.length())
 hub.transform.origin += up * minf(crest, 0.25)
 # It is built in the way of its people's age, on whatever ground this world has.
 var kind = {"Gas giant": "gas", "Ice giant": "gas"}.get(sim.Realms.kind(sim, "planetary", body_sel), "ice" if surface.w.tiles[t].bio in ["Ice", "Tundra", "Glacier", "Frost", "Ice sheet"] or surface.w.opts.get("type", "") == "ice" else "rock")
 var age = sim.players[who].age
 var many = sim.Townships.people(sim, sim.players[who], "planetary", body_sel) / maxf(1.0, sim.Townships.towns(sim, sim.players[who], body_sel))
 Outposts.raise(surface.scape, hub, age, kind, sim.tone(who), many, hash([body_sel, t]))
 return hub
const Outposts = preload("res://src/outposts.gd")

var doom_pick = 0
var storm_pick = 0
var doom_aim = false

## Settlers come down from orbit. They stand where they landed until they are sent to a better tile or told to settle.
func settle_down(s):
 open_surface(s.at)
 if mode == "surface" and body_sel == s.at: take_settler(s)

func settle_here():
 var s = fleet_here()
 if s == null: return
 var at = surf_tile
 var msg = "Choose dry ground first" if at < 0 else sim.settle_world(s, at)
 if msg: return toast(msg)
 sfx("camp")
 fleet_sel = -1
 surf_tile = -1
 toast("%s founded on %s" % [sim.outpost(sim.p, body_sel, at), body_sel])
 place_habitats()
 pick_town(at)

## A weapon in hand lets go: at a city below, or at the place that was clicked.
func doom_fire(k = ""):
 var s = fleet_now()
 if s == null: return
 var prey = sim.Doom.targets(sim, sim.p)
 var msg = sim.Doom.fire(sim, sim.p, s, k if k else s.at, prey[mini(doom_pick, prey.size() - 1)] if prey else null, sim.Doom.STORMS[storm_pick])
 if msg:
  toast(msg)
  rebuild()
  return
 if fleet_now() == null: fleet_sel = -1
 doom_show(sim.dooms.pop_back())
func doom_aiming():
 doom_aim = not doom_aim
 fleet_aim = false
 rebuild()

const LAST_WORDS = {"World breaker": "A world is broken", "Nova bomb": "A star has been made to explode", "Black hole weapon": "A star has fallen in on itself", "Galaxy breaker": "A hundred billion suns go out"}
var doomsday = null
func doom_show(d):
 var by = "" if d.by == sim.p.id else sim.label(d.by) + "   ·   "
 if d.at >= 0:
  if mode in ["solar", "galaxy", "cosmos"]: leave_solar()
  if d.storm:
   staged = sim.hazards.recent.back() if sim.hazards.recent else null
   if staged: scene("disaster", d.at, d.storm, by + d.kind, "quake", d.storm)
   return
  var c = sim.city_at(d.at)
  g.sorties.ray(d.at, d.kind)
  if d.kind == "Antimatter bomb": g.sorties.mushroom(d.at, 1.9)
  scene("nuke", d.at, c.name if c else d.kind, by + d.kind, "quake", d.kind)
  return
 var scale = sim.Doom.scale_of(d.kind)
 var view = null
 if not calm and sim.humans == 1 and DisplayServer.get_name() != "headless":
  if megawork_from.is_empty(): megawork_from = [mode, system_in, body_sel, modal, starmap.gal]
  # It is shown as it was, whole, up to the moment it gives way.
  var gone = sim.Doom.ruins(sim).get(d.place)
  view = {"planetary": orrery, "stellar": starmap, "galactic": webmap}[scale]
  if not (view.visible and view.nodes.has(d.place)):
   sim.Doom.ruins(sim).erase(d.place)
   fly_to(scale, d.place)
   if gone: sim.Doom.ruins(sim)[d.place] = gone
 if view == null or not view.nodes.has(d.place):
  toast(d.place + " is gone")
  sfx("impact")
  refresh_space()
  return
 face_place(view, d.place)
 cinematic(d.place, by + LAST_WORDS[d.kind], "quake")
 cine_mode = "doom"
 cine_len = 11.0
 doomsday = preload("res://src/cataclysm.gd").new()
 doomsday.sound = sfx
 doomsday.setup(view, d.place, d.kind, breadth(view, d.place))

## How wide a place is drawn on the map it is on.
func breadth(view, place): return view.size_of(place) if view == orrery else (0.9 if view == starmap else 4.0)
## The camera goes to a place at once and stays with it, wherever the player had carried it.
func face_place(view, k):
 match mode:
  "solar": body_sel = k
  "galaxy": star_sel = k
  "cosmos": web_sel = k
 view.selected = k
 view.chase = false
 view.held = -1
 view.roam = Vector3.ZERO
 view.last_key = k
 view.last_at = view.nodes[k].global_position
 view.middle = view.last_at

## A disaster of space plays where it strikes, on the map it belongs to.
func sky_scene(ev):
 if calm or sim.humans != 1 or mode not in ["play", "solar", "galaxy", "cosmos", "surface"] or DisplayServer.get_name() == "headless": return toast(ev.msg)
 if megawork_from.is_empty(): megawork_from = [mode, system_in, body_sel, modal, starmap.gal]
 if mode == "surface": close_surface()
 modal = ""
 fly_to(ev.scale, ev.place)
 var view = space_view()
 if view == null or not view.nodes.has(ev.place):
  megawork_back()
  return toast(ev.msg)
 face_place(view, ev.place)
 cinematic(ev.kind, ev.msg, "quake")
 cine_mode = "doom"
 doomsday = preload("res://src/skyfall.gd").new()
 cine_len = doomsday.ENDS + 0.6
 doomsday.sound = sfx
 if Bulwark.over(sim, ev.scale, ev.place): doomsday.shield = breadth(view, ev.place) * 1.3
 doomsday.setup(view, ev.place, ev.kind, breadth(view, ev.place))
const Bulwark = preload("res://src/bulwark.gd")

## A wonder of space is shown going up in the star system where it stands, from wherever the player is.
var megawork = null
var megawork_from = []
func megawork_scene(place, k):
 var words = "Completed at " + place
 var home_star = sim.galaxy.systems[sim.galaxy.home].name
 var star = place if sim.Realms.STRUCTURES[k][0] != "planetary" else sim.star_of(place)
 var level = sim.Realms.STRUCTURES[k][0]
 # The works of the later ages are parts of the great maps. Only a few of the stellar ones stand among the worlds of a star.
 var wide = level == "galactic" or level == "stellar" and k not in ["Ringworld", "Stellar engine"]
 if not wide and place == sim.sky("" if star == home_star else star).key: words = "Completed round the star of " + star
 if calm or sim.humans != 1 or mode not in ["play", "solar", "galaxy", "cosmos", "surface"] or not sim.Projects.spacefaring(sim.p) or DisplayServer.get_name() == "headless":
  toast(sim.title(k) + "   ·   " + words)
  sfx("dawn")
  return
 megawork_from = [mode, system_in, body_sel, modal, starmap.gal]
 if mode == "surface": surface.visible = false
 if wide:
  modal = ""
  orrery.visible = false
  if level == "galactic": open_cosmos()
  else: open_galaxy(sim.galaxy.place_of(place))
  pick_place(place)
 else:
  system_in = "" if star == home_star else star
  mode = "solar"
  body_sel = sim.sky(system_in).key
  show_system()
 cinematic(k, words, "dawn")
 cine_mode = "megawork"
 megawork = preload("res://src/megaworks.gd").new()
 megawork.sound = sfx
 cine_len = megawork.LONG
 if not megawork.setup(space_view(), k):
  megawork.free()
  megawork = null
  end_cinematic()

## Back to where the player was when the news came.
func megawork_back():
 if megawork_from.is_empty(): return
 var from = megawork_from
 var open_now = modal if modal else from[3]
 megawork_from = []
 system_in = from[1]
 body_sel = from[2]
 match from[0]:
  "play": leave_solar()
  "galaxy": open_galaxy(from[4])
  "cosmos": open_cosmos()
  "surface": open_surface(from[2])
  _: show_system()
 modal = open_now
 rebuild()

func refresh_space():
 match mode:
  "solar": show_system()
  "galaxy": open_galaxy(starmap.gal)
  "cosmos": open_cosmos()

## Work on one tile is chosen in the city menu and then laid on the land, as a mine or a farm is.
## It can also be laid over everything under the dome at once.
var brush_wide = false
func swap_brush():
 brush_wide = not brush_wide
 rebuild()
const Groundworks = preload("res://src/groundworks.gd")
## A work of a town is laid on a tile, as a mine is at home.
func ground_work(k):
 shaping = [] if shaping == ["Works", k] else ["Works", k]
 if shaping: toast("Click a marked tile   ·   %s" % k)
 rebuild()
func shape_check(i):
 if shaping[0] == "Works": return Groundworks.tile_check(sim, sim.p, shaping[1], body_sel, i, surface.w if surface else null)
 return sim.region_check(body_sel, shaping[0], shaping[1], i, surface.w if surface else null)
func shape_land(k, pick):
 placing = ""
 shaping = [] if shaping == [k, pick] else [k, pick]
 if shaping: toast("Click a marked tile   ·   %s" % pick)
 rebuild()

## The world whose ground is worked on: the one on the map, or home.
func shaped_place(): return sim.system.bodies[2].name if mode == "play" else place_now()
## Remaking a whole world is asked twice when someone's home stands in its way.
var reshaping = []
func engineer_ask(k, pick):
 var why = sim.engineer_check(place_now(), k, pick)
 if why: return toast(why)
 if sim.Terraform.toll(sim, place_now(), k, pick).is_empty(): return engineer(k, pick)
 reshaping = [place_now(), k, pick]
 open("Reshape")
func engineer_now():
 var ask = reshaping
 reshaping = []
 modal = ""
 if ask: engineer(ask[1], ask[2])

## Remaking a world, or one tile of it.
func engineer(k, pick, tile = -1):
 if k == "Works":
  var R = sim.Realms
  var why = R.buy(sim, sim.p, pick, body_sel, "planetary", tile) if paying else R.build(sim, sim.p, pick, body_sel, tile)
  if why == "": shaping = []
  return realm_done(why, pick + (" is ready" if paying else " ordered"))
 var place = shaped_place()
 var msg = sim.engineer(place, k, pick) if tile < 0 else sim.reshape(place, k, pick, tile, sim.world if mode == "play" else (surface.w if surface else null), brush_wide)
 if msg == "" and not Input.is_key_pressed(KEY_SHIFT): shaping = []
 toast(msg if msg else ("%s begins on %s" % [sim.ENGINES[k][0], place] if tile < 0 else "%s   ·   work begins" % RealmUI.named(k, pick, true)))
 sfx("tap" if msg else "discover")
 rebuild()

func send_mission(k):
 var msg = sim.launch_mission(k, body_sel)
 toast(msg if msg else k + " launched toward " + body_sel)
 sfx("discover" if msg == "" else "tap")
 rebuild()

func ask_of(id):
 for o in sim.asks(sim.active): if o.from == id: return o
 return null

const ASKS = {"Trade pact": "Our merchants grow rich on your roads. Shall we swear a trade pact?", "Exchange maps": "Show us your maps, and we will show you ours.", "Alliance": "Our enemies multiply. Stand with us as allies.",
"Make peace": "Enough blood. Let us end this war.", "Embassy": "Receive our envoys, and we will receive yours.", "Open borders": "Let our people cross each other's lands freely.", "Research pact": "Our scholars would work beside yours.",
"Non-aggression": "Swear with us that neither will strike first.", "Defensive pact": "If one of us is attacked, let both answer.", "Migration accord": "Let families settle where they wish.", "Ultimatum": "Pay us 25 gold, or remember that you refused.",
"Denounce": "We have told the world what you are. What do you say for yourself?", "Deal": "I have a bargain for you.", "Peace with reparations": "You are losing this war. Pay 30 gold and it ends.", "Vassalage": "You are beaten. Kneel, and your people live."}

func reply(ask, agree):
 var who = sim.CIVS[sim.players[ask.from].civ][6]
 var why = sim.answer(ask, agree)
 response = why if why else (Stages.line(who, "Pleased" if agree else "Angry") if Stages.has(who) else ("We will remember this kindness." if agree else "Then we have nothing more to say."))
 reaction = 1.0
 if agree and not why: sim.update_lanes()
 sfx("trade" if agree and not why else "tap")
 update_map(true)
 if court_anim: court_answers("Pleased" if agree and not why else "Angry")

## How whoever stands before the player feels about them: "war", "hostile", "neutral" or "friendly".
func stance():
 if modal in ["Setup", "Government"] or not sim.p or partner == sim.p.id or partner < 0: return "neutral"
 if partner in sim.p.war: return "war"
 var regard = sim.p.opinion[partner] if partner < sim.p.opinion.size() else 0
 return "friendly" if regard >= 20 or partner in sim.p.allies else ("hostile" if regard <= -20 else "neutral")
func bearing(what): return Bearing.clip(court_anim, what, stance())
## They answer with a nod or a shake of the head, say what they have to say and come to rest.
func court_answers(mood):
 stage_time = 9.0
 opening = 0.0
 var k = bearing("Yes" if mood == "Pleased" else "No")
 court_anim.stop(true)
 court_anim.play(k, 0.25)
 court_anim.queue(bearing("Talk"))
 talk_left = court_anim.get_animation(k).length / maxf(0.1, court_anim.speed_scale) + 2.2
 court_mood = mood

## A ruler's portrait, taken in their own court by tools/faces.gd.
func face(parent, key, x, y, px):
 var path = "res://art/faces/%s.webp" % key.to_lower()
 if not ResourceLoader.exists(path): return null
 var pic = ui.put(parent, TextureRect.new(), x, y, px, px)
 pic.texture = load(path)
 pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 return pic

## Everyone at one table: the world council is where diplomacy is done.
func diplomacy(): Realm.council(self)

func met(id): return id < sim.players.size() or sim.Clans.found(sim, sim.p, sim.posts[id - sim.players.size()])

## How a power or people stands toward the player, along the line at y.
func standing_line(b, id, state, x, y, w):
 var regard = sim.p.opinion[id]
 ui.txt(b, state, x, y, w - 60, 20, 14, Color("ff796d") if id in sim.p.war else ui.SEA)
 ui.txt(b, "%+d" % regard, x + w - 60, y, 60, 20, 14, ui.SEA if regard > 0 else (Color("ff796d") if regard < 0 else ui.MUTED), false, 2)

func treaty_with(id, bound):
 if id in sim.p.war: return "At war"
 if bound: return "Vassal" if id < sim.players.size() else "Suzerain"
 return "Allied" if id in sim.p.allies else ("Trading" if id in sim.p.routes else "Peace")

var spy_target = -1

## The city it stands in, and the agent, prisoner or lost one whose card is open.
var spy_place = -1
var spy_who = null
func intelligence(): preload("res://src/ui/spies.gd").show(self)

const Legends = preload("res://src/ui/legends.gd")
const Depot = preload("res://src/depot.gd")
const Encyclopedia = preload("res://src/ui/encyclopedia.gd")
const Minor = preload("res://src/ui/minor.gd")
const Foreign = preload("res://src/ui/foreign.gd")
const Realm = preload("res://src/ui/realm.gd")
var governor_pick = 0
var gov_tab = "Government"
## Choose what to lay before the council, when you have the floor.
func lay(n, k):
 sim.statecraft.lay(sim, n, k)
 sfx("gavel")
 rebuild()

func ballot(id):
 sim.congress.election.votes[sim.p.id] = id
 rebuild()

func veto(k):
 sim.statecraft.veto(sim, sim.p.id, k)
 rebuild()

var walking_out = false
func council_leave():
 if not walking_out:
  walking_out = true
  return rebuild()
 walking_out = false
 sim.statecraft.leave(sim, sim.p.id)
 sfx("gavel")
 decided()
func council_return():
 var msg = sim.statecraft.ask_back(sim, sim.p.id)
 toast(msg if msg else "The hall votes on it at the next session")
 if msg: rebuild()
 else: decided()
func council_accuse(id):
 var msg = sim.statecraft.accuse(sim, sim.p.id, id)
 toast(msg if msg else "The hall votes on it at the next session")
 sfx("gavel")
 rebuild()
func council_motion(n, v):
 sim.congress.motions[n].votes[sim.p.id] = v
 rebuild()

func vote(n, v):
 sim.congress.slots[n].votes[sim.p.id] = v
 rebuild()

## Host lobby: who has joined, the addresses to share, and the start button.
func lobby():
 var d = frame("Online game", 820, 560)
 var need = online_seats().size()
 var have = net.peer_ids().size()
 ui.txt(d, "Share this address with the other players", 40, 92, 740, 30, 18, ui.GOLD, false, 1)
 var addrs = net.local_addresses()
 ui.txt(d, ("   ·   ".join(addrs) if addrs else "this computer's address") + "   ·   port %d" % net.PORT, 40, 128, 740, 40, 24, ui.PALE, true, 1)
 ui.txt(d, "Players outside your network need the port forwarded on your router.", 40, 172, 740, 26, 14, ui.MUTED, false, 1)
 for j in need:
  var row = ui.panel(d, 120, 220 + j * 62, 580, 52, ui.BLUE, ui.SEA if j < have else ui.LINE)
  var seat = online_seats()[j]
  ui.txt(row, "Seat %d   ·   %s" % [seat + 1, sim.CIVS[seats[seat]][0]], 16, 10, 300, 32, 19, ui.PALE)
  ui.txt(row, "Joined" if j < have else "Waiting", 400, 10, 160, 32, 17, ui.SEA if j < have else ui.MUTED, false, 2)
 ui.btn(d, "Begin", 270, 470, 280, 56, start_online if have >= need else Callable(), 1, "Starts once every online seat has a player", 22, true)
 ui.btn(d, "Cancel", 40, 480, 140, 40, cancel_online)

func start_online():
 modal = ""
 start_campaign()

func cancel_online():
 net.close()
 modal = "Setup"
 rebuild()

func join_view():
 var d = frame("Join an online game", 760, 540)
 ui.txt(d, "Host address", 40, 96, 680, 30, 18, ui.GOLD, false, 1)
 var field = LineEdit.new()
 field.text = join_address
 field.placeholder_text = "192.168.1.20"
 field.alignment = HORIZONTAL_ALIGNMENT_CENTER
 field.add_theme_font_size_override("font_size", 24)
 ui.put(d, field, 180, 136, 400, 52)
 field.text_changed.connect(func(t): join_address = t)
 ui.btn(d, "Connect", 240, 214, 280, 54, connect_online, 1, "", 22, true)
 net.listen()
 var games = net.games()
 ui.txt(d, "Games on your network", 40, 350, 680, 26, 15, ui.GOLD, false, 1)
 if games.is_empty(): ui.txt(d, "Listening…", 40, 376, 680, 24, 14, ui.MUTED, false, 1)
 for j in min(2, games.size()):
  var gm = games[j]
  ui.btn(d, gm[0] + "   ·   " + gm[1], 180, 376 + j * 40, 400, 34, func(): join_address = gm[0]; connect_online(), 0, "", 15)
 ui.txt(d, net_note, 40, 286, 680, 56, 17, ui.TEXT, false, 1, true)
 ui.btn(d, "Back", 40, 470, 140, 40, leave_join)

func connect_online():
 var msg = net.join(join_address.strip_edges())
 net_note = msg if msg else "Connecting…"
 rebuild()

func leave_join():
 net.stop_listening()
 net.close()
 modal = ""
 rebuild()

## Online chat: the last lines and a field to write in.
func chat_box(parent, x, y):
 var d = ui.panel(parent, x, y, 480, 250, ui.INK, ui.LINE, 4)
 ui.txt(d, "Chat", 14, 6, 300, 26, 17, ui.GOLD, true)
 ui.glyph(d, "Close", 440, 4, 34, 30, func(): chat_open = false; rebuild(), "Close chat", 2, 16)
 var lines = net.log.slice(max(0, net.log.size() - 7))
 for j in lines.size(): ui.txt(d, lines[j], 14, 36 + j * 22, 452, 22, 14, ui.TEXT)
 var field = LineEdit.new()
 field.placeholder_text = "Write to the other players"
 field.add_theme_font_size_override("font_size", 15)
 ui.put(d, field, 14, 202, 452, 36, true)
 field.text_submitted.connect(func(t):
  if t.strip_edges(): net.say(t.strip_edges())
  rebuild())
 if field.is_inside_tree(): field.grab_focus()

func remote_wait():
 var d = ui.panel(hud, 0, 0, 1440, 810, Color("133a3ce6"), ui.INK)
 chat_box(d, 480, 560)
 ui.icon(d, "Crest", 672, 200, 96, Color.WHITE)
 var who = sim.label(sim.active) if sim else "the host"
 ui.txt(d, "Waiting for " + who, 200, 330, 1040, 70, 44, ui.GOLD, true, 1)
 ui.txt(d, "Turn %d   ·   %sonline game" % [sim.turn, sim.length() + "   ·   " if sim.length() else ""] if sim else "", 420, 416, 600, 40, 21, ui.TEXT, false, 1)
 if net.hosting and net.peer_for(sim.active) < 0:
  ui.btn(d, "Take over this seat", 530, 500, 380, 52, close, 1, "The player left. Play this seat here.", 21, true)

## Client: a new state from the host. Start the campaign the first time, then keep in step.
func _net_state(bytes, seat, yours):
 var first = mode not in ["play", "zoom"]
 if first: sim = Sim.new()
 if not sim.from_bytes(bytes):
  toast("The game state could not be read")
  return
 if first: begin_campaign()
 else: update_map(true)
 net_yours = yours
 modal = "" if yours else "Remote"
 if yours: toast("Your turn")
 rebuild()
 if yours: play_scenes(war_news() + peace_news() + meet_news())

## Host: an online player finished their turn. Take their state and carry the game on.
func _net_returned(bytes, seat):
 if sim == null or sim.active != seat: return
 if not sim.from_bytes(bytes): return
 modal = ""
 update_map(true)
 await next_turn()
 rebuild()

const Shelf = preload("res://src/ui/saves.gd")
func saves_view(): Shelf.show(self)

func keep_save(name = ""):
 ui.trace.call("save")
 var kept = sim.save_game(Sim.Saves.fresh(sim), name)
 toast("Game saved" if kept else "Save failed")
 if kept: sfx("select")
 rebuild()

func load_slot(slot):
 ui.trace.call("load " + slot)
 var loaded = Sim.new()
 if not loaded.load_game(slot):
  toast("That save could not be read")
  return
 sim = loaded
 begin_campaign()

## The warlord of a barbarian camp, met at their own fire.
var warlord = null
func meet_warlord(b):
 warlord = b
 response = ""
 reaction = 0.7
 open("Warlord")

func deal_warlord(k):
 var msg = sim.Hordes.act(sim, sim.p, warlord, k)
 response = msg if msg else {"Pay tribute": "Heavy enough. My people will hunt elsewhere, for now.", "Hire a band": "They fight for coin. See that it keeps coming.", "Point them elsewhere": "Their roofs will burn as well as yours.", "Order them to leave": "We have seen your spears. We go."}[k]
 sfx("trade" if msg == "" else "tap")
 update_map(true)
 if msg == "": court_says("Pleased" if k != "Order them to leave" else "Angry")

func audience_for(id):
 partner = id
 bargaining = false
 table = null
 response = ""
 reaction = 0.7
 open("Audience")

func prop(root, k, pos, scale_v):
 var m = g.kit.get_node(k).duplicate()
 root.add_child(m)
 m.position = pos
 m.scale = Vector3.ONE * scale_v
 m.material_override = g.meshmat
 for part in m.get_children(): part.material_override = g.meshmat
 return m

## Stages already raised, newest last. A court costs a moment to build, so the last few wait off screen
## and any dialog that redraws gets the same living scene back instead of a new one.
var stages = {}
var stage_want = ""
var stage_host
var stage_curtain
const Courts = preload("res://src/courts.gd")
const Stages = preload("res://src/stages.gd")
const Xeno = preload("res://src/xeno.gd")
const Shots = preload("res://src/shots.gd")

func stage_view(parent, w, h, key, _banner = Color("ecc889")):
 # In a scenario a ruler can wear the face of another.
 if sim: key = sim.faces.get(key, key)
 stage_want = key
 stage_host = ui.put(parent, Control.new(), 0, 0, w, h)
 stage_host.clip_contents = true
 stage_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var vignette = GradientTexture2D.new()
 vignette.fill = GradientTexture2D.FILL_RADIAL
 vignette.fill_from = Vector2(0.5, 0.45)
 vignette.fill_to = Vector2(1.08, 1.0)
 vignette.gradient = Gradient.new()
 vignette.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.34)])
 var shade = ui.put(stage_host, TextureRect.new(), 0, 0, w, h)
 shade.texture = vignette
 if stages.has(key):
  stage_curtain = null
  take_stage(key)
  return
 var tone = Color(Stages.tone(key, 0)).darkened(0.35)
 stage_curtain = ui.block(stage_host, 0, 0, w, h, tone)
 var emblem = "res://art/civilizations/%s.svg" % key
 if ResourceLoader.exists(emblem):
  var mark = ui.put(stage_curtain, TextureRect.new(), w * 0.5 - 60, h * 0.42 - 60, 120, 120)
  mark.texture = load(emblem)
  mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  mark.modulate = Color(Color(Stages.tone(key, 1)), 0.35)
 raise_stage(key, w, h, is_inside_tree())

## A hall that cannot be drawn smoothly gives up a little sharpness, a step at a time, before it gives up motion.
var pace_mean = 0.016
var pace_wait = 2.5
func keep_pace(delta):
 pace_mean = lerpf(pace_mean, minf(delta, 0.1), 0.06)
 pace_wait -= delta
 if pace_wait > 0.0 or pace_mean < 0.037 or Shots.level == 3 or not is_instance_valid(stage_cam): return
 var vp = stage_cam.get_viewport()
 if vp.scaling_3d_scale > 0.55: vp.scaling_3d_scale = maxf(0.55, vp.scaling_3d_scale * 0.86)
 pace_wait = 1.2

## Put a finished stage on screen and let its ruler greet the visitor.
func take_stage(key):
 var s = stages[key]
 stages.erase(key)
 stages[key] = s
 if s.pic.get_parent(): s.pic.get_parent().remove_child(s.pic)
 stage_host.add_child(s.pic)
 stage_host.move_child(s.pic, 0)
 s.pic.position = Vector2.ZERO
 s.pic.size = stage_host.size
 s.vp.size = Vector2i(stage_host.size)
 s.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 director = s.director
 if "clock" in director: director.clock = 0.0
 pace_wait = 2.5
 pace_mean = 0.016
 court = s.court
 court_anim = s.anim
 stage_cam = s.cam
 # The entrance is for the first visit of a turn. After that they are simply there, still doing what they did.
 var here = [sim.turn, sim.active, partner] if sim.p else []
 var again = s.shown > 0 and (Time.get_ticks_msec() - s.shown < 1500 or here and modal != "Setup" and s.get("visit", []) == here)
 var back = again and Time.get_ticks_msec() - s.shown >= 1500
 s.visit = here
 director.beside = -0.46 if modal == "Government" else 0.0
 stage_time = 9.0 if calm or again or director.beside else 0.0
 s.shown = Time.get_ticks_msec()
 var narrow = stage_host.size.x < 700
 if director.beside: narrow = false
 director.shot(stage_cam, narrow, 1.0 if narrow or calm else 0.0, 0.0, Vector3.ZERO)
 if back:
  court_mood = ""
  talk_left = 0.0
 if court_anim and not again:
  court_mood = ""
  talk_left = 0.0
  # Most of the company are found at their work. A second visit is noticed at once.
  opening = (0.7 if seen_at_work.has(key) else 2.6) if court_anim.has_animation("Work") and not calm else 0.0
  seen_at_work[key] = true
  # With less motion asked for, they simply stand and speak.
  if calm: court_anim.play(bearing("Idle"))
  elif opening > 0.0: court_anim.play("Work")
  else: greet_visitor()
 elif court_anim:
  opening = 0.0
  if back or not court_anim.is_playing(): court_anim.play(bearing("Idle"), 0.3)
 Foley.enter(self, key)

var seen_at_work = {}
func greet_visitor():
 opening = 0.0
 if not court_anim: return
 court_anim.play("Greet", 0.45 if court_anim.current_animation == "Work" else -1.0)
 court_anim.queue(bearing("Talk"))
 talk_left = court_anim.get_animation("Greet").length / court_anim.speed_scale + 2.4

## Stages leave the dialog before it is freed so they can be shown again.
func rest_stages():
 Foley.leave()
 for key in stages:
  var s = stages[key]
  s.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
  if s.pic.get_parent(): s.pic.get_parent().remove_child(s.pic)
 while stages.size() > 3:
  var old = stages.keys()[0]
  stages[old].pic.free()
  stages.erase(old)

func drop_stages():
 for key in stages: if is_instance_valid(stages[key].pic): stages[key].pic.free()
 stages.clear()

## Build a court. Paced building loads in the background and spreads the work over several frames.
var raising = {}
func passed_over(key):
 if stage_want == key or not is_instance_valid(stage_host): return false
 raising.erase(key)
 return true

## A ruler's scene that fills the window hides the planet, so the planet need not be drawn behind it.
func cover_world(d):
 var view = get_viewport()
 view.disable_3d = true
 d.tree_exiting.connect(func(): view.disable_3d = false)

func raise_stage(key, w, h, paced):
 if raising.has(key): return
 raising[key] = true
 var path = "res://art/court/%s.glb" % key
 # In a browser each ruler comes as a small file of their own, the first time anyone meets them.
 if not Xeno.known(key) and not Depot.here(key):
  if not paced or not await Depot.bring(self, key):
   raising.erase(key)
   return
  if passed_over(key): return
 if paced:
  if Stages.has(key):
   Stages.gather(key)
   while Stages.gathering(key):
    await get_tree().process_frame
    if passed_over(key): return
  else:
   Courts.warm(key)
   while Courts.warming(key):
    await get_tree().process_frame
    if passed_over(key): return
  await get_tree().process_frame
  # Whoever leafs quickly through the rulers only waits for the one they stop at.
  if passed_over(key): return
 Shots.level = clampi(int(g.visuals.rulers) if g.visuals.rulers >= 0 else landscape_quality, 0, 3)
 Shots.lens = int(g.visuals.lens) if g.visuals.lens >= 0 else mini(2, landscape_quality)
 var made = Xeno.new(key) if Xeno.known(key) else Stages.new(key) if Stages.has(key) else Courts.new(key)
 made.stock(g.scape.meshes)
 if paced:
  await get_tree().process_frame
  if passed_over(key): return
 var vp = SubViewport.new()
 vp.size = Vector2i(w, h)
 vp.own_world_3d = true
 vp.msaa_3d = Shots.msaa(OS.has_feature("web"))
 vp.scaling_3d_scale = Shots.scale()
 vp.positional_shadow_atlas_size = [512, 1024, 2048, 4096][Shots.level]
 var pic = SubViewportContainer.new()
 pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
 pic.add_child(vp)
 var room = Node3D.new()
 vp.add_child(room)
 var sky = ProceduralSkyMaterial.new()
 var env = Environment.new()
 env.background_mode = Environment.BG_SKY
 env.sky = Sky.new()
 env.sky.sky_material = sky
 env.sky.radiance_size = Sky.RADIANCE_SIZE_32
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure = 0.94
 env.fog_enabled = true
 var camera = Camera3D.new()
 room.add_child(camera)
 camera.environment = env
 var sun = DirectionalLight3D.new()
 room.add_child(sun)
 sun.look_at_from_position(Vector3(-3, 5, 4.4), Vector3.ZERO)
 sun.shadow_enabled = Shots.level > 0
 sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
 sun.directional_shadow_max_distance = 14
 var rim = DirectionalLight3D.new()
 room.add_child(rim)
 rim.look_at_from_position(Vector3(2.5, 3, -4), Vector3(0, 1, 0))
 var lamp = SpotLight3D.new()
 room.add_child(lamp)
 lamp.look_at_from_position(Vector3(1.6, 3.2, 2.6), Vector3(0, 1.5, 0))
 lamp.shadow_enabled = Shots.level > 1
 var motes = CPUParticles3D.new()
 motes.position = Vector3(0, 1.4, 0.2)
 motes.amount = 60
 preload("res://src/motes.gd").still(motes)
 motes.lifetime = 6.0
 motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
 motes.emission_box_extents = Vector3(2.0, 1.2, 1.0)
 motes.gravity = Vector3(0, 0.01, 0)
 motes.initial_velocity_min = 0.02
 motes.initial_velocity_max = 0.06
 motes.scale_amount_min = 0.008
 motes.scale_amount_max = 0.016
 var dm = SphereMesh.new()
 dm.radius = 0.5
 dm.height = 1.0
 dm.radial_segments = 4
 dm.rings = 2
 motes.mesh = dm
 var mm = StandardMaterial3D.new()
 mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mm.albedo_color = Color(1.0, 0.93, 0.75, 0.6)
 mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 motes.material_override = mm
 room.add_child(motes)
 made.light_stage(room, env, sky, sun, rim, lamp, motes)
 if paced:
  await get_tree().process_frame
  if passed_over(key):
   pic.free()
   return
 made.scenery(room)
 if paced:
  await get_tree().process_frame
  if passed_over(key):
   pic.free()
   return
 var actor = made.company() if Xeno.known(key) else load(path).instantiate()
 room.add_child(actor)
 actor.position = Vector3(0, 0.14, 0)
 made.clothe(actor)
 var anim = null
 var players = actor.find_children("*", "AnimationPlayer", true, false)
 if players.size():
  anim = players[0]
  made.animate(anim)
  Bearing.teach(anim)
  for a in ["Idle", "Talk", "Work"]:
   if anim.has_animation(a): anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
 raising.erase(key)
 stages[key] = {"pic": pic, "vp": vp, "director": made, "court": actor, "anim": anim, "cam": camera, "shown": 0}
 if stage_want != key or not is_instance_valid(stage_host):
  if stages.size() > 3: rest_stages()
  return
 take_stage(key)
 if not is_instance_valid(stage_curtain): return
 if not paced:
  stage_curtain.hide()
  return
 # The first frames compile shaders behind the curtain, then it lifts.
 for i in 3: await get_tree().process_frame
 if not is_instance_valid(stage_curtain): return
 stage_time = 9.0 if calm else 0.0
 var lift = create_tween()
 lift.tween_property(stage_curtain, "modulate:a", 0.0, 0.0 if calm else 0.45)
 lift.tween_callback(stage_curtain.hide)

## Your own leader in their scene, with the civilization's bonus, unique unit and structure.
func self_view():
 var d = ui.panel(hud, 0, 0, 1440, 810, Color.BLACK, Color(0, 0, 0, 0), 0)
 cover_world(d)
 partner = sim.p.id
 leader_sheet(d, sim.CIVS[sim.p.civ])
 ui.glyph(d, "Close", 1366, 58, 50, 50, close, "Close", 2)

func leader_sheet(d, row, lift = 0):
 var w = 1440
 var h = 810
 stage_view(d, w, h, row[6], Color(row[7]))
 var shade = GradientTexture2D.new()
 shade.fill_from = Vector2(0, 0)
 shade.fill_to = Vector2(0, 1)
 shade.gradient = Gradient.new()
 shade.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.05, 0.08, 0.93)])
 var low = ui.put(d, TextureRect.new(), 0, h - 470, w, 470)
 low.texture = shade
 low.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 for top in [true, false]:
  var bar = ColorRect.new()
  bar.color = Color.BLACK
  d.add_child(bar)
  bar.position = Vector2(0, 0 if top else h - 46)
  bar.size = Vector2(w, 0)
  bar.set_meta("full", 46)
  if not top: bar.set_meta("bottom", h)
  bars.append(bar)
 ui.txt(d, row[1].to_upper(), 64, h - 340 - lift, 900, 58, 44, ui.PALE, true, 0)
 var who = sim.CIVS.find(row)
 ui.txt(d, sim.Civics.TITLES[who], 720, h - 332 - lift, 652, 26, 17, Color(row[7]).lightened(0.25), true, 2)
 ui.txt(d, "Homeland   ·   " + sim.world.START_BIASES[who][0], 720, h - 286 - lift, 652, 28, 16, ui.TEXT, false, 2)
 ui.txt(d, row[0] + "   ·   " + row[2], 68, h - 286 - lift, 900, 28, 18, ui.GOLD, false, 0)
 var u = sim.UNITS.get(row[4], [])
 var b = sim.BUILD.get(row[5], [])
 var cards = [["THEIR OWN RULE", row[3]], ["UNIQUE UNIT   ·   " + row[4], ("Power %d   ·   Moves %d   ·   Unlocked by %s" % [u[2], u[4], u[0]]) if u.size() > 3 else ""], ["UNIQUE STRUCTURE   ·   " + row[5], ("%s   ·   Unlocked by %s" % [b[2], b[0]]) if b.size() > 2 else ""]]
 for i in 3:
  var card = ui.panel(d, 68 + i * 440, h - 236 - lift, 420, 150, Color("12383bd8"), ui.LINE)
  ui.block(card, 0, 0, 420, 4, Color(row[7]))
  if i == 0:
   ui.txt(card, cards[i][0], 18, 12, 390, 22, 13, ui.GOLD)
   ui.txt(card, sim.Creeds.ROWS[who][1], 18, 32, 390, 34, 20, ui.PALE, true)
   ui.txt(card, sim.Creeds.ROWS[who][2], 18, 66, 390, 44, 14, ui.TEXT, false, 0, true).vertical_alignment = VERTICAL_ALIGNMENT_TOP
   ui.txt(card, sim.Gifts.words("CIVS", who), 18, 110, 390, 36, 11, ui.MUTED, false, 0, true).vertical_alignment = VERTICAL_ALIGNMENT_TOP
   continue
  signature(card, row, i - 1, 10, 13, 128)
  var label = cards[i][0].split("   ·   ")
  ui.txt(card, label[0], 152, 12, 260, 22, 13, ui.GOLD)
  ui.txt(card, label[1], 152, 32, 260, 34, 20, ui.PALE, true)
  ui.txt(card, cards[i][1], 152, 68, 260, 72, 15, ui.TEXT, false, 0, true)

func audience():
 var id = partner
 var major = id < sim.players.size()
 var alien = sim.Starfolk.called(sim, id)
 var w = 1440
 var h = 810
 var row = sim.CIVS[sim.players[id].civ] if major else []
 var key = row[6] if major else ("" if alien else Troupe.of_post(sim, sim.posts[id - sim.players.size()]))
 var d = ui.panel(hud, 0, 0, w, h, Color.BLACK, Color(0, 0, 0, 0), 0)
 cover_world(d)
 if alien: stage_view(d, w, h, Foreign.scene(self, alien), Color(sim.Starfolk.row(sim, alien).color))
 else: stage_view(d, w, h, key, Color(row[7]) if major else Color("ecc889"))
 var shade = GradientTexture2D.new()
 shade.fill_from = Vector2(0, 0)
 shade.fill_to = Vector2(0, 1)
 shade.gradient = Gradient.new()
 shade.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.05, 0.08, 0.93)])
 var low = ui.put(d, TextureRect.new(), 0, h - 330, w, 330)
 low.texture = shade
 low.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 for top in [true, false]:
  var bar = ColorRect.new()
  bar.color = Color.BLACK
  d.add_child(bar)
  bar.position = Vector2(0, 0 if top else h - 46)
  bar.size = Vector2(w, 0)
  bar.set_meta("full", 46)
  if not top: bar.set_meta("bottom", h)
  bars.append(bar)
 ui.glyph(d, "Close", w - 74, 58, 46, 46, close, "Leave   ·   Esc", 2)
 if id >= sim.statecraft.FAR: return Foreign.draw(self, d, w, h, alien)
 if not major: return Minor.draw(self, d, w, h)
 if bargaining: return Table.draw(self, d)
 # One quiet strip along the foot of the picture. The ruler keeps the rest of it.
 var them = sim.players[id]
 var grudge = int(them.get("grudges", {}).get(sim.p.id, 0.0))
 var ask = ask_of(id)
 ui.txt(d, row[1], 64, h - 232, 620, 46, 34, ui.PALE, true, 0)
 ui.txt(d, "%s   ·   %s" % [row[0], treaty_with(id, them.get("overlord", -1) == sim.p.id)], 66, h - 188, 560, 24, 15, ui.GOLD, false, 0)
 var said = response if response else ((ASKS["Make peace"] + "  (" + sim.Parley.line(sim, sim.Parley.flip(ask.deal)) + ")" if ask.kind == "Deal" and "Make peace" in ask.deal.pacts else ASKS.get(ask.kind, ask.kind)) if ask else (Stages.line(key, "greet") if Stages.has(key) else "Speak. We are listening."))
 ui.txt(d, "“" + said + "”", 66, h - 162, 860, 34, 19, ui.TEXT, false, 0)
 var mood = clamp((sim.p.opinion[id] + 50.0) / 100.0, 0.0, 1.0)
 ui.txt(d, "Relations %+d%s" % [sim.p.opinion[id], "   ·   Grievance %d" % grudge if grudge else ""], w - 384, h - 188, 320, 24, 14, ui.MUTED, false, 2)
 ui.meter(d, w - 264, h - 160, 200, mood, Color("e07060").lerp(ui.SEA, mood))
 var pacts = sim.accords(sim.p).get(id, []) + (["Alliance"] if id in sim.p.allies else [])
 if pacts: ui.txt(d, "   ·   ".join(pacts), w - 624, h - 152, 560, 24, 13, ui.SEA, false, 2)
 if id >= sim.humans:
  var T = sim.Temperament
  var view = T.verdict(sim, them, sim.p)
  ui.txt(d, "%s   ·   %s%s" % [T.kind(them), T.about(them), "   ·   " + view if view else ""], 66, h - 254, 1200, 24, 15, ui.SEA, false, 0)
 var y = h - 112
 if ask:
  # What they came to say is answered before anything else is discussed.
  var hostile = ask.kind == "Denounce"
  # Peace is a matter of yes or no.
  var truce_ = ask.kind == "Make peace" or ask.kind == "Deal" and "Make peace" in ask.deal.pacts
  if truce_: ui.btn(d, "Yes, make peace", 64, y, 260, 44, reply.bind(ask, true), 1, sim.Parley.line(sim, sim.Parley.flip(ask.deal)) if ask.kind == "Deal" else "The war between you ends", 16)
  elif ask.kind == "Deal": ui.btn(d, "See their offer", 64, y, 220, 44, Table.open_ask.bind(self, ask), 1, sim.Parley.line(sim, sim.Parley.flip(ask.deal)), 17)
  else: ui.btn(d, ("Make amends   ·   " + ("8 gold" if sim.has("Currency") else "4 wood")) if hostile else ("Pay 25 gold" if ask.kind == "Ultimatum" else "Accept   ·   " + ask.kind), 64, y, 260, 44, reply.bind(ask, true), 1, "", 16)
  ui.btn(d, "Dismiss them" if hostile else ("No" if truce_ else "Refuse"), 334, y, 150, 44, reply.bind(ask, false), 0, "", 16)
  if ask.kind in sim.Parley.PACTS and not truce_: ui.btn(d, "Change the terms", 494, y, 190, 44, haggle.bind(ask), 0, "Take it to the table and ask for more", 16)
  return
 ui.btn(d, "Trade and treaties", 64, y, 250, 44, func(): bargaining = true; table = null; rebuild(), 1, "Offer anything, ask for anything", 18, true)
 var gate = {}
 var war = id in sim.p.war
 for k in ["Sanctions", "Ultimatum", "Peace with reparations", "Vassalage"]: gate[k] = sim.accord_gate(id, k) if sim.has("Currency") or k not in ["Ultimatum", "Peace with reparations"] else "Needs Currency"
 var acts = [["Offer gift", "Gift", (sim.gift_bar(id) if sim.gift_bar(id) else ("" if sim.p.stock.Gold >= 8 else "Needs 8 gold")) if sim.has("Currency") else "Needs Currency", "8 gold   ·   +15 relations   ·   one a turn"]]
 if war: acts += [["Make peace", "Make peace", "Needs 12 gold" if sim.has("Currency") and sim.p.stock.Gold < 12 else "", "Ask them to end the war. They answer yes or no" + ("   ·   12 gold for the envoys if they agree" if sim.has("Currency") else "")], ["Peace with reparations", "Demand payment", gate["Peace with reparations"], "They pay you to end it"], ["Vassalage", "Demand submission", gate["Vassalage"], "They serve you from now on"]]
 else:
  var I = sim.Intrigue
  var plan = I.outlook(sim, them)
  acts.append(["Lift sanctions", "Lift sanctions", "", "Trade may flow again. At the table they will pay for this: it is worth about %d gold to them" % int(I.trade_worth(sim, them, sim.p))] if I.imposed(sim, sim.p, them) else ["Sanctions", "Sanctions", gate["Sanctions"], "Closes every route between you. The first step before a war"])
  acts.append(["Denounce", "Denounce", I.denounce_check(sim, sim.p, them), "Tell the world what they are. It costs less regard once sanctions have stood %d turns. After %d turns more, a war is a formal one" % [I.WAIT, I.WAIT]])
  if sim.has("Currency"):
   acts.append(["Ultimatum", "Demand tribute", gate["Ultimatum"], "25 gold, or else"])
   acts.append(["Hire", "Hired swords", "", "Mercenaries and pirates who need no declaration of war"])
  acts.append(["Declare war", plan[0], "", "Every treaty between you ends. " + plan[4]])
 var x = 326
 for a in acts:
  var act = open.bind("Companies") if a[0] == "Hire" else negotiate.bind(a[0])
  ui.btn(d, a[1], x, y, 170, 44, act if a[2] == "" else Callable(), 5 if a[0] == "Declare war" else 0, a[2] if a[2] else a[3], 15)
  x += 176

const Troupe = preload("res://src/cast.gd")
const Foley = preload("res://src/foley.gd")
const Table = preload("res://src/ui/table.gd")
var bargaining = false
var table = null
## Take a treaty to the table so both sides can put something beside it.
func haggle(ask):
 bargaining = true
 table = null
 Table.state(self).deal.pacts.append(ask.kind)
 if ask.has("from"): table.ask = ask
 rebuild()

## Draw back far enough to see where this city's merchants go.
func survey_trade(c):
 g.focus(c.at)
 var far = 0
 for r in sim.Trade.calls(sim, c): far = maxi(far, r.path.size())
 if far: g.distance = clampf(maxf(g.distance, far * sim.world.spacing * 8.0), 3.4, 16.0)

func show_lane(uid):
 for u in sim.troops(sim.active):
  if u.uid == uid:
   close()
   focus_unit(u)
   g.distance = clampf(u.get("trade", {"path": []}).path.size() * sim.world.spacing * 13.0, 4.0, 23.0)

func negotiate(k):
 var msg = sim.diplomacy(partner, k)
 reaction = 1.0
 var mood = "Angry" if (msg or k in ["Declare war", "Denounce", "Sanctions", "Ultimatum", "Vassalage", "Peace with reparations"]) else "Pleased"
 response = msg if msg else {"Embassy": "Our envoys will keep a house in your capital.", "Open borders": "Your people may cross our lands.", "Research pact": "Our scholars will write to yours.", "Non-aggression": "Neither of us will strike first.", "Defensive pact": "An attack on you is an attack on us.", "Migration accord": "Let families settle where they wish.", "Sanctions": "You will regret closing your markets to us.", "Lift sanctions": "Then our merchants will set out at once.", "Denounce": "Say what you like. We will remember that you said it.", "Ultimatum": "Take your gold, and remember this day.", "Peace with reparations": "We will pay. This war is over.", "Vassalage": "We bend the knee.", "Offer gift": "A gracious token. You have our thanks.", "Trade pact": "Your merchants will find our gates open.", "Alliance": "Let this oath bind our peoples.", "Declare war": "Then we will meet on the battlefield.", "Make peace": "We will lay down our arms.", "Recruit guide": "Our warriors will travel with you.", "Exchange maps": "These are the lands we know.", "Hire mercenaries": "Your coin buys good spears. Spend them well.", "Become suzerain": "We will stand beside you, and teach you what we know.", "Pay tribute": "Our fires will stay on this side of the hills.", "Incite raid": "They will hear us before they see us.", "Settle the clan": "Then we will build walls, and call it home."}.get(k, "")
 var who = sim.CIVS[sim.players[partner].civ][6] if partner < sim.players.size() else ""
 if Stages.has(who) and not msg: response = Stages.line(who, mood)
 elif sim.Starfolk.called(sim, partner):
  if not msg: response = Foreign.says(sim, sim.Starfolk.called(sim, partner), mood)
 elif who == "" and not msg and k in ["Offer gift", "Exchange maps", "Declare war", "Become suzerain"]:
  var said = Minor.says(self, sim.posts[partner - sim.players.size()], 1 if mood == "Pleased" else 2)
  if said: response = said
 if k == "Declare war" and not msg and who and sim.humans == 1 and not calm:
  close()
  play_scenes([["attack", partner, "", "", "", ""]])
  return
 # They stand here and have given their word, so nobody needs to call them back to say it again.
 if k == "Make peace" and not msg: sim.p.get("peace_news", []).erase(partner)
 if k == sim.Clans.JOIN and not msg:
  close()
  sfx("dawn")
  toast("%s is a city of yours now" % sim.label(partner))
  update_map(true)
  return
 sfx("battle" if k == "Declare war" else "trade")
 update_map(true)
 court_says(mood)

func court_says(mood):
 reaction = 1.0
 if court_anim: court_answers(mood)

## The level is heard while the bar moves and kept once it is let go.
func hear_volume(v, key):
 set(key, v)
 if tune != "anthem": music.volume_db = (-7.0 if tune == "orbits" else -10.0) + linear_to_db(max(vol_music, 0.001))

func set_volume(v, key):
 hear_volume(v, key)
 if key == "vol_fx": sfx("tap")
 save_settings()

var visuals = {}
func set_visual(key, v):
 g.visuals[key] = v
 visuals = g.visuals
 g.apply_visuals()
 if key in ["rulers", "lens"]: drop_stages()
 save_settings()
 rebuild()

func set_preset(level):
 landscape_quality = level
 g.visuals.merge(Globe.preset(level), true)
 visuals = g.visuals
 g.set_quality(level)
 drop_stages()
 save_settings()
 rebuild()

func cycle_quality():
 set_preset((landscape_quality + 1) % 4)

## True while every row still stands where the chosen preset put it.
func on_preset():
 var set = Globe.preset(landscape_quality)
 return set.keys().all(func(k): return is_equal_approx(float(g.visuals[k]), float(set[k])))

func save_settings():
 var cf = ConfigFile.new()
 for k in ["vol_music", "vol_fx", "vol_amb", "calm", "camera_shake", "weather_on", "guided", "muted", "landscape_quality", "quick", "quick_fight", "quick_turns", "auto_next", "visuals"]: cf.set_value("game", k, get(k))
 Controls.save(cf)
 cf.save("user://settings.cfg")

func load_settings():
 var cf = ConfigFile.new()
 if cf.load("user://settings.cfg") != OK: return
 Controls.load_from(cf)
 for k in ["vol_music", "vol_fx", "vol_amb", "calm", "camera_shake", "weather_on", "guided", "muted", "landscape_quality", "quick", "quick_fight", "quick_turns", "auto_next", "visuals"]:
  if cf.has_section_key("game", k): set(k, cf.get_value("game", k))
 # Until 0.53 one switch stood for both.
 if not cf.has_section_key("game", "quick_fight"): quick_fight = quick
 landscape_quality = clampi(landscape_quality, 0, 3)
 for k in visuals: if g.visuals.has(k): g.visuals[k] = visuals[k]
 visuals = g.visuals
 AudioServer.set_bus_mute(0, muted)

func toggle(i):
 match i:
  0: toggle_audio(); return
  1: g.cycle = not g.cycle
  2:
   weather_on = not weather_on
   g.set_fronts(sim.skies.packed() if weather_on else sim.skies.packed_empty())
  3: guided = not guided
  4: calm = not calm
  6: camera_shake = not camera_shake
  5:
   quick = not quick
   g.quick = quick
  7:
   quick_fight = not quick_fight
   g.quick_fight = quick_fight
  8: quick_turns = not quick_turns
  9: auto_next = not auto_next
 save_settings()
 rebuild()

func leave_game():
 if sim.save_game(): show_title()
 else: toast("Could not save the campaign")

var book = []
var guide_tab = 0
var guide_sub = ""
var guide_pick = ""
var guide_query = ""
const GUIDE = [
 ["Aircraft, missiles and nuclear arms", "A nuclear blast levels seven tiles, all but the wonders, and leaves radioactive ash that harms units and cities for 8 to 12 turns. Missiles and nuclear arms can be sent to any tile in range, with or without a war. Using one is an act of war against everyone it hits. Aircraft and missiles live in cities. Select one and press Attack or Launch: a red arc follows the pointer to show the flight, and a click sends it. Aircraft strike a tile, defend the skies within six tiles of their city, or patrol a tile, and are home again before the turn ends. Missiles and bombs are used up. The first atomic bomb needs a bomber in the same city to carry it. Nuclear missiles launch from a missile silo near their city, from a submarine that has taken one aboard, or from an aircraft. A nuclear blast kills everyone on the tile, burns the land around it and turns the world against you. Bombing leaves a city defenceless, but only melee troops at its gates can take it."],
 ["Captives and pillage", "Units that carry no weapons are captured, not killed: move a fighting unit onto an enemy settler, merchant, missionary or great person at war and it changes sides. Fighting units can also pillage. Stand on enemy infrastructure, a building outside the city or a road and choose Pillage, or stand beside a city whose health is below 60% to sack one of its buildings. Pillage brings materials, gold and 15 HP. Computer peoples march together on one city and keep a war going while they are winning, so weak neighbours fall as the ages pass. Holding half of all rival capitals and four settlements wins by Domination."],
 ["Holy cities", "Your first prophet can found the faith at any city, your own or a foreign one, and it becomes the holy city, marked on its name plate. Each later prophet who adds a belief at a city that follows your faith makes that one holy too, up to three. It presses that faith on every city within nine tiles, adds influence, and brings gold from faithful cities elsewhere. The Religion lens draws the pressure as arrows and shows how each city's people are divided. A religious victory needs a holy city of your faith in your hands. If one is captured it goes on preaching."],
 ["Residents and work", "Open a city's Population tab. A figure stands on every tile the city can work, and the panel on the right lists the places in its buildings. Click a figure to pin a resident there; click again to release. Everyone else follows the city's focus: balanced, food, production, gold, science or culture. Worked tiles add materials to your stockpile every turn. Food is not stored: a city's surplus sets how fast it grows, and a shortfall makes it shrink. Fields give less in winter and more in autumn."],
 ["Beliefs and prophets", "Beliefs come in three tiers, each stronger than the last. The first prophet founds your religion with a belief of tier I, the second adds tier II and the third tier III. The Stone Age has no prophets. Every era after it brings one prophet and one belief. Every religious unit can spread the faith a few times and is then used up."],
 ["Great people", "Every great person of your age and of the age before it can be earned. Each has a few steps that follow what they did in life, and your people work on all of them at once: finish the steps of any and claim them or pass. Nothing has to be chosen first. Sorting the list puts one kind at the top and keeps the rest below. A great person you pass on goes back to the world for others, and once you know Currency you receive gold in exchange."],
 ["Bargaining", "Click a people's emblem at the top right to speak with them, then choose Trade and treaties. Put goods, gold, maps, great works, cities, treaties or a promise of war or peace on either side of the table. Propose it, or ask what they would offer. A ruler accepts, refuses or answers with terms of their own, which you may take, change or turn down. They weigh what they lack, what they have too much of and how they feel about you. Rulers also bring offers to you: a red mark on the portrait shows it. Only war and peace call a ruler before you unasked."],
 ["The world coin", "After Cryptocurrency one people can launch a coin for the whole world, from the Currency window. There is only ever one. Any people with the Internet can buy and sell it at one price, mine it at a cost in carbon, and trade a tenth better with its other users. The founder earns a fee from every other city that uses it."],
 ["Money of your own", "Every people pays in gold until Fiat Currency. Then you may issue your own: choose its name, its sign and one strength. It spreads from city to city like a faith, at home by habit and abroad along your trade routes. Its exchange rate follows your people, buildings, reserves, routes and the cities that save in it, and falls with war and weariness. A strong currency buys more and earns more abroad. Foreign cities that use your money pay you a little each turn."],
 ["Projects", "Projects are a third thing a city can make, beside units and structures. Every age brings a new one for each part of your people's life you have opened: culture, science, food and happiness from the start, then health, troops, order, gold, religion, and later diplomacy and tourism. A newer project takes the place of the older one of its kind and does more, and each can be done again and again. Coin wealth, Fund research and Patronage are steady work for a city with nothing else to do: they begin again by themselves until you order something. The road to space needs a launch pad. A Satellite lets you see the whole globe, and the Moon landing opens space: the view of your star and its worlds, and a station over your home world from which everything out there is done."],
 ["The capital", "Each change of government lets you click a new capital on the map for free, until the end of the next turn. You can also move it at any other time, from the Government screen or with the crown beside a city's name, but that costs 15 loyalty in every other city, twice that in the old capital, and gold once you know Currency. A camp can be your first capital. A red ! on the capital button says when you may choose."],
 ["Loyalty", "The loyalty of a settlement is the share of its people who stand by you. Culture, faith, happiness, health, crime, garrisons, buildings, distance from the capital, war and foreign spies make it what it is, and the city panel lists what each is worth. It does not run dry: put right what is wrong and it recovers. The share decides whether a city is loyal (65% and up), neutral (45%), unloyal (30%), unrestful (15%) or rebellious. A city takes one step at a time, once the share has pointed that way for 4 turns, and the panel counts them. Beside an unrestful city rebels may rise. One that stays rebellious for 6 turns breaks away as a free city, never the capital. A single deed, such as a festival or the work of spies, is forgotten little by little. Settlements you found more than 7 tiles from the capital, and one more for each age, are much less loyal, and colonies feel only a quarter of that. The settling lens shows the loss on each tile. A free city stays free until some people's influence there is strong enough, then joins them after a number of turns. If nobody's is for 24 turns, it becomes a city state of its own. What turns a city against you weighs twice as much as what binds it, so a city needs several good reasons to stay. The stronger the influence, the sooner.\n\nYou can also set a village, town or city free yourself, with the button beside its name. It needs one of three grounds: most of its people follow another culture, you annexed it, took it or won it over, or it is unloyal or worse. The capital, your last settlement, young colonies and places under siege cannot be set free. A free city that you let go thinks well of you."],
 ["Colonies", "An ordinary settlement too far from your capital drifts away. Once the Compass opens the age of exploration and the deep ocean with it, villages train colonists, who found a colony beyond that distance instead. The settling lens shows such ground in orange for settlers, and colonists can settle only there.\n\nA colony has 10 turns to become a town. It needs a trade route to one of your own settlements and 60 loyalty, both at once. It starts at 40, and life in a new land is hard. The route home brings new families and lifts loyalty. A garrison, a governor, contented people and public buildings help too. Beasts and raiders on the road stop the route, so guard it. The moment both are met it is a town and stays for good. Distance from the capital costs it only a quarter of the usual loyalty, as a colony and as a town. If it falls short, it is abandoned. The ring beside its name counts the turns, and its panel shows what is missing.\n\nA colony runs itself for as long as it is one. It chooses its own work and leads its own troops, and all it makes is yours. Once it stands for good you can leave it so, or make it a full city from its panel."],
 ["Governors", "Learn Government to appoint your first governor. Newer governments keep more of them. Three turns after you send one to a city they take office there, and their gifts help it. The city is still run by you until you hand it over with the button on its Governor page. From then on they choose its work and its fields, mend and improve its land, buy what is worth it, raise a garrison and lead it, and run the merchants and trade routes based there. They also buy land, spread the city's centre into new districts and begin wonders they can finish in good time. You can still queue and buy things there yourself: press Queue or Buy in its Production panel, and your order goes first. The city stays wholly yours, with all its gold, science and goods.\n\nWith every level a governor can run one more city, as long as it is joined to their seat by road, rail, a trade route or harbors. Tell them what to aim for: balance, growth, industry, gold, science, culture or the military.\n\nFrom the Planetary Age a governor can take a whole world, and then runs every city on it. Orbital, stellar and galactic stations take governors too, who order their buildings, works and craft. Send one from the Governors screen or from the panel of the place.\n\nCities that run themselves never send out settlers, colonists or hunter-gatherers, and all units you order there stay yours to command. Take a city back at any time from its panel, or a single unit by giving it an order. Governors spend at most a tenth of the treasury on a purchase, once a turn, and you can forbid it."],
 ["Natural disasters and plague", "Disasters follow geography: earthquakes on faults, eruptions at volcanoes, floods on rivers, storms on warm coasts. A flood runs along the river, farther the worse it is, and a navigable river floods the level ground beside it too. Levees take half of the harm off a level 1 flood and a quarter off level 2. Floodwalls stop level 1, halve level 2 and take a quarter off level 3. Both halve the good that the mud does afterwards. A tsunami drowns every low shore within its reach. Ground that a flood, ash or fire has crossed gives more food for some turns once it has healed. Plague breaks out in large, sick or crowded cities and travels along trade routes. Aqueducts, hospitals and medicine shorten it. A short film shows each disaster that touches you; press any key to skip it."],
 ["Great works, relics and artifacts", "Great artists make paintings, writing and music, all of them real works. Open one to see it, read from it or hear it. Relics need a religion and its holy city in your hands: choose one relic at a time in the Religion screen, and the first people to finish its three steps keeps it. Archeologists dig where people really lived: old camps, standing stones, tombs, lost towns and ancient wonders become sites a while after they are left. Paleontologists may search any open ground and need luck. Libraries, theaters, temples, museums and some wonders have slots, and the palace in your capital has one slot for anything. The Museum in the Great People and Works panel shows everything your cities display, room by room: walk with the arrows, and drag a piece to pick it up and turn it. Homes for works moves them between cities."],
 ["Founding a camp", "The band of hunter-gatherers that founds a camp settles there. When a camp breaks up or you disband it, half of its people reach your other settlements and the others are lost to the wild. From your last one a band sets out again, and half of the others go to live among other peoples. It starts with one resident. A people that has no settlement and no hunter-gatherers, settlers or colonists left is out of the game, whatever troops it still has. A camp is a fire and the people round it. It lasts 5 turns, or 10 once you know Shelter, and waits up to 3 turns more for a band that is nearly ready.\n\nA camp becomes a village in one of two ways: it has a farm of its own, or a trade route connects it to a village or anything larger, yours or that of any people you are not at war with. It is then a village for good, even if the farm or the route is lost later. Learning Agriculture alone does not do it. Peoples who never farm can use a pasture.\n\nA family alone on open land always finds at least 2 food to spare each turn, a hearth adds 1, and its second resident comes within 3 turns or so. With two residents a camp can send out hunter-gatherers, and a village or city settlers and colonists. One resident leaves with them, and each one you make takes a quarter more work than the first.\n\nCamps train hunter-gatherers and villages train settlers. A settler founds a village straight away. A village or city on land that cannot feed it shrinks from hunger and people moving away, and is deserted once the last family has gone. Your capital never is. What a camp builds keeps it there longer, every time it is built. Projects of the stone ages do as well, one turn for every 12 industry. Every structure older than Agriculture counts, for 1 to 3 turns by what it costs: a hearth, an earth mound or a fish trap 1, a standing stone, an earth tomb, a granary or fishing boats 2, a stone alignment or a stone circle 3. Göbekli Tepe and Stonehenge keep it there 10 turns longer. Paths do not count. Only camps can raise standing stones, stone circles, stone alignments, earth mounds and earth tombs, and these stay when the camp has gone. Train new hunters from the camp to keep exploring, and a scout with a dog after Domestication."],
 ["Wild animals", "Herds and predators roam the land. Deer, gazelles, reindeer, wild horses and wild sheep bolt when approached. Aurochs, bison, boar, bears, mammoths and elephants stand and fight. Wolves, lions, tigers and crocodiles hunt your people and raid small camps. Move a fighting unit onto a herd to strike it. A kill heals the hunter and feeds the nearest settlement, which grows a little. After Domestication, a hunter beside wild horses, wild sheep or aurochs can tame them. The same technology shows on the map where herds and game can be kept, and Animal Husbandry builds the pastures and camps for them. In the stone ages mammoths, woolly rhinos, giant elk, sabertooths, cave lions, dire wolves and cave bears fill the land and predators attack boldly. They die out little by little as the ages pass, so keep weak bands near a guard."],
 ["Barbarian camps", "Camps rise in open country that nobody can see, up to two for every people. Nobody can settle beside one, but a border that grows over a camp scatters it. They grow from huts to a stronghold and send out raiders, horsemen and war bands that rob travellers, burn infrastructure and besiege towns. Fourteen great clans each hold to their own land, from the Frost kin of the tundra to the Reef pirates of warm islands, and each raids in its own way. Pay a warlord tribute for up to 10 turns of truce, but they may break their word and come for you sooner. A town they storm is razed; a people's last town is only sacked. Scouts, forts and patrols keep hidden country watched, and burning a camp pays gold."],
 ["Infrastructure", "Cities raise infrastructure on the rural tiles they control: farms, pastures, plantations, mines, quarries, lumber mills, windmills, forts, fisheries, roads and power plants. Choose one under Production, then click a marked tile. Each costs industry and materials and needs the right ground. Farms want grassland, plains or savannah, or a river in the desert; tundra, woods, wetlands, hills and dry desert wait for the right technology. Mines stand only on an ore or a stone you know. A deposit gives twice as much with its own infrastructure. Roads share a tile with anything else. Forts, city walls and settlements on other worlds take the look of your age."],
 ["Buildings and their sites", "Buildings join the city, and what stands keeps its place as more rises around it. Each changes its look with the ages. Press ◈ beside one to raise it on matching infrastructure instead: a watermill on a farm, a foundry on a mine or a market on a plantation gives extra yield. Watermills need a river, harbors a coast and aqueducts high ground or fresh water."],
 ["Wonders", "Each wonder takes a whole tile, stands only on its own kind of ground, and many need a building first. The Pyramids want desert plains, Petra dry hills, Machu Picchu a hill under a mountain, the Great Library a library. Production lists what is missing. Press ◈ to choose among valid tiles. Wonders cannot be bought. Notre-Dame, the Pantheon, the Colosseum and others like them rise in the city centre instead, one to each centre tile. Every wonder has a bonus of its own. Where a wonder belongs to a faith, you must found a religion first."],
 ["Great cities", "Houses multiply with the population and spread across the city's tile and past its edges. When a city becomes a megacity you choose where its centre grows: pick a neighbouring tile, up to three in all. When Steel is known and a megacity's sprawl meets a neighbouring city, join them into a megalopolis from the city panel. It has one population and one production. Megastructural Engineering lets a megalopolis become an ecumenopolis, one city for the planet, once every other people is your ally or vassal. Then the whole planet runs from one panel while you turn to the stars."],
 ["Resources", "Resources come in four groups. Plants feed people or sell as cash crops. Animals graze, swim or roam. Every city keeps its own stores, shown on the right while you plan its work or trade; gold is the one thing they share. Sister cities send each other what an order needs, and a tap on a good calls for more of it. Stone is cut in quarries. Once you can mine, the map marks every ore whose technology you know, such as iron after Bronze or oil after Petroleum. Where a mine is being placed, each tile names its ore, says there is none, or gives the chance of one you cannot name yet. Luxuries belong to regions: each part of the world has about two crops and two stones or metals of its own that few others have, so some must be settled for or traded for. A settlement founded on a luxury earns it once you know how to work it. The Map tab of a new game sets how many deposits the world holds. Gems, silver and other luxuries are never spent: worked and improved, each one brings gold and culture and makes every route from its city worth more. Copper makes bronze in a smelter, iron and coal make steel in a foundry, a refinery makes oil from coal, and a stable breeds horses for mounted troops. Energy is measured in megawatts for each city."],
 ["Energy", "After Electricity, cities draw power for their residents and industry. Coal and oil plants burn fuel, need workers and foul the air. Dams need rivers between hills, geothermal plants volcanic ground, solar farms dry open plains, wind farms hills and coasts, and nuclear plants cooling water and uranium. Power lines run from city to city like a road, tile by tile, and every city on the same grid shares what its stations have to spare. A fusion plant burns helium-3 for 420 MW instead of 260, and an antimatter reactor gives 900 MW a gram at a time. Railways carry goods and troops fastest. A water main brings fresh water from a city that has it to one that has none. Pillaging or bombing a tile cuts whatever runs through it. A fully powered city makes 12% more industry and 20% more science."],
 ["Movement and sight", "Hunters start with two moves and two sight. Nights are dark until you know Fire; after that units carry torches and see as far as by day. Every unit starts the turn with all its moves, and one sent on a longer way walks on as each turn ends. Hills, jungle, wetlands, river crossings and embarking or landing each cost an extra move, but a rested unit can always take one step, however hard. Nobody can embark or land where the shore is a cliff. Seafaring lets civilians and light troops embark on lakes, navigable rivers and shallow seas. Heavy troops need Sailing. Nobody sails the deep ocean before the Compass, and even then every ship out there loses 15 HP a turn and cannot mend. Hills extend sight. Forest, taiga and jungle shorten it. Settlements follow the same rules, starting from three sight. High ground and trees can hide units behind them."],
 ["Hunting and gathering", "Hunt and gather heals a band of hunter-gatherers by 10 HP for each point of food on its tile, and takes the rest of its turn. Ground that has just been gathered gives nothing until it recovers, whoever was there, so keep moving. A band in full health that stands in your own territory gathers for the city there instead: the city gets the food, wood, stone and whatever else the tile yields. The food fills the bar toward the next resident at once: 5 food bring the second, 10 the third, 15 the next and so on. Wood, stone and other materials come from the tiles a camp or city works: forests give wood, hills give loose stone until Construction, and quarries cut it after that. Killing a wild animal also heals the hunter and feeds the nearest settlement."],
 ["City purchases", "Units, structures and projects are paid for when you order them: the materials leave the city's stores at once, and cancelling gives them back. Turn the switch above the list from Industry to Buy to pay with money instead and have it at once. Wonders cannot be bought. Research Currency first. While Buy is on, click a price on the globe to buy that tile. The gold marker shows which tile will join the settlement next and roughly when."],
 ["Seasons", "A season lasts 8 turns. In mild and cold countries the fields and the hunt give most in autumn and little in winter: half of the usual, or a third in the far north. In the tropics there is a wet season and a dry one instead. Pottery, farming, engineering, steam and electricity, a granary, and fresh water in the tropics each make good a part of the lean season. Fishing goes on all year. Point at the clock to see what the season does to your capital."],
 ["The ages", "Every age lasts as many turns as the others. How many is the length of the game: Blitz, Quick, Standard or Epic. You choose the age a game begins in and the one it is won in, and the paths to victory open when three quarters of that age are over.\n\nApart from its weather, nothing about an age is staged. What marks an age comes from what peoples know and do. Troops for real wars need bronze. How many towns a ruler can hold together grows with farming, government, iron, laws, roads, paper, print, steam and wires, and a realm that outgrows them comes apart. Crowded towns without drains or doctors breed sickness, and merchants carry it along their rounds. Factories pay wages that draw families from the fields. Print and newspapers make people mind foreign rulers more. Two peoples who both know Nuclear Physics no longer attack each other."],
 ["Growth of settlements", "Camps, villages, cities, colonies and city states all grow by one rule: births less deaths, in percent of their people a turn. The Population tab lists what goes into each.\n\nFood to spare, health, fresh water, happiness and low taxes bring births, and a few people on open land have many. Idle hands, war weariness, heavy taxes and hunger cost births.\n\nEarly on many are born and many die. Shelter, Pottery, Agriculture, Masonry, Iron and other tools of the first ages ease that hard life one by one. Engineering, Medicine, Chemistry and other technologies, with aqueducts, bathhouses and hospitals, bring deaths down while births stay high, and a city booms. City life, factories, libraries, schools, universities and laboratories, and learning such as the Printing Press, Sociology and Computers, then bring births down too. The most learned cities stay level or shrink a little unless people move in. Small towns keep more children than big cities. Hunger, plague and siege raise deaths, and so does an ageing people.\n\nFood that is gathered, hunted, traded or given feeds new families at once. People who move in or out are counted apart, as migration."],
 ["Work in buildings", "Residents can work in buildings as well as on the land. Early buildings have one place, those of the Middle Ages and early modern times two, and those of the industrial age and later three.\n\nSome work needs schooling: libraries, schools, universities, observatories, banks, stock exchanges, hospitals, broadcast towers, electronics plants and laboratories. Each of them has one place, and one more for each of two other houses of learning in the city, so three at most. The hover text of a building says which."],
 ["Migration", "Every place draws people or drives them off. Food, work, happiness, open land and city lights draw. Hunger, crime, crowding, plague, disasters, siege and conquest drive them off. Pollution, war, enemies or rebels nearby, revolt, turmoil and loyalty under 50 drive them off too. Free governments draw people, and hard ones repel them. Each turn some of the people of a poorer place set out for a better one, more of them the wider the gap and the larger the town, and fewer the longer the road. They move freely within a country and under a migration accord, less freely along trade routes, over open borders and near borders, and never to an enemy. Settlements that a merchant links directly count as less than half as far, at home and abroad. Families go to colonies of their own people sooner and from farther away, and ships on an open trade route carry some from home to a young colony each turn. Migration only moves people: everyone who arrives somewhere has left somewhere else. People who flee war, revolt, plague or disaster cross any border within 14 tiles that is not shut. Guest right and Open door double who comes from abroad. Closed gates and Passport control stop everyone, both ways. Fascism, Communism and Autocracy let fewer leave. A city's Population tab shows who came, who went and why, and the Population lens draws it on the map. Households carry their culture and faith. Neighbours exchange knowledge through trade, migration, culture and religion."],
 ["Science", "Every resident makes 1 science a turn. Libraries, schools, universities, specialists, gifts, wonders and trade add more. All of it goes into the technology you are researching, and each technology costs a set amount of science and nothing else. Your science per turn stands in the bar at the top. What is left over when a technology is finished goes to the next. Half of that cost can come from the discovery that belongs to the technology. A technology always takes a few turns, however rich your schools are. One from an age that the calendar has not come to takes longer, the more so the further off that age is. No people runs far ahead of itself: an age opens only once every technology from two ages before it is known."],
 ["Banks and loans", "Each bank holds a set amount of gold and pays interest on it. When one is full a notice stands at the right and an ! on the city's Trade tab. The National bank comes with Fiat Currency and holds far more. Orbital, interstellar and intergalactic banks do the same out in space. Banks also lend: a debt cuts what you earn each turn until it is paid off, and a people that cannot pay goes bankrupt."],
 ["Stock market", "With Stocks and a Stock exchange, companies grow out of what each people really makes. Buy and sell shares from the Economy window. A company pays its owners a dividend every turn. Its price rises with good business and falls with war, disaster and market crashes."],
 ["Airports", "Aircraft need an airport on the land of the city that builds them. It is infrastructure: choose it under Production and place it on a flat tile. Each city keeps one. Helicopters, drones and the fighters and bombers of the space ages need it too."],
 ["Technologies", "Every people begins with Hunting & Gathering, and Stone Tools comes next. A technology needs the ones before it on its line and nothing else. All ages stand on one page: drag it sideways to move between them. Choose Research to begin, or set a goal and the way there is researched step by step. The square arrow beside the research box unfolds a list of everything you could research, with what each one gives and where it leads. You research one technology at a time and may switch without losing what is done. The goal and its requirements stay at the top left, and a red mark shows when something can be learned."],
 ["Taxes", "Once you know Currency the Economy window sets two taxes, each a share from 0 to 50%. Residents pay the domestic tax in gold. None at all pleases them and brings more births; a heavy one costs happiness, slows growth, feeds crime and lowers loyalty. Merchants of other peoples pay the foreign tax out of what they earn in your cities. A high one costs their goodwill and sends them elsewhere, and a trade pact holds it to 10%. Once you have a colony, both taxes get a second bar for your colonies. A domestic tax above 10% there costs loyalty, and a lower one wins some."],
  ["Supply and demand", "A merchant takes whatever its city can spare that the other city is short of, of as many kinds as it needs, and the load is worked out again on every trip. Whatever you buy with gold costs 15% more the next time and its materials push up the price of everything made from them. Both ease by a tenth each turn. What you buy also tells merchants what to bring, though it never adds to the gold a route earns."],
 ["The merchant's way", "A merchant takes the quickest way, not the shortest: roads and railways draw it, and hills, woods and rivers slow it, and it is seen going the way it goes. When faster roads are built the way is looked for again. In every other city on its way it stops and sells a little: a small part of the route's price, some gold for that city, and a better opinion among its people. Camels add gold to the routes of their city for each desert tile it works, and llamas for each hill. Nothing is traded with a people you are at war with."],
 ["Escorts", "Bring a fighting unit beside a merchant and choose Escort merchant. It then travels along and stands between the merchant and whoever attacks. It waits at foreign borders that are closed to it and joins again on the way home. Any other order ends the escort."],
 ["Trade lanes", "Train a Merchant, bring it into one of your settlements and select it. Every settlement in range is marked: point at one to see what a route would bring, and click it to send the merchant. With Sailing merchants take ship along coasts, and with the Compass across oceans; ships reach twice as far and move faster. The merchant travels turn by turn, trades, and pays its home city when it returns, then sets out again until you cancel or something stops it. Before Currency merchants barter surplus goods. Afterwards they mostly earn gold. Between your own cities they carry food to the hungrier one. They also carry culture, faith and word of new discoveries, improve relations, and carry luxuries and materials between your cities in every age. They leave no road behind them; roads are built. A city's Trade tab shows its own routes and the Economy window all of them. Sanctions, war and raiders end routes. You can run one route for every two cities, more with engineering, banking and trading halls. One merchant does the rounds: on the way to the far market it calls at other cities near the road, trades a little in each, and links them all. Wheels, coins, the compass and steam each add a stop."],
 ["Cultural identity","Each settlement holds the cultures of its residents. Influence, a settlement's population times its bonuses, wins residents over at home and nearby. Blended settlements gain influence and science; a foreign majority costs production. The Culture lens draws influence between settlements as arrows and shows how each one's people are divided. Foreign culture wears loyalty away. Courthouses, garrisons and your own influence and tourism hold it."],
 ["First fire","Gather stone from hills and wood from a forest: Stone Tools and Fire come from what your people do. Select a hunter on open land and found a camp."],
 ["Explore", "Drag the globe to rotate, scroll to zoom and click a tile to send the unit in hand there. A click on its own tile, or Esc, puts it down. The right button looks at a tile without giving an order. H goes home, Tab cycles units, L changes the map lens. Food is marked round gatherers and settlers in hand, and on the land of a city while you place its people. The map options can show it on all land. Settings   ·   Controls changes every button and key."],
 ["Build", "Industry comes from residents, the tiles and buildings they work, and power. Units and buildings also cost wood, stone and metals from the city's stores. Use + to queue more units. Structures can be built once per settlement. Older units and buildings go out of use as knowledge replaces them."],
 ["Discoveries", "Every technology has a discovery of its own: something your people do, hold or see that gives the idea away. Most ask for something done several times, such as mining three copper. Making a discovery pays half the cost of its technology, once, and it can be made as soon as the age of the technology is open. The knowledge tree and the research box say what each one asks for and how far you have come. A lightbulb on a card shows that its discovery is made, by your own people or by transmission.\n\nPeoples who already have a technology can bring its discovery to you. This is called transmission, and has a bar of its own on the tree. Merchants, migrants, a shared faith, a culture that mixes with yours, allies, embassies, open borders, near borders and research pacts all add to it, your present goal first. City states pass on what at least half of the peoples know, by trade or to their suzerain. Sanctions and embargoes stop trade, envoys and pacts, and halve the rest. War teaches only the arts of war. Agents can steal a discovery, and a captured city gives one away at once. It comes twice as fast from a people 8 or more technologies ahead of you, and faster for each further people you have met who knows it. Writing, Paper, Printing Press, Telecommunications and Internet each speed it up and make distance matter less."],
 ["Society", "Settlements track work, happiness, health, crime and pollution. People move toward better lives. Rule over people of another culture strains loyalty."],
 ["City states and camps", "There are two city states for every people, up to 48, unless you choose another number. City states ask favors worth 20 relations. At 20 relations you are a friend and get half of what it gives, but no gold. At 45 relations and 40 gold you become suzerain: all of it, half its gold, an ally with shared sight, and a unit, building, improvement or bonus only its suzerain has. Declare war from their audience to attack them or a barbarian camp. Conquest wins the city but never its gift, and you may raze it, make it a puppet once you know Government, or annex it once you know Laws. Any captured settlement follows the same rule, for every people. One that your own people founded can always be taken back. After 20 turns under you a city state with 30 relations can join your empire as a city, with its troops. You can send each people one gift a turn."],
 ["Diplomacy", "Open an embassy before treaties. Open borders let armies cross; research pacts bring word of discoveries; defensive pacts draw allies into wars. Before a war, sanction, wait 5 turns, denounce, and wait 5 more: each step makes the next cost less regard, and a surprise war costs the most. Hired swords fight without a declared war, and any army can blockade a trade route or rob its merchants, but the injured remember. The president and vice president each choose a resolution for the next council session, and the president may veto one result. A World election must be passed there before it is held."],
 ["War","Declare war in an audience. An attack on a settlement with troops in it falls on the settlement: they add to its defence, but not to its health, and are lost if it is taken. Terrain, rivers, high ground, weather, fortification, flanking and combined arms all count. Land troops in boats fight at half strength, and ranged and siege troops cannot attack until they land. Fortify adds 30% defense until the unit moves. Guard does the same and asks for orders when an enemy comes into sight."],
 ["Supply","Civilians, hunter-gatherers among them, never need supply. Troops are supplied for free inside your territory. Outside it they need a supply route. Without one they first live on what they carry, which lasts one turn, and one more each with Pottery, the Wheel, the Steam Engine and Automation. After that a unit is out of supply: it fights 20% weaker, every blow hurts it 10% more and it does not heal until it is supplied again. It loses no health by itself. A struck-through wagon beside the unit shows it. A supplied unit fights at its regular strength. Before Currency a route costs 1 wood a turn and reaches 6 tiles from a settlement. After Currency it costs 1 gold and reaches 12. A way of three movement is open at once, one of six on the next turn. The route then stays until the unit is out of range. While enemy troops stand across it or it cannot be paid for, nothing arrives. Mountains and unsailed water block it. Select the unit to see its route in green."],
 ["Government","Governments and policies come from technologies. When one opens a new government you may keep yours or change for free. Otherwise a government should stand 20 turns: changing sooner costs gold, loyalty and brings eight turns of turmoil. Policies can be rewritten for free when a technology brings a new one. Rewriting them at other times costs gold and loyalty and strains the country for four turns. Some policies contradict each other, such as Mercantilism and Free trade, and taking one gives up the other. Mercantilism triples the gold of routes between your colonies and your other settlements and shuts your colonies to all foreign trade."],
 ["The climate of the ages", "The Stone era opens in a glacial period. Ice and tundra reach far beyond the poles, and the sea stands so low that shallow straits and bays lie dry. Anyone can walk over such a land bridge, but nobody can settle on it. The ice draws back and the sea returns as the peoples of the world come to the New Stone age, and the country they covered comes back as it was. From then on every age has one spell of weather of its own, such as the green desert, the great drought or the little ice age. It lasts some turns, changes what certain tiles feed and makes some disasters likelier. The Environment menu says which spell it is and what it does. From the Industrial age your own factories warm the world. In the Planetary age whoever finishes Atmospheric cooling sets the warmth of the whole world, and Weather control the rain over their own land."],
 ["Global warming", "Industry leaves carbon behind, and carbon warms the planet. The Environment menu shows by how much. The warmer it is, the more often storms, floods, fires and droughts strike, and the harder. The ice caps melt first, and their water lifts the sea by up to 7 metres. Tundra turns to woodland and savannah to desert, and from one degree the sea takes low coasts, tile by tile, with everything on them. A sea wall, which takes Mechanization to build, saves its own tile and every tile beside it, and weakens tsunamis there. It does nothing against rivers: levees and floodwalls do. Ecology, Renewable Energy and Fusion Power cut your footprint, the Clean skies project cools the world, and Climate Control opens two city projects, Atmospheric cooling and Weather control. Drowned land returns when the world is cool enough."],
  ["Disaster grades", "Every disaster is measured on a scale of three grades: EF1, EF3 and EF5 for tornadoes, Category 1, 3 and 5 for hurricanes, magnitude for earthquakes, VEI for eruptions, and so on. Higher grades look bigger and do more harm. Knowledge lowers the grade that reaches you by one."],
  ["Planet", "Industry pollutes and warms the world. Storms and snow blunt every attack, and arrows and aircraft most of all. If a large world runs slowly, lower Render distance, Zoom distance and Landscape detail in the settings. Observer mode, on the Game tab of a new game, lets you watch the peoples play by themselves on any map."],
 ["Space", "Two projects lead there from a launch pad: a Satellite to see the whole globe, and the Moon landing, which opens the solar system, lets settlers set out for any world you know and leaves a station over home to begin building from. The Space button drops down the views: planet, star system, galaxy and universe. All of them work like the ground. A world, a star system and a galaxy each open the same panel as a city: production by work or money, population, and trade. Its stockpile stands on the right, and the unit in hand has its orders at the bottom.

Rings mark every place one leg away. Point at a place to see the way there, stop by stop, with the turns and the fuel. With a unit in hand, a click sends it, and a click on an enemy attacks it. Long guns reach the next place without being struck back. When its fleets and works are gone, an enemy world, star or galaxy can be besieged and taken.

A click on a world, a star or a galaxy tells what it is, who holds it and what lies there. The station there is its settlement: click its badge, its name or its row in the list to open production, population and trade. Every craft has a badge of its own that takes it in hand.

A station behaves like a city. Its buildings are docked to the station itself, while infrastructure circles the world on its own. Settlers need no station, neither where they leave nor where they land, and their towns grow on the ground under a dome. A craft you buy sets out the turn after.

Things are built from a station: an orbital station over a world, a deep space station beside a star or a belt, an interstellar station in another star system and an intergalactic station in another galaxy. Craft of the planetary age stay within one star system, those of the stellar age within the galaxy, and those of the galactic age go anywhere. Each age has a merchant and a settler of its own.

What stands on the ground of another world is built by the towns there and not by the station: surface mines, dome cities, observatories, academies and courts. Go down, open a town and choose a tile. Each town may have a mine and a dome city of its own. The station overhead is the hub of them all: it and every town below share one store, and what they make counts together.

Every world keeps its own stores. A merchant trades only where someone waits for it, so a place needs a station or a town first. Goods move only when a merchant carries them: build one in a world's production list and select it in one of your settlements. Every place it can trade with is marked in gold. Point at one to see what the route would bring, and click it to start.

To settle, build a settler in the same list, send it to a world or moon, choose the ground and land. Where the air is bad the town stands under a dome and needs future technology.

Mines on belts and rocks yield metal, scoops on the giants yield helium-3, and an antimatter ring makes antimatter round the home star, a moon or a dwarf world. Starlifters and Penrose engines make more. Antimatter fuels reactors in your cities, the great works of the stellar age and the worst of its weapons, and it is kept in store like metal. Wonders such as the space elevator, the Dyson sphere and the ringworld each stand once."],
 ["Reshaping worlds", "You can walk on any solid world or moon. Technologies of the future let you work on its air, climate, water, life and ground.

Cities shape the land around them. A city builds a sky dome on one of its tiles: air held warm and still, with no wall to see. Everything within 3 tiles of it is then yours to plant, warm, cool, flood, drain, raise or level, and storms and the rising sea stay out.

Stations shape whole worlds. In the Stellar Age an orbital station can carry an atmosphere plant, orbital mirrors, a comet harbor, a seed vault and a mantle engine. Each opens one kind of change to the whole world below, your home world included. Seas and mountains can take settlements with them. You see the risk to each before you begin, and sky domes shelter most. After that you can light a giant as a star, forge a new world from rubble, or bring a star to birth.

The great weapons are units, from space lasers and orbital strikes to those that end a world, a star or a galaxy. Lay them down at the shipyard of their age, move them within reach, and keep a warship or a battery beside them to aim. Most are used up by one shot, and any shot is an act of war. Your own home cannot be destroyed. Everyone who hears of it will hold it against you, and the council may vote you out."],
 ["Councils", "Once the space ages begin the council moves to a station. Peoples who hold many stars sit on one side, and those of a single star on the other. You may leave a council: its laws stop binding you, but trade with its members falls by a quarter. You can ask to return. Members may accuse one another, and one who is voted out loses half of that trade."],
 ["Other life", "Some stars have living worlds, each with its own colors, forests, beasts, weather and goods. A Vega spice is a spice, but no city of yours has tasted it, so every good from another star adds gold and happiness.

Other peoples live far from your home. They began at different times, and some still work stone while others hold whole reaches of the galaxy. Those without radio can be greeted and traded with. Those with ships will quarrel over borders. A fleet can assault their home; if it falls, its worlds and goods are yours. Turn all of them off with Aliens in the game setup."],
 ["Barbarians", "Hostile bands raid from their camps and answer to no people. Each camp has a name and a chief of its own. Select a camp to meet the chief, see what the band has taken and offer a ransom. Clear the camp and the raids end."],
 ["Attacks while you wait", "When others strike you between your turns, the view goes to each fight in turn and shows it. Click for the next one, or press Escape, Space or Enter to pass over the rest."],
 ["Win", "Six paths: domination, culture, religion, economy, science (the exodus needs two star colonies and a charted galaxy) and diplomacy. The victory cup tracks progress. Paths must hold for three turns. The game setup says from which age on they count: Planetary (turn 404 of 480), Stellar (432, the usual choice) or Galactic (458). From the Planetary Age on, every path also asks for places of that age: 4 worlds or moons beyond home, 5 other star systems or 3 other galaxies, and never more than half of what the map has. Towns, claims and stations all hold a place. More places than that go on adding to your progress, and for domination two more weigh as much as a rival capital. Only the last people left wins sooner. At the turn limit the highest standing wins."],
 ["Saving", "Every game has an autosave of its own, written at the end of each turn, and a new game never replaces the saves of another. Save as often as you like from the game menu or with F5: each save is kept. Load game lists them all, the newest first. F9 goes back to the newest save of the game you are in. Load an earlier save and the turns played after it are kept too. A victory or defeat never overwrites the autosave: it keeps the last turn you could still play."],
 ["Online", "Set a seat to Online in setup to host; others choose Join online game on the title screen and enter your address."]]

func guide(): Encyclopedia.show(self)

## Testing tools: reveal, resources, discoveries, units, turns, hazards and forced endings.
var dbg_tab = 0
var dbg_side = 0
var dbg_auto = false
## Tools for testing, sorted onto tabs. They act on the chosen tile, or on the capital when none is chosen.
func debug_panel():
 var d = ui.panel(hud, 372, 112, 720, 216, Color("1a0f18c8"), Color("e07060"), 4)
 var where = chosen if chosen >= 0 else home()
 var t = sim.world.tiles[where]
 ui.txt(d, "DEBUG   ·   ~ to hide", 12, 4, 200, 24, 13, Color("e07060"))
 ui.txt(d, "tile %d   ·   %s, %s   ·   %d fps   ·   %d units, %d cities   ·   turn took %d ms" % [where, t.kind, t.bio, Engine.get_frames_per_second(), sim.units.size(), sim.cities.size(), turn_ms], 200, 4, 506, 24, 12, ui.MUTED, false, 2)
 var tabs = ["Map", "People", "Cities", "Units", "Faith & fame", "Disasters", "Space", "Endings"]
 for j in tabs.size(): ui.btn(d, tabs[j], 10 + j * 88, 30, 84, 28, func(): dbg_tab = j; rebuild(), 3 if dbg_tab == j else 0, "", 12)
 var kinds = sim.UNITS.keys()
 var hz = sim.hazards.catalog().keys() + ["Rain", "Storm", "Snow", "Cyclone"]
 var paths = ["Domination", "Cultural", "Religious", "Economic", "Scientific", "Diplomatic"]
 var c = settle if settle else (sim.city_at(where) if sim.city_at(where) else sim.capital(sim.active))
 # Every choice from a long list opens as one, with a box to search it.
 var pick = func(what, list, at, done): return [what + ": " + list[at] + "  ▾", func(): dbg_pick = {"what": what, "list": list, "at": list[at], "done": done, "find": ""}]
 var works = func(kinds_): return sim.Treasures.RELICS.keys() if kinds_.is_empty() else sim.Treasures.ITEMS.keys().filter(func(k): return (sim.Treasures.FOSSILS.has(k) if kinds_ == ["Fossil"] else sim.Treasures.kind(k) in kinds_ and not sim.Treasures.FOSSILS.has(k)))
 var gift = func(what, kinds_): return [what + "…", func(): var list = works.call(kinds_).filter(func(k): return not sim.legends.has(k)); if list: dbg_pick = {"what": what, "list": list, "at": "", "done": dbg_gift, "find": ""}, "Choose one from the list"]
 var rows = [
  [["Reveal the whole map", dbg_reveal, "Clears all cloud at once and for good"], ["Full sight: " + ("on" if g.full_sight else "off"), dbg_full, "See every unit everywhere, every turn"], ["Hide the map again", dbg_hide], ["Fly to the capital", func(): g.focus(home())], ["Day and night: " + ("on" if g.cycle else "off"), func(): g.cycle = not g.cycle], ["Next season", func(): sim.turn += 8; g.season = Almanac.season(sim.turn)]],
  [["+500 gold, +50 goods", dbg_rich], ["Next age", dbg_age.bind(false)], ["All technologies", dbg_age.bind(true)], ["Learn the goal", dbg_goal], ["+1 turn", dbg_turns.bind(1)], ["+10 turns", dbg_turns.bind(10)], ["+50 turns", dbg_turns.bind(50)], ["+40 opinion everywhere", func(): for o in sim.players: if o != sim.p: sim.p.opinion[o.id] += 40; o.opinion[sim.active] += 40], ["Meet everyone", dbg_meet], ["+100 legitimacy", func(): sim.p.legit = 100.0]],
  [["Finish production", dbg_finish], ["+3 residents", dbg_grow.bind(3)], ["Make it a megacity", dbg_mega.bind(c)], ["Heal walls", func(): for o in sim.towns(sim.active): o.hp = sim.city_max(o); o.armor = sim.armor_max(o)], ["Loyalty −30", dbg_loyal.bind(c, -30)], ["Loyalty 100", dbg_loyal.bind(c, 100)], ["Rebels rise", func(): if c: sim.Loyalty.rise(sim, c, dbg_rng())], ["Break away", func(): if c and sim.towns(c.owner).size() > 1: sim.Loyalty.secede(sim, c)], ["Every building", dbg_build.bind(c)]],
  [pick.call("Unit", kinds, dbg_unit, func(k): dbg_unit = kinds.find(k)), ["Spawn " + kinds[dbg_unit], dbg_spawn.bind(kinds[dbg_unit], where)], ["For " + sim.label(dbg_side % sim.players.size()), func(): dbg_side = (dbg_side + 1) % sim.players.size()], ["Refresh all units", func(): for u in sim.troops(sim.active): u.mp = sim.pace(u); u.hp = 100], ["Rank up the unit", func(): if actor: actor.xp = maxi(actor.xp, sim.Warfare.next_level(actor))], ["Send unit here", func(): if actor and chosen >= 0: actor.at = chosen], ["Remove unit", func(): if actor: sim.units.erase(actor); actor = null]],
  [["Earn a great person", dbg_person.bind("")], ["Earn a prophet", dbg_person.bind("Prophet")], ["Earn a relic", dbg_relic], ["Earn an artifact", dbg_artifact], ["Earn a fossil", dbg_artifact.bind(true)], ["Earn a great work", dbg_work], gift.call("Relic", []), gift.call("Artifact", ["Artifact"]), gift.call("Fossil", ["Fossil"]), gift.call("Great work", ["Painting", "Music", "Writing"]), ["Convert this city", func(): if c and sim.p.faith: c.faith = {sim.active: c.pop}], ["Win this city's culture", func(): if c: c.culture = {sim.active: c.pop}], ["+100 culture", func(): sim.honor(sim.p, 100)], ["+500 tourism", func(): sim.p.tourism += 500]],
  [pick.call("Disaster", hz, dbg_hazard, func(k): dbg_hazard = hz.find(k)), ["Strike " + hz[dbg_hazard], dbg_strike.bind(hz[dbg_hazard], where)], ["Clear fallout", func(): for x in sim.world.tiles: x.erase("fallout")], ["End plagues", func(): for o in sim.cities: o.erase("plague")], ["Wonder scene", dbg_scene.bind("wonder")], ["Natural scene", dbg_scene.bind("natural")], ["Person scene", dbg_scene.bind("person")]],
  [["Walk on the Moon", dbg_space], ["+20 components", func(): sim.gain(sim.p, "Components", 20)], ["+50 of each realm", func(): sim.gain(sim.p, "Antimatter", 50); sim.gain(sim.p, "Helium-3", 50)], ["Solar system", func(): dbg_space(); open_solar()]],
  [pick.call("Ending", paths, dbg_path, func(k): dbg_path = paths.find(k)), ["Win: " + paths[dbg_path], dbg_win.bind(paths[dbg_path])], ["Lose to a rival", dbg_lose.bind(false)], ["Lose: eliminated", dbg_lose.bind(true)]]]
 var x = 10
 var y = 66
 for item in rows[dbg_tab]:
  var w = 206 if item[0].begins_with("Spawn") or item[0].begins_with("Strike") or item[0].begins_with("Win: ") else (240 if item[0].ends_with("▾") else 170)
  if x + w > 712:
   x = 10
   y += 36
  ui.btn(d, item[0], x, y, w, 32, func(): item[1].call(); if mode == "play": update_map(true), 0, item[2] if item.size() > 2 else "", 13)
  x += w + 6
 if dbg_pick: dbg_choose(d)

## A list that drops down from the debug panel: type to narrow it, scroll, and click.
var dbg_pick = {}
func dbg_choose(d):
 var box = ui.panel(d, 10, 102, 330, 420, Color("1a0f18f8"), Color("e07060"), 4)
 var find = ui.put(box, LineEdit.new(), 8, 8, 274, 34, true)
 find.placeholder_text = "Search %d" % dbg_pick.list.size()
 find.text = dbg_pick.find
 find.add_theme_font_override("font", ui.BODY)
 find.add_theme_font_size_override("font_size", 15)
 ui.btn(box, "×", 288, 8, 34, 34, func(): dbg_pick = {}; rebuild(), 2)
 var hold = ui.put(box, Control.new(), 8, 50, 314, 362, true)
 var show = func():
  for k in hold.get_children(): k.queue_free()
  var list = dbg_pick.list.filter(func(k): return dbg_pick.find == "" or dbg_pick.find.to_lower() in k.to_lower())
  var a = ui.scroll(hold, 0, 0, 314, 362, maxi(30 * list.size(), 30))
  for j in list.size(): ui.btn(a, list[j], 0, j * 30, 296, 28, dbg_took.bind(list[j]), 3 if list[j] == dbg_pick.at else 0, "", 13)
  if not list: ui.txt(a, "Nothing matches", 8, 4, 280, 24, 13, ui.MUTED)
 show.call()
 find.text_changed.connect(func(t): dbg_pick.find = t; show.call())
 find.text_submitted.connect(func(t):
  for k in dbg_pick.list: if t.to_lower() in k.to_lower(): return dbg_took(k))
 find.grab_focus.call_deferred()
func dbg_took(k):
 var done = dbg_pick.done
 dbg_pick = {}
 done.call(k)
 rebuild()
 if mode == "play": update_map(true)
func dbg_gift(k):
 if k in sim.Treasures.RELICS: sim.Treasures.finished(sim.p).append(k)
 sim.Treasures.acquire(sim, sim.p, k, sim.Treasures.kind(k) + " earned")
 play_scenes(work_scenes())
func dbg_artifact(fossil = false):
 for k in sim.Treasures.ITEMS:
  if not sim.legends.has(k) and sim.Treasures.kind(k) == "Artifact" and sim.Treasures.FOSSILS.has(k) == fossil: return dbg_gift(k)

func dbg_rng():
 var rng = RandomNumberGenerator.new()
 rng.randomize()
 return rng
func dbg_goal():
 var k = sim.p.target
 if k and k not in sim.p.tech: sim.p.tech.append(k)
 sim.p.age = max(sim.p.age, sim.lore.age_of(sim, sim.p))
 sim.p.target = sim.lore.suggest(sim, sim.p)
func dbg_hide():
 g.full_sight = false
 sim.p.seen.clear()
 sim.p.vision.clear()
 sim.refresh_vision(sim.p)
func dbg_meet():
 for c in sim.cities: sim.see(sim.p, c.at, 1)
 meet_news()
func dbg_mega(c):
 if not c: return
 c.pop = 40
 c.people = 40.0
 sim.claim_land()
func dbg_loyal(c, n): if c: c.loyalty = 100.0 if n == 100 else maxf(0.0, c.get("loyalty", 100.0) + n)
func dbg_build(c):
 if c: for k in sim.BUILD: if k not in sim.WONDERS and k not in c.built and sim.has(sim.BUILD[k][0]): c.built.append(k)
func dbg_person(kind):
 var free = sim.PEOPLE.keys().filter(func(k): return not sim.legends.has(k) and (kind == "" or sim.PEOPLE[k][0] == kind))
 if not free: return
 sim.legends[free[0]] = sim.active
 if not sim.p.has("claims"): sim.p.claims = []
 sim.p.claims.append(free[0])
 open("Legends")
func dbg_relic():
 for k in sim.Treasures.RELICS:
  if sim.legends.has(k): continue
  sim.Treasures.finished(sim.p).append(k)
  sim.Treasures.acquire(sim, sim.p, k, "Relic earned")
  return play_scenes(work_scenes())
func dbg_work():
 for k in sim.Treasures.ITEMS:
  if sim.legends.has(k) or sim.Treasures.kind(k) not in ["Painting", "Music", "Writing"]: continue
  sim.Treasures.acquire(sim, sim.p, k, "Great work")
  return play_scenes(work_scenes())
func dbg_space():
 dbg_age(true)
 for k in ["Satellite", "Moon landing", "Orbital station"]: if k not in sim.p.projects: sim.p.projects.append(k)
 sim.Realms.stations(sim.p)[sim.system.home_body()] = sim.turn
 sim.refresh_vision(sim.p)

func dbg_full():
 g.full_sight = not g.full_sight
 if g.full_sight:
  dbg_reveal()
  for i in sim.world.tiles.size(): sim.p.vision[i] = true
 g.paint()
## Every tile known, every cloud gone, in one step.
func dbg_reveal():
 for i in sim.world.tiles.size(): sim.p.seen[i] = true
 g.reveal_now()
func dbg_rich():
 if sim.has("Currency"): sim.p.stock.Gold += 500
 for k in sim.p.stock: if k != "Gold": sim.gain(sim.p, k, 50, settle if settle and settle.owner == sim.p.id else null)
func dbg_age(all):
 var limit = 99 if all else sim.p.age + 1
 for k in sim.lore.nodes:
  if sim.lore.nodes[k].age <= limit and k not in sim.p.tech: sim.p.tech.append(k)
 sim.p.age = max(sim.p.age, sim.lore.age_of(sim, sim.p))
 sim.p.target = sim.lore.suggest(sim, sim.p)
func dbg_finish():
 for c in sim.towns(sim.active):
  if c.job:
   sim.settle_work(c)
   c.prod = max(c.prod, job_cost(c.job))
func dbg_grow(n = 3):
 for c in sim.towns(sim.active):
  c.pop += n
  c.people = float(c.pop)
func dbg_spawn(k, at):
 var side = dbg_side % sim.players.size()
 var u = sim.spawn(side, k, at)
 if side != sim.active: return
 if k == "Great person":
  var free = sim.PEOPLE.keys().filter(func(x): return not sim.legends.has(x))
  u.person = free[0] if free else sim.PEOPLE.keys()[0]
  sim.legends[u.person] = sim.active
  sim.p.people.append(u.person)
 sim.see(sim.p, at, 2)
 focus_unit(u)
func dbg_scene(kind):
 debug_on = false
 var at = chosen if chosen >= 0 else home()
 match kind:
  "wonder": scene("wonder", at, "Pyramids", "Completed in " + (sim.towns(sim.active)[0].name if sim.towns(sim.active) else "the wild"), "dawn")
  "natural":
   var i = sim.world.naturals[0] if sim.world.naturals else at
   sim.see(sim.p, i, 1)
   update_map(true)
   var t = sim.world.tiles[i]
   scene("natural", i, t.get("natural", "Wonder"), "Natural wonder", "dawn", str(t.get("natural_id", -1)))
  "person":
   dbg_spawn("Great person", at)
   scene("person", at, actor.person, sim.PEOPLE[actor.person][0], "discover")

func dbg_turns(n = 10):
 for i in n:
  sim.next_turn()
  if sim.winner >= 0: break
 g.set_fronts(sim.skies.packed() if weather_on else sim.skies.packed_empty())
func dbg_strike(kind, at):
 if sim.Tempests.KINDS.has(kind):
  # One from beyond the planet comes to the nearest place of its sort, and the view goes there.
  dbg_space()
  var scale = sim.Tempests.KINDS[kind][0]
  var from = {"planetary": sim.system.bodies[2].name, "stellar": sim.galaxy.systems[sim.galaxy.home].name, "galactic": "Home galaxy"}[scale]
  var spots = sim.Armada.places(sim, scale, from).filter(func(k): return sim.Realms.kind(sim, scale, k) in sim.Tempests.KINDS[kind][1] and (kind == "Debris cascade" or not sim.Realms.home(sim, k)))
  if spots.is_empty(): return toast("No place here for a " + kind.to_lower())
  if not sim.Realms.home(sim, spots[0]): SpaceDebug.own(sim, sim.p, scale, spots[0])
  sim.Tempests.brew(sim, kind, spots[0], randi() % 3).due = sim.turn + 1
  fly_to(scale, spots[0])
  return
 if kind in ["Rain", "Storm", "Snow", "Cyclone"]:
  sim.skies.fronts.append({"p": sim.world.tiles[at].p.normalized(), "kind": kind, "r": 0.16, "life": 6, "age": 0})
  g.set_fronts(sim.skies.packed())
  return
 var towns = sim.towns(sim.active)
 if not towns: return
 towns.sort_custom(func(a, b): return sim.world.near(a.at, at) < sim.world.near(b.at, at))
 var rng = RandomNumberGenerator.new()
 rng.randomize()
 # It falls on the town where it can happen there, and otherwise on the nearest ground of its kind: a wave needs the sea
 # and an eruption a volcano, or there is nothing to see.
 var spot = towns[0].at
 var town = towns[0]
 if kind not in ["Meteorite", "Plague"] and not sim.hazards.risk(sim.world, spot).has(kind):
  spot = -1
  for i in sim.world.tiles.size():
   if sim.p.seen.has(i) and g.laid(i) and not sim.world.tiles[i].has("natural_id") and (spot < 0 or sim.world.tiles[i].p.distance_squared_to(sim.world.tiles[town.at].p) < sim.world.tiles[spot].p.distance_squared_to(sim.world.tiles[town.at].p)) and sim.hazards.risk(sim.world, i).has(kind): spot = i
  if spot < 0: return toast("No land you know of can have this: " + kind.to_lower())
  town = sim.hazards.nearest(sim, spot)
 sim.hazards.strike(sim, kind, town, spot, rng.randi() % 3, rng)
 if sim.hazards.recent:
  staged = sim.hazards.recent.back()
  if kind == "Meteorite": g.reground([staged.path[0]])
  scene("disaster", stage_spot(staged), kind, staged.msg, DISASTER_SOUND[kind], kind)
  return
 toast(kind + " struck " + (town.name if town else "in empty country"))
func dbg_win(path):
 sim.winner = sim.active
 sim.win_path = path
 for row in sim.standings(sim.p):
  if row[0] == path: sim.ending = row[4]
 debug_on = false
 end_game()
func dbg_lose(gone):
 debug_on = false
 if gone:
  sim.cities = sim.cities.filter(func(c): return c.owner != sim.players[0].id)
  sim.units = sim.units.filter(func(u): return u.owner != sim.players[0].id)
  sim.claim_land()
  if sim.turn <= 3: sim.turn = 4
  sim.ending = "Eliminated"
 else:
  sim.winner = 1
  sim.win_path = "Cultural"
  sim.ending = "Golden age"
 end_game()

## Toggles for what the map draws, opened from the gear beside the lens button.
func map_options():
 var rows = [["Resource icons", atlas.show.res, func(): atlas.show.res = not atlas.show.res],
  ["Food", int(atlas.show.yield) > 0, func(): atlas.show.yield = (int(atlas.show.yield) + 1) % 3, ["Off", "Where needed", "All land"][int(atlas.show.yield)]],
  ["Settlement names", atlas.show.names, func(): atlas.show.names = not atlas.show.names],
  ["Wonder names", atlas.show.wonders, func(): atlas.show.wonders = not atlas.show.wonders],
  ["Unit badges", atlas.show.units, func(): atlas.show.units = not atlas.show.units],
  ["Hex grid", g.grid > 0.0, func(): g.grid = 0.0 if g.grid > 0.0 else 0.28; g.terrain_mat.set_shader_parameter("grid", g.grid)],
  ["Borders", g.ribbons.bordered, func(): g.ribbons.show_borders(not g.ribbons.bordered)],
  ["Weather fronts", weather_on, func(): weather_on = not weather_on; g.weather_on = weather_on; g.set_fronts(sim.skies.packed() if weather_on else sim.skies.packed_empty())]]
 var h = rows.size() * 36 + 12
 var d = ui.panel(hud, beside(), foot() - h, 256, h, ui.INK, ui.LINE)
 for j in rows.size():
  var r = rows[j]
  var b = ui.btn(d, "", 6, 6 + j * 36, 244, 33, func(): r[2].call(); rebuild(), 3 if r[1] else 0)
  ui.txt(b, r[0], 12, 4, 150, 25, 15, ui.PALE if r[1] else ui.MUTED)
  ui.txt(b, r[3] if r.size() > 3 else ("On" if r[1] else "Off"), 122, 4, 110, 25, 14, ui.SEA if r[1] else ui.MUTED, false, 2)

func big_map():
 var d = frame("World map", 1200, 700)
 var mini = ui.put(d, Mini.new(), 40, 92, 1120, 560, true)
 mini.atlas = atlas
 mini.big = true
 mini.clip_contents = true
 mini.on_pick = close
 zoomers(d, mini, 1122, 104, 28)
 ui.txt(d, "Click anywhere to fly there   ·   Hold and move to look around   ·   Wheel to draw the map in", 40, 656, 600, 30, 14, ui.MUTED)

func chronicle(): State.paths(self)

func handoff():
 if is_instance_valid(notice): notice.queue_free()
 var d = ui.panel(hud, 0, 0, 1440, 810, Color("133a3c"), ui.INK)
 ui.icon(d, "Crest", 672, 180, 96, Color.WHITE)
 ui.txt(d, "Pass to " + sim.label(sim.active), 200, 325, 1040, 73, 47, ui.GOLD, true, 1)
 ui.txt(d, "Player %d     /     Turn %d" % [sim.active + 1, sim.turn], 420, 422, 600, 48, 23, ui.TEXT, false, 1)
 ui.btn(d, "Ready", 530, 516, 380, 52, ready_turn, 1, "", 23, true)

## [name, icon, place in the record, what it is]
const CHARTS = [["Residents", "Citizen", 1], ["Settlements", "Home", 0], ["Technologies", "Knowledge", 2], ["Science a turn", "Knowledge", 6], ["Influence a turn", "Culture", 3], ["Gold", "Gold", 5], ["Military strength", "Military", 7], ["Wonders", "Legends", 8]]
var end_stat = 0
var end_wide = false
func victory():
 var won = sim.winner >= 0 and sim.winner < sim.humans
 var said = "Victory" if won else ("The end of the story" if sim.options.get("observe", false) else "Defeat")
 if end_wide:
  var w = frame(said, 1300, 740)
  var big_ = ui.panel(w, 24, 84, 1252, 592, ui.BLUE, ui.LINE, 6)
  replay_in(big_, 50, 8, 1152, 576)
  ui.btn(w, "Back", 24, 688, 200, 38, func(): end_wide = false; rebuild(), 1, "", 17)
  legend_row(w, 250, 692, 1020)
  return
 var d = frame(said, 1300, 740)
 # How it ended.
 var head = ui.panel(d, 24, 84, 620, 84, ui.BLUE, ui.GOLD if won else ui.LINE, 6, false)
 ui.block(head, 0, 0, 5, 84, sim.hue(sim.players[maxi(0, sim.winner) if sim.winner < sim.players.size() else 0]))
 ui.fit(ui.txt(head, (sim.label(sim.winner) + ("" if won else " prevailed")) if sim.winner >= 0 else sim.label(sim.players[0].id) + " passed into history", 20, 6, 584, 42, 28, ui.PALE, true), 580)
 ui.txt(head, "%sTurn %d   ·   %d battles won   ·   %d great people" % [sim.ending + "   ·   " if sim.ending else "", sim.turn, sim.players[0].victories, sim.players[0].people.size()], 20, 48, 590, 26, 15, ui.GOLD)
 # Standings.
 var many = sim.players.size()
 var deep = mini(230, 62 + many * 30)
 var box = ui.panel(d, 24, 180, 620, deep, ui.BLUE, ui.LINE, 6, false)
 ui.txt(box, "STANDINGS", 16, 8, 300, 22, 13, ui.GOLD)
 var cols = [["People", 16, 180], ["Cities", 210, 60], ["Population", 276, 76], ["Technologies", 358, 84], ["Influence", 448, 72], ["Wonders", 530, 74]]
 for c in cols: ui.txt(box, c[0], c[1], 30, c[2], 20, 12, ui.MUTED, false, 0 if c[1] == 16 else 2)
 ui.rule(box, 12, 52, 596)
 var a = ui.scroll(box, 0, 55, 614, deep - 59, many * 30)
 var order = sim.players.duplicate()
 order.sort_custom(func(x, y): return sim.influence_lead(x) + 40 * x.tech.size() > sim.influence_lead(y) + 40 * y.tech.size())
 for i in many:
  var f = order[i]
  var pop = sim.population(f.id)
  if f.id == sim.winner: ui.block(a, 6, i * 30, 604, 29, Color(ui.GOLD, 0.14))
  ui.block(a, 16, i * 30 + 9, 12, 12, sim.hue(f))
  var vals = [sim.label(f.id), str(sim.towns(f.id).size()), str(pop), str(f.tech.size()), "%+d%%" % sim.influence_lead(f), str(sim.wonders.values().count(f.id))]
  for j in vals.size(): ui.fit(ui.txt(a, vals[j], cols[j][1] + (20 if j == 0 else 0), i * 30, cols[j][2] - (20 if j == 0 else 0), 29, 15, ui.PALE if j == 0 else ui.TEXT, j == 0, 0 if j == 0 else 2), cols[j][2])
 # One line for each people, of whichever measure is chosen.
 var top = 192 + deep
 var plot = ui.panel(d, 24, top, 620, 676 - top, ui.BLUE, ui.LINE, 6, false)
 ui.txt(plot, "OVER TIME", 16, 10, 200, 22, 13, ui.GOLD)
 ui.choose(plot, 372, 6, 236, 32, CHARTS.map(func(c): return c[0]), end_stat, func(i): end_stat = i; rebuild(), "What the graph shows")
 graph(plot, 14, 44, 592, 676 - top - 54)
 # The map of who held what.
 var side = ui.panel(d, 656, 84, 620, 592, ui.BLUE, ui.LINE, 6, false)
 ui.txt(side, "THE MAP THROUGH THE AGES", 16, 10, 300, 22, 13, ui.GOLD)
 ui.btn(side, "Expand", 498, 6, 110, 32, func(): end_wide = true; rebuild(), 0, "See the whole map large", 14)
 replay_in(side, 14, 46, 592, 324)
 ui.txt(side, "Click the map to pause. Drag the bar to look back.", 16, 376, 590, 24, 13, ui.MUTED)
 ui.rule(side, 14, 408, 592)
 legend_row(side, 16, 420, 590)
 ui.btn(d, "Return to title", 24, 688, 300, 40, show_title, 0, "", 18, true)
 if won: ui.btn(d, "Keep playing", 976, 688, 300, 40, keep_playing, 1, "Continue the campaign as a sandbox", 18, true)
 else:
  # One player alone may see their own people through to the last age, whoever won.
  var on = sim.winner >= sim.humans and sim.humans == 1 and not net.active() and sim.win_path != "Story" and not sim.eliminated(sim.players[0])
  if on: ui.btn(d, "Keep playing", 976, 688, 300, 40, keep_playing, 1, "Continue the campaign as a sandbox", 18, true)
  ui.btn(d, "Replay the last turn", 652 if on else 976, 688, 300, 40, load_campaign, 0 if on else 1, "Go back to the start of the turn before the end", 18, true)

func legend_row(d, x, y, w):
 var each = 190
 var row = maxi(1, int(w / each))
 for i in sim.players.size():
  var f = sim.players[i]
  ui.block(d, x + i % row * each, y + int(i / float(row)) * 26 + 7, 12, 12, sim.hue(f))
  ui.fit(ui.txt(d, sim.label(f.id), x + 20 + i % row * each, y + int(i / float(row)) * 26, each - 26, 26, 14, ui.TEXT), each - 28)

func replay_in(d, x, y, w, h):
 var r = Replay.new()
 r.game = sim
 r.ui = ui
 r.atlas = atlas
 ui.put(d, r, x, y, w, h, true)

func graph(d, x, y, w, h):
 var at = CHARTS[end_stat][2]
 var chart = ui.put(d, Control.new(), x, y, w, h)
 chart.mouse_filter = Control.MOUSE_FILTER_STOP
 var spot = [-1.0]
 chart.gui_input.connect(func(e): if e is InputEventMouseMotion: spot[0] = e.position.x; chart.queue_redraw())
 chart.mouse_exited.connect(func(): spot[0] = -1.0; chart.queue_redraw())
 var pads = [52.0, 8.0, 10.0, 24.0]
 chart.draw.connect(func():
  var hist = sim.history
  var area = Rect2(pads[0], pads[1], w - pads[0] - pads[2], h - pads[1] - pads[3])
  var read = func(k, i): return float(hist[k][2][i][at]) if i < hist[k][2].size() and at < hist[k][2][i].size() else -1.0
  var most = 1.0
  for k in hist.size(): for i in sim.players.size(): most = maxf(most, read.call(k, i))
  if hist.size() < 2:
   chart.draw_string(ui.BODY, Vector2(area.position.x, h / 2.0), "Not enough turns were recorded", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ui.word(ui.MUTED))
   return
  for q in 5:
   var yy = area.end.y - area.size.y * q / 4.0
   chart.draw_line(Vector2(area.position.x, yy), Vector2(area.end.x, yy), Color(ui.word(ui.MUTED) if ui.pale() else ui.LINE, 0.55 if q == 0 else 0.22), 1.0)
   if most * q / 4.0 == int(most * q / 4.0) or most > 12: chart.draw_string(ui.BODY, Vector2(0, yy + 4), big(roundi(most * q / 4.0)), HORIZONTAL_ALIGNMENT_RIGHT, pads[0] - 8, 12, ui.word(ui.MUTED))
  for q in 5:
   var k = int((hist.size() - 1) * q / 4.0)
   var wide = 60
   chart.draw_string(ui.BODY, Vector2(area.position.x + area.size.x * q / 4.0 - (0 if q == 0 else (wide if q == 4 else wide / 2)), h - 6), "Turn %d" % hist[k][0], HORIZONTAL_ALIGNMENT_LEFT if q == 0 else (HORIZONTAL_ALIGNMENT_RIGHT if q == 4 else HORIZONTAL_ALIGNMENT_CENTER), wide, 12, ui.word(ui.MUTED))
  var found = false
  for i in sim.players.size():
   var line = PackedVector2Array()
   for k in hist.size():
    var v = read.call(k, i)
    if v >= 0.0: line.append(Vector2(area.position.x + k * area.size.x / (hist.size() - 1), area.end.y - v / most * area.size.y))
   if line.size() > 1:
    found = true
    chart.draw_polyline(line, sim.hue(sim.players[i]).darkened(0.3 if ui.pale() else 0.0), 2.0, true)
  if not found: chart.draw_string(ui.BODY, Vector2(area.position.x + 12, h / 2.0), "This game was begun before this was recorded", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ui.word(ui.MUTED))
  if found and spot[0] >= area.position.x and spot[0] <= area.end.x:
   var k = clampi(roundi((spot[0] - area.position.x) / area.size.x * (hist.size() - 1)), 0, hist.size() - 1)
   var px = area.position.x + k * area.size.x / (hist.size() - 1)
   chart.draw_line(Vector2(px, area.position.y), Vector2(px, area.end.y), Color(ui.word(ui.PALE), 0.5), 1.0)
   var rows = range(sim.players.size()).filter(func(i): return read.call(k, i) >= 0.0)
   rows.sort_custom(func(m, n): return read.call(k, m) > read.call(k, n))
   var tall = 22 + rows.size() * 17
   var left = px + 10 if px < w * 0.6 else px - 180
   chart.draw_rect(Rect2(left, 4, 170, tall), Color(ui.INK, 0.94))
   chart.draw_string(ui.BODY, Vector2(left + 8, 18), "Turn %d" % hist[k][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ui.GOLD)
   for n in rows.size():
    chart.draw_rect(Rect2(left + 8, 27 + n * 17, 8, 8), sim.hue(sim.players[rows[n]]))
    chart.draw_string(ui.BODY, Vector2(left + 22, 35 + n * 17), sim.label(rows[n]).left(16), HORIZONTAL_ALIGNMENT_LEFT, 96, 12, ui.TEXT)
    chart.draw_string(ui.BODY, Vector2(left + 110, 35 + n * 17), big(roundi(read.call(k, rows[n]))), HORIZONTAL_ALIGNMENT_RIGHT, 52, 12, ui.PALE))

func keep_playing():
 await sim.play_on()
 modal = ""
 sim.save_game()
 update_map(true)
 rebuild()

func ready_turn():
 for sent in sim.offers:
  if sent.to == sim.active and sent.from < sim.humans:
   treaty = sent
   open("Proposal")
   return
 close()
 play_scenes(war_news() + peace_news() + meet_news())

func proposal():
 var d = frame("Envoy from " + sim.label(treaty.from), 734, 365)
 ui.txt(d, "A bargain" if treaty.kind == "Deal" else treaty.kind, 45, 107, 642, 42, 26, ui.GOLD, true, 1)
 var info = {"Trade pact": "Merchants of both sides earn half as much again on routes between you.", "Exchange maps": "Both sides share their explored territories.", "Make peace": "The fighting ends immediately.", "Alliance": "Both sides gain a diplomatic ally.", "Embassy": "Each side keeps envoys in the other's capital, opening the way to treaties.", "Open borders": "Armies of both sides may cross each other's lands.", "Research pact": "Scholars share their work: each side brings the other word of its discoveries.", "Non-aggression": "Neither side may declare war without losing loyalty and trust.", "Defensive pact": "If either side is attacked, the other joins the war.", "Migration accord": "People may move freely between your settlements.", "Ultimatum": "They demand up to 25 gold. Refusing may mean war.", "Peace with reparations": "The war ends and you pay them up to 30 gold.", "Vassalage": "You become their vassal: you pay tribute each turn and join their wars."}
 ui.txt(d, sim.Parley.line(sim, sim.Parley.flip(treaty.deal)) if treaty.kind == "Deal" else info.get(treaty.kind, ""), 44, 158, 644, 74, 19 if treaty.kind != "Deal" else 16, ui.TEXT, false, 1, true)
 ui.btn(d, "Decline", 77, 256, 276, 54, respond.bind(false))
 ui.btn(d, "Accept", 377, 256, 276, 54, respond.bind(true), 1)

func respond(agree):
 sim.answer(treaty, agree)
 modal = ""
 update_map(true)
 ready_turn()

var exiting = false
func _notification(what):
 if what == NOTIFICATION_WM_CLOSE_REQUEST and not exiting:
  shutdown()

func shutdown():
 drop_stages()
 if exiting: return
 exiting = true
 set_process(false)
 set_process_unhandled_input(false)
 anthem.done = true
 # The field is a mixer. Its loops are the players below it.
 for player in effect_pool + [music] + field.playing.values():
  player.stop()
  player.stream = null
 await get_tree().create_timer(0.12).timeout
 get_tree().quit()
