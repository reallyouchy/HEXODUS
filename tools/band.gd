extends SceneTree
## Packs what tools/band.py recorded into audio/band/: one file an instrument, {note: sound}, and kit.res with the drums, {name: [sound, loudness]}.
func _init():
	DirAccess.make_dir_recursive_absolute("res://audio/band")
	var total = 0
	for name in DirAccess.get_directories_at("res://build/band"):
		var pack = {}
		for f in DirAccess.get_files_at("res://build/band/" + name):
			if not f.ends_with(".ogg"): continue
			var cut = f.trim_suffix(".ogg")
			var at = cut.rfind("_")
			var sound = AudioStreamOggVorbis.load_from_file("res://build/band/%s/%s" % [name, f])
			if name == "kit": pack[cut.left(at)] = [sound, float(cut.substr(at + 1))]
			else:
				var back = float(cut.substr(at + 1))
				sound.loop = back > 0.0
				sound.loop_offset = back
				pack[int(cut.left(at))] = sound
		var shelf = Resource.new()
		shelf.set_meta("notes", pack)
		var path = "res://audio/band/%s.res" % name
		ResourceSaver.save(shelf, path, ResourceSaver.FLAG_COMPRESS)
		total += FileAccess.get_file_as_bytes(path).size()
	print("OK band ", total / 1048576.0, " MB")
	quit()
