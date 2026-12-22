extends RefCounted
## Shot azimuth, camera elevation, framing height, shoulder turn, chin tilt,
## greeting bow, left/right arm lift, pace, costume dye and secondary thread.
const PROFILES = {
 "Cleopatra": [-14, 1.78, 1.43, 17, -5, 6, 12, 3, 0.86, "116276", "37d9d0"],
 "Alexander": [21, 1.12, 1.55, -24, 3, 11, 5, 16, 1.14, "942d36", "203f67"],
 "Mansa": [10, 1.61, 1.48, 14, -4, 14, 17, 2, 0.78, "203975", "f6eaca"],
 "Tomyris": [-24, 1.31, 1.52, 21, 6, 4, 3, 11, 1.09, "61233d", "54c4bd"],
 "Pachacuti": [-9, 1.02, 1.68, -14, -2, 8, 13, 4, 0.94, "982b29", "f9bd36"],
 "WuZetian": [16, 1.94, 1.38, -18, 5, 9, 4, 5, 0.81, "651932", "e95040"],
 "Kamehameha": [-19, 1.08, 1.74, 19, -4, 5, 16, 2, 0.91, "b92622", "ffcf37"],
 "Harald": [25, 1.29, 1.58, -21, -6, 15, 4, 12, 1.06, "203451", "a2b7bd"],
 "Cyrus": [-18, 1.59, 1.51, 12, 3, 12, 8, 5, 0.84, "46256e", "41beb1"],
 "Himiko": [12, 2.03, 1.63, 16, -7, 19, 3, 7, 0.76, "81313e", "f8ebcd"],
 "Moctezuma": [-6, 1.17, 1.86, -13, 5, 7, 15, 3, 0.99, "086969", "41c88e"],
 "Amanirenas": [20, 1.24, 1.48, -16, -3, 3, 8, 14, 1.02, "1b3c61", "ea7542"],
 "Pakal": [8, 0.86, 1.72, -11, -9, 8, 9, 4, 0.84, "1d6a52", "2fd6a4"]
}
const GOLD = "efb850"
const DARK = "332335"
var key
var p
var mats = {}
func _init(id):
 key = id
 p = PROFILES.get(id)

func shot(cam, setup, t, close, drift):
 # Each entrance approaches from a different landmark or height.
 var move = {"Cleopatra": [-26, 0.4], "Alexander": [37, -0.87], "Mansa": [-19, 0.85], "Tomyris": [33, -0.53], "Pachacuti": [-12, 1.65], "WuZetian": [0, 0.57], "Harald": [-36, -0.69], "Cyrus": [24, 0.71], "Himiko": [-27, 1.15], "Amanirenas": [31, -0.89]}.get(key, [p[3] * 0.69, 0.0])
 var a = deg_to_rad(p[0] + (1.0 - t) * move[0])
 var right = Vector3(cos(a), 0, -sin(a))
 var out = Vector3(sin(a), 0, cos(a))
 var h = p[2]
 var center = 1.54 + (h - 1.45) * 0.38
 if key == "Moctezuma": center += 0.105
 if key == "Mansa": center += 0.074
 var elevation = p[1]
 var offset = 0.185
 if not setup:
  h = lerp(2.78, h * lerp(1.09, 0.86, close), t)
  center = lerp(1.18, center + 0.095 * close + 0.038, t)
  elevation = lerp(1.32 + move[1], elevation, t)
  offset = 0.097
 var ritual = key == "Moctezuma"
 if ritual:
  h = 1.14 if setup else lerp(2.18, lerp(1.25, 0.83, close), t)
  center = 1.87 if setup else lerp(1.52, 1.84 + 0.045 * close, t)
  elevation = 0.79 if setup else lerp(0.33, 1.02, t)
  offset = 0.147 if setup else 0.024
 else:
  h *= 0.72 if setup else lerp(0.91, 0.71, t)
  center += 0.116 if setup else 0.07 * t
  elevation += (p[1] - 1.54) * 0.38
 if key == "Kamehameha":
  h = lerp(2.89, 1.89 if setup else (1.86 if war else 1.64), t)
  center = lerp(1.02, 1.52, t)
  elevation = lerp(1.56, 1.93, t)
  offset = 0.123 if setup else 0.082
  right = Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(p[0]))
  out = right.cross(Vector3.UP)
 cam.fov = 30.0
 var target = path_offset + Vector3.UP * center - right * h * cam.get_viewport().size.aspect() * offset
 cam.look_at_from_position(target + out * h * 1.866 + Vector3.UP * (elevation - center) + drift, target + drift * 0.28)

func part(parent, c, x, y, z, w, h, d, shape = "box", angle = 0.0):
 var n = MeshInstance3D.new()
 var mesh
 if shape == "box": mesh = BoxMesh.new()
 elif shape == "bead":
  mesh = SphereMesh.new()
  mesh.radial_segments = 10
  mesh.rings = 5
 else:
  mesh = CylinderMesh.new()
  mesh.height = 1.0
  mesh.radial_segments = 4 if shape == "pyramid" else 16
  mesh.rings = 1
  if shape in ["cone", "pyramid"]: mesh.top_radius = 0.0
  if shape == "robe": mesh.bottom_radius = 0.33
  if shape == "roof": mesh.top_radius = 0.23
 n.mesh = mesh
 if not mats.has(c):
  var m = StandardMaterial3D.new()
  m.albedo_color = Color(c)
  m.roughness = 0.43 if c == GOLD else 0.86
  if c == GOLD: m.metallic = 0.42
  if c in ["ffdb86", "ff9452"]:
   m.emission_enabled = true
   m.emission = Color(c)
   m.emission_energy_multiplier = 1.35
  mats[c] = m
 n.material_override = mats[c]
 n.position = Vector3(x, y, z)
 n.scale = Vector3(w, h, d)
 n.rotation_degrees.z = angle
 parent.add_child(n)
 return n

func pin(s, bone):
 var a = BoneAttachment3D.new()
 s.add_child(a)
 a.bone_name = bone
 return a

