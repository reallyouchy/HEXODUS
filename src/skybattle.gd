extends Node3D
## A battle beyond the planet, seen from among the ships. Both sides come in the way their age travels, trade fire the way
## their class makes war, shields light where they are struck, and what is lost comes apart in burning pieces. It lasts a few
## seconds, any key or click ends it, and nothing is decided here: `row` tells what the rules have already settled.
## row: place, scale, words, sound, and two sides, `ours` and `theirs`: {name, tone, kind, base, role, force, was, now, town}.
## `was` and `now` are strength in percent. `base` is the body plan of a people that is not human, `town` a place under siege.
const Skirmish = preload("res://src/skirmish.gd")
const Bulwark = preload("res://src/bulwark.gd")
const BURN = preload("res://art/fireball.gdshader")
const LONG = 6.4
const CLASH = 1.35       # when the first shots go
const END = 4.15         # when the last ship lost breaks up
const MANY = {"Light": 5, "Scout": 3, "Raider": 4, "Mercenary": 4, "Support": 2, "Heavy": 3, "Siege": 1, "Carrier": 1, "Ballistic": 2}
const BIG = {"Light": 0.62, "Scout": 0.6, "Raider": 0.72, "Mercenary": 0.75, "Support": 0.9, "Heavy": 1.25, "Siege": 1.6, "Carrier": 1.9, "Ballistic": 0.6}
const SWIFT = ["Light", "Scout", "Raider", "Mercenary"]
## The colour of fire in each age: hot metal, clean light, and what lies between the galaxies.
const FIRE = {"planetary": Color("ffb45a"), "stellar": Color("5fe6ff"), "galactic": Color("b56bff")}
var view
var row
var t = 0.0
var ships = []           # {node, side, spot, from, size, swift, seed, dies, dead, role, kind}
var shots = []           # [when, shooter, target, how]
var rng = RandomNumberGenerator.new()
var hidden_ = []
var cam_was = []
var shake = 0.0
var bars = []
var lines
var flash
var shot = -1
var eye = Vector3.ZERO
var look = Vector3.ZERO
var hold
var away = Vector3.ZERO
var over = false
var then = Callable()

# What the rules have to say ------------------------------------------------------------------------

static func one(sim, f, unit, more = {}):
 var A = sim.Armada
 var d = {"name": sim.unit_name(unit), "tone": sim.hue(f).lerp(Color("8fdcff"), 0.2), "kind": unit.kind, "role": A.role(unit.kind) if A.role(unit.kind) else "Support", "force": unit.get("force", 1), "was": clampi(unit.hp, 1, 100), "now": 100, "unit": unit}
 d.merge(more, true)
 return d
static func other(sim, name, unit):
 return {"name": "%s of the %s" % [unit.kind, name], "tone": Color(sim.Starfolk.row(sim, name).color), "kind": unit.kind, "base": sim.Starfolk.body(sim, name).base, "role": sim.Armada.role(unit.kind) if sim.Armada.role(unit.kind) else "Heavy", "force": unit.get("force", 1), "was": clampi(unit.hp, 1, 100), "now": 100, "unit": unit}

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
  var mine = row_.theirs
  row_.theirs = row_.ours
  row_.ours = mine
  row_.words = "The attack is beaten off" if lost else ("%s is lost" % mine.name if win else "You lost %d, they lost %d" % [mine.was - mine.now, row_.theirs.was - row_.theirs.now])
 return row_

