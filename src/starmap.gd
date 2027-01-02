extends "res://src/spacescape.gd"
## The home galaxy. One unit is a thousand light years. Claims, relays, raids, fleets and works stand where they are.
const Suns = preload("res://src/suns.gd")
const Galaxies = preload("res://src/galaxies.gd")
var galaxy
## The title shows a galaxy and nothing else: no systems of a game, no ships, no borders. Set it before building.
var plain = false

func _ready():
 super()
 yaw = 0.9
 pitch = 0.95
 distance = 90.0
 eased = 90.0
 bounds = [5.0, 200.0]

var old = Vector3.ZERO
## Many small lights at once. `place` gives each its spot, size and colour.
func suns(_rng, count, size, place):
 var mm = MultiMesh.new()
 mm.transform_format = MultiMesh.TRANSFORM_3D
 mm.use_colors = true
 var quad = QuadMesh.new()
 quad.size = Vector2.ONE * size
 mm.mesh = quad
 mm.instance_count = count
 for k in count:
  var e = place.call(k)
  mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * e[1]), e[0]))
  mm.set_instance_color(k, e[2])
 var m = MultiMeshInstance3D.new()
 m.multimesh = mm
 var mat = glow(Color.WHITE)
 mat.vertex_color_use_as_albedo = true
 m.material_override = mat
 return m

## The sign for whatever has been built at a place.
const WORKS_SIGN = "../production/workshop"
## Which galaxy is shown, and where a system of it stands with the middle of that galaxy at the centre.
var gal = "Home galaxy"
func at_star(sys): return (sys.pos - galaxy.middle_of(gal)) / 1000.0 if gal != "Home galaxy" else sys.pos / 1000.0
func seat_of(k):
 var i = galaxy.find(k)
 return at_star(galaxy.systems[i]) if i >= 0 and galaxy.systems[i].get("in", "Home galaxy") == gal else null

## The broad glow of a galaxy. It thins out as the camera comes close, or hundreds of clouds would add up to plain white.
var haze = []
func soft(m):
 add_child(m)
 haze.append([m.material_override, m.material_override.albedo_color.a])

## The disc or the cloud of light that another galaxy is, seen from inside.
func elsewhere():
 var g = sim.cosmos.galaxies[sim.cosmos.find(gal)]
 var look = sim.cosmos.look(g)
 var rng = look.rng
 var wide = galaxy.girth(g.kind) / 1000.0
 var low = Vector3(0, wide * 0.5, 0) if look.form == 10 else Vector3.ZERO
 # The very body that hangs in the web, large enough to stand in, with its arms, its ring or its tail.
 var body = Galaxies.body(self, sim.cosmos, g, wide * 2.0, 0.5)
 body.position = -low
 add_child(body)
 for m in body.get_children(): if m is MeshInstance3D and m.material_override is ShaderMaterial:
  m.sorting_offset = -200.0
  m.material_override.render_priority = -20
 add_child(suns(rng, 5000 if g.kind == "Dwarf" else 12000, 0.34, func(k):
  var p = sim.cosmos.lie(rng, look, pow(rng.randf(), 0.8) * 0.97, k)
  var warm = clampf(1.25 * exp(-p.length() * 4.5) + (0.7 if look.form in [2, 3, 9] else 0.25) * rng.randf(), 0.0, 1.0)
  return [p * wide - low, 0.35 + pow(rng.randf(), 7.0) * 2.2, Color(look.young.lerp(Color.WHITE, rng.randf()).lerp(look.old, warm), (0.2 + 0.45 * rng.randf()) * (0.4 if p.length() < 0.15 else 1.0))]))
 # Clouds where new suns are born, but for the galaxies that have used up their gas.
 if look.form not in [2, 3, 9]: soft(suns(rng, 420, 2.4, func(k): return [sim.cosmos.lie(rng, look, 0.15 + 0.8 * rng.randf(), k) * wide - low, 0.4 + 1.1 * rng.randf(), Color(look.rosy.lerp(look.young, 0.6 * float(k % 3 == 0)), 0.07 + 0.1 * rng.randf())]))
 # The other galaxies stand far off, small and dim.
 add_child(suns(rng, 60, 3.0, func(_k): return [Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * 190.0, 0.4 + rng.randf(), Color(look.old.lerp(look.young, rng.randf()), 0.3)]))

