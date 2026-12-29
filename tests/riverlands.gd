extends SceneTree
const Sim=preload("res://src/simulation.gd")
func _initialize():call_deferred("run")
func run():
	var app=load("res://Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_title()
	app.unpicked = false
	app.open("Setup")
	await process_frame
	var sc=app.hud.find_child("Civilizations",true,false)
	assert(sc and sc.get_v_scroll_bar().visible and sc.get_v_scroll_bar().max_value>sc.size.y)
	app.select_civ(12)
	for i in 3:await process_frame
	sc=app.hud.find_child("Civilizations",true,false)
	assert(sc.scroll_vertical>0)
	app.select_civ(0)
	app.world_seed=78
	app.reveal=true
	app.g.set_quality(0)
	app.launch()
	var click=InputEventMouseButton.new()
	click.pressed=true
	click.button_index=MOUSE_BUTTON_LEFT
	app._input(click)
	assert(app.mode=="play")
	var sim=app.sim
	var w=sim.world
	assert(sim.units.size()==sim.players.size() and sim.players.size()==6)
	assert(sim.units.all(func(u):return u.kind=="Hunter-gatherer"))
	for e in [click,InputEventKey.new(),InputEventJoypadButton.new(),InputEventScreenTouch.new()]:
		app.cinematic("Test","Skip")
		e.pressed=true
		app._input(e)
		assert(app.cine==null)
	var u=sim.units[0]
	var t=w.tiles[u.at]
	var n=t.adj[0]
	var q=w.tiles[n]
	var copy=q.duplicate(true)
	var old=t.duplicate(true)
	app.focus_unit(u)
	assert(app.hud.find_child("UnitCommands",true,false))
	assert(app.g.maps.has_node("AuroraSouth") and app.g.maps.has_node("AuroraNorth"))
	var checked=false
	for a in w.tiles.size():
		var v=w.tiles[a]
		if v.kind!="Volcano":continue
		assert(app.g.maps.has_node("Plume_"+str(a))==(w.vent_state(a,sim.turn)>0))
		if not checked:
			checked=true
			v.erupted=sim.turn
			app.g.rebuild()
			assert(app.g.maps.has_node("Fountain_"+str(a)))
			assert(app.g.state_img.get_pixel(a%64,a/64).a>.97)
			v.erase("erupted")
			app.g.rebuild()
	assert(checked)
	t.navigable=false
	q.navigable=false
	t.kind="Plains"
	t.bio="Grassland"
	assert(u.mp==2 and sim.sight(u)==2)
	t.kind="Hills"
	assert(sim.sight(u)==3)
	t.kind="Plains"
	t.bio="Jungle"
	assert(sim.sight(u)==1)
	t.river=n
	q.kind="Hills"
	q.bio="Jungle"
	q.water=false
	assert(sim.move_cost(u,u.at,n)==4)
	assert(sim.path_turns(u,[n,u.at])==[1,2])
	var start=u.at
	assert(sim.step(u,n)=="" and u.mp==0)
	u.at=start
	u.mp=2
	q.bio="Grassland"
	q.kind="Plains"
	assert(sim.move_cost(u,u.at,n)==2)
	t.river=-1
	q.river=-1
	q.water=true
	assert(sim.move_cost(u,u.at,n)==2)
	q.water=false
	q.kind="Hills"
	assert(sim.path_turns(u,[n,u.at])==[1,2])
	t.kind="Hills"
	t.res=""
	u.hp=25
	if not sim.has("Stone Tools"):sim.p.tech.append("Stone Tools")
	for j in 2:
		u.mp=2
		t.erase("gathered")
		var hp=u.hp
		assert(sim.harvest(u)=="" and t.cooldown==0 and u.hp>hp)
	t.res="Deer"
	t.erase("gathered")
	u.mp=2
	u.hp=50
	var before=u.hp
	assert(sim.harvest(u)=="" and t.res=="Deer" and u.hp>=before)
	assert(sim.supplied(u)==(w.tiles[u.at].owner==u.owner))
	w.tiles[n]=copy
	w.tiles[u.at]=old
	print("naturals ",w.naturals.size())
	assert(w.naturals.size()>=7)  # a standard world keeps seven
	for i in w.naturals:
		var k=w.tiles[i].natural_id
		var ids=[]
		for j in w.tiles.size():
			var tile=w.tiles[j]
			if tile.kind=="Mountains":assert(tile.res=="")
			if tile.get("wonder_center",-1)==i:
				ids.append(j)
				assert(tile.natural==w.NATURALS[k][1])
				if k>0:assert(not app.g.maps.has_node("Wonder_"+str(j)))
		if k==0:
			assert(ids.size()==w.polar_cells.size() and ids.size()>6)
			assert(ids.any(func(x):return w.tiles[x].p.y<-.88) and ids.any(func(x):return w.tiles[x].p.y>.88))
			continue
		assert(ids.size()==w.NATURALS[k][0])
		assert(ids.all(func(j):return j==i or w.tiles[j].adj.any(func(a):return a in ids)))
	sim.p.tech.append_array(["Fire","Sailing","Engineering"])
	sim.stash(sim.p,"Wood",20)
	sim.p.stock.Gold=1000
	u.mp=2
	assert(sim.found(u)=="")
	var c=sim.cities[0]
	assert(not sim.buy_land(c,sim.border_choices(c)[0]) and not sim.buy(c,"Scout"))
	app.focus_city(c)
	app.city_tab="Production";app.paying=true
	app.rebuild()
	assert(app.city_tab=="Production" and not app.atlas.land_marks)
	sim.p.tech.append("Currency")
	app.g.focus(c.at,true)
	app.g.range_now=5.
	app.g.distance=5.
	app.city_tab="Production";app.paying=true
	app.rebuild()
	await process_frame
	assert(app.atlas.land_marks.size()>1)
	var ids=sim.border_choices(c)
	assert(app.atlas.land_marks[ids[0]][1]>0)
	for j in 3:await process_frame
	var boxes=app.atlas.price_boxes()
	assert(boxes.size()>1)
	var buy_id=boxes[1]
	var price=sim.land_price(c,buy_id)
	click.position=app.atlas.boxes[buy_id].get_center()
	assert(app.atlas.price_at(click.position)==buy_id)
	click.pressed=true
	app._unhandled_input(click)
	click.pressed=false
	app._unhandled_input(click)
	assert(sim.p.stock.Gold==1000-price and w.tiles[buy_id].owner==0 and not sim.buy_land(c,buy_id))
	var next=sim.border_choices(c)[0]
	sim.grow_border(c,sim.border_cost(c))
	assert(next in c.land)
	for k in sim.bill("Workshop"):sim.stash(sim.p,k,maxi(sim.held(sim.p,k),sim.bill("Workshop")[k]))
	assert(sim.enqueue("Workshop",c))
	c.prod=2
	app.purchase("Workshop")
	assert(c.job=="" and "Workshop" in c.built and c.prod==2 and not sim.buy(c,"Workshop"))
	app.purchase("Scout")
	assert(sim.troops(0).is_empty())
	sim.p.tech.append("Domestication")
	app.purchase("Scout")
	print("after buying ",sim.troops(0).map(func(q):return q.kind)," ",sim.p.stock.Wood)
	assert(sim.troops(0).size()==1 and sim.held(sim.p,"Wood")<20)
	sim.p.stock.Gold=0
	assert(not sim.buy(c,"Scout"))
	app.city_tab="Population"
	app.rebuild()
	var rival=sim.players[1]
	sim.active=1
	sim.p=rival
	rival.tech.append_array(["Fire","Metallurgy","Bronze"])
	assert(sim.found(sim.troops(1)[0])=="")
	var d=sim.cities[1]
	sim.active=0
	sim.p=sim.players[0]
	sim.see(sim.p,d.at,1)
	sim.p.tech.append_array(["Compass","Wheel","Steam Engine"])
	var trader=sim.spawn(0,"Merchant",c.at)
	print(sim.Trade.establish(sim,trader,d.at))
	assert(trader.has("trade"))
	assert(sim.p.lanes.size()>=1)
	app.show_lane(trader.uid)
	assert(app.atlas.routes().has("trade"))
	var path=sim.p.lanes[0].path
	assert(path.front()==c.at and path.back()==d.at)
	for j in range(1,path.size()):assert(path[j] in w.tiles[path[j-1]].adj and w.tiles[path[j]].kind not in ["Volcano","Mountains"])
	c.pop=8
	c.shock_end=sim.turn+9
	c.hp=18
	c.culture={0:8}
	c.faith={0:6}
	var rng=RandomNumberGenerator.new()
	rng.seed=36
	for j in 60:
		sim.society.migrate(sim,rng)
		if c.pop<8:break
	assert(c.pop==7 and d.pop==2 and d.culture[0]==1 and d.faith[0]==1)
	sim.p.tech.append_array(["Hunting & Gathering","Stone Tools","Language"])
	rival.tech.append("Music")
	sim.Sparks.mingle(sim, sim.p)
	assert(sim.p.get("contact",{}).size()+sim.p.progress.size()>0)
	var restored=Sim.new()
	assert(restored.from_bytes(sim.to_bytes()) and restored.world.naturals.size()==sim.world.naturals.size())
	assert(restored.cities[1].migration==1)
	app.queue_free()
	for i in 4:await process_frame
	print("PASS • scrolling, 4 skip inputs, hunters, travel, 8 landmarks, Buy, borders, trade, migration, exchange, reload")
	quit()