func dress(actor):
 var s = actor.find_children("*", "Skeleton3D", true, false)[0]
 var chest = pin(s, "chest")
 var head = pin(s, "head")
 var large = s.get_bone_global_rest(s.find_bone("head")).origin.y > 1.6
 var r = 1.0 if large else 0.78
 var dye = p[9]
 var silk = p[10]
 actor.rotation_degrees.y = p[0] + p[3]
 # Fitted mantles, collars and regalia follow the skinned body.
 if key in ["Alexander", "Harald", "Kamehameha", "Cyrus", "Mansa", "Tomyris", "Amanirenas", "Moctezuma", "Pakal"]:
  part(chest, dye, 0, -0.29, -0.166, 0.87 * r, 1.02, 0.17, "roof")
  for side in [-1, 1]:
   part(chest, dye, 0.245 * r * side, 0.119, -0.02, 0.32 * r, 0.22, 0.38 * r, "bead")
   part(chest, GOLD, 0.208 * r * side, 0.13, 0.161 * r, 0.076, 0.076, 0.035, "bead")
 if key in ["WuZetian", "Mansa", "Cyrus", "Alexander", "Amanirenas", "Pachacuti", "Himiko"]:
  part(chest, dye, 0, -0.035, 0, 0.57 * r, 0.4, 0.402 * r, "robe")
  part(chest, GOLD, 0, -0.212, 0, 0.421 * r, 0.041, 0.301 * r, "tube")
 if key in ["Cleopatra", "Pachacuti", "Amanirenas", "Moctezuma", "Kamehameha", "Mansa", "Pakal"]:
  for j in 3:
   for i in range(-7, 8):
    var a = i * 0.154
    part(chest, [GOLD, silk, dye][j] if i % 3 else GOLD, sin(a) * (0.204 + j * 0.023) * r, 0.188 - cos(a) * (0.103 + j * 0.041), cos(a) * (0.209 + j * 0.009) * r, 0.045 * r, 0.051, 0.023, "bead" if key in ["Mansa", "Kamehameha"] else "box", a * 32).rotation.y = a
  part(chest, GOLD, 0, -0.048, 0.235 * r, 0.104, 0.104, 0.029, "bead" if key == "Pachacuti" else "box", 45)
  part(chest, silk, 0, -0.048, 0.254 * r, 0.052, 0.052, 0.021, "bead")
 match key:
  "Cleopatra":
   part(head, "123653", 0, 0.286, -0.02, 0.31, 0.19, 0.31, "robe")
   part(head, GOLD, 0, 0.21, 0, 0.312, 0.028, 0.326, "tube")
   part(head, GOLD, 0, 0.27, 0.164, 0.041, 0.113, 0.033, "bead")
   for side in [-1, 1]:
    for j in 6: part(head, GOLD if j % 2 else dye, side * 0.149, 0.144 - j * 0.047, 0.067, 0.049, 0.048, 0.097, "tube")
  "Alexander":
   for i in range(-4, 5):
    part(head, "a83027", 0, 0.319 - 0.004 * i * i, -0.041 * i, 0.078, 0.178, 0.071, "bead").rotation.x = -i * 0.18
   for j in 4: part(chest, GOLD, 0, 0.093 - 0.051 * j, 0.202 - 0.009 * j, 0.25 - 0.03 * j, 0.012, 0.023)
  "Tomyris":
   for j in 3: part(head, [silk, GOLD, dye][j], 0.116 + 0.045 * j, 0.33, -0.06, 0.053, 0.37, 0.035, "bead", -24 - 10 * j)
   for j in 9: part(chest, "c49a71", -0.237 + j * 0.059, 0.158 - abs(j - 4) * 0.007, 0.103, 0.094, 0.109, 0.106, "bead")
  "Mansa":
   for j in 3: part(head, silk, 0, 0.272 + j * 0.049, -0.028, 0.417 - j * 0.038, 0.134, 0.396, "bead", j * 6 - 6)
   part(head, GOLD, 0, 0.312, 0.17, 0.086, 0.086, 0.036, "box", 45)
  "WuZetian", "Himiko":
   for side in [-1, 1]:
    part(chest, silk, 0.069 * side, 0.025, 0.162, 0.047, 0.338, 0.018, "box", -side * 36)
    for j in 3:
     part(head, GOLD, side * (0.15 + j * 0.032), 0.255 - j * 0.019, 0, 0.147, 0.025, 0.029, "bead", side * (32 - j * 20))
     part(head, GOLD, side * (0.18 + j * 0.03), 0.17, 0.035, 0.011, 0.15, 0.011)
     part(head, dye if key == "WuZetian" else "8af5be", side * (0.18 + j * 0.03), 0.085, 0.035, 0.027, 0.049, 0.026, "bead")
   if key == "WuZetian": part(head, DARK, 0, 0.325, -0.082, 0.259, 0.231, 0.23, "bead")
  "Pachacuti":
   for i in range(-4, 5): part(head, dye, i * 0.032, 0.203, 0.167, 0.027, 0.058, 0.016)
   for i in range(-5, 6): part(chest, silk, i * 0.03, -0.048, 0.244, 0.016, 0.184, 0.016, "cone", -i * 19)
  "Kamehameha":
   walking_rig = s
   part(head, "c51e18", 0, 0.264, -0.054, 0.348, 0.246, 0.43, "bead")
   part(head, "ffcb29", 0, 0.321, -0.062, 0.136, 0.319, 0.515, "bead")
   for j in 17:
    var a = j * 0.166 - 1.31
    part(head, "e93613" if j % 4 else "ffb917", 0, 0.309 + 0.154 * cos(a), -0.063 + 0.237 * sin(a), 0.102, 0.111, 0.075, "bead").rotation.x = a
   for i in range(-6, 7): part(chest, silk if i % 2 else dye, i * 0.055, 0.099 - abs(i) * 0.008, 0.16, 0.081, 0.215, 0.07, "bead", i * 7)
  "Harald":
   for i in range(-7, 8): part(chest, ["716454", "968779", "524b45"][i % 3], i * 0.049, 0.184 - abs(i) * 0.009, 0.084, 0.119, 0.143 + (0.04 if i % 2 else 0.0), 0.224, "bead", i * 6)
   part(chest, silk, 0, 0.074, 0.217, 0.126, 0.126, 0.038, "bead")
  "Cyrus":
   for i in range(-2, 3):
    for j in range(4): part(chest, GOLD if (i + j) % 2 else silk, i * 0.066, 0.105 - j * 0.078, 0.203 - 0.009 * j - 0.009 * i * i, 0.046, 0.046, 0.022, "box", 45)
  "Moctezuma":
   pigment(actor)
   for side in [-1, 1]:
    part(head, "180d16", side * 0.052, 0.133, 0.155, 0.119, 0.028, 0.034, "bead", side * 23)
    part(head, GOLD, side * 0.149, 0.037, 0.023, 0.071, 0.095, 0.036, "bead")
    part(head, "36cbbf", side * 0.149, 0.037, 0.045, 0.046, 0.062, 0.015, "bead")
   for i in range(-5, 6):
    var a = i * 0.216
    part(head, GOLD, 0.158 * sin(a), 0.194, 0.162 * cos(a), 0.027, 0.029, 0.014, "box", 45).rotation.y = a
   part(head, "0ce0cf", 0, 0.214, 0.172, 0.046, 0.049, 0.022, "box", 45)
   for i in range(-10, 11):
    var a = i * 0.134
    part(head, ["12564b", silk, "1a9290"][i % 3], 0.439 * sin(a), 0.145 + 0.451 * cos(a), -0.172, 0.087, 0.502, 0.042, "bead", -rad_to_deg(a))
    part(head, GOLD, 0.317 * sin(a), 0.145 + 0.314 * cos(a), -0.119, 0.048, 0.063, 0.03, "bead", -rad_to_deg(a))
  "Pakal":
   # Jade mosaic crown, quetzal plumes and a jade bead pectoral.
   part(head, "1f7a5c", 0, 0.27, -0.03, 0.33, 0.2, 0.34, "robe")
   part(head, GOLD, 0, 0.2, 0, 0.34, 0.03, 0.35, "tube")
   for i in range(-3, 4): part(head, "39c79a", i * 0.045, 0.25, 0.165, 0.04, 0.05, 0.02, "box", 45)
   part(head, "e8e0c8", 0, 0.33, 0.15, 0.07, 0.09, 0.03, "bead")
   for i in range(-9, 10):
    var a = i * 0.15
    part(head, ["0f6e4d", "1fb07c", "0b4f3a"][(i + 9) % 3], 0.36 * sin(a), 0.3 + 0.5 * cos(a), -0.2, 0.06, 0.62, 0.035, "bead", -rad_to_deg(a))
   for j in 9: part(chest, "2fd6a4" if j % 2 else "1d8a66", -0.2 + j * 0.05, 0.04 - abs(j - 4) * 0.012, 0.21, 0.05, 0.05, 0.05, "bead")
   for side in [-1, 1]: part(head, "2fd6a4", side * 0.15, 0.04, 0.03, 0.05, 0.05, 0.05, "bead")
  "Amanirenas":
   part(head, GOLD, 0, 0.371, -0.024, 0.219, 0.219, 0.041, "bead")
   for side in [-1, 1]: part(head, dye, side * 0.098, 0.373, -0.068, 0.089, 0.346, 0.067, "bead", -side * 14)

