extends SceneTree
## Run in a throwaway data directory. This walks the menus and exercises the actual campaign controller.
func _initialize():
	call_deferred("run")

func run():
	var app=load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.landscape_quality=1
	app.g.set_quality(1)
	app.unpicked = false
	app.open("Setup")
	app.world_seed=78
	app.launch()
	app.arrive()
	var sim=app.sim
	for k in app.SYSTEMS+["Legends","Field Guide","Menu","Chronicle"]:
		app.open(k)
		await process_frame
		app.close()
	# Every start has forest close by. Two stones stand in for a trip to the hills.
	var start=app.actor.at
	app.actor.at=sim.world.patch(start,2).filter(func(i):return sim.world.tiles[i].bio in sim.world.WOODS)[0]
	app.harvest()
	sim.act("forage")
	sim.stash(sim.p,"Wood",1)
	app.actor.at=start
	sim.stash(sim.p,"Stone",2)
	assert(sim.p.stock.Wood==1)
	for i in 14:if not sim.has("Fire"):app.next_turn()
	assert(sim.has("Fire"))
	app.found()
	assert(app.settle and app.settle.pop==1)
	# Wood for production and the upcoming barter route.
	sim.stash(sim.p,"Wood",4)
	app.toggle_tile(app.settle.at)
	app.open("Production")
	# A band takes a resident with it, so a camp needs two to send one.
	assert(not app.sim.allowed("Hunter-gatherer",sim.towns(0)[0]))
	sim.feed(sim.towns(0)[0],5)
	assert(sim.towns(0)[0].pop==2)
	app.set_job("Hunter-gatherer")
	# Everything costs twice as much as it once did, so the first band takes a few turns.
	for n in 12: if sim.troops(0).is_empty(): app.next_turn()
	assert(sim.troops(0).size()==1)
	app.focus_city(sim.towns(0)[0])
	app.city_tab="Population"
	app.toggle_tile(app.chosen)
	app.close()
	assert(sim.p.stock.Gold==0)
	sim.stash(sim.p,"Wood",2)
	sim.p.tech.append("Currency")
	sim.p.stock.Gold=16
	app.audience_for(1)
	app.negotiate("Offer gift")
	sim.p.tech.append("Trade")
	app.negotiate("Trade pact")
	assert(sim.has_accord(0,1,"Trade pact"))
	app.negotiate("Alliance")
	assert(1 in sim.p.allies)
	app.negotiate("Declare war")
	assert(1 in sim.p.war and 1 not in sim.p.routes)
	app.close()
	for i in 22:
		# The camp stays put: this test never settles for good.
		for c in sim.towns(0):c.born=sim.turn
		for u in sim.troops(0):u.hp=100
		var ctx=sim.lore.context(sim,sim.p)
		for k in sim.lore.order:
			if sim.lore.status(sim,sim.p,k,ctx)[0]:
				sim.learn_now(k)
				break
		app.next_turn()
		await process_frame
	if not sim.has("Agriculture"):
		for k in ["Hunting & Gathering","Stone Tools","Fire","Language","Shelter","Music","Ritual","Domestication","Cave Art","Pottery","Animism"]:
			if not sim.has(k):sim.p.tech.append(k)
		sim.p.wait["Agriculture"]=99
		sim.p.target="Agriculture"
		for k in ["Stone","Wood"]:sim.stash(sim.p,k,sim.p.stock[k]+20)
		# Study takes its time.
		for i in 3:
			for c in sim.towns(0):c.born=sim.turn
			app.next_turn()
			await process_frame
	assert(sim.has("Agriculture"))
	# The camp becomes a village once it has a farm, and only then sends out settlers.
	var farm_at=sim.improve_sites(sim.towns(0)[0],"Farm")[0]
	assert(not sim.allowed("Settler",sim.towns(0)[0]))
	sim.world.tiles[farm_at].improvement="Farm"
	sim.take_root(sim.towns(0)[0])
	assert(sim.allowed("Settler",sim.towns(0)[0]))
	app.focus_city(sim.towns(0)[0])
	app.open("Production")
	app.close()
	sim.p.tech.append_array(["Government","Metallurgy","Pottery"].filter(func(k):return not sim.has(k)))
	app.set_gov("Oligarchy")
	sim.p.policies.clear()
	app.set_policy("Apprentices")
	assert("Apprentices" in sim.p.policies)
	sim.p.gov_offer=["Monarchy"]
	assert(app.pending().any(func(t):return t[0] in ["Choose government","Government and policies"]))
	app.to_government()
	app.keep_government()
	assert(sim.p.gov_offer.is_empty() and sim.p.gov=="Oligarchy")
	app.close()
	app.lens_open=true
	app.rebuild()
	app.pick_lens(3)
	app.focus_unit(sim.troops(0)[0])
	app.name_unit("Old friend",app.actor)
	assert(sim.unit_name(app.actor)=="Old friend")
	app.open("Culture")
	app.adopt(0)
	app.open("Legends")
	for id in [0,1,2,3,4,5]:
		app.audience_for(id)
		await process_frame
	app.close()
	app.save()
	app.load_campaign()
	app.arrive()
	assert(app.sim.turn==sim.turn and app.sim.p.policies==sim.p.policies)
	app.show_title()
	app.controllers=["Human","Human","Human","AI"]
	app.launch()
	app.arrive()
	for i in 6:
		app.next_turn()
		assert(app.modal=="Pass" and app.sim.active==(i+1)%3)
		app.close()
	assert(app.sim.turn==3)
	app.queue_free()
	for i in 6:await process_frame
	print("PASS • first fire, all councils, production, diplomacy, policies, reload, three-player hotseat")
	quit()
