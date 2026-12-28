extends RefCounted
## Resource models cut from code: shellfish, desert and mountain herds, tusks, cocoons, gum trees and strange stones.
## Sizes are in tile widths, so each can be laid straight on the land.
const Stone = preload("res://src/stoneage.gd")
const FUR = 11.0
const LEAF = 15.0

static func done(meshes, k, st, dy = 0.0):
 if not meshes.has(k): meshes[k] = st.commit()

static func ball(st, at, size, col, code = FUR, yaw = 0.0, lean = 0.0):
 Stone.stone(st, at, size, yaw, 0.4, col, lean, 0.06, 0.08, code)

## A four-footed beast: body, neck, head, legs, tail, and one or two humps.
static func beast(col, o = {}):
 # Colours set from code reach the card as they are, where those of a model file are darkened first: without this fur bleaches in the sun.
 col = col.srgb_to_linear().lerp(col, 0.2)
 if o.has("wool"): o.wool = o.wool.srgb_to_linear().lerp(o.wool, 0.2)
 var st = Stone.open()
 var long_ = o.get("long", 0.05)
 var fat = o.get("fat", 0.022)
 var leg = o.get("leg", 0.05)
 var neck = o.get("neck", 0.045)
 var dark = col.darkened(0.35)
 ball(st, Vector3(0, leg - 0.008, 0), Vector3(fat, fat * 1.9, long_), col)
 for x in [-1, 1]: for z in [-1, 1]:
  var hip = Vector3(x * fat * 0.62, leg + 0.006, z * long_ * 0.66)
  Stone.rod(st, hip, Vector3(x * fat * 0.6, 0.0, z * long_ * 0.7), fat * 0.32, fat * 0.17, col.darkened(0.12), FUR)
  Stone.rod(st, Vector3(x * fat * 0.6, 0.005, z * long_ * 0.7), Vector3(x * fat * 0.6, 0.0, z * long_ * 0.7), fat * 0.24, fat * 0.26, dark, FUR)
 var chest = Vector3(0, leg + fat * 0.9, long_ * 0.8)
 var top = chest + Vector3(0, neck, neck * o.get("reach", 0.45))
 Stone.rod(st, chest, top, fat * 0.52, fat * 0.3, col, FUR)
 ball(st, top - Vector3(0, 0.004, 0), Vector3(fat * 0.36, fat * 0.75, fat * 0.8), col.lightened(0.06))
 ball(st, top + Vector3(0, -0.002, fat * 0.7), Vector3(fat * 0.22, fat * 0.45, fat * 0.36), dark)
 for x in [-1, 1]: Stone.rod(st, top + Vector3(x * fat * 0.2, fat * 0.6, -fat * 0.2), top + Vector3(x * fat * 0.3, fat * (1.0 + o.get("ears", 0.2)), -fat * 0.2), fat * 0.1, fat * 0.03, dark, FUR)
 for k in o.get("humps", 0): ball(st, Vector3(0, leg + fat * 1.35, (k - 0.5 * (o.humps - 1)) * long_ * 0.75), Vector3(fat * 0.6, fat * 1.15, long_ * 0.3), col.darkened(0.08))
 if o.has("wool"): for j in 14: ball(st, Vector3(fat * 0.55 * sin(j * 2.4), leg + fat * (0.35 + 0.8 * fmod(j * 0.37, 1.0)), long_ * 0.8 * cos(j * 1.7)), Vector3.ONE * fat * 0.55, o.wool)
 if o.has("trunk"):
  Stone.rod(st, top + Vector3(0, 0.004, fat * 0.8), Vector3(0, 0.012, top.z + fat * 1.3), fat * 0.26, fat * 0.1, col, FUR)
  for x in [-1, 1]:
   Stone.rod(st, top + Vector3(x * fat * 0.3, 0, fat * 0.6), top + Vector3(x * fat * 0.45, -0.004, fat * 1.9), fat * 0.11, fat * 0.03, Color("f3ead2"), Stone.ROCKY)
   ball(st, top + Vector3(x * fat * 0.62, -fat * 0.3, -fat * 0.1), Vector3(fat * 0.5, fat * 1.0, fat * 0.14), col.darkened(0.12))
 Stone.rod(st, Vector3(0, leg + fat, -long_ * 0.9), Vector3(0, leg * 0.55, -long_ * 1.12), fat * 0.09, fat * 0.05, dark, FUR)
 return st

