extends RefCounted
## Sandstone, glacial mantle, humid forest, basalt. Keep the components
## independent of the simulation's terrain class, latitude and elevation.
const FACIES = {
 "Desert": Vector4(1, 0, 0, 0), "Savannah": Vector4(0.37, 0, 0.08, 0),
 "Grassland": Vector4(0.06, 0, 0.18, 0),
 "Forest": Vector4(0, 0, 0.58, 0), "Jungle": Vector4(0, 0, 1, 0),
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

static func relief(h: float, rug: float, ridge: float, fine: float, facies: Vector4) -> float:
 var mountain: float = smoothstep(0.045, 0.25, rug)
	# Sandstone benches with a resistant cap and deeply incised channels.
 var dry: float = smoothstep(0.31, 0.94, facies.x)

 var bed: float = h * 4.3 + fine * 0.55 + ridge * 0.45
 var ledge: float = (floor(bed) + smoothstep(0.3, 0.62, fposmod(bed, 1.0))) / 4.3
 var mesa: float = lerpf(h, ledge, 0.7) - maxf(0.0, 0.59 - ridge) * rug * 0.94
 h = lerpf(h, mesa, dry * (0.2 + 0.45 * mountain))
	# Glacial troughs, broad ice sheets and aretes above the snowfield.
 h += rug * facies.y * (0.19 - 0.44 * absf(fine) + 0.35 * maxf(0.0, ridge - 0.78))
	# Deeply weathered tropical spurs and drainage gullies.
 h += rug * facies.z * mountain * (smoothstep(0.49, 0.91, ridge) - 0.55) * 0.54
 return h + fine * rug * facies.w * 0.29

static func fan(f: float) -> float:
 return smoothstep(0.29, 0.87, f) * (0.265 + 0.022 * sin(16.0 * f))

## How far apart the arms of a delta part, as shares of its spread. The Amazon has three on either side of the main stream.
static func arms(t): return [0.6, 1.25, 1.95] if t.has("amazon") else [1.0]

## How wide a delta has spread. The Amazon parts well inland, so that whole islands stand between its arms.
static func spread(t, f): return 0.3 * smoothstep(-0.05, 0.5, f) + 0.012 * sin(16.0 * f) if t.has("amazon") else fan(f)

## How much of its planned width a river is drawn with. The great falls, the Grand Canyon and the head of the Okavango are
## shaped to their full width, and a lesser fall spreads a little at its lip. Only the look: what a world keeps of its
## rivers is not touched, nor the height of a tile in the rules, so older games open as they were.
const AS_PLANNED = [1, 7, 24, 25, 51]
static func slender(t) -> float:
 if t.get("natural_id", -1) in AS_PLANNED: return 1.0
 return 0.86 if t.get("navigable", false) else 0.88 if t.get("falls", false) else 0.8

static func channel_width(t, q, f, drawn = true):
 var slim = slender(t) if drawn else 1.0
 var width = t.get("width", 0.062)
 var start = t.get("join_width", width) * slim
 # Where rivers meet, each has the width of the water it joins.
 var end = q.get("join_width", width) * (slim if q.water or not drawn else slender(q))
 width *= slim
 var here = width + (start - width) * (1.0 - smoothstep(0.0, 0.4, f)) + (end - width) * smoothstep(0.6, 1.0, f)
 # In the delta the main stream is only the first among many.
 if t.get("outlet", "") != "Delta": return here
 # Its arms are fine enough already and keep their width, or some would be lost before the sea.
 here *= lerpf(1.0, 1.0 / slim, smoothstep(0.15, 0.5, f))
 return here * (lerpf(1.0, 0.36, smoothstep(0.1, 0.36, f)) if t.has("amazon") else lerpf(1.0, 0.4, smoothstep(0.22, 0.55, f)) if t.get("navigable", false) else lerpf(1.0, 0.55, smoothstep(0.32, 0.65, f)))



static func junction_flare(_t, _q, _f): return 1.0
