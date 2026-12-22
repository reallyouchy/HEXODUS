extends RefCounted
## Dual of a recursively refined icosahedron. Shared face centers form the cell corners.
## Worlds grow from tectonic plates: boundaries raise ranges, arcs and rifts, wind carries
## rain off warm seas, currents cool or warm coasts and rivers follow a filled drainage graph.
## The cells stay the simulation grid; `sample` turns them into one continuous landscape.
const ANIMALS=["Cattle","Furs","Meat"]
const PLANTS=["Rice","Wheat","Corn"]
const WETLANDS=["Swamp","Marsh","Bog","Mangroves","Wetland"]
const PALETTE={"Estuary":"54988b","Mangroves":"367b69","Swamp":"4c7045","Marsh":"8f994a","Bog":"847041","Deep ocean":"14477c","Shallow ocean":"218cb0","Lake":"40bfce","Sea ice":"cfebee","Kelp forest":"147f87","Seagrass":"1aaa9b","Coral reef":"32c6c4","Abyss":"102e5c","Ice":"e2f2ff","Tundra":"8a8466","Taiga":"31553a","Forest":"3d6430","Grassland":"86893c","Desert":"c9a46a","Savannah":"aa8c47","Jungle":"295d31","Monsoon forest":"58703a","Steppe":"998b55","Wetland":"4d6c42","Mare":"5b5d63","Regolith":"9a9a9e","Highland":"c7c6c4","Red dust":"b4573a","Rust plains":"c97a4e","Basalt":"4a4040","Ash":"6f6a66","Sulfur plains":"d9c25a","Frost":"dfeaf2","Ice sheet":"f1f7fb"}
## Biomes for worlds other than the home planet, from low ground to high.
const ALIEN={"moon":["Mare","Regolith","Highland"],"rust":["Red dust","Rust plains","Basalt"],"ember":["Sulfur plains","Basalt","Ash"],"ice":["Frost","Ice sheet","Ice sheet"]}
const LAND_SHARE=.36
var tiles=[]
var starts=[]
var plates=[]
var world_seed=0
var midpoints={}
var rand=RandomNumberGenerator.new()
var spacing=.07
var detail
var ridges

func vertex(v):
	tiles.append(dict_for(v.normalized()))
	return tiles.size()-1

func dict_for(v):
	return {"p":v,"adj":[],"corners":[],"kind":"","bio":"","res":"","river":-1,"improvement":"","height":0.0,"water":false,"wet":0.0,"heat":0.0,"owner":-1,"cooldown":0,"plate":-1,"base":0.0,"rug":0.0,"flow":0.0,"soil":0.0,"form":"","volcanic":false,"level":0.0,"e":0.0,"season":0.0}

func mid(a,b):
	var key=Vector2i(min(a,b),max(a,b))
	if not midpoints.has(key):
		midpoints[key]=vertex(tiles[a].p+tiles[b].p)
	return midpoints[key]

func face(a,b,c,depth):
	if depth:
		var u=mid(a,b)
		var v=mid(b,c)
		var w=mid(c,a)
		face(a,u,w,depth-1)
		face(u,b,v,depth-1)
		face(w,v,c,depth-1)
		face(u,v,w,depth-1)
	else:
		var ctr=(tiles[a].p+tiles[b].p+tiles[c].p).normalized()
		for j in [a,b,c]:
			tiles[j].corners.append(ctr)
			for k in [a,b,c]:
				if j!=k and not tiles[j].adj.has(k): tiles[j].adj.append(k)

func patch(id,radius):
	var out=[id]
	var begin=0
	for k in radius:
		var end=out.size()
		for j in range(begin,end):
			for n in tiles[out[j]].adj:
				if n not in out: out.append(n)
		begin=end
	return out

func rings(id,radius):
	var dist={id:0}
	var front=[id]
	for k in radius:
		var nxt=[]
		for j in front:
			for n in tiles[j].adj:
				if not dist.has(n):
					dist[n]=k+1
					nxt.append(n)
		front=nxt
	return dist

func near(a,b):
	return tiles[a].p.distance_to(tiles[b].p)/spacing

func nearest(v):
	var best=-1.0
	var id=0
	for i in tiles.size():
		var d=tiles[i].p.dot(v)
		if d>best:
			id=i
			best=d
	return id

## Walk from a hint cell toward the cell containing v. Much faster than `nearest` for nearby points.
func locate(v,hint):
	var id=hint
	while true:
		var best=tiles[id].p.dot(v)
		var nxt=id
		for a in tiles[id].adj:
			var d=tiles[a].p.dot(v)
			if d>best:
				best=d
				nxt=a
		if nxt==id:return id
		id=nxt
	return id

func noise(freq,s,octaves=4):
	var f=FastNoiseLite.new()
	f.seed=world_seed+s
	f.frequency=freq
	f.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	f.fractal_octaves=octaves
	return f

func heap_push(h,key,id):
	h.append(Vector2(key,id))
	var i=h.size()-1
	while i>0:
		var up=(i-1)/2
		if h[up].x<=h[i].x:break
		var tmp=h[up]
		h[up]=h[i]
		h[i]=tmp
		i=up

func heap_pop(h):
	var top=h[0]
	var last=h.pop_back()
	if h.size():
		h[0]=last
		var i=0
		while true:
			var l=i*2+1
			var r=l+1
			var m=i
			if l<h.size() and h[l].x<h[m].x:m=l
			if r<h.size() and h[r].x<h[m].x:m=r
			if m==i:break
			var tmp=h[m]
			h[m]=h[i]
			h[i]=tmp
			i=m
	return top

## Map options: land (share of the surface above sea), heat and wet (climate shifts), plates (count).
# Indices follow Rules.CIVS. The same descriptions appear in civilization selection.
const START_BIASES=[
	["River valleys near desert",{"river":4.0,"Desert":1.3}],
	["Open plains below hills",{"Hills":1.2,"Grassland":1.1}],
	["Gold deposits and desert trade routes",{"gold":3.5,"Desert":1.0,"Savannah":.6}],
	["Grassland and grazing herds",{"Grassland":1.8,"game":1.3}],
	["Mountain valleys and hills",{"Mountains":2.1,"Hills":1.0}],
	["Fertile rivers and farmland",{"river":3.0,"soil":2.0,"grain":.8}],
	["Warm coasts and islands",{"coast":4.5,"warm":2.0,"sea":.8}],
	["Cold coasts and forest",{"coast":4.0,"cool":2.5,"Taiga":1.1,"Forest":.55}],
	["Fertile plains and upland pastures",{"soil":2.1,"Grassland":.75,"Hills":.7,"game":.65}],
	["Coastal hills and mountains",{"coast":4.0,"Hills":1.1,"Mountains":1.3}],
	["Lakes and wetlands",{"Lake":3.0,"Wetland":2.1,"warm":.7}],
	["Metal and stone deposits",{"ore":2.0,"river":1.0}],
	["Rainforest and river lowlands",{"Jungle":2.6,"river":1.2,"warm":1.0}]
]

func start_features(i):
	var t=tiles[i]
	var f={"Wetland":float(t.bio in WETLANDS),"river":float(t.river>=0),"soil":t.soil,"warm":t.heat,"cool":1.-t.heat,"sea":0,"coast":0}
	f[t.bio]=1.
	for a in t.adj:
		var n=tiles[a]
		if n.river==i:f.river=1.
		if n.water and n.kind!="Lake":
			f.sea+=1
			f.coast=1
		f[n.bio]=f.get(n.bio,0.)+.7
		if n.kind!=n.bio:f[n.kind]=f.get(n.kind,0.)+.7
		if n.kind=="Lake":f.Lake=1.
		if n.bio in WETLANDS:f.Wetland=1.
		if n.res in ["Stone","Copper","Iron","Gold"]:f.ore=f.get("ore",0)+1
		if n.res=="Gold":f.gold=1.
		if n.res in ["Cattle","Meat"]:f.game=f.get("game",0)+1
		if n.res in ["Wheat","Corn","Rice"]:f.grain=1.
	return f

func start_score(features,civ):
	var weights=START_BIASES[civ][1]
	var result=0.
	for key in weights:result+=weights[key]*features.get(key,0.)
	return result

