extends RefCounted
## The two flights of the game, both through the galaxy of the title screen.
## `birth` opens it: darkness, a point of light, the burst, and everything rushing outward until the galaxy has come to rest
## exactly as the title shows it. `fly` begins a campaign: from that same view into the galaxy, past the home star, whose glare
## hides the one change of camera, and down to the planet.
const SPARK = 1.0     # the first point of light
const BURST = 1.7
const REST = 7.4      # the galaxy stands still and the title appears
const VOYAGE = 4.6    # seconds from the title's view to the home star
const DESCENT = 3.4   # and from there down to the ground
const FAR = 72.0      # how far off the title looks at the galaxy
const NEAR = 0.42
const PITCH = 0.42

var reel = 0.0
var frames = 0
var rung = false
var stage = ""
var sun = null
var home = Vector3.ZERO
var turn = 0.0
var share = 0.0
var landed = true

func begin(app):
 app.film.material.shader = preload("res://art/bang.gdshader")
 app.film.material.set_shader_parameter("time", 0.0)
 reel = 0.0
 stage = "birth"
 app.starmap.film = self
 share = app.title_line() / 405.0 - 1.0

## One frame of the opening. True once it is over.
func birth(app, delta):
 # Until the galaxy has been drawn a few times, unseen, the clock stands still, and it never jumps.
 frames += 1
 if frames > 4: reel += minf(delta, 0.05)
 if app.calm: return true
 if not rung and reel >= BURST - 0.9:
  rung = true
  app.sfx("bang")
 app.film.material.set_shader_parameter("time", reel)
 app.film.material.set_shader_parameter("heart", Vector2(0.5, 0.5 + 0.5 * share * settle()))
 return reel >= REST

## How far the young galaxy has come toward its place, from 0 to 1.
func settle():
 var u = clampf((reel - BURST) / (REST - BURST), 0.0, 1.0)
 return 1.0 - pow(1.0 - u, 3.2)

## The camera of the galaxy, while a flight has hold of it.
func frame(cam, _delta):
 var map = cam.get_parent()
 var d = FAR
 var mid = Vector3.ZERO
 var pitch = PITCH
 var yaw = map.yaw
 var lift = share
 if stage == "birth":
  var s = settle()
  d = FAR * pow(11.0, 1.0 - s)
  lift *= s
 elif stage == "voyage":
  var e = lerpf(reel, smoothstep(0.0, 1.0, reel), 0.75)
  d = FAR * pow(NEAR / FAR, e)
  var left = pow(d / FAR, 1.5)
  mid = home * (1.0 - left)
  yaw = turn + 0.9 * e
  pitch = lerpf(PITCH, 0.2, e)
  lift *= left
 cam.position = mid + Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)) * d
 cam.look_at(mid)
 if stage == "voyage":
  # Past the star, not into it.
  cam.position += cam.global_basis.x * 0.2 * smoothstep(0.7, 1.0, reel)
  # Within its plane the disc would be a line across the sky.
  thin(map, smoothstep(1.5, 16.0, d), smoothstep(0.8, 4.0, d))
 cam.v_offset = lift * d * tan(deg_to_rad(cam.fov / 2.0))
 cam.h_offset = 0.0

## The painted stars of the disc are far too large to fly through, so they give way to the real sky behind them.
func thin(map, part, disc = 1.0):
 for m in map.get_children():
  if m is MultiMeshInstance3D: m.material_override.albedo_color.a = part
  elif m is MeshInstance3D and m.material_override is ShaderMaterial: m.material_override.set_shader_parameter("part", disc)

## Lets go of the galaxy and leaves it as the title and the maps expect it.
func close(app):
 stage = ""
 landed = true
 var map = app.starmap
 map.film = null
 map.middle = Vector3.ZERO
 map.eased = map.distance
 thin(map, 1.0)
 if is_instance_valid(sun): sun.queue_free()
 sun = null

