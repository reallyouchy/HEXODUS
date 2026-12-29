extends SceneTree
## Every named thing in the game has a bonus of its own: none missing, none repeated, none that reads a rule the engine does not know.
const G = preload("res://src/gifts.gd")
func _init():
 var R = load("res://src/rules.gd")
 var tally = [0]
 var need = {"TECHS": load("res://src/discoveries.gd").ROWS.map(func(r): return r[0]), "GOVS": R.GOVS.keys(), "POLICIES": R.POLICIES.keys(), "BELIEFS": load("res://src/religion.gd").BELIEFS.keys(), "PEOPLE": R.PEOPLE.keys(), "STATES": load("res://src/clans.gd").STATES.map(func(r): return r[0]), "FAVORS": load("res://src/clans.gd").STATES.map(func(r): return r[0]),
  "RESOLUTIONS": load("res://src/statecraft.gd").RESOLUTIONS.keys(), "BUILD": R.BUILD.keys().filter(func(k): return k not in R.WONDERS and k != "Upgrade walls"), "WORKS": load("res://src/collection.gd").ITEMS.keys(), "NATURALS": load("res://src/planet.gd").NATURALS.map(func(r): return r[1]), "INFRA": load("res://src/works.gd").INFRA.keys(), "GOVERNORS": load("res://src/governors.gd").POOL.keys(), "UNITS": R.UNITS.keys().filter(func(k): return R.UNITS[k][2] > 0)}
 for kind in need:
  for k in need[kind]: if not G.Data[kind].has(k):
   print("missing ", kind, " ", k)
   tally[0] += 1
  for k in G.Data[kind]: if k not in need[kind]:
   print("unknown ", kind, " ", k)
   tally[0] += 1
 var seen = {}
 var each = func(kind, k, raw):
  var line = G.line_of(raw)
  if seen.has(line):
   print("repeated ", kind, " ", k, " = ", seen[line], ": ", line)
   tally[0] += 1
  seen[line] = kind + " " + str(k)
  var e = G.parse(line)
  var wrong = []
  for r in e.sum:
   if not G.WORDS.has(r[0]): wrong.append(r[0])
   if r[5] and not G.COUNTS.has(r[5].trim_suffix("3")): wrong.append(r[5])
   if r[4] and not G.CONDS.has(r[4]): wrong.append(r[4])
   if r[1] == 0: wrong.append("zero")
   if G.sum_words(r).contains("up to"): wrong.append("cap")
  for r in e.rule: if not G.RULES.has(r): wrong.append(r)
  for r in e.can: if not G.CANS.has(r): wrong.append(r)
  for r in e.att + e.def:
   if r[0] and not G.GROUPS.has(r[0]): wrong.append(r[0])
   if r[1] and not G.GROUND.has(r[1]): wrong.append(r[1])
  for r in e.cost + e.move: if not G.GROUPS.has(r[0]): wrong.append(r[0])
  for r in e.on: if not G.EVENTS.has(r): wrong.append(r)
  for g in e.now + e.on.values().reduce(func(a, x): return a + x, []): if not G.GIVES.has(g[0]): wrong.append(g[0])
  if wrong:
   print("wrong ", kind, " ", k, " ", wrong)
   tally[0] += wrong.size()
 for i in G.Data.CIVS.size(): each.call("CIVS", R.RULERS[i][1], G.Data.CIVS[i])
 for kind in ["TECHS", "GOVS", "POLICIES", "TRADS", "TRADS_NOW", "BELIEFS", "PEOPLE", "STATES", "RESOLUTIONS", "SKY", "BUILD", "WORKS", "NATURALS", "INFRA", "GOVERNORS", "UNITS"]: for k in G.Data[kind]: each.call(kind, k, G.Data[kind][k])
 for k in G.Data.PROMOTIONS: each.call("PROMOTIONS", k, G.Data.PROMOTIONS[k][1])
 var bad = tally[0]
 print("gifts: %d lines, %d civs, %d wrong" % [seen.size(), G.Data.CIVS.size(), bad])
 for i in [6, 10, 50]: print(R.RULERS[i][1], ": ", G.words("CIVS", i))
 print(G.words("WORKS", "Nebra sky disc"), " | ", G.words("UNITS", "Gurkha"))
 quit(1 if bad else 0)
