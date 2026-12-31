extends SceneTree
## Flat maps of living worlds in the colours of their country, eight on a sheet. Quick, and needs no screen.
## OUT=/tmp/maps.png godot --headless --path . --script tests/alien_maps.gd
func _initialize():
	var sim = load("res://src/simulation.gd").new()
	sim.setup(3, 0, 1, 1, {})
	var F = load("res://src/worldface.gd")
	var img = Image.create(1200, 1200, false, Image.FORMAT_RGB8)
	var n = 0
	for q in sim.galaxy.systems:
		if n >= 8: break
		if q.name == sim.galaxy.systems[sim.galaxy.home].name or q.get("habitable", 0) < 1: continue
		for b in sim.sky(q.name).bodies:
			if n >= 8 or not b.get("living", false) or "Garden" not in b.nature.climes and n < 6: continue
			var made = F.make(sim, b.name)
			var w = made.planet
			var pts = w.tiles.map(func(t): return t.p)
			var last = 0
			for y in 145: for x in 295:
				var lat = (0.5 - y / 145.0) * PI
				var lon = x / 295.0 * TAU
				var v = Vector3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon))
				# Walk to the nearest tile from the one before.
				while true:
					var best = last
					for a in w.tiles[last].adj: if pts[a].distance_squared_to(v) < pts[best].distance_squared_to(v): best = a
					if best == last: break
					last = best
				var t = w.tiles[last]
				var c = w.palette.get("Sea" if not t.adj.any(func(a): return not w.tiles[a].water) else "Shoal") if t.water else w.palette.get("Mountains" if t.kind in ["Mountains", "Volcano"] else t.bio, Color.MAGENTA)
				img.set_pixel(5 + 600 * (n % 2) + x * 2, 5 + 300 * (n / 2) + y * 2, c)
				img.set_pixel(6 + 600 * (n % 2) + x * 2, 5 + 300 * (n / 2) + y * 2, c)
				img.set_pixel(5 + 600 * (n % 2) + x * 2, 6 + 300 * (n / 2) + y * 2, c)
				img.set_pixel(6 + 600 * (n % 2) + x * 2, 6 + 300 * (n / 2) + y * 2, c)
			print(n, " ", b.name, " ", b.nature.words)
			n += 1
	img.save_png(OS.get_environment("OUT"))
	quit()
