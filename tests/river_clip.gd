extends SceneTree
## Numeric check, no rendering: along every river's whole length and width, the drawn water
## surface must stay above the drawn ground. Fails on any point where the ground rises over it.
func _init():
	var seeds=[1847,12,998]
	if OS.get_environment("SEEDS"):seeds=Array(OS.get_environment("SEEDS").split(",")).map(func(x):return int(x))
	var total=0
	var bad=0
	var worst=0.
	var short_rivers=0
	var short_nav=0
	for s in seeds:
		var w=preload("res://src/planet.gd").new()
		w.generate(s)
		var g=preload("res://src/globe.gd").new()
		g.w=w
		var incoming={}
		for t in w.tiles:
			if t.river>=0:incoming[t.river]=true
		var local=0
		# Length rules: every headwater branch, tributaries included, spans at least two
		# tiles; every navigable branch at least three.
		var fed=w.river_feeds()
		var nav_fed={}
		for i in w.tiles.size():
			var t=w.tiles[i]
			if t.get("navigable",false) and t.river>=0 and w.tiles[t.river].get("navigable",false):nav_fed[t.river]=nav_fed.get(t.river,0)+1
		for i in w.tiles.size():
			var t=w.tiles[i]
			if t.river>=0 and not fed.has(i) and not t.has("natural_id") and w.branch_length(i,fed,false)<2:
				short_rivers+=1
				print("seed ",s," short tributary at ",i)
			if t.get("navigable",false) and not nav_fed.has(i) and w.navigable_branch(i,nav_fed).size()<3:
				short_nav+=1
				print("seed ",s," short navigable branch at ",i)
		for id in w.tiles.size():
			var t=w.tiles[id]
			if t.river<0 or t.kind=="Volcano":continue
			var steps=g.river_steps(id,incoming)
			var hint=id
			for k in steps.size():
				for half in ([0.,.5] if k+1<steps.size() else [0.]):
					var a=steps[k]
					var b=steps[k+1] if half>0. else a
					var v=a[0].lerp(b[0],half).normalized()
					var side=a[1].lerp(b[1],half).normalized()
					var width=lerpf(a[2],b[2],half)
					var hl=lerpf(a[4],b[4],half)
					var hr=lerpf(a[5],b[5],half)
					if lerpf(a[6],b[6],half)<.15:continue
					for j in 9:
						var u=j/4.-1.
						var p=(v+side*u*width*.98/g.R).normalized()
						hint=w.locate(p,hint)
						var ground=w.landscape(p,hint)[0]
						var water=lerpf(hr,hl,(u+1.)*.5)
						total+=1
						if ground>water+.0005:
							bad+=1
							local+=1
							worst=maxf(worst,ground-water)
							if OS.get_environment("DEBUG") and local<40:print(id," ",t.kind," ",t.bio," out=",t.get("outlet","")," can=",t.get("canyon",false)," falls=",t.get("falls",false)," nav=",t.get("navigable",false)," k=",k," half=",half,"/",steps.size()-1," u=",u," ex=",snappedf(ground-water,.001)," q=",w.tiles[t.river].kind)
		print("seed ",s," points above water: ",local)
		g.free()
	print("checked ",total," points, ",bad," above water, worst ",snappedf(worst,.0001))
	print("short tributaries ",short_rivers,", short navigable branches ",short_nav)
	if bad>0 or short_rivers>0 or short_nav>0:
		print("FAIL • river surface or length")
		quit(1)
	else:
		print("PASS • terrain never rises over a river surface; every tributary 2+ tiles, every navigable branch 3+")
		quit()
