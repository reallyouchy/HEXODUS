extends SceneTree
const Sim=preload("res://src/simulation.gd")

func _init():
	var game=Sim.new()
	game.setup(78,0,1)
	var lore=game.lore
	assert(lore.order.size()==131)
	assert(lore.layout().pos.size()==131)
	# On the page of its age every discovery has a line in and a line out, but for the very first and the very last.
	var shown=0
	for a in game.AGES.size():
		var page=lore.page(a)
		var own=page.pos.keys().filter(func(k):return lore.nodes[k].age==a and lore.nodes[k].age==page.age)
		shown+=own.size()
		# The whole height of a page can be seen at the smallest size it opens at.
		assert(page.size.y*0.6<=574.0,game.AGES[a]+" is too tall")
		for k in own:
			var needs=lore.nodes[k].needs
			for n in needs: assert(lore.order.find(n)<lore.order.find(k),k)
			assert(needs.is_empty() or page.pos.has(needs[0]),k+" has no way in")
			assert(k=="Universal Law" or page.pos.keys().any(func(o):return lore.nodes[o].needs and lore.nodes[o].needs[0]==k) or page.threads.any(func(q):return q[0]==k and page.pos.has(q[1]) and k in lore.nodes[q[1]].needs),k+" leads nowhere")
		# Every card stands between the boundaries of its own age, and none covers another.
		for k in page.pos:
			assert(page.lanes.any(func(l):return l[0]==lore.nodes[k].age and page.pos[k].x>l[1] and page.pos[k].x+64<l[1]+l[2]),k+" outside its age")
			for o in page.pos: assert(k==o or absf(page.pos[k].x-page.pos[o].x)>=149 or absf(page.pos[k].y-page.pos[o].y)>=110,k+" on "+o)
	assert(shown==131)
	game.stash(game.p,"Stone",2)
	game.stash(game.p,"Wood",1)
	game.act("gather")
	game.act("forage")
	game.act("shore")
	for name in ["Stone Tools","Fire"]:
		assert(game.p.target==name)
		for n in 12:if name not in game.p.tech:game.next_turn()
		assert(name in game.p.tech)
	var p=game.p
	var ctx=lore.context(game,p)
	assert(lore.status(game,p,"Shelter",ctx)[1] and not lore.status(game,p,"Music",ctx)[1])
	var restored=Sim.new()
	assert(restored.from_bytes(game.to_bytes()))
	assert(restored.p.tech==p.tech)
	var legacy={"tech":["Stone Tools","Fire","Archery"],"target":"Foraging"}
	lore.migrate(legacy)
	assert(legacy.tech.size()==3 and "Hunting & Gathering" in legacy.tech)
	# A save from before the tree was trimmed keeps what it had learned.
	for old in lore.Data.MERGED:
		assert(not lore.nodes.has(old) and lore.nodes.has(lore.Data.MERGED[old]),old)
		assert(not lore.Data.LEGACY.values().has(old),old)
	var before={"tech":lore.order.filter(func(k):return lore.nodes[k].age<11),"target":"Jazz","progress":{"Robotics":2.0}}
	for name in ["Calendar","Telecommunications"]:before.tech.erase(name)
	before.tech.append("Astrology")
	lore.migrate(before)
	assert("Calendar" in before.tech and "Astrology" not in before.tech)
	assert(before.target in lore.nodes and before.progress["Automation"]==2.0)
	var early={"tech":lore.order.filter(func(k):return lore.nodes[k].age<10)+["Jazz"],"target":"Jazz","progress":{}}
	lore.migrate(early)
	assert("Telecommunications" not in early.tech and early.progress["Telecommunications"]==3.0)
	assert("Jazz" not in early.tech and early.target!="Jazz")
	for table in [game.UNITS,game.BUILD,game.RURAL,game.GOVS,game.POLICIES,game.Projects.ROWS,game.StarSystem.MISSIONS,game.Galaxy.VOYAGES]:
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
		var map=lore.layout().pos
		assert(map.size()==lore.order.size())
		for dep in n.needs:assert(map[dep].x<map[name].x)
		extra+=maxi(0,n.needs.size()-1)
		p.wait[name]=lore.WAIVE
		assert(game.learn_now(name)=="",name)
	assert(range(15).map(func(a):return game.era_of(a))==[0,0,0,1,1,1,2,2,2,3,3,3,4,4,4])
	# Finishing any one discovery of an age enters that age, up to the very last.
	var kept_tech=p.tech
	var kept_age=p.age
	for name in lore.order:
		var n=lore.nodes[name]
		p.tech=lore.order.filter(func(k):return lore.nodes[k].age<n.age)
		p.age=maxi(0,n.age-1)
		game.come_of_age()
		assert(p.age==maxi(0,n.age-1),name)
		p.tech.append(name)
		game.come_of_age()
		assert(p.age==n.age,name)
	p.trad={0:p.trad.get(0,"Agrarian"),2:"Agrarian"}
	p.age=2
	assert(game.trad_due(p)==1)
	p.tech=kept_tech
	p.age=kept_age
	# Study costs science, more in later ages, and every resident gives some.
	assert(lore.price("Computers")>lore.price("Pottery"))
	p.tech.erase("Computers")
	game.speed=1
	var slow=lore.turns(game,p,"Computers")
	var science=lore.output(game,p)
	sim_town(game,p).pop+=20
	assert(lore.output(game,p)>=science+20 and lore.turns(game,p,"Computers")<=slow)
	p.tech.append("Computers")
	assert(extra==183)
	assert(p.age==14)
	var full=lore.layout()
	assert(full.lanes.size()==15)
	for name in lore.order:
		var a=full.pos[name]
		var children=lore.order.filter(func(k):return lore.nodes[k].needs.size()>0 and lore.nodes[k].needs[0]==name)
		var ys=children.map(func(k):return full.pos[k].y)
		if ys:assert(is_equal_approx(a.y,(ys.min()+ys.max())*.5))
		for other in lore.order:
			var b=full.pos[other]
			if name!=other and a.x==b.x:assert(absf(a.y-b.y)>=lore.ROW)
	print("PASS • all 131 icons and discoveries, 130 primary links, 183 secondary links, visibility, layout, game gates, saves and first fire")
	quit()

## The people's first town, founded if they have none.
func sim_town(game,p):
	if game.towns(p.id).is_empty():assert(game.found(game.units.filter(func(u):return u.owner==p.id)[0])=="")
	return game.towns(p.id)[0]
