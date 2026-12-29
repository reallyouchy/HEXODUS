extends SceneTree
## What the leader of every scenario from history knows at the start. OUT names a folder for a map of each.
const Sim = preload("res://src/simulation.gd")
const Charts = preload("res://src/charts.gd")
func _init():
	var out = OS.get_environment("OUT")
	var w = Sim.new().world
	w.generate(1775, {"type": "terra", "depth": 4, "minors": 0, "seats": 1, "tsl": false})
	var land = range(w.tiles.size()).filter(func(i): return not w.tiles[i].water).size()
	var sheet = Image.create(8 * 182, 9 * 92, false, Image.FORMAT_RGB8)
	var n = 0
	var bad = 0
	for file in DirAccess.get_files_at("res://scenarios"):
		if not file.ends_with(".json"): continue
		var s = Sim.Scenario.open("res://scenarios/" + file)
		var got = Charts.seen(w, s, s.you)
		var towns = Charts.places(s.peoples[s.you]).map(func(h): return w.nearest(w.from_latlon(h[0], h[1])))
		var missing = towns.filter(func(i): return not w.patch(i, 1).any(func(j): return got.has(j)))
		if missing or got.size() < 8:
			bad += 1
			print("FAIL ", file, " ", got.size(), " tiles, towns outside: ", missing.size(), " of ", towns.size())
		var other = s.peoples.keys().filter(func(k): return k != s.you)
		if other: assert(Charts.seen(w, s, other[0]).size() > 0)
		if out:
			var hint = 0
			for y in 90: for x in 180:
				hint = w.locate(w.from_latlon(89 - y * 2, x * 2 - 179), hint)
				var t = w.tiles[hint]
				var c = Color("1d4a78") if t.water else Color("8fae5a")
				sheet.set_pixel(n % 8 * 182 + x, n / 8 * 92 + y, c if got.has(hint) else c.darkened(0.78))
		n += 1
	if out: sheet.save_png(out + "/charts.png")
	print("PASS • %d scenarios know their own time" % n if not bad else "FAILED %d" % bad)
	quit(0 if not bad else 1)
