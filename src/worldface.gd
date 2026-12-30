extends RefCounted
## One face for every world. The ground that is walked on and the ball on the map of the star system both come from here:
## the same planet, grown from the same name, in the same colours, with whatever has been done to it since.
const TYPES = {"Giant": ["gas", 0.0], "Ember": ["ember", 0.0], "Veil": ["ember", 0.95], "Rust": ["rust", 0.08], "Moon": ["moon", 0.0], "Glacier": ["ice", 0.3], "Rime": ["ice", 0.2], "Wanderer": ["ice", 0.0]}
## The air of the worlds of our own system, as a colour and how thick it is.
const AIR = {"Veil": Color(0.98, 0.86, 0.6, 0.9), "Home": Color(0.4, 0.66, 1.0, 1.0), "Rust": Color(0.95, 0.68, 0.5, 0.3), "Titanus": Color(0.95, 0.82, 0.66, 0.35), "Ochre": Color(0.98, 0.9, 0.68, 0.35), "Glacier": Color(0.66, 0.95, 1.0, 0.6), "Rime": Color(0.4, 0.6, 1.0, 0.7)}
## The picture a world without a kind of its own is painted from.
const SKIN = {"Ember": "ember", "Veil": "veil", "Rust": "rust", "Titanus": "titanus", "Ochre": "ochre", "Glacier": "glacier", "Rime": "rime", "Wanderer": "wanderer", "Moon": "moon", "Comet Ilar": "wanderer"}

## Moons that carry no skin of their own take one by their place in the row round their world.
static func skin(system, name):
 var b = system.find(name)
 if b and b.has("skin"): return b.skin
 var host = system.parent_of(name)
 var order = 0
 if host and not host.get("home", false): for j in host.moons.size(): if host.moons[j].name == name: order = j + 1
 return SKIN.get(system.base(name), ["moon", "icemoon", "sulfur"][order % 3] if host else "ember")

## The colours of a lifeless world, each leaning a little to one of its own.
static func tones(b):
 var r = RandomNumberGenerator.new()
 r.seed = hash([b.name, "skin"])
 var lean = r.randf_range(-0.035, 0.035)
 return b.sort[2].map(func(c): return Color.from_hsv(fposmod(Color(c).h + lean, 1.0), clampf(Color(c).s * r.randf_range(0.85, 1.15), 0.0, 1.0), Color(c).v))

## The clouds of a giant from dark to bright: those of its kind, or read from the picture its ball wears.
static var decks = {}
static func deck(system, name):
 var b = system.find(name)
 if b.has("sort"): return tones(b)
 var k = skin(system, name)
 if not decks.has(k):
  var img = load("res://art/space/%s.webp" % k).get_image()
  if img.is_compressed(): img.decompress()
  img.resize(8, 32, Image.INTERPOLATE_LANCZOS)
  var rows = []
  for y in range(4, 28):
   var sum = Color(0, 0, 0)
   for x in 8: sum += img.get_pixel(x, y) / 8.0
   rows.append(Color(sum, 1.0))
  rows.sort_custom(func(p, q): return p.get_luminance() < q.get_luminance())
  decks[k] = [rows[2], rows[12], rows[21]]
 var tint = b.get("tint", Color.WHITE)
 return decks[k].map(func(c): return c * tint)

