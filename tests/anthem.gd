extends SceneTree
## The themes: every people in the book, in every age, asks only for instruments that exist and notes they reach; the clock plays them, changes age in place, and falls silent.
func _initialize(): call_deferred("run")
func run():
	var a = load("res://src/anthem.gd").new()
	root.add_child(a)
	var kit = load("res://audio/band/kit.res").get_meta("notes")
	for key in a.BOOK:
		var row = a.BOOK[key]
		for k in ["root", "mode", "bpm", "beats", "solo", "second", "low", "old", "bow", "pluck", "harp", "drums", "grace", "a", "b"]: if not row.has(k): push_error("%s has no %s" % [key, k])
		for t in ["a", "b"]:
			# Each tune is eight bars, and every bar line falls where a bar ends.
			var at = 0.0
			var bars = 0
			for w in row[t].split("|"):
				var line = a.read(w + " 1")
				at = line[-1][0]
				bars += 1
				if absf(at - row.beats) > 0.01: push_error("%s: bar %d of %s has %s beats" % [key, bars, t, at])
				for n in line: if n[2] < -4 or n[2] > 11: push_error("%s: %s leaves the voice's reach in bar %d" % [key, t, bars])
			if bars != 8: push_error("%s: %s has %d bars" % [key, t, bars])
		var kit_row = a.RHYTHMS[row.drums]
		for part in kit_row: for who in kit_row[part]: if kit_row[part][who].length() != (12 if row.beats == 3 or row.get("swing", false) else 16): push_error("%s: the drums do not fit the metre" % key)
		if row.root < 52 or row.root > 63: push_error("%s: the home note is out of range" % key)
		for age in 15:
			var song = a.compose(key, age)
			if song.length < 145.0 or song.length > 235.0: push_error("%s: a cycle of %d seconds" % [key, song.length])
			var low = {}
			var high = {}
			for n in song.notes:
				low[n[2]] = minf(low.get(n[2], 999.0), n[3])
				high[n[2]] = maxf(high.get(n[2], -999.0), n[3])
			for who in low:
				if kit.has(who): continue
				if not a.REACH.has(who) or not ResourceLoader.exists("res://audio/band/%s.res" % who): push_error("%s: no such instrument as %s" % [key, who])
				elif low[who] < a.REACH[who][0] - 5 or high[who] > a.REACH[who][1] + 5: push_error("%s: %s plays from %d to %d in age %d" % [key, who, low[who], high[who], age])
	# Every ruler, city state and clan has a theme.
	for r in load("res://src/rules.gd").RULERS: if not a.BOOK.has(r[6]): push_error("no theme for " + r[6])
	var clans = load("res://src/clans.gd")
	var shared = load("res://src/anthem_book_3.gd")
	for c in clans.STATES + clans.CLANS: if not a.BOOK.has(shared.of({"type": "Envoy"}, c[0])): push_error("no theme for " + c[0])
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
