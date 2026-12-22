extends RefCounted
## Sandstone, glacial mantle, humid forest, basalt. Keep the components
## independent of the simulation's terrain class, latitude and elevation.
const FACIES={
	"Desert":Vector4(1,0,0,0), "Savannah":Vector4(.37,0,.08,0),
	"Steppe":Vector4(.21,.04,0,0), "Grassland":Vector4(.06,0,.18,0),
	"Forest":Vector4(0,0,.58,0), "Jungle":Vector4(0,0,1,0), "Monsoon forest":Vector4(.2,0,.55,0),
	"Swamp":Vector4(0,0,.91,0),"Marsh":Vector4(0,0,.48,0),"Bog":Vector4(.14,.1,.23,0),"Mangroves":Vector4(0,0,.8,0),"Wetland":Vector4(0,0,.82,0), "Taiga":Vector4(0,.26,.37,0),
	"Tundra":Vector4(0,.55,0,0), "Ice":Vector4(0,1,0,0),
	"Sea ice":Vector4(0,1,0,0), "Red dust":Vector4(.84,0,0,0),
	"Rust plains":Vector4(.72,0,0,.22), "Ice sheet":Vector4(0,1,0,0),
	"Frost":Vector4(0,.85,0,0), "Basalt":Vector4(0,0,0,.97),
	"Ash":Vector4(0,0,0,.72), "Sulfur plains":Vector4(.2,0,0,.76)
}
static func profile(t):
	var v=FACIES.get(t.bio,Vector4.ZERO)
	if t.kind=="Volcano":v.w=1.
	return v

static func relief(h,rug,ridge,fine,facies):
	var mountain=smoothstep(.045,.25,rug)
	# Sandstone benches with a resistant cap and deeply incised channels.
	var dry=smoothstep(.31,.94,facies.x)
	# Bench heights wander with the rock so contours never ring a peak like a cake.
	var bed=h*4.3+fine*.55+ridge*.45
	var ledge=(floor(bed)+smoothstep(.3,.62,fposmod(bed,1.)))/4.3
	var mesa=lerpf(h,ledge,.7)-maxf(0.,.59-ridge)*rug*.94
	h=lerpf(h,mesa,dry*(.2+.45*mountain))
	# Glacial troughs, broad ice sheets and aretes above the snowfield.
	h+=rug*facies.y*(.19-.44*absf(fine)+.35*maxf(0.,ridge-.78))
	# Deeply weathered tropical spurs and drainage gullies.
	h+=rug*facies.z*mountain*(smoothstep(.49,.91,ridge)-.55)*.54
	return h+fine*rug*facies.w*.29

static func bend(id):
	return (fmod(id*.618,1.)-.5)*.30

## Bends are identical for the cut in the terrain and the surface ribbon.
static func meander(id,f,t):
	var small=t.get("width",.06)<.08
	var k=(1.45 if small else 1.) if t.kind=="Plains" else .53
	var phase=fmod(float(id)*2.399963,TAU)
	# Small lowland rivers swing in tight, looping bends (oxbow-like) across flat ground.
	var loops=.075*sin(3.*TAU*f+phase*1.3) if small and t.kind=="Plains" else 0.
	return k*sin(PI*f)*(bend(id)*.83+.113*sin(TAU*f+phase)+.039*sin(2.*TAU*f+phase*.51)+loops)

static func fan(f):
	return smoothstep(.29,.87,f)*(.265+.022*sin(16.*f))

static func channel_width(t,q,f):
	var width=t.get("width",.062)
	var start=t.get("join_width",width)
	var end=q.get("join_width",width)
	return width+(start-width)*(1.-smoothstep(.0,.32,f))+(end-width)*smoothstep(.64,1.,f)

## A tributary widens over its last stretch so it meets the larger river in a smooth fillet,
## not a sharp corner.
static func junction_flare(t,q,f):
	if q.water or q.river<0:return 1.
	return 1.+.75*smoothstep(.72,1.,f)
