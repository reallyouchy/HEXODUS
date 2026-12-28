extends SceneTree
## Writes a theme's notes in every age for tools/listen.py: godot --headless --script tools/listen.gd -- Cleopatra
func _init():
	var a = preload("res://src/anthem.gd").new()
	var few = "compare" in OS.get_cmdline_user_args()
	for who in OS.get_cmdline_user_args():
		if who == "compare": continue
		for age in ([0, 5, 8, 11, 14] if few else range(15)):
			var t = Time.get_ticks_msec()
			var song = a.compose(who, age)
			print(who, " ", age, " ", song.notes.size(), " notes ", Time.get_ticks_msec() - t, " ms")
			var f = FileAccess.open("res://build/anthem_%s_%d.json" % [who, age], FileAccess.WRITE)
			f.store_string(JSON.stringify({"length": song.length, "notes": song.notes, "section": song.section, "order": song.order, "seats": a.SEATS, "pans": [-0.6, -0.3, 0.0, 0.3, 0.6]}))
	a.free()
	quit()