## The planet under a name, ready to be walked on, with what the maps need to know of it.
static func make(sim, name):
 var system = sim.sky_of(name)
 var b = system.find(name)
 var host = system.parent_of(name)
 var n = sim.nature_of(sim.p, name)
 var alive = not n.is_empty()
 var made = sim.made(sim.p, name)
 # Our own worlds are sown from home. Everywhere else life is of its own kind.
 var strange = alive and (not system.own or n.get("sterile", false))
 var base = system.base(name)
 var look = skin(system, name)
 var key = base if TYPES.has(base) and not b.has("skin") else {"ember": "Ember", "sulfur": "Ember", "veil": "Veil", "rust": "Rust", "moon": "Moon"}.get(look, "Wanderer")
 # A gas or ice giant opens as a deck of banded cloud, where cities float.
 var giant = sim.Realms.kind(sim, "planetary", name) in ["Gas giant", "Ice giant"]
 if giant:
  key = "Giant"
  alive = false
  strange = false
 var spec = TYPES[key]
 # A lifeless world of another star has ground of its own kind.
 var odd = b.has("sort") and not alive and not giant and sim.Starkinds.LANDS.has(b.sort[1])
 if odd: spec = sim.Starkinds.LANDS[b.sort[1]]
 var planet = sim.Planet.new()
 var w = sim.Aliens.wild(sim, name) if strange else {}
 var plan = {"land": 1.0, "type": spec[0], "clouds": maxf(spec[1], 0.2 * made.Air), "plates": 8, "terra": 0}
 # A giant is all cloud: its deck rises and falls in zones, belts and storms, under a thick bright air.
 # Nothing grows or lies about on it.
 if giant: plan.sterile = true
 if alive:
  plan = {"land": n.land, "heat": n.get("heat", 0.0), "sterile": n.get("sterile", false), "clouds": sim.Aliens.AIRS[w.sky][1] if w else 0.5, "plates": 6 + abs(hash(name)) % 8, "wonders": false, "minors": 0, "seats": 1}
  plan.merge(n.opts)
  for c in n.climes:
   plan.heat = plan.get("heat", 0.0) + sim.StarSystem.CLIMES[c][0] / n.climes.size()
   plan.wet = plan.get("wet", 0.0) + sim.StarSystem.CLIMES[c][1] / n.climes.size()
 plan.freq = sim.world_grid(name)
 planet.generate(abs(hash(name)) % 999999 + 1, plan)
 if alive: planet.reign(n.climes)
 if n.get("ring", false) and made.Life == "": ringed(planet, sim.Starkinds.turning(b).from)
 sim.patch_world(sim.p, name, planet)
 var air = Color(0.4, 0.66, 1.0, 1.0) if alive else AIR.get(base, Color(0, 0, 0, 0))
 if strange:
  air = Color(w.air, 1.0)
  if n.get("sterile", false):
   # Bare ground keeps the colour the world always had.
   var rock = {"ember": Color("6b4a35"), "sulfur": Color("a08a3c"), "veil": Color("a87c48"), "rust": Color("a4522f"), "moon": Color("8b8984")}.get(look, Color("9aa4ad"))
   for key_ in ["leaf", "leaf2", "sand", "rock", "bark"]: w[key_] = rock
  var bios = {}
  for t in planet.tiles: bios[t.bio] = true
  planet.palette = sim.Aliens.palette(w, bios.keys() + ["Grassland", "Mountains", "Volcano"])
  if not n.get("sterile", false):
   planet.marvels = sim.Marvels.settle(sim, name, planet)
   planet.wild = w
  # What people have planted keeps its own green on ground that is still bare.
  var sown = {}
  for e in sim.Terraform.patches(sim, name).values(): if e.has("life"): for k in planet.REIGN[e.life]: sown[k] = true
  if n.get("sterile", false): for k in bios:
   if sown.has(k): planet.palette[k] = sim.Planet.new().color({"bio": k, "kind": "Plains", "water": false, "improvement": "", "res": ""})
   else: planet.palette[k] = w.rock.lightened(0.12 * sin(hash(k) * 0.7))
 if odd:
  var row = b.sort.duplicate()
  row[2] = tones(b)
  planet.palette = sim.Starkinds.ground({"sort": row})
  air = Color(Color(b.sort[4]), 0.75) if b.sort[4] else Color(0, 0, 0, 0)
 if giant:
  var t = deck(system, name)
  planet.palette = {"Frost": t[2], "Ice sheet": t[0], "Grassland": t[1], "Sea": t[0].darkened(0.15), "Shoal": t[0]}
  if air.a > 0.0: planet.palette.Haze = 1.0
 # Air made by hand shows from afar as it does from the ground.
 if made.Air > 0 and not alive: air = Color(air.lerp(Color(0.5, 0.72, 1.0), 0.5), maxf(air.a, 0.3 * made.Air))
 if strange or odd: planet.palette.Star = {"O": Color("a9c2ff"), "B": Color("bcd0ff"), "A": Color("dfe7ff"), "F": Color("fff8ee"), "G": Color("ffeccb"), "K": Color("ffcf9a"), "M": Color("ffab7a")}.get(str(system.star.get("class", "G")).left(1), Color("ffeccb"))
 return {"planet": planet, "plan": plan, "alive": alive, "strange": strange, "giant": giant, "odd": odd, "nature": n, "body": b, "host": host, "air": air, "wild": w}

