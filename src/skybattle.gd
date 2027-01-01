extends Node3D
## A battle beyond the planet, fought on the map where the two already are and at the size they have there, as companies fight
## on the ground. The attacker leaves its place, closes in round the world, trades fire the way its class makes war and goes
## back. Shields light where they are struck, and what is lost comes apart in burning pieces. It lasts about four seconds. The
## camera goes there to watch until the player takes it back, every menu stays open, and nothing is decided here: `row` tells
## what the rules have already settled.
## row: place, scale, words, sound, and two sides, `ours` and `theirs`: {name, tone, kind, base, role, force, was, now, town}.
## `was` and `now` are strength in percent. `base` is the body plan of a people that is not human, `town` a place under siege.
const Skirmish = preload("res://src/skirmish.gd")
const Bulwark = preload("res://src/bulwark.gd")
const BURN = preload("res://art/fireball.gdshader")
const LONG = 6.5
## How much faster than the clock of the scene it all runs.
const PACE = 1.65
const CLASH = 1.35       # when the first shots go
const END = 4.15         # when the last ship lost breaks up
## How far apart the two fight, from the middle, in lengths of a ship as the map draws it.
const APART = 2.7
const SWIFT = ["Light", "Scout", "Raider", "Mercenary"]
## The colour of fire in each age: hot metal, clean light, and what lies between the galaxies.
const FIRE = {"planetary": Color("ffb45a"), "stellar": Color("5fe6ff"), "galactic": Color("b56bff")}
var view
var row
var t = 0.0
var ships = []           # {node, side, spot, from, size, swift, seed, dies, dead, role, kind}
var shots = []           # [when, shooter, target, how]
var rng = RandomNumberGenerator.new()
var shake = 0.0
var flash
var hold
var off = Vector3.ZERO     # from the place they fight over to the middle of the fight
var homes = [Vector3.ZERO, Vector3.ZERO]
var first = 0             # which side came to attack
var near_ = true          # whether it comes close, or fires from where it is
var was_far = 0.0
var over = false
var then = Callable()

# What the rules have to say ------------------------------------------------------------------------

static func one(sim, f, unit, more = {}):
 var A = sim.Armada
 var d = {"name": sim.unit_name(unit), "tone": sim.hue(f).lerp(Color("8fdcff"), 0.2), "kind": unit.kind, "role": A.role(unit.kind) if A.role(unit.kind) else "Support", "force": unit.get("force", 1), "was": clampi(unit.hp, 1, 100), "now": 100, "unit": unit}
 d.merge(more, true)
 return d
static func other(sim, name, unit):
 return {"name": "%s of the %s" % [unit.kind, name], "tone": Color(sim.Starfolk.row(sim, name).color), "kind": unit.kind, "base": sim.Starfolk.body(sim, name).base, "bulk": 0.8 + minf(0.7, sim.Armada.spec(sim, unit.kind)[2] / 220.0), "role": sim.Armada.role(unit.kind) if sim.Armada.role(unit.kind) else "Heavy", "force": unit.get("force", 1), "was": clampi(unit.hp, 1, 100), "now": 100, "unit": unit}

