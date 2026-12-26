extends RefCounted
## Hulls and great works for the maps beyond the planet: the later craft, the ships of other peoples and the wonders.
## `sc` is the map that draws them, with its own boxes, tubes, hoops and lights. Every craft is one long, nose to -Z.
const LOOKS = {"Survey cutter": "cutter", "Repair tender": "tender", "Fleet tender": "tender", "Hush warden": "warden", "Boarding sloop": "raider", "Void raider": "raider", "Rail destroyer": "destroyer", "Lance cruiser": "lancer", "Drone carrier": "carrier", "Star carrier": "carrier", "Rift carrier": "carrier", "Filament runner": "cutter", "World ship": "worldship"}
## Works that are told by a shape the maps already had.
const PARTS = {"Orbital battery": "battery", "Asteroid mine": "mine", "Surface mine": "mine", "Cloud scoop": "scoop", "Ice drill": "scoop", "Antimatter ring": "synchrotron", "Solar collector": "collector", "Orbital shipyard": "station", "Orbital habitat": "station", "Fuel depot": "ship", "Belt foundry": "station", "Ice observatory": "probe", "Radiation shield": "collector"}
const WORKS = {"Dome city": "dome", "Ice cathedral": "cathedral", "Deflector array": "shield", "Star shield": "shield", "Void shield": "shield", "Freeport": "port", "Galactic bazaar": "port", "Fleet academy": "academy", "War college": "academy",
"Far-side observatory": "dish", "Deep array": "dish", "World gate": "stargate", "Star gate": "stargate", "Star forge": "starforge", "Solar eye": "suneye", "Storm crown": "crown", "Crown of stars": "crown", "Colony hub": "port", "Gas refinery": "refinery", "Pulsar lighthouse": "beacon", "Library of suns": "library", "Horizon city": "horizon", "Painted nebula": "painted",
"Quasar tap": "beacon", "Cradle worlds": "cradle", "Cosmic loom": "loom", "Choir of galaxies": "choir"}
const LIE = Vector3(PI / 2, 0, 0)

static func round_(k, n, r, y = 0.0): return Vector3(cos(k * TAU / n) * r, y, sin(k * TAU / n) * r)
static func orb(r):
 var m = SphereMesh.new()
 m.radius = r
 m.height = r * 2
 m.radial_segments = 28
 m.rings = 14
 return m

