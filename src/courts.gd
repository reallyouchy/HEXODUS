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
 "Augustus": [-16, 1.42, 1.56, 15, -3, 7, 8, 4, 0.9, "7a2450", "f3ede0"],
 "Ashoka": [13, 1.52, 1.6, -15, 4, 13, 10, 3, 0.8, "c4632a", "f1dfb4"],
 "Genghis": [-22, 1.06, 1.6, 20, 3, 5, 6, 13, 1.0, "2f5d86", "c9a24a"],
 "Elizabeth": [17, 1.8, 1.5, -17, -5, 5, 5, 4, 0.82, "8c2438", "fbf7ee"],
 "Shaka": [-12, 1.12, 1.62, 16, -3, 6, 9, 12, 1.12, "2a201b", "d2a45c"],
 "Napoleon": [23, 1.3, 1.5, -20, 4, 8, 3, 6, 0.95, "1f2f5c", "a8242c"],
 "Pakal": [8, 0.86, 1.72, -11, -9, 8, 9, 4, 0.84, "1d6a52", "2fd6a4"],
 "Warden": [-15, 1.2, 1.56, 14, 2, 4, 3, 3, 0.9, "4a4238", "a39d94"],
 "Envoy": [14, 1.5, 1.5, -15, -4, 12, 6, 4, 0.92, "2c6f7a", "e0b45a"]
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
 var move = {"Cleopatra": [-26, 0.4], "Alexander": [37, -0.87], "Mansa": [-19, 0.85], "Tomyris": [33, -0.53], "Pachacuti": [-12, 1.65], "WuZetian": [0, 0.57], "Harald": [-36, -0.69], "Cyrus": [24, 0.71], "Himiko": [-27, 1.15], "Amanirenas": [31, -0.89], "Augustus": [44, 1.35], "Ashoka": [-41, 0.3], "Genghis": [52, -0.8], "Elizabeth": [-34, 1.7], "Shaka": [38, -0.95], "Napoleon": [-48, 0.95]}.get(key, [p[3] * 0.69, 0.0])
 var a = deg_to_rad(p[0] + (1.0 - t) * move[0])
 var right = Vector3(cos(a), 0, -sin(a))
 var out = Vector3(sin(a), 0, cos(a))
 var h = p[2]
 var center = 1.54 + (h - 1.45) * 0.38
 if key == "Moctezuma": center += 0.105
 if key == "Mansa": center += 0.074
 if key in ["WuZetian", "Tomyris", "Pachacuti", "Ashoka", "Cyrus"]: center += 0.06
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
  h *= 0.6 if setup else lerp(0.84, 0.56, t)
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