var opts={}
func generate(s,settings={}):
	polar_cells.clear()
	opts=settings
	tiles.clear()
	starts.clear()
	midpoints.clear()
	plates.clear()
	world_seed=s
	rand.seed=s
	var g=(sqrt(5)+1)/2
	for v in [Vector3(-1,g,0),Vector3(1,g,0),Vector3(-1,-g,0),Vector3(1,-g,0),Vector3(0,-1,g),Vector3(0,1,g),Vector3(0,-1,-g),Vector3(0,1,-g),Vector3(g,0,-1),Vector3(g,0,1),Vector3(-g,0,-1),Vector3(-g,0,1)]: vertex(v)
	for tri in [[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]]:
		face(tri[0],tri[1],tri[2],opts.get("depth",4))
	var n=tiles.size()
	var total=0.
	for t in tiles:
		var u=t.p.cross(Vector3.FORWARD if abs(t.p.y)>.99 else Vector3.UP).normalized()
		var v=t.p.cross(u)
		t.corners.sort_custom(func(a,b):return atan2(a.dot(v),a.dot(u))<atan2(b.dot(v),b.dot(u)))
		total+=t.p.distance_to(tiles[t.adj[0]].p)
	spacing=total/n
	detail=noise(9.,610,3)
	ridges=noise(5.2,352,4)
	var crust=noise(1.6,0)
	var rain_noise=noise(2.9,81)
	# Plates grow outward from random seeds along noisy fronts.
	var count=opts.get("plates",10)+rand.randi()%5
	var front=[]
	for k in count:
		var id=rand.randi()%n
		while tiles[id].plate>=0:id=rand.randi()%n
		var pole=Vector3(rand.randf_range(-1,1),rand.randf_range(-1,1),rand.randf_range(-1,1)).normalized()
		plates.append({"continental":k<ceil(count*.45),"pole":pole,"spin":rand.randf_range(.35,1.)})
		tiles[id].plate=k
		front.append(id)
	while front.size():
		var j=rand.randi()%front.size()
		var id=front[j]
		var open=tiles[id].adj.filter(func(a):return tiles[a].plate<0)
		if open.is_empty():
			front[j]=front.back()
			front.pop_back()
			continue
		var a=open[rand.randi()%open.size()]
		tiles[a].plate=tiles[id].plate
		front.append(a)
	var e=PackedFloat32Array()
	e.resize(n)
	var volcanic=[]
	volcanic.resize(n)
	volcanic.fill(false)
	var boundary=[]
	boundary.resize(n)
	boundary.fill(99)
	for i in n:
		var t=tiles[i]
		var pl=plates[t.plate]
		e[i]=(.15 if pl.continental else -.3)+crust.get_noise_3dv(t.p)*.16
	# Boundary physics: closing speed between neighboring plates decides the landform.
	for i in n:
		var t=tiles[i]
		var pa=plates[t.plate]
		var cross=t.adj.filter(func(x):return tiles[x].plate!=t.plate)
		if cross.is_empty():continue
		boundary[i]=0
		var reach=rings(i,4)
		var share=max(1.,cross.size()*.75)
		for a in cross:
			var q=tiles[a]
			var pb=plates[q.plate]
			var dir=(q.p-t.p).normalized()
			var rel=(pa.pole.cross(t.p)*pa.spin-pb.pole.cross(q.p)*pb.spin).dot(dir)
			var st=clamp(abs(rel)/1.1,.15,1.)
			for id in reach:
				var d=float(reach[id])
				if tiles[id].plate!=t.plate:continue
				var add=0.
				if rel>0:
					if pa.continental and pb.continental:add=.42*st*exp(-d*d/5.)
					elif pa.continental:
						add=.34*st*exp(-d*d/2.6)
						if d<=1 and st>.3:volcanic[id]=true
					elif pb.continental:add=-.3*st*exp(-d*d/.6)
					elif t.plate>q.plate:
						add=.36*st*exp(-d*d/1.1)
						if d<=1:volcanic[id]=true
					else:add=-.26*st*exp(-d*d/.7)
				else:
					if pa.continental and pb.continental:add=-.16*st*exp(-d*d/.9)
					elif not pa.continental and not pb.continental:add=.13*st*exp(-d*d/1.4)
				e[id]+=add/share
	# Distance from the nearest boundary marks quiet continental shields.
	var dist_front=[]
	for i in n:if boundary[i]==0:dist_front.append(i)
	var depth=0
	while dist_front.size():
		depth+=1
		var nxt=[]
		for i in dist_front:
			for a in tiles[i].adj:
				if boundary[a]>depth:
					boundary[a]=depth
					nxt.append(a)
		dist_front=nxt
	# Hotspots punch volcanic islands and highlands through plate interiors.
	for k in 2+rand.randi()%3:
		var id=rand.randi()%n
		for j in patch(id,1):
			e[j]+=.32 if j==id else .12
		volcanic[id]=true
	# Folded belts at three wavelengths break up the broad plate uplift.
	var warp=noise(2.6,901,3)
	var fold_noise=noise(4.4,902,3)
	var spur=noise(8.1,903,2)
	var belts=PackedFloat32Array()
	belts.resize(n)
	for i in n:
		var p=tiles[i].p
		var offset=Vector3(warp.get_noise_3dv(p),warp.get_noise_3dv(p+Vector3.UP),warp.get_noise_3dv(p+Vector3.BACK))*.115
		var fold=absf(fold_noise.get_noise_3dv(p+offset))
		var rib=absf(spur.get_noise_3dv(p-offset))
		belts[i]=(.68*exp(-fold*fold*38.)+.32*exp(-rib*rib*65.))-.45
		e[i]+=detail.get_noise_3dv(p)*.085+belts[i]*.148
	# Thermal erosion relaxes slopes that are too steep to stand.
	for step in 3:
		var moved=e.duplicate()
		for i in n:
			for a in tiles[i].adj:
				var diff=e[i]-e[a]
				if diff>.16:
					moved[i]-=(diff-.16)*.12
					moved[a]+=(diff-.16)*.12
		e=moved
	# Sea level is set by the land share, except on the real Earth.
	var terra_map=opts.get("type","")=="terra"
	if terra_map:
		terra(e,volcanic,boundary)
	else:
		for i in n:
			e[i]=e[i]*.78+.125*tanh(e[i]*2.)+.08*belts[i]
		var sorted=e.duplicate()
		sorted.sort()
		var sea=sorted[int(n*(1.-opts.get("land",LAND_SHARE)))]
		for i in n:e[i]-=sea
		# Chains on submerged ridges, separated by shallow saddles.
		if opts.get("type","earth")=="earth":
			var chains=0
			for i in n:
				if chains>=maxi(2,n/850):break
				if e[i]>-.075 or e[i]<-.31 or absf(tiles[i].p.y)>.83:continue
				if not tiles[i].adj.all(func(j):return e[j]<-.035):continue
				if belts[i]<.18 or absi(hash([i,s]))%7!=0:continue
				var axis=tiles[i].p.cross(Vector3(.31,.82,.22)).normalized()
				var at=i
				for step in 5:
					e[at]=(.092 if step==0 else .033+.024*sin(at)) if step%2==0 else -.044
					var next=-1
					var best=.47
					for j in tiles[at].adj:
						var d=axis.dot((tiles[j].p-tiles[at].p).normalized())
						if d>best and e[j]<-.054:
							best=d
							next=j
					if next<0:break
					at=next
				chains+=1
	# Small enclosed seas fill in: a basin of a few ocean tiles cut off from the open ocean
	# becomes low land, so continents are not pocked with inland seas.
	if not terra_map:
		var comp=PackedInt32Array()
		comp.resize(n)
		comp.fill(-1)
		var limit=maxi(10,int(n*.004))
		for i in n:
			if e[i]>=0. or comp[i]>=0:continue
			var members=[i]
			comp[i]=i
			var k=0
			while k<members.size():
				for a in tiles[members[k]].adj:
					if e[a]<0. and comp[a]<0:
						comp[a]=i
						members.append(a)
				k+=1
			if members.size()<limit:
				for m in members:e[m]=.012+.012*absf(sin(float(m)*1.7))
	# Temperature: latitude, altitude lapse and coastal currents.
	for i in n:
		var t=tiles[i]
		var alat=abs(asin(clamp(t.p.y,-1.,1.)))/(PI*.5)
		t.heat=1.05-1.12*pow(alat,1.35)-max(0.,e[i])*.62+opts.get("heat",0.)
		if not terra_map:t.heat+=.087*warp.get_noise_3dv(t.p*1.45)
		t.water=e[i]<0
		if terra_map and lakes.has(i) and t.water:
			t.kind="Lake"
			var shore_e=t.adj.filter(func(a):return e[a]>0).map(func(a):return e[a])
			t.level=max(.01,(shore_e.reduce(func(x,y):return x+y,0.)/shore_e.size()-.01) if shore_e else .01)
	for i in n:
		var t=tiles[i]
		if t.water:continue
		var alat=abs(asin(clamp(t.p.y,-1.,1.)))/(PI*.5)
		var east=Vector3.UP.cross(t.p).normalized()
		var west_sea=0
		var east_sea=0
		for j in patch(i,2):
			if not tiles[j].water:continue
			var side=(tiles[j].p-t.p).dot(east)
			if side<-.02:west_sea+=1
			elif side>.02:east_sea+=1
		if west_sea>east_sea+1:
			if alat>.14 and alat<.42:t.heat-=.06
			elif alat>.5 and alat<.78:t.heat+=.08
		elif east_sea>west_sea+1 and alat<.45:t.heat+=.03
		t.season=clamp(alat*1.3*(1.-min(1.,(west_sea+east_sea)/10.)),0.,1.)
	# Moisture rides the prevailing wind bands and rains out on rising ground.
	var moist=PackedFloat32Array()
	moist.resize(n)
	var rainfall=PackedFloat32Array()
	rainfall.resize(n)
	var winds=[]
	for i in n:
		var t=tiles[i]
		var alat=abs(asin(clamp(t.p.y,-1.,1.)))/(PI*.5)
		var east=Vector3.UP.cross(t.p).normalized()
		var toward_equator=-t.p.cross(east).normalized()*sign(t.p.y)
		var wind=(-east+toward_equator*.35) if alat<.34 else (east if alat<.67 else -east)
		winds.append(wind.normalized())
		moist[i]=clamp(t.heat,.08,1.) if t.water else 0.
	for step in 9:
		var nxt=moist.duplicate()
		for i in n:
			var t=tiles[i]
			if t.water:continue
			var inc=0.
			var wsum=0.
			var upwind_e=0.
			for a in t.adj:
				var wgt=max(0.,winds[a].dot((t.p-tiles[a].p).normalized()))
				inc+=moist[a]*wgt
				upwind_e+=max(0.,e[a])*wgt
				wsum+=wgt
			if wsum>0:
				inc/=wsum
				upwind_e/=wsum
			var lift=max(0.,e[i]-upwind_e)
			var fall=inc*clamp(.16+lift*3.2,0.,.85)
			nxt[i]=inc-fall
			rainfall[i]=fall
		moist=nxt
	for i in n:
		var t=tiles[i]
		var alat=abs(asin(clamp(t.p.y,-1.,1.)))/(PI*.5)
		var band=.42*exp(-pow(alat/.13,2.))-.26*exp(-pow((alat-.3)/.1,2.))+.14*exp(-pow((alat-.58)/.12,2.))
		t.wet=1. if t.water else clamp(.2+opts.get("wet",0.)+rainfall[i]*2.2+moist[i]*.35+band+rain_noise.get_noise_3dv(t.p)*.245+.082*spur.get_noise_3dv(t.p),0.,1.)
		if terra_map and not t.water and KOPPEN.has(t.get("kg",0)):
			t.wet=clamp(KOPPEN[t.kg][0]+(t.green-.5)*.18,0.,1.)
	# Drainage: priority-flood from the sea fills basins and gives every land cell a route down.
	var filled=PackedFloat32Array()
	filled.resize(n)
	var down=PackedInt32Array()
	down.resize(n)
	down.fill(-1)
	var done=[]
	done.resize(n)
	done.fill(false)
	var heap=[]
	var order=[]
	for i in n:
		if tiles[i].water:
			filled[i]=e[i]
			done[i]=true
			if tiles[i].adj.any(func(a):return not tiles[a].water):heap_push(heap,e[i],i)
	while heap.size():
		var c=int(heap_pop(heap).y)
		for a in tiles[c].adj:
			if done[a]:continue
			done[a]=true
			filled[a]=max(e[a],filled[c]+.001)
			down[a]=c
			order.append(a)
			heap_push(heap,filled[a],a)
	# Deep pits become lakes.
	for i in order:
		var t=tiles[i]
		if not terra_map and filled[i]-e[i]>.075 and t.adj.all(func(a):return not tiles[a].water or tiles[a].kind=="Lake"):
			t.water=true
			t.kind="Lake"
			t.level=filled[i]
	var flow=PackedFloat32Array()
	flow.resize(n)
	for i in n:flow[i]=0. if tiles[i].water else .25+tiles[i].wet
	for k in range(order.size()-1,-1,-1):
		var i=order[k]
		if tiles[i].water and tiles[i].kind!="Lake":continue
		if down[i]>=0:flow[down[i]]+=flow[i]
	var land_flow=[]
	for i in n:if not tiles[i].water:land_flow.append(flow[i])
	land_flow.sort()
	var river_min=max(1.75,land_flow[int(land_flow.size()*.74)] if land_flow.size() else 1.75)
	for i in n:
		var t=tiles[i]
		t.flow=flow[i]
		if not t.water and flow[i]>=river_min and down[i]>=0 and not terra_map:
			t.river=down[i]
			e[i]-=min(.05,.012*log(flow[i]))
	# On the real Earth the great rivers follow their own courses, source to mouth.
	if terra_map:
		for path in EARTH_RIVERS:
			var chain=trace(path)
			for k in chain.size()-1:
				var a=chain[k]
				var b=chain[k+1]
				if tiles[a].water:continue
				if tiles[a].river<0:tiles[a].river=b
				tiles[a].flow=max(tiles[a].flow,3.+k*1.6)
				if tiles[b].water and tiles[b].kind!="Lake":break
	# Landforms and biomes.
	var land_e=[]
	var relief_rank=e.duplicate()
	for i in n:
		if tiles[i].water:continue
		if not terra_map:
			var local=0.
			for a in tiles[i].adj:local+=e[a]
			local/=tiles[i].adj.size()
			relief_rank[i]=minf(.255,e[i]*.54)+.54*(e[i]-local)+.27*belts[i]+.038*int(boundary[i]<2)
		land_e.append(relief_rank[i])
	land_e.sort()
	var peak=land_e[int(land_e.size()*.9)] if land_e.size() else .3
	var hill=land_e[int(land_e.size()*.7)] if land_e.size() else .17
	if terra_map:
		peak=.25
		hill=.1
	var spots=[]
	for i in n:
		var t=tiles[i]
		t.e=e[i]
		t.volcanic=volcanic[i]
		t.fault=boundary[i]
		var coast=t.adj.any(func(a):return tiles[a].water and tiles[a].kind!="Lake")
		var h=t.heat
		var r=rand.randf()
		var relief=0.
		for a in t.adj:relief=max(relief,abs(e[a]-e[i]))
		if t.water:
			var near_land=t.adj.any(func(a):return not tiles[a].water)
			if t.kind=="Lake":
				t.bio="Lake"
				t.level=t.level*.5+.025
				t.base=t.level-.05
			else:
				t.kind="Shallow ocean" if near_land or e[i]>-.09 else "Deep ocean"
				t.bio=t.kind
				t.base=e[i]*.62-(.05 if t.kind=="Shallow ocean" else .1)
				if t.kind=="Shallow ocean":t.base=clampf(t.base,-.095,-.043)
				else:t.base=minf(t.base,-.25)
			t.rug=.012
			if h<.06:t.bio="Sea ice"
			elif t.kind=="Deep ocean" and e[i]<-.44:t.bio="Abyss"
			elif t.kind=="Shallow ocean" and r<.45:t.bio="Coral reef" if h>.79 else ("Kelp forest" if h<.52 else "Seagrass")
			t.res="Fish" if r>(.8 if t.kind=="Shallow ocean" else .9) else ""
			if t.kind=="Shallow ocean" and t.res=="" and rand.randf()<.04:t.res="Oil"
			t.height=t.level if t.kind=="Lake" else 0.0
			continue
		t.kind="Plains"
		if relief_rank[i]>=peak:t.kind="Volcano" if volcanic[i] and r>.6 else "Mountains"
		elif relief_rank[i]>=hill:t.kind="Volcano" if volcanic[i] and r>.9 else "Hills"
		if t.kind in ["Volcano","Mountains"]:
			if t.river>=0 and (t.flow>=river_min*1.35 or terra_map):t.kind="Hills"
			else:t.river=-1
		t.form=""
		if coast:t.form="Coast"
		if t.kind=="Hills" and relief<.07:t.form="Plateau"
		if t.river>=0:
			var around=0.
			for a in t.adj:around+=e[a]
			around/=t.adj.size()
			if tiles[t.river].water and tiles[t.river].kind!="Lake":t.form="Delta"
			elif around-e[i]>.05:t.form="Valley"
			elif t.kind=="Plains" and e[i]<hill*.6:t.form="Floodplain"
		if plates[t.plate].continental==false and boundary[i]>1:t.form=t.form if t.form else "Island"
		var w=t.wet
		# Whittaker-style climate zones from simulated temperature (latitude, altitude lapse,
		# currents) and rainfall (prevailing winds, rain shadows, distance from the sea), tuned
		# so a world's land splits roughly as Earth's does (tests/biomes.gd prints the shares).
		if h<ICE_T:t.bio="Ice"
		elif h<TUNDRA_T:t.bio="Tundra"
		elif h<TAIGA_T:t.bio="Taiga" if w>TAIGA_W else "Grassland"
		elif w<DESERT_W:t.bio="Desert"
		elif h>TROPIC_T:t.bio="Jungle" if w>JUNGLE_W else "Savannah"
		elif w<GRASS_W:t.bio="Grassland"
		else:t.bio="Forest" if w>FOREST_W else "Grassland"
		if terra_map and KOPPEN.has(t.get("kg",0)):
			var kb=KOPPEN[t.kg][1]
			if kb=="Forest/Grassland":kb="Forest" if t.green>=.66 else "Grassland"
			elif kb=="Savannah" and t.green>=.86:kb="Jungle"
			elif kb=="Taiga" and t.green<.35:kb="Tundra" if h<.3 else "Grassland"
			t.bio=kb
			if home_cells.has(i) and t.bio=="Tundra" and abs(t.p.y)<.5:t.bio="Grassland"
			if t.bio=="Ice" and t.kind=="Mountains" and relief<.08:
				t.kind="Hills"
				t.form="Plateau"
		if t.kind=="Plains" and e[i]<.165 and h>.1:
			var lake=t.adj.any(func(a):return tiles[a].kind=="Lake")
			var damp=(lake or t.river>=0 or coast or w>.62)
			if damp and h<.46 and w>.36 and r<.26:t.bio="Bog"
			elif damp and h>.47 and w>.62 and r<.12:t.bio="Swamp"
			elif (lake or t.river>=0 or coast) and w>.4 and r>.91:t.bio="Marsh"
		t.soil=clamp(.25+(.3 if t.river>=0 else 0.)+(.2 if t.form in ["Floodplain","Delta","Valley"] else 0.)+(.15 if volcanic[i] or patch(i,1).any(func(a):return volcanic[a]) else 0.)+(.15 if t.bio in ["Grassland","Steppe","Forest"] else 0.)-(.25 if t.bio in ["Desert","Ice","Tundra"] else 0.),0.,1.)
		var land_h=minf(.03+e[i]*.4+maxf(0.,e[i]-.18)*.6,.5)
		if n>3000:land_h=.03+(land_h-.03)*.72
		t.base=land_h
		t.rug={"Mountains":.2,"Volcano":.08,"Hills":.09,"Plains":.022}[t.kind]
		if t.form=="Plateau":t.rug=.025
		t.res=""
		var options=["Meat","Cattle","Wheat","Corn","Stone"]
		match t.bio:
			"Ice","Tundra":options=["Furs","Furs","Stone","Oil"]
			"Taiga":options=["Wood","Wood","Furs","Meat","Coal"]
			"Forest":options=["Wood","Wood","Furs","Meat","Coal"]
			"Jungle":options=["Wood","Rice","Meat","Corn"]
			"Monsoon forest":options=["Wood","Wood","Rice","Cattle","Meat"]
			"Desert":options=["Stone","Oil","Copper","Gold"]
			"Steppe":options=["Cattle","Meat","Wheat","Oil"]
			"Swamp","Marsh","Bog":options=["Rice","Coal","Clay","Meat"]
		if t.kind!="Plains":
			if boundary[i]<=3:options=["Copper","Tin","Stone","Iron","Gold","Copper"]
			else:options=["Iron","Stone","Uranium","Iron","Coal"]
			if volcanic[i]:options=["Stone","Gold","Copper"]
		elif boundary[i]>5 and plates[t.plate].continental:options+=["Iron","Uranium"]
		if t.river>=0 and h>.44:options=["Wheat","Rice","Cattle","Wood","Clay"]
		if rand.randf()<.48 and t.kind not in ["Mountains","Volcano"]:t.res=options[rand.randi()%options.size()]
		if t.kind=="Plains" and h>.4 and t.bio not in WETLANDS and t.adj.filter(func(a):return not tiles[a].water).size()>=4:spots.append(i)
	for i in n:
		var t=tiles[i]
		if t.kind=="Shallow ocean" and t.heat>.68 and t.bio!="Sea ice":
			var sheltered=0
			var estuary=false
			for a in t.adj:
				var bank=tiles[a]
				if bank.kind=="Plains" and bank.wet>.32:sheltered+=1
				if bank.river==i:estuary=true
			if (estuary or sheltered>=2) and rand.randf()<(.63 if estuary else .25):
				t.bio="Mangroves"
				t.base=maxf(-.048,t.base)
		if t.kind=="Lake":
			t.water=true
			for a in t.adj:
				if not tiles[a].water:tiles[a].base=max(tiles[a].base,t.level+.075)
	var civs=opts.get("start_civs",[])
	var sites={}
	if civs and not opts.has("homes"):
		for i in spots:sites[i]=start_features(i)
	for k in 8:
		var best=-INF
		var id=-1
		if opts.has("homes") and k<opts.homes.size():
			id=home_tile(opts.homes[k])
			if id in starts:
				var ring=rings(id,3)
				var bd=99
				var alt=-1
				for j in ring:
					if not tiles[j].water and tiles[j].kind not in ["Mountains","Volcano"] and j not in starts and ring[j]<bd and ring[j]>=1:
						bd=ring[j]
						alt=j
				id=alt
			if id>=0 and id not in starts:
				starts.append(id)
				spots.erase(id)
				tiles[id].res="Wood"
				continue
			id=-1
		for i in spots:
			var t=tiles[i]
			var score=rand.randf()+(1.28 if t.river>=0 else 0)+(.74 if t.bio in ["Grassland","Savannah","Forest"] else 0)+(.97 if t.adj.any(func(a):return tiles[a].water) else 0)+t.soil*.5
			if k<4 and k<civs.size() and sites.has(i):
				score+=start_score(sites[i],civs[k])
			for x in starts:
				if near(i,x)<(7 if k<4 else 4.5):score-=30
			if score>best:
				best=score
				id=i
		if id<0:
			for i in n:
				if not tiles[i].water and tiles[i].kind=="Plains" and i not in starts:
					id=i
					break
		starts.append(id)
		spots.erase(id)
		tiles[id].res="Wood"
		var m=0
		for a in tiles[id].adj:
			if tiles[a].water or a in starts or tiles[a].kind in ["Volcano","Mountains"]:continue
			if tiles[a].res in ["Gold","Iron","Copper"]:continue
			if m<(3 if tiles[id].river>=0 else 2):tiles[a].res=["Stone","Meat","Wheat"][m]
			m+=1
	if opts.get("type","earth") not in ["earth","terra"]:alien(opts.type)
	else:
		place_naturals(terra_map)
		shape_rivers()
		assign_coasts()
		assign_oases()
	for i in n:
		var t=tiles[i]
		if t.kind in ["Mountains","Volcano"]:t.res=""
		if not t.water:t.height=max(.01,sample(t.p,i)[0])

