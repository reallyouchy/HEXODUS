extends RefCounted
## Procedural broadleaf trees: a tapered, slightly leaning trunk with limbs that run out
## to clustered, lumpy foliage masses. Normals follow the crown volume so canopies read
## as soft, painterly foliage; vertex colors carry baked crown shade and sunlit tips.
## Sized to match the kit meshes they replace, so placement and scale stay the same.

static var _ico=[]

static func ico():
	if _ico.size():return _ico
	var t=(1.+sqrt(5.))/2.
	var v=[Vector3(-1,t,0),Vector3(1,t,0),Vector3(-1,-t,0),Vector3(1,-t,0),Vector3(0,-1,t),Vector3(0,1,t),Vector3(0,-1,-t),Vector3(0,1,-t),Vector3(t,0,-1),Vector3(t,0,1),Vector3(-t,0,-1),Vector3(-t,0,1)]
	for i in v.size():v[i]=v[i].normalized()
	var f=[[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]]
	var mids={}
	var out=[]
	for tri in f:
		var m=[]
		for k in 3:
			var a=tri[k]
			var b=tri[(k+1)%3]
			var key=Vector2i(mini(a,b),maxi(a,b))
			if not mids.has(key):
				mids[key]=v.size()
				v.append((v[a]+v[b]).normalized())
			m.append(mids[key])
		out.append_array([[tri[0],m[0],m[2]],[tri[1],m[1],m[0]],[tri[2],m[2],m[1]],[m[0],m[1],m[2]]])
	_ico=[v,out,f]
	return _ico

static func tube(st,a,b,ra,rb,col,sides=6):
	var axis=(b-a).normalized()
	var side=axis.cross(Vector3.FORWARD if absf(axis.z)<.9 else Vector3.RIGHT).normalized()
	var up=axis.cross(side)
	for i in sides:
		var a0=TAU*i/sides
		var a1=TAU*(i+1)/sides
		var n0=side*cos(a0)+up*sin(a0)
		var n1=side*cos(a1)+up*sin(a1)
		var quad=[[a+n0*ra,n0,col.darkened(.25)],[a+n1*ra,n1,col.darkened(.25)],[b+n1*rb,n1,col],[b+n0*rb,n0,col]]
		for idx in [0,1,2,0,2,3]:
			st.set_normal(quad[idx][1])
			st.set_color(quad[idx][2].srgb_to_linear())
			st.add_vertex(quad[idx][0])

## p: height, crown radius (x,y,z), crown centre height, clusters, leaf dark/light,
## bark, lean, droop (willow), flat (acacia), trunk thickness.
static func broadleaf(seed_value,p):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h=p.h
	var cy=p.cy
	var rad=p.r
	var lean=Vector3(rng.randf_range(-1,1),0,rng.randf_range(-1,1))*p.get("lean",.04)
	var top=Vector3(0,cy,0)+lean
	var thick=p.get("thick",.035)
	var bark=p.bark
	var mid=Vector3(0,cy*.55,0)+lean*.5
	tube(st,Vector3(0,-.08,0),mid,thick*1.35,thick,bark,6)
	tube(st,mid,top,thick,thick*.55,bark.lightened(.06),5)
	if p.get("roots",false):
		# Mangrove stilts: arching prop roots from the lower trunk into the water.
		for i in 7:
			var ang=TAU*i/7.+rng.randf_range(-.3,.3)
			var foot=Vector3(cos(ang),0,sin(ang))*rng.randf_range(.2,.3)-Vector3(0,.1,0)
			var knee=Vector3(cos(ang),0,sin(ang))*.13+Vector3(0,.22,0)
			var start=Vector3(0,rng.randf_range(.28,.4),0)
			tube(st,start,knee,thick*.42,thick*.36,bark,3)
			tube(st,knee,foot,thick*.36,thick*.3,bark.darkened(.1),3)
	var geo=ico()
	var verts=geo[0]
	var faces=geo[2] if p.get("coarse",false) else geo[1]
	var n=p.clusters
	var centres=[]
	for i in n:
		var ang=TAU*i/n+rng.randf_range(-.35,.35)
		var ring=rng.randf_range(.35,.85) if i>0 else 0.
		var y=rng.randf_range(-.35,.55)*rad.y
		if p.get("flat",false):y=rng.randf_range(-.1,.2)*rad.y
		var c=top+Vector3(cos(ang)*rad.x*ring,y,sin(ang)*rad.z*ring)
		if p.get("droop",false) and i>0:c.y-=ring*rad.y*.9
		centres.append(c)
		if i>0 and ring>.4:
			var fork=mid.lerp(top,rng.randf_range(.35,.85))
			tube(st,fork,c.lerp(top,.25),thick*.5,thick*.22,bark,3)
	var dark=p.dark
	var light=p.light
	for i in n:
		var c=centres[i]
		# Inner and lower clumps are mostly hidden: keep them coarse to save triangles.
		var faces_i=faces if i<(1 if OS.has_feature("web") else 3) else geo[2]
		var s=Vector3(rad.x,rad.y,rad.z)*rng.randf_range(.42,.6)
		if i==0:s*=1.18
		if p.get("flat",false):s.y*=.45
		if p.get("droop",false):s.y*=1.35
		var jitter=[]
		for v in verts:jitter.append(1.+rng.randf_range(-.16,.16))
		var tint=dark.lerp(light,rng.randf_range(.0,.25))
		for tri in faces_i:
			for k in [0,2,1]:
				var d=verts[tri[k]]
				var pos=c+d*s*jitter[tri[k]]
				if p.get("droop",false) and d.y<0.:pos.y+=d.y*s.y*.6
				# Normal: mostly the whole crown's volume, a little of the clump.
				var crown_n=(pos-top)
				crown_n.y*=1.25
				var nrm=(crown_n.normalized()*.65+d*.35+Vector3.UP*.2).normalized()
				# Baked shade: darker toward the trunk and underside, light on the sunny crown.
				var outward=clampf((pos-top).length()/maxf(rad.x,rad.y),0.,1.)
				var height=clampf((pos.y-(top.y-rad.y))/(2.*rad.y),0.,1.)
				var shade=clampf(.18+.5*outward*(.5+.5*d.y)+.45*height,0.,1.)
				st.set_normal(nrm)
				st.set_color(dark.darkened(.3).lerp(tint.lerp(light,.6),shade).srgb_to_linear())
				st.add_vertex(pos)
	var mesh=st.commit()
	return mesh