func setup(v, r):
 view = v
 row = r
 if not v.nodes.has(r.place): return false
 rng.seed = hash([r.place, r.get("seed", 0)])
 v.add_child(self)
 v.film = self
 v.clear_marks()
 v.clear_trail()
 hold = v.nodes[r.place]
 var wide = v.size_of(r.place) if v.has_method("size_of") else 1.1
 var sun = -hold.global_position if r.scale == "planetary" and hold.global_position.length() > 0.2 else Vector3(0.6, 0.35, 0.7)
 sun = sun.normalized()
 # Over the lit side of the world, with the world itself behind everything.
 var out = Basis(Vector3.UP, 0.95) * sun
 out = (Vector3(out.x, 0, out.z).normalized() + Vector3(0, 0.34, 0)).normalized()
 var u = wide * (0.3 if r.scale == "planetary" else 0.5)
 basis = Basis.looking_at(-out, Vector3.UP).scaled(Vector3.ONE * u)
 away = out * (wide * (1.25 if r.scale == "planetary" else 1.0) + u * 4.6) + Vector3(0, wide * 0.55, 0)
 global_position = hold.global_position + away
 cam_was = [v.cam.near, v.cam.fov, v.cam.position, v.cam.rotation]
 v.cam.near = u * 0.05
 # The marks of fleets make way for the fleets themselves.
 for n in v.crew.values() + v.plates.guests.map(func(e): return e.node): if is_instance_valid(n) and n.visible:
  n.visible = false
  hidden_.append(n)
 for e in [[Vector3(-3.5, 5, 6), Color("fff0dc"), 1.5], [Vector3(4, -2.5, -4), FIRE[r.scale].lerp(Color("7fa4ff"), 0.6), 1.2]]:
  var l = OmniLight3D.new()
  l.position = e[0]
  l.light_color = e[1]
  l.light_energy = e[2]
  l.omni_range = 16.0 * u
  l.omni_attenuation = 0.6
  add_child(l)
 flash = OmniLight3D.new()
 flash.omni_range = 9.0 * u
 flash.light_energy = 0.0
 add_child(flash)
 for side in 2: muster(side, r.ours if side == 0 else r.theirs)
 plan()
 board()
 step(0.0)
 return true

func craft(s, kind = ""):
 var k = kind if kind else s.kind
 var tone = s.tone
 if s.get("base", ""): return view.Shipwright.alien(view, s.base, tone, 1.0, s.role)
 return view.craft(view.craft_kind(k), tone)

func muster(side, s):
 var way = -1.0 if side == 0 else 1.0
 var many = clampi(MANY.get(s.role, 3) + 2 * (int(s.get("force", 1)) - 1), 1, 9)
 if s.get("town", false): many = 1
 var stand = maxi(1, ceili(many * s.was / 100.0))
 var left = 0 if s.now <= 0 else clampi(ceili(many * s.now / 100.0), 1, stand)
 var size = BIG.get(s.role, 1.0) * (1.7 if s.kind == "World ship" else 1.0)
 for k in stand:
  var n = craft(s)
  var it = {"side": side, "role": s.role, "kind": s.kind, "swift": s.role in SWIFT, "seed": rng.randf() * TAU, "dies": 99.0, "dead": false, "size": size}
  # A wedge, with whoever leads in front.
  var rank = (k + 1) / 2
  var flank = (1.0 if k % 2 else -1.0) * rank
  var back = 2.7 if it.swift else (3.5 if s.role in ["Siege", "Carrier"] else 2.75)
  it.spot = Vector3(way * (back + rank * 0.62 * size), 0.34 * sin(k * 2.3) * minf(1.0, rank) + (0.1 if side else -0.12), flank * 0.82 * size - 0.25)
  if s.get("town", false):
   it.size = 2.7
   it.spot = Vector3(3.1, -0.15, -0.6)
   it.town = true
  n.scale = Vector3.ONE * it.size
  it.node = n
  add_child(n)
  ships.append(it)
  if k >= left: it.dies = lerpf(2.5, END, 1.0 if s.now <= 0 and k == 0 else rng.randf_range(0.0, 0.8))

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
 for n in hidden_: if is_instance_valid(n): n.visible = true
 if is_instance_valid(view):
  view.film = null
  view.cam.near = cam_was[0]
  view.cam.fov = cam_was[1]
 if is_instance_valid(lines): lines.queue_free()
 queue_free()
 if then.is_valid(): then.call()

func busy(): return false
func done(): return t >= LONG

# How they move ---------------------------------------------------------------------------------

## Where a craft is at a moment. Swift ones sweep past the enemy and come round; the others bear down slowly.
func where(e, at):
 var way = 1.0 if e.side == 0 else -1.0
 if e.has("town"): return e.spot
 var p = e.spot
 var come = clampf(at / CLASH, 0.0, 1.0)
 var k = 1.0 - pow(1.0 - come, 3.0)
 var from = {"planetary": 6.0, "stellar": 26.0, "galactic": 1.7}[row.scale]
 p.x -= way * from * (1.0 - k)
 if at > CLASH:
  var on = at - CLASH
  if e.swift:
   var lap = on * 1.25 + 0.12 * sin(e.seed)
   p += Vector3(way * 3.3 * (1.0 - cos(lap)) * 0.5 * 1.35, 0.75 * sin(lap * 1.0 + e.seed) * minf(1.0, on), 1.25 * sin(lap) * (1.0 if sin(e.seed) > 0.0 else -1.0))
  else: p.x += way * minf(0.8, on * 0.22)
 p += Vector3(0.05 * sin(at * 0.9 + e.seed), 0.06 * sin(at * 1.3 + e.seed * 2.0), 0.05 * cos(at * 0.7 + e.seed))
 return p