## Navigation follows an unbroken reach to a lake or sea. A floodplain
## is a bank modifier, independent of vegetation, salinity and river size.
func shape_rivers():
	_arch.clear()
	_course.clear()
	var incoming={}
	var mouths=[]
	for i in tiles.size():
		var t=tiles[i]
		t.outlet=""
		if t.bio in ["Marsh","Bog","Swamp"] and t.kind=="Plains" and not t.has("natural_id"):
			# Closed, saturated basins absorb small tributaries.
			if t.river>=0 and t.flow<7. and not tiles[t.river].water and t.adj.any(func(j):return tiles[j].river==i):t.river=-1
			if t.river<0:
				t.base=.013
				# Divert a small upland brook into a nearby low-lying reed bed.
				if not t.adj.any(func(j):return tiles[j].river==i):
					for j in t.adj:
						var stream=tiles[j]
						if stream.river<0 or stream.flow>=4.8 or stream.base<.036 or stream.has("natural_id"):continue
						if tiles[stream.river].water or stream.kind not in ["Hills","Plains"]:continue
						if tiles[stream.river].bio in WETLANDS:continue
						stream.river=i
						break
		if not t.water and t.adj.all(func(j):return tiles[j].water):
			t.islet=true
			t.base=maxf(.079,t.base)
	# Rivers never run through mountains; each river spans at least two tiles and ends in the
	# sea, a lake, a wetland or a larger river, so no stub or cut-off piece is left on the land.
	for t in tiles:
		if t.kind in ["Mountains","Volcano"] or (t.river>=0 and tiles[t.river].kind in ["Mountains","Volcano"]):t.river=-1
	var pruning=true
	while pruning:
		pruning=false
		var fed=river_feeds()
		for i in tiles.size():
			var t=tiles[i]
			if t.river<0 or t.has("natural_id"):continue
			var q=tiles[t.river]
			var dead=not q.water and q.river<0 and q.bio not in ["Bog","Swamp","Marsh"]
			# Every headwater branch, tributaries included, runs at least two cells before it
			# meets the sea, a lake, a wetland or another river.
			var lone=not fed.has(i) and branch_length(i,fed,false)<2
			if lone and not dead and i in starts and lengthen_branch(i):
				pruning=true
				continue
			if dead or lone:
				t.river=-1
				pruning=true
	for i in tiles.size():
		var t=tiles[i]
		t.navigable=false
		t.floodplain=false
		t.canyon=false
		t.falls=false
		if t.kind in ["Mountains","Volcano"] or (t.river>=0 and tiles[t.river].kind in ["Mountains","Volcano"]):t.river=-1
		if t.river<0:
			if t.form in ["Floodplain","Delta","Valley"]:t.form=""
			continue
		var q=tiles[t.river]
		if not incoming.has(t.river):incoming[t.river]=[]
		incoming[t.river].append(i)
		t.floodplain=t.kind=="Plains" and (t.form in ["Delta","Floodplain"] or (t.flow>=4. and t.e<.14))
		if t.floodplain:t.soil=maxf(t.soil,.84)
		if t.kind=="Hills":
			if t.form in ["Delta","Floodplain"]:t.form="Valley"
			# Gorges only cut through hills: dry uplands, or big rivers forcing a way through.
			t.canyon=(t.kind=="Hills" and (t.bio in ["Steppe","Desert"] or t.flow>=6.)) or t.get("natural_id",-1)==7
			t.falls=not t.canyon and (t.bio in ["Taiga","Forest","Jungle","Monsoon forest","Swamp"] or t.get("natural_id",-1)==1)
			if t.falls:t.base=maxf(t.base,maxf(.0,q.base)+.087)
			if t.canyon:t.base=maxf(.158,t.base)
		if q.water:
			if q.kind=="Lake":t.outlet="Lake"
			elif q.bio=="Estuary" or (q.kind=="Shallow ocean" and q.bio!="Sea ice" and q.get("natural_id",-1)<=0 and absi(hash([t.river,world_seed,91]))%3==0):
				q.bio="Estuary"
				q.base=-.059
				t.outlet="Estuary"
			else:t.outlet="Delta"
			if t.kind=="Plains":
				t.form=t.outlet
				if t.flow>=6. and t.heat>.11:mouths.append(i)
		elif q.river<0 and q.bio in ["Bog","Swamp","Marsh"]:t.outlet="Wetland"
	mouths.sort_custom(func(a,b):return tiles[a].flow>tiles[b].flow)
	var selected=[]
	for i in mouths:
		if selected.size()>=clampi(roundi(tiles.size()/740.),2,5):break
		if selected.any(func(j):return near(i,j)<3.):continue
		selected.append(i)
	mouths=selected
	var idx=0
	while idx<mouths.size():
		var i=mouths[idx]
		idx+=1
		var t=tiles[i]
		if t.navigable:continue
		t.navigable=true
		for a in incoming.get(i,[]):
			var u=tiles[a]
			if u.kind=="Plains" and u.flow>=5.5 and u.heat>.11:mouths.append(a)
	# Every navigable branch, from its first navigable cell to the sea or to a junction with
	# another navigable branch, is longer than two tiles.
	var trimming=true
	while trimming:
		trimming=false
		var nav_fed={}
		for i in tiles.size():
			var t=tiles[i]
			if t.navigable and t.river>=0 and tiles[t.river].get("navigable",false):nav_fed[t.river]=nav_fed.get(t.river,0)+1
		for i in tiles.size():
			if not tiles[i].navigable or nav_fed.has(i):continue
			var run=navigable_branch(i,nav_fed)
			if run.size()<=2:
				for j in run:tiles[j].navigable=false
				trimming=true
	# A navigable run is always longer than two tiles.
	var seen={}
	for i in tiles.size():
		if not tiles[i].navigable or seen.has(i):continue
		var run=[i]
		seen[i]=true
		var k=0
		while k<run.size():
			var j=run[k]
			k+=1
			var links=incoming.get(j,[]).duplicate()
			if tiles[j].river>=0:links.append(tiles[j].river)
			for n in links:
				if tiles[n].get("navigable",false) and not seen.has(n):
					seen[n]=true
					run.append(n)
		if run.size()<=2:
			for j in run:tiles[j].navigable=false
	for t in tiles:
		if t.river<0:continue
		t.width=(.134 if t.navigable else .041)+.012*log(maxf(1.,t.flow))
		if t.get("natural_id",-1)==1:t.width=maxf(t.width,.152)
		if t.get("falls",false):t.width=maxf(t.width,.078)
	_course.clear()

	for i in incoming:
		var q=tiles[i]
		var join=q.get("width",0.)
		for j in incoming[i]:join=maxf(join,tiles[j].width)
		q.join_width=join

