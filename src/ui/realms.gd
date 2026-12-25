extends RefCounted
## The screens of the three ages beyond the planet. They are laid out like a city's: the chosen place on the left with
## what it is and what stands there, the work it can take on at the right, the fleet in hand at the bottom, a small map
## in the corner and the same bar and menus along the top as on the ground.
const TABS = ["Build", "Projects", "Send", "Ships"]
const VIEWS = {"planetary": "solar", "stellar": "galaxy", "galactic": "cosmos"}

static func turns(n): return "%d turn%s" % [n, "" if n == 1 else "s"]

static func top(app, scale):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 app.top_bar()
 # From the ground to the web, one step after another.
 var ways = [["Planet", app.leave_solar, "", false], ["Solar system", app.open_solar, "" if sim.Projects.spacefaring(f) else "Complete the Moon landing", scale == "planetary" and app.orrery.system.own],
  ["Galaxy", app.open_galaxy, "" if R.open(sim, f, "stellar") else "Requires Interstellar Propulsion", scale == "stellar"],
  ["Cosmic web", app.open_cosmos, "" if R.open(sim, f, "galactic") else "Requires Black Hole Singularity or Space Navigation", scale == "galactic"]]
 var w = 122
 for j in 4: ui.btn(app.hud, ways[j][0], 560 + j * (w + 4), 61, w, 34, ways[j][1] if not ways[j][2] and not ways[j][3] else Callable(), 3 if ways[j][3] else 0, ways[j][2], 14)
 # What the realms run on.
 var gain = R.income(sim, f)
 var cells = [["Energy", "Power", "%d" % R.purse(f, "Energy"), "%+d" % gain.Energy, "Energy moves fleets between worlds and raises the works there"]]
 cells.append(["Helium-3", "res/Helium-3", str(f.stock.get("Helium-3", 0)), "", "Fuel. One lets a crossing leave without waiting for a launch window, three bombard a city, and fusion plants burn it"])
 if R.open(sim, f, "stellar") or f.stock.get("Antimatter", 0): cells.append(["Antimatter", "res/Antimatter", str(f.stock.get("Antimatter", 0)), "%+.1f" % gain.Antimatter, "Moves fleets between stars, claims systems, feeds reactors and arms the heaviest bombardment"])
 if R.open(sim, f, "galactic"): cells.append(["Dark energy", "Star", "%d" % R.purse(f, "Dark energy"), "%+d" % gain["Dark energy"], "Flows home along open filaments"])
 cells.append(["Components", "Workshop", str(f.stock.get("Components", 0)), "", "Made in spaceports, orbital shipyards and by the space elevator"])
 var bar = ui.panel(app.hud, 720 - cells.size() * 61, 101, cells.size() * 122, 32, ui.INK, ui.LINE, 4)
 for j in cells.size():
  var c = cells[j]
  var b = ui.btn(bar, "", j * 122 + 2, 2, 118, 28, func(): pass, 2, c[0] + "\n" + c[4])
  ui.icon(b, c[1], 8, 5, 18)
  ui.txt(b, c[2], 32, 2, 42, 24, 15, ui.PALE)
  ui.txt(b, c[3], 68, 3, 44, 22, 12, ui.SEA, false, 2)
 ui.btn(app.hud, "End turn", 1186, 722, 236, 70, app.space_turn, 1, "Space or Enter", 24, true)
 corner(app)
 fleet(app, scale)

## The small map, where the planet's own small map stands.
static func corner(app):
 var ui = app.ui
 var shut = app.mini_shut
 var m = ui.panel(app.hud, 18, 628 if not shut else 754, 256, 164 if not shut else 38, ui.INK, ui.LINE)
 ui.txt(m, {"solar": "Star system", "galaxy": "Galaxy", "cosmos": "Cosmic web"}.get(app.mode, ""), 14, 5, 150, 28, 16, ui.TEXT)
 ui.glyph(m, "Target", 164, 2, 39, 32, app.space_home, "Go to your home", 2, 20)
 ui.glyph(m, "Atlas", 209, 2, 39, 32, func(): app.mini_shut = not app.mini_shut; app.rebuild(), "Collapse or expand the small map", 2, 21)
 if shut: return
 var map = ui.put(m, preload("res://src/spacemap.gd").new(), 10, 38, 236, 118, true)
 map.app = app
 map.clip_contents = true

