extends RefCounted
## Warships that come down out of orbit. Over the ground a ship is an ordinary unit on a tile: its guns break companies and
## towns and what stands beside them, and everything below can shoot back at something so large and so near. Air defense and
## the soldiers of the space ages fire on it as it comes down, and again every turn that it stays within their reach. Taking
## the ground itself is still the work of troops.
const NEAR = 3.44
## What each arm of the space forces adds against the ground, and how much of a blow reaches those beside the target.
const WEIGHT = {"Medium space": [1.25, 0.0], "Raider space": [1.25, 0.0], "Heavy space": [1.5, 0.4], "Siege space": [1.5, 0.4]}
const SPACE_AGE = 12

static func ship(sim, u): return sim.UNITS.has(u.kind) and sim.UNITS[u.kind][7] == "Space" and sim.UNITS[u.kind][2] > 0
static func era(sim, u): return sim.lore.nodes[sim.UNITS[u.kind][0]].age if sim.UNITS.has(u.kind) and sim.lore.nodes.has(sim.UNITS[u.kind][0]) else 0
## Whether a company can fire on a ship overhead as it passes, and with what weight.
static func flak(sim, u):
 if u.kind in sim.Strike.FLAK: return 1.5
 if ship(sim, u): return 0.8
 return 0.7 if era(sim, u) >= SPACE_AGE and sim.UNITS[u.kind][2] > 0 and sim.UNITS[u.kind][7] not in ["Missile", "Air", "Sea"] else 0.0

static func check(sim, f, s, id = -1):
 if not ship(sim, s.unit): return "Only medium and heavy warships, raiders and siege ships can come down"
 if s.to: return "Still under way"
 if s.scale != "planetary" or sim.Realms.kind(sim, "planetary", s.at) != "Home": return "Bring it into orbit over the home world first"
 if s.get("spent", -1) == sim.turn: return "This fleet has acted this turn"
 if id < 0: return ""
 if id not in f.seen: return "Nobody has seen that ground yet"
 if sim.city_at(id): return "Come down beside a city, not on it"
 if sim.units.any(func(o): return o.at == id) or sim.post_at(id): return "Somebody stands there"
 var lord = sim.world.tiles[id].get("owner", -1)
 if lord >= 0 and lord != f.id and lord not in f.war and lord not in f.get("allies", []): return "Declare war in diplomacy first"
 var g = shut(sim, f, id)
 if g: return "The shield of %s keeps ships out. Destroy the array in orbit, or cut its power" % sim.label(g.id)
 return ""

## Whose shield keeps ships from coming down here, or null. It stands round its owner's cities for as long as their grid
## carries it, and falls with the array that raises it.
static func shut(sim, f, id):
 var home = sim.system.bodies[2].name
 for c in sim.cities:
  if c.owner not in f.war or c.owner >= sim.players.size() or sim.world.near(c.at, id) > NEAR: continue
  var g = sim.players[c.owner]
  if not g.has("realm") or preload("res://src/bulwark.gd").name_of("planetary") not in sim.Realms.stands(g, home): continue
  var e = sim.Realms.grid(sim, g)
  if e[0] >= e[1]: return g
 return null
## What one round costs whoever fires it. With nothing in store the guns stay silent.
const COST = {"flak": ["Steel", 1], "battery": ["Components", 1]}
static func paid(sim, owner, k, spend_):
 if owner >= sim.players.size(): return true
 var g = sim.players[owner]
 var c = COST[k]
 if g.stock.get(c[0], 0) < c[1]: return false
 if spend_: sim.spend(g, c[0], c[1])
 return true
## Your own air defense, batteries or warships near by keep the enemy's heads down.
static func covered(sim, f, u, id):
 if f.get("realm", {}).get("guard", false) and sim.cities.any(func(c): return c.owner == f.id and sim.world.near(c.at, id) <= NEAR): return true
 return sim.units.any(func(d): return d.owner == f.id and d != u and (d.kind in sim.Strike.FLAK or ship(sim, d)) and sim.world.near(d.at, id) <= NEAR)

