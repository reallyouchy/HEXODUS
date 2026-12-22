extends RefCounted
enum {LOAM, LATERITE, STRAND, DUNE, GRANITE, SANDSTONE, SCREE, FIRN}


static func relief(w, i):
 var t = w.tiles[i]
 var grade = 0.0
 var bowl = 0.0
 for n in t.adj:
  var q = w.tiles[n]
  var rise = (q.height - t.height) / (10.0 * t.p.distance_to(q.p))
  grade = maxf(grade, absf(rise))
  bowl += rise
 return Vector2(rad_to_deg(atan(grade)), bowl / t.adj.size())

static func material(t, shape):
 if t.bio == "Sea ice": return FIRN
 if shape.x > 35.0 or t.kind == "Volcano":
  if shape.y > 0.11: return SCREE
  return SANDSTONE if t.bio in ["Desert", "Savannah"] and t.kind != "Volcano" else GRANITE
 if t.bio in ["Ice", "Ice sheet", "Frost"] or t.heat < 0.1: return FIRN
 if t.get("islet", false) or t.water: return STRAND
 if t.bio == "Desert": return STRAND if t.wet > 0.2 or t.form == "Coast" else DUNE
 if shape.y > 0.085 and shape.x > 14.0: return SCREE
 if t.kind == "Mountains" or t.bio == "Basalt": return GRANITE
 if t.heat > 0.69 and t.wet > 0.62: return LATERITE
 return LOAM



static func shelf_depth(w, v, depth):
 var variation = 0.065 * w.detail.get_noise_3dv(v * 4.3) + 0.028 * w.detail.get_noise_3dv(v * 13.7)
 return maxf(0.0, depth + variation * smoothstep(0.008, 0.055, depth))

static func view_angle(distance):
 return lerpf(29.0, 39.0, smoothstep(5.0, 14.0, distance))

static func cloud_scale(kind, cap):
 if cap: return Vector3(2.3, 0.44, 1.58)
 return Vector3(1.36, [0.78, 1.05, 0.38, 0.84][kind], 1.16)
