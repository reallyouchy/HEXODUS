extends RefCounted
## The many kinds of suns and worlds, and how they turn. The rules of the realms know a system only by its broad kind,
## "Star", "Binary" and so on, and a world by "Terrestrial", "Gas giant" and so on. What it is more closely comes from
## its name, here, so a system is the same each time it is looked at and nothing about it has to be saved.

## For each broad kind of system: [what it is, share, a line about it, suns, extras].
## A sun is [size beside our own, colour or "" for its class, distance from the middle, turns to go round, where it starts].
const SORTS = {
"Star": [
 ["Steady star", 10, "", [[1.0, "", 0.0, 0, 0.0]], []],
 ["Flare star", 3, "Small and short of temper. It throws out arcs of fire", [[0.72, "ff7a4a", 0.0, 0, 0.0]], ["flares"]],
 ["Orange dwarf", 3, "Cool and patient. It will outlive every other kind", [[0.85, "ffab66", 0.0, 0, 0.0]], []],
 ["Red giant", 2, "Swollen with age. Its nearest worlds are already inside it", [[1.75, "ff6a3c", 0.0, 0, 0.0]], ["veil"]],
 ["Blue supergiant", 2, "It burns ten thousand times as fast as our own, and not for long", [[1.55, "8fb6ff", 0.0, 0, 0.0]], ["wind"]],
 ["White dwarf", 1, "The bare heart of a dead star, no wider than a world", [[0.3, "dfeaff", 0.0, 0, 0.0]], ["husk"]],
 ["Brown dwarf", 1, "Too small to light. It only glows", [[0.62, "a8442c", 0.0, 0, 0.0]], ["dim"]],
 ["Carbon star", 1, "Wrapped in soot of its own making", [[1.4, "d8321e", 0.0, 0, 0.0]], ["veil"]],
 ["Spinning star", 1, "It turns so fast that it is wider than it is tall, and throws a ring off its waist", [[1.15, "cfe0ff", 0.0, 0, 0.0]], ["squash", "ring"]]],
"Binary": [
 ["Sun and ember", 3, "A yellow star with a small red one for company", [[1.0, "", 0.55, 9, 0.0], [0.5, "ff8a55", 1.9, 9, 0.5]], []],
 ["Twin suns", 3, "Two of a size, falling round each other", [[0.72, "", 1.15, 6, 0.0], [0.7, "", 1.15, 6, 0.5]], []],
 ["Touching pair", 2, "So close that they share one skin of fire", [[0.8, "ffd9a0", 0.72, 3, 0.0], [0.62, "ffb070", 0.88, 3, 0.5]], ["bridge"]],
 ["Feeding pair", 2, "The small one drinks from the large one, and will burst when it is full", [[1.1, "ff7d45", 0.85, 5, 0.0], [0.22, "dce8ff", 2.15, 5, 0.5]], ["stream"]],
 ["Three suns", 2, "Two close together, and a third that goes round both", [[0.66, "", 0.75, 4, 0.0], [0.55, "ffc98a", 0.85, 4, 0.5], [0.36, "ff7f52", 2.65, 14, 0.2]], []],
 ["Blue and gold", 2, "The bright one is young and blue, the wide one old and gold", [[0.62, "8fb4ff", 1.7, 11, 0.0], [1.0, "ffbf62", 0.75, 11, 0.5]], []]],
"Neutron star": [
 ["Pulsar", 3, "It sweeps two beams round the sky, as steady as a clock", [[0.3, "cfe4ff", 0.0, 0, 0.0]], ["beams"]],
 ["Magnetar", 1, "Its magnetism would strip the iron from your blood at the distance of a moon", [[0.3, "d9b8ff", 0.0, 0, 0.0]], ["beams", "field"]],
 ["Neutron pair", 1, "Two dead stars about to fall together", [[0.26, "cfe4ff", 0.6, 1.5, 0.0], [0.26, "b8d4ff", 0.6, 1.5, 0.5]], ["ripples"]]],
"Black hole": [
 ["Feeding hole", 3, "A ring of fire goes round it, and what crosses the ring is gone", [[1.0, "000000", 0.0, 0, 0.0]], ["disc"]],
 ["Hole with jets", 2, "What it cannot swallow it throws out at both poles", [[1.0, "000000", 0.0, 0, 0.0]], ["disc", "jets"]],
 ["Sleeping hole", 1, "Nothing feeds it. Only the stars behind it are bent", [[1.1, "000000", 0.0, 0, 0.0]], ["rim"]]],
"Nebula": [
 ["Star nursery", 3, "Gas falling together. Some of it has begun to shine", [[0.5, "ffd9e6", 0.0, 0, 0.0]], ["cloud"]],
 ["Planetary nebula", 2, "The last breath of a star, still going outward", [[0.28, "dfeeff", 0.0, 0, 0.0]], ["husk"]],
 ["Remnant of a burst star", 2, "Threads of iron and light, thrown out in one night", [[0.26, "cfe0ff", 0.0, 0, 0.0]], ["husk", "beams"]],
 ["Dark cloud", 1, "Cold dust that hides what is behind it", [[0.4, "a86a4a", 0.0, 0, 0.0]], ["cloud", "dim"]]],
"Star cluster": [
 ["Young cluster", 3, "Sisters, born together and not yet parted", [[0.6, "a9c6ff", 1.2, 16, 0.0], [0.5, "cfe0ff", 1.7, 21, 0.35], [0.42, "8fb0ff", 2.3, 27, 0.7]], ["cloud"]],
 ["Old cluster", 2, "Ten thousand old stars in one swarm", [[0.7, "ffd9a0", 0.0, 0, 0.0], [0.4, "ffb070", 1.9, 19, 0.4]], ["swarm"]]]}