## Every company, town and battery that would fire on a ship of `f` over this tile: [what it is, damage, where]. Each has one
## round a turn. With `loose` they really fire, and pay for it.
static func fire(sim, f, u, id, loose = false):
 var out = []
 var mine = maxf(5.0, sim.Warfare.strength(sim, u)) * (2.0 if covered(sim, f, u, id) else 1.0)
 for d in sim.units:
  if d.owner == f.id or d.owner not in f.war or d.get("aboard", -1) >= 0 or sim.world.near(d.at, id) > NEAR: continue
  var k = flak(sim, d)
  if k <= 0.0 or sim.world.near(d.at, id) > maxf(1.44, sim.Warfare.reach(sim, d) + 0.44) and d.kind not in sim.Strike.FLAK: continue
  if d.get("flak", -1) == sim.turn or d.kind in sim.Strike.FLAK and not paid(sim, d.owner, "flak", loose): continue
  if loose: d.flak = sim.turn
  out.append([d.kind, clampi(int(17.0 * k * sim.Warfare.strength(sim, d) / mine), 3, 40), d.at])
 for c in sim.cities:
  if c.owner == f.id or c.owner not in f.war or sim.world.near(c.at, id) > NEAR: continue
  var g = sim.players[c.owner] if c.owner < sim.players.size() else null
  if g and g.has("realm") and (g.realm.get("guard", false) or sim.Armada.shield(sim, g, sim.system.bodies[2].name) > 0.0):
   if c.get("flak", -1) == sim.turn or not paid(sim, c.owner, "battery", loose): continue
   if loose: c.flak = sim.turn
   out.append(["Batteries of " + c.name, 11 if covered(sim, f, u, id) else 22, c.at])
 return out

## Comes down on a tile. Gives {why, fire}: why it cannot, or who fired on the way.
static func drop(sim, f, s, id):
 var why = check(sim, f, s, id)
 if why: return {"why": why, "fire": []}
 var u = s.unit
 var shots = fire(sim, f, u, id, true)
 sim.Realms.state(f).fleet.erase(s)
 u.at = id
 u.erase("skip")
 u.mp = 1
 u.hp -= shots.reduce(func(n, e): return n + e[1], 0)
 sim.units.append(u)
 sim.see(f, id, sim.sight(u))
 for g in sim.players: if g.id in f.war and id in g.vision: sim.log_event(g.id, "%s of %s came down out of orbit" % [sim.unit_name(u), sim.label(f.id)], id)
 if u.hp <= 0:
  sim.units.erase(u)
  sim.log_event(f.id, "%s was shot down before it reached the ground" % sim.unit_name(u), id)
 else: sim.log_event(f.id, "%s came down%s" % [sim.unit_name(u), "   ·   hit for %d on the way" % (-shots.reduce(func(n, e): return n - e[1], 0)) if shots else ""], id)
 return {"why": "", "fire": shots}

static func harm(shots): return shots.reduce(func(n, e): return n + e[1], 0)
static func warning(sim, f, u, id):
 var shots = fire(sim, f, u, id)
 return "" if shots.is_empty() else "%s will fire on it for about %d of its %d HP" % [shots[0][0] if shots.size() == 1 else "%d defenses" % shots.size(), harm(shots), u.hp]
## Lifting off under the guns. Gives what fired; the ship may not reach orbit.
static func leave(sim, f, u):
 if not f.war: return []
 var shots = fire(sim, f, u, u.at, true)
 u.hp -= harm(shots)
 if shots: sim.log_event(f.id, "%s was hit for %d as it lifted off%s" % [sim.unit_name(u), harm(shots), "   ·   shot down" if u.hp <= 0 else ""], u.at)
 return shots

