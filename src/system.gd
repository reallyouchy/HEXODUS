extends RefCounted
const Starkinds = preload("res://src/starkinds.gd")
## The home star system: generated from the world seed, simulated in turns.
## Distances are in astronomical units; one turn advances every orbit by its period.
const KINDS = {"Terrestrial": "9a8a76", "Gas giant": "d9b27c", "Ice giant": "7fc4d6", "Dwarf": "b7aea4", "Belt": "8c8376", "Comet": "cfe8ff", "Moon": "a9a39b"}
## mission: [discovery, components, what it builds, valid body kinds]
const MISSIONS = {
"Probe": ["Rocketry", 1, "Surveys a body and charts its resources", ["Terrestrial", "Gas giant", "Ice giant", "Dwarf", "Belt", "Comet", "Moon"]],
"Orbital station": ["Rocketry", 2, "+4 science and planetary defense", ["Home"]],
"Outpost": ["Reusable Heavy-Lift Spacecraft", 3, "+2 science; prepares a colony", ["Terrestrial", "Moon", "Dwarf"]],
"Mining station": ["Megastructural Engineering", 3, "+3 iron, +1 copper and +1 aluminium each turn", ["Belt", "Dwarf", "Comet"]],
"Helium-3 harvester": ["Fusion Power", 4, "+2 helium-3 each turn", ["Gas giant", "Ice giant"]],
"Colony": ["Engineered Biospheres", 6, "+6 food, +4 production and +3 science", ["Terrestrial", "Moon"]]}
var bodies = []
var star = {}
## What the star itself is called as a place. Only the home star goes by "Star".
var key = "Star"
var own = true
const NUMERALS = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]

## The worlds around another star, the same each time its name is asked. Warmth decides what can form where.
## What a living world is like: how its land lies, one or two climates, and its size. Any land goes with any climate.
const LAY = [["Ocean world", 0.07, {"arcs": 2.0}], ["Island world", 0.15, {"arcs": 3.0, "fray": 1.3}], ["Archipelago", 0.26, {"fray": 1.5, "rifts": 1.3}], ["Earth-like", 0.36, {}], ["Continents", 0.44, {}], ["Inland seas", 0.5, {"rifts": 2.0, "basins": 2.4}], ["Pangaea", 0.56, {}], ["Dry land", 0.82, {"basins": 1.6}]]
const CLIMES = {"Garden": [0.13, 0.12], "Temperate": [0.1, 0.05], "Desert": [0.34, -0.4], "Ice": [-0.5, 0.0], "Swamp": [0.28, 0.4], "Volcanic": [0.3, -0.1], "Forest": [0.16, 0.26], "Jungle": [0.4, 0.36], "Savannah": [0.3, -0.12], "Tundra": [-0.3, 0.05]}
static func nature(rng):
 var lay = LAY[rng.randi() % LAY.size()]
 var names = CLIMES.keys().filter(func(k): return k != "Garden")
 var a = names[rng.randi() % names.size()]
 var climes = [a]
 if rng.randf() < 0.45:
  var b = names[rng.randi() % names.size()]
  if b != a: climes.append(b)
 # Two in five are whole worlds like our own, with every kind of country from pole to pole.
 if hash([rng.seed, a, lay[0]]) % 5 < 2: climes = ["Garden"]
 return {"lay": lay[0], "land": lay[1], "opts": lay[2], "climes": climes, "size": rng.randf(),
  "words": (" and ".join(climes).to_lower().capitalize().replace(" And ", " and ") + ", " + lay[0].to_lower())}

## Some living worlds keep one face to their star for good, most of them round small red suns. One side is baked, the other
## frozen, and all that lives there lives in the ring between, where the sun never quite sets.
static func twilight(b, star_):
 if absi(hash([b.name, "twilight"])) % (3 if star_.get("class", "G") in ["M", "K"] else 11): return
 b.nature.ring = true
 b.nature.climes = [["Forest", "Swamp", "Jungle", "Temperate"][absi(hash([b.name, "ring"])) % 4]]
 b.nature.lay = "Twilight ring"
 b.nature.land = clampf(b.nature.land, 0.3, 0.6)
 b.nature.words = "Tidally locked. A desert faces the star, ice faces the dark, and a ring of %s runs between" % {"Forest": "forest", "Swamp": "fen", "Jungle": "jungle", "Temperate": "meadow"}[b.nature.climes[0]]
 b.turning = {"held": true, "tilt": 0.0, "day": 0.0, "year": b.get("turning", {}).get("year", 32.0), "from": b.get("turning", {}).get("from", 0.0)}