## One stage per ruler. land: [form, low colour, high colour, height]. floor: [stone, inlay].
## cols: [column model, drape colour]. props: [model, x, z, size, yaw]. trees: [model, count, size].
const SETS = {
 "Cleopatra": {"land": ["river", "c9a268", "d8b680", 3.0], "water": "2b7f8c", "floor": ["d8c39a", "2f6f86"], "cols": ["Column_lotus", "blue"], "props": [["Pyramids", -15, -46, 40, 0.5], ["Great Lighthouse", 13, -34, 15, 0.0], ["Nile barque", 3.6, -12, 16, 1.9], ["Nile barque", -8, -15, 13, 1.3], ["Obelisk", -5.5, -7, 14, 0.0], ["Obelisk", 6.2, -7, 14, 0.0]], "trees": ["Palm_court", 34, 0.9]},
 "Alexander": {"land": ["hills", "8f9258", "b9a878", 9.0], "water": "", "floor": ["d9d2c0", "7a2a26"], "cols": ["Column_marble", "red"], "props": [["Parthenon", 9, -34, 26, 0.5], ["War tent", -5.4, -8, 15, 0.0], ["War tent", -9, -12, 15, 0.0], ["War tent", 6.4, -10, 14, 0.0], ["~Horse", -3.3, -4.6, 85, 0.9], ["Shield stand", 3.0, -2.6, 13, -0.4]], "trees": ["Cypress", 30, 0.8]},
 "Mansa": {"land": ["dunes", "d9a964", "e8c283", 4.0], "water": "", "floor": ["c79a63", "27447e"], "cols": ["Post_carved", "blue"], "props": [["Mud mosque", 2, -22, 17, 0.12], ["Hut_dry_0", -9, -14, 50, 0.4], ["Hut_dry_1", -12, -17, 50, 0.0], ["House_dry_0", 12, -15, 55, 0.6], ["House_dry_1", -6, -18, 55, 0.2], ["~Horse", 5.2, -8, 85, -0.9]], "trees": ["Acacia_court", 18, 0.8]},
 "Tomyris": {"land": ["steppe", "9d9a58", "b9ac70", 5.0], "water": "", "floor": ["7d5a3c", "61233d"], "cols": ["Post_carved", "purple"], "props": [["Ger", -7, -9, 42, 0.2], ["Ger", 7.5, -13, 42, -0.3], ["Ger", -13, -17, 42, 0.0], ["~Wild horses", 3.6, -7.5, 85, 0.7], ["~Horse", 5.4, -9, 85, 2.1], ["~Wild horses", -3.6, -12, 85, -0.8], ["Horsetail banner", -2.6, -2.8, 14, 0.0]], "trees": ["", 0, 1.0]},
 "Pachacuti": {"land": ["peaks", "6f8443", "8c8a7c", 26.0], "water": "", "floor": ["a59d8b", "982b29"], "cols": ["", "red"], "props": [["Machu Picchu", 7, -30, 40, 0.4], ["Terrace farm", -9, -14, 20, 0.0], ["Balustrade", -4, -3.2, 14, 0.2], ["~Sheep", -3.2, -5.4, 90, 0.8], ["~Sheep", 3.4, -6.2, 90, -0.6]], "trees": ["Pine_court", 10, 0.5]},
 "WuZetian": {"land": ["hills", "5f7a48", "7d8a66", 12.0], "water": "", "floor": ["8f8a80", "9c2a22"], "cols": ["Column_lacquer", "red"], "props": [["Forbidden City", 1, -36, 42, 0.0], ["Pagoda", -9.5, -16, 55, 0.0], ["Pagoda", 14, -24, 70, 0.4], ["Balustrade", -3.9, -3.6, 15, 0.0], ["Balustrade", 3.9, -3.6, 15, 0.0]], "trees": ["Blossom", 26, 0.9]},
 "Harald": {"land": ["fjord", "56683f", "7f858a", 30.0], "water": "2e5568", "floor": ["6b4b32", "203451"], "cols": ["Post_carved", "blue"], "props": [["Longship", 3.8, -13, 15, 1.2], ["Longship", -8, -18, 15, 0.9], ["Longship", 12, -26, 15, 1.7], ["Shield stand", -2.9, -2.4, 13, 0.4]], "trees": ["Pine_court", 46, 0.9]},
 "Cyrus": {"land": ["hills", "a99a66", "b9a383", 14.0], "water": "", "floor": ["d5c5a0", "46256e"], "cols": ["Column_persian", "purple"], "props": [["Hanging Gardens", 8, -30, 26, 0.3], ["Column_persian", -6, -9, 17, 0.0], ["Column_persian", -8.4, -12, 17, 0.0], ["Column_persian", 6.6, -9, 17, 0.0], ["Column_persian", 9, -12, 17, 0.0], ["Balustrade", 0, -5.5, 15, 0.0]], "trees": ["Cypress", 40, 0.8]},
 "Himiko": {"land": ["volcano", "5b6f45", "6b6a70", 34.0], "water": "4d6f8e", "floor": ["6a4a35", "81313e"], "cols": ["", "white"], "props": [["Torii", 0.6, -9, 15, 0.0], ["Torii", 1.4, -17, 14, 0.0], ["Pagoda", -11, -20, 55, 0.0]], "trees": ["Blossom", 32, 0.9]},
 "Moctezuma": {"land": ["hills", "3d5a3c", "4a5a58", 16.0], "water": "", "floor": ["8a8072", "0c6b63"], "cols": ["", "green"], "props": [["Step temple", 7.5, -24, 16, -0.2], ["Step temple", -14, -34, 18, 0.3]], "trees": ["Palm_court", 24, 0.8]},
 "Amanirenas": {"land": ["dunes", "c98f56", "d9a56c", 6.0], "water": "", "floor": ["b5794a", "1b3c61"], "cols": ["Column_lotus", "red"], "props": [["Kush pyramid", -7, -17, 14, 0.2], ["Kush pyramid", -13, -23, 17, 0.0], ["Kush pyramid", 14, -26, 16, 0.4], ["Kush pyramid", 2, -32, 15, 0.1], ["~Elephantry", 5.4, -9, 80, -0.5], ["~Elephant", 9.4, -13, 80, -0.8]], "trees": ["Acacia_court", 14, 0.8]},
 "Augustus": {"land": ["hills", "77803f", "9c9468", 8.0], "water": "", "floor": ["e4dccb", "7a2450"], "cols": ["Column_marble", "purple"], "props": [["Colosseum", 11, -34, 28, 0.3], ["Column_marble", -5.6, -8, 16, 0.0], ["Column_marble", -7.8, -10.4, 16, 0.0], ["Column_marble", -10, -12.8, 16, 0.0], ["Courthouse", -12, -24, 70, 0.4], ["Arch gate", 1.5, -26, 11, 0.0], ["Standard eagle", -2.35, -1.7, 14, 0.2], ["Standard eagle", 2.75, -2.1, 14, -0.2], ["Balustrade", 4.4, -5.2, 15, 0.0]], "trees": ["Cypress", 34, 0.9]},
 "Ashoka": {"land": ["river", "7f8f45", "a3a564", 5.0], "water": "4f8590", "floor": ["cda985", "c4632a"], "cols": ["Column_lotus", "gold"], "props": [["Stupa", 8.5, -21, 90, 0.0], ["Lion capital", -4.6, -8, 13, 0.4], ["~Elephant", 4.6, -10, 80, -0.7], ["~Elephant", 7.4, -12.5, 80, -0.5], ["Taj Mahal", -17, -44, 0, 0.0]], "trees": ["Palm_court", 30, 0.8]},
 "Genghis": {"land": ["steppe", "8f9c50", "a8a66c", 9.0], "water": "", "floor": ["6a4a30", "2f5d86"], "cols": ["Post_carved", "blue"], "props": [["Ger", -6.4, -8, 46, 0.2], ["Ger", 8, -12, 46, -0.2], ["Ger", -12, -15, 46, 0.1], ["Ger", 2, -21, 46, 0.0], ["Ger", 15, -20, 46, 0.0], ["~Horse", 3.4, -5.2, 85, -0.8], ["~Horse", 5.6, -7, 85, -0.5], ["~Wild horses", -3.4, -13, 85, 0.9], ["Horsetail banner", -2.3, -1.8, 14, 0.0], ["Horsetail banner", 2.6, -2.3, 14, 0.0]], "trees": ["", 0, 1.0]},
 "Elizabeth": {"land": ["sea", "5f7a42", "8b9270", 7.0], "water": "3a6b80", "floor": ["7a5234", "8c2438"], "cols": ["Post_carved", "red"], "props": [["Galleon", 5.6, -21, 13, 0.9], ["Galleon", -9, -30, 13, 0.6], ["Galleon", 17, -40, 13, 1.2], ["Galleon", -2, -50, 13, 0.8], ["Balustrade", 0, -4.4, 15, 0.0]], "trees": ["Oak", 14, 0.9]},
 "Shaka": {"land": ["hills", "94984a", "a8a062", 12.0], "water": "", "floor": ["93683f", "2a201b"], "cols": ["", "white"], "props": [["Beehive hut", -5.6, -8, 16, 0.4], ["Beehive hut", 6.4, -9.6, 16, -0.3], ["Beehive hut", -10, -13, 16, 0.6], ["Beehive hut", 11, -15, 16, -0.4], ["Beehive hut", 1.8, -17, 16, 0.0], ["Shield stand", -2.7, -2.5, 15, 0.35], ["Shield stand", 3.1, -2.9, 15, -0.35], ["~Cow", 3.8, -12, 85, 0.6], ["~Cow", -3.4, -15, 85, -0.9], ["~Cow", 0.4, -11, 85, 2.0]], "trees": ["Acacia_court", 20, 0.8]},
 "Napoleon": {"land": ["hills", "71803f", "8b9160", 6.0], "water": "", "floor": ["8a7a62", "1f2f5c"], "cols": ["", "blue"], "props": [["Arch gate", 5.5, -34, 14, -0.15], ["War tent", -4.8, -7.4, 16, 0.0], ["War tent", -9.6, -12, 16, 0.0], ["War tent", 9.4, -14, 16, 0.0], ["Cannon", 2.6, -2.9, 14, 0.5], ["Cannon", 4.8, -4.8, 14, 0.4], ["Cannon", 7.2, -6.8, 14, 0.35], ["~Horse", -2.6, -3.8, 88, 0.8]], "trees": ["Oak", 30, 0.9]}}
