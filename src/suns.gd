extends RefCounted
## Draws the sun or suns of a system and all that goes on round them, from the kinds in starkinds.gd.
const Starkinds = preload("res://src/starkinds.gd")
const HOT = {"F7": Color(1.0, 0.98, 0.96), "G2": Color(1.0, 0.95, 0.84), "G5": Color(1.0, 0.92, 0.78), "G8": Color(1.0, 0.89, 0.72), "K1": Color(1.0, 0.8, 0.58),
 "O": Color(0.62, 0.75, 1.0), "B": Color(0.7, 0.82, 1.0), "A": Color(0.86, 0.92, 1.0), "F": Color(1.0, 0.98, 0.96), "G": Color(1.0, 0.95, 0.84), "K": Color(1.0, 0.8, 0.58), "M": Color(1.0, 0.6, 0.42)}

## The colour of the brightest sun, and so of the light on its worlds.
static func tone(star):
 var kind = Starkinds.sort(star)
 var c = kind[3][0][1]
 if c == "000000": return Color(1.0, 0.74, 0.5)
 if c: return Color(c)
 var cls = star.get("class", star.get("cls", "G2"))
 return HOT.get(cls, HOT.get(str(cls).left(1), HOT.G2))
## What falls on a world: the same colour, a little paler, since eyes grow used to any light. Every view of a world takes its
## light from here, from orbit and on the ground.
static func shine(star):
 var c = tone(star).lerp(Color.WHITE, 0.2)
 return c * (0.72 if "dim" in Starkinds.sort(star)[4] else 1.0)

## The same light set against that of our own sun, by which the ground is lit at home.
static func against(star):
 var c = shine(star)
 var home = HOT.G2.lerp(Color.WHITE, 0.2)
 return Color(c.r / home.r, c.g / home.g, c.b / home.b)

static func fire(form, hot, cool, power = 1.0, seed_ = 0.0):
 var m = ShaderMaterial.new()
 m.shader = preload("res://art/sunfire.gdshader")
 for e in [["form", form], ["hot", hot], ["cool", cool], ["power", power], ["seed", seed_]]: m.set_shader_parameter(e[0], e[1])
 return m
static func show(parent, mesh, mat, at = Vector3.ZERO):
 var m = MeshInstance3D.new()
 m.mesh = mesh
 m.material_override = mat
 m.position = at
 m.cast_shadow = 0
 parent.add_child(m)
 return m
## A ball of gas with depth, as wide as `far` from its middle. See art/nebula.gdshader.
static func gas(parent, far, form, hot, cool, power, depth = 0.5, seed_ = 0.0, inner = 0.4):
 var m = ShaderMaterial.new()
 m.shader = preload("res://art/nebula.gdshader")
 var weak = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
 for e in [["form", form], ["hot", hot], ["cool", cool], ["power", power], ["depth", depth], ["seed", seed_], ["inner", inner], ["steps", 14 if weak else 26], ["fog", fog()]]: m.set_shader_parameter(e[0], e[1])
 var ball = SphereMesh.new()
 ball.radius = 1.02
 ball.height = 2.04
 ball.radial_segments = 32
 ball.rings = 16
 var out = show(parent, ball, m)
 out.scale = Vector3.ONE * far
 return out
static var fog_tex
## A block of cloud, the same on opposite sides, that every shader of gas out here reads.
static func fog():
 if not fog_tex:
  var f = FastNoiseLite.new()
  f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
  f.seed = 5
  f.frequency = 0.055
  f.fractal_octaves = 4
  fog_tex = ImageTexture3D.new()
  var n = 48
  var rows = f.get_seamless_image_3d(n, n, n)
  fog_tex.create(rows[0].get_format(), n, n, n, false, rows)
 return fog_tex
## A black hole of a size, with the fire round it or without.
static func hole(parent, wide, fire_):
 var m = ShaderMaterial.new()
 m.shader = preload("res://art/blackhole.gdshader")
 for e in [["fire", fire_], ["fog", fog()]]: m.set_shader_parameter(e[0], e[1])
 var ball = SphereMesh.new()
 ball.radius = 3.6
 ball.height = 7.2
 var out = show(parent, ball, m)
 out.scale = Vector3.ONE * wide
 return out
