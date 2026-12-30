extends RefCounted
## Where other peoples live: their towns on the ground, the seats and free ports they keep among the stars, and the dens of
## corsairs. Every kind of body builds in its own way, on the plan of the great house that stands behind its rulers.
## Drawn with hullwork.gd. "Town Fungal 1" is a town of the middle size; "Port", "Seat" and "Den" stand in space.
const Works = preload("res://src/spaceworks.gd")
const Hulls = preload("res://src/hulls.gd")
const BULK = {}
const STUFF = {"Strider": "hull", "Winged": "hull", "Cephalid": "hide", "Mantid": "shell", "Saurian": "rock", "Fungal": "hide", "Crystalline": "crystal", "Colossus": "rock", "Radial": "shell", "Myriapod": "shell", "Floater": "hide", "Swarm": "shell",
 "Machine": "hull", "Rooted": "hide", "Shelled": "shell", "Serpent": "shell"}
static func words(k): return str(k).split(" ")
static func has(k): return words(k).size() > 1 and (words(k)[0] in ["Town", "Port", "Seat"] and STUFF.has(words(k)[1]) or words(k)[0] in WORKS and STUFF.has(words(k)[1]) or words(k)[0] == "Den")
const WORKS = ["Yard", "Guard", "Well", "Garden"]
static func tier(k): return 1 if words(k)[0] == "Port" else 2
static func homes(): return load("res://src/xeno.gd").HOMES

## One house: its walls, the rows of lights set into them, and whatever this kind puts on a house.
static func house(y, base, p, tall, lit = true, wide = 1.0, down = false):
 var row = homes()[base]
 var top = row[1].back()[1]
 var s = tall / top
 # Slender kinds build broader away from home, or their towns would be needles from afar.
 wide *= maxf(1.0, 0.26 * top / row[1].reduce(func(n, e): return maxf(n, e[0]), 0.0))
 var wall = Color(row[3]).lerp(y.tone, 0.22 if STUFF[base] != "crystal" else 0.5)
 wall = wall.lerp(Color.WHITE, 0.08 * y.rng.randf())
 var frame = Transform3D(Basis(Vector3.UP, y.rng.randf() * TAU) * Basis(Vector3.RIGHT, PI / 2 if down else -PI / 2), p)
 y.at = frame
 var rings = [[-0.1 * tall, row[1][0][0] * s * 1.06 * wide]]
 for e in row[1]: rings.append([e[1] * s, maxf(0.0002, e[0] * s * wide)])
 var sides = row[0] if row[0] < 12 else (24 if tall > 0.2 else 16)
 y.lathe(rings, STUFF[base], sides, wall, row[0] > 8)
 if lit:
  for h in row[2]:
   var reach = load("res://src/xeno.gd").girth(row[1], h) * s * wide * (0.74 if row[0] == 4 else 0.95)
   var n = clampi(int(reach / s * 3.0), 4, 10)
   for j in n:
    var a = TAU * j / n + PI / row[0]
    y.orb(Vector3(cos(a) * reach, sin(a) * reach, h * s), 0.02 * tall + 0.0022, "glow", 5, Vector3.ONE, Color("ffd890").lerp(y.tone.lightened(0.4), 0.3))
 y.at = Transform3D.IDENTITY