## How the ground of each look lies: [the kind of country it is planned like, share of the sky under cloud, pattern in the
## ground as in Aliens.GROUNDS].
const LANDS = {0: ["ember", 0.0, 3], 1: ["ice", 0.05, 8], 2: ["moon", 0.0, 1], 3: ["moon", 0.0, 9], 6: ["ember", 0.95, 2], 7: ["rust", 0.08, 6], 8: ["ice", 0.35, 8]}
## The colours of that ground, for the names planet.gd gives it.
static func ground(b):
 var e = b.sort
 # From close by the ground is lighter and less strong in colour than the same world seen as a ball.
 var tone = e[2].map(func(c): return Color.from_hsv(Color(c).h, Color(c).s * 0.62, lerpf(0.36, 0.86, Color(c).v)))
 # Under open water only the drifting ice can be walked on.
 if e[1] == 8: tone = [tone[2].lerp(Color.WHITE, 0.35), Color("cfe0ea"), Color("f4f8fb")]
 var glow = Color(e[3]) if e[3] else tone[1]
 var out = {"Mare": tone[0], "Regolith": tone[1], "Highland": tone[2], "Red dust": tone[2], "Rust plains": tone[1], "Basalt": tone[0], "Sulfur plains": tone[1].lerp(tone[2], 0.6), "Ash": tone[0], "Frost": tone[1], "Ice sheet": tone[2], "Grassland": tone[1], "Mountains": tone[0].lerp(tone[1], 0.5), "Volcano": tone[0],
  "Sea": tone[0], "Shoal": tone[1], "Glow": glow, "Tones": [tone[1], tone[2], glow if e[3] else tone[2], tone[0]], "Weave": LANDS[e[1]][2]}
 if e[4]:
  out.Air = Color(e[4])
  out.Haze = 1.8 if e[1] == 6 else 0.9
 return out

static func pick(rows, h):
 var sum = 0
 for e in rows: sum += e[1]
 var at = h % sum
 for e in rows:
  at -= e[1]
  if at < 0: return e
 return rows[0]