func animate(player):
 # Work on local copies so returning to a court never accumulates offsets.
 var lib = AnimationLibrary.new()
 for name in player.get_animation_list():
  var clip = player.get_animation(name).duplicate(true)
  lib.add_animation(name, clip)
  if name == "RESET": continue
  for i in clip.get_track_count():
   if clip.track_get_type(i) != Animation.TYPE_ROTATION_3D: continue
   var bone = str(clip.track_get_path(i)).get_slice(":", 1)
   var count = clip.track_get_key_count(i)
   for j in count:
    var t = clip.track_get_key_time(i, j) / clip.length
    if key in ["Moctezuma", "Kamehameha"] and bone in ["upperarm.R", "forearm.R", "hand.R"]:
     # Brace the staff to one side throughout the audience.
     var idle = player.get_animation("Idle")
     var track = idle.find_track(clip.track_get_path(i), Animation.TYPE_ROTATION_3D)
     if track >= 0: clip.track_set_key_value(i, j, idle.rotation_track_interpolate(track, t * idle.length))
    var beat = sin(PI * t) * sin(PI * t) if name == "Greet" else 0.24 * sin(TAU * t)
    var e = Vector3.ZERO
    match bone:
     "head": e = Vector3(p[5] * beat, -p[3] * 0.68, p[4] * (0.55 + beat))
     "neck": e.y = -p[3] * 0.24
     "spine": e.x = beat * p[5] * 0.42
     "upperarm.L": e.z = p[6] * (0.48 + beat)
     "upperarm.R": e.z = -p[7] * (0.48 + beat)
     "forearm.L": e.x = p[6] * (0.7 + beat)
     "forearm.R": e.x = p[7] * (0.7 + beat)
     _: continue
    if key == "Moctezuma" and bone == "head": e.x += 19.0; e.z *= 0.27
    if name == "Greet":
     var sweep = sin(TAU * t) * beat
     match key:
      "Cleopatra":
       if bone == "head": e.y += 15 * sweep
      "Alexander":
       if bone == "spine": e.y += 14 * beat
      "Mansa":
       if bone == "forearm.L": e.z += 17 * beat
      "Tomyris":
       if bone == "head": e.x -= 11 * beat
      "Pachacuti":
       if bone == "upperarm.R": e.z -= 16 * beat
      "WuZetian":
       if bone == "neck": e.z += 9 * beat
      "Kamehameha":
       if bone == "spine": e.y -= 17 * sweep
      "Harald":
       if bone == "upperarm.R": e.x += 21 * beat
      "Cyrus":
       if bone == "upperarm.L": e.z += 23 * beat
      "Himiko":
       if bone == "spine": e.x += 14 * beat
      "Moctezuma":
       if bone == "head": e.y -= 8 * beat
      "Amanirenas":
       if bone == "neck": e.x -= 8 * beat
      "Pakal":
       if bone == "head": e.x -= 14 * beat
       if bone == "upperarm.L": e.z += 19 * beat
    clip.track_set_key_value(i, j, (clip.track_get_key_value(i, j) * Quaternion.from_euler(e * PI / 180.0)).normalized())
 for old in player.get_animation_library_list(): player.remove_animation_library(old)
 player.add_animation_library("", lib)
 player.speed_scale = p[8]

