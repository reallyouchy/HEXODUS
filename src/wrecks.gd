extends RefCounted
## What is struck down still looks like itself. Every model has a damaged twin, with its roof fallen in, its masts snapped
## and its walls holed and scorched, and a ruined one of which only the stumps are left. Both are cut from the model by
## code, once, the first time that they are wanted.
const Works = preload("res://src/works.gd")
const Strata = preload("res://src/strata.gd")
const Fields = preload("res://src/fields.gd")

const HURT = 1
const FALLEN = 2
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
 for n in range(from, out.size()): if not out[n][0].begins_with("~") and out[n][2] == 0 and (big < 0 or stands(s, out[n]) > stands(s, out[big])): big = n
 for n in range(out.size() - 1, from - 1, -1):
  var k = base(out[n][0])
  var kind = s.plain(k)
  var luck = s.rand(i, n - from + 211)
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

## The one thing that an earlier people left on this tile, as [model or kind of works, state, what it was], or []. There is never more than
## one, so that ruins do not pile up. The state is 0 for sound, 1 for damaged, 2 for fallen and 3 for works to be laid out and brought down.
static func beneath(s, t):
 var list = t.get("strata", [])
 if list.is_empty() or t.water or t.get("natural_id", 0) > 0: return []
 var now = [t.improvement, t.get("building", ""), t.get("broken", "")]
 for n in range(list.size() - 1, -1, -1):
  var e = list[n]
  if e.what in now or e.what == "Earth mound": continue
  if DERELICT.has(e.what) and e.how.begins_with("built over") and t.improvement and s.meshes.has(DERELICT[e.what]): return [DERELICT[e.what], HURT, e.what]
  if s.meshes.has(e.what) and (e.what in Strata.LASTING or e.size > 1 or Strata.trade_of(e.what) in ["faith", "war"]): return [e.what, FALLEN if violent(e) else 0, e.what]
 if now[0] == "" and now[2] == "":
  var e = list.back()
  var rule = Works.INFRA.get(e.what, {})
  if violent(e) and s.g.sim.turn - e.turn < FADES and e.size < 2:
   if not rule.is_empty() and not rule.get("link", false) and not rule.get("water", false) and e.what not in ["Hydro dam", "Tin dredge", "Canal garden"]: return [e.what, 3, e.what]
   if s.meshes.has(e.what): return [e.what, FALLEN, e.what]
 var old = Strata.look(t) if not mounded(t) else ""
 return [old, 0, "ruin"] if old and now[2] == "" else []

## A mound outlasts whatever is sown around it, or was done to it.
static func mounded(t): return t.improvement in ["", "Farm", "Plantation", "Pasture"] and (t.get("broken", "") == "Earth mound" or t.get("strata", []).any(func(e): return e.what == "Earth mound" and not e.how.begins_with("drowned")))

## Set it down on dry ground, no bigger than what people build today: in the middle where the tile is free or fields can be
## laid out around it, and at the edge of anything else.
static func leave(s, i, t, what, out):
 var free = not t.improvement and not t.get("building", "")
 if what[1] == 3:
  var from = out.size()
  var was = [t.improvement, s.dressing]
  t.improvement = what[0]
  s.dressing = s.dress(t.strata.back().age)
  s.lay_works(i, t, "", out)
  t.improvement = was[0]
  s.dressing = was[1]
  s.ashore_all(i, out, from)
  ravage(s, out, from, i, FALLEN)
  s.bare[i] = 0.5
  return
 var k = twin(s, what[0], what[1]) if what[1] else what[0]
 var box: AABB = s.meshes[k].get_aabb()
 var wide = maxf(box.size.x, box.size.z)
 var middle = free or t.improvement in Fields.SPREAD
 var size = minf(0.8, (0.2 if middle else 0.15) / wide)
 var v = Fields.plot(s, i, wide * size * 0.5, 0.0 if middle else 0.28, 0.3 if middle else 0.4)
 if v == null: return
 if free: s.bare[i] = maxf(s.bare.get(i, 0.0), 0.55)
 s.put(out, k, s.spot(v, i, s.rand(i, 6) * TAU, size, 0.0, 0.5))
 s.hold(v, i, wide * size * 0.5 + 0.055)