const EXTRA = {
 "Warden": {"land": ["peaks", "66704c", "8b8d88", 24.0], "water": "", "floor": ["6a5038", "4a4238"], "cols": ["", ""], "props": [["Lodge_court", -5, -7, 30, 0.4], ["Shield stand", -3.0, -2.6, 13, 0.4], ["Shield stand", 3.2, -3.0, 13, -0.4], ["~Deer", 6.0, -9, 85, 0.6], ["Hut_wood_0", -7, -10, 50, 0.4], ["Hut_wood_1", 7.5, -12, 50, -0.3], ["Hut_wood_0", 1.0, -17, 50, 0.0]], "trees": ["Pine_court", 50, 0.9]},
 "Envoy": {"land": ["sea", "8a9a58", "a8a068", 8.0], "water": "2c7a94", "floor": ["d8c8a6", "2c6f7a"], "cols": ["Column_marble", "blue"], "props": [["Galleon", 7, -24, 13, 0.9], ["Galleon", -10, -34, 13, 0.5], ["Balustrade", 0, -4.4, 15, 0.0]], "trees": ["Cypress", 16, 0.8]}}
const DRAPES = {"gold": "white"}
var ground_noise

func rise(set, x, z):
 var form = set.land[0]
 var tall = set.land[3]
 if ground_noise == null:
  ground_noise = FastNoiseLite.new()
  ground_noise.seed = hash(key) % 9999
  ground_noise.frequency = 0.045
  ground_noise.fractal_octaves = 5
 var n = 0.5 + 0.5 * ground_noise.get_noise_2d(x, z)
 var far = smoothstep(7.0, 52.0, -z)
 var out = smoothstep(4.0, 9.0, Vector2(x, z * 1.1).length())
 var fine = 0.35 * (ground_noise.get_noise_2d(x * 5.0, z * 5.0)) * out
 match form:
  "dunes": return fine * 0.6 + far * tall * pow(1.0 - absf(ground_noise.get_noise_2d(x * 0.7, z * 1.6)), 2.0)
  "peaks", "fjord":
   var ridge = pow(1.0 - absf(ground_noise.get_noise_2d(x * 0.8 + 40.0, z * 0.8)), 2.4)
   var lane = smoothstep(4.0, 20.0, absf(x - 3.0)) if form == "fjord" else 1.0
   var h = fine + smoothstep(14.0, 70.0, -z) * tall * ridge * (0.25 + 0.75 * lane)
   return lerpf(-1.4, h + 1.2 * lane, smoothstep(0.02, 0.35, lane)) if form == "fjord" and z < -7.0 else h
  "volcano":
   var d = Vector2(x - 9.0, z + 84.0).length()
   return (-1.0 if z < -20.0 and z > -46.0 else fine) + tall * pow(maxf(0.0, 1.0 - d / 62.0), 1.9) + 2.0 * n * far
  "sea": return fine - 3.0 * smoothstep(5.0, 12.0, -z) + smoothstep(9.0, 30.0, absf(x + 4.0)) * tall * n * smoothstep(30.0, 60.0, -z) * 1.6
  "river": return fine - 2.2 * smoothstep(3.6, 1.0, absf(z + 13.5 + sin(x * 0.12) * 1.8)) + far * tall * n
 return fine + far * tall * n * n * 1.7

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
 var set = SETS[key] if SETS.has(key) else EXTRA[key]
 landscape(b, set)
 var y0 = 0.02
 # A paved terrace with an inlaid border carries the ruler.
 var slab = MeshInstance3D.new()
 slab.mesh = CylinderMesh.new()
 slab.mesh.top_radius = 3.6
 slab.mesh.bottom_radius = 3.75
 slab.mesh.height = 0.3
 slab.mesh.radial_segments = 96
 slab.position = Vector3(0, y0 - 0.13, -0.3)
 var paving = ShaderMaterial.new()
 paving.shader = preload("res://art/paving.gdshader")
 paving.set_shader_parameter("stone", Color(set.floor[0]))
 paving.set_shader_parameter("inlay", Color(set.floor[1]))
 paving.set_shader_parameter("planks", 1.0 if key in ["Harald", "Elizabeth", "Himiko", "Genghis", "Tomyris"] else 0.0)
 slab.material_override = paving
 b.add_child(slab)
 for e in set.props:
  if e[3] > 0: model(b, e[0], e[1], rise(set, e[1], e[2]) if e[2] < -5.0 and not e[0] in ["Nile barque", "Longship", "Galleon", "Balustrade"] else (-0.28 if e[0] in ["Nile barque", "Longship", "Galleon"] else 0.02), e[2], e[3], e[4])
 if set.cols[0]:
  for side in [-1, 1]:
   for j in 2: model(b, set.cols[0], side * (2.15 + 0.85 * j), 0.02, -1.55 - 1.5 * j, 12.5, 0.0)
 if set.cols[0] or key in ["Napoleon", "Shaka"]:
  if key != "Shaka": for side in [-1, 1]: model(b, "Drape_" + DRAPES.get(set.cols[1], set.cols[1]), side * 2.5, 0.0, -1.35, 13.0, side * 0.35)
 var tree = set.trees
 for i in tree[1]:
  var x = 44.0 * sin(i * 12.9898 + 1.0)
  var z = -11.0 - 34.0 * absf(sin(i * 78.233))
  if absf(x) < 3.0 - z * 0.06: x = signf(x) * (3.6 - z * 0.12)
  var h = rise(set, x, z)
  if set.water and h < 0.0: continue
  model(b, tree[0], x, h, z, 16.0 * tree[2] * (0.75 + 0.5 * absf(sin(i * 3.7))), i * 2.4)

