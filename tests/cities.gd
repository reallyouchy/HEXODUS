extends SceneTree
## City stores and bills, residents and jobs, merchants, treasures, captives, pillage and holy cities.
const Sim=preload("res://src/simulation.gd")
func _initialize():call_deferred("run")

func run():
	var sim=Sim.new()
	sim.setup(78,0,1,{"minors":0})
	var p=sim.p
	p.tech.append("Fire")
	assert(sim.found(sim.units[0])=="")
	var c=sim.towns(0)[0]
	assert(sim.camp_left(c)==sim.FIRESIDE)
	p.tech.append("Shelter")
	assert(sim.camp_left(c)==sim.NOMAD)
	p.tech=sim.TREE.reduce(func(a,b):return a+b,[])
	# Agriculture alone does not make a village. A farm does.
	assert(sim.camp_left(c)==sim.NOMAD and sim.stage(c)==0 and sim.allowed("Hunter-gatherer",c) and not sim.allowed("Settler",c))
	var plot=sim.improve_sites(c,"Farm")[0]
	sim.world.tiles[plot].improvement="Farm"
	sim.take_root(c)
	assert(sim.camp_left(c)==-1 and sim.stage(c)==1 and sim.allowed("Settler",c))
	sim.world.tiles[plot].improvement=""
	# Bills come out of the common stockpile, and labor waits for them.
	for k in p.stock:sim.stash(p,k,0)
	c.prod=500
	c.job="Library"
	sim.produce(c)
	assert(c.job=="Library" and "Library" not in c.built)
	for k in sim.bill("Library"):sim.stash(p,k,sim.bill("Library")[k])
	sim.produce(c)
	assert("Library" in c.built and p.stock.Stone==0)
	p.stock.Gold=9999
	assert(sim.buy_check(c,"Stonehenge")!="" and not sim.allowed("Hunter-gatherer",c) and not sim.allowed("Catapult",c))
	# Residents: pins hold, the rest follow the focus, nobody works twice.
	c.pop=5
	c.built.append_array(["Workshop","Market"])
	sim.pin_desk(c,"Library")
	var spot=sim.territory(c).filter(func(i):return i!=c.at and sim.world.tiles[i].kind not in ["Mountains","Volcano"])[0]
	sim.pin_tile(c,spot)
	for k in sim.FOCUS:
		c.focus=k
		var a=sim.assign(c)
		assert(spot in a.tiles and a.desks.Library>=1)
		assert(a.tiles.size()+a.idle+a.desks.values().reduce(func(x,y):return x+y,0)==5)
	sim.pin_desk(c,"Library",false)
	sim.pin_tile(c,spot)
	assert(sim.pins(c)==0)
	# Farms follow the year.
	var field=null
	for t in sim.world.tiles:if not t.water and t.kind=="Plains" and t.bio=="Grassland" and absf(t.p.y)>.5:field=t
	field.improvement="Farm"
	var year=[]
	for s in 4:
		sim.turn=s*8+4
		year.append(sim.food_yield(field))
	print("field by season ",year)
	assert(year.max()>year.min())
	sim.turn=2
	# A merchant pays only when it returns.
	var f=sim.players[1]
	var gate=sim.world.patch(c.at,5).filter(func(i):return sim.world.near(i,c.at)>3 and sim.can_settle(i) if sim.has_method("can_settle") else sim.world.near(i,c.at)>3 and not sim.world.tiles[i].water and sim.world.tiles[i].kind=="Plains")
	var d=null
	for i in gate:
		if sim.lane_path(c,{"at":i}).is_empty():continue
		sim.active=1
		sim.p=f
		var s=sim.units.filter(func(u):return u.owner==1)[0]
		s.at=i
		s.mp=2
		f.tech=p.tech.duplicate()
		if sim.found(s)=="":d=sim.towns(1)[0]
		sim.active=0
		sim.p=p
		if d:break
	assert(d)
	sim.see(p,d.at,1)
	var m=sim.spawn(0,"Merchant",c.at)
	assert(sim.Trade.establish(sim,m,d.at)=="" and 1 in p.routes and 0 in f.routes)
	var gold=p.stock.Gold
	var turns=0
	while m.trade.trips==0 and turns<40:
		assert(p.stock.Gold==gold)
		sim.Trade.advance(sim,m)
		turns+=1
	print("trade: %d tiles, %d turns, +%d gold"%[m.trade.path.size()-1,turns,p.stock.Gold-gold])
	assert(m.at==c.at and p.stock.Gold>gold and turns>1)
	assert(m.trade.path.any(func(i):return sim.world.tiles[i].get("road","")!=""))
	# Treasures take fitting slots.
	c.built.append_array(["Museum","Theater"])
	p.people=["Ludwig van Beethoven","Katsushika Hokusai"]
	while p.people:sim.use_person(p.people[0])
	assert("Ode to Joy" in c.works+p.works and "The Great Wave" in c.works+p.works and sim.unveiled.size()==5)
	for k in sim.Treasures.ITEMS:assert(ResourceLoader.exists(sim.Treasures.picture(k)),k)
	for k in sim.Treasures.SONGS.values():assert(ResourceLoader.exists("res://audio/%s.ogg"%k),k)
	for id in sim.world.tiles.size():p.seen[id]=true
	# Archeologists dig where the ancients raised something on purpose: a mound, long after it was left.
	assert(sim.Treasures.sites(sim,p,"Archeologist").is_empty())
	if not sim.has("Archeology"):p.tech.append("Archeology")
	var ruin=range(sim.world.tiles.size()).filter(func(i):return sim.world.tiles[i].kind=="Plains" and sim.world.tiles[i].owner<0 and not sim.city_at(i) and not sim.post_at(i))[0]
	sim.world.tiles[ruin].strata=[{"what":"Earth mound","trade":"faith","age":0,"from":0,"turn":sim.turn-30,"who":0,"how":"left","size":1,"gov":"","faith":""}]
	p.age=maxi(p.age,1)
	var digs=sim.Treasures.sites(sim,p,"Archeologist")
	print("dig sites ",digs.size()," fossils ",sim.Treasures.sites(sim,p,"Paleontologist").size())
	var digger=sim.spawn(0,"Archeologist",digs[0])
	digger.mp=2
	assert(sim.Treasures.excavate(sim,digger)=="" and sim.Treasures.excavate(sim,digger)!="")
	# War: civilians are taken, land is pillaged, routes end.
	p.people.append("Zoroaster")
	sim.use_person("Zoroaster",sim.Faiths.open_beliefs(p)[0])
	assert(sim.holy_city(0)==c)
	sim.diplomacy(1,"Declare war")
	assert(1 in p.war and not m.has("trade"))
	var near=sim.world.tiles[d.at].adj.filter(func(i):return not sim.world.tiles[i].water and sim.world.tiles[i].kind=="Plains")
	var prey=sim.spawn(1,"Settler",near[0])
	var legion=sim.spawn(0,"Riflemen",sim.world.tiles[near[0]].adj.filter(func(i):return i!=d.at and not sim.world.tiles[i].water)[0])
	legion.mp=3
	assert(sim.attack(legion,prey,false)=="" and prey.owner==0 and prey.hp==100)
	sim.world.tiles[legion.at].improvement="Farm"
	sim.world.tiles[legion.at].owner=1
	legion.mp=2
	assert(sim.pillage(legion)=="" and sim.world.tiles[legion.at].improvement=="")
	var copy=Sim.new()
	assert(copy.from_bytes(sim.to_bytes()) and p.stock.keys().all(func(k):return copy.players[0].stock[k]==p.stock[k]) and copy.cities[0].holy==0)
	# Relics need a faith and count in any order.
	var faith=p.faith
	var had=sim.legends.keys().filter(func(k):return sim.Treasures.kind(k)=="Relic")
	for k in had:sim.legends.erase(k)
	p.relics=[]
	p.faith=""
	sim.great_people()
	assert(p.relics.is_empty() and not sim.legends.has("Dead Sea Scrolls"))
	# Each relic asks for three things, in any order, and they need not all hold at once.
	p.faith=faith if faith else "Sun"
	p.tech.append("Theology")
	if "Library" not in c.built:c.built.append("Library")
	c.faith.clear()
	sim.great_people()
	assert(p.relic_deeds["Dead Sea Scrolls"].count(true)==2 and "Dead Sea Scrolls" not in p.relics)
	c.faith[0]=5
	var follow=c.duplicate(true)
	follow.at=d.at
	follow.pop=5
	sim.cities.append(follow)
	sim.great_people()
	sim.cities.erase(follow)
	assert("Dead Sea Scrolls" in p.relics and sim.legends["Dead Sea Scrolls"]==0)
	assert(not sim.legends.has("Mask of Pakal") or sim.world.tiles.any(func(t):return t.has("digs")))
	# Sight from a town follows the ground.
	var ground=sim.world.tiles[c.at]
	var seen={}
	for look in [["Plains","Grassland",3],["Hills","Grassland",4],["Plains","Jungle",2]]:
		ground.kind=look[0]
		ground.bio=look[1]
		assert(sim.town_sight(c)==look[2])
		p.vision.clear()
		sim.see_town(p,c)
		assert(ground.adj.all(func(i):return p.vision.has(i)))
		seen[look[2]]=p.vision.size()
	assert(seen[4]>seen[3] and seen[3]>=seen[2])
	print("PASS • stores, residents, seasons, merchants, treasures, captives, pillage and holy cities")
	quit()
