extends SceneTree
## Loads every script once, so that a slip in any of them shows without a game being played.
func _init():
	var bad = 0
	for dir in ["res://src/", "res://src/ui/"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd"):
				var s = load(dir + f)
				if s == null or not s.can_instantiate():
					bad += 1
					print("ERROR broken: ", f)
	print("OK compile" if bad == 0 else "ERROR %d broken" % bad)
	quit(int(bad > 0))