## A world with one face to its star: country by how high the star stands, from bare fire to ice, and life where it sits on the
## edge of the sky.
static func ringed(planet, from):
 var star = Vector3(sin(from), 0.0, cos(from))
 var fray = planet.noise(2.6, 313, 3)
 for i in planet.tiles.size():
  var t = planet.tiles[i]
  var s = t.p.normalized().dot(star) + 0.16 * fray.get_noise_3dv(t.p)
  if absf(s) < 0.27:
   # Ice of the old poles is gone from the ring.
   if t.bio in ["Ice", "Ice sheet", "Sea ice"]: t.bio = t.kind if t.water else "Taiga"
   continue
  if t.water:
   if s < -0.38: t.bio = "Sea ice"
   continue
  if s > 0.0:
   t.bio = "Desert" if s > 0.42 else "Savannah"
   if s > 0.86 and t.kind == "Mountains": t.kind = "Volcano"
  else: t.bio = "Ice" if s < -0.42 else "Tundra"
  planet.keep_rules(i)

# ---- the ball on the map

const WIDE = 256
const HIGH = 128
## {key: [ground, heights, clouds, air, alive]}. A world is painted once, and again when its land has been changed.
static var faces = {}
static func key(sim, name): return hash([sim.world.world_seed, name, sim.made(sim.p, name), sim.Terraform.patches(sim, name)])
static func paints(sim, name): return sim.sky_of(name).find(name) != null and not sim.sky_of(name).find(name).get("home", false) and sim.Realms.kind(sim, "planetary", name) in ["Terrestrial", "Moon", "Dwarf"]

## Begins on a face. `work` is then carried on by step() a few rows at a time, so that no frame waits for all of it.
static func begin(sim, name):
 var m = make(sim, name)
 var tones_ = []
 var steps = []
 for t in m.planet.tiles:
  var c = m.planet.color(t)
  c.a = 0.0 if t.water and t.bio != "Sea ice" else 1.0
  tones_.append(c)
  steps.append(0.33 if t.water else {"Mountains": 0.86, "Volcano": 0.92, "Hills": 0.55}.get(t.kind, 0.4))
 return {"name": name, "key": key(sim, name), "made": m, "tones": tones_, "steps": steps, "y": 0, "id": 0,
  "img": Image.create(WIDE, HIGH, true, Image.FORMAT_RGBA8), "land": Image.create(WIDE, HIGH, false, Image.FORMAT_RGB8)}

## The next rows. True once the face is done and lies in `faces`.
static func step(work, rows = 10):
 var w = work.made.planet
 for y in range(work.y, mini(HIGH, work.y + rows)):
  var lat = PI * (y + 0.5) / HIGH
  for x in WIDE:
   var lon = TAU * (x + 0.5) / WIDE
   var v = Vector3(sin(lon) * sin(lat), cos(lat), cos(lon) * sin(lat))
   v = (v + Vector3(sin(v.y * 71.0 + v.z * 37.0), sin(v.z * 67.0 + v.x * 41.0), sin(v.x * 73.0 + v.y * 43.0)) * w.spacing * 0.1).normalized()
   work.id = w.locate(v, work.id)
   work.img.set_pixel(x, y, work.tones[work.id])
   var up = work.steps[work.id]
   work.land.set_pixel(x, y, Color(up, up, up))
 work.y += rows
 if work.y < HIGH: return false
 work.img.generate_mipmaps()
 work.land.resize(WIDE / 2, HIGH / 2, Image.INTERPOLATE_BILINEAR)
 work.land.resize(WIDE, HIGH, Image.INTERPOLATE_CUBIC)
 var m = work.made
 faces[work.key] = [ImageTexture.create_from_image(work.img), ImageTexture.create_from_image(work.land), m.plan.clouds, m.air, m.alive]
 return true