## Each turn, whatever can reach a ship that still hangs over the land fires on it once.
static func watch(sim, f):
 if not f.war: return
 for u in sim.troops(f.id).filter(func(v): return ship(sim, v)):
  var shots = fire(sim, f, u, u.at, true)
  if shots.is_empty(): continue
  var n = shots.reduce(func(a, e): return a + e[1], 0)
  u.hp -= n
  sim.log_event(f.id, "Air defense hit your %s for %d%s" % [sim.unit_name(u).to_lower(), n, "   ·   shot down" if u.hp <= 0 else ""], u.at)
  if u.hp <= 0: sim.units.erase(u)

## What the ages make of a fight between a ship and the ground. Adds to the notes and gives the attacker's share.
static func odds(sim, u, target, is_city, notes):
 if ship(sim, u) and (is_city or not ship(sim, target)):
  var k = WEIGHT.get(sim.Warfare.arm(u.kind), [1.0, 0.0])[0]
  notes.append("guns of a warship +%d%%" % roundi((k - 1.0) * 100))
  return k
 if is_city or not ship(sim, target) or ship(sim, u): return 1.0
 if u.kind in sim.Strike.FLAK:
  notes.append("anti-aircraft +120%")
  return 2.2
 if era(sim, u) >= SPACE_AGE:
  notes.append("space age arms +40%")
  return 1.4
 if era(sim, u) < 9:
  notes.append("cannot reach it well -50%")
  return 0.5
 return 1.0

## The blow of a heavy ship is felt by every enemy beside whatever it was aimed at.
static func splash(sim, f, u, id, damage):
 var k = WEIGHT.get(sim.Warfare.arm(u.kind), [1.0, 0.0])[1] if ship(sim, u) else 0.0
 if k <= 0.0: return
 var many = 0
 for v in sim.units.duplicate():
  if v.owner not in f.war or v.at == id or ship(sim, v) or sim.Strike.flies(sim, v) or sim.world.near(v.at, id) > 1.44 or sim.city_at(v.at): continue
  v.hp -= maxi(1, int(damage * k))
  many += 1
  if v.hp <= 0:
   sim.units.erase(v)
   sim.Creeds.fallen(sim, v)
   sim.log_event(v.owner, "%s was destroyed by fire from the sky" % sim.unit_name(v), v.at)
 if many: sim.log_event(f.id, "The blast reached %d more" % many)

# On other worlds ----------------------------------------------------------------------------------

## The people at war with `f` who have towns on the ground of another world, or null.
static func below(sim, f, place):
 for id in f.war: if id < sim.players.size() and sim.outposts(sim.players[id], place): return sim.players[id]
 return null
## Those who hold a world's towns: its people, and trained troops once their own age makes them.
static func garrison(sim, g, place): return 34.0 + 10.0 * sim.Townships.people(sim, g, "planetary", place) + (46.0 if g.age >= SPACE_AGE else 0.0)
static func raid_check(sim, f, s):
 if not ship(sim, s.unit): return "Only light and heavy warships can go down"
 if s.to: return "Still under way"
 if s.get("spent", -1) == sim.turn: return "This fleet has acted this turn"
 var g = below(sim, f, s.at)
 if g == null: return "No enemy town on the ground here"
 if preload("res://src/bulwark.gd").name_of("planetary") in sim.Realms.stands(g, s.at):
  var e = sim.Realms.grid(sim, g)
  if e[0] >= e[1]: return "The shield of %s keeps ships out. Destroy the array in orbit, or cut its power" % sim.label(g.id)
 return ""
## What it would come to: [strength taken from the town, damage taken, whether batteries join in].
static func raid_odds(sim, f, s, g):
 var mine = maxf(5.0, sim.Realms.might(sim, f, s))
 var guns = sim.Armada.shield(sim, g, s.at) > 0.0 and paid(sim, g.id, "battery", false)
 return [mine * 0.6 * WEIGHT.get(sim.Warfare.arm(s.unit.kind), [1.0])[0], clampi(int(30.0 * garrison(sim, g, s.at) / mine) + (18 if guns else 0), 5, 95), guns]
