extends RefCounted
## Sandstone, glacial mantle, humid forest, basalt. Keep the components
## independent of the simulation's terrain class, latitude and elevation.
const FACIES = {
 "Desert": Vector4(1, 0, 0, 0), "Savannah": Vector4(0.37, 0, 0.08, 0),
 "Steppe": Vector4(0.21, 0.04, 0, 0), "Grassland": Vector4(0.06, 0, 0.18, 0),
 "Forest": Vector4(0, 0, 0.58, 0), "Jungle": Vector4(0, 0, 1, 0), "Monsoon forest": Vector4(0.2, 0, 0.55, 0),
 "Swamp": Vector4(0, 0, 0.91, 0), "Marsh": Vector4(0, 0, 0.48, 0), "Bog": Vector4(0.14, 0.1, 0.23, 0), "Mangroves": Vector4(0, 0, 0.8, 0), "Wetland": Vector4(0, 0, 0.82, 0), "Taiga": Vector4(0, 0.26, 0.37, 0),
 "Tundra": Vector4(0, 0.55, 0, 0), "Ice": Vector4(0, 1, 0, 0),
 "Sea ice": Vector4(0, 1, 0, 0), "Red dust": Vector4(0.84, 0, 0, 0),
 "Rust plains": Vector4(0.72, 0, 0, 0.22), "Ice sheet": Vector4(0, 1, 0, 0),
 "Frost": Vector4(0, 0.85, 0, 0), "Basalt": Vector4(0, 0, 0, 0.97),
 "Ash": Vector4(0, 0, 0, 0.72), "Sulfur plains": Vector4(0.2, 0, 0, 0.76)
}
static func profile(t):
 var v = FACIES.get(t.bio, Vector4.ZERO)
 if t.kind == "Volcano": v.w = 1.0
 return v

static func relief(h, rug, ridge, fine, facies):
 var mountain = smoothstep(0.045, 0.25, rug)
	# Sandstone benches with a resistant cap and deeply incised channels.
 var dry = smoothstep(0.31, 0.94, facies.x)

 var bed = h * 4.3 + fine * 0.55 + ridge * 0.45
 var ledge = (floor(bed) + smoothstep(0.3, 0.62, fposmod(bed, 1.0))) / 4.3
 var mesa = lerpf(h, ledge, 0.7) - maxf(0.0, 0.59 - ridge) * rug * 0.94
 h = lerpf(h, mesa, dry * (0.2 + 0.45 * mountain))
	# Glacial troughs, broad ice sheets and aretes above the snowfield.
 h += rug * facies.y * (0.19 - 0.44 * absf(fine) + 0.35 * maxf(0.0, ridge - 0.78))
	# Deeply weathered tropical spurs and drainage gullies.
 h += rug * facies.z * mountain * (smoothstep(0.49, 0.91, ridge) - 0.55) * 0.54
 return h + fine * rug * facies.w * 0.29

static func bend(id):
 return (fmod(id * 0.618, 1.0) - 0.5) * 0.3

## Bends are identical for the cut in the terrain and the surface ribbon.
static func meander(id, f, t):
 var small = t.get("width", 0.06) < 0.08
 var k = (1.45 if small else 1.0) if t.kind == "Plains" else 0.53
 var phase = fmod(float(id) * 2.399963, TAU)

 var loops = 0.075 * sin(3.0 * TAU * f + phase * 1.3) if small and t.kind == "Plains" else 0.0
 return k * sin(PI * f) * (bend(id) * 0.83 + 0.113 * sin(TAU * f + phase) + 0.039 * sin(2.0 * TAU * f + phase * 0.51) + loops)

static func fan(f):
 return smoothstep(0.29, 0.87, f) * (0.265 + 0.022 * sin(16.0 * f))

static func channel_width(t, q, f):
 var width = t.get("width", 0.062)
 var start = t.get("join_width", width)
 var end = q.get("join_width", width)
 return width + (start - width) * (1.0 - smoothstep(0.0, 0.32, f)) + (end - width) * smoothstep(0.64, 1.0, f)



static func junction_flare(t, q, f):
 if q.water or q.river < 0: return 1.0
 return 1.0 + 0.75 * smoothstep(0.72, 1.0, f)