## The left side: the place itself, the realm as a whole, or the neighbours.
static func left(app, scale, place, heading, under, facts):
 var ui = app.ui
 var sim = app.sim
 var tall = (746 if app.mini_shut else 620) - 116
 var d = ui.panel(app.hud, 18, 116, 330, tall, ui.INK, ui.LINE, 4)
 var pages = ["Place", "Realm"] + (["Contacts"] if scale == "stellar" else [])
 app.realm_left = mini(app.realm_left, pages.size() - 1)
 var w = 306 / pages.size()
 for j in pages.size(): ui.btn(d, pages[j], 12 + j * w, 8, w - 4, 30, func(): app.realm_left = j; app.rebuild(), 3 if app.realm_left == j else 0, "", 14)
 match app.realm_left:
  0: spot(app, d, scale, place, heading, under, facts, tall)
  1: realm(app, d, scale, tall)
  2: contacts(app, d, tall)

static func spot(app, d, scale, place, heading, under, facts, tall):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 ui.block(d, 1, 44, 328, 62, Color("2f9a955c"))
 ui.fit(ui.txt(d, heading, 16, 46, 298, 32, 22, ui.PALE, true), 296)
 ui.fit(ui.txt(d, under, 16, 78, 298, 22, 14, ui.MUTED), 296)
 var a = ui.scroll(d, 8, 110, 318, tall - 118, 10)
 var y = 4
 var q = sim.Aliens.of(sim, place if scale == "stellar" else sim.star_of(place)) if scale != "galactic" else null
 var seen = q and (sim.p.stars.probed.has(sim.galaxy.systems[q.home].name) or sim.ties.contacts(sim.p).has(q.name))
 if seen and (scale == "stellar" or sim.sky_of(place).find(place) and sim.sky_of(place).find(place).get("living", false)):
  portrait(ui, a, 8, y, 110, 130, sim.Aliens.figure(sim.Aliens.species(sim, q)))
  var sp = sim.Aliens.species(sim, q)
  ui.fit(ui.txt(a, q.name, 126, y, 170, 26, 17, Color(q.color), true), 168)
  ui.txt(a, "%s Age\n%s\nStrength %d" % [sim.AGES[sim.Aliens.age(sim, q)], sim.Aliens.TRAITS[sp.base].capitalize().left(1) + sim.Aliens.TRAITS[sp.base].substr(1), R.garrison(sim, sim.p, q)], 126, y + 26, 170, 100, 13, ui.TEXT, false, 0, true)
  y += 138
 for w in facts:
  var h = 21 * ceili(w.length() / 41.0) + 3
  ui.txt(a, w, 8, y, 288, h, 14, ui.TEXT, false, 0, true)
  y += h
 var works = []
 for f in sim.players:
  if f.id != sim.p.id and not f.has("realm"): continue
  for k in R.stands(f, place): works.append([k, f])
 if works:
  ui.txt(a, "WHAT STANDS HERE", 8, y + 6, 288, 22, 13, ui.GOLD)
  y += 32
  for e in works:
   var b = ui.btn(a, "", 4, y, 292, 34, func(): pass, 2, R.STRUCTURES[e[0]][6])
   ui.icon(b, sim.Emblems.of(R.STRUCTURES[e[0]][7]), 6, 5, 24, Color(sim.CIVS[e[1].civ][7]))
   ui.fit(ui.txt(b, e[0], 38, 5, 150, 24, 15, ui.PALE), 150)
   ui.txt(b, "" if e[1].id == sim.p.id else sim.label(e[1].id), 186, 6, 100, 22, 12, Color("ff8a70") if e[1].id in sim.p.war else ui.MUTED, false, 2)
   y += 37
 var ships = []
 for f in sim.players: if f.has("realm"): for s in R.fleet_at(f, scale, place): ships.append([s, f])
 if ships:
  ui.txt(a, "FLEETS HERE", 8, y + 6, 288, 22, 13, ui.GOLD)
  y += 32
  for e in ships:
   var s = e[0]
   var mine = e[1].id == sim.p.id
   var b = ui.btn(a, "", 4, y, 292, 38, func(): if mine: app.pick_fleet(s.unit.uid), 3 if mine and app.fleet_sel == s.unit.uid else 0, "Take this fleet in hand" if mine else "Belongs to " + sim.label(e[1].id))
   ui.icon(b, sim.Emblems.of(sim.title(s.unit.kind)), 6, 7, 24, Color(sim.CIVS[e[1].civ][7]))
   ui.fit(ui.txt(b, sim.unit_name(s.unit), 38, 3, 160, 22, 14, ui.PALE), 160)
   ui.txt(b, "%d HP" % s.unit.hp, 206, 4, 78, 22, 12, Color("ff8a70") if e[1].id in sim.p.war else ui.MUTED, false, 2)
   ui.meter(b, 38, 28, 244, s.unit.hp * 0.01, Color("93c487"))
   y += 42
 a.custom_minimum_size.y = y + 10

