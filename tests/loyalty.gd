extends SceneTree
## Loyalty is a share that decides a stage, one step at a time, and a farm beside a camp stops its clock.
const Sim = preload("res://src/simulation.gd")
const L = preload("res://src/loyalty.gd")
var bad = 0
func want(ok, what):
	if not ok:
		bad += 1
		print("broken: ", what)
func _init():
	var st = {}
	var now = 100.0
	var steps = []
	for t in 40:
		var got = L.weigh(st, 0, now, -4.0, t)
		now = got[0]
		if got[1]: steps.append([t, L.STAGES[st.rank], roundi(now)])
	print("falls ", steps)
	want(st.rank == 0 and steps.size() == 4, "a hated ruler ends with rebels")
	for i in steps.size() - 1: want(steps[i + 1][0] - steps[i][0] >= L.STEP, "a few turns between")
	for t in range(40, 80): now = L.weigh(st, 0, now, 2.0, t)[0]
	want(st.rank == 4, "it recovers")
	now -= 30.0
	want(L.weigh(st, 0, now, 2.0, 80)[1] == 0 and st.rank == 4, "a single deed moves no stage at once")
	var sim = Sim.new()
	sim.setup(1847, 0, 1, 1, {"turn_limit": 320, "victories": []})
	var pair = null
	for i in 80:
		sim.ai()
		sim.next_turn()
		for c in sim.cities: for o in sim.cities: if pair == null and c.owner != o.owner and sim.nomadic(c): pair = [c, o]
		if pair: break
	if pair:
		var c = pair[0]
		var o = pair[1]
		sim.players[o.owner].tech.append("Agriculture")
		o.pop = 3
		o.roving = false
		var field = sim.territory(o).filter(func(i): return i != o.at)[0]
		sim.players[c.owner].war.erase(o.owner)
		want(sim.fed_by(c) == null, "no farm feeds nobody")
		sim.world.tiles[field].improvement = "Farm"
		want(sim.fed_by(c) == null, "a farm far away feeds nobody")
		var way = {c.at: -1}
		var todo = [c.at]
		while todo and not way.has(o.at):
			var at = todo.pop_front()
			for j in sim.world.tiles[at].adj: if not way.has(j):
				way[j] = at
				todo.append(j)
		var k = way[o.at]
		while k != c.at:
			sim.world.tiles[k].road = "Path"
			k = way[k]
		want(sim.fed_by(c) == o, "a path to a farm feeds the camp")
		sim.active = c.owner
		sim.p = sim.players[c.owner]
		var left = sim.camp_left(c)
		sim.break_camps()
		sim.turn += 1
		want(sim.camp_left(c) == left, "its time stands still")
		sim.players[c.owner].war.append(o.owner)
		want(sim.fed_by(c) == null, "no bread from an enemy")
		print("camp checked, ", left, " turns left")
	else: print("no pair")
	sim = Sim.new()
	sim.setup(1847, 0, 1, 1, {"turn_limit": 320, "victories": []})
	var free = 0
	var fed = 0
	for i in int(OS.get_environment("TURNS")) if OS.get_environment("TURNS") else 40:
		for c in sim.cities: if sim.fed_by(c) != null: fed += 1
		sim.ai()
		sim.next_turn()
		if i % 40 == 39:
			var row = {}
			for c in sim.cities: if c.owner < sim.players.size():
				var k = L.STAGES[L.standing(c)]
				row[k] = row.get(k, 0) + 1
			print(sim.turn, " ", row, " free ", sim.posts.filter(func(q): return q.type == "Free" or q.get("was_free", false)).size(), " fed ", fed, " towns ", sim.players.map(func(f): return sim.towns(f.id).size()))
	if not bad: print("OK")
	quit()
