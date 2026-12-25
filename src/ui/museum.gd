extends Control
## The nation's museum: six galleries in a row, joined by open arches, holding whatever its cities show. Artifacts come
## first and writing last. Within a gallery the pieces hang by city and then by name, and at the end stand the ones that
## have no home yet, grey, each asking for one. Left and right walk from piece to piece and on into the next room.
const Pedestal = preload("res://src/pedestal.gd")
const ROOMS = ["Artifacts", "Fossils", "Art", "Music", "Relics", "Writing"]
## One plain wall runs through every room. Only the colour of the lamps changes.
const TONES = [Color("14a39b"), Color("d08a4a"), Color("d8486a"), Color("5a6cf0"), Color("e0a02e"), Color("58b868")]
const STEP = 10.0
const FLOOR = -1.95
const TOP = 5.05
const BACK = -3.6
var app
var bays = []
var at = 0
var walk = 0.0
var stage
var eye
var made = {}
var song = null
var playing = ""
var grip = false
var pull = 0.0
var seen = Vector3(0, 0.9, 7.0)
var words = {}
var tabs = []
var places = null

## The museum window. Everything a people keeps is seen, shown and stored from here.
static func visit(app_):
 var d = app_.frame("The National Museum", 1380, 770)
 var m = load("res://src/ui/museum.gd").new()
 app_.ui.put(d, m, 0, 0, 1380, 770, false)
 m.setup(app_)
 app_.ui.btn(d, "People", 16, 18, 96, 34, app_.open.bind("Legends"), 0, "Great people", 15)
 app_.ui.btn(d, "Museum", 116, 18, 96, 34, func(): pass, 3, "", 15)

static func room_of(sim, w):
 if w in sim.Treasures.FOSSILS: return 1
 return {"Artifact": 0, "Painting": 2, "Music": 3, "Relic": 4, "Writing": 5}[sim.Treasures.kind(w)]

## Every bay of the museum in order: {room, work, city, place}. A gallery with nothing in it keeps one empty bay.
static func plan(sim, p):
 var shown = []
 for c in sim.towns(p.id):
  for s in sim.Treasures.slots(c): if s.item: shown.append({"room": room_of(sim, s.item), "work": s.item, "city": c.name, "place": s.building})
 for w in p.works: shown.append({"room": room_of(sim, w), "work": w, "city": "", "place": ""})
 for r in 6: if not shown.any(func(b): return b.room == r): shown.append({"room": r, "work": "", "city": "", "place": ""})
 shown.sort_custom(func(a, b):
  if a.room != b.room: return a.room < b.room
  if (a.city == "") != (b.city == ""): return b.city == ""
  if a.city != b.city: return a.city.naturalnocasecmp_to(b.city) < 0
  return a.work.naturalnocasecmp_to(b.work) < 0)
 return shown

func setup(app_):
 app = app_
 var ui = app.ui
 var sim = app.sim
 mouse_filter = MOUSE_FILTER_IGNORE
 bays = plan(sim, sim.p)
 for k in bays.size(): if bays[k].work != "" and bays[k].work == app.legend_pick: at = k
 walk = at
 var view = ui.put(self, TextureRect.new(), 24, 130, 1332, 520, true)
 stage = SubViewport.new()
 # As sharp as the screen it is shown on.
 stage.size = Vector2i(Vector2(1332, 520) * clampf(app.get_viewport().get_screen_transform().get_scale().x, 0.7, 2.0))
 stage.own_world_3d = true
 stage.msaa_3d = Viewport.MSAA_4X
 stage.positional_shadow_atlas_size = 4096
 stage.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
 view.add_child(stage)
 view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 view.texture = stage.get_texture()
 view.mouse_default_cursor_shape = Control.CURSOR_DRAG
 view.gui_input.connect(touch)
 build()
 for r in 6:
  var n = bays.filter(func(b): return b.room == r and b.work != "").size()
  tabs.append(ui.btn(self, "%s  %d" % [ROOMS[r], n], 662 + r * 116, 84, 112, 36, enter.bind(r), 0, "Walk to this gallery", 14))
 ui.btn(self, "‹", 34, 350, 54, 84, go.bind(-1), 0, "Previous  ·  Left arrow", 34)
 ui.btn(self, "›", 1292, 350, 54, 84, go.bind(1), 0, "Next  ·  Right arrow", 34)
 words.home = ui.txt(self, "NEEDS A HOME", 490, 610, 400, 34, 17, Color("ffd9a8"), true, 1)
 ui.txt(self, "Drag to pick it up and turn it", 1040, 618, 300, 26, 13, Color("c8d4d4b0"), false, 2)
 words.name = ui.txt(self, "", 240, 654, 900, 36, 25, ui.PALE, true, 1)
 words.by = ui.txt(self, "", 240, 688, 900, 26, 15, ui.SEA, false, 1)
 words.about = ui.txt(self, "", 200, 712, 980, 44, 14, ui.TEXT, false, 1, true)
 words.where = ui.txt(self, "", 34, 664, 210, 80, 14, ui.GOLD, false, 0, true)
 words.act = ui.btn(self, "", 1160, 670, 186, 42, act, 0, "", 15)
 arrive()