func scenery(room):
 var b = Node3D.new()
 room.add_child(b)
 b.rotation_degrees.y = p[0]
 if key == "Kamehameha":
  kona(b)
  return
 if key == "Pakal":
  lakamha(b)
  return
 signature(b)
 var stone = "ceb288"
 var wood = "672f26"
 var roof = "243447"
 var sea = "237f92"
 var red = "ae3629"
 var dye = p[9]
 for i in range(-6, 6):
  var h = 1.55 + 1.9 * abs(sin(i * 3.74))
  if key in ["Pachacuti", "Harald", "Himiko", "Kamehameha"]: h += 2.0
  part(b, "526478" if key != "Kamehameha" else "245f53", i * 3, 0, -13, 7, h * 2, 6, "cone")
  if key in ["Pachacuti", "Harald", "Himiko"]: part(b, "cbdde0", i * 3, h * 0.87, -13, 2.11, h * 0.31, 2.11, "cone")
 if key in ["Kamehameha", "Harald", "Himiko", "Moctezuma", "Cleopatra"]:
  part(b, sea if key != "Harald" else "3f596b", 0, 0.05, -8, 32, 0.1, 14)
  for i in 31: part(b, "96cad1", 7 * sin(i * 32.0), 0.108, -1.6 - i * 0.23, 0.29 + abs(sin(i)), 0.009, 0.043)
 for side in [-1, 1]:
  var x = side * (1.89 if side < 0 else 2.47)
  match key:
   "Cleopatra", "Amanirenas":
    for i in 3:
     var y = (3.37 if side < 0 else 4.3) - i * 0.74
     var w = y * (1.65 if key == "Cleopatra" else 0.69)
     part(b, stone if key == "Cleopatra" else "b36a43", side * (4.2 + i * 2.4), y * 0.5, -6 - i, w, y, w, "pyramid").rotation.y = 0.78
    part(b, stone, x, 1.8, -1.65, 0.49, 3.6, 0.49, "tube" if key == "Cleopatra" else "box")
    for j in 8: part(b, [dye, GOLD, "29778a", red][j % 4], x, 0.34 + j * 0.39, -1.65, 0.51, 0.094, 0.51, "tube" if key == "Cleopatra" else "box")
    if key == "Amanirenas":
     for j in 4: part(b, wood, x + 0.32 * side, 1.48, -2 - j * 0.33, 0.076, 2.96, 0.076)
   "Alexander", "Cyrus":
    for i in 5:
     var u = side * (1.52 + i * 0.78)
     part(b, "ede1bd", u, 1.45, -2 - i * 0.71, 0.32, 2.9, 0.32, "tube")
     for y in [0.23, 2.67, 2.85]: part(b, GOLD if key == "Cyrus" else stone, u, y, -2 - i * 0.71, 0.477, 0.12, 0.477, "tube")
     if i % 2 == 0: part(b, dye, u + 0.38 * side, 1.95, -2.34 - i * 0.71, 0.56, 1.72, 0.04)
     if key == "Cyrus": part(b, "147580", u, 1.3, -2 - i * 0.71, 0.34, 0.88, 0.34, "tube")
    part(b, stone, 0, 3, -2, 14, 0.35, 0.62)
    if key == "Cyrus": part(b, "326550", x * 0.55, 1, -5, 0.85, 3.2, 0.85, "bead")
   "Mansa":
    for j in 6:
     var u = side * (2.5 + j * 1.3)
     var h = 3.3 - 0.42 * (j % 3)
     part(b, "b97147", u, h * 0.5, -5, 1.74, h, 1.7, "roof")
     part(b, stone, u, h + 0.1, -5, 0.21, 0.33, 0.21, "bead")
     for n in 5: part(b, wood, u, 0.42 + 0.49 * n, -4.35, 0.084, 0.087, 1.25)
    part(b, dye, x, 3.19, -1.51, 3.79, 0.16, 2.45, "box", side * 17)
   "Tomyris":
    for j in 3:
     var u = side * (2.51 + j * 2.45)
     part(b, stone, u, 0.62, -4 - j, 2.64, 1.24, 2.64, "tube")
     part(b, "ead8b6", u, 1.68, -4 - j, 3.1, 0.94, 3.1, "cone")
     part(b, dye, u, 1.15, -4 - j, 2.67, 0.16, 2.67, "tube")
    part(b, wood, x, 1.56, -2, 0.052, 3.12, 0.052)
    for j in 8: part(b, red, x + side * (j + 0.5) * 0.17, 2.71 + 0.09 * sin(j * 0.85), -2, 0.186, 0.64 - j * 0.068, 0.042)
   "Pachacuti", "Moctezuma":
    for j in 9:
     var w = 5.0 - j * 0.4
     part(b, "726965" if key == "Pachacuti" else "c8ad88", x * 1.89, 0.19 + j * 0.34, -6, w, 0.36, w)
     if key == "Pachacuti": part(b, "789037", x * 1.89, 0.38 + j * 0.34, -6, w, 0.07, w)
    if key == "Moctezuma":
     part(b, red, x * 1.89, 3.48, -6, 1.0, 0.77, 1.02)
     part(b, roof, x * 1.89, 3.96, -6, 1.24, 0.23, 1.24)
    else:
     for j in 4: part(b, "827b65", side * 2.26, 0.22 + j * 0.42, -1.7, 2.36 - 0.19 * j, 0.4, 0.73)
   "WuZetian", "Himiko":
    if key == "WuZetian":
     for j in 4:
      part(b, red, x * 1.79, 0.52 + j * 0.92, -5, 2.52 - j * 0.35, 0.95, 1.78)
      part(b, roof, x * 1.79, 1.0 + j * 0.92, -5, 4.3 - j * 0.51, 0.61, 3.4, "roof")
     for j in 3:
      part(b, "ff9452", x, 2.68 - j * 0.63, -1.64, 0.39, 0.48, 0.39, "bead")
      part(b, GOLD, x, 2.43 - j * 0.63, -1.64, 0.054, 0.17, 0.054)
    else:
     part(b, red, side * 2.4, 1.37, -4, 0.29, 2.74, 0.28, "tube")
     if side == 1:
      for y in [2.16, 2.71]: part(b, red, 0, y, -4, 6.6, 0.19, 0.23)
      part(b, roof, 0, 2.87, -4, 7.2, 0.15, 0.47)
     for j in 18: part(b, ["edb0bd", "bd7390", "f4d3dc"][j % 3], side * (2.7 + sin(j) * 1.27), 2.78 + 0.46 * cos(j * 4.0), -2 - 0.17 * (j % 4), 0.87, 0.54, 0.64, "bead")
   "Harald":
    part(b, wood, side * 3.7, 0.39, -5, 4, 0.69, 0.78, "bead")
    part(b, wood, side * 3.7, 1.68, -5, 0.11, 3.36, 0.11)
    for j in 9: part(b, red if j % 2 else stone, side * 3.7 + (j - 4) * 0.31, 1.99, -5, 0.313, 1.86, 0.081)
    for j in 6: part(b, dye if j % 2 else GOLD, side * 3.7 + (j - 2.5) * 0.45, 0.54, -4.65, 0.42, 0.42, 0.08, "bead")

# Project pigment in bind space so it follows speech and facial animation.
func pigment(actor):
 var node = actor.find_children("*", "MeshInstance3D", true, false)[0]
 var ar = node.mesh.surface_get_arrays(0)
 var uv = PackedVector2Array()
 var depth = PackedVector2Array()
 for v in ar[Mesh.ARRAY_VERTEX]:
  uv.append(Vector2(v.x, v.y))
  depth.append(Vector2(v.z, 0))
 ar[Mesh.ARRAY_TEX_UV] = uv
 ar[Mesh.ARRAY_TEX_UV2] = depth
 var painted = ArrayMesh.new()
 painted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
 node.mesh = painted
 var material = ShaderMaterial.new()
 material.shader = preload("res://art/festival.gdshader")
 node.material_override = material

var fire = []
func flicker(t):
 for i in fire.size():
  var u = t * 1.77 + i * 5.1
  fire[i].light_energy = (1.82 if i == 0 else 1.24) * (1.0 + 0.071 * sin(u * 6.0) + 0.056 * sin(u * 11.0) + 0.065 * sin(u * 3.1))

func brazier(room, x, y, z, r):
 part(room, "3f1722", x, y - 0.77, z, 0.29 * r, 1.5, 0.29 * r, "tube")
 part(room, "70351d", x, y - 0.13 * r, z, 0.59 * r, 0.25 * r, 0.59 * r, "robe")
 part(room, GOLD, x, y - 0.021 * r, z, 0.61 * r, 0.047 * r, 0.61 * r, "tube")
 var n = MeshInstance3D.new()
 n.mesh = QuadMesh.new()
 n.mesh.size = Vector2(1.15, 1.15) * r
 n.position = Vector3(x, y + 0.508 * r, z)
 var flame = ShaderMaterial.new()
 flame.shader = preload("res://art/brazier.gdshader")
 flame.set_shader_parameter("phase", x * 13.0)
 n.material_override = flame
 room.add_child(n)
 var light = OmniLight3D.new()
 light.position = Vector3(x, y + 0.23 * r, z)
 light.light_color = Color("ff5918")
 light.omni_range = 2.15 * r
 room.add_child(light)
 fire.append(light)

const LIGHTS = {
 "Cleopatra": ["281943", "ff8840", "54c9ff"], "Alexander": ["132643", "efb070", "86cbff"],
 "Mansa": ["182653", "eead4f", "50cee1"], "Tomyris": ["481a38", "ff7744", "fdb96b"],
 "Pachacuti": ["22507d", "ffc17a", "9fdfff"], "WuZetian": ["170c26", "ea4934", "ffac55"],
 "Kamehameha": ["19346d", "ff875a", "74e8ff"], "Harald": ["061733", "367996", "7efee1"],
 "Cyrus": ["221237", "d6776b", "f3b45a"], "Himiko": ["241736", "ca7eac", "87b6ff"],
 "Moctezuma": ["010316", "321129", "51acfe"], "Amanirenas": ["401432", "fa6229", "ffca68"],
 "Pakal": ["02040d", "1b2440", "7fa6ff"]}