## One of these by name, or null when the map knows the shape itself.
static func build(sc, kind, tone):
 var n = Node3D.new()
 var hull = sc.skin(Color("d8dde2"))
 var dark = sc.skin(Color("4d5966"))
 var gold = sc.skin(Color("d2a64a"), 0.85)
 var panel = sc.skin(Color("27468c"), 0.7)
 var glint = sc.skin(Color("bfe9ff"), 0.0, 2.0)
 var team = sc.skin(tone, 0.3, 0.4)
 var fire = sc.skin(Color("ffb35a"), 0.0, 2.6)
 match kind:
  "cutter":
   sc.part(n, sc.tube(0.07, 0.6, 0.05), hull, Vector3(0, 0, 0.02), LIE)
   sc.part(n, sc.tube(0.05, 0.24, 0.004), glint, Vector3(0, 0, -0.38), Vector3(-PI / 2, 0, 0))
   sc.part(n, sc.tube(0.02, 0.05, 0.19), hull, Vector3(0, 0.17, -0.08), Vector3(-0.5, 0, 0))
   sc.part(n, sc.tube(0.008, 0.14), dark, Vector3(0, 0.1, -0.04))
   for s in [-1, 1]:
    sc.part(n, sc.brick(Vector3(0.34, 0.012, 0.13)), team, Vector3(s * 0.2, 0, 0.16), Vector3(0, s * -0.55, 0))
    sc.drive(n, Vector3(s * 0.34, 0, 0.3), 0.045)
   sc.lamps(n, tone, [Vector3(0, 0.22, -0.1), Vector3(0.36, 0, 0.1), Vector3(-0.36, 0, 0.1)])
  "tender", "warden":
   # Round tanks in a frame, with arms folded out over whatever it mends.
   sc.part(n, sc.brick(Vector3(0.06, 0.06, 0.9)), dark)
   for k in 3: sc.part(n, orb(0.13), hull if k != 1 else team, Vector3(0, 0, -0.26 + 0.27 * k))
   for k in 3: sc.part(n, sc.hoop(0.135, 0.155), gold, Vector3(0, 0, -0.26 + 0.27 * k), LIE)
   sc.part(n, sc.brick(Vector3(0.16, 0.1, 0.12)), hull, Vector3(0, 0.02, -0.47))
   sc.part(n, sc.brick(Vector3(0.165, 0.025, 0.06)), glint, Vector3(0, 0.05, -0.51))
   for s in [-1, 1]: for u in [-1, 1]:
    sc.part(n, sc.tube(0.012, 0.3), dark, Vector3(s * 0.2, u * 0.12, -0.12 + 0.2 * u), Vector3(0, 0, PI / 2 + s * u * 0.5))
    sc.part(n, sc.brick(Vector3(0.05, 0.03, 0.09)), gold, Vector3(s * 0.34, u * 0.2, -0.14 + 0.2 * u))
   for s in [-1, 1]: sc.drive(n, Vector3(s * 0.07, 0, 0.47), 0.05)
   if kind == "warden":
    n.add_child(sc.flare(1.5, Color(1.0, 0.85, 0.5, 0.55)))
    for k in 3: sc.part(n, sc.hoop(0.42 + 0.05 * k, 0.43 + 0.05 * k), fire, Vector3(0, 0, -0.1), Vector3(k * 1.05, k * 0.7, 0))
  "raider":
   sc.part(n, sc.tube(0.09, 0.7, 0.02), dark, Vector3(0, 0, -0.1), Vector3(-PI / 2, 0, 0))
   for s in [-1, 1]:
    sc.part(n, sc.brick(Vector3(0.36, 0.022, 0.2)), dark, Vector3(s * 0.2, 0.0, 0.14), Vector3(0, s * -0.6, s * 0.12))
    sc.part(n, sc.brick(Vector3(0.3, 0.026, 0.035)), team, Vector3(s * 0.21, 0.005, 0.04), Vector3(0, s * -0.6, s * 0.12))
    sc.part(n, sc.tube(0.016, 0.42, 0.004), hull, Vector3(s * 0.36, 0.03, -0.05), Vector3(-PI / 2, 0, 0))
    sc.drive(n, Vector3(s * 0.1, 0, 0.3), 0.055)
   sc.part(n, sc.brick(Vector3(0.018, 0.2, 0.18)), team, Vector3(0, 0.12, 0.18), Vector3(-0.5, 0, 0))
   sc.part(n, sc.brick(Vector3(0.05, 0.03, 0.12)), glint, Vector3(0, 0.07, -0.14))
  "destroyer":
   # Two rails as long as the ship, with the ship hung between them.
   for s in [-1, 1]:
    sc.part(n, sc.brick(Vector3(0.035, 0.07, 1.0)), hull, Vector3(s * 0.06, 0.05, -0.05))
    sc.part(n, sc.brick(Vector3(0.012, 0.02, 0.96)), glint, Vector3(s * 0.038, 0.05, -0.05))
    sc.part(n, sc.brick(Vector3(0.12, 0.17, 0.42)), dark, Vector3(s * 0.14, -0.03, 0.2))
    sc.part(n, sc.brick(Vector3(0.125, 0.03, 0.3)), team, Vector3(s * 0.142, 0.03, 0.2))
    for u in [-1, 1]: sc.drive(n, Vector3(s * 0.13, u * 0.05 - 0.03, 0.44), 0.045)
   for k in 6: sc.part(n, sc.hoop(0.095, 0.115), gold, Vector3(0, 0.05, -0.42 + 0.12 * k), LIE)
   sc.part(n, sc.brick(Vector3(0.14, 0.09, 0.16)), hull, Vector3(0, 0.14, 0.24))
   sc.part(n, sc.brick(Vector3(0.145, 0.02, 0.1)), glint, Vector3(0, 0.16, 0.2))
  "lancer":
   sc.part(n, sc.tube(0.035, 1.05, 0.02), glint, Vector3(0, 0, -0.06), Vector3(-PI / 2, 0, 0))
   for k in 5: sc.part(n, sc.tube(0.13 - 0.018 * k, 0.09, 0.115 - 0.018 * k), hull if k % 2 else team, Vector3(0, 0, 0.3 - 0.16 * k), LIE)
   for k in 3:
    var a = k * TAU / 3.0 + PI / 2
    sc.part(n, sc.brick(Vector3(0.018, 0.3, 0.4)), dark, Vector3(cos(a), sin(a), 0) * 0.2 + Vector3(0, 0, 0.24), Vector3(0, 0, a - PI / 2))
    sc.drive(n, Vector3(cos(a) * 0.3, sin(a) * 0.3, 0.42), 0.05)
   var tip = sc.flare(0.5, Color(0.6, 0.9, 1.0, 0.8))
   tip.position.z = -0.6
   n.add_child(tip)
  "carrier":
   # Two open decks with craft drawn up on them, and a tower to one side.
   sc.part(n, sc.brick(Vector3(0.36, 0.05, 0.92)), hull)
   sc.part(n, sc.brick(Vector3(0.3, 0.05, 0.7)), dark, Vector3(0, -0.1, 0.04))
   for s in [-1, 1]:
    sc.part(n, sc.brick(Vector3(0.02, 0.07, 0.86)), team, Vector3(s * 0.19, 0, 0))
    for k in 2: sc.drive(n, Vector3(s * (0.06 + 0.08 * k), -0.06, 0.48), 0.04)
   for k in 8: sc.part(n, sc.brick(Vector3(0.012, 0.004, 0.05)), glint, Vector3(0, 0.028, -0.4 + 0.11 * k))
   for k in 10: sc.part(n, sc.tube(0.026, 0.075, 0.0), dark if k % 3 else team, Vector3(-0.11 if k % 2 else 0.05, 0.04, -0.36 + 0.075 * k), Vector3(-PI / 2, 0, 0))
   sc.part(n, sc.brick(Vector3(0.05, 0.18, 0.16)), hull, Vector3(0.15, 0.1, 0.14))
   sc.part(n, sc.brick(Vector3(0.055, 0.02, 0.12)), glint, Vector3(0.15, 0.16, 0.12))
   sc.lamps(n, tone, [Vector3(0.15, 0.22, 0.14), Vector3(0.19, 0.03, -0.46), Vector3(-0.19, 0.03, -0.46)])
  "worldship":
   var rock = sc.part(n, orb(0.36), sc.skin(Color("7d8288"), 0.2))
   rock.scale = Vector3(1, 0.86, 1.15)
   sc.part(n, sc.hoop(0.37, 0.42), dark, Vector3.ZERO, Vector3(0.2, 0, 0))
   sc.part(n, sc.hoop(0.415, 0.43), glint, Vector3.ZERO, Vector3(0.2, 0, 0))
   for k in 26:
    var a = k * 2.399963
    var r = 0.045 * sqrt(k)
    sc.part(n, sc.brick(Vector3(0.022, 0.05 + 0.012 * ((k * 7) % 9), 0.022)), hull if k % 4 else glint, Vector3(cos(a) * r, 0.31, sin(a) * r))
   for k in 7: sc.drive(n, Vector3(0, 0, 0.43) + (Vector3.ZERO if k == 0 else Vector3(cos(k * PI / 3), sin(k * PI / 3), 0) * 0.15), 0.07)
  "stargate":
   # A ring with nine locks, set up on edge, and a sheet of light that ripples like water when it is open.
   sc.part(n, sc.hoop(0.44, 0.6), dark, Vector3.ZERO, LIE)
   sc.part(n, sc.hoop(0.425, 0.455), sc.skin(Color("8fe8ff"), 0.0, 2.4), Vector3.ZERO, LIE)
   sc.part(n, sc.hoop(0.5, 0.545), hull, Vector3(0, 0, 0.035), LIE)
   for k in 36: sc.part(n, sc.brick(Vector3(0.012, 0.035, 0.02)), gold, Vector3(cos(k * TAU / 36.0), sin(k * TAU / 36.0), 0) * 0.475 + Vector3(0, 0, -0.065), Vector3(0, 0, k * TAU / 36.0 - PI / 2))
   for k in 9:
    var a = k * TAU / 9.0 + PI / 2
    var out = Vector3(cos(a), sin(a), 0)
    sc.part(n, sc.brick(Vector3(0.11, 0.075, 0.17)), hull if k else team, out * 0.6, Vector3(0, 0, a - PI / 2))
    sc.part(n, sc.tube(0.03, 0.05, 0.0), fire, out * 0.6 + Vector3(0, 0, -0.1), LIE)
   var veil = MeshInstance3D.new()
   var q = QuadMesh.new()
   q.size = Vector2.ONE * 0.9
   veil.mesh = q
   var mat = ShaderMaterial.new()
   mat.shader = preload("res://art/veil.gdshader")
   mat.set_shader_parameter("tint", Color("58c8ff").lerp(tone, 0.2))
   veil.material_override = mat
   veil.cast_shadow = 0
   n.add_child(veil)
  "dome":
   sc.part(n, sc.tube(0.46, 0.06, 0.42), dark)
   for e in [[0.0, 0.0, 0.26], [0.3, 0.0, 0.13], [-0.16, 0.26, 0.13], [-0.16, -0.26, 0.13]]:
    var d = sc.part(n, orb(e[2]), glass(sc, Color(0.6, 0.9, 1.0, 0.3)), Vector3(e[0], 0.02, e[1]))
    d.scale.y = 0.9
    for k in 7: sc.part(n, sc.brick(Vector3(0.025, e[2] * (0.4 + 0.1 * (k % 4)), 0.025)), hull if k % 3 else glint, Vector3(e[0], e[2] * 0.25, e[1]) + round_(k, 7.0, e[2] * 0.5 * float(k > 0)))
  "cathedral":
   var ice = sc.skin(Color("bfe6ff"), 0.1, 0.5)
   for k in 9: sc.part(n, sc.tube(0.05 - 0.002 * k, 0.9 - 0.12 * absf(k - 4), 0.0), ice, Vector3(0.1 * (k - 4), 0.12 * float(k % 2 == 0), 0.0))
   for k in 6: sc.part(n, sc.tube(0.04, 0.45, 0.0), ice, Vector3(0.14 * (k - 2.5), 0, 0.14 if k % 2 else -0.14))
   sc.part(n, sc.hoop(0.12, 0.14), gold, Vector3(0, 0.12, -0.06), LIE)
   sc.part(n, sc.tube(0.11, 0.01), sc.skin(Color("ffb0e0"), 0.0, 2.2), Vector3(0, 0.12, -0.06), LIE)
   n.add_child(sc.flare(1.3, Color(0.6, 0.85, 1.0, 0.35)))
  "shield":
   var skin_ = glass(sc, Color(tone.lightened(0.4), 0.16))
   sc.part(n, orb(0.6), skin_)
   for k in 3: sc.part(n, sc.hoop(0.6, 0.61), sc.skin(tone.lightened(0.3), 0.0, 1.6), Vector3.ZERO, Vector3(k * PI / 3, 0, k * 0.9))
   for k in 6:
    var v = [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK][k] * 0.6
    sc.part(n, sc.brick(Vector3.ONE * 0.09), hull, v, Vector3(0.6, 0.6, 0))
    sc.part(n, orb(0.045), glint, v * 1.12)
  "port":
   sc.part(n, sc.tube(0.1, 0.8), hull)
   for y in [-0.25, 0.08, 0.32]:
    var r = 0.44 - absf(y) * 0.5
    sc.part(n, sc.hoop(r - 0.05, r), dark, Vector3(0, y, 0))
    sc.part(n, sc.hoop(r - 0.005, r + 0.01), fire if y > 0.2 else glint, Vector3(0, y, 0))
    for k in 6:
     sc.part(n, sc.tube(0.014, r), dark, round_(k, 6.0, r / 2, y), Vector3(PI / 2, PI / 2 - k * TAU / 6.0, 0))
     sc.part(n, sc.brick(Vector3(0.05, 0.05, 0.14)), [team, gold, hull][k % 3], round_(k + 0.5, 6.0, r + 0.06, y), Vector3(0, -k * TAU / 6.0, 0))
   sc.lamps(n, tone, [Vector3(0, 0.44, 0), Vector3(0, -0.44, 0)])
  "academy":
   sc.part(n, sc.tube(0.4, 0.05, 0.3), hull)
   for k in 5:
    sc.part(n, sc.tube(0.035, 0.5, 0.0), team if k % 2 else hull, round_(k, 5.0, 0.26, 0.2))
    sc.part(n, sc.brick(Vector3(0.07, 0.03, 0.18)), dark, round_(k + 0.5, 5.0, 0.44), Vector3(0, -(k + 0.5) * TAU / 5.0 + PI / 2, 0))
   sc.part(n, sc.tube(0.05, 0.85, 0.0), gold, Vector3(0, 0.3, 0))
   sc.part(n, orb(0.1), glint, Vector3(0, 0.1, 0))
  "dish":
   for k in 3:
    var at = round_(k, 3.0, 0.32)
    sc.part(n, sc.tube(0.03, 0.09, 0.27), hull, at + Vector3(0, 0.12, 0), Vector3(0.35, 0, 0))
    sc.part(n, sc.tube(0.008, 0.24), dark, at + Vector3(0, 0.24, 0.05), Vector3(0.35, 0, 0))
    sc.part(n, orb(0.022), fire, at + Vector3(0, 0.35, 0.09))
    sc.part(n, sc.tube(0.015, 0.33), dark, at / 2, Vector3(PI / 2, PI / 2 - k * TAU / 3.0, 0))
   sc.part(n, sc.tube(0.09, 0.2), dark)
  "starforge":
   for k in 3: sc.part(n, sc.hoop(0.5 - 0.09 * k, 0.55 - 0.09 * k), [dark, gold, hull][k], Vector3(0, 0.16 * k, 0))
   for k in 8:
    sc.part(n, sc.tube(0.02, 0.5), dark, round_(k, 8.0, 0.44, 0.16), Vector3(0, -k * TAU / 8.0, 0.35))
    sc.part(n, sc.brick(Vector3(0.12, 0.08, 0.16)), hull if k % 2 else team, round_(k, 8.0, 0.56), Vector3(0, -k * TAU / 8.0, 0))
   sc.part(n, sc.tube(0.03, 1.1, 0.12), fire, Vector3(0, -0.4, 0))
   sc.part(n, orb(0.16), fire, Vector3(0, 0.16, 0))
   n.add_child(sc.flare(1.6, Color(1.0, 0.6, 0.25, 0.6)))
  "suneye":
   sc.part(n, sc.hoop(0.42, 0.56), gold, Vector3.ZERO, LIE)
   for k in 24: sc.part(n, sc.brick(Vector3(0.03, 0.2, 0.012)), panel if k % 2 else hull, Vector3(cos(k * TAU / 24.0), sin(k * TAU / 24.0), 0) * 0.68, Vector3(0.25, 0, k * TAU / 24.0 - PI / 2))
   sc.part(n, orb(0.3), glass(sc, Color(0.5, 0.8, 1.0, 0.4)))
   sc.part(n, orb(0.12), sc.skin(Color("0a1020"), 0.9), Vector3(0, 0, -0.22))
   sc.part(n, sc.hoop(0.12, 0.15), fire, Vector3(0, 0, -0.26), LIE)
  "crown":
   sc.part(n, sc.hoop(0.46, 0.52), gold)
   sc.part(n, sc.hoop(0.44, 0.465), glint, Vector3(0, 0.04, 0))
   for k in 12:
    sc.part(n, sc.tube(0.035, 0.34 if k % 2 == 0 else 0.2, 0.0), gold, round_(k, 12.0, 0.5, 0.17 if k % 2 == 0 else 0.1))
    var star = sc.flare(0.34 if k % 2 == 0 else 0.2, [Color("bcd4ff"), Color("ffe6b0"), Color("ffb0c8")][k % 3])
    star.position = round_(k, 12.0, 0.5, 0.38 if k % 2 == 0 else 0.23)
    n.add_child(star)
  "refinery":
   for k in 4:
    sc.part(n, orb(0.15), hull if k % 2 else team, round_(k, 4.0, 0.3))
    sc.part(n, sc.tube(0.02, 0.6), dark, round_(k + 0.5, 4.0, 0.22, 0.1))
   sc.part(n, sc.tube(0.08, 0.7), dark)
   sc.part(n, sc.tube(0.1, 0.14, 0.36), hull, Vector3(0, 0.42, 0))
   sc.part(n, orb(0.07), fire, Vector3(0, -0.4, 0))
  "beacon":
   sc.part(n, sc.tube(0.16, 0.7, 0.07), hull, Vector3(0, 0.05, 0))
   for y in [-0.2, 0.0, 0.2]: sc.part(n, sc.hoop(0.17 - 0.1 * (y + 0.2), 0.2 - 0.1 * (y + 0.2)), team, Vector3(0, y, 0))
   sc.part(n, orb(0.1), fire, Vector3(0, 0.46, 0))
   sc.part(n, sc.hoop(0.13, 0.16), gold, Vector3(0, 0.46, 0))
   for s in [-1, 1]:
    var beam = MeshInstance3D.new()
    beam.mesh = sc.tube(0.02, 1.7, 0.2)
    beam.material_override = glass(sc, Color(1.0, 0.92, 0.6, 0.22))
    beam.position = Vector3(s * 0.9, 0.46, 0)
    beam.rotation.z = -s * PI / 2
    n.add_child(beam)
   var lamp = sc.flare(1.5, Color(1.0, 0.9, 0.6, 0.8))
   lamp.position.y = 0.46
   n.add_child(lamp)
  "library":
   for k in 40:
    var a = k * 0.42
    var y = -0.5 + k * 0.026
    for s in [0.0, PI]: sc.part(n, sc.brick(Vector3(0.13, 0.05, 0.03)), [team, gold, hull, glint][k % 4], Vector3(cos(a + s) * 0.34, y, sin(a + s) * 0.34), Vector3(0, -a - s, 0))
   sc.part(n, sc.tube(0.04, 1.15), glint)
   for y in [-0.56, 0.56]: sc.part(n, sc.tube(0.22, 0.05, 0.12), hull, Vector3(0, y, 0))
  "horizon":
   sc.part(n, sc.hoop(0.44, 0.62), dark)
   sc.part(n, sc.hoop(0.42, 0.445), fire)
   for k in 44:
    var h = 0.06 + 0.2 * absf(sin(k * 1.7)) * absf(cos(k * 0.6))
    sc.part(n, sc.brick(Vector3(0.028, h, 0.028)), hull if k % 5 else glint, round_(k, 44.0, 0.5 + 0.035 * (k % 3), h / 2))
   n.add_child(sc.flare(1.4, Color(1.0, 0.55, 0.3, 0.4)))
  "painted":
   for k in 7:
    var puff = sc.flare(0.95, Color([Color("ff5c8d"), Color("ffb35a"), Color("ffe27a"), Color("6fe0a0"), Color("5fb8ff"), Color("8f7cff"), Color("e07aff")][k], 0.5))
    puff.position = Vector3(cos(k * 0.5) * (0.5 + 0.03 * k), 0.1 * sin(k * 1.6), sin(k * 0.5) * (0.5 + 0.03 * k)) - Vector3(0, 0, 0.3)
    n.add_child(puff)
   for k in 5: sc.part(n, sc.tube(0.012, 0.34, 0.03), gold, round_(k, 5.0, 0.62), Vector3(0.6, k * 1.3, 0))
  "cradle":
   sc.part(n, sc.hoop(0.5, 0.53), gold)
   for k in 5: sc.part(n, orb(0.11 + 0.02 * (k % 3)), sc.skin([Color("5fae6a"), Color("4a86c8"), Color("c9a46a"), Color("8a6ac8"), Color("6fc0b0")][k], 0.0, 0.25), round_(k, 5.0, 0.515))
   n.add_child(sc.flare(0.8, Color(1.0, 0.9, 0.7, 0.9)))
  "loom":
   for s in [-1, 1]: sc.part(n, sc.hoop(0.42, 0.48), gold, Vector3(0, s * 0.45, 0))
   for k in 28:
    var a = round_(k, 28.0, 0.45, 0.45)
    var b = round_(k + 9, 28.0, 0.45, -0.45)
    var thread = sc.part(n, sc.tube(0.006, a.distance_to(b)), sc.skin([Color("7deedb"), Color("a0b0ff"), Color("ffb0e0")][k % 3], 0.0, 2.2), (a + b) / 2.0)
    thread.basis = Basis(Quaternion(Vector3.UP, (a - b).normalized()))
  "choir":
   for k in 7:
    sc.part(n, sc.hoop(0.14 + 0.08 * k, 0.15 + 0.08 * k), sc.skin(Color.from_hsv(0.5 + 0.07 * k, 0.45, 1.0), 0.0, 2.0), Vector3.ZERO, Vector3(k * 0.45, 0, k * 0.8))
    sc.part(n, orb(0.03), glint, Vector3(0.145 + 0.08 * k, 0, 0).rotated(Vector3.RIGHT, k * 0.45))
   n.add_child(sc.flare(0.9, Color(0.9, 0.85, 1.0, 0.9)))
  _:
   n.free()
   return null
 return n

