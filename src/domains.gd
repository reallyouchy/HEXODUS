extends Node3D
const Arms = preload("res://src/heraldry.gd")
## Territory beyond the ground. Space is divided into the same six-sided cells as the land, every cell belongs to whoever
## holds the nearest place, and a line in their colour runs round the outside, with light falling inward from it.
## Neighbouring places of one people join into one realm. Where two peoples share a place, they share the cells round it.
const TAN = 1.7320508
static var paint
var map
var asked = []
var reach = 1.0
var cell = 0.4
var known = null
var was = []
var body = MeshInstance3D.new()

func _ready():
 body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if paint == null:
  paint = Shader.new()
  paint.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float thick = 0.03;
void vertex() { VERTEX += NORMAL * (UV.x * thick + UV.y); NORMAL = vec3(0., 1., 0.); }
void fragment() { ALBEDO = COLOR.rgb; ALPHA = COLOR.a; }"""
 body.material_override = ShaderMaterial.new()
 body.material_override.shader = paint
 body.material_override.render_priority = -5
 add_child(body)

## `seats`: [place, who, colour]. The places are looked up on the map, since worlds move.
func claim(seats, far, size):
 asked = seats
 reach = far
 cell = size
 was = []

func _process(_d):
 if not map.visible or map.nodes.is_empty(): return
 body.material_override.set_shader_parameter("thick", map.eased * 0.0021)
 var here = []
 for s in asked: if map.nodes.has(s[0]): here.append([map.nodes[s[0]].position if map.nodes[s[0]].get_parent() == map else map.to_local(map.nodes[s[0]].global_position), s[1], s[2]])
 var moved = here.size() != was.size()
 for j in here.size(): if not moved: moved = here[j][1] != was[j][1] or here[j][0].distance_to(was[j][0]) > cell * 0.35
 if not moved: return
 was = here
 # Among the galaxies, which lie every way and not in one plane, each realm is a glowing bubble in space.
 if round_:
  body.mesh = null
  bubbles(here)
  return
 body.mesh = draw(here)

## Whether this map's borders are bubbles in three dimensions rather than a sheet.
var round_ = false
var shell_shader
var held_bubbles = Node3D.new()
## The bubbles of one people flow into one another where they meet, as drops of oil do: each realm is a single soft
## shape in space, found by marching through the sum of its places' fields rather than drawn as separate balls.
func bubbles(here):
 if held_bubbles.get_parent() == null: add_child(held_bubbles)
 for c in held_bubbles.get_children(): c.queue_free()
 if shell_shader == null:
  shell_shader = Shader.new()
  shell_shader.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_front, shadows_disabled;
uniform int many = 0;
uniform vec4 balls[24];
uniform vec4 tone : source_color;
uniform float span = 10.0;
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float field(vec3 p) {
 float f = 0.;
 for (int i = 0; i < 24; i++) {
  if (i >= many) break;
  vec3 d = p - balls[i].xyz;
  f += balls[i].w * balls[i].w / (dot(d, d) + 1e-3);
 }
 return f;
}
void fragment() {
 vec3 ro = CAMERA_POSITION_WORLD;
 vec3 seg = wpos - ro;
 float len = length(seg);
 vec3 rd = seg / max(len, 1e-4);
 float t0 = max(0., len - span);
 float dt = (len - t0) / 40.;
 float fog = 0., edge = 0.;
 for (int k = 0; k < 40; k++) {
  float f = field(ro + rd * (t0 + dt * (float(k) + .5)));
  fog += smoothstep(1., 1.8, f) * dt;
  edge += exp(-abs(f - 1.) * 7.) * dt;
 }
 ALBEDO = mix(tone.rgb, vec3(1.), .12);
 ALPHA = clamp(fog * .012 + edge * .16, 0., .7) * tone.a;
}"""
 var by = {}
 for s in here:
  var key = str(s[1])
  if not by.has(key): by[key] = []
  by[key].append(s)
 var r = reach * 0.55
 for key in by:
  var group = by[key].slice(0, 24)
  var lo = Vector3.INF
  var hi = -Vector3.INF
  var balls = []
  for s in group:
   var at = held_bubbles.global_transform * s[0]
   lo = lo.min(at)
   hi = hi.max(at)
   balls.append(Vector4(at.x, at.y, at.z, r))
  while balls.size() < 24: balls.append(Vector4(0, 0, 0, 0))
  var pad = Vector3.ONE * r * 2.2
  var box = BoxMesh.new()
  box.size = hi - lo + pad * 2.0
  var m = MeshInstance3D.new()
  m.mesh = box
  m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var mat = ShaderMaterial.new()
  mat.shader = shell_shader
  mat.set_shader_parameter("many", group.size())
  mat.set_shader_parameter("balls", balls)
  mat.set_shader_parameter("tone", Color(group[0][2], 0.9))
  mat.set_shader_parameter("span", box.size.length())
  m.material_override = mat
  held_bubbles.add_child(m)
  m.global_position = (lo + hi) / 2.0