func foreign(row, s):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([s, row.name, "worlds"])
 own = false
 bodies.clear()
 key = row.name + " Star"
 star = {"name": row.name, "class": row.cls, "kind": row.kind}
 var warm = {"O": 7.0, "B": 5.0, "A": 2.6, "F": 1.4, "G": 1.0, "K": 0.6, "M": 0.32}.get(row.cls, 1.0)
 var far = []
 for i in row.worlds: far.append((0.36 * pow(1.68, i)) * rng.randf_range(0.92, 1.1))
 # The worlds nearest the mild distance are the living ones.
 var mild = range(row.worlds)
 mild.sort_custom(func(a, b): return absf(log(far[a] / warm)) < absf(log(far[b] / warm)))
 mild = mild.slice(0, row.habitable)
 for i in row.worlds:
  var a = far[i]
  var living = i in mild
  var kind = "Terrestrial" if living or a < warm * 2.4 else ["Gas giant", "Gas giant", "Ice giant", "Dwarf"][rng.randi() % 4]
  var b = {"name": "%s %s" % [row.name, NUMERALS[i]], "kind": kind, "a": a, "phase": rng.randf() * TAU, "period": 8.0 * pow(a, 1.5), "moons": [], "home": false, "living": living, "seed": rng.randi() % 100000,
   "radius": {"Terrestrial": 0.3, "Gas giant": 0.9, "Ice giant": 0.62, "Dwarf": 0.16}[kind] * rng.randf_range(0.75, 1.25)}
  if living:
   b.nature = nature(rng)
   b.radius = 0.17 + 0.17 * b.nature.size
  b.skin = {"Terrestrial": "veil" if a < warm * 0.6 and rng.randf() < 0.4 else ("ember" if a < warm * 0.7 else "rust"), "Gas giant": ["titanus", "ochre"][rng.randi() % 2], "Ice giant": ["glacier", "rime"][rng.randi() % 2], "Dwarf": "wanderer"}[kind]
  b.tint = Color.from_hsv(rng.randf(), rng.randf_range(0.05, 0.38), 1.0)
  b.ringed = kind == "Gas giant" and rng.randf() < 0.35
  for m in {"Terrestrial": rng.randi() % 2, "Gas giant": 1 + rng.randi() % 3, "Ice giant": rng.randi() % 3, "Dwarf": 0}[kind]:
   b.moons.append({"name": "%s %s" % [b.name, ["a", "b", "c"][m]], "kind": "Moon", "r": 0.6 + m * 0.35 + b.radius, "phase": rng.randf() * TAU, "period": 1.0 + m * 1.7, "radius": 0.09 if kind == "Terrestrial" else 0.14, "home": false})
  Starkinds.finish(b, star, a / warm)
  if living: twilight(b, star)
  bodies.append(b)
 if row.worlds > 3 and rng.randf() < 0.55: bodies.append({"name": row.name + " Belt", "kind": "Belt", "a": (far[2] + far[3]) / 2.0, "phase": 0.0, "period": 30.0, "radius": 0.0, "moons": [], "home": false})
 # Systems do not all lie flat. In a few some old passing star has thrown the orbits far out of one plane, and the comets away.
 # What else goes round it comes from its name alone, so that the draws above stay as they were.
 var more = RandomNumberGenerator.new()
 more.seed = hash([row.name, "strays"])
 var wild_ = more.randf() < 0.16
 if row.worlds > 0 and not wild_ and more.randf() < 0.65: bodies.append(stray(row.name + " Comet", more, warm))
 if row.worlds > 4 and not wild_ and more.randf() < 0.3: bodies.append(stray(row.name + " Wanderer", more, warm))
 for b in bodies:
  if b.kind in ["Belt", "Comet"]: continue
  b.lean = more.randf_range(-0.05, 0.05) if not wild_ else more.randf_range(-0.55, 0.55)
  b.node = more.randf() * TAU
  # Some moons go round the other way.
  for m in b.moons: if more.randf() < 0.18: m.period = -m.period
 return bodies