## Taken down before a strike, so that close() can tell what it changed.
static func brief(sim, f, s, place):
 var A = sim.Armada
 var far = place != s.at
 var row_ = {"place": place, "scale": s.scale, "seed": sim.turn * 97 + s.unit.uid, "ours": one(sim, f, s.unit), "fleet": s, "far": far}
 if A.role(s.unit.kind) == "Ballistic": row_.spent = true
 var all = A.foes(sim, f, s, place)
 for e in all: if e.has("fleet") and e.fleet.unit.get("uid", -2) == A.aimed: all = [e]
 var town = {"planetary": "Orbital station", "stellar": "Interstellar station", "galactic": "Intergalactic station"}[s.scale]
 if all.is_empty():
  var q = sim.Realms.natives(sim, f, place) if s.scale == "stellar" else null
  if q == null: return null
  var was = sim.Realms.garrison(sim, f, q)
  row_.theirs = {"name": q.name, "tone": Color(q.color), "kind": "Town %s %d" % [q.get("base", sim.Aliens.species(sim, q).base), 1], "role": "Heavy", "was": 100, "now": 100, "town": true, "full": maxf(1.0, was), "left": func(): return sim.Realms.garrison(sim, f, q) if sim.Realms.natives(sim, f, place) else 0.0}
  return row_
 var foe = all[0]
 if foe.has("folk"):
  if foe.has("fleet"): row_.theirs = other(sim, foe.folk, foe.fleet.unit)
  else:
   var e = sim.Starfolk.row(sim, foe.folk)
   var base_ = sim.Starfolk.body(sim, foe.folk).base
   var look_ = {"port": "Port " + base_, "empire": "Seat " + base_}.get(e.kind, "Den %d" % (absi(hash(foe.folk)) % 4)) if place == e.seat else "Town %s %d" % [base_, 1]
   row_.theirs = {"name": place, "tone": Color(e.color), "kind": look_, "role": "Heavy", "was": clampi(int(e.hp), 1, 100) if place == e.seat else 100, "now": 100, "town": true, "full": 100.0,
    "left": func(): return (0.0 if sim.Starfolk.row(sim, foe.folk) == null or not sim.Starfolk.live(sim, foe.folk) else e.hp) if place == e.seat else (100.0 if place in e.stars else 0.0)}
 else:
  var g = sim.players[foe.who]
  if foe.has("fleet"): row_.theirs = one(sim, g, foe.fleet.unit)
  elif foe.has("works"):
   var k = foe.works[0]
   for q in A.GUARDS: if q in foe.works: k = q
   var many = sim.Realms.stands(g, place).size()
   row_.theirs = {"name": k, "tone": sim.hue(g), "kind": k, "role": "Heavy", "was": 100, "now": 100, "town": true, "full": 1.0, "left": func(): return 0.0 if sim.Realms.stands(g, place).size() < many else 1.0}
   if A.shield(sim, g, place) <= 0.0: row_.theirs.quiet = true
  else:
   var was = A.town_guard(sim, g, s.scale, place)
   var most = maxf(1.0, 30.0 + 9.0 * sim.Townships.people(sim, g, s.scale, place))
   row_.theirs = {"name": place, "tone": sim.hue(g), "kind": town, "role": "Heavy", "was": clampi(int(100 * was / most), 1, 100), "now": 100, "town": true, "full": most, "left": func(): return A.town_guard(sim, g, s.scale, place) if A.holds(sim, g, s.scale, place) else 0.0}
 if A.clear(s, far): row_.theirs.quiet = true
 return row_

## What it came to. `swap` puts the one who was attacked on the left, where a player always finds their own.
static func close(sim, f, row_, swap = false):
 if row_ == null: return null
 for d in [row_.ours, row_.theirs]:
  if d.has("unit"): d.now = maxi(0, d.unit.hp)
  elif d.has("left"): d.now = clampi(int(100.0 * d.left.call() / d.full), 0, 100)
  d.now = mini(d.now, d.was)
 var prize = row_.theirs.has("unit") and sim.Realms.state(f).fleet.any(func(x): return x.unit == row_.theirs.unit)
 if prize: row_.theirs.now = maxi(1, row_.theirs.now)
 var win = row_.theirs.now <= 0
 var lost = row_.ours.now <= 0
 row_.words = "Taken as a prize" if prize else ("Both are lost" if win and lost else ("%s has fallen" % row_.theirs.name if win and row_.theirs.has("town") else ("The enemy is destroyed" if win else ("Your ship is lost" if lost else "They lost %d, you lost %d" % [row_.theirs.was - row_.theirs.now, row_.ours.was - row_.ours.now]))))
 if swap:
  row_.first = 1
  var mine = row_.theirs
  row_.theirs = row_.ours
  row_.ours = mine
  row_.words = "The attack is beaten off" if lost else ("%s is lost" % mine.name if win else "You lost %d, they lost %d" % [mine.was - mine.now, row_.theirs.was - row_.theirs.now])
 return row_