func waterway(i):
	return tiles[i].water or tiles[i].get("navigable",false)

func sailing_link(a,b):
	var u=tiles[a]
	var v=tiles[b]
	return (u.water and v.water) or (waterway(a) and waterway(b) and (u.river==b or v.river==a))

func channel_floor(t):
	if t.water:return t.level if t.kind=="Lake" else .0
	var cut=.115 if t.get("canyon",false) else (.05 if t.get("navigable",false) else .026)
	# Lowland rivers lie almost level with the plain, in a shallow bed.
	if t.kind=="Plains" and not t.get("canyon",false):cut=.044 if t.get("navigable",false) else .01
	return maxf(.009,t.base-cut)

func river_height(t,q,f):
	var a=channel_floor(t)
	var b=channel_floor(q)
	if t.get("falls",false) and a>b:
		f=.22*f+.78*smoothstep(.43,.54,f)
	return lerpf(a,b,f)

## Fixed per-vent cycles and disaster overrides are reproducible after a reload.
func vent_state(i,turn):
	var t=tiles[i]
	if t.kind!="Volcano":return 0
	if t.get("erupted",-100)==turn:return 2
	if turn-t.get("erupted",-100)<4:return 1
	var phase=posmod(turn+absi(hash([world_seed,i,"vent"])),35+i%21)
	return 1 if phase<7 else 0

## Footprint, real name, Earth coordinates, city food, industry and culture.
const NATURALS=[
	[1,"Polar Auroras",69.6,18.9,0,0,5],
	[2,"Victoria Falls",-17.9,25.85,2,1,3],
	[4,"Great Barrier Reef",-18.3,147.7,3,0,2],
	[1,"Mount Everest",27.99,86.93,0,3,3],
	[1,"Mount Kilimanjaro",-3.07,37.35,1,2,3],
	[2,"Salar de Uyuni",-20.13,-67.49,0,2,3],
	[3,"Redwood National Park",41.2,-124.0,2,2,2],
	[3,"Grand Canyon",36.1,-112.1,0,2,4]]
var naturals=[]
const ICE_T=.05
const TUNDRA_T=.25
const TAIGA_T=.46
const TAIGA_W=.22
const DESERT_W=.25
const TROPIC_T=.81
const JUNGLE_W=.7
const GRASS_W=.34
const FOREST_W=.46

func natural_fits(k,t):
	match k:
		0:return abs(t.p.y)>.84
		1:
			# A real falls: a sizeable river dropping onto more river, well away from any coast or lake.
			if t.water or t.river<0 or t.flow<3.:return false
			var q=tiles[t.river]
			if q.water or q.river<0 or tiles[q.river].water:return false
			return not t.adj.any(func(a):return tiles[a].water) and not q.adj.any(func(a):return tiles[a].water)
		2:return t.bio=="Coral reef"
		3:return t.kind=="Mountains"
		4:return t.kind in ["Volcano","Mountains"] and abs(t.p.y)<.49
		5:return t.bio=="Desert" and t.kind=="Plains"
		6:return t.bio in ["Forest","Taiga"]
		7:return t.kind=="Hills" and t.bio in ["Desert","Steppe","Savannah"]
	return false

func footprint(k,center,taken):
	var area=[center]
	while area.size()<NATURALS[k][0]:
		var best=-1
		var score=-INF
		for j in area:
			for n in tiles[j].adj:
				if n in area or n in taken:continue
				var t=tiles[n]
				if k==2 and (not t.water or t.kind=="Lake" or t.bio in ["Sea ice","Mangroves"]):continue
				if k not in [0,2] and (t.water or t.kind in ["Volcano","Mountains"]):continue
				var v=4.*int(natural_fits(k,t))+near(center,n)+int(t.bio==tiles[center].bio)
				if v>score:
					best=n
					score=v
		if best<0:return []
		area.append(best)
	return area

func place_naturals(earth):
	naturals.clear()
	var taken={}
	for j in starts:
		taken[j]=true
		if not earth:
			for a in tiles[j].adj:taken[a]=true
	for k in NATURALS.size():
		var e=NATURALS[k]
		var target=from_latlon(e[2],e[3])
		var best=-INF
		var area=[]
		for i in tiles.size():
			var t=tiles[i]
			if i in taken:continue
			if k==2 and (not t.water or t.kind=="Lake" or t.bio in ["Sea ice","Mangroves"]):continue
			if k not in [0,2] and t.water:continue
			if k in [3,4] and (t.river>=0 or t.adj.any(func(a):return tiles[a].river==i)):continue
			if k in [1,5,6,7] and t.kind in ["Mountains","Volcano"]:continue
			if k==1 and not natural_fits(k,t):continue
			var score=rand.randf()+5.*int(natural_fits(k,t))
			if k==3:score+=t.base*4.
			if k==1 and t.river>=0:score+=1.
			if k==2:score+=t.heat+int(t.kind=="Shallow ocean")
			if k==0:score=-absf(t.p.y-.917)+.001*score
			elif earth:score=-target.angle_to(t.p)+.018*int(natural_fits(k,t))+4.*int(k in [1,7] and t.river>=0)
			elif k in [1,7] and t.river>=0:score+=7.
			else:
				for other in naturals:score-=3.*max(0.,1.-t.p.angle_to(tiles[other].p)/.6)
			if score<=best:continue
			var group=footprint(k,i,taken)
			if group:
				best=score
				area=group
		if area.is_empty():continue
		naturals.append(area[0])
		for id in area:
			var tile=tiles[id]
			tile.natural=e[1]
			tile.natural_id=k
			tile.wonder_center=area[0]
			taken[id]=true
			if k==2:
				tile.kind="Shallow ocean"
				tile.bio="Coral reef"
				tile.base=-.054
			if k==5:
				tile.bio="Desert"
				tile.rug=.003
			if k==6:tile.bio="Forest"
			if k==7:
				tile.kind="Hills"
				tile.bio="Desert"
				tile.base=maxf(.165,tile.base)
				tile.rug=.081
			if k==1 and id==area[0] and tile.river>=0:
				tile.kind="Hills"
				if tile.bio in WETLANDS or tile.bio in ["Desert","Steppe"]:tile.bio="Savannah"
				tile.base=maxf(tile.base,tiles[tile.river].base+.145)
			if k in [3,4]:
				tile.kind="Mountains"
				tile.rug=.18
				tile.base=maxf(.29,tile.base)
				tile.res=""

	polar_bands()

# One discovery shared by both circles. Never displace a terrestrial landmark.
var polar_cells=[]
func polar_bands():
	polar_cells.clear()
	var origin=-1
	for j in naturals:
		if tiles[j].get("natural_id",-1)==0:origin=j
	if origin<0:return
	var limit=sin(deg_to_rad(66.55))
	for j in tiles.size():
		var t=tiles[j]
		if t.get("natural_id",-1)>0:continue
		var low=false
		var high=false
		for pt in t.corners:
			if absf(pt.y)<limit:low=true
			else:high=true
		if (low and high) or j==origin:
			t.natural_id=0
			t.natural=NATURALS[0][1]
			t.wonder_center=origin
			polar_cells.append(j)
		elif t.get("natural_id",-1)==0:
			for field in ["natural","natural_id","wonder_center"]:t.erase(field)

