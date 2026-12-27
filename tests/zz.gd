extends SceneTree
func _initialize():
	var S = load("res://src/simulation.gd")
	for sd in [5,9]:
		var play = S.new()
		play.setup(sd, 0, 0, 1, {})
		for i in 160:
			play.next_turn()
			if i % 40 == 39: print(sd," t",i+1," ",play.players.map(func(q): return [q.age, q.tech.size(), play.towns(q.id).map(func(c): return "%s%d/%s" % ["camp " if c.has("camp") or c.get("temp",0) else "", c.pop, c.job]), play.troops(q.id).size()]))
	quit()
