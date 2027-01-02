extends RefCounted
## Birds on the wing. Each is one mesh about two units from tip to tip, facing +Z: a body with head, bill, tail and legs, and
## two arched wings of overlapping feathers. UV.x is 1 on a wing; art/flap.gdshaderinc beats it from shoulder and wrist.
const Stones = preload("res://src/stones.gd")
## back, belly, wing, flight feathers, bill, then: chord, fingers, neck, tail length, tail breadth, legs behind, size of the body, head
const KINDS = {
 "Gull": ["b9c0c6", "f7f7f4", "a7b0b8", "2b2e33", "e8b13c", 0.3, 0, 0.12, 0.3, 0.14, 0.0, 0.115, "fafaf7"],
 "Crow": ["20222a", "2a2c34", "1b1d24", "101116", "17181c", 0.4, 5, 0.12, 0.34, 0.17, 0.0, 0.125, "20222a"],
 "Dove": ["b4b7c2", "dcdde2", "c9ccd4", "6d7280", "c98f86", 0.42, 0, 0.1, 0.42, 0.2, 0.0, 0.15, "9aa0b0"],
 "Hawk": ["6b4a2e", "d8c09a", "7a5636", "3c2818", "3a352c", 0.46, 5, 0.09, 0.38, 0.26, 0.0, 0.14, "7a5636"],
 "Condor": ["1c1b1d", "262427", "252428", "0f0f11", "d8c8a8", 0.42, 7, 0.1, 0.3, 0.2, 0.0, 0.125, "c27a62"],
 "Macaw": ["c8281e", "d23a26", "e0a92c", "2350a8", "efe6d2", 0.36, 0, 0.1, 1.0, 0.1, 0.0, 0.14, "cf2e22"],
 "Bluemacaw": ["4a9cf0", "ffc62e", "5cb0ff", "3f7be0", "1e1e22", 0.36, 0, 0.1, 1.0, 0.1, 0.0, 0.135, "5cb0ff"],
 "Parrot": ["46b455", "a4dc5a", "55c463", "2f8f8a", "d9caa4", 0.42, 0, 0.07, 0.4, 0.16, 0.0, 0.15, "7ed45a"],
 "Toucan": ["17181d", "20222a", "1c1e25", "101116", "ee8a1f", 0.42, 0, 0.1, 0.5, 0.16, 0.0, 0.145, "f4ead2"],
 "Egret": ["f4f3ec", "fbfaf5", "f2f1ea", "e4e2d8", "e0a93a", 0.4, 0, 0.1, 0.22, 0.12, 0.55, 0.1, "fbfaf5"],
 "Crane": ["e9e6de", "f3f1ea", "e6e3db", "24262a", "8a8f6a", 0.38, 5, 0.55, 0.24, 0.14, 0.7, 0.105, "2c2d31"]
}
static var made = {}

static func tri(st, a, b, c, n, ca, cb, cc, w):
 for q in [[a, ca], [b, cb], [c, cc]]:
  st.set_uv(Vector2(w, 0))
  st.set_normal(n)
  st.set_color(q[1].srgb_to_linear())
  st.add_vertex(q[0])

