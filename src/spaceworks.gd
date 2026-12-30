extends RefCounted
## What is built beyond the planet, each thing told apart by its shape. Drawn with the tools of hullwork.gd.
## Works stand on a mast (up is +Y) and are about one across. `y.mist` holds what light alone can draw: glass, veils, beams.
const Hulls = preload("res://src/hulls.gd")
const TIER = {
0: ["Orbital bank", "Solar collector", "Radiation shield", "Fuel depot", "Belt foundry", "Orbital shipyard", "Orbital habitat", "Ice observatory", "Asteroid mine", "Surface mine", "Cloud scoop", "Ice drill", "Orbital battery", "Antimatter ring", "Dome city", "Deflector array", "Freeport", "Fleet academy", "Far-side observatory", "World gate", "Star forge", "Solar eye", "Storm crown", "Ice cathedral", "Atmosphere plant", "Orbital mirrors", "Comet harbor", "Seed vault", "Mantle engine", "Orbital sanctum", "World academy", "Gallery of worlds", "Colonial court"],
1: ["Interstellar bank", "Star cathedral", "Stellar university", "Star theater", "Regional capital", "Relay", "Starlifter", "Penrose engine", "Star nursery", "Pulsar clock", "Stellar shipyard", "Star exchange", "Bastion", "Star gate", "Star shield", "Colony hub", "Gas refinery", "Deep array", "War college", "Pulsar lighthouse", "Library of suns", "Horizon city", "Painted nebula"],
2: ["Intergalactic bank", "Void temple", "Galactic memory", "Filament gate", "Void well", "Galactic shipyard", "Void bastion", "Beacon", "Galactic archive", "Quasar tap", "Galactic bazaar", "Cradle worlds", "Void shield", "Crown of stars", "Cosmic loom", "Choir of galaxies"]}
const BULK = {}
static func has(k):
 for t in TIER: if k in TIER[t]: return true
 return false
static func tier(k):
 for t in TIER: if k in TIER[t]: return t
 return 0

static func up(p = Vector3.ZERO, turn = 0.0): return Transform3D(Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -PI / 2), p)
static func out(k, n, r, h = 0.0): return Vector3(cos(k * TAU / n) * r, h, sin(k * TAU / n) * r)
## Stand something `n` times round the mast.
static func round_(y, n, r, h, what, first = 0.0):
 for k in n:
  y.at = Transform3D(Basis(Vector3.UP, -(k + first) * TAU / n), out(k + first, n, r, h))
  what.call(k)
 y.at = Transform3D.IDENTITY
static func tower(y, row, what = "hull", sides = 20, soft = true, col = null, at = Vector3.ZERO):
 y.at = up(at)
 y.lathe(row, what, sides, col, soft)
 y.at = Transform3D.IDENTITY
static func hoop(y, r, small, h, what = "hull", flat = 1.0, col = null, sides = 48):
 y.at = up()
 y.ring(r, small, what, sides, h, flat, col)
 y.at = Transform3D.IDENTITY
static func spokes(y, n, a, b, h, thick = 0.012, what = "dark"):
 for k in n: y.bar(out(k, n, a, h), out(k, n, b, h), thick, what)
## Lit towers on a round floor, highest in the middle.
static func town(y, many, wide, high, h = 0.0, col = null):
 for k in many:
  var a = k * 2.399963
  var r = wide * sqrt((k + 0.3) / many)
  var t = high * (1.15 - r / wide) * y.rng.randf_range(0.45, 1.0)
  var w = wide * y.rng.randf_range(0.07, 0.13)
  y.box(Vector3(cos(a) * r, h + t / 2, sin(a) * r), Vector3(w, t, w * y.rng.randf_range(0.7, 1.3)), ["hull", "hull", "dark", "team", "hull", "foil"][k % 6], Vector3(0, a, 0), col if k % 3 == 0 else null)
static func mirror(y, p, r, turn, what = "foil", col = null):
 var keep = y.at
 y.at = keep * Transform3D(Basis.from_euler(turn), p)
 y.lathe([[0.0, 0.0001], [0.0, r]], what, 6, col, false)
 y.lathe([[0.004, r * 0.9], [0.012, r], [-0.004, r]], "dark", 6, null, false)
 y.at = keep
## A small craft at its berth.
static func berth(y, p, turn, size = 1.0, what = "hull"):
 var keep = y.at
 y.at = keep * Transform3D(Basis.from_euler(turn).scaled(Vector3.ONE * size), p)
 y.loft([[-0.12, 0.004, 0.004], [-0.06, 0.02, 0.016], [0.05, 0.024, 0.02], [0.08, 0.016, 0.014]], what)
 y.blade(Vector3(0.01, 0, 0.04), 0.05, Vector3(0.05, 0, 0.06), 0.02, 0.006, "team")
 y.blade(Vector3(-0.01, 0, 0.04), 0.05, Vector3(-0.05, 0, 0.06), 0.02, 0.006, "team")
 y.at = keep