## A small stage with one figure on it, turning slowly.
static func portrait(ui, parent, x, y, w, h, figure):
 var hold = ui.put(parent, SubViewportContainer.new(), x, y, w, h)
 hold.stretch = true
 var vp = SubViewport.new()
 vp.own_world_3d = true
 vp.msaa_3d = Viewport.MSAA_4X
 vp.size = Vector2i(w, h)
 hold.add_child(vp)
 for l in [[Vector3(-0.6, 0.6, 0), "fff0d8", 1.4], [Vector3(-0.4, -2.4, 0), "8fb4ff", 0.9]]:
  var sun = DirectionalLight3D.new()
  vp.add_child(sun)
  sun.rotation = l[0]
  sun.light_color = Color(l[1])
  sun.light_energy = l[2]
 var world = WorldEnvironment.new()
 world.environment = Environment.new()
 world.environment.background_mode = Environment.BG_COLOR
 world.environment.background_color = Color("16202e")
 world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 world.environment.ambient_light_color = Color("c8d2e4")
 world.environment.ambient_light_energy = 0.45
 vp.add_child(world)
 vp.add_child(figure)
 figure.rotation.y = -0.4
 var tw = figure.create_tween().set_loops()
 tw.tween_property(figure, "rotation:y", 0.5, 3.5).set_trans(Tween.TRANS_SINE)
 tw.tween_property(figure, "rotation:y", -0.4, 3.5).set_trans(Tween.TRANS_SINE)
 var cam = Camera3D.new()
 vp.add_child(cam)
 cam.fov = 30
 cam.position = Vector3(0, 0.62, 2.35)
 cam.look_at_from_position(cam.position, Vector3(0, 0.5, 0))

static func realm(app, d, scale, tall):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var r = R.state(f)
 var a = ui.scroll(d, 4, 44, 322, tall - 52, 10)
 var at = [4]
 var say = func(words, col = ui.TEXT, h = 24, size = 14):
  ui.txt(a, words, 10, at[0], 290, h, size, col, false, 0, true)
  at[0] += h
 var alarms = []
 if scale == "planetary" and sim.turn - r.storm < 3: alarms.append("Solar storm: no energy for %s" % turns(3 - sim.turn + r.storm))
 if scale == "stellar": for k in r.raid: alarms.append("Raiders hold %s   ·   strength %d" % [k, r.raid[k]])
 if scale == "galactic" and r.hush: alarms.append("The Hush holds %d of %d clusters" % [r.hush.size(), sim.cosmos.nodes.size()])
 for e in alarms:
  ui.btn(a, e, 8, at[0], 292, 32, func():
   if scale == "stellar": for k in r.raid: if k in e: app.pick_place(k), 5, "Send a fleet there or raise a bastion" if scale == "stellar" else "", 13)
  at[0] += 38
 say.call(R.SCALES[scale][0] + ". " + R.SCALES[scale][3], ui.SEA, 44, 13)
 say.call("WHAT IT YIELDS", ui.GOLD, 24, 13)
 match scale:
  "planetary": say.call("%d works   ·   %d worlds surveyed   ·   %+d energy a turn" % [r.built.values().reduce(func(s, e): return s + e.size(), 0), f.space.probed.size(), R.income(sim, f).Energy], ui.TEXT, 40)
  "stellar": say.call("%d systems claimed   ·   the next costs %d antimatter   ·   %+.1f a turn" % [r.claims.size(), R.claim_cost(f), R.income(sim, f).Antimatter], ui.TEXT, 40)
  "galactic": say.call("%d of %d clusters joined to home by open filaments   ·   %+d dark energy a turn" % [R.network(sim, f).size(), sim.cosmos.nodes.size(), R.income(sim, f)["Dark energy"]], ui.TEXT, 40)
 say.call("At home:  +%d food,  +%d production,  +%d science" % [R.yields(sim, f, "food"), R.yields(sim, f, "prod"), R.yields(sim, f, "sch")], ui.SEA, 24, 13)
 var far = sim.Aliens.exotics(sim, f)
 if far: say.call("Goods from other worlds: %s. Each brings 2 gold a turn and a little happiness to every city" % ", ".join(far), ui.SEA, 20 + 18 * ceili(far.size() / 2.0), 13)
 at[0] += 6
 say.call("UNDER WAY", ui.GOLD, 24, 13)
 var jobs = []
 for w in r.work: if R.PROJECTS[w.kind][0] == scale: jobs.append([w.kind, w.place, w.get("since", w.due - R.PROJECTS[w.kind][5]), w.due])
 for j in r.get("yard", []): if (R.STRUCTURES[j.kind][0] if R.STRUCTURES.has(j.kind) else "planetary") == scale: jobs.append([j.kind, j.place, j.since, j.due])
 if scale == "planetary": for m in f.space.missions: jobs.append([m.kind, m.target, m.launched, m.arrive])
 if scale == "stellar": for v in f.stars.get("voyages", []): jobs.append([v.get("kind", "Voyage"), v.target, v.get("launched", sim.turn), v.get("arrive", sim.turn + 1)])
 if scale == "galactic": for e in f.stars.get("expeditions", []): jobs.append(["Expedition", e.target, e.get("launched", sim.turn), e.get("arrive", sim.turn + 1)])
 if not jobs: say.call("Nothing. Choose a place and give it work on the right.", ui.MUTED, 24, 13)
 for j in jobs:
  var b = ui.btn(a, "", 6, at[0], 294, 42, app.pick_place.bind(j[1]), 0, "Look at " + j[1])
  ui.icon(b, sim.Emblems.of(R.STRUCTURES[j[0]][7] if R.STRUCTURES.has(j[0]) else sim.title(j[0])), 8, 7, 26)
  ui.fit(ui.txt(b, "%s   ·   %s" % [j[0], j[1]], 42, 1, 176, 24, 14, ui.PALE), 176)
  ui.txt(b, turns(maxi(1, j[3] - sim.turn)), 212, 1, 76, 24, 13, ui.SEA, false, 2)
  ui.meter(b, 42, 30, 244, float(sim.turn - j[2]) / maxf(1.0, j[3] - j[2]), ui.GOLD)
  at[0] += 47
 at[0] += 6
 if scale == "galactic":
  say.call("HOW IT WORKS", ui.GOLD, 24, 13)
  say.call("Chart galaxies, then raise filament gates. A gate opens its cluster and the filaments leading from it. Charted galaxies joined to home send dark energy. The Hush closes clusters one by one: beacons hold it off, the Lantern drives it back and the Rekindling ends it.", ui.TEXT, 150, 14)
 else:
  say.call("YOUR FLEETS", ui.GOLD, 24, 13)
  var ships = r.fleet.filter(func(s): return s.scale == scale)
  if not ships: say.call("Select any unit on the planet and choose Send to orbit, or build ships at an orbital shipyard." if scale == "planetary" else "Fleets around any of your worlds can leave for the stars.", ui.MUTED, 44, 13)
  for s in ships:
   var b = ui.btn(a, "", 6, at[0], 294, 45, app.pick_fleet.bind(s.unit.uid), 3 if app.fleet_sel == s.unit.uid else 0, "Take this fleet in hand")
   ui.icon(b, sim.Emblems.of(sim.title(s.unit.kind)), 8, 8, 28)
   ui.fit(ui.txt(b, sim.unit_name(s.unit), 44, 2, 170, 22, 14, ui.PALE), 170)
   ui.txt(b, ("To %s   ·   %s" % [s.to, turns(maxi(1, s.due - sim.turn))]) if s.to else "At " + s.at, 44, 22, 240, 20, 12, ui.SEA if s.to else ui.MUTED)
   ui.txt(b, "%d HP" % s.unit.hp, 212, 2, 74, 22, 12, ui.MUTED, false, 2)
   at[0] += 49
 a.custom_minimum_size.y = at[0] + 8