func stray(name, rng, warm):
 var b = {"name": name, "kind": "Comet", "a": warm * rng.randf_range(5.0, 12.0), "phase": rng.randf() * TAU, "radius": 0.09, "moons": [], "home": false, "ecc": rng.randf_range(0.7, 0.88), "steep": rng.randf_range(0.45, 1.1) * (1 if rng.randf() < 0.5 else -1)}
 b.period = clampf(8.0 * pow(b.a, 1.5), 30.0, 400.0)
 return b

## Where everything stands on the map. A true picture would show only specks, so worlds are drawn large and distances
## follow a square root. That alone would run rings, moons and suns into each other, so every world is given a lane as
## wide as itself with all that circles it, and a lane that would reach into the last one moves outward.
const NEAR = 1.6
const PER = 4.6
const RING = 5.0         # the least radius of a ringworld on the map: close in, before the first of the worlds
const RING_WIDE = 1.7
var lanes = []           # [distance in AU, distance on the map], nearest first
var laid = []            # what the lanes were last laid out for
var ring_at = 0.0        # where a ringworld stands, 0 if there is none
func wide_of(b): return 0.1 if b.kind == "Comet" else maxf(0.2, b.radius)
func rings_of(b): return 2.3 if b.get("base", b.name) == "Ochre" or b.get("ringed", false) else (1.8 if b.get("base", b.name) == "Glacier" else 1.06)
## `ring` when a ringworld is built or being built here, `guards` the worlds that a Dreadmoon goes round.
func lay_out(ring = false, guards = []):
 lanes = []
 ring_at = 0.0
 var edge = maxf(4.4 if star.get("kind", "") == "Black hole" else 3.9, Starkinds.girth(star) * 1.95 + 0.9)
 if ring:
  ring_at = maxf(RING, edge + 0.5)
  edge = ring_at + 0.55
 var rows = bodies.filter(func(b): return b.kind != "Comet")
 rows.sort_custom(func(a, b): return a.a < b.a)
 for b in rows:
  var reach = 1.0
  if b.kind != "Belt":
   var r = wide_of(b)
   reach = maxf(r * 1.5 + 0.12, r * rings_of(b) + 0.1)
   for m in b.moons:
    var size = maxf(0.075, m.radius)
    m.r = reach + size
    reach = m.r + size + 0.14
   if b.name in guards:
    b.guard = reach + r * 0.45
    reach = b.guard + r * 0.45 + 0.1
  var true_ = NEAR + PER * sqrt(b.a)
  b.far = maxf(true_, edge + reach + 0.2)
  edge = b.far + reach
  lanes.append([b.a, b.far])

## From astronomical units to the map, in between the lanes as well.
func spread(a):
 var last = [0.0, NEAR]
 for e in lanes:
  if a <= e[0]: return lerpf(last[1], e[1], (sqrt(a) - sqrt(last[0])) / maxf(0.0001, sqrt(e[0]) - sqrt(last[0])))
  last = e
 return last[1] + PER * (sqrt(a) - sqrt(last[0]))

## The place of a body on the map. Our own comet comes in on a steep path, over and
## under the lanes it crosses. Those of other stars pass wholly above their worlds, or wholly below.
func spot(b, turn):
 var p = position(b, turn)
 var far = spread(p.length())
 var dir = p.normalized()
 var out = Vector3(dir.x, 0, dir.y) * far
 if b.has("steep"): return Vector3(out.x, signf(b.steep) * sqrt(5.0 + pow(b.steep * out.z, 2.0)), out.z)
 if b.has("ecc"): return Vector3(out.x, 0.62 * out.z, out.z)
 # A leaning orbit keeps its distance from the star, and with it the room between the lanes.
 if b.get("lean", 0.0) != 0.0: out = out.rotated(Vector3(cos(b.node), 0, sin(b.node)), b.lean)
 return out