## Rolling country behind the terrace, painted by height and slope.
func landscape(b, set):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var nx = 72
 var nz = 54
 for j in nz + 1:
  for i in nx + 1:
   var f = float(j) / nz
   var z = 7.0 - 112.0 * f * f - 14.0 * f
   var x = (i / float(nx) - 0.5) * (44.0 + 150.0 * f)
   st.set_uv(Vector2(x, z))
   st.add_vertex(Vector3(x, rise(set, x, z) - 0.03, z))
 for j in nz: for i in nx:
  var a = j * (nx + 1) + i
  for q in [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]: st.add_index(q)
 st.generate_normals()
 var ground = MeshInstance3D.new()
 ground.mesh = st.commit()
 var m = ShaderMaterial.new()
 m.shader = preload("res://art/courtland.gdshader")
 m.set_shader_parameter("low", Color(set.land[1]))
 m.set_shader_parameter("high", Color(set.land[2]))
 m.set_shader_parameter("snowline", {"peaks": 13.0, "fjord": 12.0, "volcano": 17.0}.get(set.land[0], 99.0))
 m.set_shader_parameter("haze", Color(LIGHTS[key][1]))
 m.set_shader_parameter("dry", 1.0 if set.land[0] == "dunes" else 0.0)
 ground.material_override = m
 b.add_child(ground)
 if set.water:
  var sea = MeshInstance3D.new()
  sea.mesh = PlaneMesh.new()
  sea.mesh.size = Vector2(260, 150)
  sea.position = Vector3(0, -0.36, -76)
  var w = ShaderMaterial.new()
  w.shader = preload("res://art/courtwater.gdshader")
  w.set_shader_parameter("deep", Color(set.water))
  w.set_shader_parameter("haze", Color(LIGHTS[key][1]))
  sea.material_override = w
  b.add_child(sea)