func middle(c): return Vector2(cell * TAN * (c.x + c.y * 0.5), cell * 1.5 * c.y)
const NEAR = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, -1)]
func corner(k): return Vector2.from_angle((k - 0.5) * PI / 3.0) * cell

## Who holds which cell: {cell: who}. The edge is ragged, as land is, and never a ring.
func divide(here):
 var seats = here.map(func(s): return [Vector2(s[0].x, s[0].z), s[1]])
 # Several peoples in one place each hold their own side of it.
 for j in seats.size():
  var same = range(seats.size()).filter(func(i): return here[i][0].distance_to(here[j][0]) < cell * 0.2)
  if same.size() > 1: seats[j][0] += Vector2.from_angle(same.find(j) * TAU / same.size() + 0.4) * reach * 0.4
 var out = {}
 var best = {}
 var span = ceili(reach * 1.5 / cell) + 1
 for s in seats:
  var row = roundi(s[0].y / (cell * 1.5))
  var at = Vector2i(roundi(s[0].x / (cell * TAN) - row * 0.5), row)
  # From the seat outward, so that no scrap of land lies apart from the rest.
  var line = [at]
  var met = {at: true}
  while line:
   var c = line.pop_front()
   var d = middle(c).distance_to(s[0])
   var ragged = 0.86 + 0.36 * absf(fposmod(sin(c.x * 12.9898 + c.y * 78.233) * 43758.5453, 1.0))
   if c != at and d > reach * ragged: continue
   if not best.has(c) or d < best[c]:
    best[c] = d
    out[c] = s[1]
   for n in NEAR: if not met.has(c + n) and absi(c.x + n.x - at.x) <= span * 2 and absi(c.y + n.y - at.y) <= span:
    met[c + n] = true
    line.append(c + n)
 return out

func draw(here):
 if here.is_empty(): return null
 var held = divide(here)
 var tone = {}
 for s in here: tone[s[1]] = s[2]
 # The sheet rises and falls gently with the places it belongs to.
 var level = {}
 var high = func(p):
  var key = Vector2i(p * 500.0)
  if level.has(key): return level[key]
  # The sheet lies level with the nearest place it belongs to, so it passes through that star and not above or below it.
  var best_ = INF
  var y_ = 0.0
  for s in here:
   var d_ = Vector2(s[0].x, s[0].z).distance_to(p)
   if d_ < best_:
    best_ = d_
    y_ = s[0].y
  var sum = 0.0
  var all = 0.0
  for s in here:
   var w = 1.0 / pow(0.3 + Vector2(s[0].x, s[0].z).distance_to(p) / reach, 3.0)
   sum += s[0].y * w
   all += w
  level[key] = lerpf(sum / all, y_, 0.85)
  return level[key]
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var dot = func(p, way, uv, col):
  st.set_normal(Vector3(way.x, 0, way.y))
  st.set_uv(uv)
  st.set_color(col)
  st.add_vertex(Vector3(p.x, high.call(p), p.y))
 var from = {}
 for c in held:
  var m = middle(c)
  var col = Color(tone[held[c]], 0.025)
  for k in 6:
   var a = m + corner(k)
   var b = m + corner(k + 1)
   for p in [m, a, b]: dot.call(p, Vector2.ZERO, Vector2.ZERO, col)
   if str(held.get(c + NEAR[k])) == str(held[c]): continue
   var key = [held[c], Vector2i((a / cell * 100.0).round())]
   if not from.has(key): from[key] = []
   from[key].append([a, b])
 while from:
  var at = from.keys()[0]
  var who = at[0]
  var line = []
  while from.has(at):
   var e = from[at].pop_back()
   if from[at].is_empty(): from.erase(at)
   for s in 4: line.append(e[0].lerp(e[1], s / 4.0))
   at = [who, Vector2i((e[1] / cell * 100.0).round())]
  var n = line.size()
  for pass_ in 3:
   var soft = line.duplicate()
   for j in n: soft[j] = (line[j - 1] + line[j] * 2.0 + line[(j + 1) % n]) * 0.25
   line = soft
  var inward = []
  for j in n:
   var t = (line[(j + 1) % n] - line[j - 1]).normalized()
   inward.append(Vector2(-t.y, t.x))
  # A bright line just inside the edge, and its light falling inward. [thickness, share of a cell, strength]
  for band in [[[0.0, 0.03, 0.0], [0.6, 0.03, 0.95]], [[0.6, 0.03, 0.95], [1.5, 0.03, 0.95]], [[1.5, 0.03, 0.95], [2.2, 0.03, 0.3]], [[2.2, 0.03, 0.16], [2.2, 0.5, 0.0]]]:
   for j in n:
    var i = (j + 1) % n
    for q in [[j, 0], [j, 1], [i, 1], [j, 0], [i, 1], [i, 0]]:
     var e = band[q[1]]
     dot.call(line[q[0]], inward[q[0]], Vector2(e[0], e[1] * cell), Color(tone[who].lightened(0.12), e[2]))
 return st.commit()

