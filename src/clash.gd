extends Node3D
## How every kind of unit fights on the map. Each has a way of moving and something it lets fly, and its own rhythm.
var g

## Way of moving, what flies, how many of them, and how long the fight takes.
const STYLE = {
"Composite bowmen": ["rank", "arrow", 10, 1.8], "Mounted archers": ["circle", "arrow", 7, 1.8], "Greatswordsmen": ["whirl", "", 0, 1.9], "Cuirassiers": ["gallop", "", 0, 1.5], "Armored car": ["roll", "shell", 3, 1.6], "Mounted scouts": ["gallop", "", 0, 1.4], "Motorized scouts": ["roll", "shot", 10, 1.5], "Field cannon": ["recoil", "ball", 3, 1.7],
"Bireme": ["ram", "arrow", 6, 1.7], "Trireme": ["ram", "", 0, 1.5], "Quinquereme": ["ram", "stone", 4, 1.9], "Caravel": ["broad", "ball", 3, 1.9], "Heavy cruiser": ["recoil", "rocket", 10, 2.2], "Hydrofoil corvette": ["ram", "shot", 14, 1.5], "Phase cutter": ["ram", "plasma", 8, 1.5],
"Nuclear submarine": ["creep", "torpedo", 4, 2.0], "Abyss hunter": ["creep", "torpedo", 6, 1.8], "Aircraft carrier": ["recoil", "rocket", 6, 2.2], "Supercarrier": ["recoil", "rocket", 9, 2.2], "Swarm carrier": ["recoil", "laser", 14, 2.1], "Grav carrier": ["recoil", "laser", 12, 2.1], "Phase carrier": ["recoil", "plasma", 12, 2.2],
"Orbital rangers": ["creep", "rail", 3, 1.7], "Star marines": ["leap", "laser", 10, 1.6], "Graviton lancers": ["wall", "plasma", 5, 1.8], "Photon riflemen": ["kneel", "laser", 10, 1.8], "Grav skimmers": ["circle", "laser", 9, 1.4], "Fusion walker": ["crush", "plasma", 5, 2.0], "Antimatter mortar": ["recoil", "plasma", 3, 2.4], "Star rangers": ["creep", "laser", 4, 1.7], "Grav cutter": ["ram", "laser", 8, 1.6], "Fusion dreadnought": ["recoil", "plasma", 9, 2.3], "Star fighter": ["swirl", "laser", 9, 1.6], "Antimatter bomber": ["swirl", "plasma", 4, 1.9], "Void legion": ["wedge", "laser", 12, 1.6], "Singularity lancers": ["wall", "plasma", 6, 1.8], "Quasar gunners": ["kneel", "plasma", 7, 1.9], "Phase riders": ["circle", "plasma", 7, 1.4], "Titan": ["crush", "plasma", 6, 2.2], "Worldbreaker": ["recoil", "plasma", 2, 2.6], "Quantum scouts": ["creep", "plasma", 3, 1.7], "Phase submersible": ["creep", "plasma", 5, 1.8], "Leviathan": ["ram", "plasma", 10, 2.4], "Phase fighter": ["swirl", "plasma", 6, 1.5], "Eclipse bomber": ["swirl", "plasma", 5, 2.0],
"Hunter-gatherer": ["skirmish", "spear", 3, 1.5], "Spear thrower": ["skirmish", "dart", 5, 1.6], "Stone warrior": ["rush", "", 0, 1.4], "Scout": ["creep", "", 0, 1.3],
"Archers": ["rank", "arrow", 8, 1.7], "Ta-Seti archers": ["rank", "arrow", 12, 1.7], "Warak'aq": ["skirmish", "arrow", 7, 1.6], "Druid": ["whirl", "flame", 3, 1.9], 
"Spearmen": ["wall", "", 0, 1.7], "Medjay": ["wedge", "", 0, 1.4], "Immortals": ["wall", "arrow", 5, 1.9], "Sparabara": ["wall", "arrow", 7, 2.0],
 "Argive hoplite": ["wall", "", 0, 1.6], "Spartiate": ["wall", "", 0, 1.3], "Terracotta guard": ["wall", "bolt", 4, 2.0],
"Axemen": ["rush", "", 0, 1.5], "Line infantry": ["rush", "shot", 6, 1.6], "Pike and shot": ["wall", "shot", 5, 2.0], "Swordsmen": ["rush", "", 0, 1.5], "Legion": ["wall", "spear", 6, 1.8], "Legio X Equestris": ["wedge", "spear", 5, 1.6], "Praetorian": ["wall", "", 0, 1.5], "Gibborim": ["rush", "", 0, 1.7], "Redum": ["wedge", "", 0, 1.8], "Nim warrior": ["creep", "", 0, 1.6], "Kasir guard": ["wedge", "", 0, 1.5],
"Samurai": ["whirl", "", 0, 1.3], "Sōhei": ["whirl", "", 0, 1.6], "Eagle warrior": ["leap", "", 0, 1.5], "Holkan": ["leap", "dart", 3, 1.6], "Impi": ["rush", "", 0, 1.1], "Toa": ["leap", "", 0, 1.8], "Mohawk warrior": ["creep", "", 0, 1.5], "Zealot": ["rush", "", 0, 1.2], "Warrior monk": ["whirl", "", 0, 1.8],
"Huscarl": ["whirl", "", 0, 1.7], "Khevsur": ["rush", "", 0, 1.6], "Nihang": ["whirl", "", 0, 1.2], "Sarawit": ["wall", "", 0, 1.55], "Pikemen": ["wall", "", 0, 2.2],
"Crossbowmen": ["kneel", "bolt", 6, 1.8], "Explorer": ["kneel", "shot", 3, 1.6], "Musketeers": ["rank", "shot", 8, 2.0], "Janissary": ["rank", "shot", 10, 1.8], "Saadi arquebusier": ["rank", "ball", 7, 1.9], "Imbangala": ["creep", "shot", 4, 1.5],
"Potsdam Giants": ["rank", "shot", 6, 2.3], "Continental": ["kneel", "shot", 7, 1.7], "Grenzer": ["skirmish", "shot", 7, 1.7], "Gurkha": ["creep", "shot", 5, 1.4], "Riflemen": ["kneel", "shot", 9, 1.6], "Iron Brigade": ["rank", "shot", 12, 1.7], "Colorado": ["rush", "shot", 7, 1.5], "Old Guard": ["wall", "shot", 9, 2.0], 
"Ranger": ["creep", "shot", 6, 1.7], "Infantry": ["skirmish", "shot", 14, 1.5], "Machine gun crew": ["kneel", "shot", 26, 1.9], "Missile team": ["kneel", "rocket", 3, 1.9], "Railgun team": ["kneel", "rail", 4, 1.9], "Mech infantry": ["roll", "shot", 20, 1.7], "Powered infantry": ["leap", "shot", 14, 1.7], "Plasma lancers": ["leap", "plasma", 6, 1.8],
"Chariot": ["circle", "arrow", 5, 1.9], "Khepesh chariot": ["circle", "arrow", 8, 1.7], "War cart": ["gallop", "spear", 4, 1.7], "Carbantos": ["circle", "spear", 5, 1.8], "Horsemen": ["gallop", "", 0, 1.5], "Companion": ["wedge", "", 0, 1.3], "Comanche rider": ["circle", "arrow", 6, 1.5], 
"Horse Archer": ["circle", "arrow", 7, 1.8], "Keshig": ["circle", "arrow", 9, 1.6], "Camel archer": ["circle", "arrow", 6, 2.1], "Hun raider": ["circle", "arrow", 10, 1.4], "Íjász": ["circle", "arrow", 8, 1.9], "Bucellarii": ["circle", "arrow", 6, 1.7], "Ashvapati": ["circle", "arrow", 5, 2.0], "Mounted crossbowmen": ["circle", "bolt", 5, 2.0],
"Mandekalu": ["gallop", "", 0, 1.6], "Songhai lancer": ["gallop", "spear", 4, 1.6], "Cataphract": ["gallop", "", 0, 2.0], "Knights": ["gallop", "", 0, 1.7], "Knight Templar": ["wedge", "", 0, 1.5], "Hospitaller": ["wedge", "", 0, 1.8], "Paladin": ["gallop", "", 0, 1.9], "Norman knight": ["gallop", "", 0, 1.45], "Loricatus": ["gallop", "", 0, 1.8], "Qauchin": ["circle", "", 0, 1.6], "Ghulam": ["gallop", "", 0, 1.55], "Mamluk": ["circle", "", 0, 1.4], "Mansabdar": ["gallop", "", 0, 1.65], "Ghazi": ["gallop", "", 0, 1.35],
"Conquistador": ["gallop", "shot", 3, 1.5], "Winged hussar": ["wedge", "", 0, 1.2], "Hakkapeliitta": ["gallop", "shot", 4, 1.4], "Llanero": ["circle", "spear", 3, 1.5], "Cossack": ["circle", "shot", 4, 1.6], "Dragoons": ["gallop", "shot", 5, 1.6], "Dragão": ["skirmish", "shot", 5, 1.6], "Hoverbikes": ["circle", "laser", 8, 1.4],
"War elephant": ["crush", "", 0, 2.1], "Chang suek": ["crush", "spear", 3, 1.9], "Ballista elephant": ["crush", "bolt", 3, 2.3], "Battering ram": ["ram", "", 0, 2.0], "Siege tower": ["ram", "arrow", 6, 2.4],
"Catapult": ["recoil", "stone", 2, 2.2], "Trebuchet": ["recoil", "stone", 1, 2.6], "Hwacha": ["recoil", "rocket", 14, 2.0], "Cannon": ["recoil", "ball", 3, 1.9], "Artillery": ["recoil", "shell", 3, 2.0], "Anti-tank gun": ["recoil", "shell", 2, 1.4], "Rocket artillery": ["recoil", "rocket", 10, 1.9], "Plasma artillery": ["recoil", "plasma", 4, 2.2], "Mobile air defense": ["roll", "shot", 22, 1.6],
"Tank": ["roll", "shell", 3, 1.8], "Battle tank": ["roll", "shell", 4, 1.6], "Nanite tank": ["roll", "laser", 7, 1.7], "Helicopter": ["swirl", "rocket", 6, 1.8], "Recon drones": ["swirl", "shot", 8, 1.5],
"Wa'a": ["ram", "stone", 3, 1.7], "Galley": ["ram", "arrow", 5, 1.8], "Paralos": ["ram", "", 0, 1.5], "Longship": ["ram", "", 0, 1.35], "Sangara": ["ram", "spear", 6, 1.7], "Jong": ["broad", "ball", 5, 2.2], "Caravela redonda": ["broad", "ball", 3, 1.9], "Carrack": ["broad", "ball", 4, 2.0], "Galleon": ["broad", "ball", 7, 2.1], "Watergeus": ["broad", "ball", 5, 1.5],
"Frigate": ["broad", "ball", 6, 1.7], "Ship of the line": ["broad", "ball", 14, 2.3], "Ironclad": ["roll", "shell", 4, 2.0], "Destroyer": ["roll", "shell", 7, 1.7], "Battleship": ["recoil", "shell", 9, 2.3], "Submarine": ["creep", "torpedo", 3, 2.1], "Hunter submersible": ["creep", "torpedo", 5, 1.7], "Arsenal ship": ["recoil", "rocket", 16, 2.1]}

