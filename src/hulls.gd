extends RefCounted
## What every craft of the space ages looks like, drawn with the tools of hullwork.gd. `y` is the yard.
## Planetary craft are trusses, tanks and gold foil round a small hull. Stellar ones are plated steel with light in the
## seams. Galactic ones are dark, sharp and partly held together by nothing one can see.
const LIE = Vector3(PI / 2, 0, 0)
const AGE = {
"Survey cutter": 0, "Orbital interceptor": 0, "Orbital fleet": 0, "Boarding sloop": 0, "Rail destroyer": 0, "Mass driver barge": 0, "Drone carrier": 0, "Repair tender": 0, "Belt privateer": 0, "Rail missile": 0, "Probe": 0, "Orbital station": 0, "Space laser": 0, "Orbital strike": 0, "Asteroid impact": 0, "Disaster engine": 0, "Antimatter bomb": 0, "World breaker": 0, "Merchant": 0, "Settler": 0, "Interstellar merchant": 1, "Intergalactic merchant": 2,
"Pathfinder": 1, "Escort corvette": 1, "Warp frigate": 1, "Star cruiser": 1, "Lance cruiser": 1, "Void raider": 1, "Siege monitor": 1, "Star carrier": 1, "Fleet tender": 1, "Interstellar settler": 1, "Star corsair": 1, "Nova torpedo": 1, "Star probe": 1, "Interstellar station": 1, "Battle station": 1, "Nova bomb": 1, "Black hole weapon": 1,
"Rift scout": 2, "Filament runner": 2, "Phase skirmisher": 2, "Heavy line ship": 2, "Void dreadnought": 2, "Rift carrier": 2, "World ship": 2, "Hush warden": 2, "Intergalactic settler": 2, "Void condottiere": 2, "Void torpedo": 2, "Void probe": 2, "Intergalactic station": 2, "Galaxy breaker": 2}
## How fine the plating is: the finer, the bigger the ship seems.
const BULK = {"Survey cutter": 0.7, "Orbital interceptor": 0.6, "Boarding sloop": 0.8, "Belt privateer": 0.9, "Rail missile": 0.5, "Probe": 0.6, "Star probe": 0.6, "Void probe": 0.6, "Nova torpedo": 0.5, "Void torpedo": 0.6, "Star carrier": 1.5, "Drone carrier": 1.4, "Rift carrier": 1.6, "Heavy line ship": 1.5, "Void dreadnought": 1.7, "World ship": 2.6, "Battle station": 2.0, "Star cruiser": 1.3, "Siege monitor": 1.3, "Interstellar settler": 1.6, "Intergalactic settler": 1.8, "Intergalactic station": 1.8, "Interstellar station": 1.5}
static func has(k): return AGE.has(k)
static func tier(k): return AGE[k]