# ---- worlds

## Land on a world lies on the world itself. A thin sheet over its ground carries the colour of everyone who holds part
## of it, with a bright line where their lands meet, so a planet shared by several peoples shows who lives where.
static var skin
static func clothe(sim, view, seats):
 if skin == null:
  skin = Shader.new()
  skin.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform int many = 0;
uniform vec4 spots[48];
uniform vec4 tones[48] : source_color;
// The same height map and lift as the world under it, so the border lies on its ground and not above it.
uniform sampler2D high : hint_default_black;
uniform float lift = 0.0;
uniform float above = 0.012;
varying vec3 at;
void vertex() {
 at = normalize(VERTEX);
 float h = lift > 0.0 ? (textureLod(high, UV, 0.0).r - 0.35) * lift : 0.0;
 VERTEX *= 1.0 + h + above;
}
void fragment() {
 vec3 v = normalize(at);
 vec3 w = normalize(v + 0.05 * vec3(sin(v.y * 19. + v.z * 7.), sin(v.z * 17. + v.x * 9.), sin(v.x * 21. + v.y * 11.)) + 0.02 * vec3(sin(v.z * 53.), sin(v.x * 47.), sin(v.y * 59.)));
 float best = 90., next = 90.; int who = -1;
 for (int i = 0; i < many; i++) {
  float d = acos(clamp(dot(w, normalize(spots[i].xyz)), -1., 1.));
  float score = spots[i].w > 3. ? 10. + d : (d < spots[i].w ? d : 50. + d);
  if (score < best) {
   if (who >= 0 && distance(tones[who].rgb, tones[i].rgb) > .01) next = best;
   best = score; who = i;
  } else if (who < 0 || distance(tones[who].rgb, tones[i].rgb) > .01) next = min(next, score);
 }
 if (who < 0 || best >= 50.) discard;
 // How far it is to the edge of this land: to a neighbour, or to ground nobody holds.
 float edge = spots[who].w > 3. ? 9. : spots[who].w - best;
 edge = min(edge, (next < 50. && (next < 9.) == (best < 9.)) ? (next - best) * .5 : 9.);
 float px = max(length(fwidth(v)), .0001);
 float line = 1. - smoothstep(1.4 * px, 2.8 * px, edge);
 float inner = exp(-edge / max(.07, 5. * px)) * .22;
 float small = smoothstep(.006, .06, px);
 float rim = pow(1. - abs(dot(NORMAL, VIEW)), 2.5);
 ALBEDO = mix(tones[who].rgb, vec3(1.), line * .25);
 // A clear line at the edge; inside it, only a faint wash, so the world shows through.
 ALPHA = clamp(max(line * .9, inner + mix(.03, .14, small) + rim * .35), 0., .9);
}"""
 for old in view.get_meta("clothes", []): if is_instance_valid(old): old.queue_free()
 var by = {}
 for s in seats:
  if not by.has(s[0]): by[s[0]] = []
  by[s[0]].append(s)
 var worn = []
 for place in by:
  if not view.nodes.has(place) or place == view.system.key: continue
  var spots = []
  var tones = []
  for s in by[place]:
   for e in holds(sim, place, s[1], by[place].size() > 1):
    if spots.size() >= 48: break
    spots.append(Vector4(e[0].x, e[0].y, e[0].z, e[1]))
    tones.append(s[2])
  var under = view.dress[place].ball if view.dress.has(place) else view.nodes[place]
  var sheet = MeshInstance3D.new()
  var ball = SphereMesh.new()
  # Exactly the size of the world, cut as finely, and lifted by its own ground: flush with its surface.
  var body_ = under.mesh if under is MeshInstance3D and under.mesh is SphereMesh else null
  ball.radius = body_.radius if body_ else view.size_of(place)
  ball.height = ball.radius * 2.0
  ball.radial_segments = body_.radial_segments if body_ else 96
  ball.rings = body_.rings if body_ else 48
  sheet.mesh = ball
  sheet.cast_shadow = 0
  var mat = ShaderMaterial.new()
  mat.shader = skin
  mat.render_priority = 2
  mat.set_shader_parameter("many", spots.size())
  var skin_ = view.dress[place].mat if view.dress.has(place) else null
  if skin_ is ShaderMaterial and skin_.get_shader_parameter("high") != null:
   mat.set_shader_parameter("high", skin_.get_shader_parameter("high"))
   mat.set_shader_parameter("lift", skin_.get_shader_parameter("lift") if skin_.get_shader_parameter("lift") != null else 0.0)
  while spots.size() < 48:
   spots.append(Vector4(0, 1, 0, 0))
   tones.append(Color.BLACK)
  mat.set_shader_parameter("spots", spots)
  mat.set_shader_parameter("tones", PackedColorArray(tones))
  sheet.material_override = mat
  under.add_child(sheet)
  worn.append(sheet)
  # The plate names the holders by their emblems, with the number of their towns, and is edged in their colours.
  var hues = []
  for s in by[place]:
   var n = sim.towns(s[1]).size() if s[1] is int and place == sim.system.bodies[2].name else (sim.outposts(sim.players[s[1]], place).size() if s[1] is int else 1)
   view.plates.sign_(place, "../civilizations/" + sim.CIVS[sim.players[s[1]].civ][6] if s[1] is int else "Star", s[2].lightened(0.2), maxi(1, n))
   hues.append(s[2])
  view.plates.rows[place].hues = hues
 view.set_meta("clothes", worn)

## Where on a world one people has its land: [direction, how far it reaches]. Whoever has no town there holds what is left.
static func holds(sim, place, who, shared):
 var out = []
 if who is int and place == sim.system.bodies[2].name:
  for c in sim.towns(who): out.append([sim.world.tiles[c.at].p, clampf(0.1 + 0.03 * sqrt(c.pop), 0.14, 0.4)])
  return out.slice(0, 16)
 if who is int:
  var f = sim.players[who]
  if sim.outposts(f, place):
   var all = sim.tile_spots(place)
   var wide = maxf(0.5, 2.6 * all[0].distance_to(all[1]) / 1.2) if all.size() < 900 else 0.5
   for t in sim.outposts(f, place): if t >= 0 and t < all.size(): out.append([all[t], minf(wide, 0.8)])
   if out: return out
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([place, who])
 # The people born there live all over it. A station or an outpost stands for the whole.
 for k in 5 if who is String and shared else 1: out.append([Vector3(rng.randfn(), rng.randfn() * 0.5, rng.randfn()).normalized(), 0.62 if who is String and shared else 4.0])
 return out

# ---- who holds what

## Every place on one of the maps that somebody holds and that you know of: [place, who, colour].
static func seats(sim, view, scale):
 var R = sim.Realms
 var F = sim.Starfolk
 var me = sim.p
 var out = []
 var seen = {}
 var put = func(place, who, col):
  if place == "" or not view.nodes.has(place) or seen.has([place, who]): return
  seen[[place, who]] = true
  out.append([place, who, Color(col)])
 for f in sim.players:
  var tone = sim.tone(f.id)
  var mine = f.id == me.id
  var home = not sim.towns(f.id).is_empty() and (mine or sim.met(me, f))
  var r = R.state(f) if f.has("realm") else {"claims": {}, "built": {}}
  var stars = f.get("stars", {})
  match scale:
   "planetary":
    var sys = view.system
    var known = func(k): return mine or k == sys.home_body() or me.space.probed.has(k) or me.stars.probed.has(sim.star_of(k))
    if sys.own:
     if home: put.call(sys.home_body(), f.id, tone)
     for k in f.space.get("sites", {}): if known.call(k): put.call(k, f.id, tone)
    elif stars.get("colonies", {}).has(sys.star.name): put.call(sys.home_body(), f.id, tone)
    # Territory comes from settling. Works and stations alone hold no land.
    for k in f.space.get("worlds", {}): if f.space.worlds[k].get("habitats", []) and view.nodes.has(k) and known.call(k): put.call(k, f.id, tone)
   "stellar":
    if home: put.call(sim.galaxy.systems[sim.galaxy.home].name, f.id, tone)
    for k in r.claims.keys() + stars.get("colonies", {}).keys(): if mine or me.stars.probed.has(k): put.call(k, f.id, tone)
   "galactic":
    if home: put.call("Home galaxy", f.id, tone)
    var charted = me.stars.get("charted", {})
    for k in stars.get("galaxies", {}).keys(): if mine or charted.has(k): put.call(k, f.id, tone)
    for k in r.claims.keys() + stars.get("colonies", {}).keys():
     var i = sim.galaxy.find(k)
     if i >= 0 and (mine or me.stars.probed.has(k)): put.call(sim.galaxy.systems[i].get("in", "Home galaxy"), f.id, tone)
 # Alien peoples and free ports. Corsairs hold no land, like the clans on the ground.
 for name in F.all(sim):
  var e = F.row(sim, name)
  if e.kind == "corsair" or not F.live(sim, name) or not F.known(sim, me, name): continue
  for k in e.stars + [e.seat]:
   var i = sim.galaxy.find(k)
   if scale == "galactic":
    var there = sim.galaxy.systems[i].get("in", "Home galaxy") if i >= 0 else k
    if there != "Home galaxy": put.call(there, name, e.color)
   elif scale == "stellar": put.call(k, name, e.color)
   elif k == view.system.key or not view.system.own and k == view.system.star.name: put.call(view.system.home_body(), name, e.color)
 if scale == "stellar" or scale == "planetary" and not view.system.own:
  for q in sim.galaxy.polities:
   if not q.has("home"): continue
   var k = sim.galaxy.systems[q.home].name
   if not me.stars.probed.has(k) or sim.players.any(func(f): return R.held(sim, f, k) and k != sim.galaxy.systems[sim.galaxy.home].name): continue
   if scale == "stellar": put.call(k, q.name, q.color)
   elif k == view.system.star.name: put.call(view.system.home_body(), q.name, q.color)
 return out

## The land on a world beyond home: {who: [tiles, colour, key, towns]}. Each town holds the country round it, and the people born
## there hold the green heartlands that nobody has taken from them.
static func lands(sim, planet, name):
 var out = {}
 var owner = {}
 var spread = func(at, far):
  var got = {at: 0}
  var line = [at]
  while line:
   var c = line.pop_front()
   if got[c] >= far: continue
   for j in planet.tiles[c].adj: if not got.has(j) and (not planet.tiles[j].water or got[c] == 0):
    got[j] = got[c] + 1
    line.append(j)
  return got
 var best = {}
 var give = func(who, col, at, far):
  if at < 0 or at >= planet.tiles.size(): return
  if not out.has(who): out[who] = [{}, Color(col), 0, []] + ([Arms.second(sim, who), Color(col)] if who is int and who < sim.players.size() else [])
  out[who][3].append(at)
  var got = spread.call(at, far)
  for j in got: if not best.has(j) or got[j] < best[j]:
   if owner.has(j): out[owner[j]][0].erase(j)
   owner[j] = who
   best[j] = got[j]
   out[who][0][j] = true
 for f in sim.players: for at in f.get("space", {}).get("worlds", {}).get(name, {}).get("habitats", []): give.call(f.id, sim.tone(f.id), int(at), 2)
 var q = sim.Aliens.of(sim, sim.star_of(name))
 var b = sim.sky_of(name).find(name)
 if q and b and b.get("living", false) and not sim.players.any(func(f): return sim.Realms.held(sim, f, sim.star_of(name))):
  var r = RandomNumberGenerator.new()
  r.seed = hash(name)
  var green = range(planet.tiles.size()).filter(func(i): return not planet.tiles[i].water and planet.tiles[i].kind in ["Plains", "Hills"] and not owner.has(i))
  for k in mini(5, green.size()): give.call(q.name, q.color, green[r.randi() % green.size()], 3)
 for who in out.keys():
  if out[who][0].is_empty(): out.erase(who)
  else: out[who][2] = hash(out[who][0].keys())
 return out