## Interstellar neighbours: who they are, relations, treaties and messages in flight at light speed.
static func contacts(app, d, tall):
 var ui = app.ui
 var sim = app.sim
 var c = sim.ties.contacts(sim.p)
 if c.is_empty(): return ui.txt(d, "Survey systems with warp probes to meet whoever lives among the stars." if sim.galaxy.polities else "This campaign has no other life among the stars.", 14, 56, 302, 60, 15, ui.MUTED, false, 0, true)
 var a = ui.scroll(d, 10, 48, 314, tall - 56, 10)
 var y = 0
 for name in c:
  a.custom_minimum_size.y = y + 230
  var row = c[name]
  var q = sim.galaxy.polity(name)
  if q: portrait(ui, a, 2, y, 84, 96, sim.Aliens.figure(sim.Aliens.species(sim, q)))
  var x = 94 if q else 6
  ui.fit(ui.txt(a, name, x, y, 296 - x, 26, 17, Color(q.color) if q else ui.GOLD, true), 294 - x)
  ui.txt(a, "Relations %+d%s\n%s\nReplies take %s" % [row.rel, "   ·   %s Age" % sim.AGES[sim.Aliens.age(sim, q)] if q else "", ", ".join(row.treaties) if row.treaties else "No treaties", turns(sim.ties.reply_turns(sim, sim.p, q) if q else 2)], x, y + 26, 296 - x, 70, 13, ui.TEXT, false, 0, true)
  if q: ui.btn(a, "Go to " + sim.galaxy.systems[q.home].name, 4, y + 102, 287, 30, app.pick_place.bind(sim.galaxy.systems[q.home].name), 0, "", 13)
  var k = 0
  for kind in sim.ties.PROPOSALS:
   if kind in row.treaties or (kind == "Greetings" and row.rel > q.temper if q else false): continue
   if q and not sim.Aliens.radio(sim, q) and kind not in ["Greetings", "Trade compact"]: continue
   var waiting = row.pending.any(func(e): return e.kind == kind)
   ui.btn(a, kind + ("  ·  sent" if waiting else ""), 4 + (k % 2) * 146, y + 138 + int(k / 2) * 38, 141, 32, app.send_proposal.bind(name, kind) if not waiting else Callable(), 0, sim.ties.PROPOSALS[kind].tip, 13)
   k += 1
   if k >= 4: break
  y += 146 + 38 * ceili(k / 2.0)