func plain(c, rough = 0.8, metal = 0.0):
 var mat = StandardMaterial3D.new()
 mat.albedo_color = c
 mat.roughness = rough
 mat.metallic = metal
 return mat
func block(size, pos, mat):
 var m = MeshInstance3D.new()
 m.mesh = BoxMesh.new()
 m.mesh.size = size
 m.position = pos
 m.material_override = mat
 stage.add_child(m)
 return m

func marble(dark, light, rough, scale_):
 var noise = FastNoiseLite.new()
 noise.frequency = 0.006
 noise.fractal_octaves = 5
 noise.domain_warp_enabled = true
 noise.domain_warp_amplitude = 60.0
 var tex = NoiseTexture2D.new()
 tex.seamless = true
 tex.noise = noise
 tex.color_ramp = Gradient.new()
 tex.color_ramp.offsets = PackedFloat32Array([0.0, 0.46, 0.5, 0.54, 1.0])
 tex.color_ramp.colors = PackedColorArray([dark, dark.lerp(light, 0.35), light, dark.lerp(light, 0.4), dark])
 var mat = plain(Color.WHITE, rough)
 mat.albedo_texture = tex
 mat.uv1_triplanar = true
 mat.uv1_scale = Vector3.ONE * scale_
 return mat

func build():
 # Soft light from a pale sky gives the metals something to reflect; the lamps in each bay do the rest.
 var sky = ProceduralSkyMaterial.new()
 sky.sky_top_color = Color(0.9, 0.88, 0.85)
 sky.sky_horizon_color = Color(0.40, 0.40, 0.42)
 sky.ground_horizon_color = Color(0.22, 0.20, 0.19)
 sky.ground_bottom_color = Color(0.07, 0.065, 0.06)
 var env = Environment.new()
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color("0b0b0d")
 env.sky = Sky.new()
 env.sky.sky_material = sky
 env.sky.radiance_size = Sky.RADIANCE_SIZE_128
 env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
 env.ambient_light_energy = 0.36
 env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_white = 1.7
 env.glow_enabled = true
 env.glow_intensity = 0.35
 env.glow_bloom = 0.04
 env.glow_hdr_threshold = 1.05
 eye = Camera3D.new()
 eye.environment = env
 eye.fov = 30.0
 stage.add_child(eye)
 var gold = plain(Color("b98a3c"), 0.3, 0.85)
 var pale = marble(Color("8f8a80"), Color("c9c3b6"), 0.5, 0.18)
 var floor_ = marble(Color("16181b"), Color("5b574e"), 0.16, 0.12)
 for x in [-0.5 * STEP - 0.4, (bays.size() - 0.5) * STEP + 0.4]: block(Vector3(0.2, TOP - FLOOR, 14.0), Vector3(x, (TOP + FLOOR) * 0.5, 3.0), plain(Color("3a3937"), 0.95))
 for k in bays.size():
  var r = bays[k].room
  var x = k * STEP
  var wall = MeshInstance3D.new()
  wall.mesh = QuadMesh.new()
  wall.mesh.size = Vector2(STEP, TOP - FLOOR)
  wall.position = Vector3(x, (TOP + FLOOR) * 0.5, BACK)
  wall.material_override = ShaderMaterial.new()
  wall.material_override.shader = preload("res://art/works/hall.gdshader")
  wall.material_override.set_shader_parameter("hue", TONES[r])
  wall.material_override.set_shader_parameter("lit", 1.0 if bays[k].city else 0.45)
  stage.add_child(wall)
  block(Vector3(STEP, 0.42, 0.14), Vector3(x, FLOOR + 0.21, BACK + 0.07), pale)
  block(Vector3(STEP, 0.035, 0.18), Vector3(x, FLOOR + 0.44, BACK + 0.08), gold)
  block(Vector3(STEP, 0.1, 15.0), Vector3(x, FLOOR - 0.05, 3.0), floor_)
  # The wall runs on without a break. Only the doorway into the next room has columns.
  if k == 0 or bays[k - 1].room != r:
   for z in [BACK + 0.4, 7.6]: pillar(x - STEP * 0.5, z, 0.34, pale, gold)
   var sign_ = Label3D.new()
   sign_.text = ROOMS[r].to_upper()
   sign_.font = app.ui.ROMAN
   sign_.font_size = 96
   sign_.pixel_size = 0.0030
   sign_.modulate = Color("e8c986")
   sign_.outline_size = 0
   sign_.position = Vector3(x - 3.0, 2.75, BACK + 0.06)
   stage.add_child(sign_)
 pillar((bays.size() - 0.5) * STEP, BACK + 0.4, 0.34, pale, gold)

