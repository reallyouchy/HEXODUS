extends SceneTree
## The rules of 0.64: ages that keep step with the calendar, victories that wait for one world, and play that goes on after a loss.
var bad = 0
func _init(): call_deferred("run")
func check(ok, what):
	if not ok:
		bad += 1
		print("ERROR: failed ", what)
func game(limit, pace = 1):
	var s = load("res://src/simulation.gd").new()
	s.setup(9, 0, 1, pace, {"minors": 2, "civs": [0, 3], "turn_limit": limit})
	return s
func run():
	var s = game(480)
	# The dates of the ages, near the real ones.
	for e in [[3, -5000], [4, -3300], [5, -1200], [9, 1500], [10, 1760], [11, 1970]]:
		check(s.age_at(s.turn_of(e[1]) + 1) == e[0], "%s opens in %d" % [s.AGES[e[0]], e[1]])
	check(s.year(480) == 3000, "the last turn is the year 3000")
	# No path decides the game before most of the Planetary age is over, unless one people is left alone.
	var t = s.claim_turn()
	check(s.age_at(t) == 12 and t > s.age_opens(12) + 20, "wins wait for the end of the Planetary age: %d" % t)
	check(not s.alone(s.p), "nobody is alone yet")
	check("before turn" in s.statecraft.election_check(s), "no world election before its time")
	# Shorter games and the quicker pace keep the same shares.
	var short = game(320)
	check(absf(short.claim_turn() * 1.5 - t) < 3.0, "a short game keeps its share")
	check(short.lore.least(short, "Iron") < s.lore.least(s, "Iron"), "and its discoveries are quicker")
	check(game(480, 2).claim_turn() < t, "an accelerated game comes to it sooner")
	# A rival wins in the middle of the round. The player plays on, in their own turn.
	s.turn = 100
	s.active = 1
	s.p = s.players[1]
	s.winner = 1
	s.ending = "World heritage"
	await s.play_on()
	check(s.active == 0 and s.p.id == 0 and s.winner < 0 and s.turn == 101 and s.sandbox and not s.resumed, "play goes on after a loss")
	print("PASS v64" if bad == 0 else "ERROR: %d failed" % bad)
	quit(int(bad > 0))
