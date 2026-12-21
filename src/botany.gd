extends RefCounted
## Near-field silhouettes. Each species shares one mesh across all instances.
static func face(st,a,b,c,tint,soft=false):
	var normal=(b-a).cross(c-a).normalized()
	if normal.y<0.:normal=-normal
	st.set_color(tint.srgb_to_linear())
	for p in [a,b,c]:
		# Soft boughs: blend each corner's facet normal with the cone's outward direction.
		var n=normal
		if soft:n=(normal*.35+(Vector3(p.x,0.,p.z).normalized()*.8+Vector3.UP*.55)).normalized()
		st.set_normal(n)
		st.add_vertex(p)

static func conifer(seed_value,height,radius,dark,light):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var a=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/6.)*.033-Vector3.UP*.12
		var b=a.rotated(Vector3.UP,TAU/6.)
		face(st,a,b,Vector3.UP*height,Color("634337")*rng.randf_range(.75,1.08))
	# Offset whorls of folded boughs, with deep shade below the branch tips.
	for row in 10:
		var f=row/10.
		var count=9-int(f*4.)
		var r=radius*pow(1.-f,.74)
		var stem=Vector3.UP*height*(.29+.68*f)
		for j in count:
			var direction=Vector3.RIGHT.rotated(Vector3.UP,TAU*(j+rng.randf_range(-.16,.16))/count+row*2.4)
			var side=direction.cross(Vector3.UP)*r*rng.randf_range(.26,.47)
			var tip=stem+direction*r*rng.randf_range(.73,1.13)-Vector3.UP*r*rng.randf_range(.17,.57)
			var shoulder=stem.lerp(tip,.69)-Vector3.UP*r*.19
			var ridge=stem+Vector3.UP*(.063+.34*r)
			var tint=dark.lerp(light,clampf(.62*f+rng.randf_range(-.18,.42),0.,1.))
			face(st,ridge,shoulder+side,tip,tint,true)
			face(st,ridge,tip,shoulder-side,tint.darkened(.13),true)
			face(st,shoulder-side,tip,shoulder+side,tint.darkened(.37),true)
	return st.commit()

static func flowers(seed_value,tint):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 16:
		var radial=Vector3.RIGHT.rotated(Vector3.UP,TAU*rng.randf())
		var side=radial.cross(Vector3.UP)
		var base=radial*rng.randf_range(.05,.94)-Vector3.UP*.09
		var top=base+Vector3.UP*rng.randf_range(.26,.56)+radial*.076
		face(st,base-side*.022,base+side*.022,top,Color("719246"))
		face(st,base,base+radial*.14+Vector3.UP*.21,base+Vector3.UP*.17,Color("96a849"))
		var hue=tint.lerp(Color("fff3ce"),rng.randf_range(0.,.36))
		for across in [side,radial]:
			face(st,top-across*.048,top+across*.048,top+Vector3.UP*.124,hue)
			face(st,top-across*.048,top+across*.048,top-Vector3.UP*.056,hue.darkened(.17))
	return st.commit()

static func add_species(meshes):
	meshes.Fir=conifer(37,1.46,.285,Color("103732"),Color("477348"))
	meshes.Sprig=conifer(64,1.27,.33,Color("132f35"),Color("507770"))
	meshes.Cedar=conifer(88,1.23,.36,Color("253b24"),Color("798f48"))
	meshes.Fireweed=flowers(14,Color("e44887"))
	meshes.Lupine=flowers(27,Color("9266cd"))
	meshes.Yarrow=flowers(53,Color("ffbb34"))