## Real Earth relief from art/earth.png (see tools/earth.py): land share, elevation, geology.
## Koppen-Geiger zone: [wetness, biome]. "Forest/Grassland" picks by satellite forest cover.
const KOPPEN={1:[.95,"Jungle"],2:[.86,"Jungle"],3:[.55,"Savannah"],4:[.55,"Savannah"],5:[.27,"Grassland"],6:[.25,"Grassland"],7:[.05,"Desert"],8:[.08,"Desert"],
9:[.7,"Forest/Grassland"],10:[.72,"Forest/Grassland"],11:[.75,"Forest"],12:[.4,"Grassland"],13:[.48,"Forest/Grassland"],14:[.48,"Forest/Grassland"],
15:[.62,"Forest/Grassland"],16:[.6,"Forest/Grassland"],17:[.58,"Forest/Grassland"],18:[.58,"Forest/Grassland"],19:[.6,"Forest/Grassland"],
20:[.55,"Taiga"],21:[.5,"Taiga"],22:[.36,"Grassland"],23:[.4,"Forest/Grassland"],24:[.45,"Taiga"],25:[.42,"Taiga"],26:[.55,"Forest/Grassland"],
27:[.55,"Forest/Grassland"],28:[.5,"Taiga"],29:[.46,"Taiga"],30:[.2,"Ice"],31:[.34,"Tundra"]}
## Lakes that must show even where they are smaller than a cell.
const EARTH_LAKES=[[-1.,33.],[-6.5,29.7],[-12.,34.5],[47.7,-87.5],[44.,-87.],[44.8,-82.4],[42.2,-81.2],[43.7,-77.9],[53.5,108.],[66.,-121.],
[61.5,-114.],[52.5,-97.8],[61.,31.5],[-15.9,-69.3],[13.2,14.2],[46.5,74.5],[45.,59.5],[11.6,-85.4],[42.,50.5],[39.,51.5],[45.5,49.5],[38.,-112.5],[46.5,17.7],[6.5,-1.5]]
## Water passages from one sea to the next (later entries win where they cross).
const EARTH_SEAWAYS=[
[[36.,-7.5],[35.95,-5.5],[36.2,-3.5]],
[[39.6,25.6],[40.2,26.4],[40.7,27.8],[41.2,29.],[41.8,29.6]],
[[28.,33.5],[24.,36.5],[20.,38.6],[16.,41.],[13.4,42.9],[12.6,43.4],[12.,44.6]],
[[29.4,48.7],[27.,51.],[26.3,54.],[26.4,56.4],[25.,57.8]],
[[6.5,96.5],[4.6,98.9],[2.9,100.8],[1.6,102.6],[1.15,103.9],[2.2,105.6]],
[[49.5,-4.8],[50.3,-1.],[51.,1.5],[52.5,3.]],
[[57.4,11.],[56.,12.6],[55.,13.]],
[[64.,-170.],[65.8,-168.8],[67.,-168.5]],
[[22.5,117.5],[24.,118.8],[25.5,119.8]],
[[33.5,127.5],[34.6,129.],[36.,130.5]],
[[-9.8,139.5],[-10.,142.2],[-10.2,143.8]],
[[-39.6,143.5],[-39.6,146.],[-39.4,148.5]],
[[31.5,-114.6],[28.,-112.],[24.,-109.3]],
[[45.5,13.],[43.,15.5],[40.5,18.8]],
[[60.5,-64.5],[62.,-70.],[63.,-77.]]]
## Land bridges between continents and peninsulas that must stay joined.
const EARTH_ISTHMUSES=[
[[30.,31.2],[30.4,32.5],[30.6,34.]],
[[17.,-94.5],[14.5,-89.],[12.5,-86.],[10.,-84.],[9.,-79.7],[7.8,-77.4],[6.5,-75.5]],
[[13.,99.3],[10.,98.9],[7.,100.3],[5.5,101.]],
[[32.5,-116.],[28.,-113.5],[24.,-110.6]],
[[45.5,9.5],[43.,12.],[41.,15.],[38.6,16.2]],
[[56.5,9.2],[55.,9.]],
[[38.5,126.5],[36.5,127.5],[35.,127.]]]
## Islands that should survive at any map size.
const EARTH_ISLANDS=[[7.8,80.7],[23.7,121.],[19.2,109.7],[21.8,-79.],[22.4,-83.2],[19.,-71.],[18.1,-77.3],[18.2,-66.5],[37.5,14.2],[40.1,9.],[42.1,9.1],[35.2,24.9],
[35.,33.2],[64.9,-18.5],[53.2,-8.],[-19.,46.7],[-42.,146.6],[-38.5,176.],[-43.5,170.5],[19.6,-155.5],[21.4,-157.9],[28.3,-16.5],[38.5,-28.],[-17.8,178.],
[-17.6,-149.4],[-27.1,-109.4],[26.5,128.],[-8.4,115.2],[-9.2,125.],[12.5,54.],[-51.7,-59.5],[-0.6,-90.5],[78.5,17.],[35.9,14.4],[39.6,2.9],[-20.2,57.5],[-13.8,-172.],[-21.2,-175.2],[13.4,144.8]]
## Great rivers, source to mouth.
const EARTH_RIVERS=[
[[-2.,30.],[-1.,33.],[2.,32.5],[4.,31.6],[9.5,31.],[12.,32.5],[15.6,32.5],[18.,33.9],[19.8,33.],[22.,31.5],[24.1,32.9],[27.,31.2],[30.,31.2],[31.5,31.]],
[[-15.,-71.5],[-10.,-74.],[-4.5,-73.6],[-3.2,-68.],[-3.1,-60.],[-2.5,-55.],[-1.5,-52.],[-.3,-50.]],
[[-11.,27.],[-6.,26.5],[0.,25.2],[2.1,22.5],[1.,17.5],[-2.,16.2],[-4.3,15.3],[-6.,12.3]],
[[10.,-10.5],[13.,-7.5],[16.3,-3.],[16.,0.5],[13.5,2.1],[11.,4.],[7.8,6.7],[5.3,6.4]],
[[47.2,-95.2],[44.9,-93.1],[41.5,-90.6],[38.7,-90.2],[37.,-89.2],[35.1,-90.1],[32.3,-90.9],[30.4,-91.2],[29.,-89.3]],
[[45.,-111.5],[47.5,-111.2],[47.6,-106.],[46.8,-100.8],[44.4,-100.3],[41.3,-96.],[39.1,-94.6],[38.8,-90.2]],
[[33.,91.],[32.5,97.5],[27.,100.],[28.8,104.6],[29.6,106.5],[30.8,111.3],[30.6,114.3],[31.2,118.5],[31.4,121.8]],
[[35.,96.],[36.,103.8],[40.8,107.],[40.5,111.],[37.,110.5],[34.6,110.3],[34.8,114.],[36.7,117.],[37.8,119.]],
[[33.,94.],[30.,97.5],[24.,99.8],[20.3,100.1],[18.,102.6],[15.,105.8],[11.6,104.9],[10.,106.5]],
[[30.9,79.],[29.9,78.1],[27.,80.],[25.4,82.],[25.6,85.1],[25.,87.8],[23.,90.],[22.,90.6]],
[[31.,81.5],[34.,77.6],[35.5,75.],[33.,72.],[30.5,71.],[28.,69.],[25.4,68.4],[24.,67.5]],
[[29.4,84.],[29.3,90.],[29.3,94.5],[28.,95.3],[26.2,91.7],[25.3,89.7],[23.5,90.]],
[[39.,40.],[37.4,42.6],[35.,43.5],[33.3,44.4],[31.,47.4],[30.,48.5]],
[[39.5,38.5],[36.8,38.],[35.,40.4],[33.3,43.],[31.,46.],[31.,47.4]],
[[48.,8.2],[48.4,10.],[48.2,16.4],[47.5,19.],[45.3,19.],[44.8,20.5],[44.6,22.6],[43.7,24.5],[44.1,27.],[45.2,28.5],[45.2,29.6]],
[[57.,33.],[57.6,39.9],[56.3,44.],[55.8,49.1],[53.2,50.2],[48.7,44.5],[46.4,48.],[45.8,47.9]],
[[46.6,8.6],[47.6,9.7],[47.6,7.6],[49.,8.4],[50.,8.3],[51.8,6.1],[51.9,4.]],
[[50.,87.],[53.3,83.8],[58.,82.],[61.,69.],[66.5,66.5],[67.5,72.5]],
[[50.5,95.],[53.7,91.4],[56.,92.9],[58.4,92.2],[61.5,90.],[67.5,86.5],[72.,82.5]],
[[54.,108.],[57.,108.],[60.,114.],[61.2,121.],[62.,129.7],[66.,123.5],[70.,127.],[72.4,126.5]],
[[53.,121.5],[50.3,127.5],[48.,132.5],[48.5,135.1],[50.6,137.],[53.,140.5]],
[[61.,-117.5],[62.,-121.],[65.3,-126.8],[68.,-133.8],[69.2,-135.]],
[[60.7,-135.],[63.,-139.],[66.6,-145.],[65.,-152.],[62.5,-160.],[62.6,-164.5]],
[[43.5,-79.],[45.5,-73.6],[46.8,-71.2],[48.5,-68.5],[49.5,-65.]],
[[-21.,-48.],[-23.,-53.7],[-27.,-55.9],[-27.5,-58.8],[-31.6,-60.7],[-33.9,-59.],[-34.5,-58.]],
[[3.5,-66.],[4.,-67.6],[7.,-66.5],[8.,-63.5],[8.4,-61.5],[8.6,-60.5]],
[[-11.5,24.],[-15.,22.7],[-17.9,25.9],[-16.,29.],[-15.6,30.4],[-16.5,33.],[-18.,35.4],[-18.8,36.3]],
[[-36.,148.],[-35.,144.],[-34.2,140.5],[-35.5,139.3]],
[[50.,-116.],[52.,-118.],[49.,-118.],[46.2,-119.2],[45.7,-121.5],[46.2,-124.]],
[[40.,-106.],[38.3,-109.5],[36.,-111.8],[36.1,-114.5],[34.,-114.5],[32.7,-114.6],[31.8,-115.]],
[[37.8,-107.],[35.,-106.6],[32.,-106.5],[29.5,-104.4],[29.,-101.],[26.,-98.],[25.9,-97.2]],
[[34.,-84.],[32.,-84.8],[30.4,-84.9],[29.7,-85.]]]

var earth_img:Image
func earth_at(lat,lon):
	if earth_img==null:
		var tex=load("res://art/earth.png")
		earth_img=tex.get_image() if tex else null
		if earth_img and earth_img.is_compressed():earth_img.decompress()
	if earth_img==null:return Color(0,.5,0)
	var x=int(fposmod((lon+180.)/360.*720.,720.))
	var y=clampi(int((90.-lat)/180.*360.),0,359)
	return earth_img.get_pixel(x,y)

var climate_img:Image
func climate_at(lat,lon):
	if climate_img==null:
		var tex=load("res://art/earth_climate.png")
		climate_img=tex.get_image() if tex else null
		if climate_img and climate_img.is_compressed():climate_img.decompress()
	if climate_img==null:return Color(0,0,0)
	return climate_img.get_pixel(int(fposmod((lon+180.)/360.*720.,720.)),clampi(int((90.-lat)/180.*360.),0,359))

## Walk the grid toward the cell nearest v, starting from a nearby cell. Much faster than nearest().
func nearest_from(v,start):
	var id=start
	while true:
		var best=tiles[id].p.dot(v)
		var nxt=id
		for a in tiles[id].adj:
			var d=tiles[a].p.dot(v)
			if d>best:
				best=d
				nxt=a
		if nxt==id:return id
		id=nxt

## Cells under a lat/lon polyline, in order, one sample per third of a cell.
func trace(points):
	var out=[]
	var id=nearest(from_latlon(points[0][0],points[0][1]))
	for k in points.size()-1:
		var a=from_latlon(points[k][0],points[k][1])
		var b=from_latlon(points[k+1][0],points[k+1][1])
		var steps=maxi(2,int(a.angle_to(b)/(spacing*.3)))
		for j in steps+1:
			id=nearest_from(a.slerp(b,float(j)/steps),id)
			if out.is_empty() or out.back()!=id:out.append(id)
	return out

func latlon(v):
	return [rad_to_deg(asin(clamp(v.y,-1.,1.))),rad_to_deg(atan2(v.x,v.z))]

func from_latlon(lat,lon):
	var a=deg_to_rad(lat)
	var o=deg_to_rad(lon)
	return Vector3(cos(a)*sin(o),sin(a),cos(a)*cos(o))

var lakes={}
var home_cells={}
func terra(e,volcanic,boundary):
	lakes.clear()
	var homes={}
	home_cells=homes
	for h in opts.get("homes",[]):homes[nearest(from_latlon(h[0],h[1]))]=true
	for i in tiles.size():
		var t=tiles[i]
		var land=0.
		var elev=0.
		var geo=0
		var lake=0.
		var green=0.
		var zones={}
		var u=t.p.cross(Vector3.UP if abs(t.p.y)<.99 else Vector3.RIGHT).normalized()
		var w=t.p.cross(u)
		var pts=[t.p]
		for k in 6:
			var a=TAU*k/6.
			pts.append((t.p+(u*cos(a)+w*sin(a))*spacing*.38).normalized())
		for q in pts:
			var ll=latlon(q)
			var c=earth_at(ll[0],ll[1])
			land+=c.r
			elev+=c.g*2.-1.
			geo|=int(round(c.b*255./30.))
			var cl=climate_at(ll[0],ll[1])
			var z=int(round(cl.r*255./7.))
			if z>=1 and z<=31:zones[z]=zones.get(z,0)+1
			lake+=cl.g
			green+=cl.b
		land/=pts.size()
		elev/=pts.size()
		lake/=pts.size()
		var top=0
		for z in zones:if top==0 or zones[z]>zones[top]:top=z
		if top==0 and asin(t.p.y)<-1.:top=30
		t.kg=top
		t.green=green/pts.size()
		if land>=.45 and elev<.02:elev=.03
		if land<.45 and elev>=0.:elev=-.03
		if land<.45 and lake>=.3 and lake>=land*.6:
			lakes[i]=true
			elev=-.03
		if homes.has(i) and elev<.03:elev=.06
		e[i]=elev+detail.get_noise_3dv(t.p)*.015
		volcanic[i]=geo&1!=0
		boundary[i]=1 if geo&2 else 6
	# Hand fixes that the cell grid would otherwise lose: named lakes, sea passages, land bridges, islands.
	for q in EARTH_LAKES:
		var id=nearest(from_latlon(q[0],q[1]))
		if homes.has(id):continue
		lakes[id]=true
		e[id]=min(e[id],-.03)
	var opened={}
	for path in EARTH_SEAWAYS:
		for id in trace(path):
			if homes.has(id):continue
			e[id]=min(e[id],-.05)
			lakes.erase(id)
			opened[id]=true
	for path in EARTH_ISTHMUSES:
		for id in trace(path):
			e[id]=max(e[id],.04)
			lakes.erase(id)
	# The busiest straits stay open even where a land bridge crowds them.
	for k in [0,1,4]:
		for id in trace(EARTH_SEAWAYS[k]):
			if homes.has(id):continue
			e[id]=min(e[id],-.05)
			opened[id]=true
	for q in EARTH_ISLANDS:
		var id=nearest(from_latlon(q[0],q[1]))
		if opened.has(id) or lakes.has(id):continue
		e[id]=max(e[id],.035)