static func row(sim, kind):
 if STYLE.has(kind): return STYLE[kind]
 var u = sim.UNITS.get(kind, null)
 return ["rush", "", 0, 1.5] if u == null or u[3] <= 1 else ["rank", "arrow", 5, 1.7]

## How far toward the foe the company as a whole has come, from 0 to 1.
static func lead(m, f):
 match m:
  "rush", "whirl", "wedge": return 0.74 * smoothstep(0.0, 0.28, f)
  "leap": return 0.76 * smoothstep(0.05, 0.3, f)
  "creep": return 0.3 * smoothstep(0.0, 0.32, f) + 0.44 * smoothstep(0.34, 0.44, f)
  "wall": return 0.74 * (floorf(minf(f / 0.4, 1.0) * 6.0) + smoothstep(0.0, 0.6, fmod(minf(f / 0.4, 0.999) * 6.0, 1.0))) / 7.0 + 0.06 * smoothstep(0.4, 0.5, f)
  "gallop": return 0.95 * smoothstep(0.0, 0.34, f)
  "crush": return 0.72 * smoothstep(0.0, 0.4, f)
  "ram": return 0.7 * smoothstep(0.0, 0.3, f) * (1.0 - 0.35 * smoothstep(0.36, 0.46, f)) + 0.25 * smoothstep(0.48, 0.56, f)
  "roll": return 0.24 * smoothstep(0.0, 0.3, f)
  "skirmish": return 0.32 * smoothstep(0.0, 0.22, f) * (1.0 - smoothstep(0.42, 0.62, f))
  "circle": return 0.42 * smoothstep(0.0, 0.25, f)
  "swirl": return 0.5 * smoothstep(0.0, 0.3, f)
 return 0.0

