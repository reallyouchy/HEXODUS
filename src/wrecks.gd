extends RefCounted
## What is struck down still looks like itself. Every model has a damaged twin, with its roof fallen in, its masts snapped
## and its walls holed and scorched, and a ruined one of which only the stumps are left. Both are cut from the model by
## code, once, the first time that they are wanted.
const Works = preload("res://src/works.gd")
const Strata = preload("res://src/strata.gd")
const Fields = preload("res://src/fields.gd")

const HURT = 1
const FALLEN = 2
## Works laid out and brought down, a settlement brought down, and what the grass has taken back since.
const LAID = 3
const OLD = 4
const LAID_OLD = 5
const TOWN = 6
const TOWN_OLD = 7
const MOSS = Color(0.2, 0.27, 0.11)
const WEATHERED = Color(0.42, 0.4, 0.35)
const GREEN = ["Greens", "Hedge", "Haystack", "Mulberry grove"]
const LOOSE = ["Spoil", "Blocks", "Logs", "Stump", "Seep", "Gems", "Net buoys", "Paddy"]
const MASTS = ["Headframe", "Derrick", "Windmill", "Turbine", "Pylon", "Crane", "Pumpjack"]

static func base(k): return k.get_slice("!", 0)
static func growing(k): return k in Fields.CROPS or k in GREEN

## The name of the damaged or fallen twin of a model.
static func twin(s, k, grade):
 k = base(k)
 var n = "%s!%d" % [k, grade]
 if not s.meshes.has(n):
  s.meshes[n] = mangle(s.meshes[k], s.plain(k), grade)
  s.heights[n] = s.meshes[n].get_aabb().end.y
 return n

static func grain(p, k): return 0.5 + 0.5 * sin(p.x * 5.1 + k) * cos(p.z * 5.7 + k * 1.7 + p.y * 2.3)
static func dice(p): return fposmod(sin(floorf(p.x) * 12.9898 + floorf(p.y) * 39.425 + floorf(p.z) * 78.233) * 43758.5453, 1.0)

