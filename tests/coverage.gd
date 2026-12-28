extends SceneTree
## Every identity in the game, read from the live rosters, against the model, set and card it should have.
## WRITE=1 also writes docs/coverage/manifest.json and docs/coverage/CHECKLIST.md. REVIEW is kept by hand in docs/coverage/review.json.
const Rules = preload("res://src/rules.gd")
const Clans = preload("res://src/clans.gd")
const Governors = preload("res://src/governors.gd")
const Heavens = preload("res://src/heavens.gd")
const Stages = preload("res://src/stages.gd")
const Shots = preload("res://src/shots.gd")
const Troupe = preload("res://src/cast.gd")
const Foley = preload("res://src/foley.gd")
const Legends = preload("res://src/ui/legends.gd")
var wrong = []
var rows = []
var bodies = {}
var sets = {}

func expect(ok, words): if not ok: wrong.append(words)

func add(group, name, key, age = -1):
	var note = Troupe.card(key)
	var model = "res://art/court/%s.glb" % key
	var place = "res://art/stages/%s.glb" % key
	var label = "%s/%s%s" % [group, name, "/%d" % age if age >= 0 else ""]
	expect(key != "", label + " has no presentation of its own")
	if key == "": return
	expect(Stages.has(key), label + " has no scene: " + key)
	for path in [model, place]:
		expect(FileAccess.file_exists(path), label + " is missing " + path)
		expect(ResourceLoader.exists(path), label + " is not imported: " + path)
	if not Stages.has(key) or not FileAccess.file_exists(model) or not FileAccess.file_exists(place): return
	for pair in [[bodies, model], [sets, place]]:
		var sum = FileAccess.get_md5(pair[1])
		expect(not pair[0].has(sum), "%s shares %s with %s" % [label, pair[1].get_file(), pair[0].get(sum, "")])
		pair[0][sum] = label
	var s = Stages.scene(key)
	var said = [Stages.line(key, "greet"), Stages.line(key, "Pleased"), Stages.line(key, "Angry")]
	for l in said: expect(str(l) != "", label + " has a line missing")
	expect(said[0] != said[1] and said[1] != said[2], label + " says one thing twice")
	if group != "civilization":
		for f in ["beat", "costume", "scene", "cue", "air"]: expect(str(note.get(f, "")) != "", label + " has no " + f)
		expect(Foley.CUES.has(note.get("cue", "")) and Foley.AIRS.has(note.get("air", "")), label + " has an unknown sound")
		for f in [["cue", Foley.CUES], ["air", Foley.AIRS]]:
			var file = f[1].get(note.get(f[0], ""), [""])[0]
			expect(file == "" or ResourceLoader.exists("res://audio/%s.ogg" % file), label + " calls for a recording that is not there: " + file)
	if group == "person":
		expect(ResourceLoader.exists("res://art/cards/%s.webp" % key.to_lower()), label + " has no moving card")
		for f in ["about", "known", "source"]: expect(str(note.get(f, "")) != "", label + " has no " + f)
	var face = Troupe.portrait(key) if group != "civilization" else ("res://art/faces/%s.webp" % key.to_lower())
	expect(face != "" and ResourceLoader.exists(face), label + " has no portrait of its own")
	rows.append({"id": key, "group": group, "name": name, "age": age, "model": model, "set": place, "costume": note.get("costume", ""), "scene": note.get("scene", ""), "action": note.get("beat", ""),
		"camera": s.get("cam", []), "shot": Troupe.Data.SHOTS.get(key, Shots.OF.get(key, [])), "lighting": {"sky": s.get("sky", []), "sun": s.get("sun", []), "key": s.get("key", []), "rim": s.get("rim", [])},
		"dialogue": said, "audio": {"work": note.get("cue", ""), "place": note.get("air", ""), "speech": "subtitles only, no recording"}, "source": note.get("source", "tools/court.py and tools/rulers.py"),
		"portrait": face, "bytes": [FileAccess.get_file_as_bytes(model).size(), FileAccess.get_file_as_bytes(place).size()]})

func _initialize():
	for row in Rules.RULERS: add("civilization", row[0], row[6])
	for lead in Stages.CONSORTS: expect(ResourceLoader.exists("res://art/court/%s.glb" % Stages.CONSORTS[lead][0]), "No model for " + Stages.CONSORTS[lead][0])
	for row in Clans.STATES: add("state", row[0], Troupe.lookup().get("state:" + row[0], ""))
	for row in Clans.CLANS: add("clan", row[0], Troupe.lookup().get("clan:" + row[0], ""))
	add("free", "Free city", "FreeCity")
	for k in Rules.PEOPLE: if not Heavens.KIN.has(k): add("person", k, Troupe.of_person(k))
	expect(Rules.AGES.size() == 15, "There are %d ages" % Rules.AGES.size())
	for k in Governors.POOL:
		if Heavens.KIN.has(k): continue
		# Governors of the space ages have one look. The rest dress for each age.
		if Governors.POOL.keys().find(k) >= 10: add("warden", k, Troupe.of_governor(k, 12))
		else: for a in Rules.AGES.size(): add("governor", k, Troupe.of_governor(k, a), a)
	var known = rows.map(func(r): return r.id)
	for k in Troupe.Data.CARDS: expect(k in known or wrong.any(func(w): return k in w), "Nobody in the rosters is played by " + k)
	var review = {}
	if FileAccess.file_exists("res://docs/coverage/review.json"): review = JSON.parse_string(FileAccess.get_file_as_string("res://docs/coverage/review.json"))
	var tally = {}
	for r in rows:
		r.review = review.get(r.id, "not reviewed")
		if not tally.has(r.group): tally[r.group] = [0, 0]
		tally[r.group][0] += 1
		if str(r.review).begins_with("approved"): tally[r.group][1] += 1
	for g in tally: print("%s: %d in place, %d approved by eye" % [g, tally[g][0], tally[g][1]])
	if OS.has_environment("WRITE"):
		DirAccess.make_dir_recursive_absolute("res://docs/coverage")
		FileAccess.open("res://docs/coverage/manifest.json", FileAccess.WRITE).store_string(JSON.stringify(rows, " ", false))
		var text = "# Who stands on which stage\n\nWritten by `WRITE=1 godot --headless --path . --script tests/coverage.gd`. The last column is kept by hand in `review.json`.\n"
		for g in tally:
			text += "\n## %s: %d in place, %d approved by eye\n\n| | Name | Presentation | Review |\n|---|---|---|---|\n" % [g.capitalize(), tally[g][0], tally[g][1]]
			for r in rows: if r.group == g: text += "| %s | %s%s | %s | %s |\n" % ["x" if str(r.review).begins_with("approved") else " ", r.name, " · " + Rules.AGES[r.age] if r.age >= 0 else "", r.id, r.review]
		FileAccess.open("res://docs/coverage/CHECKLIST.md", FileAccess.WRITE).store_string(text)
	for w in wrong.slice(0, 40): print("  ", w)
	print("COVERAGE ", "PASS" if wrong.is_empty() else "%d faults" % wrong.size())
	quit(0 if wrong.is_empty() else 1)
