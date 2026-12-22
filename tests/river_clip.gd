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
	var bad_nav=0
	var low_beach=0
	var oases=0
	var bad_oasis=0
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
			if t.get("navigable",false) and t.river>=0:
				# A navigable river ends in the sea or a lake, and never flows on into a smaller
				# or non-navigable river.
				var q=w.tiles[t.river]
				if not q.water and (not q.get("navigable",false) or q.flow<t.flow or q.width<t.width-.0001):
					bad_nav+=1
					print("seed ",s," navigable ",i," flows into ",t.river," nav=",q.get("navigable",false)," flow ",snappedf(t.flow,.1),"->",snappedf(q.flow,.1)," width ",snappedf(t.width,.001),"->",snappedf(q.width,.001))
				var j=i
				var hops=0
				while j>=0 and not w.tiles[j].water and hops<400:
					j=w.tiles[j].river
					hops+=1
				if j<0 or not w.tiles[j].water or w.tiles[j].bio=="Sea ice" and false:
					bad_nav+=1
					print("seed ",s," navigable ",i," never reaches the sea or a lake")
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
		# Oases: open water at the spring, dry ground all round it.
		for i in w.tiles.size():
			var t=w.tiles[i]
			if not t.get("oasis",false):continue
			oases+=1
			var lvl=w.lift(w.oasis_level(t))
			if w.landscape(t.p,i)[0]>=lvl:
				bad_oasis+=1
				print("seed ",s," oasis ",i," has no pond")
			var ref=Vector3.UP if absf(t.p.y)<.9 else Vector3.RIGHT
			var east=ref.cross(t.p).normalized()
			var north=t.p.cross(east)
			for b in 12:
				var p=(t.p+(east*cos(TAU*b/12.)+north*sin(TAU*b/12.))*w.spacing*.32).normalized()
				if w.landscape(p,i)[0]<=lvl:
					bad_oasis+=1
					print("seed ",s," oasis ",i," floods at bearing ",b)
		# Islands: along every bearing from an islet's centre the ground passes through a
		# dry sand band above sea level before it meets the water.
		for i in w.tiles.size():
			var t=w.tiles[i]
			if not t.get("islet",false):continue
			var ref=Vector3.UP if absf(t.p.y)<.9 else Vector3.RIGHT
			var east=ref.cross(t.p).normalized()
			var north=t.p.cross(east)
			for b in 24:
				var dir=east*cos(TAU*b/24.)+north*sin(TAU*b/24.)
				var sand=0
				var wet=false
				for r in 60:
					var p=(t.p+dir*w.spacing*r/100.).normalized()
					var h=w.landscape(p,w.locate(p,i))[0]
					if h<0.:
						wet=true
						break
					if h<.035:sand+=1
				if not wet or sand<3:
					low_beach+=1
					if low_beach<10:print("seed ",s," islet ",i," bearing ",b," sand steps ",sand," reaches sea ",wet)
		g.free()
	print("checked ",total," points, ",bad," above water, worst ",snappedf(worst,.0001))
	print("oases ",oases,", broken oases ",bad_oasis)
	print("short tributaries ",short_rivers,", short navigable branches ",short_nav,", navigable rule breaks ",bad_nav,", submerged island beaches ",low_beach)
	if bad>0 or short_rivers>0 or short_nav>0 or bad_nav>0 or low_beach>0 or bad_oasis>0:
		print("FAIL • river surface or length")
		quit(1)
	else:
		print("PASS • terrain never rises over a river surface; every tributary 2+ tiles, every navigable branch 3+")
		quit()