static func glass(_sc, col):
 var m = StandardMaterial3D.new()
 m.albedo_color = col
 m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 m.emission_enabled = true
 m.emission = Color(col, 1.0)
 m.emission_energy_multiplier = 0.35
 m.roughness = 0.1
 m.rim_enabled = true
 m.rim = 1.0
 return m

## The ships of other peoples follow their bodies: shells, crystals, swarms, gas bags, ribs. A bigger hull is a stronger one.
static func alien(sc, base, tone, big = 1.0):
 var n = Node3D.new()
 var skin_ = sc.skin(tone.darkened(0.35), 0.35, 0.12)
 var pale = sc.skin(tone.lightened(0.35), 0.3, 0.25)
 var glow_ = sc.skin(tone.lightened(0.3), 0.0, 2.4)
 var bone = sc.skin(Color("cfc4ae").lerp(tone, 0.15), 0.1)
 match base:
  "Crystalline":
   for k in 9:
    var c = sc.part(n, sc.tube(0.07 - 0.004 * k, 0.75 - 0.05 * k, 0.0), pale if k % 2 else glow_, round_(k, 9.0, 0.09) * float(k > 0), Vector3(-PI / 2 + 0.25 * sin(k * 2.4) * float(k > 0), 0, 0.25 * cos(k * 2.4) * float(k > 0)))
    c.mesh.radial_segments = 6
  "Swarm":
   for k in 34:
    var v = Vector3(sin(k * 2.4) * 0.3, cos(k * 3.7) * 0.18, cos(k * 1.3) * 0.48) * (0.5 + 0.5 * fposmod(k * 0.37, 1.0))
    sc.part(n, sc.tube(0.026, 0.11, 0.0), skin_ if k % 3 else glow_, v, Vector3(-PI / 2, 0, 0))
  "Floater", "Cephalid", "Radial":
   var bell = sc.part(n, orb(0.27), glass(sc, Color(tone.lightened(0.2), 0.55)), Vector3(0, 0, -0.16))
   bell.scale = Vector3(1, 1, 0.8)
   sc.part(n, orb(0.13), glow_, Vector3(0, 0, -0.16))
   for k in (5 if base == "Radial" else 9):
    var a = k * TAU / (5.0 if base == "Radial" else 9.0)
    for j in 4: sc.part(n, sc.tube(0.026 - 0.005 * j, 0.19, 0.02 - 0.005 * j), skin_ if j % 2 else pale, Vector3(cos(a + j * 0.2), sin(a + j * 0.2), 0) * (0.2 + 0.03 * j) + Vector3(0, 0, 0.05 + 0.16 * j), Vector3(PI / 2, 0, 0.15 * sin(k)))
  "Rooted", "Fungal":
   for k in 7:
    var a = k * TAU / 7.0
    sc.part(n, sc.tube(0.06, 0.9, 0.02), bone if k % 2 else skin_, Vector3(cos(a), sin(a), 0) * 0.09, Vector3(PI / 2 + 0.14 * sin(a), 0.14 * cos(a), 0))
   for k in 6: sc.part(n, sc.tube(0.17 - 0.015 * k, 0.05, 0.03), pale if k % 2 else skin_, Vector3(0.12 * cos(k * 2.1), 0.12 * sin(k * 2.1), -0.38 + 0.12 * k), Vector3(-PI / 2, 0, 0))
   sc.part(n, orb(0.09), glow_, Vector3(0, 0, -0.48))
  "Myriapod", "Serpent":
   for k in 9:
    var v = Vector3(0.09 * sin(k * 0.8), 0.04 * cos(k * 0.8), -0.46 + 0.115 * k)
    sc.part(n, sc.tube(0.12 - 0.009 * k, 0.1, 0.1 - 0.009 * k), skin_ if k % 2 else pale, v, LIE)
    if base == "Myriapod": for s in [-1, 1]: sc.part(n, sc.tube(0.01, 0.2, 0.004), bone, v + Vector3(s * 0.17, -0.05, 0), Vector3(0, 0, s * 1.1))
   for s in [-1, 1]: sc.part(n, orb(0.03), glow_, Vector3(s * 0.06, 0.05, -0.52))
  "Machine":
   for k in 3: sc.part(n, sc.brick(Vector3(0.3, 0.3, 0.012)), skin_, Vector3(0, 0, -0.3 + 0.3 * k), Vector3(0, 0, k * PI / 6))
   for k in 4: sc.part(n, sc.brick(Vector3(0.03, 0.03, 0.95)), pale, Vector3(0.12 * (1 if k % 2 else -1), 0.12 * (1 if k > 1 else -1), 0))
   sc.part(n, orb(0.1), glow_)
   for k in 3: sc.part(n, sc.hoop(0.2, 0.215), glow_, Vector3(0, 0, -0.3 + 0.3 * k), LIE)
  "Shelled", "Colossus", "Saurian":
   for k in 6:
    var plate = sc.part(n, orb(0.26 - 0.022 * k), skin_ if k % 2 else bone, Vector3(0, 0.03 * k, -0.22 + 0.12 * k))
    plate.scale = Vector3(1.1, 0.62, 0.7)
   for s in [-1, 1]:
    sc.part(n, sc.tube(0.05, 0.5, 0.0), bone, Vector3(s * 0.2, -0.04, -0.34), Vector3(-PI / 2, s * 0.25, 0))
    sc.part(n, orb(0.045), glow_, Vector3(s * 0.12, 0.05, -0.42))
  _:
   # Mantids, birds and striders: a narrow body with wings that fold like theirs.
   sc.part(n, sc.tube(0.07, 0.9, 0.012), skin_, Vector3(0, 0, -0.05), Vector3(-PI / 2, 0, 0))
   for s in [-1, 1]: for k in 3:
    sc.part(n, sc.brick(Vector3(0.42 - 0.08 * k, 0.012, 0.11)), pale if k % 2 else skin_, Vector3(s * (0.22 - 0.03 * k), 0.04 * k, 0.02 + 0.15 * k), Vector3(0, s * (-0.5 - 0.2 * k), s * (0.2 + 0.25 * k)))
    sc.part(n, sc.brick(Vector3(0.36 - 0.08 * k, 0.014, 0.014)), glow_, Vector3(s * (0.22 - 0.03 * k), 0.04 * k, -0.05 + 0.15 * k), Vector3(0, s * (-0.5 - 0.2 * k), s * (0.2 + 0.25 * k)))
   for s in [-1, 1]: sc.part(n, orb(0.028), glow_, Vector3(s * 0.04, 0.04, -0.44))
 var burn = sc.flare(0.5, Color(tone.lightened(0.3), 0.8))
 burn.position.z = 0.52
 n.add_child(burn)
 n.scale = Vector3.ONE * big
 return n
