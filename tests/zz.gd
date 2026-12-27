extends SceneTree
func _initialize():
	var S = load("res://src/simulation.gd")
	var s = S.new()
	var o = []
	for x in s.CIVS:
		var k = x[5]
		o.append("%s %s" % [k, str(s.BUILD[k].slice(0,3)) if k in s.BUILD else ("INFRA " + str(s.Works.INFRA[k].get("tech","")) if k in s.Works.INFRA else "?")])
	print("; ".join(o))
	print("GEN ", "; ".join(s.BUILD.keys().filter(func(k): return k not in s.WONDERS and not s.CIVS.any(func(x): return x[5] == k)).map(func(k): return k + ":" + s.BUILD[k][0] + ":" + str(s.BUILD[k][1]))))
	print("INFRA ", s.Works.INFRA.keys())
	print("own ", s.CIVS.map(func(x): return s.Works.INFRA.get(x[5], {}).get("own", "")).filter(func(e): return str(e) != ""))
	quit()
