extends SceneTree
const Sim=preload("res://src/simulation.gd")
func env(k,d): return int(OS.get_environment(k)) if OS.get_environment(k) else d
func _init():
	var turns=env("TURNS",320)
	var limit=env("LIMIT",320)
	var game=Sim.new()
	game.setup(env("SEED",1847),0,1,env("PACE",1),{"turn_limit":limit,"victories":[]})
	var reached={}
	var moves=0
	var folks=0
	for i in turns:
		game.ai()
		game.next_turn()
		for f in game.players:
			var a=f.age
			if not reached.has(f.id):reached[f.id]={}
			for k in a+1:if not reached[f.id].has(k):reached[f.id][k]=game.turn
		var out=game.cities.filter(func(c):return c.get("migration",0)<0).reduce(func(s,c):return s-c.migration,0)
		moves+=out
		folks+=game.cities.reduce(func(s,c):return s+c.pop,0)
		if i%20==19:
			print(game.turn," world ",game.age_at(game.turn)," moved ",moves," folk ",folks,"  ",game.players.map(func(f):return "a%d t%d s%d c%d p%d"%[f.age,f.tech.size(),roundi(game.lore.output(game,f)),game.towns(f.id).size(),game.towns(f.id).reduce(func(s,c):return s+c.pop,0)]))
		if game.winner>=0:print("won ",game.winner," ",game.ending);break
	var line=[]
	for a in 15:
		var got=reached.values().filter(func(r):return r.has(a)).map(func(r):return r[a])
		got.sort()
		if got:line.append("%d:%s"%[a,got])
	print("AGES ","  ".join(line))
	quit()
