extends Node3D
## The world's clouds, as bodies of vapour in the air rather than a painted layer.
##
## Climate decides what grows where: fair-weather cumulus over warm land and trade-wind seas, towers over
## rainforest, low stratus along cold coasts, lens clouds beside mountains, rippled altocumulus and high
## cirrus along the jet streams. Weather fronts bring their own: rain sheets, thunderheads with anvils,
## snow cloud, and the spiral of a cyclone. Each cloud drifts with the wind belt it lives in, grows,
## and melts away; the shader thins whatever stands between the camera and the land it looks at.
const Almanac = preload("res://src/almanac.gd")
const GOLDEN = 2.399963
## Height of the base above sea level, in world units, then width of one cloud.
const KINDS = {
"cumulus": [0.52, 0.75], "cumulus2": [0.5, 1.0], "congestus": [0.5, 0.95], "thunder": [0.46, 1.3], "stratus": [0.44, 1.9],
"nimbus": [0.47, 1.6], "lens": [0.86, 0.85], "mackerel": [0.95, 1.6], "cirrus": [1.32, 2.0], "rain": [0.5, 0.95], "snow": [0.5, 1.1]}
const LIMIT = 260
var g
var mats = []
var pools = {}
## Each cloud: kind, anchor, size, spin, seed, dark, wanted, present, period.
var fair = []
var foul = []
var going = []
var shown = {}
var wait = 0.0
var clock = 0.0
## A new world opens with its weather already in the sky.
var fresh = true

func setup(globe):
 g = globe
 for k in KINDS:
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.use_custom_data = true
  # Without a colour of its own each instance would count as black and wipe out the kind that the mesh carries in COLOR.
  mm.use_colors = true
  mm.mesh = build(k)
  mm.instance_count = LIMIT
  for i in LIMIT: mm.set_instance_color(i, Color.WHITE)
  mm.visible_instance_count = 0
  var node = MultiMeshInstance3D.new()
  node.multimesh = mm
  var m = ShaderMaterial.new()
  m.shader = preload("res://art/clouds.gdshader")
  m.set_shader_parameter("vapor", preload("res://art/vapor.png"))
  # Higher layers are laid over lower ones.
  m.render_priority = 2 + int(KINDS[k][0] > 0.7) + int(KINDS[k][0] > 1.2)
  mats.append(m)
  node.material_override = m
  node.cast_shadow = 0
  node.custom_aabb = AABB(Vector3.ONE * -13.0, Vector3.ONE * 26.0)
  add_child(node)
  pools[k] = node

# Forms ----------------------------------------------------------------------------------------

func build(kind):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash(kind)
 var puffs = []
 var style = 0.0
 match kind:
  "cumulus", "cumulus2", "congestus", "thunder":
   var tall = {"cumulus": 0.34, "cumulus2": 0.42, "congestus": 0.85, "thunder": 0.92}[kind]
   var n = {"cumulus": 10, "cumulus2": 13, "congestus": 15, "thunder": 17}[kind]
   var slim = 0.72 if kind in ["congestus", "thunder"] else 1.0
   # A flat-bottomed heap: small heads round the edge, big ones climbing over the middle.
   for k in n:
    var q = sqrt((k + 0.4) / n)
    var a = k * GOLDEN + rng.randf() * 0.7
    var r = lerpf(0.21, 0.11, q) * rng.randf_range(0.85, 1.2)
    var y = tall * pow(1.0 - q, 1.15) * rng.randf_range(0.55, 1.0)
    puffs.append([Vector3(sin(a) * q * 0.42 * slim, y * 0.8 + r * 0.45, cos(a) * q * 0.31 * slim), Vector3(r, r * 0.92, r)])
   if kind in ["congestus", "thunder"]:
    for k in 7:
     var f = k / 6.0
     puffs.append([Vector3(0.05 * sin(k * 2.1), 0.12 + tall * 0.75 * f, 0.05 * cos(k * 1.7)), Vector3.ONE * lerpf(0.2, 0.15, f)])
   if kind == "thunder":
    # The anvil spreads downwind where the air stops rising.
    for k in 11:
     var a = k * GOLDEN
     var q = sqrt(k / 11.0)
     puffs.append([Vector3(0.2 + sin(a) * q * 0.48, 0.92 + 0.02 * cos(k * 3.0), cos(a) * q * 0.3), Vector3(0.24, 0.055, 0.19) * (1.15 - 0.45 * q)])
  "stratus", "nimbus":
   for k in 26:
    var q = sqrt((k + 0.5) / 26.0)
    var a = k * GOLDEN
    var r = rng.randf_range(0.1, 0.16) * (1.15 - 0.4 * q)
    puffs.append([Vector3(sin(a) * q * 0.5, r * 0.25, cos(a) * q * 0.36), Vector3(r * 1.25, r * (0.42 if kind == "stratus" else 0.75), r)])
  "lens":
   style = 0.5
   for k in 3: puffs.append([Vector3(0.03 * k, 0.03 + 0.055 * k, 0.0), Vector3(0.46 - 0.1 * k, 0.05 - 0.008 * k, 0.24 - 0.05 * k)])
  "mackerel":
   # Ripples: rows of small tufts, thicker in the middle and breaking up toward the rim.
   for k in 58:
    var q = sqrt((k + 0.5) / 58.0)
    var a = k * GOLDEN
    var v = Vector3(sin(a) * q * 0.5, 0.02, cos(a) * q * 0.34)
    v.x = roundf(v.x * 9.0 + 0.5 * sin(v.z * 9.0)) / 9.0 + 0.03 * rng.randf() + 0.05 * sin(v.z * 7.0)
    var r = lerpf(0.058, 0.028, q) * rng.randf_range(0.7, 1.25)
    puffs.append([v, Vector3(r * 1.15, r * 0.6, r)])
  "cirrus": return sheet()
  "rain", "snow": return shaft()
 return vapour(puffs, style, rng, kind)

