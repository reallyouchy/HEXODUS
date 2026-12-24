extends SceneTree
## Interstellar contacts, light-delayed diplomacy, charters and wormhole expeditions; captures.
var app
var tick=0
func _initialize():
	root.size=Vector2i(1600,900)
	app=load("res://Main.tscn").instantiate()
	root.add_child.call_deferred(app)
func grab(name):
	var im=root.get_texture().get_image()
	im.resize(1280,720)
	im.save_jpg("user://"+name+".jpg",.85)
func _process(_d):
	tick+=1
	var sim=app.sim if app else null
	if tick==60:app.launch()
	if tick==120:
		sim=app.sim
		sim.p.tech+=["Currency","Interstellar Propulsion","Stellar Engineering Science","Black Hole Singularity","Space Navigation","Galactic Charter"]
		sim.stash(sim.p,"Components",200)
		sim.p.stock.Gold=500
		sim.towns(sim.p.id) if true else null
		var gx=sim.galaxy
		assert(gx.polities.size()>=4)
		var q=gx.polities[0]
		sim.p.stars.probed[gx.systems[q.home].name]=true
		sim.ties.discover(sim,sim.p)
		assert(sim.ties.contacts(sim.p).has(q.name))
		assert(sim.ties.propose(sim,sim.p,q.name,"Greetings")=="")
		var due=sim.ties.contacts(sim.p)[q.name].pending[0].due
		sim.turn=due
		var rng=RandomNumberGenerator.new()
		sim.ties.turn(sim,sim.p,rng)
		assert(sim.ties.contacts(sim.p)[q.name].pending.is_empty())
		var col=gx.systems[gx.polities[1].home].name
		sim.p.stars.colonies[col]=sim.turn-200
		assert(sim.colony_state(sim.p,col).autonomous)
		assert(sim.ties.charter(sim,sim.p,col)=="")
		assert(sim.cosmos.galaxies.size()>60)
		var target=sim.cosmos.galaxies[5].name
		assert(sim.cosmos.launch(sim,sim.p,target)=="")
		sim.turn=sim.p.stars.expeditions[0].arrive
		sim.cosmos.turn(sim,sim.p)
		assert(sim.cosmos.charted(sim.p)==1)
		print("PASS • stars logic")
		app.open_galaxy()
		app.star_sel=gx.systems[q.home].name
		app.starmap.selected=app.star_sel
		app.rebuild()
	if tick==180:grab("cap_galaxy_politics")
	if tick==185:app.open_cosmos()
	if tick==240:grab("cap_cosmic_web")
	if tick==245:quit()
	return false