## What one figure does besides: forward, sideways, up (in tile widths), pitch and yaw. `beat` is the unit's own rhythm.
static func pose(m, f, n, beat):
 var on = smoothstep(0.24, 0.32, f) * (1.0 - smoothstep(0.62, 0.72, f))
 var swing = sin(f * TAU * beat + n * 1.9)
 var hit = maxf(0.0, swing)
 match m:
  "rush": return [0.03 * swing * on, 0.012 * sin(n * 2.1 + f * 20.0) * on, 0.008 * absf(swing), 0.5 * hit * on, 0.25 * swing * on]
  "whirl": return [0.03 * swing * on, 0.03 * cos(f * TAU * beat + n) * on, 0.018 * hit * on, 0.2 * on, TAU * smoothstep(0.3, 0.62, f) * (2.0 if n % 2 else 1.0)]
  "wedge": return [(0.09 - 0.05 * (n % 4)) * smoothstep(0.05, 0.3, f) * (1.0 - smoothstep(0.6, 0.8, f)), 0.0, 0.006 * absf(swing), 0.4 * hit * on, 0.0]
  "wall": return [0.026 * maxf(0.0, sin(f * TAU * beat)) * on, 0.0, 0.0, 0.22 * maxf(0.0, sin(f * TAU * beat)) * on, 0.0]
  "leap": return [0.0, 0.02 * swing * on, 0.14 * sin(PI * clampf((f - 0.03 * (n % 4)) / 0.3, 0.0, 1.0)) + 0.03 * hit * on, 0.5 * hit * on, 0.3 * swing * on]
  "creep": return [-0.05 * (n % 3) * smoothstep(0.05, 0.3, f) * (1.0 - smoothstep(0.34, 0.44, f)), 0.05 * (n % 3 - 1) * on, 0.0, 0.5 * smoothstep(0.0, 0.1, f) * (1.0 - smoothstep(0.34, 0.4, f)) + 0.5 * hit * on, 0.0]
  "gallop": return [0.05 * sin(n * 2.4) * on, 0.03 * sin(f * 14.0 + n) * on, 0.012 * absf(swing), -0.35 * sin(PI * clampf((f - 0.3) / 0.14, 0.0, 1.0)) + 0.12 * hit, 0.0]
  "circle":
   var a = TAU * (f * 2.0 + n / 5.0)
   var turn = smoothstep(0.05, 0.25, f) * (1.0 - smoothstep(0.7, 0.92, f))
   return [0.12 * cos(a) * turn, 0.17 * sin(a) * turn, 0.008 * absf(swing), 0.0, (a + PI * 0.5) * 0.5 * turn]
  "crush": return [0.0, 0.0, 0.03 * hit * on, -0.42 * hit * on + 0.2 * maxf(0.0, -swing) * on, 0.1 * swing * on]
  "ram": return [0.0, 0.0, 0.0, 0.07 * swing * on, 0.06 * swing * on]
  "rank":
   # One row fires while the other loads.
   var shot = exp(-pow((f - (0.22 if n % 2 else 0.42)) / 0.05, 2.0))
   return [-0.025 * shot, 0.0, 0.0, -0.22 * shot, 0.0]
  "kneel":
   var shot = exp(-pow((f - 0.24 - 0.045 * (n % 6)) / 0.03, 2.0))
   return [-0.016 * shot, 0.0, -0.012 * smoothstep(0.02, 0.14, f) * (1.0 - smoothstep(0.7, 0.85, f)), -0.13 * shot, 0.0]
  "skirmish": return [0.03 * sin(n * 2.7), 0.02 * swing * smoothstep(0.0, 0.1, f), 0.01 * absf(swing), 0.45 * exp(-pow((f - 0.3 - 0.02 * n) / 0.05, 2.0)), 0.0]
  "recoil":
   var shot = 0.0
   for k in int(clampf(beat * 0.5, 1.0, 4.0)): shot += maxf(0.0, 1.0 - absf(f - 0.24 - 0.13 * k - 0.05 * (n % 3)) / 0.06)
   return [-0.05 * shot, 0.0, 0.0, -0.16 * shot, 0.0]
  "roll":
   var shot = maxf(0.0, sin(f * TAU * beat * 0.5 + n)) * on
   return [-0.03 * shot, 0.02 * sin(f * 9.0 + n * 2.0) * on, 0.0, -0.08 * shot, 0.08 * sin(f * 9.0 + n * 2.0) * on]
  "broad":
   # They come about, give the foe the whole side of the ship, and roll with every gun.
   var round_ = smoothstep(0.0, 0.22, f) * (1.0 - smoothstep(0.75, 1.0, f))
   return [-0.03 * on * hit, 0.12 * sin(f * PI) * round_, 0.0, 0.0, PI * 0.5 * round_]
  "swirl": return [0.1 * sin(f * TAU * 1.5 + n * 2.0) * sin(f * PI), 0.13 * cos(f * TAU * 1.5 + n * 2.0) * sin(f * PI), 0.04 * swing * on, 0.3 * sin(f * PI), 0.4 * sin(f * TAU * 1.5 + n)]
 return [0.0, 0.0, 0.0, 0.0, 0.0]