static func mangle(mesh, k, grade):
 var box: AABB = mesh.get_aabb()
 var tall = maxf(0.0001, box.end.y)
 var wide = maxf(0.0001, maxf(box.size.x, box.size.z))
 var mid = box.get_center()
 var plant = growing(k)
 var mast = not plant and (k in MASTS or tall > 1.3 * wide)
 var snap = tall * (0.46 if grade == HURT else 0.2)
 var salt = float(hash(k) % 97)
 var soot = Color(0.055, 0.045, 0.04) if grade == HURT else Color(0.19, 0.18, 0.15)
 var fall = Basis(Vector3(sin(salt), 0, cos(salt)).normalized(), 1.35)
 var made = ArrayMesh.new()
 for n in mesh.get_surface_count():
  var a = mesh.surface_get_arrays(n)
  var pts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
  var old = pts.duplicate()
  var ups: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
  var tint: PackedColorArray = a[Mesh.ARRAY_COLOR] if a[Mesh.ARRAY_COLOR] != null else PackedColorArray()
  var codes: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
  for j in pts.size():
   var p: Vector3 = pts[j]
   var q: Vector3 = (p - mid) / wide
   if plant:
    p.y = p.y * (0.3 + 0.45 * grain(q * 2.0, salt))
   elif mast:
    if p.y > snap:
     p = Vector3(mid.x, snap, mid.z) + fall * (p - Vector3(mid.x, snap, mid.z))
     ups[j] = fall * ups[j]
     p.y = maxf(p.y, 0.004 * wide)
   else:
    # Roof and wall heads come down unevenly, and what has fallen lies on what still stands.
    var cut = tall * (lerpf(0.3, 1.05, grain(q * 1.6, salt)) if grade == HURT else lerpf(0.07, 0.42, grain(q * 1.9, salt)))
    if p.y > cut:
     p.y = cut + 0.1 * (p.y - cut)
     p.x += 0.03 * wide * sin(q.z * 9.0 + salt)
     ups[j] = ups[j].lerp(Vector3.UP, 0.35).normalized()
   pts[j] = p
   if j < tint.size():
    var c = tint[j]
    var burn = clampf(1.5 * grain(q * 2.6 + Vector3(0, q.y, 0), salt + 3.0) - 0.2 + 0.25 * p.y / tall, 0.12, 0.86) if grade == HURT else 0.4 + 0.3 * grain(q * 2.2, salt)
    if plant: burn = 0.62 + 0.3 * grain(q * 3.0, salt)
    var d = c.lerp(soot, burn)
    # In time soot washes off, stone goes pale, and moss covers whatever faces the sky.
    if grade == OLD:
     d = c.lerp(WEATHERED, 0.5 + 0.25 * grain(q * 2.2, salt))
     d = d.lerp(MOSS, clampf(0.35 + 0.65 * ups[j].y, 0.08, 0.9) * (0.45 + 0.5 * grain(q * 3.1, salt + 7.0)))
    d.a = c.a
    tint[j] = d
   # Sails and pumps stand still.
   if j < codes.size() and codes[j].y > 0.5: codes[j].y = 0.0
  var line: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(pts.size()))
  var kept = PackedInt32Array()
  var gone = (0.4 if grade == HURT else 0.62) if plant else (0.1 if grade == HURT else 0.24)
  for j in range(0, line.size() - 2, 3):
   var c = (old[line[j]] + old[line[j + 1]] + old[line[j + 2]]) / 3.0
   if (plant or c.y > 0.18 * tall) and dice((c - mid) / wide * (9.0 if plant else 7.0) + Vector3.ONE * (salt + 40.0)) < gone: continue
   for e in 3: kept.append(line[j + e])
  if kept.is_empty(): kept = line
  a[Mesh.ARRAY_VERTEX] = pts
  a[Mesh.ARRAY_NORMAL] = ups
  if tint.size(): a[Mesh.ARRAY_COLOR] = tint
  if codes.size(): a[Mesh.ARRAY_TEX_UV] = codes
  a[Mesh.ARRAY_INDEX] = kept
  made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
 return made

## Everything added to a tile since `from` is damaged, or brought down for good. Beasts have run, crops are burnt in
## patches, small things are strewn or gone, and every building keeps its place.
static func ravage(s, out, from, i, grade):
 var big = -1
 for n in range(from, out.size()): if not out[n][0].begins_with("~") and out[n][2] == 0 and s.plain(base(out[n][0])) not in LOOSE and (big < 0 or stands(s, out[n]) > stands(s, out[big])): big = n
 for n in range(out.size() - 1, from - 1, -1):
  var k = base(out[n][0])
  var kind = s.plain(k)
  var luck = s.rand(i, n - from + 211)
  # Nobody has sown here for a long time: a few stalks are all that is left of the crop.
  if grade == OLD and growing(kind) and luck < 0.86:
   out.remove_at(n)
   continue
  if k.begins_with("~") or kind.begins_with("Fish") or not s.meshes.has(k):
   if not s.g.w.tiles[i].water: out.remove_at(n)
   continue
  var small = out[n][2] > 0 or growing(kind) or kind in LOOSE
  if n != big and luck < ((0.34 if small else 0.0) if grade == HURT else (0.72 if small else 0.45)):
   out.remove_at(n)
   continue
  if kind in LOOSE or kind in Works.RES and not growing(kind): continue
  var tr = out[n][1]
  if not growing(kind) and kind not in ["Fence", "City wall", "Wall span", "Sea wall"]:
   var way = s.rand(i, n - from + 77) * TAU
   tr.basis = tr.basis * Basis(Vector3(cos(way), 0, sin(way)), 0.03 + 0.09 * luck)
  out[n] = [twin(s, k, grade), tr, out[n][2]]