## A tube through a line of points, as wide at each as `wide` says. UV.y runs down its length.
static func pipe(pts, wide):
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var n = pts.size() - 1
 var rows = []
 for i in n + 1:
  var way = (pts[mini(n, i + 1)] - pts[maxi(0, i - 1)]).normalized()
  var side = way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
  rows.append([side, way.cross(side).normalized()])
 for k in n:
  for s in 16:
   for v in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
    var i = k + v[0]
    var a = TAU * (s + v[1]) / 16.0
    var out = rows[i][0] * cos(a) + rows[i][1] * sin(a)
    st.set_uv(Vector2((s + v[1]) / 16.0, i / float(n)))
    st.set_normal(out)
    st.add_vertex(pts[i] + out * wide.call(i / float(n)))
 return st.commit()
static func straight(high, n = 12): return range(n + 1).map(func(k): return Vector3.UP * high * k / float(n))

## Builds everything for one system. Returns {"root": the middle, "suns": [[node, its row]], "turns": [[node, axis, pace]]}.
## `size` is what our own star measures on the map.
static func raise(scape, star, size):
 var kind = Starkinds.sort(star)
 var extra = kind[4]
 var root = Node3D.new()
 var out = {"root": root, "suns": [], "turns": []}
 var r = RandomNumberGenerator.new()
 r.seed = hash([star.get("name", ""), "suns"])
 var seed_ = r.randf() * 40.0
 var first = tone(star)
 for row in kind[3]:
  var hole = row[1] == "000000"
  var col = Color(row[1]) if row[1] else first
  var wide = row[0] * size
  var ball
  if hole: ball = Node3D.new()
  else:
   var sm = ShaderMaterial.new()
   sm.shader = preload("res://art/star.gdshader")
   sm.set_shader_parameter("map", preload("res://art/space/sun.webp"))
   sm.set_shader_parameter("tint", col * (0.5 if "dim" in extra else 1.0))
   var odd = row[1] != "" or str(star.get("class", "G")).left(1) in ["O", "B", "A", "M"]
   sm.set_shader_parameter("strange", float(odd))
   ball = scape.ball(wide, sm, 64)
   var crown = MeshInstance3D.new()
   var q = QuadMesh.new()
   # Small hot stars shine out farther for their size than large ones.
   var reach = lerpf(24.0, 12.0, clampf((row[0] - 0.2) / 0.6, 0.0, 1.0)) * (0.7 if "dim" in extra or "cloud" in extra else 1.0)
   q.size = Vector2.ONE * wide * reach
   crown.mesh = q
   var cm = ShaderMaterial.new()
   cm.shader = preload("res://art/corona.gdshader")
   cm.set_shader_parameter("disc", 2.0 / reach)
   cm.set_shader_parameter("tint", col * Color(1.0, 0.8, 0.52) if not odd else col.lerp(Color.WHITE, 0.1) * (0.35 if "dim" in extra else 0.9))
   crown.material_override = cm
   crown.custom_aabb = AABB(Vector3.ONE * -wide * reach, Vector3.ONE * wide * reach * 2.0)
   ball.add_child(crown)
  if "squash" in extra: ball.scale = Vector3(1.0, 0.76, 1.0)
  root.add_child(ball)
  out.suns.append([ball, row])
 var body = out.suns[0][0]
 var wide0 = kind[3][0][0] * size
 for k in extra:
  match k:
   "flares":
    # Loops of fire that stand on the face of the star.
    for j in 7:
     var arc = []
     var high = r.randf_range(0.28, 0.75)
     var foot = r.randf_range(0.18, 0.42)
     for i in 17:
      var a = PI * i / 16.0
      arc.append(Vector3(cos(a) * foot, 0.9 + sin(a) * high * 0.5, sin(a) * foot * 0.3) * wide0)
     var loop = show(body, pipe(arc, func(t): return wide0 * (0.02 + 0.025 * sin(t * PI))), fire(6, Color("ffe0a8"), first, 1.5, j * 3.0))
     loop.basis = Basis.from_euler(Vector3(r.randf() * TAU, r.randf() * TAU, r.randf() * TAU))
   "veil", "wind", "husk", "cloud":
    var e = {"veil": [5.4, Color(1.0, 0.62, 0.4), Color(0.7, 0.16, 0.08), 0.36, 0.7], "wind": [6.4, Color(0.75, 0.88, 1.0), Color(0.25, 0.42, 1.0), 0.2, 0.65], "husk": [8.6, Color(0.55, 1.0, 0.9), Color(1.0, 0.3, 0.42), 0.8, 0.18], "cloud": [12.0, Color(1.0, 0.72, 0.8), Color(0.42, 0.3, 0.95), 0.6, 1.0]}[k]
    if k in ["husk", "cloud"]:
     # No two clouds are of the same gases.
     var turn = r.randf()
     e[1] = Color.from_hsv(fposmod(e[1].h + turn, 1.0), 0.4, 1.0)
     e[2] = Color.from_hsv(fposmod(e[1].h + r.randf_range(0.3, 0.55), 1.0), 0.78, 0.9)
    if "dim" in extra: e = [e[0], Color(0.62, 0.42, 0.3), Color(0.22, 0.14, 0.2), 0.7, 1.0]
    gas(root, e[0] * 0.5 * size * (kind[3][0][0] if k in ["veil", "wind"] else 1.0), 0, e[1], e[2], e[3] * 1.5, e[4], seed_)
    if k == "husk": gas(root, e[0] * size * 0.29, 0, e[2].lerp(e[1], 0.5), e[1], e[3], e[4], seed_ + 17.0)
   "ring":
    var hoop = gas(root, wide0 * 2.0, 1, Color("e6f0ff"), Color("7a9cff"), 0.55, 0.5, seed_, 0.64)
    hoop.rotation = Vector3(0.12, 0, 0.1)
   # A hole of a few suns' mass is small: little wider than a star, with its fire round it.
   "disc": hole(root, size * 0.42, 1.0).rotation = Vector3(0.3, 0, 0.16)
   "rim": hole(root, size * 0.46, 0.0)
   "jets", "beams":
    var jet = k == "jets"
    var axis = Node3D.new()
    root.add_child(axis)
    axis.rotation = Vector3(0.3, 0, 0.16) if jet else Vector3(0.0, 0.0, 0.55)
    var spin = Node3D.new()
    axis.add_child(spin)
    var far = size * (7.5 if jet else 9.0)
    for s in 2:
     for layer in 2:
      var core = layer == 0
      var cone = show(spin, pipe(straight(far * (0.8 if core else 1.0)), func(t): return size * ((0.08 + 0.5 * t) if jet else (0.05 + 0.62 * t)) * (0.35 if core else 1.0)), fire(1, Color("f2f7ff"), Color("5f86ff") if star.get("kind", "") != "Nebula" else Color("8fe8ff"), 1.4 if core else 0.75, seed_ + s))
      cone.rotation.x = PI * s
    if not jet:
     # The beams stand off the pole that it turns about, and so they sweep.
     spin.rotation.x = 0.7
     axis.rotation = Vector3.ZERO
     out.turns.append([axis, Vector3.UP, 1.3])
   "field":
    for j in 10:
     var a = TAU * j / 10.0
     var line = []
     for i in 33:
      var th = lerpf(0.22, PI - 0.22, i / 32.0)
      var far = size * (1.9 if j % 2 else 1.35) * pow(sin(th), 2.0)
      line.append(Vector3(sin(th) * far * cos(a), cos(th) * far, sin(th) * far * sin(a)))
     show(root, pipe(line, func(_t): return size * 0.012), fire(6, Color("f0dcff"), Color("9a5cff"), 1.1, j))
   "ripples": show(root, scape.annulus(size * 0.9, size * 3.4, 72), fire(3, Color("dbe8ff"), Color("5a78ff"), 0.5))
   "bridge":
    var skin_ = scape.ball(1.0, body.material_override, 48)
    skin_.scale = Vector3(1.05, 0.5, 0.5) * size
    root.add_child(skin_)
    out.turns.append([skin_, Vector3.ZERO, 0.0])
    skin_.set_meta("between", true)
   "stream":
    # Drawn between the two as they stand at the start, and carried round with them.
    var hub = Node3D.new()
    hub.set_meta("between", true)
    root.add_child(hub)
    out.turns.append([hub, Vector3.ZERO, 0.0])
    var a = -kind[3][0][2] * size
    var b = kind[3][1][2] * size
    var flow = []
    for i in 25:
     var t = i / 24.0
     var sweep = sin(t * PI) * 0.34 * size + t * t * 0.42 * size
     flow.append(Vector3(lerpf(a + wide0 * 0.8, b - 0.1 * size, t), 0.0, sweep * (1.0 - smoothstep(0.8, 1.0, t))))
    show(hub, pipe(flow, func(t): return size * lerpf(0.42, 0.05, sqrt(t))), fire(5, Color("dfeaff"), Color("ff7a3c"), 1.3, seed_))
    gas(hub, size * 0.85, 1, Color("eaf2ff"), Color("ff8a4a"), 0.8, 0.5, seed_, 0.28).position = Vector3(b, 0, 0)
   "swarm":
    var many = scape.suns_at(1500, 0.3, func(_k):
     var v = Vector3(r.randfn(), r.randfn(), r.randfn()).normalized() * size * (0.8 + 2.4 * pow(r.randf(), 1.6))
     return [v, 0.4 + 1.6 * pow(r.randf(), 5.0), Color(["ffd9a0", "ffb070", "fff2dc", "ff9a6a"][r.randi() % 4])])
    root.add_child(many)
    out.turns.append([many, Vector3.UP, 0.02])
 return out