## What stands between the houses, and tells whose town it is before anybody is seen in it.
static func grace(y, base, wide, tall, size):
 var glow = y.tone.lightened(0.4)
 var pale = Color(homes()[base][3]).lightened(0.2)
 var out = func(k, n, r, h = 0.0): return Works.out(k, n, r, h)
 match base:
  "Crystalline":
   for k in 14 + 6 * size:
    var a = k * 2.4
    var r = wide * (0.35 + 0.62 * fposmod(k * 0.618, 1.0))
    y.at = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -PI / 2 + 0.35 * sin(k * 1.7)), Vector3(cos(a) * r, 0, sin(a) * r))
    var h = tall * (0.12 + 0.24 * fposmod(k * 0.37, 1.0))
    y.lathe([[-0.02, h * 0.1], [h * 0.7, h * 0.15], [h, 0.0004]], "crystal", 6, glow if k % 3 else pale, false)
  "Winged":
   for k in 4 + size:
    var p = out.call(k + 0.4, 4 + size, wide * 0.72)
    y.bar(p, p + Vector3(0, tall * 0.8, 0), 0.006, "hull")
    for j in 3:
     var q = p + Vector3(0, tall * (0.42 + 0.17 * j), 0)
     y.sway = 0.004
     for s in [-1, 1]: y.blade(q, 0.03, q + Vector3(s * (0.1 - 0.02 * j), 0.045, 0.02), 0.01, 0.004, "team")
     y.sway = 0.0
  "Cephalid":
   for k in 5 + size:
    var p = out.call(k + 0.5, 5 + size, wide * 0.7)
    Works.tower(y, [[0.004, 0.0001], [0.006, 0.05], [0.014, 0.062], [-0.02, 0.07]], "glass", 16, true, Color("7ff0e0"), p)
    y.sweep([p + Vector3(0.05, -0.02, 0), p + Vector3(0.05, tall * 0.4, 0.02), p + Vector3(-0.02, tall * 0.5, 0.0), p + Vector3(-0.06, tall * 0.3, -0.02)], [0.016, 0.012, 0.008, 0.002], "hide", 7, y.tone)
  "Mantid":
   for k in 7 + 2 * size:
    var p = out.call(k + 0.3, 7 + 2 * size, wide * 0.78)
    y.sweep([p, p + Vector3(0, tall * 0.35, 0) + p * 0.12, p * 0.82 + Vector3(0, tall * 0.62, 0)], [0.012, 0.009, 0.001], "shell", 6, pale)
    y.orb(p * 1.12 + Vector3(0, tall * 0.35, 0), 0.011, "glow", 6, Vector3.ONE, glow)
  "Fungal":
   for k in 16 + 5 * size:
    var a = k * 2.4
    var r = wide * (0.3 + 0.68 * fposmod(k * 0.618, 1.0))
    var h = tall * (0.06 + 0.16 * fposmod(k * 0.71, 1.0))
    Works.tower(y, [[-0.02, h * 0.18], [h * 0.8, h * 0.12], [h * 0.78, h * 0.55], [h * 0.95, h * 0.5], [h * 1.2, 0.0004]], "hide", 9, true, y.tone if k % 3 else glow, Vector3(cos(a) * r, 0, sin(a) * r))
  "Machine":
   for k in 12 + 4 * size:
    var a = k * 2.4
    var r = wide * (0.4 + 0.55 * fposmod(k * 0.618, 1.0))
    y.box(Vector3(cos(a) * r, 0.02, sin(a) * r), Vector3(0.045, 0.05 + 0.03 * (k % 3), 0.06), ["hull", "dark", "team"][k % 3], Vector3(0, float(k % 4) * PI / 8, 0))
   for k in 3: y.dish(out.call(k + 0.2, 3, wide * 0.5, tall * 0.22), 0.05, Vector3(0.9, k * 2.0, 0))
  "Rooted":
   for k in 9 + 2 * size:
    var a = k * 2.4
    var p = out.call(k, 9 + 2 * size, wide * 0.85)
    y.sweep([Vector3(0, 0.05, 0), p * 0.4 + Vector3(0, 0.045, 0) + Vector3(sin(a), 0, cos(a)) * 0.03, p * 0.7 + Vector3(0, 0.012, 0), p + Vector3(0, -0.02, 0)], [0.026, 0.018, 0.012, 0.005], "hide", 6, Color("6b5638"))
    y.sway = 0.006
    y.orb(p * 0.8 + Vector3(0, tall * 0.2, 0), 0.034, "hide", 8, Vector3(1, 0.7, 1), Color("7fae52").lerp(y.tone, 0.35))
    y.sway = 0.0
    y.bar(p * 0.8, p * 0.8 + Vector3(0, tall * 0.18, 0), 0.006, "rock")
  "Serpent":
   var line = []
   var thick = []
   for k in 40:
    var a = k * 0.42
    line.append(Vector3(cos(a), 0, sin(a)) * wide * (0.95 - 0.017 * k) + Vector3(0, 0.02 + tall * 0.0035 * k, 0))
    thick.append(0.026 * (1.0 - 0.6 * absf(k / 20.0 - 0.8)) if k < 39 else 0.002)
   y.sweep(line, thick, "shell", 8, y.tone)
   for k in 13: y.orb(line[k * 3] + Vector3(0, 0.024, 0), 0.008, "glow", 5, Vector3.ONE, glow)
  "Swarm":
   for k in 50:
    var a = k * 2.4
    y.sway = 0.012 + 0.006 * (k % 3)
    y.orb(Vector3(cos(a), 0, sin(a)) * wide * (0.2 + 0.8 * fposmod(k * 0.618, 1.0)) + Vector3(0, tall * (0.2 + 0.7 * fposmod(k * 0.37, 1.0)), 0), 0.006, "glow", 5, Vector3.ONE, glow)
   y.sway = 0.0
  "Floater":
   for k in 7 + 2 * size:
    var p = out.call(k + 0.5, 7 + 2 * size, wide * (0.5 + 0.3 * (k % 2)))
    var h = tall * (0.5 + 0.3 * fposmod(k * 0.618, 1.0))
    y.sweep([p, p + Vector3(0.01, h * 0.5, 0), p + Vector3(0, h, 0)], [0.003, 0.002, 0.002], "dark", 4)
    y.sway = 0.01
    y.orb(p + Vector3(0, h + 0.04, 0), 0.045, "hide", 12, Vector3(1, 1.2, 1), y.tone if k % 2 else pale)
    y.orb(p + Vector3(0, h - 0.018, 0), 0.012, "glow", 6, Vector3.ONE, glow)
    y.sway = 0.0
  "Shelled":
   for k in 9 + 2 * size:
    var p = out.call(k + 0.5, 9 + 2 * size, wide * 0.78)
    var h = 0.04 + 0.03 * (k % 3)
    for j in 4: Works.tower(y, [[0, h * (0.8 - 0.18 * j)], [h * 0.4, h * (0.86 - 0.2 * j)], [h * 0.62, h * (0.4 - 0.1 * j)]], "shell", 12, true, pale.lerp(y.tone, 0.25 * j), p + Vector3(0.007 * j, h * 0.45 * j - 0.01, 0))
  "Colossus":
   for k in 10 + 2 * size:
    var n = 10 + 2 * size
    var p = out.call(k, n, wide * 0.86)
    y.box(p + Vector3(0, tall * 0.14, 0), Vector3(0.05, tall * 0.34, 0.036), "rock", Vector3(0, -k * TAU / n, 0), pale)
    if k % 2 == 0: y.box((p + out.call(k + 1, n, wide * 0.86)) / 2.0 + Vector3(0, tall * 0.33, 0), Vector3(0.05, 0.026, wide * 0.6), "rock", Vector3(0, -(k + 0.5) * TAU / n, 0), pale)
  "Saurian":
   for k in 4:
    var p = out.call(k + 0.5, 4, wide * 0.72)
    Works.tower(y, [[-0.03, 0.06], [0.05, 0.045], [0.05, 0.05], [0.066, 0.05], [0.058, 0.036]], "rock", 4, false, pale, p)
    y.orb(p + Vector3(0, 0.07, 0), 0.022, "fire", 8, Vector3(1, 1.4, 1), Color("ff8a3c"))
  "Strider":
   for k in 8 + 2 * size:
    var p = out.call(k + 0.5, 8 + 2 * size, wide * 0.8)
    Works.tower(y, [[-0.02, 0.014], [tall * 0.42, 0.008], [tall * 0.47, 0.0004]], "hull", 4, false, pale, p)
    y.sway = 0.004
    y.box(p + Vector3(0.026, tall * 0.33, 0), Vector3(0.036, tall * 0.13, 0.003), "team")
    y.sway = 0.0
  "Radial":
   for k in 5:
    y.sweep([out.call(k, 5, wide * 0.25, 0.05), out.call(k + 0.12, 5, wide * 0.6, 0.075), out.call(k, 5, wide * 0.95, 0.0)], [0.045, 0.034, 0.006], "shell", 8, y.tone if k % 2 else pale)
    for j in 4: y.orb(out.call(k + 0.03 * j, 5, wide * (0.35 + 0.13 * j), 0.105 - 0.012 * j), 0.01, "glow", 6, Vector3.ONE, glow)
  "Myriapod":
   for k in 3 + size:
    var a = k * TAU / (3 + size)
    for j in 9:
     var c = Vector3(cos(a), 0, sin(a)) * wide * (0.3 + 0.075 * j)
     var side = Vector3(-sin(a), 0, cos(a)) * 0.05
     y.sweep([c - side, c - side * 0.8 + Vector3(0, 0.05, 0), c + Vector3(0, 0.075, 0), c + side * 0.8 + Vector3(0, 0.05, 0), c + side], [0.009, 0.011, 0.012, 0.011, 0.009], "shell", 6, pale if j % 2 else y.tone)

