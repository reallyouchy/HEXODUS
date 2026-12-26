extends RefCounted
## The audience with a people of another star. It is the one every ruler gives: who they are and how they feel along the
## foot of the picture, treaties, and what can be done about them.

## Whoever speaks for them, standing under their own sky.
static func stage(app, d, w, h, name):
 var sim = app.sim
 var e = sim.Starfolk.row(sim, name)
 var figure = sim.Aliens.figure(sim.Starfolk.body(sim, name))
 var hold = app.RealmUI.portrait(app.ui, d, 0, 0, w, h, figure)
 var vp = hold.get_child(0)
 var tone = Color(e.color)
 var sky = ShaderMaterial.new()
 sky.shader = preload("res://art/hall_sky.gdshader")
 sky.set_shader_parameter("tone", tone)
 for c in vp.get_children():
  if c is WorldEnvironment:
   c.environment.background_mode = Environment.BG_SKY
   c.environment.sky = Sky.new()
   c.environment.sky.sky_material = sky
   c.environment.sky.radiance_size = Sky.RADIANCE_SIZE_64
  elif c is Camera3D:
   c.fov = 34
   c.look_at_from_position(Vector3(0, 0.8, 3.3), Vector3(0, 0.2, 0))
 var rim = OmniLight3D.new()
 rim.light_color = tone
 rim.light_energy = 3.0
 rim.position = Vector3(-1.4, 1.3, -1.2)
 vp.add_child(rim)
 # The dais they stand on.
 var dais = MeshInstance3D.new()
 dais.mesh = CylinderMesh.new()
 dais.mesh.top_radius = 0.6
 dais.mesh.bottom_radius = 0.68
 dais.mesh.height = 0.1
 dais.mesh.radial_segments = 72
 dais.position.y = -0.05
 var stone = StandardMaterial3D.new()
 stone.albedo_color = tone.darkened(0.7)
 stone.metallic = 0.6
 stone.roughness = 0.35
 dais.material_override = stone
 vp.add_child(dais)
 var edge = MeshInstance3D.new()
 edge.mesh = TorusMesh.new()
 edge.mesh.inner_radius = 0.59
 edge.mesh.outer_radius = 0.605
 edge.mesh.rings = 72
 var glow = StandardMaterial3D.new()
 glow.albedo_color = tone
 glow.emission_enabled = true
 glow.emission = tone
 glow.emission_energy_multiplier = 1.6
 edge.material_override = glow
 vp.add_child(edge)

static func says(sim, name, which):
 var e = sim.Starfolk.row(sim, name)
 if e.kind == "empire": return sim.Starfolk.TEMPERS[e.temper][{"greet": 2, "Pleased": 3, "Angry": 4}[which]]
 var said = {"port": ["Dock where the lamps are green. Then we talk.", "There is always a berth for you here.", "Take your ship out of our light."], "corsair": ["You found us. Be brief about why.", "Good. My crews will sleep tonight, and so will yours.", "Run, then. We like it when they run."]}[e.kind]
 return said[{"greet": 0, "Pleased": 1, "Angry": 2}[which]]

static func draw(app, d, w, h, name):
 var sim = app.sim
 var ui = app.ui
 var F = sim.Starfolk
 var me = sim.p
 var id = app.partner
 var e = F.row(sim, name)
 var q = sim.galaxy.polity(name)
 var row = sim.ties.contacts(me).get(name, {"rel": 0, "treaties": [], "pending": []})
 var war = F.at_war(sim, me, name)
 var mood = F.TEMPERS[e.temper]
 var tie = "At war" if war else ("Allied" if "Alliance" in row.treaties else ("Trading" if "Trade pact" in row.treaties else "Peace"))
 ui.txt(d, "%s   ·   %s%s" % [mood[0], F.CARES[mood[1]], "   ·   " + sim.Shadows.report(sim, id) if sim.Shadows.watching(sim, me, id) else ""], 66, h - 304, 1200, 24, 15, ui.SEA)
 ui.txt(d, e.leader, 64, h - 282, 620, 46, 34, ui.PALE, true)
 ui.txt(d, "%s   ·   %s   ·   %s Age   ·   %s" % [name, tie, sim.AGES[sim.Aliens.age(sim, q)], e.seat], 66, h - 238, 760, 24, 15, ui.GOLD)
 var radio = sim.Aliens.radio(sim, q)
 var said = app.response if app.response else (says(sim, name, "Angry" if war or row.rel <= -30 else ("Pleased" if row.rel >= 30 else "greet")) if radio else "They look up at your light, and have no words for it.")
 ui.txt(d, "“" + said + "”", 66, h - 212, 860, 34, 19, ui.TEXT)
 var level = clampf((row.rel + 50.0) / 100.0, 0.0, 1.0)
 ui.txt(d, "Relations %+d" % row.rel, w - 384, h - 238, 320, 24, 14, ui.MUTED, false, 2)
 ui.meter(d, w - 264, h - 210, 200, level, Color("e07060").lerp(ui.SEA, level))
 if row.treaties: ui.txt(d, "   ·   ".join(row.treaties), w - 624, h - 202, 560, 24, 13, ui.SEA, false, 2)
 # Treaties, which take as long to answer as light takes to come and go.
 var x = 64
 var wait = sim.ties.reply_turns(sim, me, q)
 for k in sim.ties.PROPOSALS if not war else {}:
  var why = sim.ties.gate(sim, me, name, k)
  var done = k in row.treaties
  ui.btn(d, k, x, h - 166, 180, 44, app.negotiate.bind(k) if why == "" else Callable(), 3 if done else 0, why if why else "%s. An answer takes %d turns" % [sim.ties.PROPOSALS[k].tip, wait], 15)
  x += 188
 var acts = F.acts(sim, me, name)
 var each = minf(188.0, 1312.0 / maxi(1, acts.size()))
 x = 64
 for a in acts:
  ui.btn(d, a[1], x, h - 112, each - 8, 44, app.negotiate.bind(a[0]) if a[2] == "" else Callable(), 5 if a[0] == "Declare war" else 0, a[2] if a[2] else a[3], 15)
  x += each