func move(e):
 if e.dead: return
 var n = e.node
 var p = where(e, t)
 var way = Vector3(1.0 if e.side == 0 else -1.0, 0, 0)
 var size = e.size
 n.position = p
 if e.has("town"):
  n.basis = Basis.from_euler(Vector3(0.32, 0.5 + t * 0.12, 0.1)).scaled(Vector3.ONE * size)
  return
 var stretch = 1.0
 if e.swift and t > CLASH - 0.2:
  var ahead = where(e, t + 0.04) - p
  if ahead.length() > 0.004: way = ahead.normalized()
 var up = Vector3.UP
 if e.swift: up = (Vector3.UP + (where(e, t + 0.1) - 2.0 * p + where(e, t - 0.1)) * 26.0).normalized()
 elif t > CLASH: way = way.rotated(Vector3.UP, (0.42 if e.side == 0 else -0.42) * smoothstep(CLASH, CLASH + 1.6, t) * (0.0 if e.role == "Siege" else 1.0))
 if absf(way.dot(up)) > 0.98: up = Vector3.BACK
 # Ships of the stellar age drop out of the lane between the stars, and those of the galactic age step through a rift.
 if row.scale == "stellar": stretch = 1.0 + 9.0 * pow(clampf(1.0 - t / (CLASH * 0.62), 0.0, 1.0), 2.0)
 if row.scale == "galactic": n.visible = t > 0.35 + 0.05 * absf(e.spot.z)
 n.basis = Basis.looking_at(way, up) * Basis.from_scale(Vector3(size, size, size * stretch))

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
 if e.has("town"): a = e.node.position + Vector3(-0.5, rng.randf_range(-0.7, 0.8), rng.randf_range(0.2, 0.9))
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
 if is_instance_valid(hold): global_position = hold.global_position + away
 for e in ships:
  if not e.dead and t >= e.dies: break_up(e)
  move(e)
  if not e.dead and is_instance_valid(e.get("bubble")): e.bubble.position = e.node.position
 while shots and shots[0][0] <= t:
  var s = shots.pop_front()
  fire(s[1], s[2], s[3])
 flash.light_energy = lerpf(flash.light_energy, 0.0, 1.0 - exp(-delta * 9.0))
 shake = lerpf(shake, 0.0, 1.0 - exp(-delta * 5.0))
 if row.scale == "galactic" and not row.has("rift"):
  # The way in: a door for each side, which shuts behind them.
  row.rift = true
  for side in 2: if not (row.ours if side == 0 else row.theirs).get("town", false):
   var p = Vector3((-1.0 if side == 0 else 1.0) * 4.6, 0, -0.2)
   var m = MeshInstance3D.new()
   var q = QuadMesh.new()
   q.size = Vector2.ONE * 3.4
   m.mesh = q
   m.material_override = ShaderMaterial.new()
   m.material_override.shader = preload("res://art/veil.gdshader")
   m.material_override.set_shader_parameter("tint", FIRE.galactic.lerp((row.ours if side == 0 else row.theirs).tone, 0.35))
   m.rotation.y = PI / 2 + (0.35 if side else -0.35)
   m.position = p
   m.scale = Vector3.ONE * 0.01
   add_child(m)
   var tw = m.create_tween()
   tw.tween_property(m, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
   tw.tween_interval(0.9)
   tw.tween_property(m, "scale", Vector3(0.01, 1.3, 0.01), 0.3)
   tw.tween_callback(m.queue_free)
   burn(p, 1.8, 0.6, 1, FIRE.galactic)
 if row.scale == "stellar" and not row.has("rift") and t > CLASH * 0.5:
  row.rift = true
  for e in ships: if not e.has("town"): burn(where(e, CLASH * 0.62), 0.8 * e.size, 0.55, 2, FIRE.stellar)
 tell()

## Three looks at it: over the shoulder of whoever leads, then the whole fight from the side, then the ship that is lost.
func frame(cam, delta):
 if over: return
 step(delta)
 if over: return
 var lead = ships[0].node.position
 var cut = 0 if t < CLASH + 0.35 else (1 if t < END - 0.55 else 2)
 var goal = [eye, look]
 match cut:
  0: goal = [lead + Vector3(-0.75 - 0.35 * ships[0].size, 0.5 + 0.2 * ships[0].size, 1.7 + 0.85 * ships[0].size), Vector3(0.9, -0.25, -2.6)]
  1: goal = [Vector3(-0.9 + 0.55 * (t - CLASH), 0.75, 6.5 - 0.3 * (t - CLASH)), Vector3(0.15, 0.0, -0.2)]
  _:
   var lost = ships.filter(func(e): return e.dies < 90.0)
   var end = lost.reduce(func(a, b): return a if a.dies > b.dies else b) if lost else (mates(1)[0] if mates(1) else ships[0])
   var p = where(end, minf(t, end.dies)) if not end.dead else end.node.position
   var back = 1.0 + 0.32 * maxf(0.0, t - END)
   goal = [p + Vector3((-1.7 if end.side else 1.7), 0.55, 2.5) * maxf(0.9, end.size) * back, p]
 if cut != shot:
  shot = cut
  eye = goal[0]
  look = goal[1]
 else:
  var k = 1.0 - exp(-delta * 5.0)
  eye = eye.lerp(goal[0], k)
  look = look.lerp(goal[1], k)
 var jolt = Vector3(sin(t * 71.0), sin(t * 83.0 + 1.0), 0) * shake
 cam.fov = 40.0
 cam.global_position = to_global(eye + jolt)
 cam.look_at(to_global(look + jolt * 0.6))
 if t >= LONG: finish()

## The names of both sides, what each has left, and how it went.
func board():
 lines = CanvasLayer.new()
 lines.layer = 40
 add_child(lines)
 for y in [0, 748]:
  var b = ColorRect.new()
  b.color = Color(0, 0, 0, 0.9)
  b.position = Vector2(-400, y - (200 if y == 0 else 0))
  b.size = Vector2(2240, 262)
  b.mouse_filter = Control.MOUSE_FILTER_IGNORE
  lines.add_child(b)
 for side in 2:
  var s = row.ours if side == 0 else row.theirs
  var x = 120 if side == 0 else 1000
  words(s.name, x, 758, 320, 17, Color("f3ead2"), HORIZONTAL_ALIGNMENT_LEFT if side == 0 else HORIZONTAL_ALIGNMENT_RIGHT)
  var back = ColorRect.new()
  back.color = Color(1, 1, 1, 0.13)
  back.position = Vector2(x, 786)
  back.size = Vector2(320, 5)
  lines.add_child(back)
  var bar = ColorRect.new()
  bar.color = s.tone.lerp(Color.WHITE, 0.25)
  bar.size = Vector2(320, 5)
  bar.position = back.position
  lines.add_child(bar)
  bars.append([bar, x, side, s])
 bars.append(words(row.get("words", ""), 440, 755, 560, 19, Color("ffdc78"), HORIZONTAL_ALIGNMENT_CENTER))
 bars[2].modulate.a = 0.0
func words(text, x, y, w, size, col, lie):
 var l = Label.new()
 l.text = text
 l.add_theme_font_override("font", preload("res://art/Cinzel.ttf"))
 l.add_theme_font_size_override("font_size", size)
 l.add_theme_color_override("font_color", col)
 l.position = Vector2(x, y)
 l.size = Vector2(w, 26)
 l.clip_text = true
 l.horizontal_alignment = lie
 lines.add_child(l)
 return l
func tell():
 if bars.size() < 3: return
 var k = smoothstep(CLASH + 0.2, END, t)
 for b in [bars[0], bars[1]]:
  var n = lerpf(b[3].was, maxf(0.0, b[3].now), k) / 100.0
  b[0].size.x = 320.0 * n
  b[0].position.x = b[1] + (320.0 * (1.0 - n) if b[2] else 0.0)
 bars[2].modulate.a = smoothstep(END - 0.1, END + 0.4, t)
