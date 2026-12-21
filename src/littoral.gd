extends RefCounted
const Botany=preload("res://src/botany.gd")
const MARINE=["Mangroves","Seagrass","Estuary","Kelp forest","Coral reef"]
const MESHES=["RibbonGrass","Oarweed","Staghorn","PlateCoral"]
static func grow(meshes):
	for kind in MESHES:
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rng=RandomNumberGenerator.new()
		rng.seed=hash(kind)
		for i in (13 if kind=="RibbonGrass" else 7):
			var dir=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
			var side=dir.cross(Vector3.UP)
			var p=dir*rng.randf_range(.02,.42)-Vector3.UP*.08
			var length=rng.randf_range(.54,1.12)
			if kind=="PlateCoral":
				var center=p+Vector3.UP*(.22+i*.082)
				var radius=rng.randf_range(.17,.43)
				for j in 10:
					var a=center+dir.rotated(Vector3.UP,j*TAU/10.)*radius+Vector3.UP*.068
					var b=center+dir.rotated(Vector3.UP,(j+1)*TAU/10.)*radius+Vector3.UP*.068
					Botany.face(st,center,a,b,Color("ef9276"))
					Botany.face(st,p,a,b,Color("b7565b"))
			elif kind=="Staghorn":
				var tip=p+Vector3.UP*length+dir*.26
				branch(st,p,tip,.078,Color("cc7043"))
				for sign_x in [-1,1]:
					var joint=p.lerp(tip,.54)
					branch(st,joint,joint+side*.19*sign_x+Vector3.UP*.39,.045,Color("ffd294"))
			else:
				var tall=kind=="Oarweed"
				var leaf=Color("808535") if tall else Color("53ae6d")
				var half=side*(.069 if tall else .033)
				var last=p
				var width=half
				for j in range(1,6):
					var f=j*.2
					var end=p+Vector3.UP*length*f+dir*(.24*f+.064*sin(f*7.))+Vector3.RIGHT*f*f*.31
					var tip=half*(1.-pow(f,4.))
					var tint=leaf.darkened((1.-f)*.52)
					Botany.face(st,last-width,last+width,end-tip,tint)
					if j<5:Botany.face(st,last+width,end+tip,end-tip,tint.lightened(.09))
					if tall and j<5:Botany.face(st,last,end,end+side*.29*(-1 if j%2 else 1)+Vector3.UP*.11,tint)
					last=end
					width=tip
		meshes[kind]=st.commit()

static func branch(st,p,q,r,color):
	for j in 4:
		var a=Vector3.RIGHT.rotated(Vector3.UP,j*PI*.5)*r
		var b=a.rotated(Vector3.UP,PI*.5)
		Botany.face(st,p+a,p+b,q+a*.43,color)
		Botany.face(st,p+b,q+b*.43,q+a*.43,color.lightened(.18))
		Botany.face(st,q,q+a*.43,q+b*.43,Color("fff2c0"))

static func bed(g,id,rng):
	var w=g.w
	var t=w.tiles[id]
	var roots=t.bio=="Mangroves"
	var result=[]
	var banks=t.adj.filter(func(j):return not w.tiles[j].water)
	var counts={"Mangroves":44,"Coral reef":30,"Seagrass":56,"Kelp forest":38,"Estuary":36}
	for n in counts[t.bio]:
		var angle=rng.randf()*TAU
		var v=(t.p+g.pose(t.p)*Vector3(cos(angle),0,sin(angle))*w.spacing*.48*sqrt(rng.randf())).normalized()
		if roots:
			if not banks:continue
			var toward=w.tiles[banks[n%banks.size()]].p
			var offset=t.p.cross(toward).normalized()*rng.randf_range(-.24,.24)*w.spacing
			var low=0.
			var high=.89
			for j in 5:
				var f=(low+high)*.5
				var test=(t.p.lerp(toward,f)+offset).normalized()
				if w.landscape(test,w.locate(test,id))[0]<-.006:low=f
				else:high=f
			v=(t.p.lerp(toward,maxf(.08,low-rng.randf()*.12))+offset).normalized()
		var height=w.landscape(v,w.locate(v,id))[0]
		if height>-.002 or height<(-.076 if roots else -.16):continue
		var species="RibbonGrass"
		if roots:species="Mangrove"
		elif t.bio=="Coral reef":species="Staghorn" if n%3 else "PlateCoral"
		elif t.bio=="Kelp forest":species="Oarweed"
		var size=rng.randf_range(.048,.098)*g.cell_scale()
		var y=minf(-height*.94,size*.79)
		if roots:y=size*1.17-height
		elif species=="Oarweed":y=-height*rng.randf_range(.82,1.04)
		elif species=="RibbonGrass":y=minf(y,.048)
		var tr=Transform3D(g.pose(v)*Basis(Vector3.UP,angle)*Basis.from_scale(Vector3(size,y,size)),v*(g.R+height))
		result.append([species,tr,v.distance_to(t.p)/w.spacing])
	return result