## Palm: a curving, ringed trunk and a crown of arching, drooping fronds.
static func palm(seed_value):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bark=Color("8a7356")
	var prev=Vector3(0,-.08,0)
	var top=Vector3.ZERO
	for k in 6:
		var f=(k+1)/6.
		var pt=Vector3(.14*f*f,1.18*f,.03*f)
		tube(st,prev,pt,.045-.018*f+.01,.04-.018*f,bark.lightened(.08*(k%2)),5)
		prev=pt
		top=pt
	for i in 9:
		var ang=TAU*i/9.+rng.randf_range(-.2,.2)
		var dir=Vector3(cos(ang),0,sin(ang))
		var side=dir.cross(Vector3.UP)
		var length=rng.randf_range(.48,.62)
		var lift=rng.randf_range(.12,.3)
		var last=[]
		for j in 7:
			var f=j/6.
			var c=top+dir*length*f+Vector3.UP*(lift*sin(f*PI*.8)-.34*f*f)
			var wdt=.075*sin(PI*minf(1.,f*1.15+.05))
			var droop=Vector3.DOWN*wdt*.5
			var l=c+side*wdt+droop
			var r=c-side*wdt+droop
			var tint=Color("3c5a26").lerp(Color("97a14e"),f*.7+rng.randf()*.15)
			if last:
				for pr in [[last[0],l,c],[last[0],c,last[2]],[last[2],c,r],[last[2],r,last[1]]]:
					var n=(Vector3.UP*.8+dir*.4).normalized()
					for q in pr:
						st.set_normal(n)
						st.set_color(tint.srgb_to_linear())
						st.add_vertex(q)
			last=[l,r,c]
	return st.commit()

## Bamboo stand: a clump of thin, jointed culms arching outward, with feathery leaf sprays.
static func bamboo(seed_value):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var geo=ico()
	for i in 11:
		var ang=rng.randf()*TAU
		var base=Vector3(cos(ang),0,sin(ang))*rng.randf_range(0.,.12)
		var lean=Vector3(cos(ang),0,sin(ang))*rng.randf_range(.12,.3)
		var height=rng.randf_range(1.,1.45)
		var prev=base-Vector3(0,.06,0)
		for k in 5:
			var f=(k+1)/5.
			var pt=base+Vector3(0,height*f,0)+lean*f*f
			tube(st,prev,pt,.016,.013,Color("7e8f3e").lerp(Color("a8a058"),rng.randf()*.5),3)
			prev=pt
		for k in 3:
			var c=base+Vector3(0,height*(.62+.16*k),0)+lean*(.5+.25*k)
			var s=Vector3(.13,.045,.13)*rng.randf_range(.7,1.1)
			for tri in geo[2]:
				for q in [0,2,1]:
					var d=geo[0][tri[q]]
					st.set_normal((d*.4+Vector3.UP*.6).normalized())
					st.set_color(Color("3e5a22").lerp(Color("8fa44a"),.4+.4*d.y).srgb_to_linear())
					st.add_vertex(c+d*s+lean*.2*d.x)
	return st.commit()