static func stands(s, e): return s.meshes[e[0]].get_aabb().size.length() * e[1].basis.x.length() if s.meshes.has(e[0]) else 0.0

# What still stands or lies under the works of today ---------------------------------------------

## Works of an older trade that stay in sight when others are laid out over their ground: the piece that is left.
const DERELICT = {"Mine": "Headframe", "Quarry": "Quarry pit", "Windmill": "Windmill", "Oil well": "Derrick", "Lumber mill": "Sawmill shed", "Camp": "Lodge cabin"}
## Turns that the wreck of a field or a hut can still be made out. Stone lasts for ever.
const FADES = 60
const QUIET = ["built over", "buried under the streets", "abandoned"]
static func violent(e): return not QUIET.any(func(q): return e.how.begins_with(q))

## What the people here before left on this tile, as [model or kind of works, state, what it was], or []. Only the newest layer
## shows. Whatever lies deeper waits for the archeologists. The states are named at the top; 0 is sound.
static func beneath(s, t):
 var list = t.get("strata", [])
 if list.is_empty() or t.water or t.get("natural_id", 0) > 0: return []
 var e = list.back()
 var now = [t.improvement, t.get("building", ""), t.get("broken", "")]
 if e.what in now or e.what == "Earth mound" or t.has("urban"): return []
 var free = now[0] == "" and now[1] == "" and now[2] == ""
 var old = not violent(e) or s.g.sim.turn - e.turn >= FADES
 if DERELICT.has(e.what) and t.improvement and s.meshes.has(DERELICT[e.what]): return [DERELICT[e.what], OLD if old else HURT, e.what]
 if e.what == "Battlefield": return ["Remains field", 0, e.what]
 # Great stones stand for ever, unless somebody threw them down.
 if e.what in Strata.LASTING and s.meshes.has(e.what): return [e.what, FALLEN if violent(e) else 0, e.what]
 var rule = Works.INFRA.get(e.what, {})
 if free and not rule.is_empty() and not rule.get("link", false) and not rule.get("water", false) and e.what not in ["Hydro dam", "Gold dredge", "Canal garden"]: return [e.what, LAID_OLD if old else LAID, e.what]
 var k = e.what
 var look = s.dress(e.age)
 if not s.meshes.has(k): k = s.LOOKS.get(k, k)
 if look == "_f" and not s.meshes.has(k + look): look = "_e"
 if look and s.meshes.has(k + look): k += look
 if s.meshes.has(k): return [k, OLD if old else FALLEN, e.what]
 if e.trade == "home" and free: return ["%s_%d" % ["Town" if e.size > 1 else "Camp", e.age], TOWN_OLD if old else TOWN, e.what]
 return [Strata.LOOKS[Strata.band(e.age)], 0, "ruin"] if e.size > 0 else []

## A mound outlasts whatever is sown around it, or was done to it.
static func mounded(t): return t.improvement in ["", "Farm", "Plantation", "Pasture"] and (t.get("broken", "") == "Earth mound" or t.get("strata", []) and t.strata.back().what in ["Earth mound", "Earth tomb"] and not t.strata.back().how.begins_with("drowned"))