## How far through a single blow or shot of its own a jointed figure is, from 0 to 1, or below 0 between them.
## A blow lands at about half way and a shot leaves at a third.
static func blow(m, f, n, beat, shots):
 match m:
  "rank": return (f - (0.08 if n % 2 else 0.28)) / 0.42
  "kneel": return (f - 0.1 - 0.045 * (n % 6)) / 0.42
  "skirmish": return (f - 0.12 - 0.02 * n) / 0.42
  "circle", "swirl":
   var q = (f - 0.16 - 0.05 * (n % 5)) / 0.28
   return fmod(q, 1.0) if q >= 0.0 and q < 2.0 else -1.0
  "recoil", "roll", "broad":
   var q = (f - 0.16 - 0.05 * (n % 3)) / 0.26
   return fmod(q, 1.0) if q >= 0.0 and q < 2.0 else -1.0
  "gallop": return (f - 0.2 - 0.02 * (n % 4)) / 0.34
  "wall": return fmod((f - 0.36) / 0.17, 1.0) if f > 0.36 and f < 0.7 else -1.0
 # Everyone else lays about, two or three times, never all at once.
 var q = (f - 0.2 - 0.015 * (n % 5)) / (0.26 if beat < 4.5 else 0.18)
 return fmod(q, 1.0) if q >= 0.0 and f < 0.72 else -1.0

