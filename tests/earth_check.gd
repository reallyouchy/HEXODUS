extends SceneTree
## Real Earth map: named lakes, sea passages, land bridges, biomes and rivers land where they should.
const Planet=preload("res://src/planet.gd")
func _init():
	for depth in [4,5]:
		var w=Planet.new()
		var t0=Time.get_ticks_msec()
		w.generate(7,{"type":"terra","depth":depth})
		var at=func(la,lo):return w.tiles[w.nearest(w.from_latlon(la,lo))]
		var line=[]
		for q in [["Victoria",-1.,33.],["Caspian",42.,50.5],["Superior",47.7,-87.5],["Baikal",53.5,108.],["Gibraltar",35.95,-5.5],["Bosporus",41.2,29.],["Malacca",2.9,100.8],["Red Sea",20.,38.6],["Panama",9.,-79.7],["Sinai",30.4,32.5],["Sahara",23.,10.],["Amazon",-3.,-60.],["Congo",0.,22.],["Siberia",60.,100.],["Kansas",38.5,-98.],["Germany",51.,10.],["Tibet",33.,88.],["Andes",-17.,-68.],["Greenland",73.,-40.],["Ganges",25.5,83.],["Ukraine",49.,32.],["Mongolia",46.,103.],["Australia",-25.,133.],["Hawaii",19.6,-155.5],["Sri Lanka",7.8,80.7]]:
			var t=at.call(q[1],q[2])
			line.append("%s:%s/%s%s"%[q[0],t.kind,t.bio,"~" if t.river>=0 else ""])
		print("depth ",depth," cells ",w.tiles.size()," ms ",Time.get_ticks_msec()-t0)
		print("  ".join(line))
		print("rivers ",w.tiles.filter(func(t):return t.river>=0 and not t.water).size()," lakes ",w.tiles.filter(func(t):return t.kind=="Lake").size()," land ",snapped(w.tiles.filter(func(t):return not t.water).size()*1./w.tiles.size(),.01))
		assert(at.call(-1.,33.).kind=="Lake")
		assert(at.call(42.,50.5).kind=="Lake")
		assert(at.call(35.95,-5.5).water)
		assert(not at.call(9.,-79.7).water)
		assert(not at.call(30.4,32.5).water)
		assert(at.call(23.,10.).bio=="Desert")
		assert(at.call(-3.,-60.).bio=="Jungle")
	quit()