static func town(y, base, size):
 var many = [7, 13, 21][size]
 var wide = [0.36, 0.46, 0.5][size]
 var tall = [0.2, 0.32, 0.42][size]
 # A floor of their own making, so that the town sits on any slope.
 Works.tower(y, [[-0.16, wide * 0.7], [-0.03, wide * 0.98], [0.003, wide * 0.93], [0.006, wide * 0.8], [0.006, 0.0001]], "rock", 28, true, Color(homes()[base][3]).lerp(Color("b0a28c"), 0.5))
 for k in 5 + size: 
  var a = k * TAU / (5 + size) + 0.3
  y.sweep([Vector3(0, 0.008, 0), Vector3(cos(a), 0, sin(a)) * wide * 0.5 + Vector3(0, 0.009, 0), Vector3(cos(a + 0.2), 0, sin(a + 0.2)) * wide * 0.95 + Vector3(0, 0.006, 0)], 0.005, "glow", 4, y.tone.lerp(Color("ffe0a0"), 0.6))
 house(y, base, Vector3.ZERO, tall)
 for k in range(1, many):
  var a = k * 2.399963
  var r = wide * (0.26 + 0.66 * sqrt(k / float(many)))
  house(y, base, Vector3(cos(a) * r, 0, sin(a) * r), tall * lerpf(0.62, 0.24, k / float(many)) * y.rng.randf_range(0.8, 1.15), k < 7, 1.25)
 grace(y, base, wide, tall, size)
 if size == 2:
  # A people that flies keeps a mast for its ships, and a field over the old heart of the town.
  y.bar(Vector3(wide * 0.6, 0, 0), Vector3(wide * 0.6, 0.62, 0), 0.008, "dark")
  y.light(Vector3(wide * 0.6, 0.63, 0))
  for k in 3: Works.berth(y, Vector3(wide * 0.6, 0.34 + 0.1 * k, 0.05), Vector3(0, k * 2.1, 0), 0.7, STUFF[base])
  y.mist.append(["glass", Vector3(0, 0.0, 0), wide * 0.62, Color(y.tone.lightened(0.35), 0.5), Vector3(1, 0.95, 1)])