## Meshes come from the packs the globe already holds, so opening a court loads nothing new.
static var library = {}
static var stage_mat
## Files a court needs, fetched in the background well before anyone asks to see it.
static var fetching = {}
static func files(k): return ["res://art/court/%s.glb" % k, "res://art/courtset.glb"]
static func warm(k):
 for path in files(k):
  if fetching.has(path) or not ResourceLoader.exists(path): continue
  fetching[path] = null
  ResourceLoader.load_threaded_request(path)
static func warming(k):
 var busy = false
 for path in files(k):
  if not fetching.has(path) or fetching[path] != null: continue
  match ResourceLoader.load_threaded_get_status(path):
   ResourceLoader.THREAD_LOAD_IN_PROGRESS: busy = true
   ResourceLoader.THREAD_LOAD_LOADED: fetching[path] = ResourceLoader.load_threaded_get(path)
 return busy
static func stock(meshes):
 for k in meshes: library[k] = meshes[k]
 if not library.has("Torii"):
  var scene = load("res://art/courtset.glb").instantiate()
  for m in scene.get_children(): if m is MeshInstance3D: library[str(m.name)] = m.mesh
  scene.free()
 if stage_mat == null:
  stage_mat = ShaderMaterial.new()
  stage_mat.shader = load("res://art/works.gdshader")
  stage_mat.set_shader_parameter("lone", 1.0)
  stage_mat.set_shader_parameter("breeze", 1.0)