## The ship of one side as the map shows it, or what stands for a town: its station, or nothing when the world itself is meant.
static func stood(v, d, place):
 if d.has("unit"):
  var id = d.unit.get("uid", -9)
  if is_instance_valid(v.crew.get(id)): return v.crew[id]
  for e in v.plates.guests: if e.get("unit") != null and e.unit.get("uid", -8) == id and is_instance_valid(e.node): return e.node
  return null
 var hub = v.plates.hubs.get(place)
 return hub if d.get("town", false) and is_instance_valid(hub) else null
## Notes where both are on the map. Taken before the blow falls, as whoever is lost is gone from the map after it.
static func note(v, r):
 if not v.nodes.has(r.place): return
 for d in [r.ours, r.theirs]:
  var n = stood(v, d, r.place)
  if n == null or not n.is_inside_tree(): continue
  d.off = n.global_position - v.nodes[r.place].global_position
  d.wide = n.global_basis.get_scale().x

func setup(v, r):
 view = v
 row = r
 if not v.nodes.has(r.place): return false
 rng.seed = hash([r.place, r.get("seed", 0)])
 hold = v.nodes[r.place]
 if not r.ours.has("off") and not r.theirs.has("off"): note(v, r)
 var wide = v.size_of(r.place) if v.has_method("size_of") else 0.4
 var sides = [r.ours, r.theirs]
 first = r.get("first", 0)
 # As large as a ship is on this map.
 var u = {"planetary": 0.125, "stellar": 0.42, "galactic": 0.42}[r.scale]
 for d in sides: if d.has("unit") and d.has("wide"): u = d.wide
 for k in 2:
  var d = sides[k]
  if d.has("off"): continue
  # Lost before anyone saw it: across from the other, or on the face of the world that is attacked.
  var o = sides[1 - k].get("off", Vector3(1, 0.3, 0.4))
  d.off = (o if d.get("town", false) else -o).normalized() * (wide * (1.0 if d.get("town", false) else 1.5) + (0.0 if d.get("town", false) else u * 0.6))
 var from = sides[first].off
 var to = sides[1 - first].off
 near_ = not r.get("far", false) and sides[first].get("role", "") != "Ballistic" and not sides[first].get("town", false)
 # Straight up from the world is up, and the attacker comes from the side it was on.
 var up = to.normalized() if to.length() > 0.01 else Vector3.UP
 var toward = from - to
 if near_: toward -= up * toward.dot(up)
 if toward.length() < 0.01: toward = up.cross(Vector3.UP if absf(up.y) < 0.9 else Vector3.RIGHT)
 var gap = toward.length()
 toward = toward.normalized()
 var ahead = -toward if first == 0 else toward
 if not near_: up = (up - ahead * up.dot(ahead)).normalized() if absf(up.dot(ahead)) < 0.98 else ahead.cross(Vector3.RIGHT if absf(ahead.x) < 0.9 else Vector3.UP).normalized()
 v.add_child(self)
 basis = Basis(ahead, up, ahead.cross(up)).scaled(Vector3.ONE * u)
 var half = APART if near_ else maxf(gap / u * 0.5, APART)
 reach_ = half
 off = to + toward * half * u
 global_position = hold.global_position + off
 for k in 2: homes[k] = basis.inverse() * (sides[k].off - off)
 heart = basis.inverse() * -off
 flash = OmniLight3D.new()
 flash.omni_range = 5.0 * u
 flash.light_energy = 0.0
 add_child(flash)
 for side in 2: muster(side, sides[side])
 plan()
 step(0.0)
 # The camera goes there, as it does to a fight on the ground: near enough to see the ships, and round to their side of the world.
 was_far = v.distance
 v.watched = self
 v.distance = clampf(v.distance, minf(half * u * 3.0, v.distance), half * u * 5.4)
 var out = up * 1.0 + basis.z.normalized() * 0.9
 if off.length() > wide * 0.5 and Vector2(out.x, out.z).length() > 0.25: v.turn_to = atan2(out.z, out.x)
 return true