func pillar(x, z, r, pale, gold):
 for e in [[r, 7.0, 1.55, pale], [r * 1.45, 0.24, FLOOR + 0.12, pale], [r * 1.2, 0.14, FLOOR + 0.31, gold]]:
  var m = MeshInstance3D.new()
  m.mesh = CylinderMesh.new()
  m.mesh.top_radius = e[0]
  m.mesh.bottom_radius = e[0]
  m.mesh.height = e[1]
  m.mesh.radial_segments = 24
  m.position = Vector3(x, e[2], z)
  m.material_override = e[3]
  stage.add_child(m)

## Only the pieces near enough to be seen are brought out of the vault.
func furnish():
 for k in made.keys():
  if absi(k - at) > 2:
   made[k].queue_free()
   made.erase(k)
 for k in range(maxi(0, at - 1), mini(bays.size(), at + 2)):
  if made.has(k): continue
  var b = bays[k]
  var bay = Node3D.new()
  bay.position = Vector3(k * STEP, 0, -0.9)
  stage.add_child(bay)
  made[k] = bay
  # A warm key with a soft shadow, a cool fill, and the colour of the room behind.
  var home = b.city != ""
  var tone = TONES[b.room]
  for l in [[Vector3(-2.6, 4.3, 4.2), Color(1.0, 0.92, 0.80), 6.5 if home else 3.5, 26.0, true], [Vector3(3.4, 2.4, 4.6), Color(0.80, 0.88, 1.0), 2.0 if home else 1.6, 30.0, false], [Vector3(2.2, 3.4, -2.2), tone.lightened(0.25), 11.0 if home else 2.0, 38.0, false], [Vector3(-2.4, 2.6, -2.3), tone, 9.0 if home else 2.0, 38.0, false]]:
   var lamp = SpotLight3D.new()
   bay.add_child(lamp)
   lamp.look_at_from_position(bay.position + l[0], bay.position + Vector3(0, 0.6, 0))
   lamp.light_color = l[1]
   lamp.light_energy = l[2]
   lamp.spot_angle = l[3]
   lamp.spot_range = 12.0
   lamp.spot_attenuation = 0.8
   lamp.spot_angle_attenuation = 0.9
   lamp.light_specular = 0.7
   lamp.shadow_enabled = l[4]
   lamp.shadow_bias = 0.03
   lamp.shadow_blur = 1.6
  if b.work == "":
   continue
  var T = app.sim.Treasures
  var piece = Pedestal.new(T.slug(b.work), T.kind(b.work), load(T.shown(b.work)), false)
  bay.add_child(piece)
  piece.position.y = 0.0 if T.kind(b.work) not in ["Artifact", "Relic"] else FLOOR + 1.68
  piece.loose = true
  if b.city == "": grey(piece)

## A piece without a home stands under a dust sheet of grey.
func grey(piece):
 var dust = StandardMaterial3D.new()
 dust.albedo_color = Color(0.34, 0.36, 0.38)
 dust.roughness = 1.0
 for m in piece.find_children("*", "MeshInstance3D", true, false):
  var mat = m.material_override
  if mat is StandardMaterial3D and mat.albedo_texture and m.layers == 2:
   # A picture stays readable, drained of its colours.
   var shader = Shader.new()
   shader.code = "shader_type spatial;render_mode cull_disabled;uniform sampler2D art:source_color,filter_linear_mipmap;void fragment(){ALBEDO=vec3(dot(texture(art,UV).rgb,vec3(.3,.59,.11))*.5);ROUGHNESS=1.;}"
   m.material_override = ShaderMaterial.new()
   m.material_override.shader = shader
   m.material_override.set_shader_parameter("art", mat.albedo_texture)
  else: m.material_override = dust

func go(step):
 if piece(): piece().held = false
 grip = false
 at = clampi(at + step, 0, bays.size() - 1)
 arrive()
func enter(r):
 for k in bays.size(): if bays[k].room == r:
  at = k
  return arrive()