## One soft ball of vapour per head, turned to the camera by the shader, with a smaller one budding off it.
func vapour(puffs, style, rng, kind):
 if style == 0.0 and kind != "mackerel":
  for p in puffs.duplicate():
   var a = rng.randf() * TAU
   var up = rng.randf_range(0.0, 0.9)
   var d = Vector3(cos(a) * sqrt(1.0 - up * up), up, sin(a) * sqrt(1.0 - up * up))
   puffs.append([p[0] + d * p[1] * 0.75, p[1] * rng.randf_range(0.45, 0.7)])
 var top = 0.01
 for p in puffs: top = maxf(top, p[0].y + p[1].y)
 # Bottom and back first, crowns last, so bright tops are never painted over by their own base.
 puffs.sort_custom(func(a, b): return a[0].y < b[0].y)
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for p in puffs:
  var out = (p[0] - Vector3(0, top * 0.25, 0)).normalized()
  for e in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]:
   st.set_normal(out)
   st.set_color(Color(style * 0.5, clampf(p[0].y / top, 0.0, 1.0), fposmod(p[0].x * 7.3 + p[0].z * 13.7, 1.0), 1.0))
   st.set_uv(Vector2(e[0], e[1]))
   st.set_uv2(Vector2((p[1].x + p[1].z) * 0.5, p[1].y))
   st.add_vertex(p[0])
 return st.commit()

## High ice cloud: a thin arched sheet whose streaks are drawn by the shader.
func sheet():
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var at = func(a, b): return Vector3(a - 0.5, 0.03 * sin(a * 5.0 + b * 3.0) - 0.08 * (a - 0.5) * (a - 0.5), (b - 0.5) * 0.42 + 0.06 * sin(a * 3.0))
 for i in 10: for j in 4:
  for e in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]:
   var a = (i + e[0]) / 10.0
   var b = (j + e[1]) / 4.0
   st.set_normal(Vector3.UP)
   st.set_color(Color(0.5, 1.0, 0.0))
   st.set_uv(Vector2(a, b))
   st.add_vertex(at.call(a, b))
 return st.commit()

## Falling rain or snow: slanted curtains between the cloud base and the ground.
func shaft():
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for k in 5:
  var a = k * PI / 5.0
  var side = Vector3(cos(a), 0, sin(a)) * 0.36
  var off = Vector3(-sin(a), 0, cos(a)) * 0.08 * (k - 2)
  var lean = Vector3(0.07, -0.5, 0.03)
  for e in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]:
   st.set_normal(Vector3.UP)
   st.set_color(Color(1.0, 1.0 - e[1], 0.0))
   st.set_uv(Vector2(e[0] * 0.5 + 0.5 + k, e[1]))
   st.add_vertex(side * e[0] + off + lean * e[1])
 return st.commit()

# Where they grow ------------------------------------------------------------------------------

func cloud(kind, p, size, seed_value, dark, want, up = 0.0):
 return {"k": kind, "p": p.normalized(), "size": KINDS[kind][1] * size, "spin": seed_value * TAU, "seed": seed_value, "dark": dark, "want": want, "have": 0.0, "open": 1.0, "h": KINDS[kind][0] + up, "period": 70.0 + 60.0 * seed_value, "speed": 0.0}

## The belts: easterly trades, westerlies, polar easterlies, in radians a second about the axis.
static func belt(y): return 0.0028 * -cos(3.0 * asin(clampf(y, -1.0, 1.0)))