func build(g, s, of = "Home galaxy"):
 galaxy = g
 sim = s
 gal = of
 wipe()
 haze = []
 backdrop(preload("res://art/deepfield.jpg"), 0.14)
 cam.environment.ambient_light_energy = 0.35
 lamps_out()
 var rng = RandomNumberGenerator.new()
 rng.seed = 5
 if gal == "Home galaxy": disc(rng)
 else: elsewhere()
 if plain: return refresh()
 for q in galaxy.polities:
  if not q.has("home"): continue
  var i = q.home if q.home is int else galaxy.find(q.home)
  if i >= 0 and i < galaxy.systems.size() and galaxy.systems[i].get("in", "Home galaxy") == gal and sim.ties.contacts(sim.p).has(q.name) and sim.Aliens.starfaring(sim, q):
   var orb = flare(q.sphere / 450.0, Color(Color(q.color), 0.16))
   orb.position = at_star(galaxy.systems[i])
   add_child(orb)
 for sys in galaxy.inside(gal):
  var col = Color("ffe9c4")
  for c in galaxy.CLASSES:
   if c[0] == sys.cls: col = Color(c[1])
  var n = Suns.token(self, sys, col)
  n.position = at_star(sys)
  add_child(n)
  nodes[sys.name] = n
 refresh()