const INFO = {"Star": "Everything here lives by its light. Collectors turn it into energy.", "Terrestrial": "Rocky world. Surface sites can host outposts and later colonies.", "Gas giant": "Hydrogen giant. Fuel can be skimmed from its atmosphere.", "Ice giant": "Cold giant of water and methane ices.", "Dwarf": "Small icy world at the edge of the system.",
 "Belt": "Thousands of metal and stone fragments. Rich ground for foundries.", "Comet": "An icy wanderer on a long ellipse.", "Moon": "Natural satellite. Low gravity makes it a stepping stone.", "Home": "Your world. Stations and fleets circle it.",
 "Black hole": "A collapsed star. Its spin can be tapped, and its pull bends every lane nearby.", "Nebula": "A cloud of gas and dust where stars are born.", "Neutron star": "The dense ember of an exploded star, ticking like a clock.", "Star cluster": "Hundreds of young stars packed close together.", "Binary": "Two stars orbit one another."}

## The right side: everything this place can be asked to do.
static func right(app, scale, place, missions):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var kind = R.kind(sim, scale, place)
 var d = ui.panel(app.hud, 1092, 72, 330, 640, ui.INK, ui.LINE, 4)
 var tabs = TABS if scale == "planetary" else TABS.slice(0, 3)
 app.realm_tab = mini(app.realm_tab, tabs.size() - 1)
 var w = 314 / tabs.size()
 for j in tabs.size(): ui.btn(d, tabs[j], 8 + j * w, 8, w - 4, 34, func(): app.realm_tab = j; app.rebuild(), 3 if app.realm_tab == j else 0, ["Works that stay here", "Undertakings that bring something home", "Missions and voyages to this place", "Fleets built at an orbital shipyard"][j], 13)
 var a = ui.scroll(d, 8, 50, 318, 582, 10)
 var y = 0
 match app.realm_tab:
  0, 1:
   var build = app.realm_tab == 0
   var list = R.STRUCTURES if build else R.PROJECTS
   var here = []
   for k in list:
    if list[k][0] != scale or kind not in list[k][4] or build and k in R.stands(f, place): continue
    here.append([k, R.build_check(sim, f, k, place) if build else R.project_check(sim, f, k, place)])
   # What can be done now stands first.
   here.sort_custom(func(m, n): return (m[1] == "") and (n[1] != ""))
   for e in here:
    var k = e[0]
    var r = list[k]
    var price = "%d components" % r[2] + ("   ·   %d %s" % [r[3], R.money(scale).to_lower()] if r[3] else "") + "   ·   " + turns(R.term(k) if build else r[5])
    y = row(app, a, y, k, sim.Emblems.of(r[7]) if build else sim.Emblems.of(k), price + "\n" + (r[6] if build else r[7]), e[1], (app.realm_build if build else app.realm_begin).bind(k))
   if y == 0:
    ui.txt(a, "Nothing %s can be %s here. Other places offer more:" % ["more" if build and R.stands(f, place) else "at all", "built" if build else "begun"], 8, 4, 288, 44, 14, ui.MUTED, false, 0, true)
    y = 50
    for k in list: if list[k][0] == scale:
     ui.txt(a, "%s   ·   %s" % [k, ", ".join(list[k][4]).to_lower()], 8, y, 288, 38, 13, ui.TEXT, false, 0, true)
     y += 40
  2:
   for m in missions: y = row(app, a, y, m[0], m[1], m[2], m[3], m[4])
   if not missions: y = 60; ui.txt(a, "Nothing can be sent here.", 8, 4, 288, 44, 14, ui.MUTED)
  3:
   if "Orbital shipyard" not in R.stands(f, place):
    ui.txt(a, "Ships are built where an orbital shipyard stands. One can be raised over your home world or any moon you have surveyed.", 8, 4, 288, 70, 14, ui.MUTED, false, 0, true)
    y = 76
   for k in R.ships(sim, f):
    var u = sim.UNITS[k]
    y = row(app, a, y, sim.title(k), sim.Emblems.of(sim.title(k)), "%d components   ·   %s\nStrength %d   ·   speed %d" % [R.hull(sim, k), turns(R.term(k)), u[2], u[4]], R.ship_check(sim, f, k, place), app.realm_ship.bind(k))
 a.custom_minimum_size.y = y + 10