## Fair-weather sky. Anchors stay put for a given world; the season changes how many are filled.
func seed_sky():
 fair.clear()
 foul.clear()
 going.clear()
 fresh = true
 var w = g.w
 var many = [260, 480, 760, 950][g.quality]
 var hint = 0
 for i in many:
  var y = 1.0 - 2.0 * (i + 0.5) / many
  var a = i * GOLDEN
  var p = Vector3(sin(a) * sqrt(1.0 - y * y), y, cos(a) * sqrt(1.0 - y * y))
  hint = w.locate(p, hint)
  var r = fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
  var c = cloud("cumulus", p, 1.0, r, 0.0, 0.0)
  c.cell = hint
  c.roll = fposmod(sin(i * 78.233 + 1.7) * 24634.6345, 1.0)
  c.pick = fposmod(sin(i * 39.425 + 0.3) * 11753.417, 1.0)
  fair.append(c)

## How much cloud the player wants to see, from the visual settings.
var amount = 1.0
func choose():
 var w = g.w
 if not w or w.tiles.is_empty(): return
 var turn = g.sim.turn if g.sim else 1
 var thick = clampf(w.opts.get("clouds", 0.45), 0.0, 1.0) * 1.1 if not g.horizon else 0.5
 for c in fair:
  var t = w.tiles[c.cell]
  var lat = absf(t.p.y)
  var wet = Almanac.rain(turn, t) if g.horizon else 0.5
  var hot = Almanac.heat(turn, t) if g.horizon else 0.5
  if t.water: wet = 0.62 if lat < 0.16 else (0.4 if lat < 0.5 else 0.66)
  var peaks = t.kind in ["Mountains", "Volcano"] or t.adj.any(func(j): return w.tiles[j].kind == "Mountains")
  var kind = "cumulus" if c.pick < 0.55 else "cumulus2"
  var chance = 0.12 + 0.62 * wet
  var size = 0.75 + 0.6 * c.seed
  var up = 0.0
  if c.roll > 0.82:
   # A share of the sky belongs to the upper layers whatever the ground below is doing.
   kind = "cirrus" if c.pick < 0.45 + 0.3 * float(lat > 0.45) else "mackerel"
   chance = 0.62
   c.want = float(c.pick < (chance + 0.2) * minf(amount, 1.2))
  else:
   if peaks and c.pick < 0.3 and lat > 0.25: kind = "lens"
   elif hot > 0.62 and wet > 0.58:
    if c.pick < 0.42: kind = "congestus"
    if c.pick < 0.07: kind = "thunder"
   elif hot < 0.34 and wet > 0.42 or t.water and lat > 0.55 and c.pick < 0.6: kind = "stratus"
   elif t.water and lat > 0.25 and lat < 0.5 and c.pick < 0.3: kind = "stratus"
   elif hot > 0.6 and wet < 0.3: chance = 0.07
   if peaks: up = 0.14
   c.want = float(c.roll / 0.82 < chance * (0.62 + thick * 0.76) * amount)
  if kind != c.k:
   c.k = kind
   c.have = 0.0
  c.size = KINDS[kind][1] * size
  c.h = KINDS[kind][0] + up + 0.05 * c.seed
  c.dark = 0.45 if kind == "thunder" else 0.0
  # Weather systems bring their own cloud and push fair weather aside.
  for f in fronts: if f[3] >= 0 and c.p.angle_to(f[0]) < f[1] * 1.1: c.want = 0.0