static func beat(kind): return 3.0 + (absi(hash(kind)) % 40) * 0.075

## Length, thickness, colour, height of the arc, whether it glows, and the size of what it leaves where it lands.
const SHOTS = {"spear": [0.11, 0.006, "8a6338", 0.22, false, 0.03], "dart": [0.085, 0.005, "a87b48", 0.17, false, 0.025], "arrow": [0.07, 0.004, "c9ab7a", 0.32, false, 0.02], "bolt": [0.05, 0.006, "7a6a55", 0.1, false, 0.03], "flame": [0.03, 0.024, "ff8a2a", 0.28, true, 0.11],
"stone": [0.035, 0.035, "8b8579", 0.55, false, 0.1], "ball": [0.02, 0.02, "2a2a2c", 0.14, false, 0.08], "shot": [0.05, 0.004, "ffe08a", 0.02, true, 0.02], "shell": [0.03, 0.014, "ffc070", 0.4, true, 0.16], "rocket": [0.07, 0.01, "ffb060", 0.3, true, 0.14], "torpedo": [0.09, 0.016, "d8f0f4", -0.02, false, 0.16],
"laser": [0.3, 0.006, "66f0ff", 0.0, true, 0.06], "rail": [0.42, 0.005, "b8d4ff", 0.0, true, 0.1], "plasma": [0.05, 0.03, "c07bff", 0.08, true, 0.13]}