static func add_species(meshes):
	var defs={
		"Aspen":[11,{"h":1.39,"cy":.95,"r":Vector3(.24,.34,.22),"clusters":6,"dark":Color("3f5a2a"),"light":Color("a9b65a"),"bark":Color("c9c3b0"),"thick":.028}],
		"Birchwood":[23,{"h":1.29,"cy":.86,"r":Vector3(.26,.33,.25),"clusters":7,"dark":Color("4c6630"),"light":Color("b6c06a"),"bark":Color("e4e0d6"),"thick":.026,"lean":.07}],
		"Rowan":[37,{"h":1.19,"cy":.74,"r":Vector3(.42,.34,.34),"clusters":7,"dark":Color("2f4a24"),"light":Color("8a9a4a"),"bark":Color("6a5848"),"thick":.04}],
		"Alder":[41,{"h":1.25,"cy":.8,"r":Vector3(.34,.4,.32),"clusters":6,"dark":Color("26401f"),"light":Color("6f8640"),"bark":Color("4e4238"),"thick":.038}],
		"Canopy":[53,{"h":1.3,"cy":.9,"r":Vector3(.42,.28,.42),"clusters":9,"dark":Color("173a1c"),"light":Color("5f8a3a"),"bark":Color("6e6450"),"thick":.055,"lean":.02}],
		"Willow":[67,{"h":1.19,"cy":.82,"r":Vector3(.44,.34,.42),"clusters":8,"dark":Color("3a5226"),"light":Color("9aa55a"),"bark":Color("5a4a3a"),"thick":.05,"droop":true}],
		"Thorn":[71,{"h":1.0,"cy":.78,"r":Vector3(.66,.16,.56),"clusters":8,"dark":Color("4a5428"),"light":Color("9d9a52"),"bark":Color("4f3f30"),"thick":.03,"flat":true,"lean":.08}],
		"SavannaGiant":[83,{"h":1.16,"cy":.86,"r":Vector3(.42,.17,.4),"clusters":6,"dark":Color("45552b"),"light":Color("8f944c"),"bark":Color("8a7766"),"thick":.12,"flat":true}],
	}
	defs["Mangrove"]=[97,{"h":1.22,"cy":.82,"r":Vector3(.36,.24,.36),"clusters":6,"dark":Color("23402a"),"light":Color("6a8a48"),"bark":Color("5c4a3a"),"thick":.032,"roots":true}]
	# Monsoon (tropical dry deciduous) forest: tall straight teak with an open, broad-leaved
	# crown, denser sal, and bamboo stands between them.
	defs["Teak"]=[101,{"h":1.4,"cy":1.06,"r":Vector3(.38,.2,.36),"clusters":5,"dark":Color("3f5a24"),"light":Color("98ad52"),"bark":Color("8a7a66"),"thick":.034,"lean":.02}]
	defs["Sal"]=[103,{"h":1.3,"cy":.9,"r":Vector3(.32,.3,.3),"clusters":6,"dark":Color("2d4720"),"light":Color("7d9645"),"bark":Color("5e4c3c"),"thick":.04}]
	# Low tundra scrub: knee-high willow and dwarf birch.
	defs["DwarfWillow"]=[107,{"h":.42,"cy":.22,"r":Vector3(.26,.13,.24),"clusters":4,"dark":Color("5c6424"),"light":Color("b8b04c"),"bark":Color("5a4634"),"thick":.016,"lean":.06}]
	defs["DwarfBirch"]=[109,{"h":.4,"cy":.2,"r":Vector3(.22,.12,.22),"clusters":4,"dark":Color("4e5a26"),"light":Color("9aa040"),"bark":Color("6a5040"),"thick":.014,"lean":.08}]
	for k in defs:meshes[k]=broadleaf(defs[k][0],defs[k][1])
	meshes.Bamboo=bamboo(113)
	meshes.Arch=arch(127)

	meshes.Palm=palm(19)
	# Distant proxies: a single soft crown and trunk instead of a flat card.
	meshes.Woodlot=broadleaf(5,{"h":1.08,"cy":.66,"r":Vector3(.3,.38,.26),"clusters":1,"coarse":true,"dark":Color("23391e"),"light":Color("5e7a3c"),"bark":Color("4a3e34"),"thick":.035})
	meshes.Drylot=broadleaf(6,{"h":1.08,"cy":.7,"r":Vector3(.3,.2,.28),"clusters":1,"coarse":true,"dark":Color("50552c"),"light":Color("9a9450"),"bark":Color("5a4634"),"thick":.035,"flat":true})

## Sandstone arch: two weathered legs joined by a span, banded like the cliffs around it.
static func arch(seed_value):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps=14
	var prev=[]
	for k in steps+1:
		var a=PI*k/steps
		var c=Vector3(cos(a)*.42,sin(a)*.62,0.)
		var thick=.12+.06*(1.-sin(a))+rng.randf_range(-.01,.01)
		var ring=[]
		for j in 6:
			var b=TAU*j/6.
			var outward=Vector3(cos(a),sin(a),0.)
			var off=outward*cos(b)*thick+Vector3(0,0,1)*sin(b)*thick*1.3
			ring.append([c+off,(outward*cos(b)+Vector3(0,0,1)*sin(b)).normalized(),Color("b5653a").lerp(Color("e0a06a"),.5+.5*sin(c.y*30.+j))])
		if prev:
			for j in 6:
				var j2=(j+1)%6
				for q in [prev[j],ring[j],ring[j2],prev[j],ring[j2],prev[j2]]:
					st.set_normal(q[1])
					st.set_color(q[2].srgb_to_linear())
					st.add_vertex(q[0]-Vector3(0,.06,0))
		prev=ring
	return st.commit()