static func draw(y, name):
 match name:
  # ---- scouts: small, bright-eyed, all instruments
  "Survey cutter":
   y.loft([[-0.4, 0.012, 0.012, 0.0], [-0.3, 0.045, 0.035], [-0.1, 0.07, 0.055, 0.0, 0.4], [0.14, 0.06, 0.05], [0.26, 0.05, 0.045]])
   y.loft([[-0.3, 0.02, 0.008, 0.035], [-0.2, 0.036, 0.024, 0.048], [-0.1, 0.03, 0.012, 0.055]], "glass")
   y.truss(-0.72, -0.38, 0.012, 7, "foil")
   y.orb(Vector3(0, 0, -0.73), 0.022, "glow", 8)
   y.dish(Vector3(0, 0.14, 0.05), 0.13, Vector3(0.5, 0, 0))
   y.bar(Vector3(0, 0.05, 0.08), Vector3(0, 0.13, 0.06), 0.012)
   y.twin = true
   y.wings(0.1, 0.07, 0.34, 0.15, 0.35)
   y.orb(Vector3(0.075, -0.035, 0.06), 0.045, "foil", 12, Vector3(1, 1, 1.5))
   y.jet(Vector3(0.028, 0, 0.29), 0.026)
   y.light(Vector3(0.42, 0.01, 0.1))
  "Pathfinder":
   y.loft([[-0.52, 0.004, 0.006], [-0.3, 0.05, 0.022], [0.0, 0.085, 0.045, 0.0, 0.45], [0.2, 0.07, 0.05], [0.3, 0.05, 0.035]])
   y.loft([[-0.34, 0.012, 0.004, 0.022], [-0.2, 0.034, 0.02, 0.038], [-0.04, 0.026, 0.01, 0.052]], "glass")
   # A slender hoop that bends space ahead of it.
   y.whirl = 0.0
   y.spin = 0.5
   y.ring(0.24, 0.012, "hull", 40, 0.06)
   y.ring(0.24, 0.0135, "glow", 40, 0.06, 0.4)
   for k in 6: y.box(Vector3(cos(k * TAU / 6) * 0.24, sin(k * TAU / 6) * 0.24, 0.06), Vector3(0.034, 0.034, 0.06), "team", Vector3(0, 0, k * TAU / 6))
   y.spin = 0.0
   y.twin = true
   y.blade(Vector3(0.05, 0, 0.1), 0.2, Vector3(0.23, 0, 0.09), 0.05, 0.02)
   y.blade(Vector3(0.03, 0.03, 0.12), 0.14, Vector3(0.13, 0.19, 0.1), 0.04, 0.012, "team")
   y.sweep([Vector3(0.04, -0.03, -0.1), Vector3(0.05, -0.08, -0.3), Vector3(0.03, -0.09, -0.5)], [0.009, 0.006, 0.002], "foil")
   y.jet(Vector3(0.03, 0, 0.33), 0.03, 1.4)
   y.light(Vector3(0.13, 0.19, 0.1))
  "Rift scout":
   for s in 3:
    y.at = Transform3D(Basis(Vector3.BACK, s * TAU / 3), Vector3.ZERO)
    y.loft([[-0.56, 0.003, 0.004, 0.04], [-0.2, 0.024, 0.03, 0.06], [0.1, 0.03, 0.04, 0.085], [0.42, 0.004, 0.012, 0.2]])
    y.loft([[-0.42, 0.003, 0.004, 0.061], [-0.1, 0.006, 0.006, 0.099], [0.16, 0.005, 0.006, 0.128]], "glow")
   y.at = Transform3D.IDENTITY
   y.whirl = 0.7
   y.orb(Vector3.ZERO, 0.045, "glow", 12)
   y.whirl = 0.0
   y.spin = -1.1
   for k in 5: y.box(Vector3(cos(k * TAU / 5), sin(k * TAU / 5), 0) * 0.2 + Vector3(0, 0, -0.06), Vector3(0.012, 0.05, 0.13), "team", Vector3(0, 0, k * TAU / 5 - PI / 2))
   y.spin = 0.0
   y.jet(Vector3(0, 0, 0.16), 0.036, 1.8)
   y.light(Vector3(0, 0.2, 0.4))
  # ---- light, ranged: quick hulls round long guns
  "Orbital interceptor":
   y.loft([[-0.5, 0.004, 0.006, -0.01], [-0.34, 0.03, 0.022, -0.004], [-0.12, 0.062, 0.045, 0.0, 0.42], [0.12, 0.085, 0.05, 0.0, 0.4], [0.3, 0.07, 0.045]])
   y.loft([[-0.27, 0.014, 0.006, 0.026], [-0.17, 0.032, 0.026, 0.045], [-0.02, 0.026, 0.016, 0.056], [0.06, 0.014, 0.004, 0.05]], "glass")
   y.clutter(0.06, 0.26, 0.04, 0.05, 7, 0.018)
   y.twin = true
   y.blade(Vector3(0.06, -0.005, 0.12), 0.34, Vector3(0.36, -0.03, 0.24), 0.1, 0.026)
   y.blade(Vector3(0.2, -0.005, 0.04), 0.03, Vector3(0.355, -0.024, 0.18), 0.02, 0.03, "team")
   y.blade(Vector3(0.05, 0.04, 0.22), 0.16, Vector3(0.11, 0.17, 0.28), 0.07, 0.012, "team")
   y.sweep([Vector3(0.12, -0.03, 0.1), Vector3(0.12, -0.03, -0.24), Vector3(0.12, -0.03, -0.42)], [0.018, 0.013, 0.009], "dark", 8)
   y.loft([[-0.1, 0.012, 0.014, -0.03, 0.4, 1.0, 0.27], [0.12, 0.014, 0.016, -0.032, 0.4, 1.0, 0.27]], "foil")
   y.jet(Vector3(0.042, 0, 0.33), 0.036, 1.3)
   y.light(Vector3(0.37, -0.03, 0.24))
  "Escort corvette":
   y.loft([[-0.5, 0.02, 0.012, -0.01], [-0.3, 0.045, 0.035], [0.02, 0.06, 0.055, 0.0, 0.4, 0.7], [0.3, 0.075, 0.06, 0.0, 0.35, 0.8], [0.4, 0.055, 0.045]])
   y.loft([[-0.02, 0.022, 0.02, 0.07, 0.3, 0.6], [0.16, 0.03, 0.035, 0.085, 0.3, 0.6]])
   y.box(Vector3(0, 0.1, -0.015), Vector3(0.04, 0.012, 0.02), "glass")
   y.turret(Vector3(0, 0.045, -0.16), 0.034, 2)
   y.turret(Vector3(0, -0.05, -0.04), 0.034, 2, -1.0)
   y.clutter(0.02, 0.34, 0.045, 0.055, 10, 0.018)
   y.twin = true
   y.loft([[-0.18, 0.012, 0.02, 0.0, 0.3, 1.0, 0.13], [0.0, 0.026, 0.034, 0.0, 0.3, 1.0, 0.14], [0.36, 0.024, 0.03, 0.0, 0.3, 1.0, 0.13]])
   y.loft([[-0.12, 0.004, 0.012, 0.0, 0.3, 1.0, 0.163], [0.3, 0.004, 0.012, 0.0, 0.3, 1.0, 0.162]], "glow")
   y.loft([[0.04, 0.02, 0.006, 0.036, 0.3, 1.0, 0.135], [0.26, 0.02, 0.006, 0.034, 0.3, 1.0, 0.132]], "team")
   y.bar(Vector3(0.05, 0, 0.06), Vector3(0.13, 0, 0.06), 0.016)
   y.bar(Vector3(0.05, 0, 0.26), Vector3(0.13, 0, 0.26), 0.016)
   y.jet(Vector3(0.13, 0, 0.4), 0.026, 1.5)
   y.jet(Vector3(0.03, 0, 0.43), 0.028, 1.3)
   y.light(Vector3(0.155, 0.02, -0.16))
  "Filament runner":
   y.loft([[-0.6, 0.003, 0.003], [-0.2, 0.03, 0.02], [0.05, 0.045, 0.035, 0.0, 0.5], [0.3, 0.02, 0.025], [0.42, 0.01, 0.01]])
   y.loft([[-0.4, 0.004, 0.003, 0.012], [-0.14, 0.012, 0.01, 0.028], [0.0, 0.01, 0.006, 0.037]], "glass")
   y.twin = true
   y.sweep([Vector3(0.03, 0, 0.1), Vector3(0.17, 0.02, 0.06), Vector3(0.24, 0.02, -0.12), Vector3(0.2, 0.01, -0.36), Vector3(0.12, 0, -0.5)], [0.03, 0.026, 0.02, 0.012, 0.003], "hull", 7)
   y.sweep([Vector3(0.05, 0.026, 0.1), Vector3(0.172, 0.043, 0.055), Vector3(0.24, 0.038, -0.12), Vector3(0.2, 0.02, -0.34)], [0.005, 0.006, 0.006, 0.002], "glow", 5)
   y.sweep([Vector3(0.03, 0, 0.16), Vector3(0.13, -0.02, 0.24), Vector3(0.17, -0.03, 0.46)], [0.024, 0.016, 0.003], "team", 6)
   y.jet(Vector3(0.06, 0, 0.2), 0.026, 2.2)
   y.light(Vector3(0.17, -0.03, 0.46))
  # ---- raiders
  "Boarding sloop":
   y.loft([[-0.34, 0.05, 0.03, 0.01, 0.2], [-0.22, 0.075, 0.055, 0.0, 0.3], [0.1, 0.09, 0.07, 0.0, 0.35], [0.3, 0.07, 0.055]], "dark")
   y.loft([[-0.2, 0.05, 0.012, 0.06], [0.16, 0.06, 0.02, 0.07], [0.24, 0.05, 0.008, 0.062]])
   y.box(Vector3(0, 0.055, -0.235), Vector3(0.09, 0.018, 0.02), "glass")
   # Four claws and a cutting collar at the bow.
   y.ring(0.05, 0.01, "foil", 20, -0.36)
   y.ring(0.05, 0.006, "glow", 20, -0.372)
   for k in 4:
    var a = k * PI / 2 + PI / 4
    var o = Vector3(cos(a), sin(a), 0)
    y.sweep([o * 0.07 + Vector3(0, 0, -0.24), o * 0.13 + Vector3(0, 0, -0.36), o * 0.1 + Vector3(0, 0, -0.5), o * 0.05 + Vector3(0, 0, -0.55)], [0.018, 0.016, 0.01, 0.003], "hull", 5)
   y.twin = true
   y.blade(Vector3(0.08, 0, 0.12), 0.26, Vector3(0.26, 0.05, 0.22), 0.13, 0.03, "team")
   y.loft([[0.0, 0.022, 0.024, 0.052, 0.4, 1.0, 0.27], [0.3, 0.028, 0.03, 0.052, 0.4, 1.0, 0.27]], "hull")
   y.jet(Vector3(0.27, 0.052, 0.33), 0.027, 1.4)
   y.jet(Vector3(0.036, 0, 0.33), 0.034)
   y.clutter(0.0, 0.26, 0.06, -0.07, 7, 0.02, -1.0)
   y.light(Vector3(0.3, 0.06, 0.0))
  "Void raider":
   y.loft([[-0.5, 0.004, 0.01, -0.03], [-0.24, 0.04, 0.03, -0.01], [0.1, 0.07, 0.05, 0.0, 0.45], [0.32, 0.04, 0.04]], "dark")
   y.loft([[-0.28, 0.012, 0.005, 0.02], [-0.14, 0.03, 0.02, 0.034], [0.0, 0.022, 0.01, 0.05]], "glass")
   y.twin = true
   y.blade(Vector3(0.05, 0.0, 0.08), 0.32, Vector3(0.3, 0.09, -0.02), 0.2, 0.03)
   y.blade(Vector3(0.3, 0.09, -0.02), 0.2, Vector3(0.4, -0.04, -0.34), 0.02, 0.02)
   y.blade(Vector3(0.1, 0.022, -0.05), 0.03, Vector3(0.3, 0.1, -0.11), 0.02, 0.034, "team")
   y.blade(Vector3(0.05, -0.01, 0.16), 0.18, Vector3(0.2, -0.12, 0.26), 0.05, 0.016, "team")
   y.sweep([Vector3(0.18, 0.02, 0.0), Vector3(0.18, 0.015, -0.34)], [0.014, 0.008], "dark", 7)
   y.orb(Vector3(0.18, 0.015, -0.35), 0.012, "glow", 7)
   y.jet(Vector3(0.036, 0, 0.35), 0.032, 1.9, Color("ff8a5a"))
   y.light(Vector3(0.4, -0.04, -0.34))
  "Phase skirmisher":
   # Blades that hold their places beside one another with nothing between.
   for k in 5:
    var z = -0.34 + 0.17 * k
    var w = [0.05, 0.13, 0.2, 0.15, 0.07][k]
    y.loft([[z - 0.1, w * 0.2, 0.006, 0.0], [z, w, 0.03 + 0.008 * (k % 2), 0.0, 0.7], [z + 0.075, w * 0.6, 0.01, 0.0]])
    y.loft([[z - 0.06, w * 0.12, 0.004, 0.018], [z + 0.03, w * 0.5, 0.004, 0.034]], "team" if k % 2 else "glow")
   y.spin = 1.6
   y.ring(0.13, 0.006, "glow", 30, 0.1)
   y.spin = -1.2
   y.ring(0.17, 0.005, "glow", 30, -0.06)
   y.spin = 0.0
   y.twin = true
   y.loft([[-0.3, 0.004, 0.004, 0.0, 0.3, 1.0, 0.24], [0.0, 0.016, 0.014, 0.0, 0.5, 1.0, 0.3], [0.34, 0.004, 0.004, 0.0, 0.3, 1.0, 0.25]])
   y.jet(Vector3(0.05, 0, 0.4), 0.022, 2.4)
   y.light(Vector3(0.3, 0.012, 0.0))
  # ---- heavy, close: armor first
  "Orbital fleet":
   y.lathe([[-0.46, 0.002], [-0.43, 0.03], [-0.34, 0.06], [-0.24, 0.078], [-0.06, 0.078], [-0.05, 0.07]], "hull", 18)
   y.lathe([[-0.29, 0.0785], [-0.265, 0.081], [-0.265, 0.082], [-0.24, 0.0805]], "team", 18)
   y.box(Vector3(0, 0.052, -0.36), Vector3(0.05, 0.016, 0.03), "glass", Vector3(-0.42, 0, 0))
   y.truss(-0.06, 0.32, 0.036, 6)
   for k in 4:
    var a = k * PI / 2 + PI / 4
    y.at = Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.072, sin(a) * 0.072, 0))
    y.lathe([[0.0, 0.002], [0.02, 0.032], [0.05, 0.043], [0.2, 0.043], [0.23, 0.03], [0.25, 0.002]], "foil" if k % 2 else "hull", 12)
   y.at = Transform3D.IDENTITY
   y.lathe([[0.3, 0.06], [0.36, 0.09], [0.38, 0.09]], "dark", 16)
   y.turret(Vector3(0, 0.078, -0.14), 0.03)
   y.turret(Vector3(0, -0.078, -0.14), 0.03, 2, -1.0)
   y.twin = true
   y.wings(0.12, 0.11, 0.3, 0.13, 0.0, 3)
   y.blade(Vector3(0.0, 0.1, 0.27), 0.12, Vector3(0.0, 0.28, 0.27), 0.12, 0.008, "heat")
   y.blade(Vector3(0.0, -0.1, 0.27), 0.12, Vector3(0.0, -0.28, 0.27), 0.12, 0.008, "heat")
   y.jet(Vector3(0.044, 0.026, 0.4), 0.034)
   y.jet(Vector3(0.044, -0.034, 0.4), 0.034)
   y.light(Vector3(0.42, 0.01, 0.12))
  "Rail destroyer":
   # Two rails as long as the ship, with the ship hung between them.
   y.twin = true
   y.loft([[-0.58, 0.012, 0.028, 0.03, 0.2, 1.0, 0.042], [0.3, 0.018, 0.034, 0.03, 0.2, 1.0, 0.046]])
   y.loft([[-0.57, 0.003, 0.008, 0.03, 0.2, 1.0, 0.028], [0.28, 0.003, 0.008, 0.03, 0.2, 1.0, 0.026]], "glow")
   y.loft([[0.02, 0.03, 0.05, -0.01, 0.3, 0.8, 0.1], [0.12, 0.055, 0.075, -0.01, 0.3, 0.8, 0.12], [0.38, 0.05, 0.07, -0.01, 0.3, 0.8, 0.115]], "dark")
   y.loft([[0.08, 0.008, 0.045, 0.0, 0.3, 1.0, 0.176], [0.32, 0.008, 0.042, 0.0, 0.3, 1.0, 0.168]], "team")
   y.blade(Vector3(0.12, 0.06, 0.24), 0.2, Vector3(0.2, 0.24, 0.27), 0.16, 0.008, "heat")
   for u in [-1, 1]: y.jet(Vector3(0.115, u * 0.036 - 0.01, 0.42), 0.032)
   y.light(Vector3(0.05, 0.065, -0.57))
   y.twin = false
   for k in 7: y.loft([[-0.5 + 0.11 * k, 0.07, 0.052, 0.03, 0.3], [-0.475 + 0.11 * k, 0.07, 0.052, 0.03, 0.3]], "foil" if k % 2 else "dark")
   y.loft([[0.08, 0.05, 0.03, 0.1, 0.3, 0.6], [0.2, 0.062, 0.05, 0.115, 0.3, 0.7], [0.36, 0.05, 0.04, 0.1, 0.3, 0.7]])
   y.box(Vector3(0, 0.142, 0.115), Vector3(0.07, 0.016, 0.03), "glass", Vector3(-0.3, 0, 0))
   y.clutter(0.2, 0.36, 0.04, 0.15, 7, 0.02)
   y.turret(Vector3(0, -0.07, 0.1), 0.032, 2, -1.0)
  "Warp frigate":
   y.loft([[-0.54, 0.008, 0.008, -0.01], [-0.36, 0.04, 0.028], [-0.1, 0.07, 0.05, 0.0, 0.4, 0.75], [0.2, 0.08, 0.055, 0.0, 0.35, 0.8], [0.34, 0.055, 0.045]])
   y.loft([[0.0, 0.03, 0.02, 0.062, 0.3, 0.7], [0.14, 0.036, 0.03, 0.075, 0.3, 0.6]])
   y.box(Vector3(0, 0.085, 0.0), Vector3(0.05, 0.012, 0.03), "glass", Vector3(-0.4, 0, 0))
   y.spin = 0.35
   y.ring(0.27, 0.022, "hull", 44, 0.1, 1.9)
   y.ring(0.27, 0.0235, "glow", 44, 0.1, 0.5)
   for k in 8: y.box(Vector3(cos(k * TAU / 8 + 0.2) * 0.272, sin(k * TAU / 8 + 0.2) * 0.272, 0.1), Vector3(0.06, 0.05, 0.1), "team" if k % 2 else "dark", Vector3(0, 0, k * TAU / 8 + 0.2))
   y.spin = 0.0
   y.twin = true
   y.blade(Vector3(0.06, 0.02, 0.1), 0.2, Vector3(0.255, 0.05, 0.1), 0.08, 0.03)
   y.blade(Vector3(0.05, -0.03, 0.1), 0.16, Vector3(0.16, -0.215, 0.1), 0.08, 0.024)
   y.turret(Vector3(0.045, 0.045, -0.12), 0.026)
   y.jet(Vector3(0.036, 0.0, 0.38), 0.034, 1.7)
   y.light(Vector3(0.03, 0.0, -0.44))
  "Star cruiser":
   y.loft([[-0.62, 0.012, 0.02, -0.02], [-0.42, 0.06, 0.04, -0.01], [-0.05, 0.11, 0.06, 0.0, 0.3, 0.7], [0.26, 0.13, 0.07, 0.0, 0.3, 0.7], [0.4, 0.1, 0.055]])
   y.loft([[-0.3, 0.03, 0.015, 0.05, 0.3, 0.7], [-0.1, 0.05, 0.03, 0.072, 0.3, 0.7], [0.34, 0.06, 0.035, 0.08, 0.3, 0.7]])
   y.loft([[0.06, 0.026, 0.03, 0.135, 0.3, 0.6], [0.2, 0.036, 0.045, 0.15, 0.3, 0.6]])
   y.box(Vector3(0, 0.172, 0.075), Vector3(0.05, 0.016, 0.03), "glass", Vector3(-0.25, 0, 0))
   for z in [-0.33, -0.18]: y.turret(Vector3(0, 0.05 + 0.03 * float(z > -0.3), z), 0.042, 3)
   y.turret(Vector3(0, -0.055, -0.12), 0.042, 2, -1.0)
   y.sweep([Vector3(0, 0.19, 0.16), Vector3(0, 0.3, 0.18)], [0.006, 0.002])
   y.twin = true
   y.loft([[-0.2, 0.012, 0.02, -0.005, 0.3, 1.0, 0.1], [0.05, 0.02, 0.03, -0.005, 0.3, 1.0, 0.132], [0.3, 0.014, 0.024, -0.005, 0.3, 1.0, 0.138]], "team")
   y.blade(Vector3(0.11, -0.02, 0.24), 0.22, Vector3(0.27, -0.06, 0.32), 0.1, 0.03)
   for k in 3: y.turret(Vector3(0.078, 0.05, -0.02 + 0.1 * k), 0.018, 2)
   y.clutter(0.02, 0.36, 0.09, 0.066, 10, 0.02)
   y.box(Vector3(0.06, 0.0, -0.3), Vector3(0.05, 0.008, 0.16), "glow", Vector3(0, -0.17, 0))
   y.jet(Vector3(0.034, 0.01, 0.44), 0.036, 1.5)
   y.jet(Vector3(0.095, -0.005, 0.43), 0.028, 1.5)
   y.light(Vector3(0.27, -0.06, 0.3))
  "Lance cruiser":
   y.lathe([[-0.6, 0.016], [-0.1, 0.03], [0.3, 0.05]], "glow", 10)
   for k in 6:
    y.lathe([[-0.5 + 0.13 * k, 0.03 + 0.008 * k], [-0.48 + 0.13 * k, 0.048 + 0.012 * k], [-0.43 + 0.13 * k, 0.05 + 0.012 * k], [-0.41 + 0.13 * k, 0.032 + 0.008 * k]], "team" if k % 3 == 1 else "hull", 8, null, false)
   y.loft([[0.12, 0.05, 0.05, 0.0, 0.4], [0.22, 0.09, 0.085, 0.0, 0.4], [0.4, 0.07, 0.065, 0.0, 0.4]])
   for k in 3:
    y.at = Transform3D(Basis(Vector3.BACK, k * TAU / 3), Vector3.ZERO)
    y.loft([[-0.36, 0.006, 0.01, 0.1], [0.0, 0.016, 0.018, 0.13], [0.36, 0.02, 0.03, 0.16]], "hull")
    y.blade(Vector3(0, 0.07, 0.26), 0.2, Vector3(0, 0.15, 0.26), 0.16, 0.02, "dark")
    y.blade(Vector3(0, 0.18, 0.28), 0.16, Vector3(0, 0.32, 0.33), 0.1, 0.008, "heat")
    y.jet(Vector3(0, 0.16, 0.4), 0.026, 1.6)
   y.at = Transform3D.IDENTITY
   y.box(Vector3(0, 0.088, 0.2), Vector3(0.06, 0.014, 0.03), "glass", Vector3(-0.4, 0, 0))
   y.jet(Vector3(0, 0, 0.44), 0.05, 1.3)
   y.light(Vector3(0, 0.0, -0.61))
  "Battle station":
   y.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
   y.lathe([[-0.2, 0.02], [-0.18, 0.1], [-0.1, 0.16], [-0.04, 0.38], [0.0, 0.43], [0.04, 0.38], [0.09, 0.16], [0.2, 0.09], [0.26, 0.03]], "hull", 40, null, false)
   y.lathe([[-0.022, 0.428], [0.0, 0.437], [0.022, 0.428]], "glass", 40)
   y.lathe([[-0.085, 0.24], [-0.075, 0.246], [-0.07, 0.25]], "team", 40)
   y.at = Transform3D.IDENTITY
   for k in 6:
    var a = k * TAU / 6
    y.at = Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)
    y.turret(Vector3(0, 0.055, -0.3), 0.036, 2)
    y.turret(Vector3(0, -0.06, -0.27), 0.036, 2, -1.0)
    y.box(Vector3(0, 0, -0.45), Vector3(0.09, 0.05, 0.08), "dark")
    y.box(Vector3(0, 0, -0.492), Vector3(0.05, 0.02, 0.006), "glow")
    y.clutter(-0.26, -0.12, 0.06, 0.09, 4, 0.024)
    y.light(Vector3(0, 0.0, -0.5))
   y.at = Transform3D.IDENTITY
   y.whirl = 0.4
   y.dish(Vector3(0.0, 0.26, 0.0), 0.08, Vector3(1.0, 0, 0))
   y.whirl = 0.0
   y.sweep([Vector3(0, -0.24, 0), Vector3(0, -0.44, 0)], [0.012, 0.002])
  "Heavy line ship":
   y.loft([[-0.6, 0.05, 0.05, 0.0, 0.2, 0.6], [-0.5, 0.08, 0.075, 0.0, 0.25, 0.7], [-0.02, 0.1, 0.09, 0.0, 0.25, 0.75], [0.34, 0.12, 0.1, 0.0, 0.25, 0.8], [0.42, 0.09, 0.08]])
   y.loft([[-0.62, 0.02, 0.02], [-0.59, 0.03, 0.03]], "glow")
   for k in 5: y.loft([[-0.42 + 0.16 * k, 0.108 + 0.005 * k, 0.05, 0.0, 0.3], [-0.36 + 0.16 * k, 0.112 + 0.005 * k, 0.054, 0.0, 0.3]], "dark")
   y.loft([[-0.45, 0.004, 0.006, 0.075], [0.36, 0.006, 0.006, 0.106]], "glow")
   y.twin = true
   for k in 5: for u in [-1, 1]: y.sweep([Vector3(0.09, u * 0.02, -0.3 + 0.16 * k), Vector3(0.17, u * 0.022, -0.3 + 0.16 * k)], [0.013, 0.009], "foil", 6)
   for k in 3: y.turret(Vector3(0.045, 0.082 + 0.006 * k, -0.34 + 0.2 * k), 0.028, 3)
   y.blade(Vector3(0.06, 0.09, 0.28), 0.22, Vector3(0.15, 0.27, 0.36), 0.12, 0.02, "team")
   y.blade(Vector3(0.06, -0.09, 0.28), 0.22, Vector3(0.15, -0.24, 0.36), 0.12, 0.02)
   y.box(Vector3(0.05, 0.03, -0.555), Vector3(0.04, 0.02, 0.05), "glass", Vector3(0, -0.3, 0))
   for u in [-1, 1]: y.jet(Vector3(0.05, u * 0.045, 0.45), 0.04, 1.6)
   y.light(Vector3(0.15, 0.27, 0.36))
  "World ship":
   y.at = Transform3D(Basis.from_scale(Vector3(1, 0.86, 1.12)), Vector3.ZERO)
   y.orb(Vector3.ZERO, 0.37, "rock", 40, Vector3.ONE, Color("6c6876"))
   y.at = Transform3D(Basis.from_euler(Vector3(PI / 2 + 0.15, 0, 0)), Vector3.ZERO)
   y.ring(0.385, 0.028, "hull", 60, 0.0, 1.5)
   y.ring(0.4, 0.016, "glass", 60, 0.0, 0.8)
   y.at = Transform3D.IDENTITY
   for k in 60:
    var a = k * 2.399963
    var r = 0.027 * sqrt(k)
    var h = 0.04 + 0.1 * y.rng.randf() * (1.0 - r * 3.4)
    y.box(Vector3(cos(a) * r, 0.31 - r * r * 1.1 + h / 2, sin(a) * r), Vector3(0.016 + 0.012 * y.rng.randf(), h, 0.016), ["hull", "dark", "hull", "team", "foil"][k % 5])
   y.orb(Vector3(0, 0.3, 0), 0.2, "dark", 24, Vector3(1.0, 0.18, 1.0))
   for k in 7:
    var o = Vector3.ZERO if k == 0 else Vector3(cos(k * PI / 3), sin(k * PI / 3), 0) * 0.15
    y.lathe([[0.3, 0.2], [0.42, 0.19], [0.44, 0.1]], "dark", 20) if k == 0 else null
    y.jet(o + Vector3(0, 0, 0.47), 0.055, 1.1)
   for k in 8: y.light(Vector3(cos(k * PI / 4) * 0.42, 0.0, sin(k * PI / 4) * 0.44))
  # ---- siege: one great gun and whatever will carry it
  "Mass driver barge":
   y.truss(-0.6, 0.3, 0.05, 11, "dark")
   y.lathe([[-0.6, 0.022], [0.3, 0.022]], "foil", 10)
   for k in 9: y.lathe([[-0.58 + 0.1 * k, 0.026], [-0.575 + 0.1 * k, 0.046], [-0.535 + 0.1 * k, 0.046], [-0.53 + 0.1 * k, 0.026]], "team" if k % 4 == 1 else "hull", 12)
   for k in 9: y.lathe([[-0.525 + 0.1 * k, 0.034], [-0.52 + 0.1 * k, 0.034]], "glow", 12)
   y.loft([[0.18, 0.1, 0.06, -0.02, 0.25], [0.28, 0.14, 0.09, -0.02, 0.25], [0.42, 0.12, 0.08, -0.02, 0.25]])
   y.orb(Vector3(0, 0.12, 0.28), 0.06, "rock", 9)
   y.clutter(0.24, 0.4, 0.11, 0.07, 9, 0.026)
   y.twin = true
   y.orb(Vector3(0.13, -0.09, 0.16), 0.055, "foil", 12)
   y.orb(Vector3(0.13, 0.05, 0.16), 0.055, "hull", 12)
   y.blade(Vector3(0.13, 0.0, 0.32), 0.18, Vector3(0.36, 0.03, 0.32), 0.18, 0.008, "heat")
   y.jet(Vector3(0.07, -0.02, 0.45), 0.044)
   y.light(Vector3(0.05, 0.05, -0.6))
  "Siege monitor":
   y.loft([[-0.2, 0.06, 0.04, -0.03, 0.3], [-0.06, 0.12, 0.075, -0.02, 0.3, 0.8], [0.26, 0.15, 0.09, -0.01, 0.3, 0.8], [0.4, 0.11, 0.07]])
   # The gun, in a cradle, as long as the rest of the ship again.
   y.lathe([[-0.64, 0.036], [-0.62, 0.052], [-0.56, 0.052], [-0.55, 0.036], [-0.2, 0.045], [-0.19, 0.06], [0.1, 0.07], [0.12, 0.05]], "dark", 14)
   y.lathe([[-0.645, 0.03], [-0.63, 0.0001]], "fire", 14, Color("ffb070"))
   for k in 4: y.lathe([[-0.46 + 0.09 * k, 0.042], [-0.45 + 0.09 * k, 0.056], [-0.42 + 0.09 * k, 0.056], [-0.41 + 0.09 * k, 0.042]], "team" if k == 1 else "hull", 14)
   y.loft([[0.12, 0.04, 0.03, 0.1, 0.3, 0.6], [0.28, 0.055, 0.05, 0.12, 0.3, 0.6]])
   y.box(Vector3(0, 0.145, 0.135), Vector3(0.06, 0.016, 0.03), "glass", Vector3(-0.3, 0, 0))
   y.twin = true
   y.sweep([Vector3(0.1, 0.0, -0.05), Vector3(0.14, 0.01, -0.2), Vector3(0.05, 0.0, -0.34)], [0.024, 0.02, 0.014], "hull", 6)
   y.blade(Vector3(0.13, 0.03, 0.2), 0.2, Vector3(0.28, 0.17, 0.26), 0.16, 0.008, "heat")
   y.blade(Vector3(0.13, -0.05, 0.22), 0.2, Vector3(0.27, -0.12, 0.3), 0.1, 0.03)
   y.turret(Vector3(0.1, 0.07, 0.04), 0.024)
   y.clutter(0.1, 0.36, 0.11, 0.08, 8, 0.024)
   y.jet(Vector3(0.05, 0.0, 0.44), 0.046, 1.3)
   y.light(Vector3(0.28, 0.17, 0.22))
  "Void dreadnought":
   # Two prongs either side of the light it throws.
   y.twin = true
   y.loft([[-0.68, 0.006, 0.016, 0.0, 0.3, 1.0, 0.07], [-0.4, 0.03, 0.05, 0.0, 0.3, 0.8, 0.11], [0.0, 0.05, 0.08, 0.0, 0.3, 0.75, 0.13], [0.3, 0.06, 0.1, 0.0, 0.3, 0.7, 0.12]])
   y.loft([[-0.6, 0.003, 0.006, 0.0, 0.3, 1.0, 0.062], [-0.1, 0.004, 0.012, 0.0, 0.3, 1.0, 0.082]], "glow")
   y.blade(Vector3(0.15, 0.03, 0.12), 0.36, Vector3(0.4, 0.13, 0.36), 0.12, 0.034)
   y.blade(Vector3(0.15, -0.03, 0.12), 0.3, Vector3(0.34, -0.15, 0.34), 0.1, 0.03)
   y.blade(Vector3(0.18, 0.06, -0.04), 0.04, Vector3(0.39, 0.14, 0.3), 0.03, 0.036, "team")
   for k in 4: y.turret(Vector3(0.125, 0.07 + 0.006 * k, -0.24 + 0.13 * k), 0.026, 3)
   y.box(Vector3(0.17, 0.03, 0.0), Vector3(0.02, 0.012, 0.3), "glass", Vector3(0, 0.08, 0))
   y.jet(Vector3(0.12, 0.04, 0.38), 0.036, 1.8)
   y.jet(Vector3(0.12, -0.045, 0.38), 0.036, 1.8)
   y.light(Vector3(0.4, 0.13, 0.4))
   y.twin = false
   y.loft([[-0.02, 0.05, 0.05, 0.0, 0.4], [0.14, 0.1, 0.085, 0.0, 0.3, 0.6], [0.42, 0.08, 0.07]])
   y.loft([[0.1, 0.03, 0.03, 0.1, 0.3, 0.5], [0.24, 0.04, 0.06, 0.14, 0.3, 0.5], [0.34, 0.03, 0.03, 0.12, 0.3, 0.5]])
   y.box(Vector3(0, 0.165, 0.13), Vector3(0.04, 0.02, 0.02), "glass", Vector3(-0.3, 0, 0))
   y.whirl = 2.0
   y.orb(Vector3(0, 0, 0), 0.03, "glow", 10)
   y.whirl = 0.0
   y.orb(Vector3(0, 0, -0.16), 0.045, "fire", 14)
   y.spin = 1.4
   y.ring(0.066, 0.006, "glow", 24, -0.16)
   y.spin = 0.0
   y.jet(Vector3(0, 0, 0.47), 0.05, 1.5)
  # ---- carriers
  "Drone carrier": deck(y, 0)
  "Star carrier": deck(y, 1)
  "Rift carrier": deck(y, 2)
  # ---- tenders
  "Repair tender", "Fleet tender", "Hush warden":
   var t = tier(name)
   y.truss(-0.3, 0.36, 0.034, 8)
   y.loft([[-0.5, 0.03, 0.025, 0.0], [-0.42, 0.07, 0.055, 0.0, 0.3, 0.8], [-0.3, 0.065, 0.05]])
   y.box(Vector3(0, 0.035, -0.465), Vector3(0.08, 0.02, 0.03), "glass", Vector3(-0.5, 0, 0))
   for k in 3:
    if t == 1:
     y.at = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0, 0, -0.17 + 0.2 * k))
     y.lathe([[-0.17, 0.002], [-0.15, 0.05], [-0.12, 0.07], [0.12, 0.07], [0.15, 0.05], [0.17, 0.002]], "hull" if k != 1 else "team", 18)
     y.lathe([[-0.05, 0.072], [0.05, 0.072]], "foil", 18)
     y.at = Transform3D.IDENTITY
    else:
     y.orb(Vector3(0, 0, -0.18 + 0.2 * k), 0.1, ["foil", "hull"][int(k == 1)] if t == 0 else "hull", 20)
     y.ring(0.1, 0.009, "team" if k == 1 else "dark", 26, -0.18 + 0.2 * k)
   y.twin = true
   # Arms folded out over whatever it mends.
   for u in [-1, 1]:
    y.sweep([Vector3(0.05, u * 0.05, -0.27), Vector3(0.2, u * 0.12, -0.3), Vector3(0.27, u * 0.1, -0.46), Vector3(0.23, u * 0.05, -0.56)], [0.014, 0.011, 0.009, 0.006], "foil", 6)
    y.orb(Vector3(0.2, u * 0.12, -0.3), 0.017, "dark", 8)
    y.box(Vector3(0.23, u * 0.045, -0.57), Vector3(0.03, 0.02, 0.03), "glow")
   if t == 0: y.wings(0.33, 0.05, 0.32, 0.14, 0.2)
   elif t == 1: y.blade(Vector3(0.04, 0, 0.32), 0.14, Vector3(0.32, 0.0, 0.32), 0.1, 0.01, "heat")
   y.jet(Vector3(0.05, 0, 0.4), 0.036)
   y.light(Vector3(0.24, 0.1, -0.44))
   y.twin = false
   if t == 2:
    for k in 3:
     y.at = Transform3D(Basis.from_euler(Vector3(k * 1.05, k * 0.7, 0)), Vector3(0, 0, 0.02))
     y.spin = 0.4 + 0.3 * k
     y.ring(0.3 + 0.03 * k, 0.005, "glow", 48, 0.0, 1.0, Color("ffd890"))
    y.spin = 0.0
    y.at = Transform3D.IDENTITY
  # ---- mercenaries: other people's ships, cut up and put together again
  "Belt privateer":
   y.loft([[-0.42, 0.03, 0.03, -0.02], [-0.3, 0.07, 0.05, -0.01], [0.0, 0.08, 0.06], [0.24, 0.07, 0.055]], "hull", Color("a86a42"))
   y.loft([[-0.32, 0.03, 0.02, 0.04], [-0.18, 0.045, 0.035, 0.055], [0.02, 0.04, 0.02, 0.066]], "hull", Color("7f8a72"))
   y.box(Vector3(0, 0.07, -0.265), Vector3(0.066, 0.02, 0.02), "glass", Vector3(-0.6, 0, 0))
   # A hold on one side, a stolen gun on the other.
   y.at = Transform3D(Basis.IDENTITY, Vector3(-0.15, 0, 0))
   y.lathe([[-0.18, 0.002], [-0.15, 0.05], [-0.1, 0.066], [0.14, 0.066], [0.2, 0.03]], "foil", 14)
   for z in [-0.08, 0.02, 0.12]: y.lathe([[z, 0.069], [z + 0.02, 0.069]], "dark", 14)
   y.at = Transform3D.IDENTITY
   y.loft([[-0.12, 0.03, 0.03, 0.0, 0.3, 1.0, 0.14], [0.14, 0.036, 0.036, 0.0, 0.3, 1.0, 0.14]], "dark")
   y.sweep([Vector3(0.14, 0, -0.1), Vector3(0.14, 0, -0.52), Vector3(0.14, 0, -0.53), Vector3(0.14, 0, -0.58)], [0.018, 0.014, 0.022, 0.022], "dark", 8)
   for k in 5: y.box(Vector3(0.0, 0.0605, -0.02 + 0.05 * k), Vector3(0.12, 0.004, 0.022), "hull", Vector3(0, 0.5, 0), Color("e0b030") if k % 2 else Color("26262a"))
   y.turret(Vector3(0, -0.055, -0.1), 0.034, 1, -1.0)
   y.clutter(0.0, 0.22, 0.06, 0.056, 12, 0.026)
   y.blade(Vector3(0.0, 0.05, 0.16), 0.16, Vector3(0.05, 0.25, 0.24), 0.07, 0.014, "team")
   y.sweep([Vector3(-0.05, 0.05, 0.1), Vector3(-0.06, 0.2, 0.12), Vector3(-0.03, 0.3, 0.12)], [0.006, 0.004, 0.002])
   y.jet(Vector3(-0.04, 0.0, 0.28), 0.044, 1.0, Color("ffb06a"))
   y.jet(Vector3(0.05, 0.0, 0.27), 0.032, 1.2, Color("ffb06a"))
   y.jet(Vector3(-0.15, 0.0, 0.22), 0.028, 1.0, Color("9fd6ff"))
   y.light(Vector3(0.14, 0.04, -0.12))
   y.light(Vector3(-0.15, 0.07, 0.0))
  "Star corsair":
   y.loft([[-0.56, 0.004, 0.02, -0.04], [-0.3, 0.04, 0.05, -0.02], [0.0, 0.07, 0.065, 0.0, 0.3, 0.6], [0.3, 0.06, 0.06]], "hull", Color("4a3f46"))
   y.sweep([Vector3(0, -0.05, -0.36), Vector3(0, -0.1, -0.52), Vector3(0, -0.06, -0.68)], [0.02, 0.014, 0.002], "foil", 6)
   y.loft([[0.02, 0.03, 0.03, 0.08, 0.3, 0.6], [0.24, 0.05, 0.05, 0.1, 0.3, 0.7]], "hull", Color("7c5a48"))
   y.box(Vector3(0, 0.1, 0.03), Vector3(0.05, 0.02, 0.02), "glass", Vector3(-0.3, 0, 0), Color("ffb070"))
   # Sails of torn foil that drink starlight.
   for k in 3:
    var x = [-0.2, 0.0, 0.2][k]
    y.sway = 0.006
    y.blade(Vector3(x * 0.4, 0.07, 0.02 + 0.08 * k), 0.24, Vector3(x * 1.5, 0.36 - absf(x) * 0.4, 0.14 + 0.05 * k), 0.12, 0.004, "foil", Color("b03a34") if k != 1 else Color("d0a040"))
    y.sway = 0.0
    y.bar(Vector3(x * 0.4, 0.07, -0.08 + 0.08 * k), Vector3(x * 1.55, 0.38 - absf(x) * 0.4, 0.1 + 0.05 * k), 0.006)
   y.turret(Vector3(0, 0.04, -0.2), 0.036, 3)
   y.twin = true
   for k in 4: y.sweep([Vector3(0.05, 0.0, -0.12 + 0.1 * k), Vector3(0.13, -0.005, -0.12 + 0.1 * k)], [0.014, 0.01], "dark", 7)
   y.loft([[-0.14, 0.004, 0.02, 0.0, 0.3, 1.0, 0.066], [0.24, 0.004, 0.02, 0.0, 0.3, 1.0, 0.07]], "team")
   y.jet(Vector3(0.032, 0.0, 0.34), 0.036, 1.8, Color("ff7a4a"))
   y.light(Vector3(0.066, 0.05, 0.26))
  "Void condottiere":
   var brass = Color("8f6a34")
   y.loft([[-0.5, 0.03, 0.05, 0.0, 0.2, 0.4], [-0.38, 0.07, 0.075, 0.0, 0.25, 0.6], [0.05, 0.1, 0.085, 0.0, 0.25, 0.7], [0.36, 0.08, 0.07]], "hull", Color("3b3038"))
   # A helm for a prow.
   y.loft([[-0.56, 0.006, 0.07, 0.01], [-0.44, 0.012, 0.1, 0.02], [-0.2, 0.01, 0.12, 0.04], [0.0, 0.006, 0.1, 0.03]], "foil", brass)
   y.box(Vector3(0, 0.02, -0.505), Vector3(0.07, 0.012, 0.03), "glow", Vector3.ZERO, Color("ff5a3a"))
   y.twin = true
   for k in 4: y.blade(Vector3(0.08, 0.05 - 0.01 * k, -0.2 + 0.15 * k), 0.16, Vector3(0.2 - 0.01 * k, 0.0, -0.17 + 0.15 * k), 0.12, 0.02, "foil" if k % 2 else "hull", brass if k % 2 else Color("6a5a5e"))
   y.blade(Vector3(0.06, 0.06, 0.2), 0.22, Vector3(0.14, 0.3, 0.34), 0.1, 0.018, "team")
   y.sweep([Vector3(0.14, -0.05, 0.1), Vector3(0.15, -0.06, -0.3), Vector3(0.12, -0.04, -0.62)], [0.02, 0.016, 0.004], "foil", 6, brass)
   y.turret(Vector3(0.05, 0.075, -0.14), 0.03, 2)
   y.jet(Vector3(0.045, 0.0, 0.4), 0.04, 1.8, Color("ff8a4a"))
   y.jet(Vector3(0.14, -0.05, 0.14), 0.022, 1.5, Color("ff8a4a"))
   y.light(Vector3(0.14, 0.3, 0.36))
  # ---- ballistics: one flight each
  "Rail missile":
   y.lathe([[-0.5, 0.002], [-0.46, 0.018], [-0.36, 0.036], [-0.3, 0.042], [0.2, 0.042]], "hull", 18)
   y.lathe([[-0.3, 0.0425], [-0.27, 0.0435], [-0.24, 0.0425]], "team", 18)
   y.lathe([[-0.5, 0.003], [-0.46, 0.0185], [-0.44, 0.023]], "dark", 18)
   y.lathe([[0.2, 0.042], [0.22, 0.05], [0.36, 0.05], [0.38, 0.036]], "dark", 18)
   for k in 4: y.box(Vector3(cos(k * PI / 2 + PI / 4), sin(k * PI / 2 + PI / 4), 0) * 0.043 + Vector3(0, 0, -0.05), Vector3(0.012, 0.012, 0.34), "foil", Vector3(0, 0, k * PI / 2 + PI / 4))
   for k in 4:
    y.at = Transform3D(Basis(Vector3.BACK, k * PI / 2), Vector3.ZERO)
    y.blade(Vector3(0, 0.045, 0.27), 0.18, Vector3(0, 0.16, 0.34), 0.08, 0.01, "team" if k % 2 else "hull")
    y.blade(Vector3(0, 0.038, -0.2), 0.08, Vector3(0, 0.09, -0.17), 0.03, 0.006)
   y.at = Transform3D.IDENTITY
   y.jet(Vector3(0, 0, 0.41), 0.045, 2.2)
   y.light(Vector3(0, 0.05, 0.22))
  "Nova torpedo":
   y.loft([[-0.5, 0.01, 0.01], [-0.38, 0.05, 0.05, 0.0, 0.5], [-0.12, 0.055, 0.055, 0.0, 0.5]])
   y.orb(Vector3(0, 0, -0.02), 0.062, "fire", 14, Vector3.ONE, Color("ffd070"))
   for k in 6:
    var a = k * TAU / 6
    y.sweep([Vector3(cos(a) * 0.05, sin(a) * 0.05, -0.13), Vector3(cos(a) * 0.092, sin(a) * 0.092, -0.02), Vector3(cos(a) * 0.05, sin(a) * 0.05, 0.1)], [0.012, 0.012, 0.012], "hull" if k % 2 else "team", 5)
   y.loft([[0.08, 0.055, 0.055, 0.0, 0.5], [0.3, 0.06, 0.06, 0.0, 0.5], [0.36, 0.04, 0.04]], "dark")
   for k in 3:
    y.at = Transform3D(Basis(Vector3.BACK, k * TAU / 3), Vector3.ZERO)
    y.blade(Vector3(0, 0.05, 0.22), 0.2, Vector3(0, 0.2, 0.36), 0.1, 0.014)
    y.jet(Vector3(0, 0.2, 0.4), 0.018, 2.0)
   y.at = Transform3D.IDENTITY
   y.jet(Vector3(0, 0, 0.39), 0.045, 2.0, Color("ffd070"))
   y.light(Vector3(0, 0.055, -0.3))
  "Void torpedo":
   y.loft([[-0.56, 0.002, 0.002], [-0.2, 0.03, 0.03, 0.0, 0.6], [0.0, 0.012, 0.012]])
   y.orb(Vector3(0, 0, 0.06), 0.055, "dark", 14, Vector3.ONE, Color("050508"))
   y.spin = 3.0
   y.ring(0.085, 0.008, "glow", 30, 0.06, 0.4)
   y.spin = -2.0
   y.ring(0.115, 0.004, "fire", 30, 0.06, 0.4)
   y.spin = 0.0
   for k in 3:
    y.at = Transform3D(Basis(Vector3.BACK, k * TAU / 3), Vector3.ZERO)
    y.sweep([Vector3(0, 0.02, -0.26), Vector3(0, 0.15, -0.1), Vector3(0, 0.17, 0.1), Vector3(0, 0.05, 0.34)], [0.008, 0.018, 0.016, 0.004], "hull", 5)
    y.sweep([Vector3(0, 0.03, -0.27), Vector3(0, 0.17, -0.1), Vector3(0, 0.188, 0.1)], [0.003, 0.005, 0.003], "team", 4)
   y.at = Transform3D.IDENTITY
   y.jet(Vector3(0, 0, 0.3), 0.034, 2.6)
   y.light(Vector3(0, 0.19, 0.08))
  # ---- civilians
  "Probe":
   y.at = Transform3D(Basis.IDENTITY, Vector3.ZERO)
   y.lathe([[-0.1, 0.002], [-0.1, 0.11], [0.1, 0.11], [0.1, 0.002]], "foil", 8, null, false)
   y.dish(Vector3(0, 0, -0.1), 0.24)
   y.clutter(-0.08, 0.08, 0.06, 0.1, 6, 0.03)
   y.truss(0.1, 0.52, 0.014, 8, "foil")
   y.box(Vector3(0, 0, 0.53), Vector3(0.03, 0.03, 0.05), "hull")
   y.sweep([Vector3(0, -0.1, 0.0), Vector3(0.03, -0.24, 0.02), Vector3(0.0, -0.3, -0.12)], [0.01, 0.008, 0.008])
   y.box(Vector3(0, -0.3, -0.14), Vector3(0.05, 0.05, 0.07), "dark")
   y.orb(Vector3(0, -0.3, -0.18), 0.018, "glass", 8)
   y.twin = true
   y.wings(0.02, 0.11, 0.42, 0.17, 0.25, 4)
   y.jet(Vector3(0.05, -0.05, 0.12), 0.016)
   y.light(Vector3(0.55, 0.01, 0.02))
  "Star probe":
   y.lathe([[-0.5, 0.001], [-0.3, 0.02], [-0.04, 0.05], [0.14, 0.03], [0.2, 0.012]], "hull", 12)
   y.orb(Vector3(0, 0, -0.06), 0.052, "glass", 12, Vector3(1, 0.6, 1.4))
   # A sail of light-catching film, as wide as the probe is long.
   for k in 4:
    y.at = Transform3D(Basis(Vector3.BACK, k * PI / 2 + PI / 4), Vector3.ZERO)
    y.sway = 0.004
    y.blade(Vector3(0, 0.05, 0.1), 0.02, Vector3(0, 0.42, 0.2), 0.36, 0.003, "foil", Color("cfd8e6") if k % 2 else y.tone.lightened(0.3))
    y.sway = 0.0
    y.bar(Vector3(0, 0.02, 0.1), Vector3(0, 0.44, 0.2), 0.005)
   y.at = Transform3D.IDENTITY
   y.spin = 0.8
   y.ring(0.12, 0.007, "glow", 30, 0.06)
   y.spin = 0.0
   y.jet(Vector3(0, 0, 0.24), 0.022, 2.4)
   y.light(Vector3(0, 0, -0.5))
  "Void probe":
   y.at = Transform3D(Basis.from_euler(Vector3(0, 0, PI / 4)), Vector3.ZERO)
   y.lathe([[-0.24, 0.001], [0.0, 0.12], [0.24, 0.001]], "hull", 4, null, false)
   y.lathe([[-0.02, 0.123], [0.02, 0.123]], "glow", 4, null, false)
   y.at = Transform3D.IDENTITY
   y.spin = 0.7
   y.ring(0.24, 0.008, "foil", 40)
   for k in 6: y.orb(Vector3(cos(k * TAU / 6), sin(k * TAU / 6), 0) * 0.24, 0.018, "glow", 8)
   y.spin = -0.4
   y.ring(0.36, 0.004, "glow", 48)
   y.spin = 0.0
   y.sweep([Vector3(0, 0, -0.22), Vector3(0, 0, -0.56)], [0.008, 0.001], "team", 5)
   y.jet(Vector3(0, 0, 0.26), 0.02, 3.0)
   y.light(Vector3(0, 0, -0.56))
  "Orbital station":
   hub(y, 1, 0)
  "Interstellar station":
   hub(y, 2, 1)
  "Intergalactic station":
   # A tower of dark glass between two rings that turn against each other.
   y.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
   y.lathe([[-0.52, 0.002], [-0.3, 0.05], [-0.1, 0.085], [0.0, 0.12], [0.1, 0.085], [0.32, 0.05], [0.56, 0.002]], "hull", 8, null, false)
   for z in [-0.2, 0.0, 0.2]: y.lathe([[z - 0.006, 0.09 - absf(z) * 0.1], [z, 0.125 - absf(z) * 0.24], [z + 0.006, 0.09 - absf(z) * 0.1]], "glass", 8)
   y.spin = 0.0
   y.at = Transform3D.IDENTITY
   for k in 2:
    y.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.0, 0))
    y.whirl = [0.25, -0.35][k]
    y.ring([0.36, 0.25][k], [0.024, 0.016][k], "hull", 48, [0.04, -0.12][k], 1.4)
    y.ring([0.375, 0.262][k], [0.012, 0.01][k], ["glass", "glow"][k], 48, [0.04, -0.12][k])
    y.at = Transform3D.IDENTITY
    for j in 3: y.bar(Vector3(cos(j * TAU / 3) * 0.08, [-0.04, 0.12][k], sin(j * TAU / 3) * 0.08), Vector3(cos(j * TAU / 3) * [0.35, 0.24][k], [-0.04, 0.12][k], sin(j * TAU / 3) * [0.35, 0.24][k]), 0.012, "team")
   y.whirl = 0.0
   for k in 4: y.light(Vector3(0, 0.56 - 0.3 * k, 0))
  "Interstellar settler", "Intergalactic settler":
   # Drums of land turning about a spine, a shield before them and drives behind.
   var t = tier(name)
   y.truss(-0.5, 0.42, 0.03, 12)
   y.lathe([[-0.56, 0.02], [-0.52, 0.17], [-0.49, 0.2], [-0.47, 0.17], [-0.47, 0.02]], "rock" if t == 1 else "hull", 24)
   for k in 3:
    y.spin = 0.5 if k % 2 else -0.5
    var z = -0.27 + k * 0.23
    if t == 1:
     y.lathe([[z - 0.095, 0.05], [z - 0.09, 0.15], [z - 0.06, 0.17], [z + 0.06, 0.17], [z + 0.09, 0.15], [z + 0.095, 0.05]], "hull", 28)
     for j in 6: y.box(Vector3(cos(j * TAU / 6), sin(j * TAU / 6), 0) * 0.17 + Vector3(0, 0, z), Vector3(0.012, 0.09, 0.1), "glass", Vector3(0, 0, j * TAU / 6), Color("a8f08a"))
     y.lathe([[z - 0.088, 0.153], [z - 0.07, 0.1665]], "team", 28)
    else:
     y.ring(0.2 - 0.02 * k, 0.03, "hull", 44, z, 1.7)
     y.ring(0.18 - 0.02 * k, 0.018, "glass", 44, z, 1.6, Color("a8f08a"))
     for j in 5: y.bar(Vector3.BACK * z, Vector3(cos(j * TAU / 5), sin(j * TAU / 5), 0) * (0.18 - 0.02 * k) + Vector3.BACK * z, 0.01, "team")
   y.spin = 0.0
   y.loft([[0.3, 0.07, 0.07, 0.0, 0.4], [0.4, 0.1, 0.1, 0.0, 0.4], [0.46, 0.08, 0.08]], "dark")
   y.twin = true
   y.blade(Vector3(0.08, 0, 0.38), 0.14, Vector3(0.32, 0, 0.42), 0.1, 0.008, "heat")
   for u in [-1, 1]: y.jet(Vector3(0.05, u * 0.05, 0.49), 0.042)
   y.light(Vector3(0.14, 0.14, -0.49))
  "Merchant", "Settler", "Interstellar merchant", "Intergalactic merchant":
   y.truss(-0.44, 0.44, 0.032, 11)
   y.loft([[-0.62, 0.02, 0.02, 0.01], [-0.54, 0.06, 0.05, 0.01, 0.35, 0.8], [-0.44, 0.065, 0.055, 0.01, 0.35, 0.9], [-0.42, 0.04, 0.04]])
   y.box(Vector3(0, 0.045, -0.585), Vector3(0.07, 0.02, 0.03), "glass", Vector3(-0.55, 0, 0))
   var paints = [y.tone, Color("c98a3a"), Color("8a9098"), Color("b0503a"), Color("4f7a62")]
   # Those that cross between stars ride inside a ring drive, and those between galaxies inside two that turn against each other.
   for k in tier(name):
    y.spin = [0.5, -0.8][k]
    y.ring(0.3 + 0.07 * k, 0.018, "hull", 48, 0.1 - 0.24 * k, 1.8)
    y.ring(0.285 + 0.07 * k, 0.008, "glow", 48, 0.1 - 0.24 * k)
    y.spin = 0.0
    for j in 4: y.bar(Vector3(0, 0, 0.1 - 0.24 * k), Vector3(cos(j * PI / 2 + 0.78), sin(j * PI / 2 + 0.78), 0) * (0.29 + 0.07 * k) + Vector3(0, 0, 0.1 - 0.24 * k), 0.008, "dark")
   if name != "Settler":
    for k in 4: for s in [-1, 1]: for u in [-1, 1]: y.box(Vector3(s * 0.09, u * 0.082, -0.32 + k * 0.17), Vector3(0.105, 0.095, 0.155), "hull", Vector3.ZERO, paints[(k * 2 + s + u * 3 + 4) % 5])
   else:
    for k in 2:
     y.spin = 0.4 - 0.8 * k
     y.lathe([[-0.34 + 0.3 * k, 0.05], [-0.33 + 0.3 * k, 0.15], [-0.12 + 0.3 * k, 0.15], [-0.11 + 0.3 * k, 0.05]], "hull", 22)
     for j in 5: y.box(Vector3(cos(j * TAU / 5), sin(j * TAU / 5), 0) * 0.15 + Vector3(0, 0, -0.225 + 0.3 * k), Vector3(0.012, 0.08, 0.1), "glass", Vector3(0, 0, j * TAU / 5))
    y.spin = 0.0
   y.loft([[0.4, 0.07, 0.06], [0.5, 0.09, 0.07], [0.54, 0.06, 0.05]], "dark")
   y.twin = true
   y.wings(0.44, 0.08, 0.3, 0.16, 0.3)
   y.jet(Vector3(0.055, 0, 0.56), 0.045)
   y.light(Vector3(0.06, 0.05, -0.46))
  # ---- great weapons
  "Space laser", "World breaker", "Galaxy breaker":
   var t = {"Space laser": 0, "World breaker": 1, "Galaxy breaker": 2}[name]
   var hot = [Color("ff6a5a"), Color("ffb04a"), Color("d08aff")][t]
   y.lathe([[-0.5, 0.05], [-0.46, 0.065], [-0.3, 0.05], [0.22, 0.05], [0.3, 0.09]], "hull", 18)
   y.lathe([[-0.505, 0.044], [-0.48, 0.0001]], "fire", 18, hot)
   for k in 4 + t * 2:
    var z = 0.2 - (0.62 / (3 + t * 2)) * k
    y.spin = (0.5 if k % 2 else -0.5) * float(t > 0)
    y.ring(0.085 + 0.03 * t - 0.006 * k, 0.014, "team" if k % 3 == 1 else "dark", 26, z)
    if t: for j in 4: y.box(Vector3(cos(j * PI / 2), sin(j * PI / 2), 0) * (0.1 + 0.03 * t - 0.006 * k) + Vector3(0, 0, z), Vector3(0.03, 0.03, 0.05), "foil", Vector3(0, 0, j * PI / 2))
   y.spin = 0.0
   y.loft([[0.28, 0.09, 0.09, 0.0, 0.3], [0.36, 0.13, 0.12, 0.0, 0.3], [0.52, 0.11, 0.1, 0.0, 0.3]], "dark")
   y.clutter(0.32, 0.5, 0.09, 0.115, 8, 0.03)
   if t == 2: for k in 3: y.sweep([Vector3(cos(k * TAU / 3), sin(k * TAU / 3), 0) * 0.13 + Vector3(0, 0, 0.35), Vector3(cos(k * TAU / 3), sin(k * TAU / 3), 0) * 0.25 + Vector3(0, 0, -0.1), Vector3(cos(k * TAU / 3), sin(k * TAU / 3), 0) * 0.09 + Vector3(0, 0, -0.6)], [0.03, 0.022, 0.004], "hull", 6)
   y.twin = true
   if t == 0: y.wings(0.42, 0.13, 0.34, 0.2, 0.0)
   else: y.blade(Vector3(0.12, 0, 0.42), 0.18, Vector3(0.4, 0.03, 0.44), 0.16, 0.01, "heat")
   y.jet(Vector3(0.05, 0, 0.55), 0.036)
   y.light(Vector3(0.12, 0.1, 0.42))
  "Orbital strike":
   for k in 7:
    var o = Vector3.ZERO if k == 0 else Vector3(cos(k * TAU / 6), sin(k * TAU / 6), 0) * 0.095
    y.at = Transform3D(Basis.IDENTITY, o)
    y.lathe([[-0.5, 0.001], [-0.36, 0.026], [0.28, 0.03]], "dark", 10, Color("7a7f88"))
    y.lathe([[-0.38, 0.0262], [-0.35, 0.028]], "team", 10)
   y.at = Transform3D.IDENTITY
   for z in [-0.12, 0.1]: y.lathe([[z, 0.12], [z + 0.005, 0.15], [z + 0.05, 0.15], [z + 0.055, 0.12]], "foil", 6, null, false)
   y.loft([[0.26, 0.13, 0.13, 0.0, 0.3], [0.44, 0.12, 0.12, 0.0, 0.3]])
   y.clutter(0.28, 0.42, 0.09, 0.13, 7, 0.03)
   y.twin = true
   y.wings(0.36, 0.13, 0.32, 0.16)
   y.jet(Vector3(0.05, 0, 0.47), 0.03)
   y.light(Vector3(0.1, 0.12, 0.3))
  "Disaster engine":
   y.spin = 0.6
   y.ring(0.38, 0.04, "hull", 48, 0.0, 1.5)
   y.ring(0.345, 0.012, "glow", 48, 0.0, 1.5)
   for k in 12: y.box(Vector3(cos(k * TAU / 12), sin(k * TAU / 12), 0) * 0.4, Vector3(0.07, 0.07, 0.13), "team" if k % 3 == 0 else "dark", Vector3(0, 0, k * TAU / 12))
   y.spin = -1.4
   y.ring(0.24, 0.014, "foil", 36)
   for k in 4: y.bar(Vector3(cos(k * PI / 2), sin(k * PI / 2), 0) * 0.08, Vector3(cos(k * PI / 2), sin(k * PI / 2), 0) * 0.24, 0.01)
   y.spin = 0.0
   y.orb(Vector3.ZERO, 0.075, "fire", 16, Vector3.ONE, Color("9fe0ff"))
   y.lathe([[0.08, 0.02], [0.12, 0.09], [0.3, 0.07], [0.32, 0.02]], "dark", 14)
   for k in 3: y.bar(Vector3(cos(k * TAU / 3) * 0.36, sin(k * TAU / 3) * 0.36, 0.05), Vector3(0, 0, 0.2), 0.012)
   for k in 4: y.light(Vector3(cos(k * PI / 2) * 0.43, sin(k * PI / 2) * 0.43, 0.0))
  "Asteroid impact":
   lump(y, Vector3.ZERO, 0.33, 5, Color("8f7d68"))
   for k in 3:
    var a = k * TAU / 3
    y.at = Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.19, sin(a) * 0.19, 0.24))
    y.box(Vector3.ZERO, Vector3(0.1, 0.1, 0.12), "hull")
    y.box(Vector3(0, 0, -0.02), Vector3(0.105, 0.105, 0.03), "team")
    for q in 4: y.bar(Vector3(0.05 * (q % 2 * 2 - 1), 0.05 * (int(q / 2) * 2 - 1), 0), Vector3(0.1 * (q % 2 * 2 - 1), 0.1 * (int(q / 2) * 2 - 1), -0.14), 0.008)
    y.jet(Vector3(0, 0, 0.09), 0.045, 1.4, Color("ffb06a"))
    y.light(Vector3(0, 0.06, 0.02))
   y.at = Transform3D.IDENTITY
  "Antimatter bomb", "Nova bomb", "Black hole weapon":
   var hot = {"Antimatter bomb": Color("b98cff"), "Nova bomb": Color("ffc85a"), "Black hole weapon": Color("ff8a4a")}[name]
   if name == "Black hole weapon":
    y.orb(Vector3(0, 0, -0.1), 0.12, "dark", 18, Vector3.ONE, Color("020203"))
    y.at = Transform3D(Basis.from_euler(Vector3(1.2, 0.3, 0)), Vector3(0, 0, -0.1))
    y.lathe([[0.0, 0.14], [0.0, 0.24]], "fire", 40, hot)
    y.at = Transform3D.IDENTITY
   else: y.orb(Vector3(0, 0, -0.1), 0.15 if name == "Nova bomb" else 0.12, "fire", 20, Vector3.ONE, hot)
   for k in 4:
    y.at = Transform3D(Basis.from_euler(Vector3(k * PI / 4, 0, k * 0.8)), Vector3(0, 0, -0.1))
    y.ring(0.2 + 0.012 * k, 0.012, "team" if k == 1 else ("foil" if k == 3 else "hull"), 40)
   y.at = Transform3D.IDENTITY
   for k in 4: y.sweep([Vector3(cos(k * PI / 2 + 0.78) * 0.22, sin(k * PI / 2 + 0.78) * 0.22, -0.12), Vector3(cos(k * PI / 2 + 0.78) * 0.2, sin(k * PI / 2 + 0.78) * 0.2, 0.08), Vector3(cos(k * PI / 2 + 0.78) * 0.05, sin(k * PI / 2 + 0.78) * 0.05, 0.2)], [0.012, 0.014, 0.018], "dark", 6)
   y.lathe([[0.14, 0.04], [0.18, 0.075], [0.4, 0.07], [0.44, 0.04]], "hull", 14)
   for z in [0.22, 0.32]: y.lathe([[z, 0.076], [z + 0.03, 0.075]], "foil", 14)
   y.clutter(0.2, 0.4, 0.03, 0.072, 5, 0.026)
   y.jet(Vector3(0, 0, 0.48), 0.05, 1.2)
   y.light(Vector3(0, 0.09, 0.3))

