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
	# Founding uses up the band; a builder is raised for the field work.
	assert(u not in game.units)
	u=game.spawn(0,"Builder",site)
	var target=-1
	for i in game.world.tiles[site].adj:
		if game.can_move(u,i) and not game.world.tiles[i].water:target=i
	assert(target>=0)
	u.mp=2
	assert(game.step(u,target)=="")
	assert(game.improve(u,"Farm")=="")
	assert(game.world.tiles[target].improvement=="Farm")
	p.stock.Wood=3
	assert(game.diplomacy(1,"Open route")!="")
	assert(game.offers.size()==1 and not p.routes)
	game.p=game.players[1]
	game.answer(game.offers.front(),true)
	assert(1 in p.routes and 0 in game.p.routes)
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
	wing.defend=true
	var rocket=game.spawn(0,"Missile",site)
	assert(game.attack(rocket,wing,false)=="")
	assert(wing.hp<100 and wing.hp>20 and rocket not in game.units)
	game.great_people()
	assert("Zoroaster" in p.people)
	game.use_person("Zoroaster","Pilgrimage")
	c.pop=19
	game.spread(c,"faith",0,19)
	assert(game.allowed("Sacred site",c))
	c.built=["Museum","Sacred site","Pyramids"]
	c.works.append("Tablet")
	game.great_people()
	assert("Votive sun" in p.works and game.slots(c)==4 and game.income(c)[5]>=5)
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
	c.prod=1000
	p.stock.Components=22
	for j in 3:game.project()
	assert(game.exodus_missing(p)!="")
	p.stars.colonies={"A":game.turn,"B":game.turn}
	p.stars.charted={"X":game.turn}
	assert(game.exodus_missing(p)=="")
	game.project()
	# Victories can only be claimed once history is well under way.
	game.turn=200
	assert(p.seen.size()==2562 and p.projects.size()==4)
	game.finish_player()
	print("winner ",game.winner," streak ",p.streak," turn ",game.turn)
	assert(game.winner<0 and p.streak["Scientific"]==1)
	game.finish_player()
	game.finish_player()
	assert(game.winner==0 and game.ending=="Galactic exodus")
	print("PASS • 2P treaty, battle XP, interception, combining forces, relics, growth, cultural adoption, reform and space")
	quit()
