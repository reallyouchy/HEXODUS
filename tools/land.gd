extends SceneTree
## Writes what lies on every tile of the scenarios' Earth, for tools/scenarios.py to set its towns down on.
## godot --headless --script tools/land.gd -- name "lat/lon/radius,..."
## One figure a tile: 0 open ground, 1 water, 2 mountains, 3 ice, 4 a great river, 5 a natural wonder.
const Sim = preload("res://src/simulation.gd")
## Natural wonders this coarse Earth can only hold in the wrong country, or in the way of a capital (the same list as in scenarios.py).
const OMIT = [10, 17, 21, 27, 31, 37, 38, 41, 45, 46, 48, 49]
func _init():
	var a = OS.get_cmdline_user_args()
	var isles = Array(a[1].split(",", false)).map(func(q): return Array(q.strip_edges().split("/")).map(func(x): return float(x))) if a.size() > 1 else []
	var w = Sim.new().world
	w.generate(1775, {"type": "terra", "freq": 48, "seed": 1775, "tsl": true, "homes": [], "seats": 0, "minors": 0, "isles": isles, "sail": true, "wonders": range(Sim.Planet.NATURALS.size()).filter(func(k): return not k in OMIT), "start_civs": []})
	var out = ""
	for i in w.tiles.size():
		var t = w.tiles[i]
		out += "1" if t.water else ("5" if w.hallowed(i) else ("4" if t.get("navigable", false) or w.waterway(i) else ("3" if t.bio in ["Ice", "Sea ice"] else ("2" if t.kind in ["Mountains", "Volcano"] else "0"))))
	var f = FileAccess.open("res://tools/land/%s.txt" % a[0], FileAccess.WRITE)
	f.store_string(out)
	f.close()
	quit()