var reach_ = APART
var heart = Vector3.ZERO

func craft(s, kind = ""):
 var k = kind if kind else s.kind
 var tone = s.tone
 if s.get("base", ""): return view.Shipwright.alien(view, s.base, tone, 1.0, s.role)
 return view.craft(view.craft_kind(k), tone)

## One ship for each fleet, as on the map. A town needs none: its station or its world is there already.
func muster(side, s):
 var town = s.get("town", false)
 var n = Node3D.new() if town else craft(s)
 var it = {"side": side, "role": s.role, "kind": s.kind, "swift": s.role in SWIFT and not town, "seed": rng.randf() * TAU, "dies": 99.0, "dead": false, "size": 1.5 if town else s.get("bulk", 1.0), "node": n}
 it.spot = Vector3(reach_ * (-1.0 if side == 0 else 1.0), 0, 0)
 if town: it.town = true
 n.scale = Vector3.ONE * it.size
 add_child(n)
 ships.append(it)
 if s.now <= 0: it.dies = END - 0.25

func mates(side): return ships.filter(func(e): return e.side == side)

## Who shoots at whom, and when. Those about to die are what the others aim at.
func plan():
 for side in 2:
  var me = row.ours if side == 0 else row.theirs
  if me.get("quiet", false): continue
  var foes = mates(1 - side)
  for e in mates(side):
   var pace = {"Light": 0.3, "Scout": 0.5, "Raider": 0.42, "Mercenary": 0.4, "Heavy": 0.62, "Siege": 9.0, "Carrier": 0.9, "Support": 1.1, "Ballistic": 9.0}.get(e.role, 0.6)
   if e.has("town"): pace = 0.34
   var at = CLASH + (0.25 if side else 0.0) + rng.randf() * 0.35 + (0.75 if e.role == "Siege" else 0.0)
   while at < END - 0.3:
    var prey = foes.filter(func(q): return q.dies > at + 0.1)
    if prey: shots.append([at, e, prey[rng.randi() % prey.size()], e.role])
    at += pace * rng.randf_range(0.75, 1.3)
 # Whoever is lost is lost to a shot that one can see.
 for e in ships: if e.dies < 90.0:
  var by = mates(1 - e.side)
  shots.append([e.dies - 0.2, by[rng.randi() % by.size()], e, "Kill"])
 shots.sort_custom(func(a, b): return a[0] < b[0])

func finish():
 if over: return
 over = true
 if is_instance_valid(view) and view.watched == self:
  view.watched = null
  view.distance = was_far
 put_away(true)
 queue_free()
 if then.is_valid(): then.call()

## The marks of the two who fight make way for the ships themselves.
func put_away(back = false):
 var ids = [row.ours, row.theirs].filter(func(e): return e.has("unit")).map(func(e): return e.unit.get("uid", -9))
 for k in ids: if is_instance_valid(view.crew.get(k)): view.crew[k].visible = back
 for e in view.plates.guests: if e.get("unit") != null and e.unit.get("uid", -8) in ids and is_instance_valid(e.node): e.node.visible = back
func _process(delta):
 if over: return
 if not is_instance_valid(hold) or not view.visible: return finish()
 put_away()
 step(delta * PACE)
 if t >= LONG: finish()

# How they move ---------------------------------------------------------------------------------

