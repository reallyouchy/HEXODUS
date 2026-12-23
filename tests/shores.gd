extends SceneTree
## The true Earth's shores: cliffs where the real coast has them, beaches where it has not, on every size of
## world. Run with a file name after -- to draw the shores of each world as a picture.
const CLIFFS = {"Geirangerfjord": [62.1, 5.5], "Lofoten": [68.0, 14.0], "Dover": [50.9, 0.8], "Etretat": [49.9, 0.6], "Cornwall": [50.2, -5.2], "Moher": [52.9, -9.6], "Biscay": [43.5, -5.0], "Sagres": [37.2, -8.9],
"Riviera": [43.8, 7.6], "Dalmatia": [43.5, 16.0], "Lycia": [36.3, 29.8], "Crimea": [44.5, 34.0], "Cape Town": [-34.2, 18.5], "Wild Coast": [-32.0, 29.0], "Guardafui": [11.5, 51.0], "Dhofar": [16.9, 54.0],
"Sanriku": [39.5, 141.9], "Kamchatka": [54.0, 159.8], "Primorye": [46.0, 138.0], "Kimberley": [-15.5, 124.3], "Nullarbor": [-31.9, 128.0], "Twelve Apostles": [-38.6, 143.0], "Fiordland": [-45.3, 167.0],
"Big Sur": [36.2, -121.7], "Inside Passage": [53.0, -129.5], "Newfoundland": [47.6, -53.0], "Baffin": [70.5, -68.8], "Greenland": [65.0, -39.5], "Atacama": [-22.0, -70.2], "Patagonia": [-47.0, -66.0], "Chilean fjords": [-48.5, -74.8], "Sahara": [26.3, -14.3]}
const BEACHES = {"Jutland": [56.0, 8.2], "Holland": [52.5, 4.6], "Landes": [44.5, -1.2], "Poland": [54.5, 17.5], "Rimini": [44.2, 12.5], "Nile Delta": [31.4, 31.0], "Sirte": [30.6, 18.5], "Senegal": [16.0, -16.5], "Niger Delta": [4.4, 6.2],
"Namib": [-24.0, 14.5], "Mozambique": [-19.8, 34.9], "Somalia": [3.5, 46.8], "Emirates": [24.5, 54.0], "Indus": [24.3, 67.6], "Kerala": [10.0, 76.2], "Coromandel": [12.0, 79.9], "Bengal": [21.8, 89.0], "Mekong": [9.5, 106.0],
"Jiangsu": [33.0, 120.8], "Eighty Mile": [-19.2, 121.0], "Gold Coast": [-28.0, 153.4], "Coorong": [-36.4, 139.3], "Texas": [28.0, -96.8], "Florida": [28.0, -80.6], "Outer Banks": [35.3, -76.0], "Yucatan": [21.2, -88.5],
"Mosquito Coast": [13.5, -83.6], "Guianas": [6.0, -55.5], "Amazon": [0.5, -50.0], "Rio Grande do Sul": [-31.0, -51.0], "Yukon": [61.5, -165.5], "North Slope": [70.6, -152.0], "Hudson Bay": [56.0, -87.0], "Yamal": [71.5, 68.5]}
func _init():
	var draw = OS.get_cmdline_user_args()
	var sizes = [["Small", {"freq": 11}], ["Standard", {"depth": 4}], ["Large", {"freq": 24}], ["Huge", {"depth": 5}]]
	var failed = false
	for size in sizes:
		var map = {"type": "terra"}
		map.merge(size[1])
		var sim = preload("res://src/simulation.gd").new()
		sim.setup(5, 0, 1, 1, {"map": map})
		var w = sim.world
		var right = 0
		var asked = 0
		var wrong = []
		for want in [true, false]:
			var list = CLIFFS if want else BEACHES
			for name in list:
				var at = w.from_latlon(list[name][0], list[name][1])
				# The shore closest to the place, and every edge about as near.
				var edges = []
				for i in w.rings(w.nearest(at), 2):
					if w.tiles[i].water: continue
					for j in w.tiles[i].adj:
						if not w.tiles[j].water or w.tiles[j].kind == "Lake" or w.tiles[j].bio == "Sea ice": continue
						edges.append([((w.tiles[i].p + w.tiles[j].p) * 0.5).normalized().distance_to(at), w.edge_cliff(i, j)])
						assert(w.edge_cliff(i, j) == w.edge_cliff(j, i))
				if edges.is_empty(): continue
				edges.sort()
				var near = edges.filter(func(e): return e[0] < edges[0][0] + 0.35 * w.spacing)
				asked += 1
				if near.filter(func(e): return e[1] == want).size() * 2 >= near.size(): right += 1
				else: wrong.append(name)
		var steep = 0
		var shore = 0
		var img = Image.create(1440, 720, false, Image.FORMAT_RGB8)
		if draw:
			var last = 0
			for y in 720:
				for x in 1440:
					last = w.nearest_from(w.from_latlon(90.0 - (y + 0.5) / 4.0, (x + 0.5) / 4.0 - 180.0), last)
					var t = w.tiles[last]
					img.set_pixel(x, y, Color("1c3850") if t.water else (Color("6a6a60") if t.kind in ["Hills", "Mountains", "Volcano"] else Color("8a9468")))
		for i in w.tiles.size():
			if w.tiles[i].water: continue
			for j in w.tiles[i].adj:
				if not w.tiles[j].water or w.tiles[j].kind == "Lake": continue
				shore += 1
				var high = w.edge_cliff(i, j)
				if high: steep += 1
				if not draw: continue
				var ends = w.tiles[i].corners.filter(func(q): return w.tiles[j].corners.any(func(o): return o.distance_to(q) < 0.001))
				if ends.size() < 2: continue
				for k in 25:
					var ll = w.latlon(ends[0].slerp(ends[1], k / 24.0))
					var o = Vector2i(int(fposmod((ll[1] + 180.0) * 4.0, 1440.0)), clampi(int((90.0 - ll[0]) * 4.0), 1, 718))
					for p in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN]: img.set_pixelv(Vector2i(posmod(o.x + p.x, 1440), o.y + p.y), Color("ff3020") if high else Color("ffe070"))
		landings(w)
		if draw: img.save_png(draw[0] + size[0] + ".png")
		print("%s: %d of %d known shores right, %d%% of the coast is cliff. Not right: %s" % [size[0], right, asked, 100 * steep / maxi(1, shore), ", ".join(wrong)])
		if right < asked * 0.85: failed = true
	assert(not failed)
	# A saved world comes back with the same shores, on the true Earth and elsewhere.
	for map in [{"type": "terra", "freq": 11}, {"type": "earth"}]:
		var sim = preload("res://src/simulation.gd").new()
		sim.setup(5, 0, 1, 1, {"map": map})
		landings(sim.world)
		var again = preload("res://src/simulation.gd").new()
		assert(again.from_bytes(sim.to_bytes()))
		for i in sim.world.tiles.size():
			for j in sim.world.tiles[i].adj: assert(sim.world.edge_cliff(i, j) == again.world.edge_cliff(i, j))
	print("PASS • the shores of the true Earth")
	quit()

## Every island and continent keeps at least one edge where a boat can land, and lone islands have both kinds.
func landings(w):
	var seen = {}
	var walls = 0
	var lone = 0
	for i in w.tiles.size():
		if w.tiles[i].get("islet", false):
			lone += 1
			if w.tiles[i].adj.any(func(j): return w.edge_cliff(i, j)): walls += 1
		if w.tiles[i].water or seen.has(i): continue
		var land = [i]
		seen[i] = true
		var shore = 0
		var open = 0
		for x in land:
			for j in w.tiles[x].adj:
				if not w.tiles[j].water:
					if not seen.has(j):
						seen[j] = true
						land.append(j)
				elif w.tiles[j].kind != "Lake":
					shore += 1
					if not w.edge_cliff(x, j): open += 1
		assert(shore == 0 or open > 0)
	print("  %d of %d lone islands have cliffs" % [walls, lone])
	if lone > 5: assert(walls > 0)
