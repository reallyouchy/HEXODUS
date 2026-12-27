extends SceneTree
## Founding, reforming, holy units, sites, envoys and declarations of war.
func _initialize():
	var S=load("res://src/simulation.gd")
	var E=load("res://src/emblems.gd")
	var sim=S.new()
	sim.setup(78,0,1,1,{})
	var F=sim.Faiths
	for k in sim.UNITS.keys()+sim.BUILD.keys()+F.MARKS.keys()+F.SITES.keys():
		assert(E.ICONS.has(k) and load("res://art/icons/"+E.of(k)+".svg")!=null,k)
	var f=sim.p
	var u=sim.troops(0)[0]
	f.tech.append_array(["Fire","Ritual","Language"])
	assert(sim.found(u)=="")
	var c=sim.towns(0)[0]
	c.pop=6
	var before=sim.income(c)
	f.people=["Zoroaster","Nagarjuna","Mani","Laozi"]
	var rite={"mark":"The Open Eye","name":"Order of Dawn","belief":"Ora et labora","site":"Church","unit":"Zealot"}
	assert(sim.use_person("Zoroaster","",{"mark":"","name":""})!="" and "Zoroaster" in f.people)
	assert(sim.use_person("Zoroaster","",rite)=="" and f.faith=="Order of Dawn")
	c.faith={0:6}
	assert(sim.income(c)[1]>=before[1]+2)
	assert(sim.allowed("Zealot",c) and not sim.allowed("Ghazi",c) and sim.title("Sacred site")=="Church")
	# The holy city raises its shrine at once.
	assert("Sacred site" in c.built and c.holy==0)
	c.built.erase("Sacred site")
	var culture_=sim.income(c)[5]
	c.built.append("Sacred site")
	assert(sim.income(c)[5]>=culture_)
	# One belief from each tier, in order, and one in each era. Any other prophet comes only as a missionary.
	f.age=3
	assert(F.next_tier(f)==2 and sim.use_person("Nagarjuna","Almsgiving")!="")
	for k in ["Nagarjuna","Mani"]:
		assert(sim.use_person(k,F.open_beliefs(f)[0])=="",k)
		f.age+=3
	assert(f.belief.size()==3 and f.belief.map(func(b):return F.tier(b))==[1,2,3])
	f.age=6
	assert(sim.use_person("Laozi","")!="" and "Laozi" in f.people)
	for k in F.BELIEFS:
		assert(E.ICONS.has(k),k)
		f.belief=[k]
		sim.income(c);sim.health(c);sim.item_cost("Zealot")
	for k in F.UNITS:
		var v=sim.spawn(0,k,c.at)
		sim.power(v)
		if F.preacher(sim,v):
			c.faith={0:0,1:2}
			var left=F.charges(sim,v)
			assert(left>0 and sim.preach(v)=="")
			assert((v in sim.units)==(left>1),k)
		sim.units.erase(v)
	for i in range(1,4):
		sim.p=sim.players[i]
		sim.p.people=["Kabir"]
		assert(sim.use_person("Kabir")=="" and sim.p.faith!="")
	var marks=sim.players.map(func(q):return q.mark)
	for m in marks:assert(m=="" or marks.count(m)==1,str(marks))
	# An envoy waits for an answer; war is announced once.
	sim.p=sim.players[1]
	sim.stash(sim.p,"Wood",5)
	sim.p.opinion[0]=30
	sim.diplomacy(0,"Alliance")
	sim.p=f
	assert(sim.asks(0).size()==1)
	assert(sim.answer(sim.asks(0)[0],true)=="" and 1 in f.allies and sim.asks(0).is_empty())
	sim.p=sim.players[2]
	sim.send(0,"Denounce")
	sim.diplomacy(0,"Declare war")
	assert(f.war_news==[2] and sim.asks(0).is_empty())
	sim.p=f
	var twin=S.new()
	assert(twin.from_bytes(sim.to_bytes()) and twin.p.site=="Church")
	for i in 40:sim.next_turn()
	print("PASS • religion, envoys and war news")
	quit()