func home_tile(h):
	var id=nearest(from_latlon(h[0],h[1]))
	if not tiles[id].water and tiles[id].kind not in ["Mountains","Volcano"]:return id
	var dist=rings(id,3)
	var best=id
	var bd=99
	for j in dist:
		if not tiles[j].water and tiles[j].kind not in ["Mountains","Volcano"] and dist[j]<bd:
			bd=dist[j]
			best=j
	return best

func alien(kind):
	var bands=ALIEN.get(kind,ALIEN.moon)
	var by_e=range(tiles.size())
	by_e.sort_custom(func(a,b):return tiles[a].e<tiles[b].e)
	for k in by_e.size():
		var t=tiles[by_e[k]]
		t.bio=bands[mini(2,k*3/by_e.size())]
		t.res=""
		t.improvement=""
		t.form=""
		t.soil=0.
		if kind=="rust" and abs(t.p.y)>.88:t.bio="Ice sheet"
		t.heat=(.05 if kind=="ice" else (t.heat if kind=="rust" else .6))
		if kind=="ember":t.heat=1.
	if kind in ["moon","rust","ice"]:
		for c in 26+rand.randi()%20:
			var id=rand.randi()%tiles.size()
			var radius=rand.randi_range(0,2)
			var depth=rand.randf_range(.05,.14)
			var reach=rings(id,radius+1)
			for j in reach:
				if reach[j]<=radius:tiles[j].base-=depth*(1.-.3*reach[j])
				else:tiles[j].base+=depth*.45
	var level=opts.get("terra",0)
	if level>0:
		for k in by_e.size():
			var f=float(k)/by_e.size()
			var t=tiles[by_e[k]]
			if f<.12*level:t.bio="Forest" if level>=3 and f<.12 else ("Grassland" if level>=2 and f<.2 else "Tundra")
			if f<.3*level:t.heat=max(t.heat,.3+.1*level)
	for t in tiles:t.rug=max(t.rug,.03)

## Rebuild derived values after tiles come back from a save.
func restore():
	_arch.clear()
	_course.clear()
	naturals.clear()
	for i in tiles.size():
		if tiles[i].has("natural") and tiles[i].get("wonder_center",i)==i:naturals.append(i)
	polar_bands()
	# Steppe was merged into grassland (v0.10.3); older saves convert on load.
	for t in tiles:
		if t.bio=="Steppe":t.bio="Grassland"
		if t.bio=="Monsoon forest":t.bio="Jungle"
	assign_coasts()
	var total=0.
	for t in tiles:total+=t.p.distance_to(tiles[t.adj[0]].p)
	spacing=total/max(1,tiles.size())
	detail=noise(9.,610,3)
	ridges=noise(5.2,352,4)

func color(t):
	match t.get("natural_id",-1):
		2:return Color("40c9b6")
		3:return Color("b3c1ce")
		4:return Color("83838a")
		5:return Color("d9ded2")
		6:return Color("255235")
		7:return Color("af6944")
	if t.get("floodplain",false):return Color(PALETTE.get(t.bio,"808080")).lerp(Color("82a94e"),.36)
	return Color(PALETTE.get(t.bio,"808080"))

## Continuous surface height (world units above the sea sphere), blended color and river presence
## at unit direction v inside cell c. Pure in v, so shared mesh vertices agree across cells.
const Geology=preload("res://src/geology.gd")
# Render-only uplift. Keep movement costs, save data and world generation stable.
func landscape(v,c):
	return sample(v,c,true)