## One thing to do: icon, name, price or reason, and a button over all of it.
static func row(app, a, y, name, sign, words, why, act):
 var ui = app.ui
 # A long account gets the room it needs.
 var tall = 0
 for part in words.split("\n"): tall += 17 * ceili(part.length() / 40.0)
 var h = maxi(66, 32 + tall + (18 if why else 0))
 var b = ui.btn(a, "", 2, y, 298, h, act if why == "" else Callable(), 0, words + ("\n" + why if why else ""))
 ui.icon(b, sign, 10, 20, 36, ui.GOLD if why == "" else ui.MUTED)
 ui.fit(ui.txt(b, name, 56, 2, 236, 24, 16, ui.PALE if why == "" else ui.MUTED), 234)
 ui.txt(b, words, 56, 25, 236, tall, 12, ui.TEXT, false, 0, true)
 if why: ui.fit(ui.txt(b, why, 56, h - 23, 236, 20, 12, Color("ecac78")), 234)
 return y + h + 5

## The fleet in hand, in the same box at the bottom as any unit on the ground.
static func fleet(app, scale):
 var s = app.fleet_now()
 if s == null or s.scale != scale: return
 var sim = app.sim
 var ui = app.ui
 var R = sim.Realms
 var f = sim.p
 var acts = []
 var goal = app.place_now()
 var why = R.send_check(sim, f, s, goal)
 var words = "Right-click a place to send this fleet there, or choose a place and press the arrow."
 if app.fleet_aim: words = "Click the place this fleet should go to."
 if s.to: words = "Bound for %s   ·   %s left" % [s.to, turns(maxi(1, s.due - sim.turn))]
 elif why == "": words = "%s   ·   %s   ·   %d %s%s" % [goal, turns(R.trip(sim, f, s, goal)), R.fare(s), R.money(scale).to_lower(), "   ·   burns 1 helium-3" if scale == "planetary" and f.stock.get("Helium-3", 0) >= 1 else ""]
 acts.append(["Next", "Send to " + goal if why == "" else "Send somewhere", app.fleet_send if why == "" else (app.fleet_aiming if not s.to else Callable()), 3 if app.fleet_aim else 1, words if why == "" else (why if s.to else "Then click a place on the map")])
 var no = R.strike_check(sim, f, s)
 var them = R.foes(sim, f, s)
 acts.append(["Bomb", "Attack", app.fleet_strike if no == "" else Callable(), 5 if no == "" else 0, no if no else ("Fight the fleet of " + sim.label(them[0].who) if them and them[0].has("fleet") else ("Destroy the works of " + sim.label(them[0].who) if them else "Assault the people who live here. They will not forgive it"))])
 if scale == "planetary":
  var below = R.marks(sim, f, s)
  if below:
   app.bomb_pick = mini(app.bomb_pick, below.size() - 1)
   var c = below[app.bomb_pick]
   no = R.bombard_check(sim, f, s, c)
   var e = R.fuel(f)
   ui.choose(app.hud, 873, 612, 211, 34, below.map(func(q): return q.name), app.bomb_pick, func(i): app.bomb_pick = i; app.rebuild(), "The city to fire on")
   acts.append(["Target", "Bombard " + c.name, app.fleet_bombard.bind(c) if no == "" else Callable(), 5 if no == "" else 0, no if no else "Fires on the city below%s. A battery or planetary defense blunts it and fires back." % (" for %d %s" % [e[1], e[0].to_lower()] if e[1] else "")])
  no = R.land_check(sim, f, s)
  acts.append(["Home", "Return to the planet", app.fleet_land if no == "" else Callable(), 0, no if no else "Lands beside one of your cities."])
  no = "Requires Interstellar Propulsion" if not R.open(sim, f, "stellar") else ("Only spacecraft can cross between stars" if sim.UNITS[s.unit.kind][7] != "Space" else ("Still under way" if s.to else ""))
  acts.append(["Space", "Leave for the stars", app.fleet_shift if no == "" else Callable(), 0, no if no else "Rises out of this system and joins your fleets in the galaxy."])
 else:
  no = "Still under way" if s.to else ("No worlds here to circle" if sim.sky(s.at).bodies.is_empty() else "")
  acts.append(["Space", "Enter the star system", app.fleet_shift if no == "" else Callable(), 0, no if no else "Goes in among the worlds of " + s.at])
 acts.append(["Pin", "Go to it", func(): app.pick_place(s.at), 0, "Centers the map on this fleet."])
 var d = ui.panel(app.hud, 356, 652, 728, 140, ui.INK, ui.LINE, 6)
 d.name = "FleetCommands"
 ui.block(d, 1, 1, 260, 138, Color("2f9a955c"))
 ui.block(d, 260, 12, 1, 116, ui.LINE)
 ui.icon(d, sim.Emblems.of(sim.title(s.unit.kind)), 15, 13, 31)
 ui.fit(ui.txt(d, sim.unit_name(s.unit), 56, 8, 194, 36, 18, ui.PALE, true), 192)
 ui.txt(d, "HP  %d" % s.unit.hp, 16, 48, 85, 23, 15, ui.TEXT)
 ui.txt(d, "Under way" if s.to else ("Acted" if s.get("spent", -1) == sim.turn else "Ready"), 85, 48, 157, 23, 14, ui.SEA, false, 2)
 ui.meter(d, 16, 76, 226, s.unit.hp * 0.01, Color("93c487"))
 ui.txt(d, "Strength  %d" % R.might(sim, f, s), 16, 88, 136, 25, 15)
 ui.txt(d, "Speed  %d" % R.speed(sim, s), 141, 88, 101, 25, 15, ui.TEXT, false, 2)
 if s.to: ui.meter(d, 16, 120, 226, float(sim.turn - s.since) / maxf(1.0, s.due - s.since), ui.GOLD)
 ui.glyph(d, "Close", 687, 7, 33, 31, app.pick_fleet.bind(-1), "Deselect", 2, 16)
 ui.fit(ui.txt(d, words, 276, 7, 404, 30, 14, ui.MUTED), 404)
 var info = ui.panel(app.hud, 356, 552, 330, 92, ui.INK, ui.GOLD, 4, false)
 info.visible = false
 var name = ui.txt(info, "", 14, 7, 302, 25, 17, ui.PALE, true)
 var text = ui.txt(info, "", 14, 33, 302, 54, 14, ui.TEXT, false, 0, true)
 text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
 for k in acts.size():
  var a = acts[k]
  var x = 276 + 74 * k
  var b = ui.glyph(d, a[0], x, 48, 66, 66, a[2], "", a[3] if a[2].is_valid() or a[3] != 1 else 0, 34)
  if b.disabled: b.modulate.a = 0.48
  b.mouse_entered.connect(func():
   name.text = a[1]
   text.text = a[4]
   info.position.x = clampf(356 + x + 33 - 165.0, 356.0, 754.0)
   info.visible = true)
  b.mouse_exited.connect(func(): info.visible = false)

