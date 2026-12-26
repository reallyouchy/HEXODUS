extends SceneTree
const Sim=preload("res://src/simulation.gd")
func _init():
	var game=Sim.new()
	game.setup(78,0,2)
	var p=game.p
	var u=game.units.front()
	var site=u.at
	assert(game.found(u)!="")
	p.tech=game.TREE.reduce(func(a,b):return a+b,[])
	p.age=14
	assert(game.found(u)=="")
	var c=game.cities.front()
	# Founding uses up the band. Cities raise infrastructure themselves.
	assert(u not in game.units)
	u=game.spawn(0,"Settler",site)
	var target=-1
	for i in game.world.tiles[site].adj:
		if game.can_move(u,i) and not game.world.tiles[i].water:target=i
	assert(target>=0)
	u.mp=2
	assert(game.step(u,target)=="")
	game.units.erase(u)
	game.stash(game.p,"Wood",9)
	assert(game.improve_check(c,"Farm",target)=="" and game.complete_item(c,"Farm@%d"%target))
	assert(game.p.stock.Wood==9)
	assert(game.world.tiles[target].improvement=="Farm")
	assert(game.diplomacy(1,"Trade pact")!="")
	assert(game.offers.size()==1 and not game.has_accord(0,1,"Trade pact"))
	game.p=game.players[1]
	game.answer(game.offers.front(),true)
	assert(game.has_accord(0,1,"Trade pact"))
	game.p=p
	game.diplomacy(1,"Declare war")
	assert(not p.routes and 1 in p.war and 0 in game.players[1].war)
	var platoon=game.spawn(0,"Legion",site)
	var foe=game.spawn(1,"Spearmen",target)
	foe.hp=20
	assert(game.attack(platoon,foe,false)=="")
	assert(foe not in game.units and platoon.xp>=3)
	game.spawn(0,"Legion",site)
	assert(game.merge(platoon)=="" and platoon.force==2)
	var wing=game.spawn(1,"Air wing",target)
	wing.defend=false
	var rocket=game.spawn(0,"Missile",site)
	assert(game.attack(rocket,wing,false)=="")
	assert(wing.hp<100 and wing.hp>0 and rocket not in game.units)
	# A wing on guard rises to meet a bomber.
	wing.hp=100
	wing.defend=true
	var bomber=game.spawn(0,"Bomber",site)
	assert(game.attack(bomber,wing,false)=="" and bomber.hp<100 and wing.rose==game.turn)
	p.age=5
	game.great_people()
	assert("Zoroaster" not in p.people and p.deeds["Zoroaster"].size()==3)
	# Three finished deeds bring an offer, which the player claims or passes on.
	p.deeds["Zoroaster"]=[true,true,true]
	p.deeds["Homer"]=[true,true,true]
	game.great_people()
	assert("Zoroaster" in p.claims and "Homer" in p.claims)
	p.age=9
	game.Greats.claim(game,p,"Zoroaster")
	p.tech.append("Currency")
	var purse=p.stock.Gold
	game.Greats.pass_on(game,p,"Homer")
	assert(p.stock.Gold>purse and not game.legends.has("Homer") and "Homer" not in p.people)
	game.use_person("Zoroaster",game.Faiths.open_beliefs(p)[0])
	c.pop=19
	game.spread(c,"faith",0,19)
	assert("Sacred site" in c.built)
	c.built.erase("Sacred site")
	assert(game.allowed("Sacred site",c))
	c.built=["Museum","Sacred site","Pyramids"]
	assert(c.get("holy",-1)==0)
	game.great_people()
	assert(game.slots(c)==4 and game.income(c)[5]>=5)
	c.roving=false
	assert(game.stage(c)==5)
	var gain=game.income(c)[2]
	p.trad[0]=1
	assert(game.income(c)[2]==gain)
	game.spread(c,"culture",0,19)
	assert(game.income(c)[2]==gain+2)
	assert(game.change_gov("Union")=="")
	assert(game.policy("Granaries")=="")
	p.stock.Gold=game.gov_price()+1
	assert(game.change_gov("Council")=="" and p.stock.Gold==1 and game.turmoil(p))
	p.turmoil=0
	# The road to the stars: a launch pad, then one project after another.
	assert(game.Projects.check(game,p,c,"Satellite")!="" and not game.Projects.spacefaring(p))
	var pad=game.territory(c).filter(func(i):return i!=c.at)[0]
	game.world.tiles[pad].improvement="Launch pad"
	for k in game.Projects.ROAD:
		if k=="Exodus":
			assert(game.exodus_missing(p)!="" and game.Projects.check(game,p,c,k)!="")
			p.stars.colonies={"A":game.turn,"B":game.turn}
			p.stars.charted={"X":game.turn}
		game.stash(p,"Components",30)
		assert(game.Projects.check(game,p,c,k)=="",k)
		assert(game.complete_item(c,k),k)
	assert(p.projects.size()==6 and p.stock.Components==20)
	# A craft climbs to orbit, crosses to another world and builds there.
	var R=game.Realms
	var ship=game.spawn(0,"Orbital fleet",c.at)
	assert(R.orbit(game,p,ship)=="" and ship not in game.units)
	var fleet=R.state(p).fleet[0]
	assert(R.send(game,p,fleet,"Moon")=="" and fleet.to=="Moon")
	R.state(p).Energy=50.0
	for i in 8:
		game.turn+=1
		R.turn(game,p)
	assert(fleet.at=="Moon" and p.space.probed.has("Moon"))
	assert(R.build(game,p,"Solar collector","Moon")=="" and R.income(game,p).Energy>=4.0)
	assert(R.begin(game,p,"Asteroid capture","Belt")!="")
	# Victories can only be claimed once history is well under way.
	game.turn=200
	assert(p.seen.size()==2562 and p.projects.size()==6)
	game.finish_player()
	print("winner ",game.winner," streak ",p.streak," turn ",game.turn)
	assert(game.winner<0 and p.streak["Scientific"]==1)
	game.finish_player()
	game.finish_player()
	assert(game.winner==0 and game.ending=="Galactic exodus")
	print("PASS • 2P treaty, battle XP, interception, combining forces, relics, growth, cultural adoption, reform and space")
	quit()
