extends SceneTree
## Every unit can be raised by someone, has a model, and does its job. Fighters are ordered through the same
## call a click on the map makes.
const Sim=preload("res://src/simulation.gd")
func _initialize():call_deferred("run")
var bad=[]
func check(ok,what):
	if not ok:bad.append(what)

func run():
	var sim=Sim.new()
	sim.setup(78,0,1,{"minors":0})
	var p=sim.p
	for f in sim.players:f.tech=sim.lore.order.duplicate()
	for u in sim.units.duplicate():
		if u.kind!="Hunter-gatherer" or u.owner>1:sim.units.erase(u)
	var tiles=sim.world.tiles
	# A coastal home, and a rival city four tiles off across open ground.
	var spot=-1
	var foe_at=-1
	for i in tiles.size():
		var t=tiles[i]
		if t.water or t.kind!="Plains" or absf(t.p.y)>.7 or not t.adj.any(func(a):return tiles[a].water and tiles[a].kind!="Lake"):continue
		for j in sim.world.patch(i,5):
			if sim.world.near(i,j)>3.4 and sim.world.near(i,j)<5.2 and not tiles[j].water and tiles[j].kind=="Plains" and tiles[j].adj.any(func(a):return tiles[a].water and tiles[a].kind!="Lake"):foe_at=j
		if foe_at>=0:
			spot=i
			break
	assert(spot>=0)
	sim.cities.clear()
	sim.posts.clear()
	for t in tiles:t.owner=-1
	var hunters=[sim.units.filter(func(u):return u.owner==0)[0],sim.units.filter(func(u):return u.owner==1)[0]]
	for k in 2:
		sim.active=k
		sim.p=sim.players[k]
		hunters[k].at=[spot,foe_at][k]
		hunters[k].mp=2
		var why=sim.found(hunters[k])
		if why!="":
			print("FAIL could not found: ",why)
			quit(1)
			return
	sim.active=0
	sim.p=p
	var c=sim.towns(0)[0]
	var d=sim.towns(1)[0]
	c.pop=20
	c.camp=false
	c.roving=false
	c.built=sim.BUILD.keys().filter(func(k):return k not in sim.WONDERS)
	p.faith="Way of Test"
	sim.diplomacy(1,"Declare war")
	assert(1 in p.war)
	for i in tiles.size():p.seen[i]=true
	var raised=0
	var pit=sim.world.patch(c.at,3).filter(func(i):return tiles[i].owner==0 and not tiles[i].water and i!=c.at and i!=d.at)[0]
	for k in sim.UNITS:
		var spec=sim.UNITS[k]
		tiles[pit].improvement="Airport" if sim.airborne(k) else "Missile silo"
		if k=="Atomic bomb":sim.spawn(0,"Bomber",c.at)
		if spec[0]!="Never" and spec[0]!="":check(spec[0] in sim.lore.order,k+": unknown technology "+spec[0])
		for m in sim.bill(k):check(m in p.stock,k+": unknown material "+m)
		# Raise it where its people and time allow.
		var home=p.civ
		for q in sim.CIVS.size():if sim.CIVS[q][4]==k or sim.NATIONAL.get(k,"")==sim.CIVS[q][0]:p.civ=q
		if not sim.obsolete(k) and k!="Great person":
			# Troops of a faith or of a city state answer only to those who hold them.
			if sim.Faiths.UNITS.has(k):p.holy=k
			if sim.Clans.teacher(k)>=0:sim.posts=[{"id":99,"type":"Envoy","trait":sim.Clans.teacher(k),"overlord":0,"at":-1,"label":"Teacher"}]
			# Bands set out only from a people that still wanders.
			c.roving=k=="Hunter-gatherer"
			var ok=sim.allowed(k,c)
			c.roving=false
			sim.posts.clear()
			check(ok or sim.Instead.camp_unit(k) or sim.Instead.replaced(sim,p,k),k+": no city can build it")
			if ok:
				for m in sim.bill(k):sim.gain(p,m,sim.bill(k)[m]+2,c)
				var n=sim.units.size()
				check(sim.complete_item(c,k) and sim.units.size()==n+1,k+": production did not deliver it")
				sim.units=sim.units.filter(func(u):return u.owner!=0)
				raised+=1
		p.civ=home
		if spec[2]<=0:continue
		# Strike a unit, then a city, as far away as its reach allows.
		for aim in ["unit","city"]:
			sim.units.clear()
			d.owner=1
			d.hp=60
			d.armor=0
			d.pop=10
			# Bands hunt animals and attack nobody.
			if k in sim.CIVIL:continue
			var far=clampi(spec[3],1,4)
			var u=null
			for from in sim.world.patch(d.at,far):
				var away=sim.world.near(from,d.at)
				if from==d.at or away>far+.4 or (far>1 and away<1.5):continue
				var wet=spec[7]=="Sea"
				if spec[7] in ["Air","Missile"]:
					# Air power is based in a city.
					u=sim.spawn(0,k,c.at)
					break
				if tiles[from].water!=wet or tiles[from].kind in ["Mountains","Volcano","Lake"] or from==c.at:continue
				u=sim.spawn(0,k,from)
				break
			if u==null:
				check(false,k+": nowhere to stand")
				continue
			u.mp=2
			sim.refresh_vision(p)
			var mark=null
			if aim=="unit":
				# An enemy band beside its city, or at sea for ships.
				for at in tiles[d.at].adj:
					if at!=u.at and tiles[at].water==(spec[7]=="Sea") and sim.world.near(at,u.at)<=spec[3]+.4 and sim.city_at(at)==null and tiles[at].kind not in ["Mountains","Lake"]:
						mark=sim.spawn(1,"Galley" if tiles[at].water else "Legion",at)
						break
				if mark==null:continue
				p.vision[mark.at]=true
			else:mark=d
			if k in sim.Strike.NUKES:
				if k=="Atomic bomb":check(sim.step(u,mark.at)!="",k+" flew without anything to carry it")
				sim.spawn(0,"Bomber",u.at).mp=1
			var before=mark.hp
			var pop=d.pop
			var msg=sim.step(u,mark.at)
			check(msg=="",k+" against a "+aim+": "+msg)
			check(mark.hp<before or mark.owner==0,k+" did no harm to a "+aim)
			if aim=="city" and (spec[7] in ["Air","Missile"] or sim.world.near(u.at,d.at)>1.5):check(d.owner==1 and d.hp>=1,k+" took a city from afar")
			if spec[7]=="Missile":check(u not in sim.units,k+" survived its own strike")
			if k=="Nuclear missile" and aim=="city":check(d.pop<=pop/2 and d.pollution>0,"a nuclear strike left the city unhurt")
	# Planes and missiles fly between bases.
	sim.units.clear()
	d.owner=0
	for k in sim.UNITS:
		if sim.UNITS[k][7] not in ["Air","Missile"]:continue
		var u=sim.spawn(0,k,c.at)
		u.mp=1
		check(d.at in sim.bases(u) and sim.step(u,d.at)=="" and u.at==d.at and u.mp==0,k+" cannot change base")
	# Defence and patrol: enemy aircraft are met on the way, once a turn each.
	d.owner=1
	d.hp=100
	sim.units.clear()
	tiles[pit].improvement=""
	var bomber=sim.spawn(0,"Bomber",c.at)
	var jet=sim.spawn(1,"Jet fighter",d.at)
	jet.defend=true
	bomber.mp=1
	check(sim.Strike.launch(sim,bomber,d.at)=="" and bomber.hp<100 and bomber.at==c.at,"the defender did not meet the bomber")
	bomber.mp=1
	var worn=bomber.hp
	sim.Strike.launch(sim,bomber,d.at)
	check(bomber.hp==worn,"one defender rose twice in a turn")
	sim.turn+=1
	jet.defend=false
	jet.patrol=d.at
	bomber.mp=1
	bomber.hp=10
	var bomb=sim.spawn(0,"Atomic bomb",c.at)
	bomb.mp=1
	d.pop=10
	check(sim.Strike.launch(sim,bomb,d.at)=="" and bomber not in sim.units and bomb not in sim.units and d.pop==10,"a bomber shot down still dropped its bomb")
	# Seven tiles are levelled but for wonders, and the ash goes on killing.
	bomber=sim.spawn(0,"Bomber",c.at)
	bomber.mp=1
	bomb=sim.spawn(0,"Atomic bomb",c.at)
	bomb.mp=1
	d.pop=10
	d.built=["Library","Market","Pyramids"]
	for i in tiles[d.at].adj:tiles[i].improvement="Farm"
	check(sim.Strike.launch(sim,bomb,d.at)=="" and d.pop<5 and d.built==["Pyramids"],"the blast left buildings standing")
	check(([d.at]+tiles[d.at].adj).all(func(i):return sim.Strike.hot(sim,i) and tiles[i].improvement==""),"ash does not cover seven tiles")
	var sick=sim.spawn(1,"Legion",tiles[d.at].adj[0])
	d.hp=80
	sim.Strike.smoulder(sim,sim.players[1])
	check(sick.hp<100 and d.hp<80,"the ash harmed no one")
	# Missiles may fall on empty ground.
	var stray=sim.spawn(0,"Missile",c.at)
	stray.mp=1
	var bare=sim.world.patch(c.at,3).filter(func(i):return tiles[i].owner<0 and not sim.city_at(i) and not sim.unit_at(i))[0]
	check(sim.Strike.launch(sim,stray,bare)=="" and stray not in sim.units,"a missile cannot strike open ground")
	for t in tiles:t.erase("fallout")
	# A nuclear missile needs a silo, a submarine or an aircraft.
	sim.units.clear()
	var icbm=sim.spawn(0,"Nuclear missile",c.at)
	icbm.mp=1
	check(sim.Strike.launch(sim,icbm,d.at)!="","a nuclear missile launched from nothing")
	tiles[pit].improvement="Missile silo"
	check(sim.Strike.check(sim,icbm,d.at)=="" and sim.Strike.platform(sim,icbm).by=="silo","the silo cannot launch")
	tiles[pit].improvement=""
	var sea=tiles[c.at].adj.filter(func(i):return tiles[i].water)[0]
	var sub=sim.spawn(0,"Submarine",sea)
	sub.mp=3
	check(sim.Strike.load_up(sim,icbm)=="" and icbm.at==sea,"the submarine could not load")
	var on=tiles[sea].adj.filter(func(i):return sim.can_move(sub,i) and not sim.city_at(i))
	if on:
		check(sim.step(sub,on[0])=="","the submarine cannot sail")
		sim.refresh_vision(p)
		check(icbm.at==sub.at,"the missile stayed behind")
	sub.mp=2
	icbm.mp=1
	var burn=tiles[d.at].adj[0]
	tiles[burn].improvement="Farm"
	check(sim.Strike.launch(sim,icbm,d.at)=="" and icbm not in sim.units and sub in sim.units and tiles[burn].improvement=="" and d.hp==1 and d.owner==1,"the submarine launch failed")
	sim.units.clear()
	var siege=sim.spawn(1,"Legion",tiles[c.at].adj.filter(func(i):return not tiles[i].water)[0])
	p.vision[siege.at]=true
	check(sim.bombard(c,siege.at)=="" and siege.hp<100 and sim.bombard(c,siege.at)!="","a city could not bombard once a turn")
	print("raised ",raised," of ",sim.UNITS.size())
	for b in bad:print("FAIL ",b)
	print("PASS • every unit can be raised, strikes at range and flies between bases" if bad.is_empty() else "FAILED %d"%bad.size())
	quit(int(not bad.is_empty()))