func light_stage(room, env, sky, sun, rim, lamp, motes):
 var palette = LIGHTS[key]
 sky.sky_top_color = Color(palette[0])
 sky.sky_horizon_color = Color(palette[1])
 sky.sky_curve = 0.32
 sky.sun_angle_max = 1.0
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color(palette[2])
 env.ambient_light_energy = 0.19
 env.fog_light_color = Color(palette[0])
 env.fog_density = 0.079
 sun.light_color = Color(palette[1]).lightened(0.21)
 sun.light_energy = 0.37
 rim.light_color = Color(palette[2])
 rim.light_energy = 1.46
 var side = 1.0 if p[0] < 0 else -1.0
 lamp.look_at_from_position(Vector3(side * 1.48, 2.36, 1.66), Vector3(0, 1.72, 0))
 lamp.spot_angle = 21.0
 lamp.spot_range = 4.0
 lamp.light_color = Color(palette[1]).lightened(0.54)
 lamp.light_energy = 2.15
 if key == "Kamehameha":
  sea_sky = sky
  sky.sky_top_color = Color("0c71c4")
  sky.sky_horizon_color = Color("a2ecff")
  sky.sky_curve = 0.21
  env.fog_density = 0.013
  env.fog_light_color = Color("95e4ed")
  env.ambient_light_energy = 0.35
  sun.light_energy = 0.78
  lamp.light_energy = 1.32
  motes.emitting = false
 if key == "Pakal":
  var stars = ShaderMaterial.new()
  stars.shader = load("res://art/stars.gdshader")
  env.sky.sky_material = stars
  env.background_energy_multiplier = 1.2
  env.ambient_light_color = Color("4c5f9a")
  env.ambient_light_energy = 0.22
  env.fog_density = 0.012
  env.fog_light_color = Color("05110e")
  env.fog_sky_affect = 0.0
  sun.light_color = Color("9fb8ff")
  sun.light_energy = 0.32
  rim.light_color = Color("8fb0ff")
  rim.light_energy = 1.15
  lamp.light_color = Color("ffa060")
  lamp.light_energy = 1.05
  motes.amount = 90
  motes.gravity = Vector3(0, 0.12, 0)
  motes.material_override.albedo_color = Color("ffb46a")
  for sx in [-1, 1]: brazier(room, sx * 1.15, 1.12, -0.35, 0.8)
  return
 if key != "Moctezuma": return
 sun.light_energy = 0.027
 lamp.look_at_from_position(Vector3(-0.26, 1.06, 0.87), Vector3(0, 1.88, 0))
 lamp.light_color = Color("ff853d")
 lamp.spot_angle = 32.0
 lamp.spot_range = 2.1
 lamp.shadow_enabled = false
 fire.append(lamp)
 var wash = OmniLight3D.new()
 wash.position = Vector3(0.66, 2.6, 0.48)
 wash.light_color = Color("3bbdff")
 wash.light_energy = 0.55
 wash.omni_range = 2.0
 room.add_child(wash)
 rim.look_at_from_position(Vector3(0.99, 2.35, -1.86), Vector3(0, 1.65, 0))
 rim.light_energy = 1.54
 env.ambient_light_energy = 0.059
 env.fog_density = 0.105
 env.fog_light_color = Color("160c24")
 motes.amount = 180
 motes.gravity = Vector3(0.035, 0.19, 0)
 motes.lifetime = 3.8
 motes.position = Vector3(0, 0.63, -0.38)
 motes.emission_box_extents = Vector3(2.0, 1.2, 0.72)
 motes.material_override.albedo_color = Color("ff923a")
 motes.scale_amount_min = 0.003
 motes.scale_amount_max = 0.014
 for sign_x in [-1, 1]:
  brazier(room, sign_x * 0.95, 1.29, 0.12, 0.85)
  for j in 4:
   var x = sign_x * (1.18 + j * 0.88)
   var z = -2.3 - j * 0.43
   var y = 2.71 + j * 0.55
   part(room, "351534", x, y * 0.5, z, 0.41, y, 0.41)
   part(room, "a44b28", x, y - 0.26, z, 0.51, 0.08, 0.52)
   brazier(room, x, y, z, 0.78)

var sea_material
var sea_sky
var fleet = []
var walking_rig
var war = false
var path_offset = Vector3.ZERO
var shadows
func sail(root_node, z, r):
 var boat = Node3D.new()
 root_node.add_child(boat)
 boat.position = Vector3(0, 0.16, z)
 boat.scale = Vector3.ONE * r
 fleet.append(boat)
 for side in [-1, 1]:
  part(boat, "593122", 0, 0, 0.33 * side, 3.8, 0.29, 0.23, "bead")
  for end in [-1, 1]: part(boat, "512121", 1.71 * end, 0.11, 0.33 * side, 0.68, 0.098, 0.13, "bead", end * 26)
 for i in 6: part(boat, "a86536", -0.95 + i * 0.38, 0.109, 0, 0.114, 0.09, 0.98)
 part(boat, "5c3726", 0.38, 1.28, 0, 0.046, 2.59, 0.046, "tube", -8)
 # Stitched triangular oceanic sail with a curved leech.
 for i in 24:
  var t = i / 24.0
  var a = 0.18 + 0.35 * t
  var w = 1.59 * t * (0.74 + 0.26 * t)
  part(boat, "b95029" if i in [5, 6, 17, 21] else "ffe3aa", a - w * 0.5, 0.24 + t * 2.27, 0.028 + 0.14 * sin(t * PI), w + 0.055, 0.106, 0.036, "box", -6)
 part(boat, "603622", -0.46, 1.4, 0.03, 0.044, 2.75, 0.044, "tube", 28)
 part(boat, "da5533", 0.365, 2.51, 0, 0.48, 0.098, 0.035)

func kona(b):
 var coast = MeshInstance3D.new()
 coast.mesh = PlaneMesh.new()
 coast.mesh.size = Vector2(400, 400)
 coast.position.y = 0.143
 var surf = ShaderMaterial.new()
 surf.shader = preload("res://art/kona.gdshader")
 sea_material = surf
 coast.material_override = surf
 b.add_child(coast)
 sail(b, -6.8, 0.93)
 sail(b, -11.0, 0.77)
 sail(b, -16.0, 1.38)
 shadows = part(b, "775b40", 0, 0.145, 0, 1.06, 0.008, 0.45, "bead")
 for i in 4:
  var x = 2.26 + i * 1.45
  var z = -1.6 - i * 2.1
  var h = 3.25 + i * 0.43
  part(b, "835235", x + 0.43, h * 0.48, z, 0.19, h * 1.08, 0.19, "tube", 16)
  for j in 10:
   var a = TAU * j / 10.0
   for k in 3:
    var r = 0.38 + k * 0.65
    var leaf = part(b, ["166a4c", "539b37", "357f34"][j % 3], x + r * cos(a), h - 0.155 * k * k + 0.17 * sin(j), z + r * sin(a), 1.0, 0.115, 0.45 - 0.073 * k, "bead", -k * 22)
    leaf.rotation.y = -a
  for j in 6: part(b, "418538", x + 0.28 * j, 0.27, z + 0.5, 0.18, 0.78, 0.21, "bead", j * 24 - 53)
 for j in 14:
  var x = -26 + j * 3.8
  part(b, "fffada", x, 4.1 + 0.95 * sin(j * 6.04), -32, 6.0, 0.43 + 0.36 * cos(j * 4.0), 1.6, "bead")