## How the waist of a world lies: its rings and its moons keep to it.
func waist(b): return Basis.from_euler(Vector3(0.0, 0.7, Starkinds.turning(b).tilt))
## Where a moon stands, seen from its world.
func moon_way(host, moon, turn):
 var t = moon.phase + TAU * turn / moon.period
 return waist(host) * Vector3(cos(t), 0.06 * sin(t), sin(t)) * moon.r

## Whoever comes from another star comes from a world there that has life, never from the bare one nearest the fire.
func home_body():
 if own: return bodies[2].name
 for b in bodies: if b.get("living", false): return b.name
 return bodies[0].name if bodies else key

## Our own system, for the Earth map: true distances, true places on their orbits at the year 2000, and true tilts to come with them.
## name, the made-up world it is drawn and planned like, distance, longitude in degrees, size on the map, moons as [name, skin, size, days]
const SOL = [["Mercury", "Ember", 0.387, 252.3, 0.13, []], ["Venus", "Veil", 0.723, 182.0, 0.3, []], ["Earth", "Home", 1.0, 100.5, 0.32, [["Moon", "moon", 0.087, 27.3]]],
 ["Mars", "Rust", 1.524, 355.4, 0.17, [["Phobos", "wanderer", 0.04, 9.0], ["Deimos", "wanderer", 0.035, 14.0]]], ["Asteroid belt", "Belt", 2.77, 0.0, 0.0, []],
 ["Jupiter", "Titanus", 5.203, 34.4, 1.0, [["Io", "sulfur", 0.12, 12.0], ["Europa", "icemoon", 0.11, 20.0], ["Ganymede", "moon", 0.16, 32.0], ["Callisto", "wanderer", 0.15, 50.0]]],
 ["Saturn", "Ochre", 9.537, 49.9, 0.85, [["Enceladus", "icemoon", 0.07, 14.0], ["Rhea", "moon", 0.09, 22.0], ["Titan", "veil", 0.16, 40.0], ["Iapetus", "wanderer", 0.09, 60.0]]],
 ["Uranus", "Glacier", 19.19, 313.2, 0.6, [["Miranda", "icemoon", 0.06, 12.0], ["Titania", "moon", 0.1, 26.0], ["Oberon", "moon", 0.1, 36.0]]], ["Neptune", "Rime", 30.07, 304.9, 0.58, [["Triton", "icemoon", 0.13, 20.0]]],
 ["Pluto", "Wanderer", 39.48, 238.9, 0.09, [["Charon", "moon", 0.06, 22.0]]]]
func sol():
 bodies.clear()
 star = {"name": "Sol", "class": "G2"}
 for e in SOL:
  var kind = {"Belt": "Belt", "Titanus": "Gas giant", "Ochre": "Gas giant", "Glacier": "Ice giant", "Rime": "Ice giant", "Wanderer": "Dwarf"}.get(e[1], "Terrestrial")
  var b = {"name": e[0], "base": e[1], "kind": kind, "a": e[2], "phase": deg_to_rad(e[3]), "period": 8.0 * pow(e[2], 1.5), "radius": e[4], "moons": [], "home": e[1] == "Home"}
  for m in e[5].size():
   var n = e[5][m]
   b.moons.append({"name": n[0], "skin": n[1], "kind": "Moon", "r": 0.6 + m * 0.35 + b.radius, "phase": m * 2.1, "period": n[3] / 12.0, "radius": n[2]})
  bodies.append(b)
 for b in bodies: Starkinds.ours(b)
 bodies.append({"name": "Halley's Comet", "base": "Comet Ilar", "kind": "Comet", "a": 17.8, "phase": 2.0, "period": 8.0 * pow(17.8, 1.5), "radius": 0.09, "moons": [], "home": false, "ecc": 0.967})
 return bodies

## The world that plays a part in every home system, whatever it is called there.
func part(k):
 for b in bodies: if b.get("base", b.name) == k: return b.name
 return k
func base(name):
 var b = find(name)
 return b.get("base", name) if b else name