var live = []
var forms = {}
func form(k):
 if forms.has(k): return forms[k]
 var s = SHOTS[k]
 var mesh = SphereMesh.new()
 mesh.radius = 0.5
 mesh.height = 1.0
 mesh.radial_segments = 8
 mesh.rings = 4
 var mat = StandardMaterial3D.new()
 mat.albedo_color = Color(s[2])
 if s[4]:
  mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.albedo_color = Color(s[2]).lightened(0.25)
 mesh.material = mat
 forms[k] = mesh
 return mesh

## A soft cloud, its edge uneven, drawn once and used for every flash, puff and burst of dust.
var cloud_tex
func cloud():
 if cloud_tex: return cloud_tex
 var noise = FastNoiseLite.new()
 noise.seed = 7
 noise.frequency = 0.07
 var im = Image.create(64, 64, false, Image.FORMAT_RGBA8)
 for y in 64:
  for x in 64:
   var d = Vector2(x - 31.5, y - 31.5).length() / 31.5
   var q = noise.get_noise_2d(x, y)
   im.set_pixel(x, y, Color(0.86 + 0.28 * q, 0.86 + 0.28 * q, 0.86 + 0.28 * q, clampf(smoothstep(1.0, 0.25, d + 0.45 * q) * 0.95, 0.0, 1.0)))
 cloud_tex = ImageTexture.create_from_image(im)
 return cloud_tex

var puffs = 0
## A cloud that swells, drifts and thins out. A glowing one is a flash and is gone at once.
func puff(at, size, tone, long, glow = false, drift = Vector3.ZERO):
 if puffs > 60: return
 puffs += 1
 var m = MeshInstance3D.new()
 var mat = StandardMaterial3D.new()
 mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if glow else BaseMaterial3D.BLEND_MODE_MIX
 mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
 mat.billboard_keep_scale = true
 mat.albedo_texture = cloud()
 mat.albedo_color = Color(tone if glow else tone * (1.0 - 0.75 * g.night), 0.9 if glow else 0.85)
 var mesh = QuadMesh.new()
 mesh.material = mat
 m.mesh = mesh
 m.cast_shadow = 0
 add_child(m)
 m.position = at
 m.scale = Vector3.ONE * size * (0.7 if glow else 0.3)
 var tw = m.create_tween().set_parallel()
 tw.tween_property(m, "scale", Vector3.ONE * size * (1.0 if glow else 1.5), long).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
 tw.tween_property(m, "position", at + drift, long).set_ease(Tween.EASE_OUT)
 tw.tween_property(mat, "albedo_color:a", 0.0, long).set_ease(Tween.EASE_IN)
 tw.chain().tween_callback(func(): puffs -= 1; m.queue_free())

## Where something flies off or lands: a flash for what burns, and smoke or dust after it.
func spark(at, size, tone, fire = true):
 var up = at.normalized()
 if fire: puff(at, size * 1.3, Color(tone).lightened(0.2), 0.14, true)
 var gray = Color("e4dfd4") if fire else Color(tone)
 puff(at, size * 1.5, gray, 0.9, false, up * size * 0.7)
 if size > 0.08 * g.scape.width():
  var side = up.cross(Vector3.UP).normalized()
  for q in [-1.0, 1.0]: puff(at + side * q * size * 0.3, size * 1.1, gray.darkened(0.15), 1.15, false, (up * 0.5 + side * q * 0.4) * size)

