extends SceneTree
## Repeatable renderer checks. Standalone simulation, never touches campaign saves.
func _initialize():
	call_deferred("run")
func run():
	var full="--gallery" in OS.get_cmdline_user_args()
	var name=OS.get_environment("SERIES")
	if not name:name="views"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://"+name))
	root.size=Vector2i(1280,720) if full else Vector2i(1024,576)
	var g=preload("res://src/globe.gd").new()
	root.add_child(g)
	var sim=preload("res://src/simulation.gd").new()
	var seed_no=int(OS.get_environment("WORLD")) if OS.get_environment("WORLD") else 78
	sim.setup(seed_no,0,1)
	g.sim=sim
	g.w=sim.world
	g.title=false
	g.cycle=false
	g.set_fronts(sim.skies.packed_empty())
	sim.p.tech.append("Fire")
	sim.found(sim.units[0])
	var home=sim.p.home
	var cells=g.w.tiles
	print("home ", home," ",cells[home].bio, " ",cells[home].height)
	var best={}
	var values={}
	for i in cells.size():
		var t=cells[i]
		var key=t.kind+"-"+t.bio if t.kind=="Mountains" else (t.kind if t.kind=="Volcano" else t.bio)
		var score=t.height if t.kind=="Mountains" else 0.
		for a in t.adj:
			var q=cells[a]
			if q.bio==t.bio:score+=.2
			if t.kind==q.kind:score+=.15
		for k in [key,"River" if t.river>=0 else "","Coast" if t.form=="Coast" else ""]:
			if k=="":continue
			var v=score if k==key else (t.flow if k=="River" else t.height)
			if v>values.get(k,-10):
				best[k]=i
				values[k]=v
	print(best)
	var start=Time.get_ticks_msec()
	g.rebuild()
	print("Build ms ",Time.get_ticks_msec()-start)
	g.focus(home,true)
	g.range_now=4.5
	g.distance=4.5
	await shot(name,"Frontier")
	for i in cells.size():
		sim.p.seen[i]=true
		sim.p.vision[i]=true
	g.rebuild()
	best["Camp"]=home
	best["World"]=home
	best["Night"]=home
	var views=["Camp","Mountains-Desert","Mountains-Ice","Mountains-Forest","River","World"]
	if full:views+=["Mountains-Taiga","Mountains-Tundra","Mountains-Jungle","Mountains-Grassland","Mountains-Savannah","Volcano","Forest","Grassland","Desert","Tundra","Jungle","Wetland","Coast","Night","Taiga","Steppe","Savannah","Coral reef","Sea ice"]
	# VIEWS=Camp,River captures a chosen subset; RANGE=1.9 moves the camera in or out.
	if OS.get_environment("VIEWS"):views=Array(OS.get_environment("VIEWS").split(","))
	for k in views:
		if not best.has(k):continue
		g.focus(best[k],true)
		g.range_now=26. if k=="World" else (2.25 if k in ["Camp","Night"] else 4.35)
		if OS.get_environment("RANGE") and k!="World":g.range_now=float(OS.get_environment("RANGE"))
		g.distance=g.range_now
		g.night_override=1. if k=="Night" else 0.
		g.phase=0.
		await shot(name,k)
	if full:
		g.night_override=-1.
		g.focus(home,true)
		g.distance=2.6
		g.range_now=g.distance
		for key in {"Sunrise":-1.28,"Golden":1.28,"Dusk":1.67}:
			g.fixed_hour={"Sunrise":-1.28,"Golden":1.28,"Dusk":1.67}[key]
			await shot(name,key)
		g.fixed_hour=.7
		g.range_now=3.4
		g.distance=3.4
		for tech in ["Agriculture","Metallurgy","Iron","Scientific Method","Computers","Interstellar Propulsion","Galactic Charter"]:
			sim.p.tech.append(tech)
			sim.cities[0].pop+=3
			g.refresh_units()
			if tech in ["Agriculture","Iron","Computers","Galactic Charter"]:await shot(name,tech.replace(" ","_"))
		g.distance=5.
		g.range_now=5.
		for kind in ["Storm","Snow"]:
			var i=best["Taiga"] if kind=="Snow" else home
			g.focus(i,true)
			sim.skies.fronts=[{"p":cells[i].p,"r":.17,"kind":kind}]
			g.set_fronts(sim.skies.packed())
			await shot(name,kind)
	print("Peak static MB ",Performance.get_monitor(Performance.MEMORY_STATIC_MAX)/1048576.)
	quit()
func shot(folder,k):
	var start=Time.get_ticks_msec()
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://%s/%s.png"%[folder,k])
	print(k," capture ms ",Time.get_ticks_msec()-start," draw calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