## Set it down on dry ground, no bigger than what people build today: in the middle where the tile is free or fields can be
## laid out around it, and at the edge of anything else.
static func leave(s, i, t, what, out):
 var free = not t.improvement and not t.get("building", "")
 var e = t.strata.back()
 if what[1] in [TOWN, TOWN_OLD]: return hamlet(s, i, t, e, FALLEN if what[1] == TOWN else OLD, out)
 if what[1] in [LAID, LAID_OLD]:
  var from = out.size()
  s.past_age = e.age
  var was = [t.improvement, s.dressing]
  t.improvement = what[0]
  s.dressing = s.dress(t.strata.back().age)
  s.lay_works(i, t, "", out)
  t.improvement = was[0]
  s.dressing = was[1]
  s.past_age = -1
  s.ashore_all(i, out, from)
  # Great stones stand for ever, unless somebody threw them down.
  if what[0] not in Strata.LASTING or violent(e): ravage(s, out, from, i, FALLEN if what[1] == LAID else OLD)
  s.bare[i] = 0.5 if what[1] == LAID else 0.22
  return
 var k = twin(s, what[0], what[1]) if what[1] else what[0]
 var box: AABB = s.meshes[k].get_aabb()
 var wide = maxf(box.size.x, box.size.z)
 var middle = free or t.improvement in Fields.SPREAD
 var size = minf(0.8, (0.2 if middle else 0.15) / wide)
 var v = Fields.plot(s, i, wide * size * 0.5, 0.0 if middle else 0.28, 0.3 if middle else 0.4)
 if v == null: return
 if free: s.bare[i] = maxf(s.bare.get(i, 0.0), 0.55 if what[1] == FALLEN else 0.28)
 s.put(out, k, s.spot(v, i, s.rand(i, 6) * TAU, size, 0.0, 0.5))
 s.hold(v, i, wide * size * 0.5 + 0.055)
 if what[1] in [FALLEN, OLD]: rubble(s, i, v, wide * size * 0.5, what[1], 7 if free else 3, out)

## Broken masonry strewn about the foot of a ruin.
static func rubble(s, i, v, r, grade, n, out):
 for j in n:
  var a = j * s.GOLDEN + s.rand(i, 88) * TAU
  var q = (r + 0.012 + 0.03 * s.rand(i, j + 90)) * s.g.w.spacing
  var at = (v + s.g.pose(v) * Vector3(sin(a) * q, 0, cos(a) * q)).normalized()
  if s.ground_ok(at, i, 0.01, 0.9): s.put(out, "Rubble" if grade == FALLEN else twin(s, "Rubble", OLD), s.spot(at, i, a * 3.0, 0.7 + 0.6 * s.rand(i, j + 99), 0.0, 0.8), 1)

## A settlement that is gone: the shells of its houses about an open place, in the manner of the age that built them.
static func hamlet(s, i, t, e, grade, out):
 s.bare[i] = maxf(s.bare.get(i, 0.0), 0.6 if grade == FALLEN else 0.3)
 s.past_age = e.age
 var camp = e.size < 2
 var many = 4 if camp else 9
 for j in many:
  var a = j * s.GOLDEN + s.rand(i, 61) * TAU
  var q = 0.1 + 0.2 * sqrt(float(j) / many)
  var v = s.offset(i, sin(a) * q, cos(a) * q)
  if not s.ground_ok(v, i, 0.035, 0.8) or s.taken_up(v, i): continue
  var k = "Hut_%s_%d" % [s.climate(t), j % 2] if camp or e.age < 2 else s.farmhouse(t, j)
  if not s.meshes.has(k): continue
  s.put(out, twin(s, k, grade), s.spot(v, i, a + PI, 1.25 + 0.3 * s.rand(i, j + 62), 0.0, 0.6))
  if not camp: rubble(s, i, v, 0.02, grade, 2, out)
 s.past_age = -1
 var heart = Strata.LOOKS[0 if camp else Strata.band(e.age)]
 # In the middle, or as near to it as a river leaves room.
 for j in 9:
  var far = 0.0 if j == 0 else 0.16 if j < 5 else 0.26
  var c = s.offset(i, sin(j * s.GOLDEN) * far, cos(j * s.GOLDEN) * far)
  # The whole ruin keeps out of the water, not only its middle.
  var girth = s.meshes[heart].get_aabb().size.x * (0.42 if camp else 0.6)
  if not s.ground_ok(c, i, maxf(0.05, girth * 0.4), 0.7) or s.taken_up(c, i): continue
  s.put(out, heart if grade == FALLEN else twin(s, heart, OLD), s.spot(c, i, s.rand(i, 6) * TAU, 0.42 if camp else 0.6, 0.0, 0.5))
  break