## What a system of the galaxy is, more closely. `row` has a name and a kind, and a class where it is a star.
static func sort(row):
 var rows = SORTS.get(row.get("kind", "Star"), SORTS.Star)
 if row.get("name", "") == "Home" or not row.has("kind"): return SORTS.Star[0]
 var h = absi(hash([row.name, "sort"]))
 var e = pick(rows, h)
 # The class of a star and what it is have to agree.
 if row.kind == "Star":
  var cls = row.get("cls", row.get("class", "G"))
  if cls in ["O", "B"]: e = [SORTS.Star[4], SORTS.Star[4], SORTS.Star[8], SORTS.Star[0]][h / 97 % 4]
  elif cls in ["A", "F", "G"] and e[0] in ["Flare star", "Orange dwarf", "Brown dwarf", "Blue supergiant", "Carbon star", "Red giant"]: e = SORTS.Star[0]
  elif cls == "K" and e[0] in ["Blue supergiant", "Spinning star", "Flare star", "Brown dwarf"]: e = SORTS.Star[2]
  elif cls == "M" and e[0] in ["Blue supergiant", "Spinning star", "White dwarf", "Orange dwarf", "Steady star"]: e = SORTS.Star[1]
 return e
## The line a panel shows for it.
static func words(row): return sort(row)[0] if row.get("kind", "") != "Star" else "%s, class %s" % [sort(row)[0], row.get("cls", row.get("class", "G"))]

## How wide the suns are with all that they do, measured in the size our own star has on the map.
static func girth(row):
 var most = 1.0
 for s in sort(row)[3]: most = maxf(most, s[2] + s[0])
 return most

# ---- worlds

## What a world that is not alive may be: [name, look in art/oddworld.gdshader, colours from low to high, light of its own, air, a line].
const WORLDS = {
"hot": [["Lava world", 0, ["1a0f0c", "3a221a", "5a3626"], "ff7a2a", "ff9a5a", "Its day side is one sea of melted rock"], ["Iron world", 2, ["5a4a42", "94806f", "ccb8a4"], "", "", "The core of a world, with the rest struck off"],
 ["Carbon world", 3, ["0d0e12", "23262e", "4a5160"], "", "", "Soot plains, and diamond under them"], ["Steam world", 6, ["b8c4cc", "dfe6ea", "f7f8f6"], "", "d6ecff", "An ocean that has boiled and cannot come down"],
 ["Greenhouse world", 6, ["a5702c", "d9ab5e", "f2dca0"], "", "ffe0a0", "Clouds of acid from pole to pole"]],
"mild": [["Desert world", 7, ["7a4a2c", "b87c48", "e2b27a"], "", "ffcf9a", "Dunes, and never a drop"], ["Rust world", 7, ["5a2a1c", "9c4e30", "cc8a5c"], "", "f2b48a", "Old seabeds under red dust"], ["Iron world", 2, ["5a4a42", "94806f", "ccb8a4"], "", "", "The core of a world, with the rest struck off"],
 ["Drowned world", 8, ["0a2438", "144a66", "2f7f94"], "", "8fd0ff", "Deep water from pole to pole, with nothing on it but drifting ice"], ["Salt world", 1, ["b7a896", "e0d6c6", "fbf7ee"], "", "", "White pans where an ocean dried"]],
"cold": [["Ice world", 1, ["7fa6bd", "c5dde8", "f4fbff"], "", "cfeaff", "A shell of ice over a dark sea"], ["Tar world", 3, ["1c120c", "4a3220", "8a5a34"], "", "f0a860", "Rivers of oil under orange haze"], ["Cratered world", 2, ["67625a", "a49d92", "d4cdc0"], "", "", "Struck by everything, changed by nothing"],
 ["Geyser world", 1, ["9aa6c8", "d6d2ea", "ffffff"], "9ad8ff", "", "Plumes of ice stand over its cracks"]],
"Gas giant": [["Banded giant", 5, ["8a5f3e", "d9b48a", "f4e6cf"], "", "f2dcb8", "Storms older than any people"], ["Hot giant", 5, ["2a1424", "7a2a30", "e0703a"], "ff6a3a", "ff9a6a", "So near its star that its air streams away"], ["Violet giant", 5, ["3a2a5c", "7f68a8", "cdbfe4"], "", "c8b4ff", "Its clouds are made of salts"],
 ["Green giant", 5, ["2c4a3a", "7fa07a", "dfe8c0"], "", "cfeeb8", "Ammonia rain over a sea of metal"], ["Puffed giant", 5, ["a88f9a", "e4cfd4", "fff4f0"], "", "ffe4ec", "Lighter than cork, for all its size"], ["Dark giant", 5, ["0c1018", "1c2636", "38506a"], "", "5a86b8", "Darker than coal"]],
"Ice giant": [["Blue giant", 5, ["1f4f8a", "3f86c4", "a8dcf4"], "", "9ad8ff", "Winds faster than sound"], ["Pale giant", 5, ["6fa8b0", "a6d8d8", "e0f6f2"], "", "c4fbff", "Methane, and a sea of hot ice"], ["Rose giant", 5, ["6a3f5c", "b87f98", "f0ccd8"], "", "ffc4dc", "Nobody knows what makes it blush"]],
"Dwarf": [["Egg-shaped world", 2, ["6a5f56", "a89c8e", "d8d0c4"], "", "", "It turns so fast that it has been drawn out long"], ["Paired rocks", 2, ["5a4a40", "8f7a68", "b8a690"], "", "", "Two bodies that came to rest against each other"], ["Red wanderer", 7, ["4a1f18", "8a4030", "c07a5c"], "", "", "Stained by starlight"], ["Frost dwarf", 1, ["8a94a4", "c4ccd8", "f2f4f8"], "", "", "Air lies on it as snow"]]}