## Down among the towns of another world and up again. Much harder on them than fire from orbit, and much harder on the ship.
static func raid(sim, f, s):
 var why = raid_check(sim, f, s)
 if why: return {"why": why}
 var g = below(sim, f, s.at)
 var place = s.at
 var o = raid_odds(sim, f, s, g)
 var at = int(sim.outposts(g, place)[0])
 var out = {"why": "", "at": at, "unit": s.unit, "place": place, "hurt": o[1], "guns": o[2]}
 if o[2]: paid(sim, g.id, "battery", true)
 s.spent = sim.turn
 s.unit.hp -= o[1]
 g.realm.siege = g.realm.get("siege", {})
 g.realm.siege[place] = g.realm.siege.get(place, 0.0) + o[0]
 var folk = sim.Townships.folk(g).get(place, {})
 if folk.get("n", 0.0) > 1.0: folk.n = maxf(1.0, folk.n * 0.88)
 s.unit.xp = s.unit.get("xp", 0) + 3
 if s.unit.hp <= 0:
  sim.Realms.lost(sim, f, s, "over the towns of " + place)
  out.words = "%s was brought down over %s" % [sim.unit_name(s.unit), place]
 else:
  var left = sim.Armada.town_guard(sim, g, "planetary", place)
  if left <= 0.0:
   sim.Armada.capture(sim, f, g, "planetary", place)
   out.words = "%s has fallen" % place
  else: out.words = "%s hit hard   ·   %d strength left   ·   your ship lost %d HP" % [place, left, o[1]]
 sim.log_event(f.id, out.words)
 sim.log_event(g.id, "%s of %s came down over your towns on %s" % [sim.unit_name(s.unit), sim.label(f.id), place])
 return out

## The raid as one sees it from the ground: down through the sky, fire both ways, and the climb or the fall. About four seconds.
static func show_raid(g, out, tone, then):
 var u = out.unit.duplicate()
 u.at = out.at
 var top = hull(g, u, tone)
 var up = g.w.tiles[u.at].p
 var c = g.cell_scale()
 var end = top.position
 var from = end + (up * 3.4 + up.cross(Vector3.UP).normalized() * 2.0) * c
 var beside = g.w.tiles[u.at].adj
 var falls = out.unit.hp <= 0
 var state = {"t": 0.0, "shot": 0, "lance": 0}
 var fly = func(t):
  if not is_instance_valid(top): return
  if t < 1.2:
   var f = t / 1.2
   top.position = from.lerp(end, 1.0 - pow(1.0 - f, 2.2))
   if f < 0.8: burn(g, top.position, lerpf(0.36, 0.13, f) * c, 0.45, 0, Color(1.0, 0.55, 0.22))
  elif falls and t > 3.0: top.position = end.lerp(g.place(u.at) + up * 0.04 * c, pow(clampf((t - 3.0) / 0.8, 0.0, 1.0), 2.0))
  elif t > 3.3: top.position = end.lerp(from, pow((t - 3.3) / 1.1, 2.0))
  if t > 1.1 and t < 3.1 and t > 1.1 + 0.24 * state.shot:
   state.shot += 1
   var a = g.place(beside[state.shot % beside.size()]) + up * 0.05 * c
   beam(g, a, end, Color("ffb45a"), 0.017 * c)
   burn(g, end + Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)) * 0.08 * c, 0.2 * c, 0.55, 0, Color(1.0, 0.5, 0.2))
  if t > 1.4 and t < 3.0 and t > 1.4 + 0.42 * state.lance:
   state.lance += 1
   var p = g.place(u.at) + g.pose(up) * Vector3(randf_range(-0.28, 0.28), 0.02, randf_range(-0.28, 0.28)) * c
   beam(g, end, p, Color("6fe6ff"), 0.03 * c)
   burn(g, p + up * 0.06 * c, 0.36 * c, 0.8, 0, Color(1.0, 0.52, 0.22))
   burn(g, p, 0.9 * c, 0.7, 1, Color("6fe6ff"))
   g.shake = 0.8
 fly.call(0.0)
 var tw = g.create_tween()
 tw.tween_method(fly, 0.0, 3.85 if falls else 4.4, 3.85 if falls else 4.4)
 if falls: tw.tween_callback(func():
  burn(g, g.place(u.at), 1.0 * c, 1.2, 0, Color(1.0, 0.5, 0.2))
  burn(g, g.place(u.at), 1.9 * c, 0.9, 1, Color(1.0, 0.7, 0.4))
  if is_instance_valid(top): top.visible = false)
 tw.tween_interval(0.9 if falls else 0.1)
 tw.tween_callback(func():
  if is_instance_valid(top): top.queue_free()
  then.call())