func stand_at(id): return g.troops.post(id).normalized() * g.place(id).length()

## Everything a company lets fly at a tile. `landed` is called with the first hit.
func shoot(from, to, kind, landed = Callable()):
 var s = row(g.sim, kind)
 var k = s[1] if s[1] else ("arrow" if g.sim.UNITS.has(kind) and g.sim.UNITS[kind][3] > 1 else "")
 if k == "" or not g.motion or g.quick_fight:
  if landed.is_valid(): landed.call()
  return
 var a = stand_at(from)
 var b = stand_at(to)
 var wide = g.scape.width()
 var spec = SHOTS[k]
 var reach = a.distance_to(b)
 var speed = 0.24 if spec[4] and spec[3] < 0.1 else 0.55
 for n in maxi(1, s[2]):
  var body = MeshInstance3D.new()
  body.mesh = form(k)
  body.cast_shadow = 0
  body.visible = false
  add_child(body)
  var pose_ = g.pose(a.normalized())
  var stray = pose_.x * randf_range(-0.16, 0.16) * wide + pose_.z * randf_range(-0.1, 0.1) * wide
  var over = a.normalized() * 0.11 * wide
  live.append({"kind": k, "body": body, "a": a + stray + over, "from": from, "n": n, "style": s[0], "b": b + stray * 0.9 + b.normalized() * 0.05 * wide, "t": -s[3] * (0.2 + 0.42 * n / maxi(1, s[2])), "time": speed + reach / (g.w.spacing * g.R) * speed * 0.35, "spec": spec, "high": spec[3] * reach, "landed": landed if n == 0 else Callable()})

func _process(delta):
 var wide = g.scape.width() if live else 0.0
 for e in live.duplicate():
  var before = e.t
  e.t += delta
  if e.t < 0.0: continue
  var s = e.spec
  if before < 0.0:
   # The figures have moved since: the shot leaves from where they are now.
   var now = g.troops.muzzle(e.from, e.n, e.style, e.b - e.a)
   if now != null: e.a = now
   e.body.visible = true
   if s[4] or e.kind == "ball": spark(e.a, (0.1 if e.kind == "ball" else 0.075 if e.kind in ["shot", "laser", "rail"] else 0.08) * wide, Color("ffd27a") if e.kind in ["ball", "shot", "shell", "rocket"] else Color(s[2]), e.kind != "stone")
  var f = minf(1.0, e.t / e.time)
  var place = func(q): return e.a.lerp(e.b, q) + e.a.normalized() * e.high * 4.0 * q * (1.0 - q)
  var at = place.call(f)
  var dir = (place.call(minf(1.0, f + 0.03)) - place.call(maxf(0.0, f - 0.03))).normalized()
  var up = at.normalized()
  if absf(up.dot(dir)) > 0.98: up = up.cross(Vector3.RIGHT).normalized()
  var side = up.cross(dir).normalized()
  e.body.transform = Transform3D(Basis(side, dir.cross(side), dir).scaled_local(Vector3(s[1], s[1], s[0]) * 0.72 * wide), at)
  if f < 1.0: continue
  spark(e.b, s[5] * wide, Color(s[2]) if s[4] else Color("b9a78a"), s[4])
  if e.landed.is_valid(): e.landed.call()
  e.body.queue_free()
  live.erase(e)

## A company fights: it moves in its own way, and whatever it throws or fires flies.
func fight(uid, from, to, kind, landed = Callable()):
 g.troops.fight(uid, from, to, kind)
 var s = row(g.sim, kind)
 if s[1]: shoot(from, to, kind, landed)
 elif landed.is_valid():
  if g.motion and not g.quick_fight and is_inside_tree(): get_tree().create_timer(s[3] * 0.32).timeout.connect(landed)
  else: landed.call()