## How far a craft has come into the fight at a moment, 0 at its own place on the map and 1 where it fights.
func come(e, at): return smoothstep(0.0, CLASH, at) * (1.0 - smoothstep(END + 0.3, LONG - 0.1, at))
## Where a craft is at a moment. Only the attacker leaves its place. Swift ones sweep past the enemy and come round; the others
## bear down slowly.
func where(e, at):
 var way = 1.0 if e.side == 0 else -1.0
 if e.has("town"): return e.spot
 var p = e.spot
 var here = come(e, at)
 if near_ and at > CLASH:
  var on = at - CLASH
  if e.swift and e.side == first:
   var lap = on * 1.25 + 0.12 * sin(e.seed)
   p += Vector3(way * APART * 1.1 * (1.0 - cos(lap)) * 0.68, 0.7 + 0.55 * sin(lap + e.seed), 1.25 * sin(lap) * (1.0 if sin(e.seed) > 0.0 else -1.0)) * smoothstep(0.0, 0.5, on)
  elif e.side == first: p.x += way * minf(0.5, on * 0.18)
 p += Vector3(0.05 * sin(at * 0.9 + e.seed), 0.06 * sin(at * 1.3 + e.seed * 2.0), 0.05 * cos(at * 0.7 + e.seed))
 if e.side != first or not near_ or here >= 1.0: return p
 # Round the world and never through it.
 var a = homes[e.side] - heart
 var b = p - heart
 if a.length() < 0.01 or b.length() < 0.01 or a.normalized().dot(b.normalized()) < -0.995: return homes[e.side].lerp(p, here)
 return heart + a.normalized().slerp(b.normalized(), here) * lerpf(a.length(), b.length(), here)

func move(e):
 if e.dead: return
 var n = e.node
 var p = where(e, t)
 n.position = p
 if e.has("town"): return
 var way = Vector3(1.0 if e.side == 0 else -1.0, 0, 0)
 var ahead = where(e, t + 0.05) - p
 if ahead.length() > (0.02 if e.swift else 0.03): way = ahead.normalized()
 var up = Vector3.UP
 if e.swift and e.side == first and t > CLASH: up = (Vector3.UP + (where(e, t + 0.1) - 2.0 * p + where(e, t - 0.1)) * 26.0).normalized()
 if absf(way.dot(up)) > 0.98: up = Vector3.BACK
 var to = Basis.looking_at(way, up)
 if e.has("turned"): to = e.turned.slerp(to, 0.16)
 e.turned = to.orthonormalized()
 n.basis = e.turned * Basis.from_scale(Vector3.ONE * e.size)

# What flies ------------------------------------------------------------------------------------

func burn(p, size, long, mode = 0, tone = FIRE.planetary, into = null):
 var m = MeshInstance3D.new()
 var q = QuadMesh.new()
 q.size = Vector2.ONE * 2.0
 m.mesh = q
 m.scale = Vector3.ONE * size
 var mat = ShaderMaterial.new()
 mat.shader = BURN
 mat.set_shader_parameter("mode", mode)
 mat.set_shader_parameter("tone", Vector3(tone.r, tone.g, tone.b))
 mat.set_shader_parameter("chance", rng.randf())
 mat.render_priority = 3 if mode else 2
 m.material_override = mat
 m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 m.extra_cull_margin = 4.0
 (into if into else self).add_child(m)
 m.position = p
 var tw = m.create_tween()
 tw.tween_method(func(a): mat.set_shader_parameter("age", a), 0.0, 1.0, long)
 tw.tween_callback(m.queue_free)
 return m

func light(p, much, tone):
 flash.position = p
 flash.light_color = tone
 flash.light_energy = maxf(flash.light_energy, much)

func hue_of(e):
 var own = (row.ours if e.side == 0 else row.theirs).tone
 return FIRE[row.scale].lerp(own.lightened(0.3), 0.3 if e.side == 0 else 0.62) if row.scale != "planetary" or e.side else FIRE.planetary.lerp(own, 0.15)