## A flight deck with craft drawn up on it.
static func deck(y, t):
 if t < 2:
  y.loft([[-0.52, 0.1, 0.014, 0.0, 0.3], [-0.4, 0.16, 0.026, 0.0, 0.25], [0.3, 0.19, 0.03, 0.0, 0.25], [0.42, 0.16, 0.026]])
  y.loft([[-0.36, 0.06, 0.03, -0.05, 0.3], [-0.1, 0.13, 0.05, -0.065, 0.3], [0.4, 0.13, 0.055, -0.065, 0.3]], "dark")
  for k in 7: y.box(Vector3(-0.03, 0.0315, -0.36 + 0.1 * k), Vector3(0.012, 0.003, 0.05), "glow")
  for x in [-0.1, 0.05]: y.box(Vector3(x, 0.031, -0.02), Vector3(0.004, 0.003, 0.72), "team")
  for k in 9:
   var p = Vector3(-0.135 if k % 2 else 0.085, 0.042, -0.3 + 0.075 * k)
   y.at = Transform3D(Basis(Vector3.UP, 0.4 if k % 2 else -0.4), p)
   y.loft([[-0.035, 0.002, 0.002], [0.0, 0.009, 0.007], [0.025, 0.007, 0.006]], "hull" if k % 3 else "team")
   y.blade(Vector3(-0.026, 0, 0.018), 0.012, Vector3(0.026, 0, 0.018), 0.012, 0.003, "dark")
  y.at = Transform3D.IDENTITY
  y.loft([[0.02, 0.022, 0.05, 0.08, 0.3, 0.7, 0.155], [0.1, 0.03, 0.07, 0.1, 0.3, 0.7, 0.155], [0.24, 0.026, 0.06, 0.09, 0.3, 0.7, 0.155]])
  y.box(Vector3(0.155, 0.15, 0.055), Vector3(0.045, 0.018, 0.05), "glass", Vector3(-0.2, 0, 0))
  y.dish(Vector3(0.155, 0.19, 0.15), 0.035, Vector3(0.6, 0, 0))
  y.twin = true
  y.box(Vector3(0.1, -0.05, -0.12), Vector3(0.09, 0.05, 0.03), "glass", Vector3.ZERO, Color("ffcf7a"))
  y.loft([[-0.3, 0.01, 0.02, 0.0, 0.3, 1.0, 0.185], [0.3, 0.01, 0.022, 0.0, 0.3, 1.0, 0.2]], "team")
  for k in 4: y.turret(Vector3(0.19, 0.0, -0.22 + 0.16 * k), 0.016, 2, 1.0)
  if t == 0: y.blade(Vector3(0.12, -0.08, 0.3), 0.16, Vector3(0.32, -0.16, 0.32), 0.14, 0.008, "heat")
  else:
   y.blade(Vector3(0.14, -0.06, 0.24), 0.28, Vector3(0.34, -0.1, 0.36), 0.12, 0.03)
   y.box(Vector3(0.13, -0.065, 0.12), Vector3(0.012, 0.02, 0.4), "glow")
  for k in 2: y.jet(Vector3(0.04 + 0.075 * k, -0.06, 0.43), 0.034, 1.0 + 0.5 * t)
  y.light(Vector3(0.18, 0.03, -0.4))
  y.clutter(0.0, 0.38, 0.1, -0.12, 9, 0.026, -1.0)
  return
 # The last of them holds its doors open: three rings of light its wings fly through.
 y.loft([[-0.56, 0.02, 0.03, -0.06], [-0.3, 0.1, 0.05, -0.07, 0.3, 0.7], [0.2, 0.14, 0.06, -0.08, 0.3, 0.7], [0.42, 0.1, 0.05, -0.07]])
 for k in 3:
  var z = -0.24 + 0.2 * k
  y.at = Transform3D(Basis.IDENTITY, Vector3(0, 0.08, 0))
  y.spin = 0.0
  y.ring(0.12 + 0.02 * k, 0.014, "hull", 34, z, 1.6)
  y.ring(0.108 + 0.02 * k, 0.007, "glow", 34, z)
  y.lathe([[z, 0.1 + 0.02 * k], [z, 0.0001]], "glow", 30, Color("3a2070"))
 y.at = Transform3D.IDENTITY
 for k in 8:
  y.at = Transform3D(Basis(Vector3.UP, 0.15 * sin(k * 2.0)), Vector3(0.05 * cos(k * 2.4), 0.08 + 0.05 * sin(k * 2.4), -0.46 + 0.06 * k))
  y.loft([[-0.03, 0.001, 0.001], [0.0, 0.01, 0.005], [0.02, 0.004, 0.003]], "team" if k % 3 == 0 else "hull")
 y.at = Transform3D.IDENTITY
 y.twin = true
 y.blade(Vector3(0.12, -0.06, 0.12), 0.34, Vector3(0.36, 0.04, 0.26), 0.14, 0.034)
 y.blade(Vector3(0.16, -0.04, 0.0), 0.03, Vector3(0.35, 0.05, 0.18), 0.02, 0.036, "team")
 y.box(Vector3(0.12, -0.05, 0.0), Vector3(0.02, 0.012, 0.36), "glass", Vector3(0, -0.06, 0))
 y.jet(Vector3(0.05, -0.07, 0.46), 0.036, 1.9)
 y.jet(Vector3(0.24, -0.01, 0.32), 0.024, 1.9)
 y.light(Vector3(0.36, 0.04, 0.3))

