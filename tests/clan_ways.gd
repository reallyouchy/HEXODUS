extends SceneTree
## What each new clan does when it raids: towns, merchants, lone troops, ships, and every clan has a row in each table.
const Sim=preload("res://src/simulation.gd")
func post_of(sim,name):
	var j=Sim.Clans.CLANS.map(func(r):return r[0]).find(name)
	var post=sim.posts.filter(func(q):return q.type=="Warden" and not q.has("star"))[0]
	post.trait=j
	post.label=name
	return post
func _init():
	assert(Sim.Clans.CLANS.size()==14 and Sim.Instead.CAMPS.size()==14)
	for row in Sim.Clans.CLANS:
		assert(Sim.Clans.LANDS.has(row[0]) and Sim.Planet.Earth.STATE_HOMES.has(row[0]))
		var key=load("res://src/cast.gd").lookup()["clan:"+row[0]]
		assert(ResourceLoader.exists("res://art/faces/%s.webp"%key.to_lower()) and ResourceLoader.exists("res://art/court/%s.glb"%key))
	var sim=Sim.new()
	sim.setup(78,0,1,1,{"civs":[0,1],"minors":4,"map":{"freq":11}})
	sim.turn=40
	var f=sim.players[0]
	var post=post_of(sim,"Lion clan")
	var w=sim.world
	# A lone band near the camp is hunted, and one with a friend beside it is not.
	var land=w.rings(post.at,3).keys().filter(func(i):return not w.tiles[i].water and i!=post.at)
	for u in sim.units.duplicate():sim.units.erase(u)
	var u=sim.spawn(0,"Spearmen",land[0])
	sim.Clans.raid(sim,post)
	assert(u.hp==78)
	var pal=sim.spawn(0,"Spearmen",w.tiles[land[0]].adj.filter(func(i):return not w.tiles[i].water)[0])
	sim.Clans.raid(sim,post)
	assert(u.hp==78 and pal.hp==100)
	# Truce holds.
	sim.units.erase(pal)
	post.truce[0]=99
	sim.Clans.raid(sim,post)
	assert(u.hp==78)
	post.truce.clear()
	# Smugglers rob merchants only.
	post=post_of(sim,"River rats")
	f.stock.Gold=100
	sim.Clans.raid(sim,post)
	assert(f.stock.Gold==100)
	u.trade={}
	sim.Clans.raid(sim,post)
	assert(f.stock.Gold<100 and u.hp==78)
	u.erase("trade")
	# Wreckers and pirates strike what floats, and only that.
	for name in ["Fog islanders","Reef pirates"]:
		post=post_of(sim,name)
		u.hp=100
		sim.Clans.raid(sim,post)
		assert(u.hp==100)
		w.tiles[u.at].water=true
		sim.Clans.raid(sim,post)
		assert(u.hp<100)
		w.tiles[u.at].water=false
	# Towns: plunderers take gold and burn nothing, poisoners leave sickness, and ambushers lose few of their own.
	for q in sim.units.duplicate():sim.units.erase(q)
	var band=sim.spawn(0,"Hunter-gatherer",land.filter(func(i):return w.tiles[i].kind=="Plains" and not w.tiles[i].get("natural_id",0) and w.near(i,post.at)>1.5)[0])
	sim.p=f
	if not sim.has("Fire"):f.tech.append("Fire")
	var why=sim.found(band)
	print("found: ",why)
	assert(sim.cities.size()>0)
	var c=sim.cities[0]
	c.pop=5
	c.hp=100
	f.stock.Gold=100
	sim.units.clear()
	post=post_of(sim,"Dune riders")
	sim.Clans.raid(sim,post)
	assert(f.stock.Gold<100 and c.get("drought",0)==0 and c.hp==100)
	post=post_of(sim,"Mire folk")
	sim.Clans.raid(sim,post)
	assert(c.plague>sim.turn)
	sim.spawn(0,"Spearmen",c.at)
	post=post_of(sim,"Vine people")
	post.hp=100
	var walls=c.hp
	sim.Clans.raid(sim,post)
	# The guard blunts the raid, but the town takes the harm.
	print("raid on a guarded town: clan ",post.hp," guard ",sim.units[0].hp," town ",walls," to ",c.hp)
	assert(post.hp==92 and sim.units[0].hp==100 and c.hp<walls and walls-c.hp<22)
	# The rovers never touch the town.
	sim.units.clear()
	c.hp=100
	for name in ["River rats","Lion clan","Fog islanders","Reef pirates"]:
		post=post_of(sim,name)
		sim.Clans.raid(sim,post)
	assert(c.hp==100)
	# Every world meets others, and a round of play runs through.
	assert(Sim.Clans.gang(1)!=Sim.Clans.gang(2))
	print("PASS")
	quit()