func fire(e, q, how):
 if e.dead: return
 var a = e.node.position + (q.node.position - e.node.position).normalized() * e.size * 0.42
 if e.has("town"): a = e.node.position + Vector3(0.4 if e.side == 0 else -0.4, rng.randf_range(0.0, 0.6), rng.randf_range(-0.4, 0.4))
 var col = hue_of(e)
 var late = 0.16
 var b = where(q, t + late) if not q.dead else q.node.position
 var off = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.13 * q.size
 if how == "Kill": how = "Heavy" if e.role in ["Light", "Scout", "Carrier", "Support"] or e.has("town") else e.role
 match how:
  "Siege": return great(e, q, col)
  "Ballistic":
   Skirmish.missile(view, self, a, b, 1.0, 0.0, e.kind, col)
   return struck_later(q, 0.95, 2.2, col)
  "Carrier":
   wing(e, q, col)
   return
  "Heavy":
   if row.scale == "planetary":
    # A slug down the rail: a flash at the muzzle, a streak, and it has already arrived.
    Skirmish.bolt(view, self, a, b + off, 1.3, col, 0.0, 0.13, 0.02, false)
    burn(a, 0.34, 0.22, 2, col)
    struck_later(q, 0.13, 0.75, col, off)
   else:
    lance(a, b + off, col, 0.036 if row.scale == "stellar" else 0.05, 0.42)
    burn(a, 0.42, 0.3, 2, col)
    struck_later(q, 0.03, 0.8, col, off)
   return
 for k in 3:
  Skirmish.bolt(view, self, a + Vector3(0, 0.05 * (k % 2), 0.06 * (k - 1)), b + off, 0.8, col, 0.055 * k, late, 0.016, false)
 struck_later(q, late + 0.05, 0.42, col, off)

## A beam: white within, coloured without, and it thins away.
func lance(a, b, col, thick, long):
 for k in 2:
  var m = Skirmish.rod(self, thick * [1.6, 0.5][k], a.distance_to(b), [col, Color.WHITE][k], [1.1, 2.4][k])
  Skirmish.aim(m, a, b)
  m.position = (a + b) / 2.0
  m.visible = true
  var tw = m.create_tween()
  tw.tween_property(m, "scale", Vector3(0.03, 1, 0.03), long).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
  tw.tween_callback(m.queue_free)

## The one shot of a siege gun. Light gathers before it, and the whole scene feels it.
func great(e, q, col):
 var a = e.node.position + Vector3(1.0 if e.side == 0 else -1.0, 0, 0) * e.size * 0.62
 var b = q.node.position
 burn(a, 0.9, 0.62, 3 if row.scale == "galactic" else 2, col)
 for k in 9:
  var p = a + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.55
  Skirmish.bolt(view, self, p, a, 0.35, col, 0.05 * k, 0.16, 0.012, false)
 later(0.6, func():
  lance(a, b, col, 0.075, 0.75)
  burn(a, 1.5, 0.4, 1, col)
  hit(q, 1.7, col, Vector3.ZERO)
  shake = maxf(shake, 0.09)
  if row.scale == "galactic": burn(b, 1.5, 1.1, 3, col))

## Small craft from the deck of a carrier, which pass over the enemy firing.
func wing(e, q, col):
 for k in 4:
  var m = craft(row.ours if e.side == 0 else row.theirs, "Orbital interceptor")
  m.scale = Vector3.ONE * 0.26
  add_child(m)
  var a = e.node.position + Vector3(0, 0.15, 0)
  var b = q.node.position + Vector3(0, 0.45, 0) + Vector3(rng.randfn(), rng.randf(), rng.randfn()) * 0.3
  var c = b + (b - a).normalized() * 3.2 + Vector3(0, 1.4, 0)
  var side = Vector3(0, 0.6, 1.3 * (1.0 if k % 2 else -1.0))
  var at = func(f): return a.bezier_interpolate(a + side, b - (b - a) * 0.2 + side * 0.3, b, f * 2.0) if f < 0.5 else b.lerp(c, f * 2.0 - 1.0)
  var go = func(f):
   var p = at.call(f)
   var n = at.call(f + 0.015)
   m.position = p
   if p.distance_to(n) > 0.0005: m.basis = Basis.looking_at(n - p).scaled(Vector3.ONE * 0.26)
  var tw = m.create_tween()
  tw.tween_interval(0.07 * k)
  tw.tween_method(go, 0.0, 0.98, 1.5)
  tw.tween_callback(m.queue_free)
  later(0.07 * k + 0.52, func():
   if not is_instance_valid(m): return
   for j in 2: Skirmish.bolt(view, self, m.position, q.node.position, 0.7, col, 0.06 * j, 0.12, 0.016, false)
   struck_later(q, 0.13, 0.5, col))