static func fill(meshes):
 done(meshes, "Camels", beast(Color("c29a63"), {"long": 0.05, "leg": 0.055, "neck": 0.045, "reach": 0.75, "humps": 1}))
 done(meshes, "Llamas", beast(Color("e4d6bd"), {"long": 0.034, "fat": 0.018, "leg": 0.036, "neck": 0.05, "reach": 0.2, "ears": 0.9, "wool": Color("efe5d0")}))
 done(meshes, "Ivory", beast(Color("85827d"), {"long": 0.066, "fat": 0.04, "leg": 0.052, "neck": 0.022, "reach": 1.0, "trunk": 1}))
 # Crabs: a broad shell, ten bent legs and two raised claws, one larger.
 var st = Stone.open()
 for n in 3:
  var o = Vector3([0.0, 0.055, -0.05][n], 0, [0.0, 0.035, 0.045][n])
  var s = [1.0, 0.7, 0.6][n]
  var shell = Color("c8502c").lightened(0.08 * n)
  ball(st, o + Vector3(0, 0.008, 0) * s, Vector3(0.026, 0.016, 0.019) * s, shell, Stone.ROCKY)
  for x in [-1, 1]:
   for j in 4:
    var a = o + Vector3(x * 0.018, 0.013, -0.012 + j * 0.008) * s
    var b = o + Vector3(x * 0.036, 0.022, -0.02 + j * 0.013) * s
    Stone.rod(st, a, b, 0.0026 * s, 0.002 * s, shell, Stone.ROCKY, 5)
    Stone.rod(st, b, o + Vector3(x * 0.046, 0.0, -0.024 + j * 0.016) * s, 0.002 * s, 0.0007 * s, shell.darkened(0.2), Stone.ROCKY, 5)
   var wrist = o + Vector3(x * 0.027, 0.02, 0.03) * s
   Stone.rod(st, o + Vector3(x * 0.016, 0.014, 0.013) * s, wrist, 0.0034 * s, 0.003 * s, shell, Stone.ROCKY)
   ball(st, wrist - Vector3(0, 0.004, 0), Vector3(0.0075, 0.013, 0.012) * s * (1.25 if x > 0 else 0.9), shell.lightened(0.1), Stone.ROCKY)
   Stone.rod(st, o + Vector3(x * 0.007, 0.02, 0.016) * s, o + Vector3(x * 0.008, 0.028, 0.019) * s, 0.0012 * s, 0.0018 * s, Color("241a17"), Stone.ROCKY, 5)
 done(meshes, "Crabs", st)
 # Lobsters: a long jointed body, a fanned tail, feelers and two heavy claws.
 st = Stone.open()
 for n in 2:
  var o = Vector3([0.0, 0.06][n], 0, [0.0, 0.02][n])
  var s = [1.0, 0.75][n]
  var hide = [Color("8c2f1e"), Color("3c4a63")][n]
  ball(st, o + Vector3(0, 0.011, 0.012) * s, Vector3(0.011, 0.011, 0.021) * s, hide, Stone.ROCKY)
  for j in 5: ball(st, o + Vector3(0, 0.01 - j * 0.0008, -0.012 - j * 0.0085) * s, Vector3(0.0105 - j * 0.001, 0.0092 - j * 0.0009, 0.0065) * s, hide.lightened(0.05 * (j % 2)), Stone.ROCKY)
  for j in 5: ball(st, o + Vector3((j - 2) * 0.006, 0.004, -0.058 + absf(j - 2) * 0.003) * s, Vector3(0.0042, 0.002, 0.009) * s, hide.lightened(0.12), Stone.ROCKY)
  for x in [-1, 1]:
   for j in 4: Stone.rod(st, o + Vector3(x * 0.008, 0.008, 0.02 - j * 0.008) * s, o + Vector3(x * 0.026, 0.0, 0.026 - j * 0.013) * s, 0.0017 * s, 0.0007 * s, hide.darkened(0.15), Stone.ROCKY, 5)
   var wrist = o + Vector3(x * 0.022, 0.009, 0.042) * s
   Stone.rod(st, o + Vector3(x * 0.007, 0.009, 0.026) * s, wrist, 0.0028 * s, 0.0034 * s, hide, Stone.ROCKY)
   ball(st, wrist + Vector3(-x * 0.002, 0, 0.013) * s, Vector3(0.0085, 0.0065, 0.016) * s * (1.15 if x > 0 else 0.92), hide.lightened(0.08), Stone.ROCKY)
   Stone.rod(st, wrist + Vector3(x * 0.006, 0, 0.012) * s, wrist + Vector3(x * 0.004, 0, 0.031) * s, 0.003 * s, 0.001 * s, hide.lightened(0.14), Stone.ROCKY, 5)
   Stone.rod(st, o + Vector3(x * 0.004, 0.017, 0.029) * s, o + Vector3(x * 0.03, 0.03, 0.075) * s, 0.0009 * s, 0.0003 * s, hide.lightened(0.2), Stone.ROCKY, 4)
   ball(st, o + Vector3(x * 0.0045, 0.0185, 0.028) * s, Vector3.ONE * 0.0019 * s, Color("14100e"), Stone.ROCKY)
 done(meshes, "Lobsters", st)
 # Murex: spiral shells with a purple lip.
 st = Stone.open()
 for n in 6:
  var a = n * 2.4
  var o = Vector3(sin(a), 0, cos(a)) * 0.022 * sqrt(n)
  var tip = Vector3(sin(a * 1.7), 0.25, cos(a * 1.7)).normalized()
  for j in 6: ball(st, o + tip * 0.0075 * j, Vector3.ONE * 0.0115 * (1.0 - j * 0.145), Color("cdb79a").lerp(Color("7b2f7e"), 0.85 if j == 0 else 0.12 * j), Stone.ROCKY)
  for j in 5: Stone.rod(st, o + Vector3(0, 0.008, 0), o + Vector3(sin(j * 1.26) * 0.015, 0.019, cos(j * 1.26) * 0.015), 0.0022, 0.0004, Color("e6d6b8"), Stone.ROCKY, 5)
 done(meshes, "Dyes", st)
 # Sea turtles: domed shell with plates, four flippers.
 st = Stone.open()
 ball(st, Vector3(0, 0.003, 0), Vector3(0.036, 0.024, 0.044), Color("5b6b38"), Stone.ROCKY)
 for j in 9: ball(st, Vector3(sin(j * 2.4) * 0.0085 * sqrt(j), 0.0215 - 0.0011 * j, cos(j * 2.4) * 0.011 * sqrt(j)), Vector3(0.0085, 0.006, 0.0085), Color("8a7a3e").darkened(0.05 * (j % 3)), Stone.ROCKY)
 ball(st, Vector3(0, 0.006, 0.05), Vector3(0.0095, 0.012, 0.013), Color("8b9a62"))
 for x in [-1, 1]:
  Stone.stone(st, Vector3(x * 0.042, 0.004, 0.024), Vector3(0.027, 0.005, 0.01), x * 0.55, 0.3, Color("6d7d4a"), 0.0, 0.05, 0.1, FUR)
  Stone.stone(st, Vector3(x * 0.027, 0.004, -0.038), Vector3(0.013, 0.005, 0.009), -x * 0.7, 0.3, Color("6d7d4a"), 0.0, 0.05, 0.1, FUR)
 done(meshes, "Sea turtles", st)
 # Silk: a pollarded mulberry with white cocoons.
 st = Stone.open()
 Stone.rod(st, Vector3.ZERO, Vector3(0.003, 0.055, 0), 0.008, 0.006, Color("6b4d33"))
 for j in 7:
  var a = j * 2.4
  var tip = Vector3(sin(a) * 0.034, 0.075 + 0.012 * (j % 3), cos(a) * 0.034)
  Stone.rod(st, Vector3(0.003, 0.053, 0), tip, 0.0035, 0.0018, Color("6b4d33"))
  ball(st, tip - Vector3(0, 0.012, 0), Vector3(0.022, 0.032, 0.022), Color("5f8f3c").lightened(0.06 * (j % 3)), LEAF)
  for c in 2: ball(st, tip + Vector3(sin(a + c) * 0.02, -0.004 - 0.012 * c, cos(a + c) * 0.02), Vector3(0.0042, 0.0115, 0.0042), Color("fbf6e6"), Stone.ROCKY)
 done(meshes, "Silk", st)
 # Incense: a gnarled frankincense tree weeping amber gum.
 st = Stone.open()
 Stone.rod(st, Vector3.ZERO, Vector3(0.006, 0.026, 0.002), 0.013, 0.008, Color("a48a6a"))
 for j in 6:
  var a = j * 2.4
  var tip = Vector3(sin(a) * 0.045, 0.062 + 0.01 * (j % 2), cos(a) * 0.045)
  Stone.rod(st, Vector3(0.006, 0.024, 0.002), tip, 0.0055, 0.0022, Color("a48a6a"))
  for c in 3: ball(st, tip + Vector3(sin(a + c * 2.1) * 0.012, -0.002, cos(a + c * 2.1) * 0.012), Vector3(0.012, 0.012, 0.012), Color("8a9a5a").darkened(0.08 * c), LEAF)
 for j in 5: ball(st, Vector3(0.006 + sin(j * 1.9) * 0.011, 0.004 + 0.005 * j, 0.002 + cos(j * 1.9) * 0.011), Vector3(0.0032, 0.007, 0.0032), Color("f0c66a"), Stone.ROCKY)
 done(meshes, "Incense", st)
 # Obsidian: black glass shards. Amber: honey lumps in a pale matrix. Meteorite: pitted iron, half buried.
 st = Stone.open()
 for j in 9:
  var a = j * 2.4
  var r = 0.0145 * sqrt(j)
  Stone.stone(st, Vector3(sin(a) * r, -0.005, cos(a) * r), Vector3(0.013, 0.052 - 0.0035 * j, 0.01), a, j + 1.0, Color("17151c").lightened(0.05 * (j % 3)), 0.32 * sin(a), 0.9, 0.75)
 done(meshes, "Obsidian", st)
 st = Stone.open()
 for j in 5: Stone.stone(st, Vector3(sin(j * 1.3) * 0.028, -0.006, cos(j * 1.3) * 0.028), Vector3(0.02, 0.02, 0.018), j, j + 2.0, Color("8d8371"))
 for j in 8: Stone.stone(st, Vector3(sin(j * 2.4) * 0.011 * sqrt(j), 0.006, cos(j * 2.4) * 0.011 * sqrt(j)), Vector3(0.0095, 0.019, 0.0085), j * 1.1, j + 6.0, Color("e08a1c").lightened(0.1 * (j % 3)), 0.2, 0.15, 0.1)
 done(meshes, "Amber", st)
 st = Stone.open()
 Stone.stone(st, Vector3(0, -0.012, 0), Vector3(0.042, 0.062, 0.036), 0.6, 9.0, Color("4a4440"), 0.2, 0.25, 0.15)
 for j in 10:
  var a = j * 2.4
  var h = 0.012 + 0.0035 * j
  var r = 0.038 * sqrt(maxf(0.05, 1.0 - pow((h - 0.012) / 0.045, 2.0)))
  ball(st, Vector3(sin(a) * r, h - 0.004, cos(a) * r * 0.86), Vector3(0.0065, 0.009, 0.0065), Color("241f1d") if j % 3 else Color("a5684a"), Stone.ROCKY)
 for j in 7: Stone.stone(st, Vector3(sin(j * 0.9) * 0.066, -0.006, cos(j * 0.9) * 0.062), Vector3(0.011, 0.013, 0.01), j, j + 1.0, Color("6a5c50"))
 done(meshes, "Meteorite", st)
 # A length of water main on its cradles, running along z.
 st = Stone.open()
 Stone.rod(st, Vector3(0, 0.011, -0.051), Vector3(0, 0.011, 0.051), 0.0062, 0.0062, Color("8aa3ad"), Stone.ROCKY, 8)
 for z in [-0.048, 0.0]:
  Stone.rod(st, Vector3(0, 0.011, z - 0.003), Vector3(0, 0.011, z + 0.003), 0.0078, 0.0078, Color("5f7680"), Stone.ROCKY, 8)
  Stone.rod(st, Vector3(0, -0.006, z), Vector3(0, 0.008, z), 0.0052, 0.0042, Color("a59d90"), Stone.ROCKY, 4)
 done(meshes, "Main", st)
 # Tea: clipped mounds. Cocoa: pods hanging on the trunk.
 st = Stone.open()
 for j in 5: ball(st, Vector3((j - 2) * 0.013, -0.004, 0.004 * sin(j * 2.0)), Vector3(0.012, 0.026, 0.014), Color("3f7a34").lightened(0.07 * (j % 2)), LEAF)
 for j in 8: ball(st, Vector3(sin(j * 2.4) * 0.024, 0.0205, cos(j * 2.4) * 0.007), Vector3(0.0026, 0.006, 0.0026), Color("a7cf5e"), LEAF)
 done(meshes, "Tea", st)
 st = Stone.open()
 Stone.rod(st, Vector3.ZERO, Vector3(0, 0.07, 0), 0.0055, 0.004, Color("6d5038"))
 for j in 6: ball(st, Vector3(sin(j * 1.05) * 0.022, 0.058 + 0.006 * (j % 2), cos(j * 1.05) * 0.022), Vector3(0.021, 0.022, 0.021), Color("3d6b2e").lightened(0.05 * (j % 3)), LEAF)
 for j in 6: ball(st, Vector3(sin(j * 2.4) * 0.0095, 0.013 + 0.007 * j, cos(j * 2.4) * 0.0095), Vector3(0.0046, 0.013, 0.0046), [Color("d08a26"), Color("a83e22"), Color("c5b13a")][j % 3], Stone.ROCKY)
 done(meshes, "Cocoa", st)