## Every surface of a figure names its material: "Skin|texture", "Eye|colour", "Hair|style", or a plain cloth kind.
static var wardrobe = {}
const KINDS = {"cloth": 0, "metal": 1, "leather": 2, "fur": 3, "hair": 3, "hairball": 3, "felt": 0, "feather": 4, "gem": 5, "bone": 2, "mail": 6, "lace": 7}
func clothe(actor):
 var above = Color(LIGHTS[key][2] if p else "a8c4e8").lerp(Color(LIGHTS[key][1] if p else "e8d0b0"), 0.25).lerp(Color("b9c6d8"), 0.5)
 var below = Color(SETS[key].land[2] if SETS.has(key) else "8a6a4a").darkened(0.2)
 for m in actor.find_children("*", "MeshInstance3D", true, false):
  m.material_override = null
  for i in m.mesh.get_surface_count():
   var name = m.mesh.surface_get_material(i).resource_name
   var mat = garment(name, above, below)
   m.set_surface_override_material(i, mat)

func garment(name, above, below):
 var bits = name.split("|")
 if not wardrobe.has(name):
  var mat = ShaderMaterial.new()
  match bits[0]:
   "Skin":
    mat.shader = load("res://art/skin.gdshader")
    mat.set_shader_parameter("tex", load("res://art/court/tex/%s.jpg" % bits[1]))
   "Hair", "Lash":
    mat.shader = load("res://art/hair.gdshader")
    mat.set_shader_parameter("tex", load("res://art/court/tex/%s.png" % bits[1]))
    mat.set_shader_parameter("cut", 0.42 if bits[0] == "Hair" else 0.3)
    mat.set_shader_parameter("lash", float(bits[0] == "Lash"))
   "Eye", "Teeth":
    mat = StandardMaterial3D.new()
    if bits[0] == "Eye":
     mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
     mat.alpha_scissor_threshold = 0.5
    mat.albedo_texture = load("res://art/court/tex/%s" % ("teeth.jpg" if bits[0] == "Teeth" else "eye_" + bits[1] + ".png"))
    mat.roughness = 0.07 if bits[0] == "Eye" else 0.4
    mat.metallic_specular = 0.75
   _:
    mat.shader = load("res://art/figure.gdshader")
    mat.set_shader_parameter("kind", KINDS.get(bits[0], 0))
  wardrobe[name] = mat
 var out = wardrobe[name]
 if out is ShaderMaterial and not bits[0] in ["Hair", "Lash"]:
  out.set_shader_parameter("above", above)
  out.set_shader_parameter("below", below)
 return out