## Where every sun stands at a time. The whole goes round its common middle.
static func move(rig, turn, spin):
 for e in rig.suns:
  var row = e[1]
  if row[3]:
   var a = TAU * (turn / row[3] + row[4])
   e[0].position = Vector3(cos(a), 0, sin(a)) * row[2] * rig.size
  e[0].rotation.y = spin * 0.02
 for e in rig.turns:
  if e[0].has_meta("between"):
   var way = rig.suns[1][0].position - rig.suns[0][0].position
   e[0].rotation.y = atan2(-way.z, way.x)
  else: e[0].basis = Basis(e[1], fposmod(spin * e[2], TAU))

## A system on the map of the galaxy: its suns as small balls that give light, and what goes on round them.
static func token(scape, row, col):
 var kind = Starkinds.sort(row)
 var extra = kind[4]
 var root = Node3D.new()
 var wide = {"O": 1.8, "B": 1.6, "A": 1.35, "F": 1.2, "G": 1.1, "K": 1.0}.get(row.cls, 0.85)
 if row.kind != "Star": wide = 1.0
 var r = RandomNumberGenerator.new()
 r.seed = hash([row.name, "token"])
 for e in kind[3]:
  if e[1] == "000000": continue
  var tint = Color(e[1]) if e[1] else col
  var big = wide * clampf(e[0], 0.45, 1.5)
  var at = Vector3(cos(e[4] * TAU), 0, sin(e[4] * TAU)) * e[2] * 0.24
  var sun = scape.ball(0.14 * big, bright(tint), 16)
  sun.position = at
  root.add_child(sun)
  var halo = scape.flare(big, Color(tint, 0.85 if "dim" not in extra else 0.35))
  halo.position = at
  root.add_child(halo)
 if "disc" in extra or "rim" in extra:
  # Only the holes at the hearts of galaxies are huge. One of a few suns is drawn not much wider than a star.
  var vast = row.get("name", "") == "Core" or str(row.get("name", "")).ends_with("heart")
  hole(root, 0.2 if vast else 0.075, 1.0 if "disc" in extra else 0.0).rotation = Vector3(0.35, 0, 0.2)
  if "disc" in extra: root.add_child(scape.flare(1.6 if vast else 0.7, Color(1.0, 0.55, 0.25, 0.3)))
 if "beams" in extra or "jets" in extra: for s in 2:
  var beam = show(root, pipe(straight(1.5, 4), func(t): return 0.02 + 0.09 * t), fire(1, Color("f2f7ff"), Color("5f86ff"), 1.2, s))
  beam.rotation = Vector3(0.5 + PI * s, 0, 0.0)
 if "ring" in extra: gas(root, 0.5, 1, Color("e6f0ff"), Color("7a9cff"), 0.8, 0.5, 1.0, 0.6)
 if "husk" in extra or "cloud" in extra:
  var turn = r.randf()
  var tones = [Color.from_hsv(fposmod(0.46 + turn, 1.0), 0.4, 1.0), Color.from_hsv(fposmod(0.46 + turn + r.randf_range(0.3, 0.55), 1.0), 0.78, 0.9)] if "dim" not in extra else [Color(0.62, 0.42, 0.3), Color(0.22, 0.14, 0.2)]
  gas(root, 1.9 if "cloud" in extra else 1.2, 0, tones[0], tones[1], 1.5, 1.0 if "cloud" in extra else 0.18, r.randf() * 40.0)
 if row.kind == "Star cluster": for k in 14:
  var one = scape.ball(r.randf_range(0.03, 0.07), bright(Color("cfdcff").lerp(Color("fff0cf"), r.randf())), 10)
  one.position = Vector3(r.randfn(0, 0.45), r.randfn(0, 0.45), r.randfn(0, 0.45))
  one.add_child(scape.flare(0.5, Color(Color("dfe6ff"), 0.7)))
  root.add_child(one)
 return root
static var lit = {}
## The face of a sun seen from far away, one for each colour.
static func bright(col):
 if not lit.has(col):
  lit[col] = ShaderMaterial.new()
  lit[col].shader = preload("res://art/star.gdshader")
  lit[col].set_shader_parameter("map", preload("res://art/space/sun.webp"))
  lit[col].set_shader_parameter("tint", col)
  lit[col].set_shader_parameter("strange", 1.0)
 return lit[col]
