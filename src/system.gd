extends RefCounted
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
  b.skin = {"Terrestrial": "veil" if a < warm * 0.6 and rng.randf() < 0.4 else ("ember" if a < warm * 0.7 else "rust"), "Gas giant": ["titanus", "ochre"][rng.randi() % 2], "Ice giant": ["glacier", "rime"][rng.randi() % 2], "Dwarf": "wanderer"}[kind]
  b.tint = Color.from_hsv(rng.randf(), rng.randf_range(0.05, 0.38), 1.0)
  b.ringed = kind == "Gas giant" and rng.randf() < 0.35
  for m in {"Terrestrial": rng.randi() % 2, "Gas giant": 1 + rng.randi() % 3, "Ice giant": rng.randi() % 3, "Dwarf": 0}[kind]:
   b.moons.append({"name": "%s %s" % [b.name, ["a", "b", "c"][m]], "kind": "Moon", "r": 0.6 + m * 0.35 + b.radius, "phase": rng.randf() * TAU, "period": 1.0 + m * 1.7, "radius": 0.09 if kind == "Terrestrial" else 0.14, "home": false})
  bodies.append(b)
 if row.worlds > 3 and rng.randf() < 0.55: bodies.append({"name": row.name + " Belt", "kind": "Belt", "a": (far[2] + far[3]) / 2.0, "phase": 0.0, "period": 30.0, "radius": 0.0, "moons": [], "home": false})
 return bodies

func home_body(): return bodies[2].name if own else (bodies[0].name if bodies else key)

func generate(s):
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
