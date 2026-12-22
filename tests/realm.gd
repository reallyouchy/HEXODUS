extends SceneTree
## Photographs of the built world on real terrain. SHOW picks a group: wonders, infra, cities, beasts, res.
func _initialize():
	call_deferred("run")
var g
var sim
func run():
	var show=OS.get_environment("SHOW")
	var only=Array(OS.get_environment("ONLY").split(",",false))
	var name="realm_"+show
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://"+name))
	root.size=Vector2i(960,540)
	g=preload("res://src/globe.gd").new()
	root.add_child(g)
	sim=preload("res://src/simulation.gd").new()
	sim.setup(int(OS.get_environment("WORLD")) if OS.get_environment("WORLD") else 78,0,1)
	var W=sim.Works
	g.sim=sim
	g.w=sim.world
	g.title=false
	g.cycle=false
	g.set_fronts(sim.skies.packed_empty())
	sim.p.tech.append("Fire")
	sim.found(sim.units[0])
	if OS.get_environment("QUALITY"):g.set_quality(int(OS.get_environment("QUALITY")))
	for p in sim.players:
		p.age=int(OS.get_environment("AGE")) if OS.get_environment("AGE") else 4
		p.tech=sim.lore.order.duplicate()
	for i in sim.world.tiles.size():
		sim.p.seen[i]=true
		sim.p.vision[i]=true
	var tiles=sim.world.tiles
	var used={}
	var shots=[]
	var list={"wonders":W.SITES,"infra":W.INFRA,"res":W.RES,"beasts":sim.Wildlife.KINDS,"cities":{"3":3,"7":7,"14":14,"26":26,"40":40},"nature":sim.Planet.NATURALS.map(func(e):return e[1])}[show]
	if show=="beasts":sim.beasts.clear()
	var n=0
	for k in list:
		if only and not k in only:continue
		var found=-1
		var step=0
		for j in tiles.size():
			var i=(j*487+n*911)%tiles.size()
			var t=tiles[i]
			if show=="nature":
				if t.get("natural","")==k and t.wonder_center==i:
					found=i
					break
				continue
			if used.has(i) or absf(t.p.y)>.82 or t.has("natural_id") or sim.city_at(i):continue
			var ok=false
			if show=="wonders":
				var rule=W.SITES[k].duplicate(true)
				rule.erase("city")
				ok=W.suits(sim,i,rule)==""
			elif show=="infra":
				if W.INFRA[k].has("res") or (W.INFRA[k].get("water",false)):
					ok=t.water==W.INFRA[k].get("water",false) and t.kind!="Lake" and t.bio not in ["Sea ice","Abyss"] and t.kind not in ["Mountains","Volcano"]
					if ok:t.res=W.INFRA[k].res[0]
				ok=W.suits(sim,i,W.INFRA[k])=="" and (OS.get_environment("KIND")=="" or t.kind==OS.get_environment("KIND")) and (OS.get_environment("HOT")=="" or t.heat>.74 and t.wet>.52)
			elif show=="res":ok=t.res==k
			elif show=="beasts":ok=sim.Wildlife.fits(sim,k,i)
			elif show=="cities":ok=not t.water and t.kind in ["Plains","Hills"] and t.heat>.32 and t.adj.all(func(a):return not used.has(a))
			if ok:
				found=i
				break
		if found<0:
			print("no site for ",k)
			continue
		n+=1
		used[found]=true
		var t=tiles[found]
		if show=="wonders":
			t.wonder=k
			t.owner=0
		elif show=="infra":
			t.owner=0
			if W.INFRA[k].get("link",false):
				t.road=k
				for a in t.adj.slice(0,3):if not tiles[a].water:tiles[a].road=k
			else:t.improvement=k
		elif show=="beasts":sim.Wildlife.add(sim,k,found)
		elif show=="cities":
			var u=sim.spawn(0,"Settler",found)
			t.owner=-1
			u.mp=2
			print(k," ",sim.found(u))
			var c=sim.cities[-1]
			c.pop=int(k)
			c.built=["Granary","Library","Market"]
			if c.pop>6:c.built+=["Temple","Workshop","City walls","Barracks","Garden","Theater"]
			if c.pop>12:c.built+=["University","Aqueduct","Bathhouse","Courthouse","Harbor"]
			if c.pop>24:
				c.built+=["Factory","Museum","Bank","Hospital","Train station","Park"]
			for a in t.adj:tiles[a].owner=0
			if c.pop>24:W.urbanize(sim,c,W.core_choice(sim,c))
			var spare=t.adj.filter(func(a):return W.suits(sim,a,W.INFRA.Farm)=="" and not tiles[a].has("urban"))
			for a in spare.slice(0,2):tiles[a].improvement="Farm"
			for a in spare.slice(2,3):tiles[a].improvement="Pasture"
			for a in t.adj:tiles[a].road="Road"
		shots.append([k,found])
	sim.work_cache.clear()
	var start=Time.get_ticks_msec()
	g.rebuild()
	print("rebuild ms ",Time.get_ticks_msec()-start)
	start=Time.get_ticks_msec()
	g.scape.reset()
	g.scape.refresh()
	print("townscape ms ",Time.get_ticks_msec()-start)
	var r=float(OS.get_environment("RANGE")) if OS.get_environment("RANGE") else (3.0 if show=="cities" else 2.1)
	for e in shots:
		g.focus(e[1],true)
		g.range_now=r
		g.distance=r
		g.night_override=float(OS.get_environment("NIGHT")) if OS.get_environment("NIGHT") else (1. if e[0]=="Polar Auroras" else 0.)
		if not OS.get_environment("COARSE"):
			for i in 3:await process_frame
			for q in 400:
				g.refine(60000)
				if g.fine_job==null and q>90:break
		for i in 2:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://%s/%s.png"%[name,e[0]])
		print(e[0]," ",tiles[e[1]].bio," ",tiles[e[1]].kind," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tris ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
