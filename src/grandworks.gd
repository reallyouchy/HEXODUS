extends RefCounted
## The largest works of space: those that go round a whole world, a black hole or a crowd of suns, and one that makes a galaxy.
## `r` is the radius of what each is built round, or half its own width where it stands by itself.
const KINDS = ["Solar array", "Black hole harvester", "Birch planet", "Artificial cluster", "Artificial galaxy", "Space elevator"]
## These close round the hole in the middle of a system and are drawn there, not in a ring beside it.
const AROUND = ["Black hole harvester", "Birch planet"]
static func has(k): return k in KINDS

static func way(v): return Vector3.UP if absf(v.y) < 0.95 else Vector3.RIGHT
## Many plates of one kind, each looking out from the middle or, with `face` below 0, in at it.
static func plates(sc, n, spots, r, size, thick, mat, sides = 6, face = 1.0):
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 var cell = CylinderMesh.new()
 cell.top_radius = size
 cell.bottom_radius = size
 cell.height = thick
 cell.radial_segments = sides
 cell.rings = 1
 mm.mesh = cell
 mm.instance_count = spots.size()
 for j in spots.size(): mm.set_instance_transform(j, Transform3D(Basis.looking_at(spots[j].normalized() * -face, way(spots[j].normalized())) * Basis(Vector3.RIGHT, PI / 2), spots[j] * r))
 var m = MultiMeshInstance3D.new()
 m.multimesh = mm
 m.material_override = mat
 n.add_child(m)
 return m
static func sphere_spots(many, keep):
 var out = []
 for j in many:
  var y = 1.0 - 2.0 * (j + 0.5) / many
  var a = j * 2.399963
  var v = Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
  if keep.call(v): out.append(v)
 return out
static func cells(size, gold, glow, away):
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/collector.gdshader")
 for e in [["reach", size], ["gold", gold], ["glow", glow], ["away", away]]: mat.set_shader_parameter(e[0], e[1])
 return mat
static func shine(col, power): return preload("res://src/skirmish.gd").light(col, power)
## A thread of light from one place to another.
static func thread(sc, n, a, b, thick, col, power = 1.4):
 var m = sc.beam(n, a, b, thick, shine(col, power))
 if m is GeometryInstance3D: m.cast_shadow = 0