func generate(s, real = false):
 if real: return sol()
 var rng = RandomNumberGenerator.new()
 rng.seed = s * 31 + 7
 bodies.clear()
 star = {"name": ["Sol", "Aurel", "Hesper", "Tyra", "Kael"][s % 5], "class": ["G2", "K1", "G8", "F7", "G5"][s % 5]}
 var names = ["Ember", "Veil", "Home", "Rust", "Belt", "Titanus", "Ochre", "Glacier", "Rime", "Wanderer"]
 var plan = [["Terrestrial", 0.39], ["Terrestrial", 0.72], ["Terrestrial", 1.0], ["Terrestrial", 1.52], ["Belt", 2.8], ["Gas giant", 5.2], ["Gas giant", 9.5], ["Ice giant", 19.0], ["Ice giant", 30.0], ["Dwarf", 39.0]]
 for i in plan.size():
  var kind = plan[i][0]
  var a = plan[i][1] * rng.randf_range(0.9, 1.12)
  if i == 2: a = 1.0
  var b = {"name": names[i], "kind": kind, "a": a, "phase": rng.randf() * TAU, "period": 8.0 * pow(a, 1.5), "radius": {"Terrestrial": 0.32, "Gas giant": 0.9, "Ice giant": 0.62, "Dwarf": 0.16, "Belt": 0.0}[kind] * (rng.randf_range(0.8, 1.2) if i != 2 else 1.0), "moons": [], "home": i == 2}
  if kind == "Terrestrial": b.radius *= [0.5, 0.95, 1.0, 0.55][i]
  var moons = {"Terrestrial": 1 if i in [2, 3] else 0, "Gas giant": 3, "Ice giant": 2, "Dwarf": 1, "Belt": 0}[kind]
  for m in moons:
   b.moons.append({"name": b.name + " " + ["I", "II", "III"][m] if i != 2 else "Moon", "kind": "Moon", "r": 0.6 + m * 0.35 + b.radius, "phase": rng.randf() * TAU, "period": 1.0 + m * 1.7, "radius": b.radius * 0.27 if kind == "Terrestrial" else 0.14})
  bodies.append(b)
 for b in bodies: Starkinds.ours(b)
 bodies.append({"name": "Comet Ilar", "kind": "Comet", "a": 14.0, "phase": rng.randf() * TAU, "period": 8.0 * pow(14.0, 1.5), "radius": 0.09, "moons": [], "home": false, "ecc": 0.85})
 return bodies

func angle(b, turn):
 return b.phase + TAU * turn / b.period

## Position in AU on the ecliptic. Comets follow an eccentric ellipse.
func position(b, turn):
 var t = angle(b, turn)
 if b.has("ecc"):
  var e = b.ecc
  var r = b.a * (1.0 - e * e) / (1.0 + e * cos(t))
  return Vector2(cos(t), sin(t)) * r
 return Vector2(cos(t), sin(t)) * b.a

func find(name):
 for b in bodies:
  if b.name == name: return b
  for m in b.moons:
   if m.name == name: return m
 return null

func parent_of(name):
 for b in bodies:
  for m in b.moons:
   if m.name == name: return b
 return null

## Transfer time from home in turns and turns until the next launch window.
func transfer(name, turn, from = ""):
 var home = bodies[2] if own else (bodies[0] if bodies else null)
 if from and from != key:
  home = parent_of(from) if parent_of(from) else find(from)
 if home == null or name == key: return [2, 0]
 var b = find(name)
 var host = parent_of(name)
 if host: b = host
 if b == null or b.name == home.name: return [1, 0]
 if b.has("ecc") or home.has("ecc"): return [4, 0]
 var travel = ceili(1.0 + 2.2 * pow(abs(b.a - home.a), 0.62))
 var ideal = PI * (1.0 - pow((home.a + b.a) / (2.0 * b.a), 1.5)) if b.a > home.a else 0.0
 var wait = 0
 for k in 12:
  var diff = wrapf(angle(b, turn + k) - angle(home, turn + k) - ideal, -PI, PI)
  if abs(diff) < 0.75 or b.has("ecc") or b.kind == "Belt":
   wait = k
   break
  wait = k
 return [travel, wait]

func kind_of(name):
 var b = find(name)
 if b == null: return ""
 if b.get("home", false): return "Home"
 return b.kind