var fronts = []
func set_fronts(data):
 fronts = []
 for j in data[1].size():
  if data[1][j] < -0.5: continue
  var f = data[0][j]
  fronts.append([Vector3(f.x, f.y, f.z).normalized(), f.w, j, int(data[1][j] + 0.5)])
 for c in foul:
  c.want = 0.0
  going.append(c)
 foul = []
 var rng = RandomNumberGenerator.new()
 for f in fronts:
  rng.seed = hash(f[0])
  var e1 = f[0].cross(Vector3(0.0013, 1.0, 0.0007)).normalized()
  var e2 = f[0].cross(e1)
  var place = func(d, a): return f[0] * cos(d) + (e1 * cos(a) + e2 * sin(a)) * sin(d)
  var r = f[1]
  var n = [20, 18, 18, 34][f[3]]
  for k in n:
   var q = sqrt((k + 0.5) / n)
   var a = k * GOLDEN + rng.randf()
   var s = rng.randf()
   var p = place.call(q * r * 0.95, a)
   match f[3]:
    0:
     foul.append(cloud("nimbus", p, 0.9 + 0.4 * s, s, 0.45, 1.0))
     if k % 3 == 0: foul.append(cloud("rain", p, 1.0, s, 0.3, 1.0))
    1:
     foul.append(cloud("thunder" if k < 7 else ("nimbus" if k % 2 else "congestus"), p, 0.9 + 0.5 * s, s, 0.85 if k < 7 else 0.6, 1.0))
     if k < 8: foul.append(cloud("rain", p, 1.15, s, 0.7, 1.0))
    2:
     foul.append(cloud("stratus" if k % 3 else "nimbus", p, 1.0 + 0.3 * s, s, 0.22, 1.0))
     if k % 3 == 0: foul.append(cloud("snow", p, 1.0, s, 0.0, 1.0))
    3:
     # Two arms wound round a clear eye, walled by towers, trailing high ice outward.
     var tt = float(k) / n
     var arm = float(k % 2) * PI
     var way = 1.0 if f[0].y > 0.0 else -1.0
     p = place.call(r * (0.17 + 0.85 * tt), (arm + tt * 5.6) * way)
     foul.append(cloud("congestus" if k < 9 else ("nimbus" if k % 3 else "thunder"), p, 0.75 + 0.5 * tt, s, 0.55 - 0.25 * tt, 1.0))
     if k % 4 == 0: foul.append(cloud("cirrus", place.call(r * (0.5 + 0.7 * tt), (arm + tt * 5.6 + 0.4) * way), 0.8, s, 0.0, 1.0))
     if k % 4 == 1: foul.append(cloud("rain", p, 0.9, s, 0.6, 1.0))
 if g.quality == 0: foul = foul.filter(func(c): return c.seed < 0.6)
 if fair: choose()

## Where the wind has carried a cloud by now.
func drift(c):
 if not c.has("cell"): return c.p
 return c.p.rotated(Vector3.UP, belt(c.p.y) * (1.6 if c.k in ["cirrus", "mackerel"] else 1.0) * (fposmod(clock / c.period + c.seed, 1.0) - 0.5) * c.period)

# Every frame ----------------------------------------------------------------------------------

func tick(delta, eye, motion):
 if not visible or not g.w: return
 if motion: clock += delta
 wait -= delta
 if wait <= 0.0:
  wait = 0.35
  shown.clear()
  # Nothing past the horizon needs drawing; high cloud shows a little beyond it.
  var axis = eye.normalized()
  var limit = cos(minf(PI, acos(clampf(10.0 / eye.length(), -1.0, 1.0)) + 0.52))
  going = going.filter(func(c): return c.have > 0.01)
  for list in [fair, foul, going]:
   for c in list:
    if c.want < 0.01 and c.have < 0.01 or axis.dot(c.p) < limit - 0.2: continue
    # Only country that has been seen has weather; the rest lies under the cloud deck.
    if not g.title:
     c.over = g.w.locate(drift(c), c.get("over", c.get("cell", 0)))
     c.open = float(g.laid(c.over))
    if c.open < 0.5 and c.have < 0.01: continue
    if c.want < 0.01 and c.have < 0.01 or axis.dot(c.p) < limit - 0.12: continue
    if not shown.has(c.k): shown[c.k] = []
    if shown[c.k].size() < LIMIT: shown[c.k].append(c)
  # Far clouds first, so near ones lie over them.
  for k in shown: shown[k].sort_custom(func(a, b): return axis.dot(a.p) < axis.dot(b.p))
 var ease_ = 1.0 - exp(-delta * 0.9) if not fresh else 1.0
 fresh = false
 for k in pools:
  var list = shown.get(k, [])
  pools[k].visible = not list.is_empty()
  var mm = pools[k].multimesh
  mm.visible_instance_count = list.size()
  for i in list.size():
   var c = list[i]
   c.have = lerpf(c.have, c.want * c.open, ease_)
   var life = 1.0
   var p = c.p
   if c.has("cell"):
    var f = fposmod(clock / c.period + c.seed, 1.0)
    life = smoothstep(0.0, 0.16, f) * (1.0 - smoothstep(0.8, 1.0, f))
    p = drift(c)
   var size = c.size * (0.45 + 0.55 * life * c.have)
   # High streaks and anvils lie along the wind; heaps face every way.
   var east = Vector3.UP.cross(p).normalized() * (signf(belt(p.y)) if absf(belt(p.y)) > 1e-5 else 1.0)
   var b = Basis(east, p, east.cross(p))
   if k not in ["cirrus", "thunder", "mackerel", "lens"]: b = b * Basis(Vector3.UP, c.spin)
   elif k == "cirrus": b = b * Basis(Vector3.UP, 0.5 * (c.seed - 0.5))
   mm.set_instance_transform(i, Transform3D(b.scaled_local(Vector3.ONE * size), p * (10.0 + c.h)))
   mm.set_instance_custom_data(i, Color(c.dark, c.seed, life * c.have, 0.0))