func process_stage(actor, elapsed, setup, calm, hostile):
 if not walking_rig: return
 war = hostile
 sea_material.set_shader_parameter("storm", float(war))
 if sea_sky:
  sea_sky.sky_top_color = Color("1a1d31" if war else "0c71c4")
  sea_sky.sky_horizon_color = Color("856f74" if war else "a2ecff")
 var seconds = 7.2
 var u = 1.0 if calm else clampf(elapsed / seconds, 0.0, 1.0)
 var phase = u * TAU * 5.0
 var stride = 1.0 - smoothstep(0.79, 1.0, u)
 var route = Vector3(1.1, 0, -3.4) * (1.0 - u)
 path_offset = route.rotated(Vector3.UP, deg_to_rad(p[0]))
 actor.position = path_offset + Vector3(0, 0.145 - stride * 0.056 * abs(sin(phase)), 0)
 actor.rotation_degrees.y = -37.0 + smoothstep(0.62, 1.0, u) * (22.0 if war else 41.0)
 shadows.position = route + Vector3.UP * 0.145
 for side in [-1, 1]:
  var leg = ".L" if side == 1 else ".R"
  var bend = max(0.0, cos(phase) * side) * stride
  for limb in ["thigh", "shin"]:
   var id = walking_rig.find_bone(limb + leg)
   var swing = (side * 0.43 * sin(phase) * stride + 0.23 * bend) if limb == "thigh" else -0.59 * bend
   if war: swing += side * 0.23 if limb == "thigh" else -0.19
   walking_rig.set_bone_pose_rotation(id, walking_rig.get_bone_rest(id).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, swing))
 var hand = walking_rig.find_bone("hand.R")
 var pose = walking_rig.get_bone_global_pose_no_override(hand)
 pose.basis = Basis(Vector3.UP, -0.64 if war else 0.0) * Basis(Vector3.RIGHT, 0.94 if war else 0.035 * sin(phase) * stride) * pose.basis
 walking_rig.set_bone_global_pose_override(hand, pose, 1.0 if war else 0.0, war)
 for i in fleet.size():
  var boat = fleet[i]
  var t = 0.0 if calm else elapsed
  boat.position.x = [-3.12, -7.68, 6.54][i] + sin(t * 0.071 + i) * 1.1
  boat.position.y = 0.225 + 0.058 * sin(t * 1.42 + i)
  boat.rotation.z = 0.042 * sin(t * 1.34 + i)