## A wheel that turns about a core of modules, with wings of cells above and below.
static func hub(y, wheels, t):
 var up = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
 y.at = up
 y.lathe([[-0.46, 0.002], [-0.45, 0.04], [-0.38, 0.05], [-0.37, 0.075], [-0.16, 0.075], [-0.15, 0.05], [-0.08, 0.05], [-0.07, 0.1], [0.07, 0.1], [0.08, 0.05], [0.16, 0.05], [0.17, 0.07], [0.36, 0.07], [0.38, 0.04], [0.44, 0.03], [0.45, 0.002]], "hull", 20)
 for z in [-0.3, 0.24]: y.lathe([[z, 0.077], [z + 0.04, 0.077]], "foil" if t == 0 else "team", 20)
 y.lathe([[-0.02, 0.102], [0.02, 0.102]], "glass", 20)
 for w in wheels:
  var z = [0.0, 0.17][w] if wheels == 1 else [-0.11, 0.12][w]
  var r = 0.38 - 0.08 * w
  y.whirl = 0.3 if w % 2 == 0 else -0.4
  y.at = up
  y.ring(r, 0.034, "hull", 52, z, 1.2)
  y.ring(r + 0.014, 0.024, "glass", 52, z, 0.5)
  y.ring(r, 0.036, "team", 52, z, 0.3)
  y.at = Transform3D.IDENTITY
  for k in 4:
   var o = Vector3(cos(k * PI / 2), 0, sin(k * PI / 2))
   y.bar(o * 0.08 + Vector3(0, -z, 0), o * r + Vector3(0, -z, 0), 0.016, "hull")
   y.box(o * (r + 0.02) + Vector3(0, -z, 0), Vector3(0.09, 0.07, 0.09), "dark", Vector3(0, -k * PI / 2, 0))
  y.whirl = 0.0
 y.at = Transform3D.IDENTITY
 y.twin = true
 for s in [-1, 1]:
  if t == 0: y.wings(0.0, 0.07, 0.36, 0.2, 0.3, 4, s * 0.3)
  else: y.blade(Vector3(0.06, s * 0.27, 0), 0.2, Vector3(0.34, s * 0.33, 0), 0.16, 0.01, "heat" if s < 0 else "solar")
 y.twin = false
 # Craft at the docks.
 for k in 3:
  y.at = Transform3D(Basis(Vector3.UP, k * TAU / 3 + 0.5), Vector3(0, 0.12 if t == 0 else 0.0, 0))
  y.loft([[-0.24, 0.006, 0.006], [-0.19, 0.024, 0.02], [-0.1, 0.02, 0.018]], ["hull", "foil", "team"][k])
 y.at = Transform3D.IDENTITY
 y.dish(Vector3(0.0, 0.5, 0.0), 0.07, Vector3(0.9, 0.5, 0))
 y.light(Vector3(0, -0.47, 0))
 for k in 4: y.light(Vector3(cos(k * PI / 2 + 0.78) * 0.11, 0.0, sin(k * PI / 2 + 0.78) * 0.11))