# What one sees ---------------------------------------------------------------------------------

static var yard
const BURN = preload("res://art/fireball.gdshader")
const Skirmish = preload("res://src/skirmish.gd")
## The ship itself, as it is seen among the planets, hanging over the land.
static func hull(g, u, tone):
 if yard == null: yard = load("res://src/spacescape.gd").new()
 var n = yard.craft(yard.craft_kind(u.kind), tone)
 var top = Node3D.new()
 top.add_child(n)
 g.actors.add_child(top)
 var heavy = g.sim.Warfare.arm(u.kind) in ["Heavy space", "Siege space"]
 var size = (0.86 if heavy else 0.58) * g.cell_scale()
 var up = g.w.tiles[u.at].p
 top.transform = Transform3D(g.pose(up).rotated(up, 0.6 + fposmod(u.uid * 1.7, 1.2)).scaled_local(Vector3.ONE * size), g.place(u.at) + up * high(g, u))
 top.set_meta("ship", u.get("uid", -1))
 # A soft light under it, so that one sees which tile it holds.
 var under = yard.flare(1.3, Color(tone.lightened(0.4), 0.28))
 under.position.y = -0.42
 top.add_child(under)
 return top
static func high(g, u): return (0.6 if g.sim.Warfare.arm(u.kind) in ["Heavy space", "Siege space"] else 0.42) * g.cell_scale()

static func burn(g, at, size, long, mode, tone):
 var m = MeshInstance3D.new()
 var q = QuadMesh.new()
 q.size = Vector2.ONE * 2.0
 m.mesh = q
 m.scale = Vector3.ONE * size
 var mat = ShaderMaterial.new()
 mat.shader = BURN
 mat.set_shader_parameter("mode", mode)
 mat.set_shader_parameter("tone", Vector3(tone.r, tone.g, tone.b))
 mat.set_shader_parameter("chance", randf())
 mat.render_priority = 4
 m.material_override = mat
 m.cast_shadow = 0
 g.shell.add_child(m)
 m.position = at
 var tw = m.create_tween()
 tw.tween_method(func(a): mat.set_shader_parameter("age", a), 0.0, 1.0, long)
 tw.tween_callback(m.queue_free)

## Down through the air in a sheath of fire, with whatever fires on it on the way.
static func arrive(g, u, id, shots):
 var up = g.w.tiles[id].p
 var c = g.cell_scale()
 var end = g.place(id) + up * high(g, u)
 var from = end + (up * 3.2 + up.cross(Vector3.UP).normalized() * 1.8) * c
 var id_ = u.uid
 var tw = g.create_tween()
 var fly = func(f):
  var p = from.lerp(end, 1.0 - pow(1.0 - f, 2.2))
  for n in g.actors.get_children(): if n.get_meta("ship", -99) == id_: n.position = p
  if f < 0.8: burn(g, p + (end - from).normalized() * 0.1 * c, lerpf(0.34, 0.12, f) * c, 0.45, 0, Color(1.0, 0.55, 0.22))
 fly.call(0.0)
 tw.tween_method(fly, 0.0, 1.0, 1.1)
 tw.tween_callback(func(): burn(g, end - up * high(g, u) * 0.9, 0.95 * c, 0.8, 1, Color(1.0, 0.8, 0.55)))
 for k in shots.size():
  var e = shots[k]
  tw.parallel().tween_callback(func():
   beam(g, g.place(e[2]) + up * 0.08 * c, end, Color("ffb45a"), 0.018 * c)
   burn(g, end + Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)) * 0.09 * c, 0.22 * c, 0.6, 0, Color(1.0, 0.5, 0.2))).set_delay(0.12 * k)
 if u.hp <= 0: tw.tween_callback(func():
  burn(g, end, 0.8 * c, 1.3, 0, Color(1.0, 0.5, 0.2))
  burn(g, end, 1.6 * c, 0.9, 1, Color(1.0, 0.7, 0.4)))