## Moons that are more than grey rock, each with its share of all of them.
const MOONS = [[0.1, ["Fire moon", 0, ["2a2010", "a08a3c", "e8d890"], "ff8a2a", "", "Kneaded by the pull of its world until it melted"]], [0.22, ["Ocean moon", 1, ["7a5a4a", "cfc4b4", "f6f4ee"], "", "cfeaff", "Under the ice, more water than home has"]], [0.3, ["Haze moon", 6, ["8a4f1c", "c9882f", "f0c06a"], "", "ffc070", "A thick orange sky, and rain of oil"]],
 [0.38, ["Tar moon", 3, ["14100e", "3a2c24", "6f5644"], "", "", "Black on one side and white on the other"]], [0.46, ["Jade moon", 2, ["2c3f38", "5f8272", "a9c4a8"], "", "", "Green with old copper"]]]

## Gives a world of another star its looks and its way of turning. `heat` is how far inside or outside the mild distance it lies.
static func finish(b, star, heat, own = false):
 var r = RandomNumberGenerator.new()
 r.seed = hash([b.name, "turning"])
 var solid = b.kind in ["Terrestrial", "Dwarf"]
 if not own and not b.get("living", false) and b.kind != "Belt" and b.kind != "Comet":
  var rows = WORLDS.get(b.kind if b.kind != "Terrestrial" else ("hot" if heat < 0.6 else ("mild" if heat < 1.7 else "cold")), WORLDS.mild)
  var e = rows[r.randi() % rows.size()]
  if e[0] == "Hot giant" and heat > 0.7: e = rows[0]
  b.sort = e
  if e[0] == "Egg-shaped world": b.shape = Vector3(1.45, 0.78, 0.9)
 for m in b.get("moons", []):
  var part = r.randf()
  if own: continue
  for e in MOONS: if part < e[0]:
   m.sort = e[1]
   break
 # Near a small star every world is held fast, one face to the light. Others take what the crashes of their youth left them.
 var held = solid and heat < (1.25 if star.get("class", "G") in ["M", "K"] else 0.35) and r.randf() < 0.8
 var tilt = [r.randf_range(0.0, 0.12), r.randf_range(0.15, 0.5), r.randf_range(0.3, 0.6), r.randf_range(1.2, 1.75), r.randf_range(2.6, 3.1)][[0, 1, 1, 2, 2, 2, 3, 4][r.randi() % 8]]
 b.turning = {"held": held, "tilt": 0.0 if held else tilt, "day": 0.0 if held else ([2.0, 4.0, 4.0, 6.0, 12.0][r.randi() % 5] if solid else r.randf_range(0.8, 2.0)), "year": clampf(b.get("period", 8.0), 8.0, 96.0), "from": b.get("phase", 0.0)}
 return b

