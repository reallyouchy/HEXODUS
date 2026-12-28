extends SceneTree
## The themes: every people in the book, in every age, asks only for instruments that exist and notes they reach; the clock plays them, changes age in place, and falls silent.
func _initialize(): call_deferred("run")
func run():
	var a = load("res://src/anthem.gd").new()
	root.add_child(a)
	var kit = load("res://audio/band/kit.res").get_meta("notes")
	for key in a.BOOK:
		for age in 15:
			var song = a.compose(key, age)
			assert(song.notes.size() > 100 and song.length > 120.0 and song.length < 260.0)
			for n in song.notes:
				if kit.has(n[2]): continue
				assert(ResourceLoader.exists("res://audio/band/%s.res" % n[2]), n[2])
				var pack = load("res://audio/band/%s.res" % n[2]).get_meta("notes")
				var reach = pack.keys().map(func(m): return absf(m - n[3])).min()
				if reach > 5.0: push_error("%s cannot reach %d for %s in age %d" % [n[2], n[3], key, age])
	a.cue("Cleopatra", 4)
	await create_timer(3.0).timeout
	assert(a.playing == ["Cleopatra", 4] and a.level > 0.3 and a.ringing.size() > 0)
	var was = a.place
	a.cue("Cleopatra", 14)
	await create_timer(4.0).timeout
	assert(a.playing[1] == 14 and absf(a.place - was - 4.0) < 0.4)
	print("voices ", a.ringing.size())
	a.cue("", 0)
	await create_timer(2.5).timeout
	assert(a.playing[0] == "" and a.ringing.is_empty())
	print("OK anthem ", a.BOOK.size(), " themes")
	quit()
