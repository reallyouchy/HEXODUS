extends SceneTree
const Sim=preload("res://src/simulation.gd")

func _init():
	var game=Sim.new()
	game.setup(78,0,1)
	var lore=game.lore
	assert(lore.order.size()==165)
	assert(lore.layout([]).pos.keys()==["Hunting & Gathering"])
	game.p.stock.merge({"Stone":2,"Wood":1},true)
	game.act("gather")
	for name in ["Hunting & Gathering","Stone Tools","Fire"]:
		assert(game.p.target==name)
		game.next_turn()
		assert(name in game.p.tech)
	var p=game.p
	var visible=lore.layout(p.tech).pos
	assert("Seafaring" in visible and "Music" not in visible)
	assert(not lore.status(game,p,"Seafaring",lore.context(game,p))[1])
	var restored=Sim.new()
	assert(restored.from_bytes(game.to_bytes()))
	assert(restored.p.tech==p.tech)
	var legacy={"tech":["Stone Tools","Fire","Archery"],"target":"Foraging"}
	lore.migrate(legacy)
	assert(legacy.tech.size()==3 and "Hunting & Gathering" in legacy.tech)
	for table in [game.UNITS,game.BUILD,game.RURAL,game.GOVS,game.POLICIES,game.SPACE,game.StarSystem.MISSIONS,game.Galaxy.VOYAGES]:
		for row in table.values():
			assert(row[0] in ["","Never"] or lore.nodes.has(row[0]),str(row[0]))
	for tech in game.SPINE+game.REVEAL.values()+game.MARKETS:assert(lore.nodes.has(tech))
	p.tech=[]
	p.wait={}
	game.speed=200
	p.stock.Gold=1000000
	var extra=0
	var icons={}
	for name in lore.order:
		var n=lore.nodes[name]
		assert(not icons.has(n.icon))
		icons[n.icon]=true
		assert(load("res://art/knowledge/"+n.icon+".svg")!=null)
		var map=lore.layout(p.tech).pos
		assert(map.has(name))
		for k in lore.order:
			var needs=lore.nodes[k].needs
			assert(map.has(k)==(needs.is_empty() or needs[0] in p.tech))
		for dep in n.needs:assert(map[dep].x<map[name].x)
		extra+=maxi(0,n.needs.size()-1)
		p.wait[name]=lore.WAIVE
		assert(game.learn_now(name)=="",name)
	assert(extra==193)
	assert(p.age==14)
	var full=lore.layout(p.tech)
	assert(full.lanes.size()==15)
	for name in lore.order:
		var a=full.pos[name]
		var children=lore.order.filter(func(k):return lore.nodes[k].needs.size()>0 and lore.nodes[k].needs[0]==name)
		var ys=children.map(func(k):return full.pos[k].y)
		if ys:assert(is_equal_approx(a.y,(ys.min()+ys.max())*.5))
		for other in lore.order:
			var b=full.pos[other]
			if name!=other and a.x==b.x:assert(absf(a.y-b.y)>=lore.ROW)
	print("PASS • all 165 icons and discoveries, 164 primary links, 193 secondary links, visibility, layout, game gates, saves and first fire")
	quit()
