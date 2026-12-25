extends SceneTree
const Stages = preload("res://src/stages.gd")
## Packs each ruler's hall into build/web/halls/<ruler>.pck for the browser. Run after an import:
## godot --headless --script tools/halls.gd
func _init():
	DirAccess.make_dir_recursive_absolute("res://build/web/halls")
	var total = 0
	var count = 0
	for file in DirAccess.get_files_at("res://art/court"):
		if not file.ends_with(".glb"): continue
		var key = file.get_basename()
		# A consort travels in the file of the ruler they stand beside.
		if Stages.CONSORTS.values().any(func(p): return p[0] == key):
			if FileAccess.file_exists("res://build/web/halls/%s.pck" % key): DirAccess.remove_absolute("res://build/web/halls/%s.pck" % key)
			continue
		var queue = ["res://art/court/%s.glb" % key, "res://art/stages/%s.glb" % key]
		if Stages.CONSORTS.has(key): queue.append("res://art/court/%s.glb" % Stages.CONSORTS[key][0])
		var pack = PCKPacker.new()
		pack.pck_start("res://build/web/halls/%s.pck" % key)
		var done = {}
		while queue:
			var path = queue.pop_back()
			if done.has(path) or not FileAccess.file_exists(path + ".import"): continue
			done[path] = true
			var note = ConfigFile.new()
			note.load(path + ".import")
			var made = note.get_value("remap", "path", "")
			if made == "": made = note.get_value("remap", "path.s3tc", "")
			assert(made != "")
			pack.add_file(path + ".import", path + ".import")
			pack.add_file(made, made)
			for d in ResourceLoader.get_dependencies(path):
				var need = d.get_slice("::", 2) if "::" in d else d
				if need.begins_with("res://art/court/") or need.begins_with("res://art/stages/"): queue.append(need)
		pack.flush()
		var size = FileAccess.get_file_as_bytes("res://build/web/halls/%s.pck" % key).size()
		total += size
		count += 1
	print("HALLS %d files, %.1f MB" % [count, total / 1048576.0])
	quit()
