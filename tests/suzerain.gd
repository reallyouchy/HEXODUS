extends SceneTree
const S=preload("res://src/simulation.gd")

func _init():
	var E=load("res://src/emblems.gd")
	var sim=S.new()
	sim.setup(78,0,1,1,{"minors":6})
	for k in sim.Works.INFRA:assert(E.ICONS.has(k),k)
	for row in sim.Clans.STATES:assert(E.ICONS.has(row[5]),row[5])
	var f=sim.p
	f.tech.append_array(sim.lore.order.filter(func(k):return sim.lore.nodes[k].age<8))
	f.stock.Gold=500
	sim.turn=30
	assert(sim.found(sim.troops(0)[0])=="")
	var c=sim.towns(0)[0]
	c.roving=false
	sim.seat()
	assert(sim.capital(0)==c and "Palace" in c.built)
	c.pop=8
	c.people=8.0
	var post=sim.posts[0]
	assert(post.label=="Rapa Nui")
	# Settlements keep away from free peoples too.
	assert(sim.crowded(sim.world.tiles[post.at].adj[0]))
	# City states hold the land about them; clans hold none, and no city claims a state's land.
	for q in sim.Clans.live(sim):
		for i in sim.world.patch(q.at,1):
			assert((sim.world.tiles[i].owner==q.id)==(q.type=="Envoy") or sim.world.tiles[i].owner==0,q.label)
	for i in sim.border_choices(c):assert(sim.world.tiles[i].owner<0)
	f.seen[post.at]=true
	f.opinion[post.id]=60
	assert(not sim.Clans.granted(sim,f,"Moai"))
	assert(sim.diplomacy(post.id,"Become suzerain")=="")
	assert(sim.Clans.granted(sim,f,"Moai") and post.id in f.allies)
	sim.refresh_vision(f)
	assert(post.at in f.vision)
	# A favor is asked, met and rewarded.
	sim.Clans.quests(sim,f)
	assert(sim.Clans.waiting(post,0))
	post.quests[0]={"kind":"pop","arg":5,"text":"","until":99,"fresh":true}
	sim.Clans.quests(sim,f)
	assert(f.opinion[post.id]==80)
	# Moai stand on coasts for stone, and pay only a suzerain.
	var shore=-1
	for i in sim.world.tiles.size():
		var t=sim.world.tiles[i]
		if t.kind=="Plains" and not t.water and sim.Works.near(sim,i,"coast") and sim.city_at(i)==null and sim.post_at(i)==null:shore=i
	var tile=sim.world.tiles[shore]
	tile.improvement="Moai"
	assert(sim.Works.yields(sim,tile,f)[4]>=3)
	assert(sim.bill("Moai").has("Stone"))
	assert(sim.diplomacy(post.id,"Declare war")=="")
	assert(post.id in f.war and post.id not in f.allies and sim.Works.yields(sim,tile,f)[4]<3)
	# Conquest wins the walls, never the gift.
	var gate=sim.world.tiles[post.at].adj.filter(func(j):return not sim.world.tiles[j].water)[0]
	sim.spawn(0,"Legion",gate)
	var u=sim.units.back()
	var guard=0
	var at=post.at
	while not post.get("fallen",false) and guard<40:
		u.hp=100
		u.mp=3
		assert(sim.prey(u,at)==post)
		assert(sim.attack(u,post,false)=="")
		guard+=1
	assert(post.fallen and sim.city_at(at).owner==0 and not sim.Clans.granted(sim,f,"Moai") and f.war.is_empty())
	# Camps break and move on.
	var camp=sim.posts.filter(func(q):return q.type=="Warden")[0]
	assert(sim.diplomacy(camp.id,"Declare war")=="")
	var was=camp.at
	guard=0
	while camp.id in f.war and guard<40:
		u.at=sim.world.tiles[was].adj[0]
		u.hp=100
		u.mp=3
		sim.attack(u,camp,false)
		guard+=1
	assert(camp.id not in f.war and camp.at!=was)
	# Water halves the range a route uses and quickens every tile.
	var wet=[]
	for i in sim.world.tiles.size():if sim.world.tiles[i].water:wet.append(i)
	assert(sim.Trade.span(sim,[0]+wet.slice(0,6))==3 and sim.Trade.swell(sim,f)<0.5)
	var restored=S.new()
	assert(restored.from_bytes(sim.to_bytes()))
	assert(restored.posts[0].fallen)
	for n in 12:restored.next_turn()
	print("PASS • suzerains, gifts, favors, war on free peoples, palaces and sea lanes")
	quit()