## A rough stone, dented and lumped by its own number.
static func lump(y, p, r, salt, col, sides = 26):
 var noise = FastNoiseLite.new()
 noise.seed = salt
 noise.frequency = 1.1
 var rows = []
 for i in 15:
  var ring = []
  var a = i * PI / 14.0
  for j in sides + 1:
   var b = j * TAU / sides
   var d = Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
   var out = 1.0 + 0.45 * noise.get_noise_3dv(d) + 0.12 * noise.get_noise_3dv(d * 4.0)
   # Craters.
   for q in 5:
    var hole = Vector3(sin(q * 2.1 + salt), cos(q * 1.7 + salt), sin(q * 3.3 + salt * 2)).normalized()
    var near = d.angle_to(hole) / (0.28 + 0.08 * (q % 3))
    if near < 1.25: out -= 0.07 * (1.0 - near * near) if near < 1.0 else -0.02
   ring.append(p + d * r * out)
  rows.append(ring)
 for i in 14: for j in sides:
  var f = [rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]]
  var m = (rows[i][j + 1] + rows[i + 1][j + 1] + rows[i][j] + rows[i + 1][j]) / 4.0 - p
  y.quad(f[0], f[1], f[2], f[3], y.CODE.rock, col, [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], f.map(func(e): return (e - p).normalized() * 0.7 + m.normalized() * 0.3))
