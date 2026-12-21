extends SceneTree
const A=preload("res://src/almanac.gd")
func _init():
	for n in ["cover","sky","water","terrain","woodland","river"]:
		assert(load("res://art/"+n+".gdshader").get_shader_uniform_list().size()>0)
	var sim=preload("res://src/simulation.gd").new()
	sim.setup(78,0,1)
	var crop={"kind":"Plains","water":false,"sown":0,"harvest_turn":33}
	for k in 256:
		var t=k+1
		assert(A.day(t)==int(k/4.)%32 and A.hour(t)==k%4)
		assert(A.moon(t)==int(k/4.)%8 and A.season(t)==int(k/32.)%4)
		assert(A.season(t,-1.)==(A.season(t)+2)%4)
		sim.turn=t
		assert(sim.crop_state(crop)==("growing" if t<33 else "ripe"))
		sim.skies.step(sim.world,sim.world.rand,t)
	var tile={"p":Vector3.UP,"heat":.35}
	assert(A.heat(113,tile)<A.heat(49,tile)-.38)
	tile.p=Vector3.RIGHT
	assert(is_equal_approx(A.heat(113,tile),A.heat(49,tile)))
	print("PASS • two years, moon, day, hemispheres, weather and crops")
	quit()