func signature(b):
 match key:
  "Cleopatra":
   # The Nile with palms along both banks under a setting sun.
   part(b, "2a6f7e", -1.2, 0.06, -5.5, 40.0, 0.04, 3.4)
   part(b, "ffcf7a", -3.8, 0.09, -5.5, 1.6, 0.01, 3.2)
   for j in 12:
    var x = -14.0 + j * 2.5
    for bank in [-3.4, -7.6]:
     var h = 2.2 + abs(sin(j * 1.7 + bank)) * 1.3
     part(b, "6b4a2a", x + 0.3 * sin(j), h * 0.5, bank, 0.12, h, 0.12, "tube", 8 * sin(j * 3.0))
     for k in 7: part(b, ["2f6b32", "4c8a36"][k % 2], x + 0.3 * sin(j) + 0.5 * cos(k * 0.9), h + 0.05 * sin(k), bank + 0.5 * sin(k * 0.9), 0.9, 0.08, 0.3, "bead", k * 25)
   # Nile barque and setting sun.
   part(b, "ffdb86", -3.8, 2.79, -9, 1.53, 1.53, 0.13, "bead")
   part(b, GOLD, -1.82, 0.32, -4, 2.49, 0.34, 0.42, "bead")
   part(b, "643426", -1.71, 0.97, -4, 0.046, 1.69, 0.046)
   for j in 14: part(b, "fbe6bb", -1.74, 0.58 + j * 0.081, -4 + 0.14 * sin(j * 0.22), 1.21 - j * 0.031, 0.087, 0.05)
  "Alexander":

   for j in 14:
    var x = 2.5 + (j % 7) * 1.9
    var z = -5.0 - int(j / 7) * 2.6 - sin(j) * 0.5
    part(b, "d8c9a2" if j % 3 else "b9a57c", x, 0.62, z, 1.5, 1.24, 1.5, "pyramid").rotation.y = 0.4 * j
    if j % 3 == 0: part(b, "ff9452", x - 0.9, 0.18, z + 0.9, 0.25, 0.3, 0.25, "cone")
   part(b, "1e1714", 1.9, 0.95, -1.6, 1.25, 0.55, 0.42, "bead")
   part(b, "1e1714", 2.55, 1.25, -1.6, 0.22, 0.62, 0.2, "bead", -55)
   part(b, "1e1714", 2.85, 1.48, -1.6, 0.32, 0.2, 0.18, "bead", -15)
   for k in [-1, 1]:
    for e in [-1, 1]: part(b, "1e1714", 1.9 + e * 0.45, 0.4, -1.6 + k * 0.13, 0.08, 0.85, 0.08, "tube")
  "Alexander":
   for j in 12:
    var x = -3.9 + j * 0.32
    part(b, "733622", x, 1.41, -2.5, 0.037, 2.84, 0.037, "tube", -19)
    part(b, "ede2bd", x + 0.49, 2.86, -2.5, 0.11, 0.35, 0.11, "cone", -19)
    part(b, "997736", x, 0.91, -1.86, 0.57, 0.57, 0.13, "bead")
    part(b, GOLD, x, 0.91, -1.77, 0.18, 0.18, 0.05, "bead")
  "Mansa":

   for i in 6:
    var x = 2.4 + i * 1.35
    var z = -4.2 - i * 0.35
    part(b, "b98a55", x, 1.15, z, 1.05, 0.5, 0.4, "bead")
    part(b, "b98a55", x, 1.42, z, 0.42, 0.4, 0.32, "bead")
    part(b, "b98a55", x + 0.55, 1.45, z, 0.14, 0.6, 0.14, "bead", -40)
    part(b, "a27748", x + 0.78, 1.72, z, 0.26, 0.14, 0.14, "bead")
    for k in [-1, 1]:
     for e in [-1, 1]: part(b, "8a6440", x + e * 0.36, 0.5, z + k * 0.12, 0.07, 1.0, 0.07, "tube")
    part(b, GOLD, x - 0.1, 1.25, z + 0.24, 0.28, 0.22, 0.12)
  "Mansa":
   for i in 3:
    var x = -1.19 - i * 0.36
    part(b, "8b4527", x, 0.55, -0.74, 0.36, 1.1, 0.4)
    for j in 4 + i: part(b, GOLD, x, 1.12 + 0.083 * j, -0.74, 0.24, 0.078, 0.17, "roof")
   for j in 8: part(b, "ffdb86", -2.56 + j * 0.25, 2.48 - 0.32 * sin(j * 0.41), -1.2, 0.079, 0.18, 0.079, "bead")
  "Tomyris":
   # Open steppe to the horizon, tufted grass and a grazing herd.
   for j in 90: part(b, ["8a8a4c", "a09a55", "6f7a40"][j % 3], 12.0 * sin(j * 7.1), 0.14, -1.0 - abs(cos(j * 3.7)) * 16.0, 0.35, 0.28, 0.35, "cone")
   for i in 5:
    var x = 3.0 + i * 1.6
    var z = -7.0 - i * 0.9
    part(b, "5a3524", x, 0.9, z, 1.0, 0.45, 0.35, "bead")
    part(b, "5a3524", x + 0.5, 0.92, z, 0.18, 0.55, 0.16, "bead", -60)
    part(b, "3b2318", x + 0.75, 0.72, z, 0.2, 0.3, 0.16, "bead", -20)
    for k in [-1, 1]:
     for e in [-1, 1]: part(b, "3b2318", x + e * 0.32, 0.4, z + k * 0.1, 0.07, 0.8, 0.07, "tube")
   part(b, "ff9452", -3.0, 2.42, -8, 2.1, 2.1, 0.19, "bead")
   for i in 4:
    var x = -1.5 - i * 1.74
    part(b, "452331", x, 0.86, -3, 1.18, 0.54, 0.39, "bead")
    part(b, "452331", x + 0.48, 1.19, -3, 0.31, 0.93, 0.29, "bead", -21)
    part(b, "452331", x + 0.71, 1.53, -3, 0.6, 0.24, 0.22, "bead", -23)
    for k in [-1, 1]: part(b, "452331", x + k * 0.38, 0.4, -3, 0.126, 0.86, 0.14, "tube", k * 9)
  "Pachacuti":

   for i in 4:
    var x = 2.2 + i * 1.2
    var z = -3.4 - i * 0.5
    part(b, ["efe6d3", "8b5a3a", "d9c3a0"][i % 3], x, 0.72, z, 0.7, 0.42, 0.32, "bead")
    part(b, ["efe6d3", "8b5a3a", "d9c3a0"][i % 3], x + 0.36, 1.05, z, 0.13, 0.62, 0.13, "tube", -8)
    part(b, ["efe6d3", "8b5a3a", "d9c3a0"][i % 3], x + 0.42, 1.38, z, 0.2, 0.16, 0.14, "bead")
    for k in [-1, 1]:
     for e in [-1, 1]: part(b, "5b4632", x + e * 0.24, 0.27, z + k * 0.09, 0.06, 0.55, 0.06, "tube")
   part(b, "14100e", -3.5, 5.2, -9, 0.5, 0.16, 0.22, "bead")
   for side in [-1, 1]: part(b, "14100e", -3.5 + side * 0.95, 5.28, -9, 1.5, 0.05, 0.34, "box", side * 8)
  "Pachacuti":
   for i in 27:
    var x = (i - 13) * 0.23
    var y = 1.25 + 0.128 * x * x
    part(b, "804e2a", x, y, -2.54, 0.24, 0.09, 0.84, "box", x * 14)
    for z in [-2.16, -2.91]: part(b, "b48245", x, y + 0.46, z, 0.255, 0.045, 0.048, "box", x * 14)
    if i % 2 == 0: part(b, "9c6537", x, y + 0.22, -2.16, 0.047, 0.49, 0.044)
  "WuZetian":
   # Palace pond with drifting lanterns and a tall pagoda behind.
   part(b, "0f2a3a", 3.6, 0.03, -4.0, 6.0, 0.03, 3.4, "tube")
   for j in 7: part(b, "8b1427" if j % 2 else "2a1a22", -5.5, 0.6 + j * 1.05, -8.0, 2.6 - j * 0.28, 0.45, 2.6 - j * 0.28, "roof")
   for j in 16: part(b, "ff9452", 3.6 + 2.6 * sin(j * 2.3), 0.9 + 1.6 * abs(sin(j * 1.3)) + 0.1 * (j % 3), -2.6 - 2.0 * abs(cos(j * 1.9)), 0.16, 0.22, 0.16, "bead")
  "WuZetian":
   for j in 19:
    var a = (j - 9) * 0.112
    part(b, "8b1427", 1.35 * sin(a), 1.27 + 1.35 * cos(a), -1.36, 0.32, 1.78, 0.045, "box", -rad_to_deg(a))
    part(b, GOLD, 1.35 * sin(a), 1.27 + 1.35 * cos(a), -1.32, 0.017, 1.79, 0.029, "box", -rad_to_deg(a))
  "Harald":

   for side in [-1, 1]:
    for j in 7:
     var x = side * (7.0 + j * 2.6)
     var h = 7.0 + 4.0 * abs(sin(j * 2.3))
     part(b, "3c4650", x, h * 0.45, -9 - j * 3.0, 5.0, h, 4.0, "cone")
     part(b, "e6eef2", x, h * 0.82, -9 - j * 3.0, 1.6, h * 0.2, 1.3, "cone")
   part(b, "4a2a1c", -2.6, 0.2, -6.5, 4.2, 0.36, 0.8, "bead")
   part(b, "4a2a1c", -4.6, 0.62, -6.5, 0.16, 0.9, 0.16, "box", -28)
   part(b, "c9a24a", -4.82, 1.05, -6.5, 0.24, 0.2, 0.16, "bead")
   part(b, "4a2a1c", -0.6, 0.5, -6.5, 0.14, 0.7, 0.14, "box", 30)
   part(b, "5a3a24", -2.6, 1.7, -6.5, 0.06, 2.8, 0.06)
   for k in 6: part(b, "a52a24" if k % 2 else "eadfc6", -2.6, 1.05 + k * 0.3, -6.42, 1.7, 0.3, 0.03)
   for k in 7: part(b, ["9c2f25", "c9a24a", "2f4d6b"][k % 3], -4.2 + k * 0.52, 0.42, -6.1, 0.3, 0.3, 0.06, "bead")
   for j in 9: part(b, "d6e2ea", -16 + j * 4.0, 0.5 + 0.2 * sin(j), -12.0, 6.0, 0.5, 2.5, "bead")
   for j in 16: part(b, "57342c", 0, 0.11, 0.99 - j * 0.32, 3.48, 0.11, 0.302)
   for side in [-1, 1]:
    for j in 5:
     part(b, "563720", side * 1.48, 0.49, 0.26 - j * 0.72, 0.19, 1.0, 0.19, "tube")
     part(b, "bb6329", side * 1.46, 0.8, 0.26 - j * 0.72, 0.21, 0.61, 0.64, "bead")
    part(b, "d6aa66", side * 1.48, 0.94, -1.17, 0.07, 0.07, 3.53)
  "Cyrus":

   for side in [-1, 1]:
    var x = side * 3.3
    part(b, "b9a27a", x, 1.0, -3.2, 0.7, 1.1, 1.6)
    part(b, "b9a27a", x, 1.75, -2.55, 0.5, 0.6, 0.45, "bead")
    part(b, "3a2a22", x, 1.62, -2.3, 0.32, 0.55, 0.12, "bead")
    part(b, GOLD, x, 2.12, -2.55, 0.42, 0.2, 0.36, "tube")
    part(b, "a8906a", x + side * 0.05, 1.55, -3.4, 0.12, 1.0, 1.4, "box", side * 12)
  "Cyrus":
   for i in 5:
    var x = -2.75 + i * 0.4
    part(b, "244c48", x, 1.02, -2.84, 0.41, 2.25 - 0.21 * i, 0.66, "bead")
    for j in 4: part(b, "ea7382", x + 0.09 * sin(j * 3.0), 0.95 + j * 0.16, -2.49, 0.13, 0.12, 0.12, "bead")
   part(b, "59bcbf", -1.32, 0.17, -1.64, 1.1, 0.18, 3.11)
   for j in 9: part(b, "76d0e3", -1.32, 0.79, -1.64, 0.044, 1.42, 0.04, "tube", j * 5 - 20)
  "Himiko":
   # A lone snow-capped volcano over a still lake at dusk.
   part(b, "4a5468", 3.5, 3.2, -26, 22.0, 6.4, 14.0, "cone")
   part(b, "eef2f6", 3.5, 5.6, -26, 6.0, 1.6, 3.8, "cone")
   part(b, "203247", 0, 0.07, -11, 34.0, 0.03, 9.0)
  "Himiko":
   part(b, "ffdb86", -2.89, 2.09, -6, 1.53, 1.53, 0.15, "bead")
   for j in 14:
    var x = 3.78 * sin(j * 11.0)
    part(b, "ff9452", x, 0.29, -1.7 - 0.47 * j, 0.27, 0.35, 0.27)
    part(b, "482636", x, 0.49, -1.7 - 0.47 * j, 0.34, 0.07, 0.34)
  "Moctezuma":

   for i in 4:
    var x = -5.0 + i * 3.2
    var z = -6.0 - i * 0.9
    part(b, "4a2c1c", x, 0.12, z, 1.9, 0.14, 0.32, "bead")
    part(b, "2a1a12", x + 0.3, 0.45, z, 0.08, 0.5, 0.1, "bead")
   for j in 6:
    part(b, "3f6a2c", 4.0 + (j % 3) * 2.1, 0.1, -8.0 - int(j / 3) * 2.4, 1.6, 0.12, 1.0, "box")
    part(b, "5e9a3a", 4.0 + (j % 3) * 2.1, 0.3, -8.0 - int(j / 3) * 2.4, 1.0, 0.3, 0.5, "bead")
  "Amanirenas":
   # War elephants of Kush beside the queen's guard.
   for i in 2:
    var x = 3.0 + i * 2.4
    var z = -3.8 - i * 1.2
    part(b, "6e665f", x, 1.45, z, 1.9, 1.2, 0.95, "bead")
    part(b, "6e665f", x + 1.0, 1.7, z, 0.75, 0.75, 0.7, "bead")
    part(b, "6e665f", x + 1.38, 1.1, z, 0.16, 1.0, 0.16, "tube", -12)
    for side in [-1, 1]:
     part(b, "5f5852", x + 0.95, 1.75, z + side * 0.36, 0.08, 0.55, 0.42, "bead")
     part(b, "efe6cf", x + 1.3, 1.3, z + side * 0.16, 0.05, 0.4, 0.05, "cone", -60)
    for k in [-1, 1]:
     for e in [-1, 1]: part(b, "5f5852", x + e * 0.6, 0.5, z + k * 0.28, 0.3, 1.0, 0.3, "tube")
    part(b, "8a3a22", x, 2.15, z, 0.9, 0.15, 0.8)
  "Amanirenas":
   for i in 6:
    var x = -1.48 - i * 0.38
    part(b, "653134", x, 1.41, -1.44, 0.043, 2.8, 0.044, "tube", 14)
    part(b, "d39752", x - 0.36, 2.86, -1.44, 0.129, 0.42, 0.129, "cone", 14)
    part(b, "733224", x, 0.96, -1.2, 0.48, 1.23, 0.11, "bead")
    part(b, GOLD, x, 0.96, -1.13, 0.093, 0.78, 0.061, "box", 32)