func later(wait, what):
 var tw = create_tween()
 tw.tween_interval(wait)
 tw.tween_callback(what)
func struck_later(q, wait, much, col, off = Vector3.ZERO): later(wait, hit.bind(q, much, col, off))

## A shield takes the first blows. After that the hull does.
func hit(q, much, col, off = Vector3.ZERO):
 var p = q.node.position + off
 light(p, 3.0 * much, col)
 var end = (row.theirs if q.side else row.ours).now
 var firm = q.dies > 90.0 and (end > 55 or t < 2.4)
 if firm and not q.dead:
  if t > q.get("lit", -1.0) + 0.3:
   q.lit = t
   var s = Bulwark.flare_up(view, self, q.size * 0.58, row.scale, basis.inverse() * (view.cam.global_position - global_position) + Vector3(-3.0 if q.side else 3.0, 0.5, 0), 0.6)
   s.position = q.node.position
   # Drawn close about the hull, longer than it is wide.
   if not q.has("town"): s.basis = q.node.basis.orthonormalized() * Basis.from_scale(Vector3(0.62, 0.5, 1.05))
   q.bubble = s
  burn(p, 0.22 * much + 0.1, 0.3, 2, col)
 else:
  burn(p + Vector3(0, 0, 0.25 * q.size), 0.3 * sqrt(much) * minf(1.4, q.size + 0.3), 0.6, 0, Color(1.0, 0.55, 0.25) if row.scale != "galactic" else Color(0.85, 0.4, 0.95))
 shake = maxf(shake, 0.012 * much)

## A ship comes apart: a white instant, fire, a wave of light, and pieces that glow where they tore.
func break_up(e):
 e.dead = true
 var p = e.node.position
 var big = e.size
 var tone = Color(1.0, 0.52, 0.2) if row.scale == "planetary" else (Color(0.55, 0.8, 1.0) if row.scale == "stellar" else Color(0.72, 0.36, 1.0))
 var last = e.dies >= END - 0.02 or e.has("town")
 burn(p + Vector3(0, 0, 0.15), 1.05 * big, 1.5, 0, tone.lerp(Color(1.0, 0.5, 0.2), 0.45))
 burn(p, 2.6 * big, 0.95, 1, tone)
 burn(p, 2.2 * big, 0.5, 2, tone)
 for k in 4 + int(big * 2.0): later(0.08 + 0.09 * k, burn.bind(p + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.28 * big, rng.randf_range(0.25, 0.55) * big, 0.8, 0, Color(1.0, 0.5, 0.2)))
 light(p, 14.0 * big, tone.lightened(0.4))
 shake = maxf(shake, 0.05 * big)
 if row.scale == "galactic" and last: burn(p, 1.5 * big, 1.5, 3, tone)
 var drift = (where(e, t + 0.1) - where(e, t - 0.1)) * 1.6
 for m in e.node.find_children("*", "MeshInstance3D", true, false):
  if m.mesh is QuadMesh: m.visible = false
 var cuts = pieces(e.node)
 for c in cuts:
  var out = c[1].normalized() * rng.randf_range(0.35, 0.95) * big + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.12
  var axis = Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
  var from = c[0].position
  var base = c[0].basis
  var spin = rng.randf_range(0.6, 2.2)
  var mid = c[1]
  var tw = c[0].create_tween()
  tw.tween_method(func(f):
   var k = 1.0 - exp(-f * 2.2)
   # It tumbles about its own middle.
   var turn = Basis(axis, spin * f)
   c[0].basis = turn * base
   c[0].position = from + mid - turn * mid + out * k * 0.75 + drift * f
   if c[2]: c[2].set_shader_parameter("cool", clampf(f * 0.36, 0.0, 1.0)), 0.0, 3.0, 3.0)
 if row.has("sound") and row.sound.is_valid(): row.sound.call("impact")