## A campaign begins. Without `voyage` the camera starts high above the planet.
func depart(app, voyage):
 var film = app.film
 film.material.shader = preload("res://art/voyage.gdshader")
 film.material.set_shader_parameter("glare", 0.0)
 film.visible = true
 landed = not voyage
 reel = 0.0
 if not voyage:
  words(app)
  app.sfx("voyage")
  return
 var map = app.starmap
 app.title_galaxy()
 app.skip.visible = true
 home = map.galaxy.systems[map.galaxy.home].pos / 1000.0
 turn = map.yaw
 share = app.title_line() / 405.0 - 1.0
 stage = "voyage"
 map.film = self
 sun = Node3D.new()
 sun.position = home
 map.add_child(sun)
 var gold = Color("ffe2a8")
 sun.add_child(map.ball(0.05, map.Suns.bright(gold), 32))
 sun.add_child(map.flare(0.24, Color(gold, 0.5)))
 app.sfx("voyage")

func words(app):
 app.clear_ui()
 var ui = app.ui
 for l in [ui.txt(app.hud, app.sim.label(app.sim.active), 270, 690, 900, 62, 44, ui.PALE, true, 1), ui.txt(app.hud, "D E S C E N T    /    " + app.sim.AGES[app.sim.p.age].to_upper(), 245, 752, 950, 37, 19, ui.TEXT, false, 1)]:
  # Legible over cloud and snow.
  l.add_theme_color_override("font_outline_color", Color(0.02, 0.05, 0.08, 0.75))
  l.add_theme_constant_override("outline_size", 12)

## One frame of the way down. Returns how much of it is done.
func fly(app):
 var film = app.film.material
 if not landed:
  # What was on the loading screen melts away over the galaxy.
  if app.hud.get_child_count(): app.hud.modulate.a = 1.0 - smoothstep(0.0, 0.8, app.clock)
  if app.clock > 0.8 and app.hud.get_child_count(): app.clear_ui()
  reel = clampf(app.clock / VOYAGE, 0.0, 1.0)
  film.set_shader_parameter("rush", smoothstep(0.15, 0.6, reel))
  film.set_shader_parameter("time", app.clock)
  film.set_shader_parameter("glare", pow(smoothstep(0.7, 1.0, reel), 2.4))
  var cam = app.starmap.cam
  if not cam.is_position_behind(home): film.set_shader_parameter("heart", cam.unproject_position(home) / Vector2(app.get_viewport().get_visible_rect().size))
  if reel < 1.0: return 0.0
  land(app)
  words(app)
  app.clock = 0.0
 var g = app.g
 var t = clampf(app.clock / DESCENT, 0.0, 1.0)
 var past = 1.0 - smoothstep(0.0, 0.36, t)
 film.set_shader_parameter("time", VOYAGE + app.clock)
 film.set_shader_parameter("rush", pow(1.0 - t, 3.0))
 film.set_shader_parameter("glare", past * past if stage == "past" else 0.0)
 # The star falls behind, over the left shoulder.
 film.set_shader_parameter("heart", Vector2(0.3 - 0.9 * smoothstep(0.0, 0.4, t), 0.5 - 0.3 * t))
 g.range_now = g.distance + (78.0 - g.distance) * pow(1.0 - t, 3.2)
 g.lon = g.focus_lon - 2.6 * pow(1.0 - t, 2.0)
 g.lat = lerpf(0.0, g.focus_lat, 1.0 - pow(1.0 - t, 2.0))
 app.hud.modulate.a = smoothstep(0.08, 0.25, t) * (1.0 - smoothstep(0.62, 1.0, t))
 return t

## From the galaxy to the planet, in the moment when the glare fills the view.
func land(app):
 if landed: return
 close(app)
 stage = "past"
 app.starmap.visible = false
 app.starmap.cam.v_offset = 0.0
 app.g.visible = true
 app.g.cam.current = true
 app.backplate.texture = load("res://art/firmament.jpg")
