extends SceneTree
func _initialize():call_deferred("run")
func run():
	root.size=Vector2i(960,540)
	var app=load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	app.world_seed=78
	app.reveal=true
	app.g.set_quality(1)
	app.launch()
	app.arrive()
	var sim=app.sim
	var u=sim.units[0]
	app.focus_unit(u)
	var origin=u.at
	for n in 2:
		var dest=origin
		if n==0:
			for i in sim.world.tiles[origin].adj:
				if sim.can_move(u,i) and not sim.unit_at(i):
					dest=i
					break
		u.mp=2
		assert(dest!=u.at)
		app.order(dest)
		assert(app.actor==u and app.chosen==dest and u.at==dest)
		print("order ",n," ",app.g.cached_vision.size()," ",sim.p.vision.size())
		assert(app.g.cached_vision==sim.p.vision)
		await process_frame
	u.mp=2
	sim.p.tech.append_array(["Fire","Engineering"])
	app.found()
	var c=app.settle
	if c: c.pop=9
	assert(c and sim.city_means(c)==3)
	# Nothing can be ordered that the stockpile does not cover, earlier orders included.
	sim.stash(sim.p,"Wood",0)
	assert(not sim.enqueue("Workshop",c) and sim.can_queue("Hunter-gatherer",c))
	for k in sim.bill("Workshop"):sim.stash(sim.p,k,sim.bill("Workshop")[k])
	assert(sim.enqueue("Workshop",c) and not sim.enqueue("Workshop",c))
	sim.cancel_order(c)
	c.job=""
	for k in ["Wood","Stone"]:sim.stash(sim.p,k,60)
	for k in ["Hunter-gatherer","Hunter-gatherer","Workshop","Hunter-gatherer","Hunter-gatherer","Hunter-gatherer"]:
		# An order closes the city, so it is opened again for the next one.
		app.settle=c
		app.queue_job(k)
		await process_frame
	assert(c.queue.size()==5 and not sim.enqueue("Workshop",c))
	if DisplayServer.get_name()!="headless":
		for i in 3:await process_frame
		root.get_texture().get_image().save_png("/workspace/scratch/city3.png")
	c.prod=100
	for k in ["Wood","Stone"]:sim.stash(sim.p,k,60)
	for j in 3:
		c.prod=100
		sim.produce(c)
	assert(c.job=="Hunter-gatherer" and c.built==["Workshop"] and sim.city_means(c)==4)
	c.built.append("Factory")
	c.powered=false
	assert(sim.city_means(c)==5)
	c.powered=true
	assert(sim.city_means(c)==7)
	app.queue_free()
	for i in 4:await process_frame
	print("PASS • consecutive moves, repeated units, unique structures and powered production")
	quit()