# ---- the three maps

static func solar(app):
 var sim = app.sim
 var sys = app.orrery.system
 top(app, "planetary")
 var place = app.body_sel
 if place != sys.key and sys.find(place) == null: return
 var kind = sim.Realms.kind(sim, "planetary", place)
 var f = sim.p
 var b = sys.find(place) if place != sys.key else {}
 var host = sys.parent_of(place) if place != sys.key else null
 var facts = [INFO.get(kind, "")]
 if b.get("living", false):
  facts = ["A living world. Its seas, plants and beasts are like nothing at home."]
  var goods = sim.Aliens.goods(sim, sys.star.name)
  if goods: facts.append("Goods: " + ", ".join(goods.map(func(g): return "%s (like %s)" % [g.name, g.like.to_lower()])))
  if goods: facts.append("Country: " + ", ".join(goods.map(func(g): return g.biome)))
 if b.has("period"): facts.append("Year: %.1f turns" % b.period)
 if kind not in ["Home", "Star"]:
  var plan = sys.transfer(place, sim.turn)
  facts.append("Transfer: %s" % turns(plan[0]) + ("   ·   window opens in %d" % plan[1] if plan[1] else "   ·   window open"))
 if f.space.probed.has(place): facts.append("Surveyed")
 if f.space.sites.has(place): facts.append("Site: " + f.space.sites[place])
 var missions = []
 if (f.space.probed.has(place) or b.get("living", false)) and kind in ["Terrestrial", "Moon", "Dwarf"]: missions.append(["View the surface", "Atlas", "Look around, raise habitats and terraform", "", app.open_surface.bind(place)])
 for k in sys.MISSIONS:
  var m = sys.MISSIONS[k]
  if kind not in m[3]: continue
  missions.append([k, sim.Emblems.of({"Probe": "Satellite", "Mining station": "Mine", "Colony": "Settler", "Outpost": "Lunar port"}.get(k, "Orbital station")), "%d component%s   ·   %s" % [m[1], "" if m[1] == 1 else "s", m[2]], sim.mission_check(k, place), app.send_mission.bind(k)])
 var under = {"Home": "Terrestrial", "Star": "Class %s star" % sys.star["class"]}.get(kind, kind) + ("   ·   moon of " + host.name if host else ("   ·   %.2f AU" % b.a if b.has("a") else ""))
 left(app, "planetary", place, "Home world" if kind == "Home" else (sys.star.name if place == sys.key else place), under, facts)
 right(app, "planetary", place, missions)