## Puts a finished face on the material of a ball. Dead rock keeps its craters, and a world of fire its glow.
static func wear(mat, face, spare = null):
 if mat.shader == preload("res://art/oddworld.gdshader"):
  mat.set_shader_parameter("ground", face[0])
  mat.set_shader_parameter("told", 0.8)
  return
 mat.set_shader_parameter("map", face[0])
 mat.set_shader_parameter("air", face[3])
 mat.set_shader_parameter("tint", Color.WHITE)
 mat.set_shader_parameter("fray", 0.03)
 mat.set_shader_parameter("sea", float(face[4]))
 if face[2] > 0.0 and face[2] < 0.9:
  mat.set_shader_parameter("cloud", preload("res://art/space/clouds.webp"))
  mat.set_shader_parameter("cloudy", minf(0.9, face[2] * 1.5))
 if face[4]:
  mat.set_shader_parameter("relief", 0.0)
  mat.set_shader_parameter("high", face[1])
  mat.set_shader_parameter("lift", 0.03)
 elif spare:
  # The painted land lies under the grain of the picture it had.
  mat.set_shader_parameter("grain", spare)
  mat.set_shader_parameter("grainy", 1.0)

## The lights of a people that has learned to make them, seen on the dark side of its world.
static func lamps(face, seed_, age):
 var ground = face[0].get_image()
 var img = Image.create(WIDE, HIGH, false, Image.FORMAT_RGB8)
 var r = RandomNumberGenerator.new()
 r.seed = seed_
 for n in 60 * (age - 3):
  var x = r.randi_range(1, WIDE - 2)
  var y = r.randi_range(16, HIGH - 17)
  if ground.get_pixel(x, y).a < 0.5: continue
  for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
   var k = 0.95 if d == Vector2i.ZERO else 0.3
   img.set_pixel(x + d.x, y + d.y, Color(k, k * 0.78, k * 0.42))
 return ImageTexture.create_from_image(img)

## What the air and the warmth of a world are like, in words: [air, temperature].
static func climate(sim, f, place):
 var system = sim.sky_of(place)
 var b = system.find(place)
 if b == null: return ["None", "Thousands of degrees"]
 var kind = sim.Realms.kind(sim, "planetary", place)
 var made = sim.made(f, place)
 var host = system.parent_of(place)
 var far = host.a if host else b.get("a", 1.0)
 var mild = 1.0 if system.own else {"O": 7.0, "B": 5.0, "A": 2.6, "F": 1.4, "G": 1.0, "K": 0.6, "M": 0.32}.get(str(system.star.get("class", "G")).left(1), 1.0)
 var base = system.base(place)
 var deg = 278.0 / sqrt(maxf(0.05, far / mild)) - 273.0
 var air = "None"
 var born = sim.born_alive(place)
 if born:
  var climes = b.nature.climes if b.has("nature") else ["Temperate"]
  deg = 14.0
  for c in climes: deg += sim.StarSystem.CLIMES[c][0] * 70.0 / climes.size()
  air = "People can breathe it" if sim.breathable(f, place) else "Too thin to breathe now"
 elif kind in ["Gas giant", "Ice giant"]: air = "Hydrogen and helium, all the way down"
 elif sim.breathable(f, place): air = "Made by people, and fit to breathe"
 elif made.Air > 0: air = "Thickened, but not yet fit to breathe"
 elif base == "Veil" or skin(system, place) == "veil":
  air = "Thick clouds of acid"
  deg += 380.0 if not host else 0.0
 elif b.has("sort"): air = "Thick, and nobody can breathe it" if b.sort[4] else "None"
 elif base == "Rust": air = "Very thin"
 deg += made.Warmth * 18.0
 return [air, "About %d°C" % (roundi(deg / 5.0) * 5)]