static func build(sc, k, r, tone):
 var n = Node3D.new()
 var hull = sc.skin(Color("cfd6dc"), 0.75)
 var dark = sc.skin(Color("3f4a55"), 0.6)
 var gold = sc.skin(Color("d2a64a"), 0.8)
 var lit = sc.skin(tone.lightened(0.25), 0.0, 1.8)
 match k:
  "Solar array":
   # Twelve slender leaves of mirrors from pole to pole. Most of the world below stays in sight between them.
   var leaf = func(v):
    var f = fposmod(atan2(v.z, v.x) * 12.0 / TAU, 1.0) - 0.5
    return absf(v.y) < 0.9 and absf(f) < (0.17 + 0.03 * sin(v.y * 14.0)) * (1.0 - 0.45 * v.y * v.y)
   plates(sc, n, sphere_spots(3000, leaf), r * 1.42, r * 0.046, r * 0.01, cells(r * 0.046, Color(0.1, 0.24, 0.72), Color(0.35, 0.8, 1.0), -1.0))
   for j in 12:
    # The ribs the leaves hang from.
    var turn = Vector3(PI / 2, 0, 0)
    if j < 6:
     var rib = sc.part(n, sc.hoop(r * 1.4, r * 1.42), hull)
     rib.basis = Basis(Vector3.UP, (j + 0.0) * TAU / 12.0) * Basis.from_euler(turn)
   for h in [-0.62, 0.0, 0.62]:
    var wide = sqrt(1.0 - h * h) * 1.45
    sc.part(n, sc.hoop(r * (wide - 0.018), r * (wide + 0.018)), gold if h == 0.0 else hull, Vector3(0, r * h * 1.45, 0))
   for s in [-1, 1]:
    # A station over each pole gathers it all and sends it down.
    sc.part(n, sc.tube(r * 0.2, r * 0.05, r * 0.16), hull, Vector3(0, s * r * 1.42, 0))
    sc.part(n, sc.hoop(r * 0.24, r * 0.28), lit, Vector3(0, s * r * 1.42, 0))
    sc.part(n, sc.tube(r * 0.05, r * 0.3, r * 0.01), dark, Vector3(0, s * r * 1.58, 0), Vector3(0 if s > 0 else PI, 0, 0))
   for j in 6:
    var a = TAU * (j + 0.5) / 6.0
    var out = Vector3(cos(a), 0, sin(a))
    sc.part(n, sc.brick(Vector3(0.09, 0.16, 0.14) * r), dark if j % 2 else hull, out * r * 1.47, Vector3(0, -a, 0))
    thread(sc, n, out * r * 1.42, out * r * 1.0, r * 0.012, Color(0.5, 0.9, 1.0), 1.6)
    var f = sc.flare(r * 0.3, Color(0.5, 0.9, 1.0, 0.7))
    f.position = out * r * 1.02
    n.add_child(f)
   n.rotation = Vector3(0.2, 0, 0.3)
  "Black hole harvester":
   # Two bowls of plates stand over the poles and leave the disc free. Lines let down to the edge of the hole bring up what it gives.
   var bowl = func(v): return absf(v.y) > 0.3 and absf(v.y) < 0.95 and sin(v.x * 7.0 + 2.0) * cos(v.z * 6.0) < 0.55
   plates(sc, n, sphere_spots(900, bowl), r, r * 0.07, r * 0.014, cells(r * 0.07, Color(1.0, 0.52, 0.2), Color(1.0, 0.42, 0.14), 1.0), 6, -1.0)
   for s in [-1, 1]:
    for e in [[0.3, 0.955, 0.03, hull], [0.62, 0.785, 0.014, gold], [0.93, 0.37, 0.03, hull]]: sc.part(n, sc.hoop(r * (e[1] - e[2]), r * (e[1] + e[2])), e[3], Vector3(0, s * r * e[0], 0))
    sc.part(n, sc.hoop(r * 0.9, r * 0.925), sc.skin(Color("ff9a4a"), 0.0, 2.4), Vector3(0, s * r * 0.3, 0))
    # What the poles throw out is caught in a throat of rings.
    for q in 5: sc.part(n, sc.hoop(r * (0.1 + 0.035 * q), r * (0.125 + 0.037 * q)), dark if q % 2 else hull, Vector3(0, s * r * (0.72 + 0.16 * q), 0))
    var jet = sc.part(n, sc.tube(r * 0.03, r * 1.3, r * 0.12), shine(Color(0.55, 0.75, 1.0), 0.9), Vector3(0, s * r * 0.85, 0), Vector3(0 if s > 0 else PI, 0, 0))
    jet.cast_shadow = 0
    for j in 10:
     var a = TAU * j / 10.0
     var out = Vector3(cos(a), 0, sin(a))
     sc.beam(n, out * r * 0.955 + Vector3.UP * s * r * 0.3, out * r * 0.37 + Vector3.UP * s * r * 0.93, r * 0.011, hull)
     thread(sc, n, out * r * 0.93 + Vector3.UP * s * r * 0.3, out * r * 0.24 + Vector3.UP * s * r * 0.03, r * 0.006, Color(1.0, 0.55, 0.25), 1.5)
     sc.part(n, sc.brick(Vector3(0.09, 0.1, 0.07) * r), dark if j % 2 else lit, out * r * 0.985 + Vector3.UP * s * r * 0.3, Vector3(0, -a, 0))
   var warm = sc.flare(r * 1.5, Color(1.0, 0.5, 0.2, 0.45))
   n.add_child(warm)
  "Birch planet":
   # Shell over shell of country round the hole, each a million worlds wide. Where the outermost is unfinished the inner ones show.
   var heart = sc.part(n, null, shine(Color(1.0, 0.55, 0.2), 1.5))
   var ball = SphereMesh.new()
   ball.radius = r * 0.44
   ball.height = r * 0.88
   heart.mesh = ball
   for e in [[0.62, 0.5, 3.0], [0.82, 0.36, 7.0], [1.0, 0.2, 0.0]]:
    var shell = SphereMesh.new()
    shell.radius = r * e[0]
    shell.height = r * e[0] * 2.0
    shell.radial_segments = 96
    shell.rings = 48
    var mat = ShaderMaterial.new()
    mat.shader = preload("res://art/birch.gdshader")
    mat.set_shader_parameter("open", e[1])
    mat.set_shader_parameter("salt", e[2])
    mat.set_shader_parameter("tone", tone.lightened(0.3))
    sc.part(n, shell, mat)
   var am = ShaderMaterial.new()
   am.shader = preload("res://art/air.gdshader")
   am.set_shader_parameter("tint", Color(0.45, 0.72, 1.0, 0.7))
   n.add_child(sc.ball(r * 1.045, am, 64))
   for j in 3:
    var hoop = sc.part(n, sc.hoop(r * (1.12 + 0.05 * j), r * (1.135 + 0.05 * j)), [hull, gold, lit][j])
    hoop.rotation = Vector3(0.25 * j, 0, 0.3 - 0.22 * j)
   for j in 16:
    var v = Vector3(cos(j * 2.4) * sqrt(1.0 - pow(1.0 - 2.0 * (j + 0.5) / 16.0, 2.0)), 1.0 - 2.0 * (j + 0.5) / 16.0, sin(j * 2.4) * sqrt(1.0 - pow(1.0 - 2.0 * (j + 0.5) / 16.0, 2.0)))
    sc.beam(n, v * r, v * r * 1.13, r * 0.008, hull)
    var f = sc.flare(r * 0.09, Color(tone.lightened(0.4), 0.8))
    f.position = v * r * 1.14
    n.add_child(f)
  "Artificial cluster":
   # Suns brought together from far away and set in a lattice, with roads of light from each to its neighbours.
   var spots = [Vector3.ZERO]
   var phi = (1.0 + sqrt(5.0)) / 2.0
   for far in [0.5, 1.0]:
    var all = []
    for a in [-1.0, 1.0]: for b in [-1.0, 1.0]:
     all += [Vector3(0, a, b * phi), Vector3(a, b * phi, 0), Vector3(b * phi, 0, a)]
    if far == 1.0:
     for a in [-1.0, 1.0]: for b in [-1.0, 1.0]:
      all += [Vector3(0, a / phi, b * phi) * 1.1, Vector3(a / phi, b * phi, 0) * 1.1, Vector3(b * phi, 0, a / phi) * 1.1]
      for c in [-1.0, 1.0]: all.append(Vector3(a, b, c) * 1.1)
    for v in all: spots.append(v.normalized() * far * r)
   var hues = [Color("9fc4ff"), Color("ffffff"), Color("ffe3a8"), Color("ffb27a"), Color("ff8f6a"), Color("cfe0ff")]
   for j in spots.size():
    var col = hues[(j * 7 + 2) % 6]
    var big = r * (0.34 if j == 0 else (0.2 + 0.07 * ((j * 5) % 3)))
    for e in [[1.0, 0.9], [0.4, 1.0]]:
     var f = sc.flare(big * e[0] * (1.5 if e[0] == 1.0 else 1.0), Color(col.lerp(Color.WHITE, 0.0 if e[0] == 1.0 else 0.6), e[1]))
     f.position = spots[j]
     n.add_child(f)
    # Each sun sits in a cradle that holds it where it was put.
    var ring = sc.part(n, sc.hoop(big * 0.3, big * 0.34), hull if j % 2 else gold, spots[j])
    ring.basis = Basis.from_euler(Vector3(j * 1.3, 0, j * 0.7))
    for q in range(j):
     if spots[j].distance_to(spots[q]) < r * 0.56: thread(sc, n, spots[j], spots[q], r * 0.007, Color(0.45, 0.85, 1.0).lerp(tone, 0.3), 0.9)
   for j in 3:
    var hoop = sc.part(n, sc.hoop(r * 1.2, r * 1.235), [hull, dark, lit][j])
    hoop.basis = Basis.from_euler(Vector3(PI / 2 * int(j > 0), 0, PI / 2 * int(j == 2) + 0.2))
   sc.suns_at(1, 0.01, func(_k): return [Vector3.ZERO, 0.001, Color.BLACK]).queue_free()
   var g = RandomNumberGenerator.new()
   g.seed = 9
   n.add_child(sc.suns_at(260, r * 0.05, func(_k): return [Vector3(g.randfn(), g.randfn(), g.randfn()).limit_length(2.2) * r * 0.42, 0.4 + g.randf(), Color(hues[g.randi() % 6], 0.5)]))
  "Artificial galaxy":
   # A new galaxy wound up from raw gas inside a wheel, with the engines that turn it standing round the rim.
   var body = preload("res://src/galaxies.gd").body(sc, sc.sim.cosmos, {"name": "Artificial galaxy", "kind": "Spiral"}, r * 1.9, 0.95)
   n.add_child(body)
   sc.part(n, sc.hoop(r * 1.02, r * 1.08), hull)
   sc.part(n, sc.hoop(r * 1.0, r * 1.02), lit)
   for s in [-1, 1]: sc.part(n, sc.hoop(r * 1.1, r * 1.125), gold, Vector3(0, s * r * 0.12, 0))
   for j in 24:
    var a = TAU * j / 24.0
    var out = Vector3(cos(a), 0, sin(a))
    if j % 2 == 0:
     sc.part(n, sc.brick(Vector3(0.12, 0.26, 0.09) * r), dark if j % 4 else hull, out * r * 1.1, Vector3(0, -a, 0))
     sc.part(n, sc.tube(r * 0.02, r * 0.2, r * 0.045), gold, out * r * 1.0, Vector3(0, -a, PI / 2))
     thread(sc, n, out * r * 0.95, out.rotated(Vector3.UP, 0.5) * r * 0.62, r * 0.006, Color(0.6, 0.8, 1.0), 1.1)
    var f = sc.flare(r * (0.16 if j % 2 else 0.24), Color(Color("8fd0ff") if j % 2 else tone.lightened(0.3), 0.8))
    f.position = out * r * 1.1
    n.add_child(f)
   n.rotation = Vector3(0.35, 0, 0.2)
  "Space elevator":
   # A port at sea, three cables up from it with lifts on the way, and a turning town at the height where it stands still.
   sc.part(n, sc.tube(r * 0.09, r * 0.03, r * 0.05), hull, Vector3(0, r * 1.0, 0))
   sc.part(n, sc.hoop(r * 0.075, r * 0.1), lit, Vector3(0, r * 1.01, 0))
   for j in 3:
    var a = TAU * j / 3.0
    var o = Vector3(cos(a), 0, sin(a)) * r
    sc.beam(n, o * 0.03 + Vector3.UP * r, o * 0.012 + Vector3.UP * r * 2.75, r * 0.0055, hull)
   for j in 5:
    var h = 1.18 + 0.27 * j
    sc.part(n, sc.tube(r * 0.03, r * 0.05), dark if j % 2 else hull, Vector3(0, r * h, 0))
    sc.part(n, sc.hoop(r * 0.03, r * 0.042), lit, Vector3(0, r * h, 0))
   var top = Vector3(0, r * 2.35, 0)
   sc.part(n, sc.tube(r * 0.06, r * 0.3), hull, top)
   sc.part(n, sc.hoop(r * 0.2, r * 0.26), hull, top)
   sc.part(n, sc.hoop(r * 0.258, r * 0.268), sc.skin(Color("bfe9ff"), 0.0, 1.9), top)
   sc.part(n, sc.hoop(r * 0.13, r * 0.155), gold, top + Vector3.UP * r * 0.1)
   for j in 8:
    var a = TAU * j / 8.0
    var o = Vector3(cos(a), 0, sin(a))
    if j % 2 == 0: sc.beam(n, top + o * r * 0.05, top + o * r * 0.21, r * 0.009, dark)
    sc.part(n, sc.brick(Vector3(0.05, 0.07, 0.06) * r), dark if j % 2 else lit, top + o * r * 0.235, Vector3(0, -a, 0))
   var wing = sc.skin(Color("27468c"), 0.7)
   for s in [-1, 1]: for q in 3: sc.part(n, sc.brick(Vector3(0.13, 0.006, 0.19) * r), wing, top + Vector3(s * r * (0.36 + 0.145 * q), 0, 0))
   sc.part(n, sc.tube(r * 0.01, r * 0.6), dark, top, Vector3(0, 0, PI / 2))
   # A captured rock at the far end keeps the cable tight.
   var rock = sc.part(n, null, sc.skin(Color("7b6a58"), 0.05), Vector3(0, r * 2.82, 0))
   var stone = SphereMesh.new()
   stone.radius = r * 0.1
   stone.height = r * 0.17
   stone.radial_segments = 11
   stone.rings = 6
   rock.mesh = stone
   n.rotation.z = 1.15
 return n