static func galaxy(app):
 var sim = app.sim
 var gx = sim.galaxy
 var f = sim.p
 var st = f.stars
 top(app, "stellar")
 var i = gx.find(app.star_sel)
 if i < 0: return
 var sys = gx.systems[i]
 var seen = st.probed.has(sys.name) or i == gx.home
 var facts = [INFO[sys.kind]] if INFO.has(sys.kind) and sys.kind != "Star" else []
 if i != gx.home: facts.append("%d light years from home   ·   messages take %s" % [int(gx.distance(i)), turns(gx.voyage(i, "Warp probe")[1])])
 facts.append(("%d worlds, %d living" % [sys.worlds, sys.habitable]) if seen else "Nobody has looked at it yet")
 if seen and i != gx.home:
  var goods = sim.Aliens.goods(sim, sys.name)
  if goods: facts.append("Goods: " + ", ".join(goods.map(func(g): return g.name)))
 if st.colonies.has(sys.name):
  var cs = sim.colony_state(f, sys.name)
  facts.append("Colony, %s old%s" % [turns(cs.age), "   ·   autonomous: its culture has drifted from home" if cs.autonomous else ""])
 var q = gx.polity_of(i)
 if q: facts.append(("Sphere of the " + q.name) if sim.ties.contacts(f).has(q.name) else "Inside a foreign sphere, not yet contacted")
 if sim.Realms.state(f).claims.has(sys.name): facts.append("Claimed by your people")
 var missions = []
 missions.append(["Enter the star system", "Space", "See its worlds, build there and send missions", "" if seen and sim.sky(sys.name).bodies else ("Survey it first" if not seen else "No worlds circle it"), app.enter_system.bind(sys.name)])
 if i != gx.home:
  missions.append(["Claim this system", "Pin", "%d antimatter   ·   +0.5 antimatter a turn and room to build" % sim.Realms.claim_cost(f), sim.Realms.claim_check(sim, f, sys.name), app.claim_system])
  for k in gx.VOYAGES:
   var v = gx.VOYAGES[k]
   missions.append([k, sim.Emblems.of({"Warp probe": "Satellite", "Generation ship": "Star ark"}.get(k, "Settler")), "%d components   ·   %s   ·   %s" % [v[1], turns(gx.voyage(i, k)[0]), v[3]], sim.voyage_check(k, sys.name), app.send_voyage.bind(k)])
 if st.colonies.has(sys.name) and sim.colony_state(f, sys.name).autonomous and sys.name not in st.get("charters", []): missions.push_front(["Grant a charter", "Government", "20 gold   ·   an autonomous colony without one may declare independence", "", app.grant_charter.bind(sys.name)])
 left(app, "stellar", sys.name, sys.name if i != gx.home else "Home system", sys.kind if sys.kind != "Star" else "Class %s star" % sys.cls, facts)
 right(app, "stellar", sys.name, missions)

static func cosmos(app):
 var sim = app.sim
 var cs = sim.cosmos
 var f = sim.p
 var known = sim.has("Space Navigation")
 top(app, "galactic")
 var i = cs.find(app.web_sel)
 if i < 0: return
 var g = cs.galaxies[i]
 var R = sim.Realms
 var node = R.node_of(sim, g.name)
 var chart = f.stars.get("charted", {})
 var facts = ["Home. Filaments of galaxies run out from here between vast empty voids."] if i == 0 else ["%d million light years away" % int(g.pos.length() * 3.26)]
 if chart.has(g.name): facts.append("Charted on turn %d   ·   +3 science" % chart[g.name])
 facts.append("The Hush holds this cluster" if node in R.state(f).hush else ("This cluster is joined to home" if R.network(sim, f).has(node) else "No open filament leads here yet"))
 var missions = [["Wormhole expedition", "Space", "%d components   ·   %s   ·   charts this galaxy, +3 science" % [cs.EXPEDITION.components, turns(cs.turns_to(i))], cs.check(sim, f, g.name), app.launch_expedition]] if i and not chart.has(g.name) else []
 left(app, "galactic", g.name, g.name if known or i == 0 or chart.has(g.name) else "Unnamed galaxy", g.kind + (" galaxy in a cluster" if g.cluster else " galaxy on a filament"), facts)
 right(app, "galactic", g.name, missions)