func arrive():
 var ui = app.ui
 var T = app.sim.Treasures
 var b = bays[at]
 app.legend_pick = b.work
 if places: places.queue_free()
 places = null
 furnish()
 for r in 6: tabs[r].add_theme_stylebox_override("normal", ui.box(Color("2f918ad0") if r == b.room else Color("10383e80"), ui.GOLD if r == b.room else ui.LINE, 4))
 var inside = bays.filter(func(x): return x.room == b.room and x.work != "")
 words.where.text = "%s\n%s" % [ROOMS[b.room].to_upper(), "%d of %d" % [inside.find(b) + 1, inside.size()] if inside else "Empty gallery"]
 words.act.visible = b.work != ""
 words.home.visible = b.work != "" and b.city == ""
 if b.work == "":
  words.name.text = ROOMS[b.room]
  words.by.text = ""
  words.about.text = ["Archeologists dig up artifacts where camps, towns and wonders once stood.", "Paleontologists search open country. Any tile may hide bones.", "Artists paint great works for your cities.", "Composers write music that plays here.", "Relics are earned in three deeds each, listed in the Religion menu.", "Writers fill your libraries."][b.room]
 else:
  words.name.text = b.work
  var made_by = T.maker(b.work)
  words.by.text = "   ·   ".join([made_by, T.dated(b.work), "%s, %s" % [b.place, b.city] if b.city else "Not on display: needs a home"].filter(func(x): return x != "" and x != b.work))
  words.by.add_theme_color_override("font_color", ui.SEA if b.city else Color("ecac78"))
  words.about.text = T.about(b.work) + ("   ·   " + T.gives(b.work) if b.city else "")
  words.act.text = "Move to storage" if b.city else "Find a home"
 play(b.work if T.SONGS.has(b.work) else "")

func act():
 var b = bays[at]
 if b.city: return app.store_work(b.work)
 if places:
  places.queue_free()
  places = null
  return
 # Every city with room for it, and what would hold it there.
 var ui = app.ui
 var T = app.sim.Treasures
 var rows = app.sim.towns(app.sim.p.id).filter(func(c): return T.fits(c, b.work))
 var tall = mini(6, maxi(1, rows.size())) * 42
 places = ui.panel(self, 1016, 600 - tall, 330, tall + 44, Color("0b2a2ef0"), ui.LINE, 4)
 ui.txt(places, "CHOOSE A PLACE", 14, 8, 300, 24, 13, ui.GOLD)
 if not rows: ui.txt(places, "No free place takes this. Libraries, theaters, temples and museums hold works", 14, 30, 302, 44, 13, ui.MUTED, false, 0, true)
 var a = ui.scroll(places, 8, 36, 314, tall, maxi(1, rows.size()) * 42)
 for j in rows.size():
  var c = rows[j]
  var free = T.slots(c).filter(func(s): return s.item == "" and T.kind(b.work) in s.takes)
  var row = ui.btn(a, "", 0, j * 42, 300, 37, app.house_work.bind(c), 0, "Show it in " + c.name)
  ui.txt(row, c.name, 12, 3, 150, 30, 16, ui.PALE, true)
  ui.txt(row, free[0].building if free else "", 160, 3, 130, 30, 13, ui.SEA, false, 2)

## In the music gallery the piece in front of you is played, as loud as the music is set.
func play(w):
 if w == playing: return
 playing = w
 if song:
  song.queue_free()
  song = null
 app.music.stream_paused = w != ""
 if w == "": return
 song = AudioStreamPlayer.new()
 add_child(song)
 song.stream = load("res://audio/%s.ogg" % app.sim.Treasures.SONGS[w])
 song.stream.loop = true
 song.volume_db = -3.0 + linear_to_db(maxf(app.vol_music, 0.001))
 song.play()
func _exit_tree(): if app and playing: app.music.stream_paused = false

func piece():
 for k in made[at].get_children() if made.has(at) else []: if k is Pedestal: return k
 return null

func _process(delta):
 walk = lerpf(walk, float(at), 1.0 - exp(-delta * (4.5 if not app.calm else 60.0)))
 if absf(walk - at) < 0.0005: walk = at
 # The eye comes as close as the piece allows, a little way above its stand.
 var one = piece()
 var want = Vector3(0, 0.75, 7.4)
 if one: want = Vector3(0, one.position.y + one.tall * 0.5 - 0.22, clampf(maxf(one.tall * 1.55, one.wide * 0.86) / (2.0 * tan(deg_to_rad(15.0))), 4.6, 9.5))
 seen = seen.lerp(want, 1.0 - exp(-delta * 4.0))
 eye.position = Vector3(walk * STEP, seen.y + 0.55, -0.9 + seen.z)
 eye.look_at(Vector3(walk * STEP, seen.y, -0.9))
 if song: song.volume_db = -3.0 + linear_to_db(maxf(app.vol_music, 0.001))

## Press to pick the piece up, drag to turn it any way at all, let go and it settles back on its stand.
func touch(e):
 if e is InputEventMouseButton:
  if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: go(1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
  elif e.button_index == MOUSE_BUTTON_LEFT:
   grip = e.pressed
   var one = piece()
   if one: one.held = grip
 elif e is InputEventMouseMotion and grip:
  var one = piece()
  if one: one.turn(e.relative)

func _input(e):
 if e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT, KEY_RIGHT]:
  go(1 if e.keycode == KEY_RIGHT else -1)
  get_viewport().set_input_as_handled()