static func beam(g, a, b, tone, thick):
 for k in 2:
  var m = Skirmish.rod(g.shell, thick * [1.5, 0.5][k], a.distance_to(b), [tone, Color.WHITE][k], [1.2, 2.4][k])
  Skirmish.aim(m, a, b)
  m.position = (a + b) / 2.0
  m.visible = true
  var tw = m.create_tween()
  tw.tween_property(m, "scale", Vector3(0.03, 1, 0.03), 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
  tw.tween_callback(m.queue_free)

## The guns of a ship on something below: lances one after another, and the ground goes up.
static func lances(g, u, from, to, landed):
 var c = g.cell_scale()
 var up = g.w.tiles[to].p
 var a = g.place(from) + g.w.tiles[from].p * high(g, u)
 var b = g.place(to) + up * 0.03 * c
 var heavy = g.sim.Warfare.arm(u.kind) in ["Heavy space", "Siege space"]
 var tone = [Color("ffc06a"), Color("6fe6ff"), Color("b56bff")][clampi(era(g.sim, u) - 12, 0, 2)]
 for k in (5 if heavy else 3):
  g.get_tree().create_timer(0.13 * k).timeout.connect(func():
   var p = b + g.pose(up) * Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2)) * c
   beam(g, a, p, tone, (0.03 if heavy else 0.017) * c)
   burn(g, p + up * 0.06 * c, (0.34 if heavy else 0.2) * c, 0.75, 0, Color(1.0, 0.52, 0.22))
   if k == 0:
    burn(g, p, (1.1 if heavy else 0.6) * c, 0.7, 1, tone)
    g.shake = 1.0 if heavy else 0.4
    if landed.is_valid(): landed.call())

# Rivals -------------------------------------------------------------------------------------------

## What a rival does with a warship over enemy ground: down among the towns of another world, or to the gates of a city at
## home, when it would outlast what fires on it. Gives whether it went.
static func think(sim, f, s):
 if not f.war or s.to or s.scale != "planetary" or not ship(sim, s.unit) or s.unit.hp < 60 or s.get("spent", -1) == sim.turn: return false
 if sim.Realms.kind(sim, "planetary", s.at) != "Home":
  if raid_check(sim, f, s) != "": return false
  if raid_odds(sim, f, s, below(sim, f, s.at))[1] > s.unit.hp - 25: return false
  raid(sim, f, s)
  return true
 # One ship on the ground at a time, and never where nobody could follow it up.
 if check(sim, f, s) != "" or sim.troops(f.id).any(func(u): return ship(sim, u)): return false
 var best = -1
 var least = s.unit.hp * 0.45
 for c in sim.cities:
  if c.owner not in f.war or c.owner >= sim.players.size() or c.at not in f.seen: continue
  for i in sim.world.tiles[c.at].adj:
   if sim.world.tiles[i].water or sim.world.tiles[i].kind in ["Mountains", "Volcano"] or check(sim, f, s, i) != "": continue
   var hurt = harm(fire(sim, f, s.unit, i)) + (0.0 if "City walls" not in c.built else 6.0)
   if hurt < least:
    least = hurt
    best = i
   break
 if best < 0: return false
 return drop(sim, f, s, best).why == ""