func sample(v,c,visual=false):
	var facies=Vector4.ZERO
	if detail==null:
		detail=noise(9.,610,3)
		ridges=noise(5.2,352,4)
	var r2=spacing*spacing*1.08
	var hsum=0.
	var rug=0.
	var wsum=0.
	var col=Color(0,0,0,0)
	var cone=0.
	var summit=0.
	var vent=0.
	var heat=0.
	var abyss=0.
	var coast=0.
	var cell=tiles[c]
	var hillw=0.
	var mountw=0.
	var lakew=0.
	var icew=0.
	var wetw=0.
	var cliffw=0.
	var karst=0.
	var butte=0.
	for k in cell.adj.size()+1:
		var id=c if k==0 else cell.adj[k-1]
		var t=tiles[id]
		var d2=v.distance_squared_to(t.p)
		if d2>=r2:continue
		var wgt=1.-d2/r2
		wgt*=wgt
		hsum+=t.get("base",t.height)*wgt
		rug+=t.get("rug",.02)*wgt
		col+=color(t)*wgt
		if visual:facies+=Geology.profile(t)*wgt
		heat+=t.heat*wgt
		if t.kind=="Deep ocean":abyss+=wgt
		elif t.kind=="Shallow ocean":coast+=wgt
		elif t.kind=="Hills":hillw+=wgt
		elif t.kind=="Mountains":mountw+=wgt
		if t.kind=="Lake":lakew+=wgt
		if t.bio=="Sea ice":icew+=wgt
		if t.bio in ["Swamp","Bog","Marsh"]:wetw+=wgt
		if t.get("cliff",false):cliffw+=wgt
		wsum+=wgt
		if t.kind in ["Mountains","Volcano"] and d2<spacing*spacing*.36:
			var d=sqrt(d2)/spacing
			var scale=clampf(spacing/.0697,.55,1.)
			var along=v-t.p
			var east=t.p.cross(Vector3.UP).normalized()
			var phase=atan2(along.dot(east),along.dot(east.cross(t.p)))+float(id%17)
			var fold=absf(sin(phase*3.+d*2.8)+.38*sin(phase*7.-d*5.))
			if t.kind=="Volcano":
				# The crater floor sits inside a serrated rim, with long basalt ribs below.
				# Each vent has its own build: tall steep stratocones, broad low shields, wide calderas.
				var hv=fmod(float(id)*.7548776,1.)
				var hv2=fmod(float(id)*.5698403+.3,1.)
				var radius=d*(1.+.066*sin(phase*5.)+.035*sin(phase*9.)+.05*sin(phase*2.+hv*6.))
				var crater=.132*(.8+.6*hv2)
				var flank=pow(maxf(0.,1.-maxf(0.,radius-crater)/(.38+.16*hv)),1.05+.8*hv2)
				var bowl=(.1+.09*hv2)*(1.-smoothstep(crater*.47,crater,radius))
				cone+=scale*(flank*((.28+.3*hv)+.033*fold)-bowl)
				vent=maxf(vent,1.-smoothstep(.11,.38,d))
			else:
				summit+=scale*massif(v,t,id,d,fold,along,east)
	if visual:summit+=range_spines(v,cell,c)
	if wsum<=0.:return [cell.get("base",0.),color(cell),0.,cell.heat,Vector4.ZERO]
	var h=hsum/wsum
	rug/=wsum
	var ridge=1.-abs(ridges.get_noise_3dv(v))
	h+=(ridge*ridge-.35)*rug*1.6+detail.get_noise_3dv(v)*(.012+rug*.25)
	# Mountains get sharp crests and gullies from a finer ridged layer.
	if rug>.1:
		var crest=1.-abs(ridges.get_noise_3dv(v*1.8+Vector3(3.1,7.7,1.3)))
		h+=(pow(crest,3.)-.25)*(rug-.1)*.8
	if visual:
		facies/=wsum
		h=Geology.relief(h,rug,ridge,detail.get_noise_3dv(v*2.3),facies)
	h=lerpf(h,hsum/wsum,vent*.95)+(cone+summit)*(1.55 if visual else 1.)
	if visual and not cell.water:
		# Fine ridges, benches, hummocks and wind ripple relief within the broad forms.
		var micro=detail.get_noise_3dv(v*3.7)
		var shelves=ridges.get_noise_3dv(v*2.8)
		var dry=facies.x
		var detail_weight=clampf(rug*5.,.09,1.)
		var local=1.-smoothstep(.32,.51,v.distance_to(cell.p)/spacing)
		var hw=hillw/wsum
		var mw=mountw/wsum
		# Plains stay calm; hills and ranges carry the roughness.
		var calm=lerpf(.3,1.,clampf((hw+mw)*2.2,0.,1.))
		# Hills keep a calm, buildable crown: roughness eases off toward a hill cell's centre.
		var crown=.3+.7*smoothstep(.1,.42,cell.p.distance_to(v)/spacing) if cell.kind=="Hills" else 1.
		var hilly=lerpf(1.,.55*crown,clampf(hw*2.,0.,1.))
		h+=(absf(micro)*.097+.063*shelves-.025)*detail_weight*(1.-vent)*calm*hilly
		h+=local*(.021*micro+.012*shelves)*(1.-vent)*calm
		# Hills and ranges blend continuously across neighbors: warped ridged multifractal
		# spurs and valleys instead of one lump per tile.
		if hw+mw>.02:
			var warp=Vector3(detail.get_noise_3dv(v*1.7+Vector3(5.2,1.3,8.8)),detail.get_noise_3dv(v*1.7+Vector3(9.1,4.4,2.7)),detail.get_noise_3dv(v*1.7+Vector3(1.9,7.3,3.1)))*.09
			var ra=1.-absf(ridges.get_noise_3dv((v+warp)*2.3))
			var rb=1.-absf(ridges.get_noise_3dv((v+warp)*5.1+Vector3(2.,9.,4.)))
			var spur=ra*ra*(.62+.38*rb*rb)
			# Rolling, rounded hill forms with only a touch of ridging, not spiky crests.
			var rnd=.5+.5*detail.get_noise_3dv((v+warp)*2.6)
			var hill_form=lerpf(rnd*rnd*(3.-2.*rnd),spur,.3)
			h+=hw*(.083+.28*hill_form*crown+.027*micro*crown-.01*absf(shelves)+.01*absf(detail.get_noise_3dv(v*9.3))*crown)
			var shoulder=smoothstep(.07,.38,h)
			h+=mw*shoulder*(.155*spur*rb+.04*micro+.022*absf(shelves))
			if dry>.45:
				# Layered sedimentary benches with crisp risers.
				var bench=h*38.+micro*1.2
				h+=(hw+mw)*dry*.012*(smoothstep(.35,.62,fposmod(bench,1.))-.5)
		if cell.kind in ["Hills","Mountains"] and cell.bio=="Jungle":
			# Tower karst: steep forested limestone pillars.
			h+=karst_towers(v,cell,c)*(1. if cell.kind=="Mountains" else .6)
		if cell.get("natural_id",-1)==5:h=lerpf(h,maxf(.022,cell.base),local*.94)
		if wetw>0.:
			# Wetlands settle gently toward the blended lowland level, with hummocks and a few
			# shallow pools, never one round dent per tile.
			var ww=wetw/wsum
			h=lerpf(h,hsum/wsum-.003+.009*micro+.004*shelves,ww*.7)
		var ocean=(abyss+coast)/wsum
		if ocean>0.:
			# Sea cliffs follow a coast-wide field, edge by edge and whatever the terrain, so
			# they come and go along the shore instead of walling whole tiles. Elsewhere the
			# shore eases into a beach without a flat terrace.
			# The face rounds over at its brow and grades into the hinterland, with a ragged
			# outline from noise rather than the straight line of the tile edge.
			var cf=cliff_soft(v)
			var rag=detail.get_noise_3dv(v*5.3)
			var reach=smoothstep(0.,.3,ocean+.07*rag)
			h+=cf*reach*smoothstep(-.022,.04,h+.012*rag)*(.03+.016*absf(micro)+.008*shelves)
			h*=lerpf(1.,.45+.55*smoothstep(.0,.05,h),(1.-cf)*reach)
	var lake_wet=0.
	if visual:
		# Lake shores follow a rounded field around the lake's cells and the links between
		# them, crossing tile edges like a sea coast instead of tracing the hexagon.
		var lk=lake_field(v,cell,c)
		if lk:
			var land=lerpf(h,maxf(h,lk[1]+.008),lk[2])
			h=lerpf(land,minf(h,lk[1]-.022-.03*lk[0]),lk[0])
			lake_wet=lk[0]
	if visual and cell.water and not cell.kind=="Lake" and h>-.12:h-=cliff_soft(v)*(1.-smoothstep(.2,.9,(abyss+coast)/wsum))*.03
	if visual and coast>0. and abyss>0.:
		var depth=abyss/wsum
		var shelf=coast/wsum
		var ledge=smoothstep(.34,.68,depth+.105*detail.get_noise_3dv(v*3.4))
		h+=minf(1.,(shelf+depth)*1.5)*.21*(depth-ledge)
	if visual and icew>0. and (cell.water or cell.bio=="Sea ice"):
		# Pack ice: a solid shelf standing above the sea, its edge a jagged ice wall that
		# wanders across cell boundaries, with loose floes broken off beyond it.
		var m=icew/wsum+.2*detail.get_noise_3dv(v*9.)+.09*detail.get_noise_3dv(v*23.)
		var shelf=smoothstep(.47,.5,m)
		var floe=smoothstep(.62,.66,detail.get_noise_3dv(v*31.)+.5)*smoothstep(.3,.45,m)*(1.-shelf)
		var top=.034+.01*detail.get_noise_3dv(v*14.)+.006*absf(detail.get_noise_3dv(v*47.))
		h=lerpf(h,top,maxf(shelf,floe*.8))
		facies.y=maxf(facies.y,maxf(shelf,floe))
		facies.x*=1.-shelf
	if visual and cell.get("islet",false):
		# A lone island: a rounded crown, a dry sand ring above the tide line all the way
		# round, then a quick drop into the surrounding sea.
		var d=cell.p.distance_to(v)/spacing
		var edge=detail.get_noise_3dv(v*3.6)
		var shore=.37+.05*edge
		var land_h=maxf(h,.034)+.025*(1.-smoothstep(0.,shore,d))
		var beach_h=lerpf(.026,.004,smoothstep(shore-.1,shore,d))
		var hh=lerpf(land_h,beach_h,smoothstep(shore-.14,shore-.08,d))
		h=lerpf(hh,minf(h,-.006)-.06*smoothstep(shore,shore+.16,d),smoothstep(shore,shore+.02,d))
	elif visual and cell.water and cell.adj.any(func(a):return tiles[a].get("islet",false)):h=minf(h,-.006)
	var wet=lake_wet
	for k in cell.adj.size()+1:
		var id=c if k==0 else cell.adj[k-1]
		var t=tiles[id]
		if t.river<0 or t.kind in ["Mountains","Volcano"]:continue
		var a=t.p
		var b=tiles[t.river].p
		var ab=b-a
		var sd=ab.cross(a).normalized()
		var course=river_course(id,t,a,ab,sd)
		var f0=clampf((v-a).dot(ab)/ab.length_squared(),0.,1.)
		if v.distance_to(a+ab*f0)>spacing*(course[33].x+.5):continue
		# Nearest point on the drawn, meandering course (not on the straight chord), so the
		# carved bed sits exactly under the water ribbon however tightly the river loops.
		var f=0.
		var d=INF
		for n in 32:
			var p0=course[n]
			var seg_v=course[n+1]-p0
			var u=clampf((v-p0).dot(seg_v)/seg_v.length_squared(),0.,1.)
			var dd=v.distance_to(p0+seg_v*u)
			if dd<d:
				d=dd
				f=(n+u)/32.
		var center=a+ab*f+sd*spacing*Geology.meander(id,f,t)
		d/=spacing
		var width=Geology.channel_width(t,tiles[t.river],f)
		var terminal=t.get("outlet","")
		# Rivers enter lakes smoothly, with no delta fan.
		if terminal!="" and terminal!="Lake" and f>.26 and d<.55:
			var mask=smoothstep(.26,.58,f)*(1.-smoothstep(.79,1.,f))
			var x=(v-center).dot(ab.cross(a).normalized())/spacing
			var spread=Geology.fan(f)
			if terminal=="Estuary":
				h=lerpf(h,minf(h,-.05),mask*(1.-smoothstep(width+.4*spread,width+1.2*spread,d)))
			else:
				# Bird's-foot delta: two distributaries splaying over a broad lobe of new land, with
				# levees, a sandy fringe and shallow bays between, built only near sea level.
				var wobble=.035*detail.get_noise_3dv(v*7.)
				var fork=minf(absf(x-spread+wobble),absf(x+spread+wobble))
				var lobe=1.-smoothstep(spread*.95,spread*1.25+.06,d+.04*detail.get_noise_3dv(v*4.))
				var channel=1.-smoothstep(.018,.058,fork)
				var levee=smoothstep(.04,.07,fork)*(1.-smoothstep(.07,.13,fork))
				# The fan slopes gently under the sea at its outer edge, with no raised wedge offshore.
				var bar=.016+.018*detail.get_noise_3dv(v*5.)+.008*levee-.042*channel-.05*smoothstep(.62,1.,f)
				if terminal=="Wetland":bar=lerpf(bar,.006,.5)
				var low=1.-smoothstep(.05,.18,h-bar)
				var shape=mask*lobe*low
				h=lerpf(h,bar,shape*shape*(3.-2.*shape))
				wet=maxf(wet,mask*channel*lobe*low)
		if terminal=="Estuary" and visual:
			# Submarine canyon: the estuary keeps cutting seaward across the continental shelf.
			var fe=(v-a).dot(ab)/ab.length_squared()
			if fe>.75 and fe<1.9:
				var axis_pt=a+ab*fe
				var de=v.distance_to(axis_pt)/spacing
				var cw=.07+.05*(fe-.75)
				var cut=(1.-smoothstep(cw,cw*2.4,de))*smoothstep(.75,1.05,fe)*(1.-smoothstep(1.55,1.9,fe))
				h-=cut*(.03+.075*smoothstep(.9,1.6,fe))*(1.-smoothstep(.02,.08,h))
		# The flat bed is at least as wide as the drawn water, which flares at river mouths.
		var drawn=width*1.15*Geology.junction_flare(t,tiles[t.river],f)
		if terminal=="Estuary":drawn+=Geology.fan(f)*.5
		elif terminal in ["","Lake"] and tiles[t.river].water:drawn*=1.+.42*smoothstep(.6,1.,f)
		if d>maxf(.42 if t.get("canyon",false) else .19,maxf(width*3.,drawn*1.8)):continue
		var q=tiles[t.river]
		var bed=river_height(t,q,f)
		var canyon=t.get("canyon",false)
		var bank_width=maxf(.079,width) if canyon or t.get("falls",false) else width
		var plain=t.kind=="Plains" and not canyon
		# The flat bed is at least as wide as the drawn water, which flares at river mouths.
		var flat_w=maxf(bank_width*(1.25 if plain else (.93 if canyon else 1.15)),drawn*1.08)
		var k2=smoothstep(flat_w,maxf(flat_w*1.5,bank_width*(1.72 if canyon else (3. if plain else (1.45 if t.get("navigable",false) else 2.35)))),d)
		# Navigable rivers sit in a deeper bed below steep earthen banks that show the depth.
		if t.get("navigable",false) and not canyon:k2=smoothstep(flat_w,flat_w*1.28+.012,d+.006*detail.get_noise_3dv(v*21.))
		# Toward a delta the main channel hands over to the distributaries and the fan.
		if terminal in ["Delta","Wetland"] and not t.get("navigable",false):k2=maxf(k2,smoothstep(.45,.75,f))
		if canyon:
			# Gorge cut down into a plateau: the rim stands level with the tableland and the walls
			# step down in layered benches (cliff, talus, cliff) to the river on the floor.
			var rim=maxf(h,bed+.15*sqrt(maxf(0.,sin(f*PI)))+.012)
			var wall=smoothstep(flat_w,flat_w+bank_width*2.65,d+.012*(detail.get_noise_3dv(v*11.)-1.))
			var steps=wall*4.
			var benched=(floor(steps)+smoothstep(.5,.92,fposmod(steps,1.)))/4.
			var cut=lerpf(bed,rim,lerpf(benched,wall,.25))
			var fade=smoothstep(flat_w+bank_width*2.65,flat_w+bank_width*3.65,d)
			h=lerpf(cut,h,fade)
		elif h>bed or (t.get("falls",false) and f<.56) or (t.get("navigable",false) and not q.water):h=lerpf(bed,h,k2)
		wet=max(wet,1.-smoothstep(width*.6,maxf(width,drawn),d))
		# Damp, greener banks along the bed instead of bare sand.
		wet=max(wet,.035*(1.-smoothstep(drawn,drawn*2.2+.04,d)))
	if visual:
		# A natural arch is a window through a rock fin: the fin rises from the mountainside,
		# runs out to both feet of the span and stops beneath it, so the arch grows out of it.
		var site=arch_site(c)
		if site:
			var a0=(site[0]-site[1]*site[2]*.5*spacing).normalized()
			var a1=(site[0]+site[1]*site[2]*.5*spacing).normalized()
			var seg=a1-a0
			var fl=(v-a0).dot(seg)/seg.length_squared()
			var dl=v.distance_to(a0+seg*clampf(fl,-1.,2.))/spacing
			var g=minf(fl,1.-fl)
			var wall=(1.-smoothstep(0.,.45,-g)) if g<0. else (1.-smoothstep(0.,.13,g))
			var half=.05+.035*wall+.012*detail.get_noise_3dv(v*24.)
			h+=wall*(1.-smoothstep(half*.55,half*1.25,dl))*(.105+.012*detail.get_noise_3dv(v*41.))
	if visual and cell.get("oasis",false):
		# Oasis: a spring-fed pond in a desert hollow, ringed by grass, reeds and palms.
		var d=cell.p.distance_to(v)/spacing
		var lvl=oasis_level(cell)
		var rim=.17+.035*detail.get_noise_3dv(v*7.)
		var pond=1.-smoothstep(rim-.03,rim+.01,d)
		var green=1.-smoothstep(rim+.06,.44+.05*detail.get_noise_3dv(v*5.),d)
		h=maxf(h,lvl+.005+.006*smoothstep(rim,rim+.12,d))
		h=lerpf(h,lvl-.006-.022*(1.-smoothstep(0.,rim,d)),pond)
		wet=maxf(wet,maxf(pond,.03*green))
		col=col.lerp(Color(.30,.44,.18)*wsum,green*(1.-pond)*.75)
		facies.x*=1.-.85*green
	# Drawn relief: lowlands and foothills lifted, the very highest peaks eased down slightly.
	if visual:h=lift(h)
	return [h,col/wsum,wet,heat/wsum,facies]

