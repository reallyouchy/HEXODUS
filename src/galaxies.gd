extends RefCounted
## Galaxies as solid things: a body of light with depth, made by art/galaxy_body.gdshader, and suns strewn through it.
const Suns = preload("res://src/suns.gd")

## How high each form stands beside its radius.
const SLAB = {2: 1.0, 3: 0.62, 4: 1.0, 5: 1.0, 8: 0.72, 9: 1.0, 10: 1.0}

## One galaxy, `size` across, by its kind in cosmos.gd.
static func body(scape, cosmos, g, size, fade = 1.0):
 var look = cosmos.look(g)
 var kind = look.kind
 var home = g.name == "Home galaxy"
 var form = look.form
 var r = look.rng
 if kind[5] == "faint": fade *= 0.45
 var old = look.old
 var young = look.young
 var rosy = look.rosy
 var arms = look.arms
 var wind = look.wind
 var squash = look.squash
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
 root.add_child(strew(scape, cosmos, look, r, size * 0.5, fade))
 if kind[5] == "jets":
  root.add_child(scape.flare(size * 0.3, Color(0.8, 0.9, 1.0, 0.9 * fade)))
  for s in 2:
   var jet = Suns.show(root, Suns.pipe(Suns.straight(size * 0.95), func(t): return size * (0.008 + 0.075 * t * t)), Suns.fire(1, Color("eaf2ff"), Color("7a6cff"), 0.9 * fade, r.randf() * 20.0))
   jet.rotation.x = PI * s
 return root

## Single suns in the arms, the ball or the ring, so that the whole shifts against itself as the eye goes by.
static func strew(scape, cosmos, look, r, wide, fade):
 var form = look.form
 var many = {5: 420, 2: 260, 9: 260, 8: 420}.get(form, 340)
 return scape.suns_at(many, wide * 0.045, func(k):
  var p = cosmos.lie(r, look, pow(r.randf(), 0.75) * 0.92, k)
  var warm = clampf(1.2 * exp(-p.length() * 4.5) + 0.3 * r.randf(), 0.0, 1.0) if form not in [2, 9, 3] else 0.9
  return [p * wide, 0.35 + 1.5 * pow(r.randf(), 6.0), Color(look.young.lerp(Color.WHITE, 0.4).lerp(look.old, warm), (0.25 + 0.5 * r.randf()) * fade)])