static func draw(y, name):
 var t = tier(name)
 match name:
  "Solar collector":
   for k in 19:
    var p = [Vector2.ZERO] + range(6).map(func(q): return Vector2.from_angle(q * PI / 3) * 0.2) + range(12).map(func(q): return Vector2.from_angle(q * PI / 6) * (0.4 if q % 2 == 0 else 0.346))
    mirror(y, Vector3(p[k].x, p[k].y, -p[k].length_squared() * 0.55), 0.107, Vector3(p[k].y * 0.9, -p[k].x * 0.9, 0), "solar" if k % 3 else "foil")
   for k in 3: y.bar(Vector3(cos(k * TAU / 3), sin(k * TAU / 3), 0) * 0.34 + Vector3(0, 0, -0.05), Vector3(0, 0, -0.42), 0.007)
   y.orb(Vector3(0, 0, -0.42), 0.045, "fire", 12, Vector3.ONE, Color("ffd890"))
   y.lathe([[0.02, 0.03], [0.06, 0.07], [0.22, 0.07], [0.26, 0.03]], "hull", 16)
   y.lathe([[0.1, 0.072], [0.14, 0.072]], "team", 16)
   y.light(Vector3(0, 0.08, 0.2))
  "Radiation shield":
   # Coils of superconductor whose field turns the storms aside.
   for k in 3:
    y.at = Transform3D(Basis(Vector3.UP, k * PI / 3), Vector3.ZERO)
    y.ring(0.4, 0.02, "foil", 48, 0.0, 1.0)
    y.ring(0.4, 0.024, "team", 48, 0.0, 0.25)
    for j in 8: y.box(Vector3(cos(j * PI / 4 + 0.4), sin(j * PI / 4 + 0.4), 0) * 0.4, Vector3(0.06, 0.05, 0.05), "dark", Vector3(0, 0, j * PI / 4 + 0.4))
   y.at = Transform3D.IDENTITY
   tower(y, [[-0.42, 0.02], [-0.4, 0.05], [-0.1, 0.05], [-0.08, 0.1], [0.08, 0.1], [0.1, 0.05], [0.4, 0.05], [0.42, 0.02]])
   y.orb(Vector3.ZERO, 0.115, "glow", 16, Vector3(1, 0.4, 1))
   y.mist.append(["glass", Vector3.ZERO, 0.52, Color(0.5, 0.8, 1.0, 0.08)])
   y.light(Vector3(0, 0.45, 0))
  "Fuel depot":
   y.at = up()
   y.truss(-0.44, 0.44, 0.03, 10)
   y.at = Transform3D.IDENTITY
   round_(y, 4, 0.18, 0.0, func(k):
    y.orb(Vector3(0, 0.17, 0), 0.13, "foil" if k % 2 else "hull", 18)
    y.orb(Vector3(0, -0.17, 0), 0.13, "hull" if k % 2 else "foil", 18)
    y.box(Vector3(0, 0.17, 0), Vector3(0.27, 0.03, 0.27), "team")
    y.sweep([Vector3(-0.1, 0.05, 0), Vector3(0.0, 0.0, 0), Vector3(-0.1, -0.05, 0)], 0.012, "dark"))
   y.box(Vector3(0, 0.46, 0), Vector3(0.12, 0.07, 0.12), "hull")
   berth(y, Vector3(0, 0.55, 0), Vector3(0, 0.6, 0), 1.6, "foil")
   y.sweep([Vector3(0.05, 0.46, 0), Vector3(0.2, 0.5, 0.05), Vector3(0.1, 0.55, 0.05)], 0.008, "dark")
   y.wings(0.0, 0.05, 0.3, 0.12, 0.3, 3, -0.44)
   y.light(Vector3(0, -0.46, 0))
  "Belt foundry":
   Hulls.lump(y, Vector3(-0.2, -0.04, 0), 0.24, 9, Color("8a7a68"))
   y.at = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0.2, 0.0, 0))
   y.lathe([[-0.18, 0.13], [-0.14, 0.17], [0.0, 0.17], [0.1, 0.12], [0.26, 0.1]], "dark", 18)
   y.lathe([[-0.185, 0.125], [-0.17, 0.0001]], "fire", 18, Color("ff9a3a"))
   for z in [-0.08, 0.0, 0.14]: y.lathe([[z, 0.17 - 0.3 * maxf(0, z)], [z + 0.01, 0.19 - 0.3 * maxf(0, z)], [z + 0.03, 0.19 - 0.3 * maxf(0, z)], [z + 0.04, 0.17 - 0.3 * maxf(0, z)]], "team" if z == 0.0 else "hull", 18)
   y.at = Transform3D.IDENTITY
   for u in [-1, 1]:
    y.sweep([Vector3(0.1, u * 0.18, 0), Vector3(-0.1, u * 0.3, 0), Vector3(-0.32, u * 0.22, 0), Vector3(-0.36, u * 0.12, 0)], [0.02, 0.016, 0.014, 0.008], "foil", 6)
    y.blade(Vector3(0.36, u * 0.08, 0), 0.2, Vector3(0.42, u * 0.42, 0), 0.24, 0.008, "heat")
   for k in 4: y.box(Vector3(0.5, -0.06, -0.12 + 0.08 * k), Vector3(0.08, 0.05, 0.06), "fire" if k == 0 else "hull", Vector3.ZERO, Color("ffb060") if k == 0 else null)
   y.clutter(-0.12, 0.12, 0.08, 0.17, 6, 0.04)
   y.light(Vector3(0.2, 0.22, 0))
  "Orbital shipyard", "Stellar shipyard", "Galactic shipyard":
   # A cage of frames with a hull half built inside it.
   var L = [0.42, 0.48, 0.52][t]
   var frame = "foil" if t == 0 else "hull"
   for k in 5:
    var z = -L + L * k / 2.0
    y.lathe([[z - 0.014, 0.27], [z - 0.014, 0.31], [z + 0.014, 0.31], [z + 0.014, 0.27]], frame, [4, 6, 8][t], null, false)
    y.lathe([[z - 0.004, 0.268], [z + 0.004, 0.268]], "glow", [4, 6, 8][t], null, false)
   for k in 4 + 2 * t:
    var a = k * TAU / (4 + 2 * t)
    y.bar(Vector3(cos(a) * 0.3, sin(a) * 0.3, -L), Vector3(cos(a) * 0.3, sin(a) * 0.3, L), 0.014, "dark")
    if k % 2 == 0:
     y.box(Vector3(cos(a) * 0.27, sin(a) * 0.27, -0.1 + 0.12 * (k % 3)), Vector3(0.05, 0.05, 0.1), "team", Vector3(0, 0, a))
     y.bar(Vector3(cos(a) * 0.25, sin(a) * 0.25, -0.1 + 0.12 * (k % 3)), Vector3(cos(a) * 0.09, sin(a) * 0.09, -0.16 + 0.12 * (k % 3)), 0.01, "foil")
   # Plated as far as the middle, ribs from there.
   y.loft([[-L * 0.8, 0.008, 0.008], [-L * 0.45, 0.06, 0.05], [0.0, 0.1, 0.075]])
   for k in 4: y.loft([[0.05 + 0.08 * k, 0.1 - 0.008 * k, 0.075 - 0.004 * k, 0.0, 0.35], [0.062 + 0.08 * k, 0.1 - 0.008 * k, 0.075 - 0.004 * k, 0.0, 0.35]], "dark")
   y.bar(Vector3(0, -0.05, 0), Vector3(0, -0.05, 0.34), 0.012, "foil")
   for k in 5: y.orb(Vector3(0.1 * cos(k * 2.0), 0.08 * sin(k * 2.0), 0.03 + 0.07 * k), 0.01, "fire", 6)
   y.box(Vector3(0, 0.36, 0.1), Vector3(0.16, 0.08, 0.2), "hull")
   y.box(Vector3(0, 0.36, -0.002), Vector3(0.12, 0.03, 0.01), "glass")
   y.clutter(0.02, 0.2, 0.07, 0.4, 5, 0.03)
   if t < 2:
    y.twin = true
    y.wings(0.3, 0.32, 0.26, 0.2)
    y.twin = false
   for k in 4: y.light(Vector3(0.3 * (k % 2 * 2 - 1), 0.0, L * (int(k / 2) * 2 - 1)))
  "Orbital habitat":
   # A turning drum with land inside, long windows along it, and mirrors folded out to light them.
   y.at = up()
   y.spin = 0.0
   y.whirl = 0.35
   y.lathe([[-0.4, 0.03], [-0.38, 0.16], [-0.34, 0.2], [0.34, 0.2], [0.38, 0.16], [0.4, 0.03]], "hull", 30)
   for k in 3:
    var a = k * TAU / 3
    y.at = up() * Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO)
    y.box(Vector3(0.196, 0, 0), Vector3(0.02, 0.13, 0.6), "glass", Vector3.ZERO, Color("b8f59a"))
    y.box(Vector3(0.36, 0, -0.06), Vector3(0.006, 0.17, 0.62), "foil", Vector3(0, 0.5, 0), Color("dfe9f2"))
    y.bar(Vector3(0.19, 0, 0.32), Vector3(0.24, 0, 0.24), 0.008)
   y.at = up()
   for z in [-0.35, 0.35]: y.ring(0.202, 0.012, "team", 40, z)
   y.whirl = 0.0
   y.lathe([[0.4, 0.05], [0.48, 0.05], [0.5, 0.02]], "dark", 14)
   y.at = Transform3D.IDENTITY
   berth(y, Vector3(0.0, 0.53, 0.0), Vector3.ZERO, 1.0)
   y.light(Vector3(0, -0.42, 0))
  "Ice observatory":
   Hulls.lump(y, Vector3(0, -0.24, 0), 0.26, 4, Color("cfe6f2"))
   tower(y, [[-0.08, 0.16], [0.0, 0.17], [0.06, 0.15]], "hull", 20)
   tower(y, [[0.06, 0.15], [0.14, 0.12], [0.2, 0.06], [0.215, 0.0001]], "foil", 20, true, Color("dfe6ea"))
   y.at = Transform3D(Basis.from_euler(Vector3(0.9, 0.5, 0)), Vector3(0, 0.1, 0))
   y.lathe([[-0.34, 0.075], [-0.33, 0.085], [-0.1, 0.085], [-0.05, 0.06], [0.1, 0.06]], "dark", 16)
   y.lathe([[-0.3, 0.075], [-0.3, 0.0001]], "glass", 16, Color("8fc8ff"))
   y.lathe([[-0.2, 0.087], [-0.17, 0.087]], "team", 16)
   y.at = Transform3D.IDENTITY
   y.box(Vector3(-0.24, -0.05, 0.05), Vector3(0.12, 0.07, 0.1), "hull")
   y.wings(0.0, 0.16, 0.26, 0.16, 0.4, 3, 0.0)
   y.dish(Vector3(-0.24, 0.05, 0.05), 0.07, Vector3(1.0, -0.6, 0))
   y.light(Vector3(-0.24, 0.0, 0.11))
  "Asteroid mine":
   Hulls.lump(y, Vector3(0, -0.1, 0), 0.34, 21, Color("8b7762"))
   tower(y, [[0.2, 0.13], [0.24, 0.15], [0.32, 0.15], [0.36, 0.1], [0.44, 0.1], [0.46, 0.02]], "hull", 12)
   tower(y, [[0.27, 0.152], [0.3, 0.152]], "team", 12)
   round_(y, 4, 0.0, 0.0, func(k):
    y.sweep([Vector3(0.12, 0.3, 0), Vector3(0.34, 0.26, 0), Vector3(0.42, 0.02, 0), Vector3(0.33, -0.08, 0)], [0.02, 0.018, 0.016, 0.006], "foil", 6)
    y.box(Vector3(0.24, 0.36, 0), Vector3(0.09, 0.08, 0.09), ["dark", "hull"][k % 2]))
   y.whirl = 1.4
   tower(y, [[0.1, 0.03], [0.2, 0.09]], "dark", 6, false)
   y.whirl = 0.0
   for k in 6: y.box(out(k, 6.0, 0.05, 0.5 + 0.03 * k), Vector3(0.03, 0.02, 0.03), "rock")
   y.wings(0.0, 0.1, 0.3, 0.14, 0.2, 3, 0.4)
   y.light(Vector3(0, 0.48, 0))
  "Surface mine":
   # A great wheel of buckets on tracks, with a pit under it and a belt behind.
   tower(y, [[-0.3, 0.44], [-0.28, 0.42], [-0.32, 0.3], [-0.38, 0.12], [-0.38, 0.0001]], "rock", 24, true, Color("9a7f64"))
   tower(y, [[-0.36, 0.38], [-0.29, 0.46], [-0.31, 0.52]], "rock", 24, true, Color("8a705a"))
   y.box(Vector3(0.12, -0.08, 0), Vector3(0.24, 0.14, 0.18), "hull")
   y.box(Vector3(0.1, 0.02, 0), Vector3(0.12, 0.08, 0.13), "team")
   y.box(Vector3(0.035, 0.03, 0), Vector3(0.01, 0.03, 0.1), "glass")
   for s in [-1, 1]: y.box(Vector3(0.12, -0.2, s * 0.1), Vector3(0.3, 0.09, 0.06), "dark")
   for s in [-1, 1]: y.bar(Vector3(0.05, -0.03, s * 0.05), Vector3(-0.32, 0.02, s * 0.03), 0.014, "foil")
   y.bar(Vector3(0.1, 0.06, 0), Vector3(0.1, 0.22, 0), 0.014, "foil")
   for e in [Vector3(-0.32, 0.03, 0), Vector3(0.36, 0.02, 0)]: y.bar(Vector3(0.1, 0.22, 0), e, 0.006, "dark")
   y.at = Transform3D(Basis.IDENTITY, Vector3(-0.34, 0.0, 0))
   for s in [-1, 1]: y.ring(0.13, 0.014, "hull", 26, s * 0.03)
   for k in 10: y.box(Vector3(cos(k * TAU / 10), sin(k * TAU / 10), 0) * 0.145, Vector3(0.05, 0.05, 0.08), "dark", Vector3(0, 0, k * TAU / 10 + 0.4))
   for k in 5: y.bar(Vector3.ZERO, Vector3(cos(k * TAU / 5), sin(k * TAU / 5), 0) * 0.13, 0.01, "team")
   y.at = Transform3D.IDENTITY
   y.box(Vector3(0.38, -0.06, 0), Vector3(0.36, 0.02, 0.08), "dark", Vector3(0, 0, -0.35))
   y.light(Vector3(0.1, 0.24, 0))
  "Cloud scoop":
   # A kite in the high clouds that drinks through one wide mouth.
   y.lathe([[-0.42, 0.3], [-0.4, 0.32], [-0.12, 0.13], [0.12, 0.1], [0.3, 0.13], [0.36, 0.05]], "hull", 26)
   y.lathe([[-0.42, 0.3], [-0.1, 0.1], [-0.05, 0.0001]], "dark", 26)
   y.spin = 2.4
   for k in 9:
    y.at = Transform3D(Basis(Vector3.BACK, k * TAU / 9), Vector3.ZERO)
    y.blade(Vector3(0.02, 0, -0.18), 0.06, Vector3(0.18, 0, -0.2), 0.05, 0.01, "foil")
   y.spin = 0.0
   y.at = Transform3D.IDENTITY
   y.lathe([[-0.39, 0.322], [-0.34, 0.294]], "team", 26)
   y.twin = true
   y.blade(Vector3(0.1, 0.02, 0.1), 0.26, Vector3(0.52, 0.1, 0.24), 0.1, 0.03)
   y.orb(Vector3(0.24, 0.0, 0.16), 0.075, "foil", 14, Vector3(1, 1, 1.7))
   y.blade(Vector3(0.05, 0.08, 0.26), 0.16, Vector3(0.12, 0.3, 0.34), 0.08, 0.016, "team")
   y.jet(Vector3(0.24, 0.0, 0.34), 0.034, 1.4)
   y.light(Vector3(0.52, 0.1, 0.24))
  "Ice drill":
   round_(y, 3, 0.0, 0.0, func(_k):
    y.sweep([Vector3(0.12, 0.2, 0), Vector3(0.3, 0.06, 0), Vector3(0.42, -0.34, 0)], [0.03, 0.024, 0.016], "hull", 7)
    y.box(Vector3(0.42, -0.36, 0), Vector3(0.13, 0.03, 0.13), "dark")
    y.orb(Vector3(0.25, 0.26, 0), 0.085, "foil", 14))
   tower(y, [[0.06, 0.08], [0.1, 0.16], [0.28, 0.16], [0.33, 0.1], [0.42, 0.09], [0.44, 0.02]], "hull", 18)
   tower(y, [[0.16, 0.162], [0.21, 0.162]], "team", 18)
   y.whirl = 3.0
   tower(y, [[-0.46, 0.002], [-0.3, 0.06], [0.08, 0.07]], "dark", 10)
   for k in 26: y.box(out(k * 0.9, 6.0, 0.07 - 0.0015 * maxf(0, 10 - k), -0.4 + 0.018 * k), Vector3(0.05, 0.014, 0.03), "foil", Vector3(0, -k * 0.9 * TAU / 6, 0))
   y.whirl = 0.0
   for k in 9: y.box(out(k, 9.0, 0.17, -0.42), Vector3(0.06, 0.12 + 0.03 * (k % 3), 0.06), "crystal", Vector3(0.4, k, 0.3), Color("bfe8ff"))
   y.light(Vector3(0, 0.46, 0))
  "Orbital battery", "Bastion", "Void bastion":
   if t == 0:
    tower(y, [[-0.12, 0.1], [-0.08, 0.2], [0.02, 0.22], [0.05, 0.16]], "hull", 8, false)
    y.turret(Vector3(0, 0.03, 0), 0.17, 2, 1.0, 3.2)
    y.turret(Vector3(0, -0.11, 0), 0.1, 2, -1.0, 3.2)
    y.twin = true
    y.wings(0.0, 0.2, 0.32, 0.2, 0.3)
    y.light(Vector3(0.2, 0.05, 0.1))
   else:
    # A star of walls with guns at every point.
    var n = 5 + t
    tower(y, [[-0.3, 0.02], [-0.14, 0.12], [-0.08, 0.26], [0.08, 0.26], [0.14, 0.16], [0.2, 0.1], [0.4, 0.05], [0.44, 0.01]], "hull", n * 2, false)
    tower(y, [[-0.02, 0.263], [0.02, 0.263]], "glass", n * 2, false)
    round_(y, n, 0.0, 0.0, func(k):
     y.at = y.at * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3.ZERO)
     y.loft([[-0.5, 0.012, 0.03], [-0.36, 0.06, 0.07, 0.0, 0.3, 0.7], [-0.2, 0.09, 0.08, 0.0, 0.3, 0.7]], "hull" if k % 2 else "dark")
     y.box(Vector3(0, 0.0, -0.42), Vector3(0.082, 0.05, 0.05), "team")
     y.turret(Vector3(0, 0.065, -0.32), 0.05, 2 + t % 2)
     y.turret(Vector3(0, -0.065, -0.32), 0.05, 2, -1.0)
     y.light(Vector3(0, 0, -0.51)))
    y.whirl = 0.3
    hoop(y, 0.36, 0.008, 0.2, "glow")
    y.whirl = 0.0
    if t == 2: y.mist.append(["glass", Vector3.ZERO, 0.56, Color(0.7, 0.5, 1.0, 0.07)])
  "Antimatter ring":
   y.ring(0.42, 0.036, "hull", 60, 0.0, 1.0)
   y.ring(0.385, 0.01, "glow", 60, 0.0, 1.0, Color("c79bff"))
   for k in 18: y.box(Vector3(cos(k * TAU / 18), sin(k * TAU / 18), 0) * 0.42, Vector3(0.09, 0.045, 0.09), ["team", "dark", "foil"][k % 3], Vector3(0, 0, k * TAU / 18))
   for k in 3: y.bar(Vector3(cos(k * TAU / 3), sin(k * TAU / 3), 0) * 0.1, Vector3(cos(k * TAU / 3), sin(k * TAU / 3), 0) * 0.39, 0.014)
   y.lathe([[-0.16, 0.03], [-0.13, 0.09], [0.13, 0.09], [0.16, 0.03]], "foil", 16)
   y.orb(Vector3.ZERO, 0.098, "fire", 14, Vector3(1, 1, 0.35), Color("c79bff"))
   y.spin = 5.0
   for k in 3: y.orb(Vector3(cos(k * TAU / 3), sin(k * TAU / 3), 0) * 0.385, 0.018, "fire", 8, Vector3.ONE, Color("e0c0ff"))
   y.spin = 0.0
   y.light(Vector3(0, 0.46, 0))
  "Dome city", "Colony hub", "Regional capital", "Colonial court":
   var domes = {"Dome city": [[0.0, 0.0, 0.25], [0.31, 0.02, 0.13], [-0.17, 0.27, 0.13], [-0.18, -0.26, 0.12]], "Colony hub": [[0.0, 0.0, 0.2], [0.3, 0.0, 0.14], [-0.15, 0.26, 0.14], [-0.15, -0.26, 0.14]], "Regional capital": [[0.0, 0.0, 0.32]], "Colonial court": [[0.0, 0.0, 0.24]]}[name]
   tower(y, [[-0.3, 0.02], [-0.2, 0.1], [-0.08, 0.34], [-0.04, 0.47], [-0.01, 0.48], [0.0, 0.44]], "hull" if name != "Dome city" else "dark", 32)
   tower(y, [[-0.035, 0.476], [-0.02, 0.482]], "glass", 32)
   tower(y, [[0.0, 0.44], [0.0, 0.0001]], "rock", 32, true, Color("5f8f58"))
   for e in domes:
    var c = Vector3(e[0], 0.0, e[1])
    y.at = Transform3D(Basis.IDENTITY, c)
    town(y, 30 if e[2] > 0.18 else 12, e[2] * 0.8, e[2] * (1.05 if name != "Regional capital" else 1.4), 0.0)
    y.at = up(c)
    y.ring(e[2], 0.014, "team" if e == domes[0] else "dark", 34)
    y.at = Transform3D.IDENTITY
    if name in ["Dome city", "Colony hub"]: y.mist.append(["glass", c, e[2], Color(0.6, 0.9, 1.0, 0.2)])
   if name == "Colony hub": round_(y, 6, 0.5, -0.02, func(k): berth(y, Vector3(0.06, 0, 0), Vector3(0, PI / 2, 0), 1.2, ["hull", "foil", "team"][k % 3]))
   if name == "Regional capital":
    tower(y, [[0.0, 0.08], [0.3, 0.05], [0.34, 0.07], [0.36, 0.05], [0.62, 0.004]], "foil", 10)
    y.whirl = 0.25
    hoop(y, 0.42, 0.01, 0.2, "glow")
    y.whirl = 0.0
   if name == "Colonial court":
    round_(y, 10, 0.26, 0.0, func(_k):
     y.box(Vector3(0, 0.1, 0), Vector3(0.03, 0.2, 0.03), "hull"))
    tower(y, [[0.2, 0.3], [0.23, 0.3], [0.24, 0.2], [0.34, 0.12], [0.37, 0.0001]], "foil", 24)
   y.light(Vector3(0, 0.4 if name != "Regional capital" else 0.64, 0))
  "Deflector array", "Star shield", "Void shield":
   var r = 0.5
   for k in 12 if t else 6:
    var n = 12 if t else 6
    var h = 1.0 - 2.0 * (k + 0.5) / n
    var a = k * 2.399963
    var p = Vector3(cos(a) * sqrt(1 - h * h), h, sin(a) * sqrt(1 - h * h))
    y.at = Transform3D(Basis.looking_at(p, Vector3.RIGHT if absf(p.y) > 0.9 else Vector3.UP), p * r)
    y.lathe([[-0.05, 0.03], [-0.03, 0.075], [0.02, 0.06], [0.06, 0.02]], "hull", 6 if t < 2 else 4, null, false)
    y.lathe([[-0.052, 0.028], [-0.06, 0.0001]], "fire", 6)
    y.lathe([[-0.012, 0.074], [0.004, 0.068]], "team", 6, null, false)
    for q in 3: y.blade(Vector3(cos(q * TAU / 3), sin(q * TAU / 3), 0) * 0.05, 0.05, Vector3(cos(q * TAU / 3), sin(q * TAU / 3), 0) * 0.15, 0.03, 0.006, "solar" if t == 0 else "heat")
   y.at = Transform3D.IDENTITY
   for k in 3:
    y.at = Transform3D(Basis.from_euler(Vector3(k * PI / 3, 0, k * 0.9)), Vector3.ZERO)
    y.ring(r, 0.0035, "glow", 60)
   y.at = Transform3D.IDENTITY
   y.mist.append(["glass", Vector3.ZERO, r * 1.0, Color([Color("8fdcff"), Color("58e6ff"), Color("bd86ff")][t], 0.07)])
  "Orbital bank", "Interstellar bank", "Intergalactic bank":
   # A golden vault held in armored ribs, with a ring of strongrooms round it. Greater banks have more rings.
   y.orb(Vector3.ZERO, 0.17 + 0.03 * t, "foil", 24, Vector3.ONE, Color("e2b95a"))
   tower(y, [[-0.46, 0.01], [-0.4, 0.05], [-0.26, 0.06], [-0.2, 0.12], [-0.14, 0.15]], "hull", 16)
   tower(y, [[0.14, 0.15], [0.2, 0.12], [0.26, 0.06], [0.4, 0.04], [0.48, 0.004]], "hull", 16)
   for f in t + 1:
    var h = (f - t * 0.5) * 0.16
    var r = 0.36 + 0.05 * int(f * 2 == t)
    y.whirl = 0.1 * (1 if f % 2 else -1)
    tower(y, [[h - 0.03, r - 0.03], [h - 0.03, r + 0.02], [h + 0.03, r + 0.02], [h + 0.03, r - 0.03]], "hull", 32)
    tower(y, [[h - 0.008, r + 0.021], [h + 0.008, r + 0.021]], "glass", 32)
    spokes(y, 6, 0.12, r - 0.02, h, 0.012)
    round_(y, 8, r + 0.03, h, func(k): y.box(Vector3.ZERO, Vector3(0.07, 0.08, 0.07), "foil" if k % 2 else "dark", Vector3.ZERO, Color("d8b060") if k % 2 else Color.WHITE))
   y.whirl = 0.0
   for k in 4: y.light(Vector3(0, 0.44 - 0.28 * k, 0) + out(k, 4.0, 0.08))
  "Freeport", "Star exchange", "Galactic bazaar":
   # Floors of docks one above another, with ships of every kind drawn up at them.
   tower(y, [[-0.46, 0.01], [-0.42, 0.05], [-0.3, 0.07], [0.36, 0.07], [0.42, 0.1], [0.46, 0.08], [0.48, 0.02]], "hull", 16)
   var paints = [Color("c98a3a"), Color("b0503a"), Color("4f7a62"), Color("5a6aa8"), Color("8a9098")]
   var floors = [[-0.24, 0.3], [0.02, 0.4], [0.26, 0.28]] if t < 2 else [[-0.3, 0.24], [-0.1, 0.4], [0.1, 0.44], [0.3, 0.26]]
   for f in floors.size():
    var h = floors[f][0]
    var r = floors[f][1]
    y.whirl = 0.12 * (1 if f % 2 else -1) if t else 0.0
    tower(y, [[h - 0.02, r - 0.09], [h - 0.02, r], [h, r + 0.012], [h + 0.02, r], [h + 0.02, r - 0.09]], "dark" if f % 2 else "hull", 30)
    tower(y, [[h - 0.006, r + 0.013], [h + 0.006, r + 0.013]], "glass", 30)
    spokes(y, 6, 0.06, r - 0.08, h, 0.014)
    round_(y, 7, r + 0.08, h, func(k):
     if (k + f) % 7 != 3: berth(y, Vector3.ZERO, Vector3(0, PI / 2 * (1 if k % 2 else -1), 0), 0.9 + 0.3 * (k % 3), "hull")
     y.box(Vector3(-0.09, 0.03, 0.05), Vector3(0.05, 0.04, 0.05), "hull", Vector3.ZERO, paints[(k + f) % 5]), 0.3 * f)
   y.whirl = 0.0
   if t == 1:
    for k in 5: y.at = Transform3D(Basis.from_euler(Vector3(0.2 * k, k, 0)), Vector3(0, 0.52, 0)); y.ring(0.07, 0.006, "foil", 24); y.at = Transform3D.IDENTITY
   if t == 2: y.orb(Vector3(0, 0.54, 0), 0.07, "fire", 14, Vector3.ONE, Color("ffd890"))
   for k in 4: y.light(Vector3(0, 0.5 - 0.32 * k, 0) + out(k, 4.0, 0.09))
  "Fleet academy", "War college":
   # A star-shaped fort with a parade of craft over it.
   var n = 5 if t == 0 else 6
   tower(y, [[-0.2, 0.05], [-0.1, 0.22], [-0.04, 0.42], [0.0, 0.43], [0.02, 0.4], [0.02, 0.0001]], "hull", n * 2, false)
   tower(y, [[-0.03, 0.424], [-0.01, 0.43]], "glass", n * 2, false)
   round_(y, n, 0.3, 0.0, func(k):
    y.at = y.at * up()
    y.lathe([[0.0, 0.06], [0.12, 0.05], [0.14, 0.065], [0.17, 0.065], [0.19, 0.03], [0.34, 0.003]], "hull" if k % 2 else "dark", 8)
    y.lathe([[0.145, 0.067], [0.165, 0.067]], "glass", 8)
    y.at = Transform3D(Basis(Vector3.UP, -k * TAU / n), out(k, float(n), 0.3, 0.0))
    y.box(Vector3(0.02, 0.07, 0), Vector3(0.07, 0.08, 0.03), "team"))
   tower(y, [[0.02, 0.14], [0.1, 0.12], [0.12, 0.16], [0.17, 0.15], [0.22, 0.08], [0.5, 0.004]], "foil" if t == 0 else "hull", 12)
   tower(y, [[0.125, 0.161], [0.16, 0.155]], "glass", 12)
   y.whirl = 0.5
   round_(y, 6, 0.36, 0.34, func(k): berth(y, Vector3.ZERO, Vector3(0, PI, 0), 0.9, "hull" if k % 2 else "team"))
   y.whirl = 0.0
   y.light(Vector3(0, 0.52, 0))
  "Far-side observatory", "Deep array", "Relay":
   var set_ = {"Far-side observatory": [[Vector3(0.0, 0.0, 0.05), 0.3], [Vector3(0.36, -0.1, -0.2), 0.14], [Vector3(-0.36, -0.1, -0.2), 0.14]], "Deep array": [[Vector3(0.3, 0.05, 0), 0.24], [Vector3(-0.15, 0.05, 0.27), 0.24], [Vector3(-0.15, 0.05, -0.27), 0.24]], "Relay": [[Vector3(0, 0.3, 0), 0.24], [Vector3(0, -0.3, 0), 0.24]]}[name]
   for k in set_.size():
    var e = set_[k]
    var lean = Vector3(0.75, 0.35, 0) if name != "Relay" else Vector3(PI / 2 if k == 0 else -PI / 2, 0, 0)
    y.dish(e[0], e[1], lean)
    if name != "Relay":
     y.at = Transform3D(Basis.from_euler(lean), e[0])
     y.lathe([[0.0, e[1] * 0.25], [e[1] * 0.35, e[1] * 0.2]], "dark", 10)
     for q in 8: y.bar(Vector3(cos(q * PI / 4), sin(q * PI / 4), 0) * e[1] * 0.2 + Vector3(0, 0, e[1] * 0.12), Vector3(cos(q * PI / 4) * 0.8, sin(q * PI / 4) * 0.8, -0.24) * e[1], 0.005)
     y.at = Transform3D.IDENTITY
     if t == 0:
      for s in [-1, 1]: y.bar(e[0] + Vector3(s * e[1] * 0.4, -e[1] * 1.0, 0.06), e[0] + Vector3(0, -0.04, 0.06), e[1] * 0.06, "foil")
     else: y.bar(Vector3.ZERO, e[0] * 0.95, 0.016, "foil")
   if name == "Far-side observatory":
    tower(y, [[-0.36, 0.5], [-0.31, 0.44], [-0.3, 0.3], [-0.31, 0.0001]], "rock", 26, true, Color("8d8a86"))
    y.box(Vector3(0.14, -0.26, 0.2), Vector3(0.16, 0.08, 0.1), "hull")
    y.box(Vector3(0.14, -0.26, 0.252), Vector3(0.12, 0.025, 0.004), "glass")
    y.box(Vector3(-0.12, -0.27, 0.22), Vector3(0.1, 0.06, 0.08), "team")
   else:
    tower(y, [[-0.2, 0.02], [-0.14, 0.09], [0.14, 0.09], [0.2, 0.02]], "hull", 12)
    tower(y, [[-0.03, 0.093], [0.03, 0.093]], "team", 12)
    if name == "Relay":
     y.whirl = 0.6
     hoop(y, 0.24, 0.012, 0.0, "foil")
     spokes(y, 4, 0.08, 0.24, 0.0, 0.008)
     y.whirl = 0.0
     y.twin = true
     y.wings(0.0, 0.26, 0.24, 0.16)
     y.twin = false
   y.light(Vector3(0, 0.12, 0.12))
  "World gate", "Star gate", "Filament gate":
   # A ring with nine locks, set up on edge, and a sheet of light that ripples like water when it is open.
   var n = [9, 9, 12][t]
   y.lathe([[-0.05, 0.43], [-0.07, 0.47], [-0.07, 0.55], [-0.03, 0.59], [0.03, 0.59], [0.07, 0.55], [0.07, 0.47], [0.05, 0.43], [-0.05, 0.43]], "hull" if t != 1 else "dark", 54)
   y.ring(0.43, 0.012, "glow", 60)
   y.spin = 0.25
   y.lathe([[-0.082, 0.48], [-0.082, 0.52]], "foil", 54)
   for k in 36: y.box(Vector3(cos(k * TAU / 36), sin(k * TAU / 36), 0) * 0.5 + Vector3(0, 0, -0.084), Vector3(0.022, 0.012, 0.008), "dark", Vector3(0, 0, k * TAU / 36))
   y.spin = 0.0
   for k in n:
    var a = k * TAU / n + PI / 2
    var o = Vector3(cos(a), sin(a), 0)
    y.at = Transform3D(Basis(Vector3.BACK, a - PI / 2), o * 0.58)
    y.loft([[-0.1, 0.03, 0.03], [-0.05, 0.06, 0.05], [0.05, 0.06, 0.05], [0.1, 0.03, 0.03]], "team" if k % 3 == 0 else "hull")
    y.box(Vector3(0, -0.03, -0.1), Vector3(0.03, 0.05, 0.02), "fire", Vector3.ZERO, Color("ffb35a") if t == 0 else null)
    if t == 2: y.blade(Vector3(0, 0.05, 0), 0.1, Vector3(0, 0.22, 0), 0.02, 0.02, "dark")
    y.at = Transform3D.IDENTITY
   y.mist.append(["veil", 0.9, [Color("58c8ff"), Color("5fe0e8"), Color("b07aff")][t]])
   y.light(Vector3(0, 0.68, 0))
  "Star forge":
   for k in 3: hoop(y, 0.5 - 0.09 * k, 0.03, 0.16 * k, ["dark", "foil", "hull"][k], 0.8)
   for k in 3: hoop(y, 0.5 - 0.09 * k - 0.028, 0.006, 0.16 * k, "glow", 1.0, Color("ffb35a"))
   round_(y, 8, 0.0, 0.0, func(k):
    y.sweep([Vector3(0.52, -0.02, 0), Vector3(0.46, 0.16, 0), Vector3(0.33, 0.34, 0), Vector3(0.12, 0.44, 0)], [0.022, 0.02, 0.016, 0.012], "hull", 6)
    y.box(Vector3(0.56, 0, 0), Vector3(0.12, 0.08, 0.15), "hull" if k % 2 else "team")
    y.box(Vector3(0.625, 0, 0), Vector3(0.01, 0.03, 0.1), "glass")
    y.blade(Vector3(0.52, 0.04, 0), 0.02, Vector3(0.66, 0.2, 0), 0.02, 0.08, "heat")
    y.light(Vector3(0.62, 0.06, 0)))
   tower(y, [[0.36, 0.16], [0.42, 0.12], [0.5, 0.1], [0.54, 0.02]], "dark", 16)
   tower(y, [[-0.95, 0.02], [-0.5, 0.03], [0.0, 0.06], [0.2, 0.12]], "fire", 14, true, Color("ffb35a"))
   y.orb(Vector3(0, 0.18, 0), 0.14, "fire", 18, Vector3.ONE, Color("ffd08a"))
   y.mist.append(["flare", Vector3(0, 0.12, 0), 1.3, Color(1.0, 0.6, 0.25, 0.5)])
  "Solar eye":
   y.lathe([[-0.04, 0.4], [-0.08, 0.44], [-0.06, 0.54], [0.06, 0.54], [0.08, 0.44], [0.04, 0.4], [-0.04, 0.4]], "foil", 54)
   y.ring(0.4, 0.008, "glow", 54)
   y.spin = 0.12
   for k in 24:
    y.at = Transform3D(Basis(Vector3.BACK, k * TAU / 24), Vector3.ZERO)
    y.blade(Vector3(0, 0.55, 0), 0.05, Vector3(0, 0.76 if k % 2 else 0.68, 0.06), 0.03, 0.012, "team" if k % 6 == 0 else ("hull" if k % 2 else "foil"))
   y.at = Transform3D.IDENTITY
   y.spin = 0.0
   for k in 3: y.bar(Vector3(cos(k * TAU / 3) * 0.44, sin(k * TAU / 3) * 0.44, -0.04), Vector3(cos(k * TAU / 3) * 0.09, sin(k * TAU / 3) * 0.09, -0.34), 0.012, "hull")
   y.lathe([[-0.42, 0.05], [-0.4, 0.09], [-0.3, 0.09], [-0.26, 0.04]], "dark", 16)
   y.lathe([[-0.255, 0.05], [-0.25, 0.0001]], "fire", 16)
   y.lathe([[0.1, 0.02], [0.03, 0.2], [-0.03, 0.39]], "foil", 40, Color("dfe8f0"))
   y.mist.append(["glass", Vector3.ZERO, 0.36, Color(0.5, 0.8, 1.0, 0.16), Vector3(1, 1, 0.3)])
   y.light(Vector3(0, 0, -0.44))
  "Storm crown", "Crown of stars":
   hoop(y, 0.48, 0.035, 0.0, "foil", 1.3)
   hoop(y, 0.455, 0.012, 0.03, "glow")
   for k in 12:
    var tall = k % 2 == 0
    y.at = Transform3D(Basis(Vector3.UP, -k * TAU / 12), out(k, 12.0, 0.49))
    y.sweep([Vector3.ZERO, Vector3(0.05, 0.12, 0), Vector3(0.03, 0.3 if tall else 0.18, 0)], [0.035, 0.022, 0.004], "foil", 6)
    y.box(Vector3(0.03, 0.02, 0), Vector3(0.05, 0.06, 0.06), "team" if tall else "crystal")
    if t == 0 and tall:
     y.sway = 0.01
     y.blade(Vector3(0.05, 0.3, 0), 0.02, Vector3(0.12, 0.46, 0), 0.14, 0.006, "solar")
     y.sway = 0.0
    y.at = Transform3D.IDENTITY
    y.mist.append(["flare", out(k, 12.0, 0.52, 0.34 if tall else 0.22), 0.34 if t else 0.16, [Color("bcd4ff"), Color("ffe6b0"), Color("ffb0c8")][k % 3] if t else Color("9fd8ff")])
   if t == 0:
    for k in 5: y.sweep([out(k, 5.0, 0.44), out(k + 0.3, 5.0, 0.25, -0.1), out(k + 0.5, 5.0, 0.1, -0.3), Vector3(0, -0.46, 0)], [0.008, 0.007, 0.006, 0.004], "glow", 5)
  "Ice cathedral", "Star cathedral", "Orbital sanctum", "Void temple":
   var ice = [Color("bfe8ff"), Color("ffe2a8"), Color("cfa8ff")][t]
   var stuff = "crystal" if name == "Ice cathedral" else "hull"
   var n = {"Ice cathedral": 14, "Star cathedral": 12, "Orbital sanctum": 6, "Void temple": 9}[name]
   for k in n:
    var a = k * 2.399963 if name == "Ice cathedral" else k * TAU / n
    var r = 0.075 * sqrt(k) if name == "Ice cathedral" else 0.26
    var h = (0.95 - r * 1.9) if name == "Ice cathedral" else (0.62 if k % 2 == 0 else 0.42)
    y.at = up(Vector3(cos(a) * r, -0.3, sin(a) * r))
    y.lathe([[0.0, 0.05], [h * 0.55, 0.04], [h * 0.6, 0.05], [h, 0.002]], stuff, 6, ice if stuff == "crystal" else null, false)
    y.at = Transform3D.IDENTITY
    if name != "Ice cathedral":
     # Buttresses that lean in on a nave of light.
     y.sweep([Vector3(cos(a) * 0.42, -0.3, sin(a) * 0.42), Vector3(cos(a) * 0.36, -0.02, sin(a) * 0.36), Vector3(cos(a) * 0.12, 0.2, sin(a) * 0.12)], [0.02, 0.018, 0.012], "foil", 6)
   if name != "Ice cathedral":
    tower(y, [[-0.36, 0.1], [-0.32, 0.46], [-0.3, 0.46], [-0.3, 0.0001]], "dark", 24)
    tower(y, [[-0.3, 0.16], [0.08, 0.14], [0.12, 0.17], [0.3, 0.09], [0.66, 0.003]], "hull", 12, false)
    tower(y, [[-0.2, 0.158], [0.04, 0.146]], "glass", 12, false, ice)
   else: Hulls.lump(y, Vector3(0, -0.4, 0), 0.3, 13, Color("cfe6f2"))
   y.lathe([[-0.18, 0.1], [-0.18, 0.0001]], "fire", 20, Color("ffb0e0") if t == 0 else ice)
   y.ring(0.105, 0.012, "foil", 26, -0.18)
   y.whirl = 0.3
   hoop(y, 0.3, 0.006, 0.34, "glow", 1.0, ice)
   y.whirl = 0.0
   if name == "Void temple":
    y.whirl = -0.4
    for k in 6: y.box(out(k, 6.0, 0.42, 0.3 + 0.06 * (k % 2)), Vector3(0.06, 0.16, 0.02), "dark", Vector3(0, -k * TAU / 6, 0))
    y.whirl = 0.0
   y.mist.append(["flare", Vector3(0, 0.1, 0), 1.1, Color(ice, 0.3)])
   y.light(Vector3(0, 0.68, 0))
  "Atmosphere plant":
   tower(y, [[-0.34, 0.44], [-0.3, 0.44], [-0.28, 0.4], [-0.28, 0.0001]], "dark", 24)
   round_(y, 3, 0.2, -0.28, func(k):
    y.at = y.at * up()
    y.lathe([[0.0, 0.15], [0.14, 0.11], [0.3, 0.1], [0.42, 0.13], [0.42, 0.11], [0.3, 0.085]], "hull", 22)
    y.lathe([[0.2, 0.108], [0.25, 0.104]], "team", 22)
    y.lathe([[0.36, 0.1], [0.36, 0.0001]], "glow", 18)
    y.at = Transform3D.IDENTITY
    y.mist.append(["flare", out(k, 3.0, 0.2, 0.26), 0.4, Color(0.75, 0.95, 1.0, 0.45)]))
   round_(y, 3, 0.32, -0.2, func(_k):
    y.orb(Vector3.ZERO, 0.09, "foil", 14)
    y.sweep([Vector3(-0.02, 0.06, 0), Vector3(-0.1, 0.2, 0), Vector3(-0.26, 0.14, 0)], 0.014, "dark"), 0.5)
   y.light(Vector3(0.4, -0.24, 0))
  "Orbital mirrors":
   for k in 7:
    var a = k * TAU / 6
    var p = Vector3.ZERO if k == 6 else Vector3(cos(a), sin(a), 0) * 0.32
    y.sway = 0.003
    mirror(y, p + Vector3(0, 0, -p.length_squared() * 0.8), 0.17, Vector3(p.y * 0.9, -p.x * 0.9, 0), "foil", Color("dfe9f4") if k % 2 else Color("ffe0a0"))
    y.sway = 0.0
    if k < 6: y.bar(Vector3(0, 0, 0.1), p + Vector3(0, 0, -0.06), 0.006)
   y.lathe([[0.03, 0.03], [0.08, 0.08], [0.2, 0.08], [0.24, 0.03]], "hull", 12)
   y.lathe([[0.11, 0.082], [0.15, 0.082]], "team", 12)
   y.mist.append(["flare", Vector3(0, 0, -0.5), 0.5, Color(1.0, 0.9, 0.6, 0.7)])
   y.light(Vector3(0, 0.09, 0.2))
  "Comet harbor":
   # A comet held in a dock and melted down for its water.
   Hulls.lump(y, Vector3(0, 0, -0.12), 0.2, 6, Color("d6ecf6"))
   for k in 4:
    var a = k * PI / 2 + PI / 4
    var o = Vector3(cos(a), sin(a), 0)
    y.sweep([o * 0.1 + Vector3(0, 0, 0.26), o * 0.34 + Vector3(0, 0, 0.14), o * 0.34 + Vector3(0, 0, -0.16), o * 0.16 + Vector3(0, 0, -0.3)], [0.026, 0.022, 0.018, 0.008], "hull", 7)
    y.box(o * 0.35 + Vector3(0, 0, 0.0), Vector3(0.06, 0.06, 0.12), "team", Vector3(0, 0, a))
    y.orb(o * 0.18 + Vector3(0, 0, 0.36), 0.09, "foil" if k % 2 else "glass", 14, Vector3.ONE, null if k % 2 else Color("6fb8ff"))
   y.ring(0.34, 0.014, "dark", 40, 0.0)
   y.lathe([[0.18, 0.05], [0.24, 0.12], [0.44, 0.12], [0.48, 0.04]], "hull", 14)
   y.mist.append(["flare", Vector3(0, 0, -0.42), 0.8, Color(0.7, 0.92, 1.0, 0.45)])
   y.light(Vector3(0, 0.13, 0.4))
  "Seed vault", "Star nursery":
   var green = Color("a8f08a") if t == 0 else Color("ffb0e8")
   tower(y, [[-0.42, 0.02], [-0.36, 0.08], [-0.3, 0.09], [0.3, 0.09], [0.36, 0.08], [0.42, 0.02]], "hull", 14)
   for f in 3:
    round_(y, 6, 0.0, -0.22 + 0.22 * f, func(k):
     y.bar(Vector3(0.08, 0, 0), Vector3(0.22, 0.02, 0), 0.014, "foil")
     y.orb(Vector3(0.28, 0.02, 0), 0.075, "glass", 12, Vector3(1, 1.25, 1), green if (k + f) % 3 else Color("ffe08a"))
     y.box(Vector3(0.28, -0.06, 0), Vector3(0.09, 0.03, 0.09), "dark" if k % 2 else "team"), 0.5 * (f % 2))
   if t == 1: y.mist.append(["flare", Vector3.ZERO, 1.5, Color(1.0, 0.5, 0.8, 0.35)])
   y.light(Vector3(0, 0.44, 0))
  "Mantle engine":
   round_(y, 4, 0.0, 0.0, func(k):
    y.sweep([Vector3(0.1, 0.3, 0), Vector3(0.36, 0.24, 0), Vector3(0.44, -0.4, 0)], [0.035, 0.03, 0.024], "hull", 7)
    y.box(Vector3(0.44, -0.42, 0), Vector3(0.16, 0.04, 0.16), "dark")
    y.box(Vector3(0.36, 0.26, 0), Vector3(0.12, 0.1, 0.12), "team" if k % 2 else "foil"))
   tower(y, [[0.46, 0.06], [0.42, 0.14], [0.26, 0.17], [0.12, 0.17], [0.06, 0.12]], "hull", 18)
   y.whirl = 1.2
   for k in 4: tower(y, [[0.06 - 0.1 * k, 0.12 - 0.02 * k], [0.02 - 0.1 * k, 0.135 - 0.024 * k], [-0.03 - 0.1 * k, 0.1 - 0.02 * k]], "foil" if k % 2 else "dark", 6, false)
   y.whirl = 0.0
   tower(y, [[-0.5, 0.03], [-0.1, 0.035]], "fire", 10, true, Color("ff7a3a"))
   hoop(y, 0.2, 0.014, -0.42, "fire", 1.0, Color("ff7a3a"))
   y.mist.append(["flare", Vector3(0, -0.44, 0), 0.9, Color(1.0, 0.4, 0.15, 0.55)])
   y.light(Vector3(0, 0.48, 0))
  "World academy", "Stellar university", "Galactic archive", "Library of suns", "Galactic memory":
   # Shelves of light wound round a mast: the more there is to know, the taller.
   var n = {"World academy": 14, "Stellar university": 22, "Galactic archive": 30, "Library of suns": 40, "Galactic memory": 26}[name]
   var high = {"World academy": 0.5, "Stellar university": 0.7, "Galactic archive": 0.9, "Library of suns": 1.05, "Galactic memory": 0.6}[name]
   var tints = [Color("ffe0a0"), Color("a8e8ff"), Color("ffc0e0"), Color("c8ffb8")]
   y.whirl = 0.15
   for k in n:
    var a = k * 0.42
    var h = -high / 2 + high * k / n
    var wide = 0.32 if name != "Galactic memory" else 0.2 + 0.2 * sin(k * PI / n)
    for s in (2 if name != "World academy" else 3):
     var b = a + s * TAU / (2 if name != "World academy" else 3)
     y.at = Transform3D(Basis(Vector3.UP, -b), Vector3(cos(b) * wide, h, sin(b) * wide))
     y.box(Vector3.ZERO, Vector3(0.13, 0.034, 0.07), ["hull", "team", "dark", "foil"][(k + s) % 4])
     y.box(Vector3(0.067, 0, 0), Vector3(0.004, 0.02, 0.055), "glass", Vector3.ZERO, tints[(k * 3 + s) % 4])
     y.bar(Vector3(-0.065, 0, 0), Vector3(-wide + 0.03, 0, 0), 0.004, "dark")
   y.at = Transform3D.IDENTITY
   y.whirl = 0.0
   tower(y, [[-high / 2 - 0.06, 0.03], [high / 2 + 0.06, 0.03]], "glow", 10)
   for s in [-1, 1]: tower(y, [[s * (high / 2 + 0.05), 0.24], [s * (high / 2 + 0.08), 0.22], [s * (high / 2 + 0.13), 0.06], [s * (high / 2 + 0.2), 0.004]], "hull", 18)
   for s in [-1, 1]: tower(y, [[s * (high / 2 + 0.05), 0.24], [s * (high / 2 + 0.05), 0.0001]], "dark", 18)
   y.light(Vector3(0, high / 2 + 0.22, 0))
  "Gallery of worlds", "Star theater":
   # Rows of seats, or halls of pictures, round an open floor where the show hangs in the air.
   for k in 4:
    var r = 0.24 + 0.075 * k
    y.at = up()
    y.lathe([[-0.16 + 0.07 * k, r], [-0.12 + 0.07 * k, r], [-0.12 + 0.07 * k, r + 0.075], [-0.16 + 0.07 * k, r + 0.08]], "hull" if k % 2 else "dark", 40, null, false, 0.75 if t else 1.0)
    y.lathe([[-0.115 + 0.07 * k, r + 0.004], [-0.115 + 0.07 * k, r + 0.014]], "glow", 40, null, false, 0.75 if t else 1.0)
    y.at = Transform3D.IDENTITY
   tower(y, [[-0.3, 0.03], [-0.2, 0.12], [-0.16, 0.24], [-0.15, 0.0001]], "foil", 24)
   y.whirl = 0.3
   for k in 5: y.orb(out(k, 5.0, 0.13, 0.1 + 0.06 * (k % 3)), 0.035 + 0.012 * (k % 3), "glass", 12, Vector3.ONE, [Color("6fc0ff"), Color("ffb070"), Color("8fe08a"), Color("e0a0ff"), Color("ffe08a")][k])
   y.whirl = 0.0
   if t: round_(y, 6, 0.55, 0.12, func(k): y.box(Vector3.ZERO, Vector3(0.03, 0.3, 0.05), "team" if k % 2 else "foil"), 0.0)
   y.mist.append(["flare", Vector3(0, 0.12, 0), 0.8, Color(1.0, 0.9, 0.75, 0.4)])
   y.light(Vector3(0, -0.32, 0))
  "Starlifter":
   for k in 3: hoop(y, 0.3 + 0.07 * k, 0.026, -0.3 + 0.2 * k, ["foil", "hull", "dark"][k])
   for k in 3: hoop(y, 0.272 + 0.07 * k, 0.006, -0.3 + 0.2 * k, "glow", 1.0, Color("ffb35a"))
   round_(y, 6, 0.0, 0.0, func(k):
    y.sweep([Vector3(0.3, -0.34, 0), Vector3(0.4, -0.06, 0), Vector3(0.44, 0.14, 0), Vector3(0.2, 0.34, 0)], [0.012, 0.016, 0.018, 0.02], "hull", 6)
    y.orb(Vector3(0.24, 0.36, 0), 0.075, "team" if k % 2 else "foil", 12))
   tower(y, [[-0.7, 0.01], [-0.2, 0.05], [0.1, 0.05], [0.3, 0.09]], "fire", 14, true, Color("ffc070"))
   tower(y, [[0.28, 0.14], [0.4, 0.14], [0.46, 0.05]], "dark", 14)
   y.mist.append(["flare", Vector3(0, -0.3, 0), 1.0, Color(1.0, 0.6, 0.25, 0.45)])
   y.light(Vector3(0, 0.48, 0))
  "Penrose engine", "Void well", "Horizon city":
   if name != "Horizon city":
    y.orb(Vector3.ZERO, 0.14, "dark", 20, Vector3.ONE, Color("020203"))
    y.whirl = 0.9
    tower(y, [[0.0, 0.17], [0.0, 0.3]], "fire", 48, true, Color("ff9a4a") if t == 1 else Color("b07aff"))
    y.whirl = 0.0
   y.whirl = -0.2
   hoop(y, 0.48, 0.04 if name != "Horizon city" else 0.055, 0.0, "hull", 1.0)
   hoop(y, 0.436 if name != "Horizon city" else 0.42, 0.008, 0.0, "glow", 1.0, Color("ffb35a") if t == 1 else null)
   if name == "Horizon city":
    for k in 70:
     var h = y.rng.randf_range(0.05, 0.26) * (0.6 + 0.4 * sin(k * 0.27))
     y.at = Transform3D(Basis(Vector3.UP, -k * TAU / 70), out(k, 70.0, 0.44 + 0.035 * (k % 3), 0.03))
     y.box(Vector3(0, h / 2, 0), Vector3(0.026, h, 0.028), ["hull", "dark", "hull", "team", "foil"][k % 5])
     if k % 4 == 0: y.box(Vector3(0, -h / 3 - 0.03, 0), Vector3(0.03, h * 0.6, 0.03), "dark")
    y.at = Transform3D.IDENTITY
    y.mist.append(["flare", Vector3.ZERO, 1.2, Color(1.0, 0.55, 0.3, 0.4)])
   else:
    round_(y, 8, 0.0, 0.0, func(k):
     y.box(Vector3(0.5, 0, 0), Vector3(0.1, 0.1, 0.11), "team" if k % 2 else "dark")
     y.sweep([Vector3(0.46, 0.05, 0), Vector3(0.36, 0.2, 0), Vector3(0.2, 0.12, 0)], [0.018, 0.012, 0.004], "foil", 5)
     y.sweep([Vector3(0.46, -0.05, 0), Vector3(0.36, -0.2, 0), Vector3(0.2, -0.12, 0)], [0.018, 0.012, 0.004], "foil", 5))
    y.mist.append(["flare", Vector3.ZERO, 0.9, Color(Color("ff8a3a") if t == 1 else Color("a070ff"), 0.4)])
   y.whirl = 0.0
   for k in 4: y.light(out(k + 0.5, 4.0, 0.55))
  "Pulsar clock":
   for k in 3:
    y.at = Transform3D(Basis.from_euler(Vector3(k * 1.05, k * 0.6, 0)), Vector3.ZERO)
    y.whirl = [0.3, -0.5, 0.8][k]
    y.ring(0.46 - 0.1 * k, 0.016, ["foil", "hull", "team"][k], 48, 0.0, 1.6)
    for j in 12: y.box(Vector3(cos(j * TAU / 12), sin(j * TAU / 12), 0) * (0.46 - 0.1 * k), Vector3(0.05, 0.012, 0.05), "glow" if j % 3 == 0 else "dark", Vector3(0, 0, j * TAU / 12))
   y.whirl = 2.6
   y.at = Transform3D.IDENTITY
   y.orb(Vector3.ZERO, 0.07, "fire", 14)
   tower(y, [[-0.4, 0.002], [0.0, 0.03], [0.4, 0.002]], "glow", 8)
   y.whirl = 0.0
   y.light(Vector3(0, 0.5, 0))
  "Gas refinery":
   round_(y, 4, 0.28, 0.0, func(k):
    y.at = y.at * up()
    y.lathe([[-0.24, 0.002], [-0.2, 0.09], [-0.14, 0.12], [0.14, 0.12], [0.2, 0.09], [0.24, 0.002]], "hull" if k % 2 else "foil", 18)
    y.lathe([[-0.04, 0.123], [0.04, 0.123]], "team", 18))
   tower(y, [[-0.44, 0.03], [-0.4, 0.09], [0.3, 0.09], [0.36, 0.3], [0.44, 0.36]], "hull", 24)
   tower(y, [[0.44, 0.36], [0.4, 0.3], [0.36, 0.0001]], "dark", 24)
   round_(y, 8, 0.0, 0.0, func(k): y.sweep([Vector3(0.08, -0.3 + 0.03 * k, 0), Vector3(0.2, -0.32 + 0.03 * k, 0), Vector3(0.24, -0.16, 0.02)], 0.011, "dark"))
   tower(y, [[-0.44, 0.03], [-0.62, 0.002]], "fire", 10, true, Color("ffb35a"))
   y.light(Vector3(0.36, 0.44, 0))
  "Pulsar lighthouse", "Quasar tap", "Beacon":
   var hot = {"Pulsar lighthouse": Color("fff0c0"), "Quasar tap": Color("c79bff"), "Beacon": Color("8fe8ff")}[name]
   tower(y, [[-0.4, 0.05], [-0.36, 0.2], [-0.3, 0.2], [-0.24, 0.14], [0.2, 0.075], [0.26, 0.13], [0.3, 0.13], [0.32, 0.08]], "hull", 16)
   for h in [-0.14, 0.02, 0.16]: tower(y, [[h, 0.133 - 0.15 * (h + 0.2)], [h + 0.04, 0.128 - 0.15 * (h + 0.24)]], "team" if h != 0.02 else "glass", 16)
   round_(y, 4, 0.0, 0.0, func(_k):
    y.sweep([Vector3(0.1, 0.3, 0), Vector3(0.15, 0.42, 0), Vector3(0.05, 0.6, 0)], [0.014, 0.012, 0.006], "foil", 5)
    y.blade(Vector3(0.12, -0.26, 0), 0.03, Vector3(0.36, -0.42, 0), 0.02, 0.14, "heat" if name == "Quasar tap" else "hull"))
   y.orb(Vector3(0, 0.44, 0), 0.075, "fire", 16, Vector3.ONE, hot)
   y.whirl = 0.7
   hoop(y, 0.17, 0.01, 0.44, "foil")
   y.whirl = 0.0
   if name == "Quasar tap": for k in 3: hoop(y, 0.2 + 0.08 * k, 0.008, 0.52 + 0.1 * k, "glow")
   if name != "Beacon": y.mist.append(["beam", Vector3(0, 0.44, 0), 1.5, Color(hot, 0.2)])
   y.mist.append(["flare", Vector3(0, 0.44, 0), 1.1, Color(hot, 0.7)])
  "Painted nebula":
   # Bands of colour laid side by side in a long curl of gas, thick at the heart and ragged at the hem.
   var hues = [Color("ff4f86"), Color("ff9a4a"), Color("ffe08a"), Color("4fe0b8"), Color("4f9dff"), Color("a86bff")]
   for k in 66:
    var u = fmod(k * 0.618034, 1.0)
    var band = k % 6
    var a = lerpf(-0.6, 3.7, u)
    var far = 0.16 + 0.055 * band + 0.05 * sin(u * 13.0 + band)
    y.mist.append(["flare", Vector3(cos(a) * far * (1.0 + 0.35 * u), 0.1 * sin(a * 2.0 + band * 0.7) + 0.03 * (band - 3), sin(a) * far), 0.3 + 0.22 * sin(u * PI), Color(hues[band], 0.17)])
   for k in 9: y.mist.append(["flare", Vector3(0.3 * cos(k * 2.4), 0.12 * sin(k * 1.7), 0.3 * sin(k * 2.4)) * (0.4 + 0.07 * k), 0.07, Color(1, 1, 1, 0.9)])
   hoop(y, 0.56, 0.009, 0.0, "foil")
   # Tugs that draw the colours out like brushes.
   round_(y, 5, 0.52, 0.0, func(k):
    y.at = y.at * Transform3D(Basis.from_euler(Vector3(0.5, 0.9 * k, 0.2)), Vector3.ZERO)
    y.loft([[-0.12, 0.006, 0.006], [0.0, 0.03, 0.024], [0.09, 0.024, 0.02]], "hull" if k % 2 else "team")
    y.sway = 0.012
    for q in 5: y.sweep([Vector3(0.012 * (q - 2), 0, 0.09), Vector3(0.024 * (q - 2), 0, 0.2), Vector3(0.02 * (q - 2), 0, 0.3)], [0.006, 0.005, 0.001], "glow", 4, [Color("ff5c8d"), Color("ffb35a"), Color("6fe0a0"), Color("5fb8ff"), Color("e07aff")][k])
    y.sway = 0.0)
  "Cradle worlds":
   hoop(y, 0.48, 0.014, 0.0, "foil")
   y.whirl = 0.1
   for k in 5:
    var p = out(k, 5.0, 0.48)
    var r = 0.1 + 0.018 * (k % 3)
    y.orb(p, r, "rock", 24, Vector3.ONE, [Color("5fae6a"), Color("4a86c8"), Color("c9a46a"), Color("8a6ac8"), Color("6fc0b0")][k])
    y.at = up(p)
    y.ring(r + 0.025, 0.008, "hull", 30)
    y.at = Transform3D.IDENTITY
    y.mist.append(["glass", p, r * 1.12, Color(0.6, 0.85, 1.0, 0.16)])
   y.whirl = 0.0
   spokes(y, 5, 0.09, 0.36, 0.0, 0.012, "team")
   y.orb(Vector3.ZERO, 0.08, "fire", 16, Vector3.ONE, Color("ffe6b0"))
   y.mist.append(["flare", Vector3.ZERO, 0.8, Color(1.0, 0.9, 0.7, 0.7)])
  "Cosmic loom":
   for s in [-1, 1]:
    hoop(y, 0.45, 0.034, s * 0.44, "foil")
    hoop(y, 0.45, 0.012, s * 0.47, "glow")
    round_(y, 8, 0.47, s * 0.44, func(k): y.box(Vector3.ZERO, Vector3(0.07, 0.09, 0.09), "hull" if k % 2 else "team"))
   for k in 32:
    var a = out(k, 32.0, 0.44, 0.44)
    var b = out(k + 10, 32.0, 0.44, -0.44)
    y.sweep([a, (a + b) / 2 * 0.92, b], 0.005, "glow", 4, [Color("7deedb"), Color("a0b0ff"), Color("ffb0e0")][k % 3])
   y.whirl = 1.5
   for k in 3: y.loft([[-0.09, 0.003, 0.003, -0.2 + 0.2 * k, 0.3, 1.0, 0.24], [0.0, 0.02, 0.012, -0.2 + 0.2 * k, 0.3, 1.0, 0.24], [0.09, 0.003, 0.003, -0.2 + 0.2 * k, 0.3, 1.0, 0.24]], "hull")
   y.whirl = 0.0
  "Choir of galaxies":
   for k in 7:
    y.at = Transform3D(Basis.from_euler(Vector3(k * 0.45, 0, k * 0.8)), Vector3.ZERO)
    var col = Color.from_hsv(0.5 + 0.07 * k, 0.45, 1.0)
    y.ring(0.14 + 0.07 * k, 0.006 + 0.001 * k, "glow", 54, 0.0, 1.0, col)
    y.orb(Vector3(0.14 + 0.07 * k, 0, 0), 0.026, "hull", 10)
    y.orb(Vector3(-0.14 - 0.07 * k, 0, 0), 0.02, "team", 10)
   y.at = Transform3D.IDENTITY
   y.orb(Vector3.ZERO, 0.06, "fire", 14, Vector3.ONE, Color("efe4ff"))
   y.mist.append(["flare", Vector3.ZERO, 0.8, Color(0.9, 0.85, 1.0, 0.8)])