## A single mountain tile: several summits strung along a ridge axis that follows a
## planet-wide field, so neighboring peaks line up into ranges. Lone peaks stand taller.
var _lone={}
func massif(v,t,id,d,fold,along,east):
	var north=east.cross(t.p)
	var flutes=(.12*fold-.058)*smoothstep(.01,.18,d)*(1.-smoothstep(.29,.6,d))
	var hid=fmod(float(id)*.6180339,1.)
	var height=.17+.2*hid+.06*sin(float(id)*1.74)
	var nat=t.get("natural_id",-1)
	if nat==3:return pow(maxf(0.,1.-d/.58),1.52)*.48+flutes
	if nat==4:return (1.-smoothstep(.13,.56,d))*height+flutes
	if not _lone.has(id):
		var n=0
		for a in t.adj:
			if tiles[a].kind in ["Mountains","Volcano"]:n+=1
		_lone[id]=n
	var company=_lone[id]
	if company==0:height*=.95+.12*fmod(hid*3.1,1.)
	var a0=ridges.get_noise_3dv(t.p*.7)*TAU+float(id%5)*.21
	var ax=east*cos(a0)+north*sin(a0)
	var side=ax.cross(t.p)
	var x=along.dot(ax)/spacing
	var y=along.dot(side)/spacing
	var best=0.
	var total=0.
	for s in 3:
		var hs=fmod(float(id)*.7548776+s*.5698403,1.)
		var cx=(s-1)*(.21 if company>0 else .13)+(hs-.5)*.08
		var cy=(fmod(hs*7.31,1.)-.5)*.14
		var dd=Vector2(x-cx,(y-cy)*1.35).length()
		var sharp=.9+1.4*fmod(hid*7.7+s*.31,1.)
		var peak=pow(maxf(0.,1.-dd/(.47 if s==1 else .36)),sharp)*(1. if s==1 else .45+.45*hs)
		total+=peak*.18
		best=maxf(best,peak)
	# Shoulders run out along the ridge axis toward the neighbors.
	var crest=maxf(0.,1.-absf(y)/.2)*smoothstep(.62,.2,absf(x))*.2*float(company>0)
	var form=maxf(best,crest)+total
	var dry=Geology.profile(t).x
	if dry>.5:
		# Buttes and mesas: flat caprock above sheer walls with an irregular outline.
		var wobble=.07*sin(atan2(y,x)*3.+float(id))+.05*sin(atan2(y,x)*7.)
		var cap=(1.-smoothstep(.27+wobble,.36+wobble,Vector2(x,y*1.2).length()))*.8+.12*smoothstep(.62,.25,d)
		form=lerpf(form,cap,smoothstep(.5,.9,dry)*.75)
	return form*height+flutes

func karst_towers(v,cell,c):
	var axes=cell.p.cross(Vector3.UP).normalized()
	if axes.length_squared()<.5:axes=Vector3.RIGHT
	var other=axes.cross(cell.p)
	var along=v-cell.p
	var x=along.dot(axes)/spacing
	var y=along.dot(other)/spacing
	var out=0.
	for k in 6:
		var hk=fmod(float(c)*.618034+k*.381966,1.)
		var ang=k*1.047+hk*1.9
		var rad=.12+.26*fmod(hk*5.3,1.)
		var dd=Vector2(x-cos(ang)*rad,y-sin(ang)*rad).length()
		var tower=(1.-smoothstep(.055+.03*hk,.115+.03*hk,dd))*(.09+.1*fmod(hk*3.7,1.))
		out=maxf(out,tower)
	return out*(1.-smoothstep(.42,.56,v.distance_to(cell.p)/spacing))

## Drawn relief curve (shared with the globe and shaders): lifts lowlands and foothills,
## eases the highest summits down slightly.
static func lift(h):return h if h<=.025 else .025+.92*(h-.025)/(1.+.6*(h-.025))
static func unlift(y):return y if y<=.025 else .025+(y-.025)/(.92-.6*(y-.025))

## Coast types: sea cliffs on hills, mountains and some rocky plains (no landing there),
## beaches elsewhere. Deterministic from the tile, so old saves get the same coasts.
func assign_coasts():
	for i in tiles.size():
		var t=tiles[i]
		if t.water:continue
		var sea=t.adj.any(func(a):return tiles[a].water and tiles[a].kind!="Lake" and tiles[a].bio!="Sea ice")
		if not sea:
			t.erase("cliff")
			continue
		if t.adj.any(func(a):return edge_cliff(i,a)):t.cliff=true
		else:t.erase("cliff")

var shore_noise
func cliff_at(v):
	if shore_noise==null:shore_noise=noise(2.4,733,2)
	return smoothstep(.06,.2,shore_noise.get_noise_3dv(v))

## Same field, eased, for the drawn cliff faces so they fade in and out along the shore.
func cliff_soft(v):
	if shore_noise==null:shore_noise=noise(2.4,733,2)
	return smoothstep(-.03,.3,shore_noise.get_noise_3dv(v))

## A coast edge is a sea cliff where the shore field runs high there. River mouths and
## mangrove or wetland shores never are. Land units cannot embark or land across one.
func edge_cliff(a,b):
	var u=tiles[a]
	var o=tiles[b]
	if u.water==o.water:return false
	var land=u if not u.water else o
	var sea=o if not u.water else u
	if sea.kind=="Lake" or sea.bio=="Sea ice" or land.bio in ["Mangroves"]+WETLANDS:return false
	if land.river==(b if not u.water else a):return false
	if land.get("islet",false):return false
	return cliff_at((u.p+o.p).normalized())>.5

func local_island(v,d):
	var edge=detail.get_noise_3dv(v*3.6)
	return (1.-smoothstep(.34,.5,d))*(.046*edge+.035-.087*smoothstep(.19,.44,d+.14*edge))

func tile_food(t):
	var food=1 if t.bio in ["Desert","Ice","Tundra","Deep ocean","Abyss","Sea ice"] else 2
	if t.kind in ["Mountains","Volcano"]:return 0
	if t.kind=="Hills" or t.bio in ["Jungle","Taiga"]:food=1
	if t.res in ANIMALS+PLANTS+["Fish"]:food+=1
	if t.river>=0:food+=2
	if t.get("floodplain",false):food+=1
	if t.get("oasis",false):food+=2
	if t.get("soil",0.)>.7:food+=1
	if t.improvement=="Farm":food+=3+int(t.river>=0)
	return food

## Natural sandstone arches stand on some desert hills: centre, span axis, span and rise
## (both in tile spacings). Shared by the terrain mesh and the ground it is rooted in.
var _arch={}
func arch_site(i):
	if _arch.has(i):return _arch[i]
	# Natural arches are switched off for now: they never read as part of the rock.
	if true:return null
	var t=tiles[i]
	var site=null
	if not t.water and t.bio in ["Desert","Savannah","Grassland"] and t.kind=="Mountains" and not t.has("natural_id") and absi(hash([i,world_seed,"arch"]))%(2 if t.bio=="Desert" else 4)==0:
		var ref=Vector3.UP if absf(t.p.y)<.9 else Vector3.RIGHT
		var east=ref.cross(t.p).normalized()
		var north=t.p.cross(east)
		var ang=fmod(float(i)*2.399963,TAU)
		# Out on the flank, the span running across the slope so both feet stand level.
		var out=east*cos(ang)+north*sin(ang)
		var c=(t.p+out*.21*spacing).normalized()
		var along=out.cross(c).normalized()
		var hid=fmod(float(i)*.6180339,1.)
		site=[c,along,.3+.05*hid,.22+.07*hid]
	_arch[i]=site
	return site

## Saddle ridges along the line between neighbouring mountain cells, so adjacent peaks join
## into one range instead of standing as separate cones.
func range_spines(v,cell,c):
	var ids=[c]
	ids.append_array(cell.adj)
	var out=0.
	for a in ids:
		if tiles[a].kind!="Mountains":continue
		for b in tiles[a].adj:
			if b<=a or not ids.has(b) or tiles[b].kind!="Mountains":continue
			var pa=tiles[a].p
			var ab=tiles[b].p-pa
			var f=clampf((v-pa).dot(ab)/ab.length_squared(),0.,1.)
			var ds=v.distance_to(pa+ab*f)/spacing
			var hs=fmod(float(a*31+b*17)*.6180339,1.)
			var crest=(.11+.06*hs)*(.82+.18*sin(PI*f))*(1.+.25*detail.get_noise_3dv(v*9.))
			out=maxf(out,crest*pow(1.-smoothstep(.0,.27+.05*hs,ds),1.4))
	return out*clampf(spacing/.0697,.55,1.)

## Rounded lake field: [water, level, nearness] for points near a lake, else null.
func lake_field(v,cell,c):
	var ids=[]
	if cell.kind=="Lake":ids.append(c)
	for a in cell.adj:
		if tiles[a].kind=="Lake":ids.append(a)
	if ids.is_empty():return null
	var best=9.
	var level=tiles[ids[0]].level
	for a in ids:
		var t=tiles[a]
		var dd=v.distance_to(t.p)/spacing
		if dd<best:
			best=dd
			level=t.level
		for b in t.adj:
			if b<=a or not ids.has(b):continue
			var ab=tiles[b].p-t.p
			var f=clampf((v-t.p).dot(ab)/ab.length_squared(),0.,1.)
			best=minf(best,v.distance_to(t.p+ab*f)/spacing)
	best+=.07*detail.get_noise_3dv(v*6.3)+.03*detail.get_noise_3dv(v*17.)
	return [1.-smoothstep(.43,.55,best),level,1.-smoothstep(.55,.85,best)]

## The meandering course of one river cell as a polyline, cached per cell.
var _course={}
func river_course(id,t,a,ab,sd):
	var key=[id,t.river]
	if _course.has(key):return _course[key]
	var pts=PackedVector3Array()
	var amp=0.
	for n in 33:
		var f=n/32.
		var m=Geology.meander(id,f,t)
		amp=maxf(amp,absf(m))
		pts.append(a+ab*f+sd*spacing*m)
	# Last entry: the course's widest swing from the chord, in spacings, for a quick reject.
	pts.append(Vector3(amp+.55,0.,0.))
	_course[key]=pts
	return pts

## How many cells feed each river cell.
func river_feeds():
	var fed={}
	for t in tiles:
		if t.river>=0:fed[t.river]=fed.get(t.river,0)+1
	return fed

## Cells of a branch from cell i downstream, up to the sea, a lake, a wetland or the next
## junction (a cell fed by two or more): the branch's length in tiles.
func branch_length(i,fed,_nav):
	var n=0
	var j=i
	var seen={}
	while j>=0 and not seen.has(j):
		var t=tiles[j]
		if t.water or t.river<0:break
		if j!=i and fed.get(j,0)>=2:break
		seen[j]=true
		n+=1
		j=t.river
	return n

func navigable_branch(i,nav_fed):
	var run=[]
	var j=i
	while j>=0 and not run.has(j):
		var t=tiles[j]
		if t.water or not t.get("navigable",false):break
		if j!=i and nav_fed.get(j,0)>=2:break
		run.append(j)
		j=t.river if t.river>=0 else -1
	return run

## A start chosen for its river keeps it: the short branch gains a headwater cell upslope.
func lengthen_branch(i):
	var best=-1
	for j in tiles[i].adj:
		var u=tiles[j]
		if u.water or u.river>=0 or u.kind in ["Mountains","Volcano"] or j in starts or u.has("natural_id"):continue
		if tiles[i].adj.has(j) and (best<0 or u.base>tiles[best].base):best=j
	if best<0:return false
	tiles[best].river=i
	tiles[best].flow=maxf(tiles[best].get("flow",1.),1.)
	return true

## Oases: springs in desert hollows, where groundwater runs off nearby rock ridges and
## surfaces in the lowest ground. Never on rivers, coasts, wonders or starts.
func assign_oases():
	var picks=[]
	var desert=0
	for i in tiles.size():
		var t=tiles[i]
		t.erase("oasis")
		if t.water or t.bio!="Desert" or t.kind!="Plains":continue
		desert+=1
		if t.river>=0 or t.has("natural_id") or i in starts:continue
		if t.adj.any(func(a):return tiles[a].water or tiles[a].river==i):continue
		var around=0.
		var ridge=0
		for a in t.adj:
			around+=tiles[a].base
			if tiles[a].kind in ["Hills","Mountains"]:ridge+=1
		var hollow=around/t.adj.size()-t.base
		if hollow<=0. and ridge==0:continue
		picks.append([hollow*40.+.35*ridge+.4*fmod(absf(float(hash([i,world_seed,"oasis"])))*.0001,1.),i])
	picks.sort_custom(func(a,b):return a[0]>b[0])
	# About one spring for every fourteen open desert cells, never two side by side.
	var room=maxi(1,roundi(desert/14.))
	for p in picks:
		if room<=0:break
		var t=tiles[p[1]]
		if t.adj.any(func(a):return tiles[a].get("oasis",false)):continue
		t.oasis=true
		room-=1

func oasis_level(t):return t.base-.008