## The way our own worlds turn, by the name each is planned after.
const OURS = {"Ember": [true, 0.0, 0.0], "Veil": [false, 3.09, 24.0], "Home": [false, 0.41, 4.0], "Rust": [false, 0.44, 4.0], "Titanus": [false, 0.05, 1.6], "Ochre": [false, 0.47, 1.7], "Glacier": [false, 1.71, 2.8], "Rime": [false, 0.49, 2.6], "Wanderer": [false, 2.1, 12.0]}
static func ours(b):
 var e = OURS.get(b.get("base", b.name), [false, 0.1, 4.0])
 b.turning = {"held": e[0], "tilt": e[1], "day": e[2], "year": clampf(b.get("period", 32.0), 8.0, 96.0), "from": b.get("phase", 0.0)}
 return b

static func turning(b): return b.get("turning", {"held": true, "tilt": 0.0, "day": 0.0, "year": 32.0, "from": 0.0}) if b else {"held": true, "tilt": 0.0, "day": 0.0, "year": 32.0, "from": 0.0}
## How a world turns, in words.
static func spin_words(b):
 var t = turning(b)
 if t.held: return "One face always to its star"
 var lean = rad_to_deg(t.tilt)
 var out = "A day lasts %s" % ("less than a turn" if t.day < 2.0 else "%d turns" % roundi(t.day))
 if lean > 150.0: return out + "   ·   it turns backward"
 if lean > 60.0: return out + "   ·   it lies on its side, each pole a season in the sun"
 if lean < 8.0: return out + "   ·   no seasons"
 return out + "   ·   seasons, leaning %d°" % roundi(lean)

## The time at a spot of a world: how far round the day has gone (0 noon, PI midnight), the time of its year, and how much
## warmer or colder than its middle it is there. `v` is the spot as a direction from the middle of the world.
static func time(b, turn, v):
 var t = turning(b)
 var year = TAU * turn / t.year + t.from
 var lat = clampf(v.y, -1.0, 1.0)
 if t.held:
  # The star stands over one spot for good. Going round the world is the only way to see it rise.
  var far = acos(clampf(v.normalized().dot(Vector3(sin(t.from), 0.0, cos(t.from))), -1.0, 1.0))
  return {"hour": far, "year": 0.0, "warmth": clampf(cos(far) * 1.2, -1.0, 1.0)}
 var lean = minf(t.tilt, PI - t.tilt)
 var season = sin(year) * signf(lat) * smoothstep(0.08, 0.68, absf(lat)) * clampf(lean / 0.41, 0.0, 2.2)
 var hour = TAU * (turn - 1.0) / maxf(1.0, t.day) * (-1.0 if t.tilt > 1.9 else 1.0)
 # On a world that lies on its side the poles have day or night for half a year.
 if lean > 1.0: hour = lerp_angle(hour, 0.0 if sin(year) * lat > 0.0 else PI, smoothstep(0.35, 0.8, absf(lat)) * 0.95)
 return {"hour": hour, "year": year if lean > 0.14 else 0.0, "warmth": clampf(season, -1.6, 1.6)}
static func hour_words(b, turn, v):
 var h = fposmod(time(b, turn, v).hour, TAU)
 if turning(b).held: return "Endless day" if h < 1.2 else ("Endless dusk" if h < 1.9 else "Endless night")
 return ["Noon", "Evening", "Night", "Morning"][int(fposmod(h + PI / 4.0, TAU) / (PI / 2.0)) % 4]
static func season_words(b, turn, v):
 var t = turning(b)
 var lean = minf(t.tilt, PI - t.tilt)
 if t.held or lean < 0.14 or absf(v.y) < 0.1: return "No seasons here"
 return ["Spring", "Summer", "Autumn", "Winter"][int(fposmod(TAU * turn / t.year + t.from + (PI if v.y < 0.0 else 0.0) + PI / 4.0, TAU) / (PI / 2.0)) % 4]
