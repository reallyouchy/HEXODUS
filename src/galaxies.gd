extends RefCounted
## Galaxies as solid things: a body of light with depth, made by art/galaxy_body.gdshader, and suns strewn through it.
const Suns = preload("res://src/suns.gd")

## How high each form stands beside its radius.
const SLAB = {2: 1.0, 3: 0.62, 4: 1.0, 5: 1.0, 8: 0.72, 9: 1.0, 10: 1.0}

## One galaxy, `size` across, by its kind in cosmos.gd.
static func body(scape, cosmos, g, size, fade = 1.0):
 var kind = cosmos.sort(g)
 var home = g.name == "Home galaxy"
 var form = 20 if home else kind[2]
 var r = RandomNumberGenerator.new()
 r.seed = hash(g.name)
 if kind[5] == "faint": fade *= 0.45
 var old = [Color("ffcf94"), Color("ffb27a"), Color("ffe3b8"), Color("ffc4a0")][r.randi() % 4]
 var young = [Color("7fa8ff"), Color("9fd0ff"), Color("a795ff"), Color("6fd6e8"), Color("c9d6ff")][r.randi() % 5]
 var rosy = [Color("ff5c8d"), Color("ff7a5a"), Color("e86bff")][r.randi() % 3]
 if kind[0] == "Blue dwarf":
  old = Color("cfe4ff")
  young = Color("4f86ff")
  rosy = Color("5fe0ff")
 var arms = float(kind[3]) + (r.randi() % 2 if kind[3] > 2 else 0)
 var wind = r.randf_range(2.2, 4.4) * (1 if r.randf() < 0.5 else -1)
 var squash = Vector3(1.0, r.randf_range(0.45, 0.95), r.randf_range(0.6, 1.0))
 var slab = 1.0 if kind[5] in ["ring", "wind"] else SLAB.get(form, 0.3)
 var root = Node3D.new()
 var m = MeshInstance3D.new()
 var box = BoxMesh.new()
 box.size = Vector3(2.0, 2.0 * slab, 2.0)
 m.mesh = box
 m.scale = Vector3.ONE * size * 0.5
 m.cast_shadow = 0
 var mat = ShaderMaterial.new()
 mat.shader = preload("res://art/galaxy_body.gdshader")
 var weak = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
 for e in [["form", form], ["slab", slab], ["seed", r.randf() * 40.0], ["arms", arms], ["wind", wind], ["squash", squash], ["core", old], ["limb", young], ["nursery", rosy], ["power", fade * r.randf_range(0.9, 1.3)],
  ["steps", 16 if weak else (26 if slab < 0.7 else 32)], ["bulge", 1.9 if kind[5] == "bulge" else 1.0], ["extra", {"ring": 1, "wind": 2}.get(kind[5], 0)], ["fog", Suns.fog()]]: mat.set_shader_parameter(e[0], e[1])
 if home: mat.set_shader_parameter("chart", preload("res://art/space/galaxy.webp"))
 m.material_override = mat
 root.add_child(m)
 root.add_child(strew(scape, form, r, size * 0.5, arms, wind, squash, old, young, fade))
 if kind[5] == "jets":
  root.add_child(scape.flare(size * 0.3, Color(0.8, 0.9, 1.0, 0.9 * fade)))
  for s in 2:
   var jet = Suns.show(root, Suns.pipe(Suns.straight(size * 0.95), func(t): return size * (0.008 + 0.075 * t * t)), Suns.fire(1, Color("eaf2ff"), Color("7a6cff"), 0.9 * fade, r.randf() * 20.0))
   jet.rotation.x = PI * s
 return root

## Single suns in the arms, the ball or the ring, so that the whole shifts against itself as the eye goes by.
static func strew(scape, form, r, wide, arms, wind, squash, old, young, fade):
 var many = {5: 420, 2: 260, 9: 260, 8: 420}.get(form, 340)
 return scape.suns_at(many, wide * 0.045, func(k):
  var far = pow(r.randf(), 0.75) * 0.92
  var p
  match form:
   2, 9: p = Vector3(r.randfn(), r.randfn(), r.randfn()).normalized() * pow(r.randf(), 1.8) * 0.9 * squash
   4: p = Vector3(r.randfn(0.0, 0.33), r.randfn(0.0, 0.18), r.randfn(0.0, 0.26))
   5: p = Vector3(r.randfn(), r.randfn(), r.randfn()) * 0.27
   6:
    var a = r.randf() * TAU
    p = Vector3(cos(a), 0, sin(a)) * r.randfn(0.68, 0.05) + Vector3.UP * r.randfn(0.0, 0.03)
   8: p = Vector3(0.2, 0.05, 0.07) * (1 if k % 2 else -1) + Vector3(r.randfn(0.0, 0.17), r.randfn(0.0, 0.09), r.randfn(0.0, 0.17))
   10: p = Vector3(r.randfn(0.0, 0.2), 0.5 + r.randfn(0.0, 0.06) - (r.randf() * 0.9 if k % 3 == 0 else 0.0), r.randfn(0.0, 0.2))
   _:
    var a = r.randf() * TAU
    # The shader's arms lie where the angle less the winding is a whole part of the turn.
    if arms > 0.0 and form != 20 and form != 7 and k % 4: a = wind * log(maxf(far, 0.26 if form == 1 else 0.05)) + TAU * (r.randi() % int(arms)) / arms + r.randfn(0.0, 0.16)
    p = Vector3(cos(a) * far, r.randfn(0.0, 0.014 + 0.05 * exp(-far * 6.0)), sin(a) * far)
  var warm = clampf(1.2 * exp(-p.length() * 4.5) + 0.3 * r.randf(), 0.0, 1.0) if form not in [2, 9, 3] else 0.9
  return [p * wide, 0.35 + 1.5 * pow(r.randf(), 6.0), Color(young.lerp(Color.WHITE, 0.4).lerp(old, warm), (0.25 + 0.5 * r.randf()) * fade)])
