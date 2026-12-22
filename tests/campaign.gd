extends SceneTree
const Sim=preload("res://src/simulation.gd")
func _init():
	var game=Sim.new()
	game.setup(1847,0,1)
	var u=game.units[0]
	u.at=game.world.patch(u.at,2).filter(func(i):return game.world.tiles[i].bio in game.world.WOODS)[0]
	assert(game.harvest(u,false,"Wood")=="")
	assert(game.p.stock.Wood==1)
	# The game rules set an ending at turn 320 if nobody has won before.
	for i in 325:
		game.ai()
		game.next_turn()
		if i==23:
			assert(game.save_game("test"))
			game=Sim.new()
			assert(game.load_game("test"))
		if i%12==0:print(game.turn,"  ",game.p.age," ",game.p.target,"  ",game.towns(0).map(func(c):return [c.pop,c.prod,c.built]),game.p.projects)
		if game.winner>=0:break
	assert(game.winner>=0 and game.ending!="")
	print(game.winner," ",game.ending)
	quit()
