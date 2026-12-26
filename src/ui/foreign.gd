extends RefCounted
## The audience with a people of another star. It is the one every ruler gives: who they are and how they feel along the
## foot of the picture, treaties, and what can be done about them.

## The scene of whoever speaks for them: they stand in their own country, coloured by the world they come from.
static func scene(app, name):
 var sim = app.sim
 var F = sim.Starfolk
 var e = F.row(sim, name)
 var sky = sim.sky(e.seat)
 var born = sky.bodies.filter(func(b): return b.get("living", false)) if sky else []
 var world = born[0].name if born else (sky.home_body() if sky and sky.bodies else e.seat)
 return app.Xeno.cast("%s of %s %d" % [e.leader, name, sim.world.world_seed], F.body(sim, name), ["greet", "Pleased", "Angry"].map(func(k): return says(sim, name, k)), sim.Aliens.wild(sim, world))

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