## The parts a craft breaks into: [node, middle of it, its paint]. A hull of one mesh is cut by the paint itself.
static var shard
func pieces(n):
 var out = []
 var home = n.transform
 n.visible = false
 for m in n.find_children("*", "MeshInstance3D", true, false):
  if m.mesh is QuadMesh: continue
  var tr = home * n_way(n, m)
  if m.mesh is ArrayMesh and m.mesh.get_surface_count() and m.mesh.surface_get_material(0) is ShaderMaterial and m.material_override == null:
   if shard == null:
    shard = Shader.new()
    shard.code = preload("res://art/hull.gdshader").code.replace("render_mode cull_disabled;", "render_mode cull_disabled;\n#define SHARD")
   var box = m.mesh.get_aabb()
   var seeds = PackedVector3Array()
   for k in 7: seeds.append(box.position + box.size * Vector3(rng.randf_range(0.15, 0.85), rng.randf_range(0.15, 0.85), (k + rng.randf_range(0.2, 0.8)) / 7.0))
   for k in 7:
    var mat = ShaderMaterial.new()
    mat.shader = shard
    mat.set_shader_parameter("grain", m.mesh.surface_get_material(0).get_shader_parameter("grain"))
    mat.set_shader_parameter("seeds", seeds)
    mat.set_shader_parameter("piece", k)
    var c = MeshInstance3D.new()
    c.mesh = m.mesh
    c.set_surface_override_material(0, mat)
    if m.mesh.get_surface_count() > 1: c.set_surface_override_material(1, nothing())
    c.transform = tr
    add_child(c)
    out.append([c, tr.basis * seeds[k], mat])
  else:
   var c = MeshInstance3D.new()
   c.mesh = m.mesh
   c.material_override = m.material_override
   c.transform = tr
   add_child(c)
   out.append([c, tr.basis * m.mesh.get_aabb().get_center() + (tr.origin - home.origin), null])
 return out
static var none
static func nothing():
 if none == null:
  none = StandardMaterial3D.new()
  none.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  none.albedo_color.a = 0.0
 return none
func n_way(top, m):
 var tr = m.transform
 var q = m.get_parent()
 while q != top:
  tr = q.transform * tr
  q = q.get_parent()
 return tr

# What one sees ---------------------------------------------------------------------------------

func step(delta):
 t += delta
 if is_instance_valid(hold): global_position = hold.global_position + off
 for e in ships:
  if not e.dead and t >= e.dies: break_up(e)
  move(e)
  if not e.dead and is_instance_valid(e.get("bubble")): e.bubble.position = e.node.position
 while shots and shots[0][0] <= t:
  var s = shots.pop_front()
  fire(s[1], s[2], s[3])
 flash.light_energy = lerpf(flash.light_energy, 0.0, 1.0 - exp(-delta * 9.0))
 shake = lerpf(shake, 0.0, 1.0 - exp(-delta * 5.0))
 if t > END and not row.has("told"):
  row.told = true
  for side in 2:
   var d = row.ours if side == 0 else row.theirs
   if d.was - d.now > 0: number("−%d" % (d.was - d.now) if d.now > 0 else "Destroyed" if d.has("unit") or d.now <= 0 else "", side)

## What it cost, over the heads of whoever paid.
func number(text, side):
 var l = view.title(text, Color("ff8f6a") if side == 0 else Color("ffdc78"), 24)
 add_child(l)
 var over_ = mates(side)[0].node.position
 l.position = over_ + Vector3(0, 0.9, 0)
 var tw = l.create_tween()
 tw.tween_property(l, "position:y", over_.y + 1.7, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
 tw.parallel().tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.8)
 tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.4).set_delay(0.8)
