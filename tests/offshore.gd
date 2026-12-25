extends SceneTree
## Wonders of the sea are never stranded far out in the ocean.
func _init():
	for s in [1847,12,34803,102]:
		var w=preload("res://src/planet.gd").new()
		w.generate(s)
		var gap=w.offing()
		var found={}
		for i in w.tiles.size():
			var t=w.tiles[i]
			if t.get("natural_id",-1) in w.MARINE_NATURALS and t.wonder_center==i:found[t.natural]=gap[i]
		print(s," ",found)
		assert(found.size()>=6)
		for k in found:assert(found[k]<=w.OFFSHORE+1,k)
	quit()