func model(b, k, x, y, z, size, yaw):
 if not library.has(k): return
 var n = MeshInstance3D.new()
 n.mesh = library[k]
 n.material_override = stage_mat
 n.position = Vector3(x, y, z)
 n.rotation.y = yaw
 n.scale = Vector3.ONE * size
 b.add_child(n)
 return n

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
 "Augustus": ["3a66a8", "f3cf9a", "9cc4ff"], "Ashoka": ["35589a", "ffb870", "ffd9a0"], "Genghis": ["2c5fae", "cfe0ee", "a8d4ff"], "Elizabeth": ["3c5a7c", "e9c9a0", "a5c8ea"], "Shaka": ["3b5fa0", "ffb466", "ffd08a"], "Napoleon": ["46607f", "e0c3a4", "b5cdea"],
 "Pakal": ["02040d", "1b2440", "7fa6ff"],
 "Warden": ["4a6488", "cdd6dc", "bcd4ee"], "Envoy": ["3f74a8", "efd2a4", "a8d0ee"]}
func light_stage(room, env, sky, sun, rim, lamp, motes):
 var palette = LIGHTS[key]
 sky.sky_top_color = Color(palette[0])
 sky.sky_horizon_color = Color(palette[1])
 sky.sky_curve = 0.32
 sky.sky_energy_multiplier = 1.4
 sky.ground_horizon_color = Color(palette[1])
 sky.ground_bottom_color = Color(palette[1]).darkened(0.4)
 sky.sun_angle_max = 1.0
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color(palette[2]).lerp(Color("b4c2d6"), 0.55)
 env.ambient_light_energy = 0.42
 env.fog_density = 0.0045
 env.fog_light_color = Color(palette[1])
 env.fog_sky_affect = 0.12
 sun.light_color = Color(palette[1]).lerp(Color.WHITE, 0.72)
 sun.light_energy = 0.7
 rim.light_color = Color(palette[2])
 rim.light_energy = 0.9
 var side = 1.0 if p[0] < 0 else -1.0
 lamp.look_at_from_position(Vector3(side * 1.48, 2.36, 1.66), Vector3(0, 1.72, 0))
 lamp.spot_angle = 21.0
 lamp.spot_range = 4.0
 lamp.light_color = Color(palette[1]).lerp(Color.WHITE, 0.86)
 lamp.light_energy = 0.72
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
