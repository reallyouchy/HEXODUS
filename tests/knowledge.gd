extends SceneTree
const Sim=preload("res://src/simulation.gd")

func _init():
	var game=Sim.new()
	game.setup(78,0,1)
	var lore=game.lore
	assert(lore.order.size()==131)
	assert(lore.layout().pos.size()==131)
	for name in lore.order:
		for n in lore.nodes[name].needs: assert(lore.order.find(n)<lore.order.find(name),name)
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
	var early={"tech":lore.order.filter(func(k):return lore.nodes[k].age<10 and k!="Theater")+["Jazz"],"target":"Jazz","progress":{}}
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
	assert(extra==99)
	assert(p.age==14)
	var full=lore.layout()
	assert(full.lanes.size()==15)
	# One page holds every discovery, in columns and rows of even width. Only the middle of a fork stands between two rows.
	assert(full.pos.values().all(func(a):return is_equal_approx(fmod(a.x+lore.CARD/2+lore.COLUMN/2,lore.COLUMN),0.0) or is_equal_approx(fmod(a.x+lore.CARD/2+lore.COLUMN/2,lore.COLUMN),lore.COLUMN)))
	var ends=lore.order.filter(func(k):return not lore.order.any(func(o):return lore.nodes[o].needs and lore.nodes[o].needs[0]==k)).map(func(k):return full.pos[k].y)
	ends.sort()
	for i in range(1,ends.size()):assert(is_equal_approx(ends[i]-ends[i-1],lore.ROW))
	for name in lore.order:
		var a=full.pos[name]
		assert(a.y+lore.bottom(name)<=full.size.y,name)
		# Every card stands between the boundaries of its own age, and none covers another or its name.
		assert(full.lanes.any(func(l):return l[0]==lore.nodes[name].age and a.x>l[1] and a.x+lore.CARD<l[1]+l[2]),name+" outside its age")
		for other in lore.order: assert(name==other or absf(a.x-full.pos[other].x)>=149 or absf(a.y-full.pos[other].y)>=lore.ROW-1,name+" on "+other)
		if lore.nodes[name].needs.is_empty():continue
		# The line to it comes from its first requirement and runs through no other card.
		var way=full.paths[name]
		var from=full.pos[lore.nodes[name].needs[0]]
		assert(way[0]==from+Vector2(lore.CARD,lore.CARD/2) and way[-1]==a+Vector2(0,lore.CARD/2),name)
		# It is straight, or steps once, right behind the card it comes from.
		assert(way.size()==2 or way.size()==4 and way[1].x<from.x+lore.COLUMN,name)
		for i in way.size()-1:
			assert(is_equal_approx(way[i].x,way[i+1].x) or is_equal_approx(way[i].y,way[i+1].y),name+" has a crooked line")
			for other in lore.order:
				if other in [name,lore.nodes[name].needs[0]]:continue
				var card=Rect2(full.pos[other],Vector2.ONE*lore.CARD)
				assert(not card.intersects(Rect2(way[i],Vector2.ZERO).expand(way[i+1]).grow(1)),"the line to "+name+" runs through "+other)
	# A single way on is straight, and no two lines cross.
	for name in lore.order:
		var next=lore.order.filter(func(k):return lore.nodes[k].needs and lore.nodes[k].needs[0]==name)
		assert(next.size()!=1 or full.paths[next[0]].size()==2,name+" has no straight way on")
	for one in full.paths:
		for two in full.paths:
			if one>=two or lore.nodes[one].needs[0]==lore.nodes[two].needs[0]:continue
			for i in full.paths[one].size()-1:
				var a=Rect2(full.paths[one][i],Vector2.ZERO).expand(full.paths[one][i+1]).grow(1)
				for j in full.paths[two].size()-1:
					assert(not a.intersects(Rect2(full.paths[two][j],Vector2.ZERO).expand(full.paths[two][j+1]).grow(1)),"the lines to "+one+" and "+two+" meet")
	for fork in lore.Data.FORKS:
		for k in lore.Data.FORKS[fork]:assert(lore.nodes[k].needs[0]==fork,k)
	print("PASS • all 131 icons and discoveries, 99 further requirements, visibility, layout, game gates, saves and first fire")
	quit()

## The people's first town, founded if they have none.
func sim_town(game,p):
	if game.units.filter(func(u):return u.owner==p.id).is_empty() and game.towns(p.id).is_empty():game.spawn(p.id,"Hunter-gatherer",game.world.starts[p.id])
	if game.towns(p.id).is_empty():assert(game.found(game.units.filter(func(u):return u.owner==p.id)[0])=="")
	return game.towns(p.id)[0]