static func draw(y, name):
 var w = words(name)
 var glow = y.tone.lightened(0.4)
 match w[0]:
  "Town": town(y, w[1], int(w[2]) if w.size() > 2 else 1)
  "Seat":
   # The high house of an empire: its great house above and below a wheel, with lesser ones round the rim.
   house(y, w[1], Vector3(0, 0.03, 0), 0.46, true, 1.3)
   house(y, w[1], Vector3(0, -0.03, 0), 0.3, true, 1.3, true)
   Works.tower(y, [[-0.05, 0.12], [-0.035, 0.2], [0.02, 0.22], [0.035, 0.12]], STUFF[w[1]], 20, true, y.tone)
   Works.hoop(y, 0.42, 0.026, 0.0, STUFF[w[1]], 0.7, Color(homes()[w[1]][3]))
   Works.hoop(y, 0.42, 0.01, 0.026, "glow", 0.5, glow)
   Works.spokes(y, 6, 0.18, 0.42, 0.0, 0.011)
   for k in 6:
    house(y, w[1], Works.out(k, 6, 0.42, 0.012), 0.17, k % 2 == 0, 1.2)
    y.light(Works.out(k + 0.5, 6, 0.45))
   y.mist.append(["flare", Vector3(0, 0.0, 0), 1.3, Color(y.tone, 0.3)])
  "Port":
   # A free port: markets on three decks about a mast, long piers, and ships of every make at them.
   for k in 3:
    var r = [0.2, 0.3, 0.22][k]
    var h = -0.12 + 0.12 * k
    Works.tower(y, [[h - 0.02, r * 0.55], [h, r], [h + 0.016, r], [h + 0.02, r * 0.9], [h + 0.02, 0.0001]], "hull" if STUFF[w[1]] == "crystal" else STUFF[w[1]], 24, true, Color(homes()[w[1]][3]).lerp(y.tone, 0.2))
    Works.hoop(y, r, 0.006, h + 0.012, "glow", 1.0, glow)
    for j in 8 - 2 * (k % 2): house(y, w[1], Works.out(j, 8 - 2 * (k % 2), r * 0.72, h + 0.018), 0.075, false, 1.3)
   house(y, w[1], Vector3(0, 0.14, 0), 0.32, true, 1.1)
   y.bar(Vector3(0, -0.42, 0), Vector3(0, 0.1, 0), 0.02, "dark")
   y.light(Vector3(0, -0.43, 0))
   for k in 6:
    var a = Works.out(k, 6, 0.28)
    var b = Works.out(k, 6, 0.52)
    y.bar(a, b, 0.01, "dark")
    y.light(b)
    for s in 2:
     var kind = ["hull", "team", "shell", "hide", "foil"][(k * 2 + s) % 5]
     Works.berth(y, a.lerp(b, 0.45 + 0.42 * s) + Vector3(0, 0.03 * (1 if s else -1), 0), Vector3(0, -k * TAU / 6 + PI / 2 * s, 0), 0.9 + 0.35 * ((k + s) % 3), kind)
   y.whirl = 0.12
   for k in 10: y.box(Works.out(k, 10, 0.4 + 0.02 * (k % 3), 0.05 * sin(k * 2.0) - 0.06), Vector3(0.028, 0.02, 0.02), "glow" if k % 3 == 0 else "team", Vector3(0, k, 0), glow if k % 3 == 0 else null)
   y.whirl = 0.0
   y.mist.append(["flare", Vector3(0, 0.05, 0), 1.2, Color("ffd890", 0.35)])
  "Yard":
   # Where their ships are made: ribs in the shape of a hull, and a hull half grown inside them.
   var S = load("res://src/strange.gd")
   for k in 7:
    var z = -0.42 + 0.14 * k
    var r = 0.3 * sin(PI * (k + 1.2) / 8.4) + 0.08
    for s in [-1, 1]:
     S.limb(y, w[1], Vector3(0, -r * 0.8, z), Vector3(s * r, 0.02, z), 0.022, -0.05)
     S.limb(y, w[1], Vector3(s * r, 0.02, z), Vector3(s * r * 0.35, r * 0.9, z), 0.016, 0.03)
   y.bar(Vector3(0, -0.3, -0.5), Vector3(0, -0.3, 0.5), 0.022, "dark")
   var from = S.mark(y)
   S.body(y, w[1])
   S.bend(y, from, Vector3(0.42, 0.42, 0.55))
   for s in [-1, 1]:
    house(y, w[1], Vector3(s * 0.14, -0.29, 0.36), 0.16, true, 1.2)
    for j in 3: y.light(Vector3(s * 0.1, -0.31, -0.4 + 0.3 * j))
   y.mist.append(["flare", Vector3(0, 0, 0), 1.0, Color("ffc27a", 0.35)])
  "Guard":
   # A keep that watches one star, spined on every side.
   var S = load("res://src/strange.gd")
   house(y, w[1], Vector3(0, 0.02, 0), 0.34, true, 1.5)
   house(y, w[1], Vector3(0, -0.02, 0), 0.34, true, 1.5, true)
   Works.hoop(y, 0.24, 0.05, 0.0, STUFF[w[1]], 1.0, Color(homes()[w[1]][3]))
   for k in 8:
    S.limb(y, w[1], Works.out(k, 8, 0.24), Works.out(k, 8, 0.52, 0.05 * (1 if k % 2 else -1)), 0.03, 0.04)
    if k % 2 == 0: y.turret(Works.out(k + 0.5, 8, 0.25, 0.045), 0.05, 2)
    y.orb(Works.out(k, 8, 0.24, 0.055), 0.014, "glow", 7, Vector3.ONE, Color("ff7a5a"))
  "Well":
   # They drink from their star: a great cup over the light, and stores below it.
   var S = load("res://src/strange.gd")
   for k in 12:
    var a = Works.out(k, 12, 0.1, 0.02)
    var b = Works.out(k, 12, 0.46, 0.2)
    S.limb(y, w[1], a, b, 0.02, -0.06)
    y.blade(a.lerp(b, 0.45), 0.09, b, 0.14, 0.006, "solar" if k % 2 else "team")
   y.orb(Vector3(0, 0.12, 0), 0.085, "fire", 18, Vector3.ONE, glow)
   house(y, w[1], Vector3(0, -0.02, 0), 0.4, true, 1.2, true)
   for k in 4: S.pod(y, w[1], Works.out(k + 0.5, 4, 0.17, -0.12), 0.06, 0.12)
   y.mist.append(["flare", Vector3(0, 0.12, 0), 1.1, Color(glow, 0.5)])
  "Garden":
   # A piece of the ground they came from, carried under glass.
   Works.tower(y, [[-0.2, 0.03], [-0.13, 0.2], [-0.03, 0.38], [0.0, 0.4], [0.0, 0.0001]], "rock", 22, true, Color(homes()[w[1]][3]).darkened(0.3))
   house(y, w[1], Vector3(0, 0, 0), 0.24)
   for k in range(1, 8): house(y, w[1], Works.out(k * 1.618, 7, 0.14 + 0.02 * k), 0.12 - 0.006 * k, k < 4, 1.2)
   grace(y, w[1], 0.36, 0.22, 0)
   Works.hoop(y, 0.405, 0.012, 0.0, "glow", 1.0, glow)
   for k in 5: y.sweep([Works.out(k, 5, 0.3, -0.08), Works.out(k + 0.2, 5, 0.22, -0.28), Works.out(k + 0.1, 5, 0.12, -0.42)], [0.018, 0.012, 0.002], STUFF[w[1]], 6)
   y.mist.append(["glass", Vector3.ZERO, 0.41, Color(glow, 0.09), Vector3(1, 0.85, 1)])
  "Den":
   # A den of corsairs: a hollowed rock, spiked with the masts of ships that were taken.
   var n = int(w[1])
   var red = Color("ff5a3a").lerp(y.tone, 0.4)
   for k in 4:
    var a = k * 1.9 + n
    y.orb(Vector3(cos(a) * 0.16, 0.06 * sin(k * 2.3 + n), sin(a) * 0.17) * float(k > 0), [0.24, 0.17, 0.15, 0.12][k], "rock", 11, Vector3(1.15, 0.72 + 0.1 * (k % 2), 0.95), Color("6d5f54").lerp(Color("8a7463"), 0.3 * k))
   # The mouth, lit from inside.
   y.at = Transform3D(Basis(Vector3.UP, PI + 0.5), Vector3.ZERO)
   y.lathe([[-0.31, 0.1], [-0.24, 0.13], [-0.2, 0.12]], "dark", 9, null, false)
   y.lathe([[-0.27, 0.105], [-0.27, 0.0001]], "fire", 9, red, false)
   for k in 9: y.blade(Vector3(cos(k * TAU / 9), sin(k * TAU / 9), 0) * 0.1 + Vector3(0, 0, -0.27), 0.05, Vector3(cos(k * TAU / 9), sin(k * TAU / 9), 0) * 0.04 + Vector3(0, 0, -0.38), 0.004, 0.012, "shell", Color("d8c8a8"))
   y.at = Transform3D.IDENTITY
   for k in 15:
    var way = Vector3(sin(k * 2.4) * 1.0, cos(k * 1.7 + n), cos(k * 2.4)).normalized()
    y.sweep([way * 0.15, way * (0.34 + 0.12 * fposmod(k * 0.618, 1.0))], [0.014, 0.002], "dark" if k % 3 else "team", 5)
    if k % 4 == 0: y.orb(way * 0.4, 0.013, "glow", 6, Vector3.ONE, red)
   # Broken hulls lashed on as walls.
   for k in 3 + n % 2:
    y.at = Transform3D(Basis.from_euler(Vector3(0.4 * k, k * 2.0 + n, 0.5)), Vector3(cos(k * 2.1 + n) * 0.27, 0.12 - 0.1 * k, sin(k * 2.1 + n) * 0.27))
    y.loft([[-0.16, 0.02, 0.02], [-0.06, 0.045, 0.035], [0.05, 0.05, 0.035]], ["hull", "team", "shell"][k % 3])
    y.truss(0.05, 0.19, 0.026, 3)
   y.at = Transform3D.IDENTITY
   for k in 4: y.light(Works.out(k + 0.3, 4, 0.36, 0.1 * sin(k * 3.0)))
   y.mist.append(["flare", Vector3(0.16, 0, 0.3), 0.9, Color(red, 0.4)])