static func mesh(kind):
 if made.has(kind): return made[kind]
 var k = KINDS[kind]
 var macaw = kind in ["Macaw", "Bluemacaw"]
 var c = [0, 1, 2, 3, 4, 12].map(func(i): return Color(k[i]))
 var back = c[0]
 var belly = c[1]
 var fat = k[11]
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_uv(Vector2.ZERO)
 # Body and neck in one sweep; only a crane stretches its neck, an egret folds it back on its breast.
 var neck = k[7]
 var path = [Vector3(0, 0.01, -0.42), Vector3(0, 0.0, -0.3), Vector3(0, -0.02, -0.1), Vector3(0, -0.025, 0.12), Vector3(0, 0.0, 0.3), Vector3(0, 0.025, 0.36 + neck * 0.5), Vector3(0, 0.035, 0.38 + neck), Vector3(0, 0.035, 0.45 + neck), Vector3(0, 0.03, 0.5 + neck)]
 var thin = 0.32 if neck > 0.3 else 0.62
 Stones.limb(st, path, [0.02, fat * 0.55, fat * 0.95, fat, fat * 0.72, fat * thin, fat * 0.56, fat * 0.5, fat * 0.16], belly, back, 9, 0.0, 1, 1.0, 0.1)
 var head = Vector3(0, 0.035, 0.43 + neck)
 Stones.limb(st, [head - Vector3(0, 0, 0.09), head, head + Vector3(0, 0.0, 0.06), head + Vector3(0, -0.005, 0.085)], [fat * 0.5, fat * 0.6, fat * 0.45, fat * 0.12], c[5].darkened(0.06), c[5], 8, 0.0)
 var bill = {"Gull": 0.12, "Dove": 0.06, "Egret": 0.2, "Crane": 0.2, "Crow": 0.12, "Toucan": 0.3}.get(kind, 0.09)
 var hook = 0.035 if kind in ["Hawk", "Macaw", "Bluemacaw", "Parrot", "Condor", "Gull"] else 0.0
 Stones.limb(st, [head + Vector3(0, -0.002, 0.05), head + Vector3(0, 0.0, 0.05 + bill * 0.55), head + Vector3(0, -0.012 - hook, 0.05 + bill)], [fat * 0.26, fat * 0.18, 0.004], c[4].darkened(0.2), c[4], 5, 0.0)
 for s in [-1.0, 1.0]: Stones.limb(st, [head + Vector3(s * fat * 0.38, 0.018, 0.03), head + Vector3(s * fat * 0.58, 0.02, 0.034)], [0.016, 0.006], Color("0c0c0e"), Color("1c1c20"), 4, 0.0)
 if k[10] > 0.0: for s in [-1.0, 1.0]: Stones.limb(st, [Vector3(s * 0.025, -0.03, -0.3), Vector3(s * 0.022, -0.02, -0.4 - k[10] * 0.6), Vector3(s * 0.03, -0.025, -0.42 - k[10])], [0.012, 0.01, 0.014], Color("2c2c2a"), Color("3c3a34"), 4, 0.0)
 # Tail: feathers side by side, each a little shorter than the one inside it.
 for j in 7:
  var a = (j - 3) / 3.0
  var root = Vector3(a * 0.03, 0.012 - absf(a) * 0.004, -0.36)
  var l = k[8] * (1.0 - (0.45 if k[8] > 0.8 else 0.12) * absf(a))
  var tip = root + Vector3(a * k[9], -0.012 * absf(a), -l)
  var side = Vector3(0.036 + 0.02 * (k[9] / 0.2), 0, 0)
  var tone = c[3] if kind in ["Crow", "Condor", "Dove", "Toucan"] else (belly if kind in ["Gull", "Egret", "Crane"] else back)
  if macaw: tone = c[0] if absf(a) < 0.5 else c[3]
  tri(st, root - side * 0.4, tip - side * 0.5, tip + side * 0.5, Vector3.UP, back, tone, tone, 0.0)
  tri(st, root - side * 0.4, tip + side * 0.5, root + side * 0.4, Vector3.UP, back, tone, back, 0.0)
  tri(st, tip - side * 0.5, tip - Vector3(0, 0, 0.035), tip + side * 0.5, Vector3.UP, tone, tone.darkened(0.2), tone, 0.0)
 # Wings: out to the wrist, then swept back to a point or spread into fingers.
 var chord = k[5]
 var n = 12
 for s in [-1.0, 1.0]:
  var row = []
  for i in n + 1:
   var f = i / float(n)
   var lead = 0.2 + 0.1 * sin(PI * minf(1.0, f * 1.15)) - 0.34 * pow(maxf(0.0, f - 0.42) / 0.58, 1.6)
   var deep = chord * (0.92 + 0.12 * sin(PI * f)) * (1.0 - (0.45 if k[6] else 0.86) * pow(maxf(0.0, f - 0.4) / 0.6, 1.5))
   var x = s * (0.05 + 0.95 * f)
   var arch = 0.05 * sin(PI * f)
   row.append([Vector3(x, arch, lead), Vector3(x, arch + 0.02, lead - deep * 0.42), Vector3(x, arch - 0.005, lead - deep * (1.0 + 0.05 * (i % 2)))])
  for i in n - (0 if k[6] == 0 else 3):
   var f = (i + 0.5) / n
   var cover = c[2].lerp(back, 0.35 * (i % 2))
   var flight = c[3] if (kind != "Gull" and kind != "Egret") or f > 0.8 else (Color("dfe3e6") if kind == "Gull" else c[3])
   if kind == "Crane" and f < 0.55: flight = c[2]
   if macaw: cover = c[0] if f < 0.45 else c[2]
   var p = row[i]
   var q = row[i + 1]
   var up = Vector3(s * 0.15 * cos(PI * f) * -1.0, 1, 0.1).normalized()
   var tips = flight.lightened(0.05 * (i % 2)).darkened(0.08 * ((i + 1) % 2))
   tri(st, p[0], p[1], q[0], up, back.lerp(cover, 0.5), cover, back.lerp(cover, 0.5), 1.0)
   tri(st, q[0], p[1], q[1], up, back.lerp(cover, 0.5), cover, cover, 1.0)
   tri(st, p[1], p[2], q[1], up, cover.lerp(flight, 0.6), tips, cover.lerp(flight, 0.6), 1.0)
   tri(st, q[1], p[2], q[2], up, cover.lerp(flight, 0.6), tips, tips, 1.0)
  # The outermost feathers stand apart like fingers.
  for j in k[6]:
   var u = j / float(maxi(1, k[6] - 1))
   var root = row[n - 3][0].lerp(row[n - 3][2], u * 0.9)
   var dir = Vector3(s * (1.0 - 0.45 * u), 0.1 - 0.1 * u, 0.12 - 0.85 * u).normalized()
   var l = (1.02 - absf(root.x)) * (1.25 - 0.4 * u)
   var side = dir.cross(Vector3.UP).normalized() * 0.026
   tri(st, root - side, root + dir * l * 0.8 - side * 0.9, root + side, Vector3.UP, c[2], c[3], c[2], 1.0)
   tri(st, root + side, root + dir * l * 0.8 - side * 0.9, root + dir * l * 0.8 + side * 0.9, Vector3.UP, c[2], c[3], c[3], 1.0)
   tri(st, root + dir * l * 0.8 - side * 0.9, root + dir * l, root + dir * l * 0.8 + side * 0.9, Vector3.UP, c[3], c[3], c[3], 1.0)
 made[kind] = st.commit()
 return made[kind]
