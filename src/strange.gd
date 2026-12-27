extends RefCounted
## The ships of other peoples follow their bodies: grown, spun, crystallised or swarmed rather than built.
## Drawn with hullwork.gd in living stuff: hide with light under it, shell, crystal and slime.
const BULK = {}
const KINDS = ["Crystalline", "Swarm", "Floater", "Cephalid", "Radial", "Rooted", "Fungal", "Myriapod", "Serpent", "Machine", "Shelled", "Colossus", "Saurian", "Strider", "Winged", "Mantid"]
static func has(k): return k in KINDS
static func tier(_k): return 2

static func draw(y, base):
 var glow = y.tone.lightened(0.35)
 var pale = y.tone.lerp(Color("f0e6d2"), 0.55)
 var deep = y.tone.darkened(0.45)
 match base:
  "Crystalline":
   for k in 13:
    var a = k * 2.399963
    var r = 0.045 * sqrt(k)
    y.at = Transform3D(Basis.from_euler(Vector3(sin(a) * 0.12 * sqrt(k), -cos(a) * 0.12 * sqrt(k), a)), Vector3(cos(a) * r, sin(a) * r, 0.1))
    var l = 0.66 - 0.05 * k
    y.lathe([[-l, 0.002], [-l + 0.12, 0.05 - 0.002 * k], [0.12, 0.06 - 0.002 * k], [0.24 - 0.008 * k, 0.002]], "crystal", 6, [glow, y.tone, pale][k % 3], false)
   y.at = Transform3D.IDENTITY
   y.spin = 0.8
   for k in 6: y.box(Vector3(cos(k * TAU / 6), sin(k * TAU / 6), 0) * 0.3 + Vector3(0, 0, 0.1), Vector3(0.035, 0.035, 0.12), "crystal", Vector3(0.3, 0.2, k * TAU / 6), glow)
   y.spin = 0.0
   y.orb(Vector3(0, 0, 0.1), 0.05, "fire", 10, Vector3.ONE, glow)
  "Swarm":
   for k in 40:
    var p = Vector3(sin(k * 2.4) * 0.32, cos(k * 3.7) * 0.2, cos(k * 1.3) * 0.5) * (0.45 + 0.55 * fposmod(k * 0.37, 1.0))
    y.at = Transform3D(Basis(Vector3.UP, 0.2 * sin(k * 1.9)), p)
    y.sway = 0.012 + 0.01 * (k % 3)
    y.loft([[-0.055, 0.002, 0.002], [-0.02, 0.013, 0.01], [0.02, 0.016, 0.011], [0.06, 0.003, 0.003]], "shell" if k % 3 else "hide", deep if k % 3 else y.tone)
    for s in [-1, 1]: y.blade(Vector3(s * 0.01, 0.006, 0.0), 0.03, Vector3(s * 0.05, 0.018, 0.02), 0.012, 0.002, "crystal", glow)
    y.orb(Vector3(0, 0, 0.05), 0.008, "glow", 6, Vector3.ONE, glow)
   y.at = Transform3D.IDENTITY
   y.sway = 0.0
   # The mother at the heart of it.
   y.lathe([[-0.2, 0.002], [-0.12, 0.05], [0.0, 0.08], [0.16, 0.06], [0.24, 0.002]], "hide", 12, y.tone)
  "Floater", "Cephalid", "Radial":
   var n = {"Floater": 9, "Cephalid": 8, "Radial": 5}[base]
   if base == "Radial":
    y.spin = 0.35
    for k in 5:
     y.at = Transform3D(Basis(Vector3.BACK, k * TAU / 5), Vector3(0, 0, -0.05))
     y.sway = 0.01
     y.loft([[-0.05, 0.09, 0.02, 0.07], [0.02, 0.1, 0.05, 0.1], [0.08, 0.06, 0.03, 0.08]], "hide", y.tone)
     y.sweep([Vector3(0, 0.08, 0), Vector3(0, 0.26, -0.05), Vector3(0, 0.42, 0.04), Vector3(0, 0.48, 0.16)], [0.075, 0.056, 0.03, 0.006], "hide", 8, y.tone if k % 2 else pale)
     for q in 5: y.orb(Vector3(0, 0.14 + 0.06 * q, -0.07 + 0.006 * q), 0.014 - 0.0015 * q, "glow", 7, Vector3.ONE, glow)
    y.spin = 0.0
    y.sway = 0.0
    y.at = Transform3D.IDENTITY
    y.orb(Vector3(0, 0, -0.06), 0.11, "shell", 16, Vector3(1, 1, 0.7), pale)
    y.orb(Vector3(0, 0, -0.13), 0.045, "fire", 12, Vector3.ONE, glow)
   else:
    y.sway = 0.008
    y.lathe([[-0.5, 0.002], [-0.47, 0.09], [-0.38, 0.19], [-0.24, 0.25], [-0.1, 0.24], [-0.04, 0.2], [-0.1, 0.17]], "hide", 20, y.tone if base == "Floater" else deep)
    for k in 9: y.orb(Vector3(cos(k * TAU / 9), sin(k * TAU / 9), 0) * 0.215 + Vector3(0, 0, -0.33), 0.02, "glow", 7, Vector3.ONE, glow)
    y.ring(0.225, 0.014, "shell", 30, -0.06, 1.0, pale)
    for k in n:
     var a = k * TAU / n
     y.sway = 0.02
     var o = Vector3(cos(a), sin(a), 0)
     var side = Vector3(-sin(a), cos(a), 0)
     y.sweep([o * 0.17 + Vector3(0, 0, -0.1), o * 0.22 + Vector3(0, 0, 0.1), o * 0.15 + side * 0.06 + Vector3(0, 0, 0.3), o * 0.2 + side * 0.02 + Vector3(0, 0, 0.46), o * 0.13 + side * 0.09 + Vector3(0, 0, 0.62)], [0.04, 0.03, 0.022, 0.013, 0.002], "hide", 7, pale if k % 2 else y.tone)
    y.sway = 0.0
    if base == "Cephalid":
     y.twin = true
     y.orb(Vector3(0.2, 0.05, -0.14), 0.045, "shell", 12, Vector3.ONE, Color("f4e8c0"))
     y.orb(Vector3(0.235, 0.055, -0.15), 0.022, "dark", 10, Vector3.ONE, Color("050508"))
     y.blade(Vector3(0.12, 0, -0.38), 0.16, Vector3(0.34, 0, -0.3), 0.06, 0.02, "hide", y.tone)
     y.twin = false
    y.mist.append(["glass", Vector3(0, 0, -0.26), 0.29, Color(glow, 0.12)])
    y.orb(Vector3(0, 0, 0.0), 0.06, "fire", 12, Vector3.ONE, glow)
  "Rooted", "Fungal":
   for k in 7:
    var a = k * TAU / 7
    var o = Vector3(cos(a), sin(a), 0)
    var b = Vector3(cos(a + 1.4), sin(a + 1.4), 0)
    y.sweep([o * 0.03 + Vector3(0, 0, -0.44), o * 0.09 + Vector3(0, 0, -0.2), b * 0.1 + Vector3(0, 0, 0.1), b * 0.07 + Vector3(0, 0, 0.3), b.rotated(Vector3.BACK, 0.8) * 0.2 + Vector3(0, 0, 0.52)], [0.02, 0.046, 0.05, 0.034, 0.003], "hide", 7, Color("6e5640").lerp(y.tone, 0.25) if k % 2 else deep)
   if base == "Fungal":
    for k in 8:
     var a = k * 2.1
     var p = Vector3(cos(a) * 0.13, sin(a) * 0.13, -0.34 + 0.1 * k)
     y.at = Transform3D(Basis.looking_at(-Vector3(cos(a), sin(a), 0.5)), p)
     var r = 0.15 - 0.01 * k
     y.lathe([[0.0, 0.02], [0.1, 0.016]], "shell", 8, pale)
     y.lathe([[0.1, r], [0.12, r * 0.95], [0.16, r * 0.6], [0.18, 0.0001]], "hide", 14, y.tone if k % 2 else pale)
     y.lathe([[0.1, r], [0.105, 0.02]], "glow", 14, y.tone.lightened(0.1).darkened(0.35))
   else:
    y.sway = 0.01
    for k in 16:
     var a = k * 2.399963
     var z = -0.36 + 0.05 * k
     var o = Vector3(cos(a), sin(a), 0)
     y.at = Transform3D(Basis(Vector3.BACK, a - PI / 2), Vector3(0, 0, z))
     y.blade(Vector3(0, 0.09, 0), 0.03, Vector3(0, 0.2, 0.06), 0.13, 0.01, "hide", Color("6fae5a").lerp(y.tone, 0.5))
     y.blade(Vector3(0, 0.2, 0.06), 0.13, Vector3(0, 0.32, 0.12), 0.01, 0.006, "hide", Color("8fce6a").lerp(y.tone, 0.5))
    y.sway = 0.0
   y.at = Transform3D.IDENTITY
   y.orb(Vector3(0, 0, -0.47), 0.07, "fire", 14, Vector3.ONE, glow)
   for k in 5: y.sweep([Vector3(cos(k * TAU / 5), sin(k * TAU / 5), 0) * 0.05 + Vector3(0, 0, -0.42), Vector3(cos(k * TAU / 5), sin(k * TAU / 5), 0) * 0.13 + Vector3(0, 0, -0.5), Vector3(cos(k * TAU / 5), sin(k * TAU / 5), 0) * 0.08 + Vector3(0, 0, -0.62)], [0.024, 0.016, 0.002], "shell", 6, pale)
  "Myriapod", "Serpent":
   var n = 13
   for k in n:
    var z = -0.48 + 0.078 * k
    var r = 0.09 * (1.0 - 0.055 * maxf(0, k - 3)) * (0.8 if k == 0 else 1.0)
    y.sway = 0.004 + 0.002 * k
    y.at = Transform3D(Basis.IDENTITY, Vector3(0.05 * sin(k * 0.6), 0.03 * cos(k * 0.6), 0))
    y.lathe([[z - 0.045, r * 0.75], [z - 0.02, r * 1.1], [z + 0.02, r], [z + 0.05, r * 0.7]], "shell", 12, [y.tone, deep][k % 2])
    y.lathe([[z + 0.03, r * 0.88], [z + 0.045, r * 0.76]], "glow", 12, y.tone)
    if base == "Myriapod": for s in [-1, 1]: y.sweep([Vector3(s * r, -0.02, z), Vector3(s * (r + 0.1), 0.03, z - 0.02), Vector3(s * (r + 0.17), -0.08, z + 0.05)], [0.012, 0.009, 0.002], "shell", 5, pale)
    elif k % 2: for s in [-1, 1]: y.blade(Vector3(s * r * 0.8, 0.02, z), 0.09, Vector3(s * (r + 0.13 - 0.007 * k), 0.07, z + 0.07), 0.02, 0.008, "hide", y.tone)
    y.at = Transform3D.IDENTITY
   y.sway = 0.004
   y.twin = true
   y.sweep([Vector3(0.05, -0.02, -0.52), Vector3(0.11, -0.03, -0.62), Vector3(0.03, -0.02, -0.7)], [0.024, 0.017, 0.002], "shell", 6, pale)
   for q in 3: y.orb(Vector3(0.035 + 0.02 * q, 0.07 - 0.02 * q, -0.53 + 0.03 * q), 0.016, "glow", 8, Vector3.ONE, glow)
   y.twin = false
   y.sway = 0.0
  "Machine":
   # Frames within frames, exact to the last bolt.
   for k in 3:
    y.at = Transform3D(Basis(Vector3.BACK, k * PI / 6), Vector3(0, 0, -0.3 + 0.3 * k))
    y.lathe([[-0.02, 0.17], [-0.02, 0.24], [0.02, 0.24], [0.02, 0.17], [-0.02, 0.17]], "dark", 4, null, false)
    y.lathe([[-0.006, 0.243], [0.006, 0.243]], "glow", 4, glow, false)
   y.at = Transform3D.IDENTITY
   for k in 4: y.bar(Vector3(0.12 * (k % 2 * 2 - 1), 0.12 * (int(k / 2) * 2 - 1), -0.44), Vector3(0.12 * (k % 2 * 2 - 1), 0.12 * (int(k / 2) * 2 - 1), 0.44), 0.024, "hull")
   y.at = Transform3D(Basis.from_euler(Vector3(0.6, 0.78, 0)), Vector3.ZERO)
   y.box(Vector3.ZERO, Vector3.ONE * 0.13, "dark")
   y.at = Transform3D.IDENTITY
   y.orb(Vector3.ZERO, 0.075, "fire", 12, Vector3(1, 1, 1.4), glow)
   y.spin = 1.0
   for k in 6: y.box(Vector3(cos(k * TAU / 6), sin(k * TAU / 6), 0) * 0.33, Vector3(0.07, 0.03, 0.16), "team", Vector3(0, 0, k * TAU / 6 + PI / 2))
   y.spin = -0.7
   y.ring(0.33, 0.004, "glow", 40, 0.0, 1.0, glow)
   y.spin = 0.0
   y.lathe([[-0.62, 0.002], [-0.44, 0.05], [-0.3, 0.05]], "hull", 4, null, false)
  "Shelled", "Colossus", "Saurian":
   var many = {"Shelled": 7, "Colossus": 5, "Saurian": 8}[base]
   for k in many:
    var z = -0.32 + 0.7 * k / many
    var r = 0.24 * sin(PI * (k + 1.4) / (many + 1.6))
    y.at = Transform3D(Basis.from_scale(Vector3(1.15, 0.72, 1)), Vector3(0, 0.02, 0))
    y.lathe([[z - 0.07, r * 0.75], [z - 0.03, r * 1.02], [z + 0.03, r * 1.06], [z + 0.09, r * 0.9], [z + 0.09, r * 0.7]], "shell", 14, [Color("b8a888").lerp(y.tone, 0.45), Color("8a7c68").lerp(y.tone, 0.3)][k % 2])
    y.lathe([[z + 0.092, r * 0.86], [z + 0.092, r * 0.74]], "glow", 14, y.tone)
    y.at = Transform3D.IDENTITY
    if base == "Saurian": y.blade(Vector3(0, r * 0.7, z), 0.08, Vector3(0, r * 0.7 + 0.14, z + 0.06), 0.01, 0.018, "shell", pale)
   y.twin = true
   if base == "Shelled":
    y.sweep([Vector3(0.14, -0.05, -0.28), Vector3(0.28, -0.03, -0.38), Vector3(0.24, -0.02, -0.56), Vector3(0.12, -0.02, -0.66)], [0.04, 0.045, 0.04, 0.004], "shell", 8, y.tone)
    y.sweep([Vector3(0.24, -0.02, -0.48), Vector3(0.16, -0.02, -0.56), Vector3(0.12, -0.02, -0.63)], [0.02, 0.018, 0.002], "shell", 6, pale)
   else:
    y.sweep([Vector3(0.1, 0.02, -0.36), Vector3(0.2, 0.06, -0.5), Vector3(0.14, 0.12, -0.68)], [0.045, 0.03, 0.002], "shell", 8, pale)
    if base == "Colossus": y.sweep([Vector3(0.26, 0.0, 0.0), Vector3(0.4, -0.04, -0.12), Vector3(0.36, -0.06, -0.36)], [0.06, 0.05, 0.03], "shell", 8, Color("8a7c68").lerp(y.tone, 0.3))
   y.orb(Vector3(0.08, 0.06, -0.42), 0.026, "glow", 9, Vector3.ONE, glow)
   y.twin = false
   y.orb(Vector3(0, 0, -0.38), 0.12, "hide", 14, Vector3(1, 0.7, 1), deep)
   for k in 4: y.lathe([[0.3, 0.05], [0.4, 0.03]], "dark", 10)
  _:
   # Mantids, birds and striders: a narrow body with wings that fold like theirs.
   y.lathe([[-0.52, 0.002], [-0.42, 0.045], [-0.34, 0.035], [-0.26, 0.06], [-0.04, 0.075], [0.06, 0.04], [0.2, 0.07], [0.42, 0.045], [0.56, 0.002]], "shell", 14, y.tone.darkened(0.15))
   for k in 5: y.lathe([[0.12 + 0.07 * k, 0.062 - 0.008 * absf(k - 1)], [0.135 + 0.07 * k, 0.063 - 0.008 * absf(k - 1)]], "glow", 14, y.tone)
   y.twin = true
   y.orb(Vector3(0.035, 0.022, -0.43), 0.026, "glow", 9, Vector3(1, 1, 1.3), glow)
   if base == "Winged":
    y.sway = 0.012
    for k in 6: y.blade(Vector3(0.05, 0.02, -0.16 + 0.05 * k), 0.05, Vector3(0.5 - 0.05 * k, 0.14 - 0.02 * k, -0.02 + 0.11 * k), 0.05, 0.006, "hide" if k % 2 else "shell", y.tone if k % 2 else pale)
    y.sway = 0.0
    y.sweep([Vector3(0.01, 0, -0.48), Vector3(0.0, -0.02, -0.64)], [0.024, 0.002], "shell", 6, Color("e8c878"))
   else:
    y.sway = 0.01
    for k in 2: y.blade(Vector3(0.05, 0.04, -0.12 + 0.16 * k), 0.06, Vector3(0.5 - 0.1 * k, 0.16 - 0.06 * k, 0.12 + 0.22 * k), 0.2, 0.004, "crystal", glow.lerp(Color.WHITE, 0.2))
    y.sway = 0.0
    if base == "Mantid":
     y.sweep([Vector3(0.05, -0.02, -0.24), Vector3(0.18, 0.06, -0.38), Vector3(0.14, -0.05, -0.62), Vector3(0.06, -0.02, -0.46)], [0.022, 0.02, 0.014, 0.002], "shell", 6, pale)
     for q in 4: y.blade(Vector3(0.165 - 0.01 * q, 0.03 - 0.025 * q, -0.43 - 0.05 * q), 0.012, Vector3(0.12 - 0.01 * q, 0.02 - 0.025 * q, -0.41 - 0.05 * q), 0.002, 0.004, "shell", pale)
    else: for q in 3: y.sweep([Vector3(0.05, -0.03, -0.18 + 0.14 * q), Vector3(0.24, 0.05, -0.22 + 0.2 * q), Vector3(0.34, -0.24, -0.24 + 0.26 * q)], [0.016, 0.012, 0.003], "shell", 6, pale)
   y.twin = false
 y.lamps.append(Vector3(0, 0, -0.45))
 # What drives them glows at the stern, with no bell about it.
 y.jets.append([Vector3(0, 0, 0.42 if base != "Radial" else 0.04), 0.04, 1.4, glow])