## Lakamha': the king stands on the summit of his temple at night, the Milky Way overhead
## and the dark jungle canopy far below.
func lakamha(b):
 var lime = "b8b3a0"
 var shade = "6f6b5e"
 part(b, lime, 0, -0.18, 0, 3.4, 0.36, 2.8)
 part(b, shade, 0, -0.02, 0, 3.0, 0.05, 2.4)
 # Shrine with a pierced roof comb behind him.
 part(b, lime, 0, 0.95, -1.75, 3.0, 1.9, 1.1)
 for i in 3: part(b, "1c1a18", (i - 1) * 0.92, 0.7, -1.19, 0.5, 1.3, 0.05)
 part(b, shade, 0, 2.05, -1.75, 3.3, 0.3, 1.3)
 part(b, lime, 0, 2.9, -1.95, 2.2, 1.4, 0.25)
 for i in 4: part(b, "1c1a18", (i - 1.5) * 0.5, 2.9, -1.82, 0.22, 0.6, 0.05)
 part(b, "a8452f", 0, 1.92, -1.19, 2.9, 0.12, 0.05)

 for j in 10:
  var w = 3.8 + j * 1.55
  part(b, lime if j % 2 else shade, 0, -0.55 - j * 0.62, 1.1 + j * 0.62, w, 0.62, w * 0.55)
  part(b, "d3cdb8", 0, -0.4 - j * 0.62, 1.2 + j * 0.62, 1.4, 0.16, 0.5)
 # Jungle canopy below to the horizon.
 for i in 120:
  var x = sin(i * 12.9898) * 42.0
  var z = -6.0 - abs(cos(i * 78.233)) * 55.0
  var r = 1.6 + abs(sin(i * 4.1)) * 2.4
  part(b, ["0a1f16", "0d2a1c", "07160f", "123526"][i % 4], x, -7.5 + sin(i * 0.7) * 0.8, z, r * 2.3, r * 1.4, r * 2.1, "bead")
 for side in [-1, 1]:
  for i in 18:
   var x = side * (5.0 + abs(sin(i * 3.3)) * 18.0)
   var z = 6.0 - i * 2.0
   part(b, ["0a1f16", "0d2a1c", "07160f"][i % 3], x, -6.0 + sin(i) * 1.2, z, 3.0, 2.0, 3.0, "bead")
 # Distant temples breaking the canopy.
 for t in [[-14.0, -30.0, 5.0], [19.0, -38.0, 6.5], [-27.0, -48.0, 4.0]]:
  for j in 6: part(b, shade, t[0], -6.5 + j * t[2] * 0.22, t[1], t[2] * (1.6 - j * 0.22), t[2] * 0.22, t[2] * (1.6 - j * 0.22))
  part(b, lime, t[0], -6.5 + 6 * t[2] * 0.22 + 0.3, t[1], t[2] * 0.35, 0.7, t[2] * 0.3)