func disc(rng):
 # The disc is a body of light, walked through by its shader, with a drum of air around it to draw on.
 var body = MeshInstance3D.new()
 var drum = BoxMesh.new()
 drum.size = Vector3(118, 14, 118)
 body.mesh = drum
 var smoke = ShaderMaterial.new()
 smoke.shader = preload("res://art/galaxy.gdshader")
 smoke.set_shader_parameter("chart", preload("res://art/space/galaxy.webp"))
 smoke.set_shader_parameter("steps", 20 if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") else 34)
 # Dim enough that the systems you can go to stand out against it.
 smoke.set_shader_parameter("gain", 0.42)
 smoke.render_priority = -20
 body.material_override = smoke
 body.cast_shadow = 0
 body.sorting_offset = -200.0
 add_child(body)
 # Suns along the arms, a swarm round the middle and a thin halo far above and below the disc.
 add_child(suns(rng, 11000, 0.34, func(k):
  var t = pow(rng.randf(), 0.8)
  var r = t * 49.0 + rng.randfn(0.0, 0.9)
  var ang = (k % 4) * TAU / 4.0 + t * 4.2 + rng.randfn(0.0, 0.13 if k % 3 else 0.34)
  if k % 7 == 0:
   r = absf(rng.randfn(0.0, 4.6))
   ang = rng.randf() * TAU
  var tall = 0.6 + 0.024 * r + 2.3 * exp(-r / 3.6)
  var warm = clampf(1.25 * exp(-r / 10.0) + 0.25 * rng.randf(), 0.0, 1.0)
  var col = [Color("8fb4ff"), Color("b9d2ff"), Color("ffffff"), Color("ffd9a8"), Color("ff9f7a")][mini(4, int(pow(rng.randf(), 1.6) * 5.0))].lerp(Color("ffcf94"), warm)
  return [Vector3(cos(ang) * r, rng.randfn(0.0, tall), sin(ang) * r), 0.25 + pow(rng.randf(), 9.0) * 1.7, Color(col, 0.12 + 0.3 * rng.randf())]))
 add_child(suns(rng, 1500, 0.3, func(_k):
  var v = Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * (8.0 + 62.0 * pow(rng.randf(), 1.4))
  return [v, 0.3 + 0.7 * rng.randf(), Color(Color("ffe2bd"), 0.12 + 0.3 * rng.randf())]))
 # Star nurseries hang as rosy clouds just off the plane.
 add_child(suns(rng, 420, 1.9, func(k):
  var t = 0.18 + 0.8 * rng.randf()
  var ang = (k % 4) * TAU / 4.0 + t * 4.2 + rng.randfn(0.0, 0.07)
  var r = t * 48.0
  return [Vector3(cos(ang) * r, rng.randfn(0.0, 0.4), sin(ang) * r), 0.4 + 1.1 * rng.randf(), Color([Color("ff4f86"), Color("ff7aa8"), Color("5fd8e0"), Color("7f8cff")][rng.randi() % 4], 0.04 + 0.07 * rng.randf())]))
 # Old globular clusters circle the whole.
 add_child(suns(rng, 26 * 60, 0.24, func(k):
  if k % 60 == 0: old = Vector3(rng.randfn(), rng.randfn() * 0.8, rng.randfn()).normalized() * rng.randf_range(12.0, 44.0)
  var v = Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.32 * pow(rng.randf(), 0.7)
  return [old + v, 0.4 + 0.7 * rng.randf(), Color(Color("ffdca6"), 0.5)]))

func names_on(): return super() and not plain
## Names stand beside the systems near the one in hand, and beside every one that means something to you.
func near(k): return nodes[k].position.distance_to(middle) < clampf(eased * 0.24, 4.0, 13.0)

func refresh():
 plates.clear()
 for c in moving.get_children(): c.queue_free()
 orbiters = []
 if sim == null or galaxy == null: return
 crew = {}
 if plain: return realm.claim([], 3.4, 0.95)
 pins()
 var f = sim.p
 var R = sim.Realms
 var r = R.state(f)
 var tone = sim.hue(f)
 var home = galaxy.systems[galaxy.home].pos / 1000.0
 var here = func(k): return seat_of(k) != null
 var at = func(k): return seat_of(k)
 var mark = func(k, icon_, col): plates.sign_(k, icon_, col)
 var st = f.get("stars", {})
 for k in r.claims: if here.call(k): plates.put(k, k, tone.lightened(0.3), 1)
 for k in st.get("colonies", {}): if here.call(k): mark.call(k, sim.Emblems.of("Settler"), Color("7deedb"))
 for k in R.stations(f): if here.call(k):
  var hub = station_of(f, "stellar", k, tone)
  moving.add_child(hub)
  hub.scale = Vector3.ONE * 0.13
  plates.hubs[k] = hub
  circle(hub, at.call(k), 0.98, 11)
 for k in r.built:
  if not here.call(k): continue
  # Everything built stands there in full, small beside the star and in a ring round it. The plate says how many there are.
  var great = r.built[k].filter(func(b): return R.STRUCTURES.has(b) and b not in ["Ringworld", "Stellar engine"])
  for j in great.size():
   var m = named(craft(work_kind(great[j]), tone), great[j])
   if R.hall(great[j]) and is_instance_valid(plates.hubs.get(k)):
    dock(plates.hubs[k], m, tone)
    continue
   if great[j] == "Star shield":
    m.free()
    m = named(preload("res://src/bulwark.gd").cage(self, 1.5, "stellar", tone), great[j])
    moving.add_child(m)
    orbiters.append([m, at.call(k), 0.0, 0.0, 0.02, Basis.IDENTITY])
    continue
   if great[j] in Grand.AROUND:
    # Built round the hole itself, so it is the middle of everything else there.
    m.scale = Vector3.ONE * (2.6 if great[j] == "Black hole harvester" else 1.8)
    moving.add_child(m)
    orbiters.append([m, at.call(k), 0.0, 0.0, 0.03, Basis.IDENTITY])
    continue
   m.scale = Vector3.ONE * (0.5 if great[j] == "Artificial cluster" else 0.13 if great[j] in R.WONDERS else (0.1 if great[j] in ["Star gate", "Star shield"] else 0.06))
   moving.add_child(m)
   # Clear of the glare of a black hole.
   circle(m, at.call(k), (2.3 if galaxy.systems[galaxy.find(k)].kind == "Black hole" else 1.18) + 0.14 * (j % 4), j + 5)
  for b in r.built[k]: if R.STRUCTURES.has(b): mark.call(k, WORKS_SIGN, tone.lightened(0.4))
 for k in r.raid:
  if not here.call(k): continue
  mark.call(k, "../production/rebel", Color("ff7a5a"))
 for w in r.work: if R.PROJECTS[w.kind][0] == "stellar" and here.call(w.place): mark.call(w.place, sim.Emblems.of(w.kind), Color("ffdc78"))
 for v in st.get("voyages", []): if here.call(v.target) and gal == "Home galaxy" and selected == v.target: moving.add_child(lane(home, at.call(v.target), Color("ffdc78"), 0.5))
 var all = []
 for o in sim.players: if o.id == f.id or o.has("realm"): for s in R.state(o).fleet: if s.scale == "stellar" and (o.id == f.id or f.stars.probed.has(s.at) or R.fleet_at(f, "stellar", s.at)): all.append([o, s])
 var heap = {}
 for e in all:
  var s = e[1]
  tone = sim.hue(e[0])
  var ship = craft(craft_kind(s.unit.kind), tone)
  crew[s.unit.uid] = ship
  ship.scale = Vector3.ONE * 0.1
  moving.add_child(ship)
  heap[s.at] = heap.get(s.at, 0) + 1
  # A merchant bound for another galaxy is last seen leaving home.
  if not here.call(s.at) and not (s.to and here.call(s.to)):
   ship.visible = false
   continue
  if not here.call(s.at) or s.to and not here.call(s.to):
   ship.position = at.call(s.at if here.call(s.at) else s.to) + Vector3(0, 1.8, 0)
   continue
  if not s.to: circle(ship, at.call(s.at), 0.76 + 0.1 * (heap[s.at] % 4), heap[s.at])
  if s.to:
   var part = clampf((sim.turn - s.since) / maxf(1.0, s.due - s.since), 0.05, 0.95)
   ship.position = at.call(s.at).lerp(at.call(s.to), part) + Vector3(0, 0.6, 0)
   Voyage.wake(self, ship, "stellar", tone)
   ship.look_at(at.call(s.to) + Vector3(0, 0.6, 0))
   pass # the arrow of a fleet under way is drawn over the map (src/spacearrows.gd)
 # A thread of light joins every pair of gates that are next to each other.
 var doors = sim.Armada.gates(sim, f, "stellar").filter(func(k): return here.call(k))
 for j in range(1, doors.size()): moving.add_child(lane(at.call(doors[j - 1]), at.call(doors[j]), Color(0.45, 0.85, 1.0, 0.5), 1.0))
 flights(func(k): return at.call(k) + Vector3(0, 0.3, 0) if here.call(k) else null, 0.14)
 folk()
 weather()
 realm.claim(realm.seats(sim, self, "stellar"), 3.4, 0.95)
 plates.settle("stellar")

## The other powers: the stars they hold, free ports, the dens of corsairs and every ship of theirs in sight.
func folk():
 var F = sim.Starfolk
 var f = sim.p
 for name in F.ours(sim, "stellar"):
  if not F.known(sim, f, name): continue
  var e = F.row(sim, name)
  var tone = Color(e.color)
  for k in e.stars + ([e.seat] if e.seat not in e.stars else []):
   var v = seat_of(k)
   if v == null: continue
   if k != e.seat:
    plates.put(k, k, tone.lightened(0.3), 2)
    # Every other star of an empire keeps some work of theirs, built the way they build.
    var post = named(craft("%s %s" % [["Yard", "Guard", "Well", "Garden"][absi(hash([name, k])) % 4], F.body(sim, name).base], tone), k)
    post.position = v + Vector3(0.15, 0, 0.95)
    post.scale = Vector3.ONE * 0.09
    moving.add_child(post)
    continue
   var folk_ = sim.Starfolk.body(sim, name).base
   var base = named(craft({"port": "Port " + folk_, "empire": "Seat " + folk_}.get(e.kind, "Den %d" % (absi(hash(name)) % 4)), tone), name)
   base.position = v + Vector3(0, 0, 1.0)
   base.scale = Vector3.ONE * 0.14
   moving.add_child(base)
   plates.put(k, "%s   ·   %s" % [k, name] if k != name else name, tone.lightened(0.3), 1)
   plates.sign_(k, F.sigil(sim, name), tone.lightened(0.45))
 strangers("stellar", seat_of, 0.1, 0.5, func(k): return f.stars.probed.has(k) or sim.Realms.stands(f, k) or sim.Realms.fleet_at(f, "stellar", k))

## Storms, plagues and dying stars, and the marvels that have been seen.
func weather():
 var W = sim.Tempests
 for e in W.all(sim):
  var v = seat_of(e.place) if e.scale == "stellar" else null
  if v == null or not W.seen(sim, sim.p, e): continue
  var row = W.KINDS[e.kind]
  var m = flare(8.0 if e.kind == "Supernova" else (4.5 if W.raging(sim, e) else 2.4), Color(Color(row[10]), 0.75 if W.raging(sim, e) else 0.35))
  m.position = v
  moving.add_child(m)
  plates.sign_(e.place, "../production/" + row[9], Color(row[10]).lightened(0.2))
 for k in sim.Finds.marvels(sim):
  var v = seat_of(k)
  if v == null or not sim.p.stars.probed.has(k): continue
  var row = sim.Finds.MARVELS[sim.Finds.marvel(sim, k)]
  plates.sign_(k, "../production/" + row[3], Color(row[4]).lightened(0.2))

## The wonders keep their names, so that the camera can find them when they are raised.
func named(node, k):
 node.set_meta("wonder", k)
 return node

func lane(a, b, col, part):
 var pts = []
 for k in 41: pts.append(a.lerp(b, k / 40.0) + Vector3(0, sin(k / 40.0 * PI) * a.distance_to(b) * 0.06, 0))
 return course(pts, col, part)

func _process(delta):
 if not visible or galaxy == null: return
 follow(delta)

## A star's own body is small beside the light round it: what fills the view is the star and its first lane.
func girth_of(k): return 0.2
func follow(delta):
 turn_round()
 bounds[0] = closest() if closest() > 0.0 else 5.0
 distance = maxf(distance, bounds[0])
 aim(delta, nodes[selected].position if selected and nodes.has(selected) else Vector3.ZERO)
 for e in haze: e[0].albedo_color.a = e[1] * lerpf(0.1, 1.0, smoothstep(5.0, 60.0, eased))

## Everything that keeps station at a place goes round it: [node, middle, how far, start, pace, plane].
var orbiters = []
func circle(node, mid, far, k, pace = 0.0):
 var plane = Basis(Vector3.UP, k * 2.4) * Basis(Vector3.RIGHT, 0.32 + 0.22 * (k % 3))
 orbiters.append([node, mid, far, k * 2.4, pace if pace else 0.08 / pow(maxf(far, 0.3), 0.7), plane])
 turn_round()
func turn_round():
 var t = Time.get_ticks_msec() * 0.001
 for e in orbiters:
  if not is_instance_valid(e[0]) or not e[0].is_inside_tree(): continue
  var a = e[3] + t * e[4]
  e[0].position = e[1] + e[5] * Vector3(cos(a), 0, sin(a)) * e[2]
  e[0].basis = Basis.looking_at(e[5] * Vector3(-sin(a), 0, cos(a)), e[5] * Vector3.UP).scaled_local(e[0].scale)

func realm_scale(): return "stellar"
func strike(place, _down = false):
 if not nodes.has(place): return
 guard_up(nodes[place], 1.5, "stellar", place)
 fight(nodes[place].position, 1.6)

## Every system carries a mark that keeps its size on the screen: a bright core in the colour of its star.
## The colour of its name says whose it is, and green that something could live there.
func pins():
 var f = sim.p
 var r = sim.Realms.state(f)
 var home = galaxy.systems[galaxy.home].name
 for sys in galaxy.inside(gal):
  var k = sys.name
  var seen = f.stars.probed.has(k) or k == home
  var own = sim.Realms.held(sim, f, k)
  var q = sim.Aliens.of(sim, k) if seen else null
  var rival = null
  for o in sim.players: if o.id != f.id and o.has("realm") and (o.realm.claims.has(k) or o.get("stars", {}).get("colonies", {}).has(k)): rival = o
  var tint = Color("8fa3b5")
  for c in galaxy.CLASSES: if c[0] == sys.cls: tint = Color(c[1])
  if sys.cls == "": tint = Color("c9a6ff")
  var core = badge_of(spot(), tint, 0.00046 if seen else 0.00036)
  core.position = at_star(sys)
  moving.add_child(core)
  var edge = Color("7deedb") if own else (sim.hue(rival) if rival else (Color(q.color) if q else (Color("9be87a") if seen and sys.habitable > 0 else (Color(0.85, 0.92, 1.0, 0.75) if seen else Color(0.72, 0.84, 1.0, 0.8)))))
  plates.put(k, k, edge.lightened(0.2), 0 if k == home else (1 if own else (2 if q or rival else 5)))

## Any click near a system finds it: the nearest one within reach of the pointer.
func pick(pt):
 var best = ""
 var dist = 60.0
 for k in nodes:
  var w = nodes[k].global_position
  if k.begins_with("_") or cam.is_position_behind(w): continue
  var d = cam.unproject_position(w).distance_to(pt)
  if d < dist:
   dist = d
   best = k
 return best
