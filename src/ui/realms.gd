extends RefCounted
## The panels of the three ages beyond the planet. On the left: what this realm yields, who flies there and what
## is under way. On the right: the chosen place, with everything that can be sent, built or begun there.
const TABS = ["Overview", "Build", "Projects", "Fleet"]
const VIEWS = {"planetary": "solar", "stellar": "galaxy", "galactic": "cosmos"}

static func turns(n): return "%d turn%s" % [n, "" if n == 1 else "s"]

## The bar along the top: which realm this is, its currency, and the way between the maps.
static func top(app, scale, heading):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var r = R.state(sim.p)
 var gain = R.income(sim, sim.p)
 var bar = ui.panel(app.hud, 0, 0, 1440, 54, ui.INK, ui.LINE, 0)
 ui.icon(bar, "Space", 14, 9, 36)
 ui.txt(bar, heading, 60, 3, 520, 30, 20, ui.PALE, true)
 ui.txt(bar, R.SCALES[scale][0] + "   ·   " + R.SCALES[scale][3], 60, 29, 640, 22, 13, ui.SEA)
 var x = 716
 for m in ["Energy", "Antimatter", "Dark energy"]:
  if not R.open(sim, sim.p, {"Energy": "planetary", "Antimatter": "stellar", "Dark energy": "galactic"}[m]): continue
  ui.txt(bar, m, x, 5, 116, 20, 12, ui.GOLD, false, 1)
  ui.txt(bar, "%d   %+d" % [R.purse(sim.p, m), gain[m]], x, 23, 116, 26, 17, ui.PALE if m == R.money(scale) else ui.MUTED, false, 1)
  x += 120
 ui.txt(bar, "Components", x, 5, 116, 20, 12, ui.GOLD, false, 1)
 ui.txt(bar, "%d" % sim.p.stock.get("Components", 0), x, 23, 116, 26, 17, ui.PALE, false, 1)
 ui.txt(bar, "Turn %d" % sim.turn, 1310, 14, 116, 28, 16, ui.TEXT, false, 2)
 # From the ground to the web, one step after another.
 var ways = [["Planet", app.leave_solar, "", scale == ""], ["Solar system", app.open_solar, "" if sim.Projects.spacefaring(sim.p) else "Complete the Moon landing", scale == "planetary"],
  ["Galaxy", app.open_galaxy, "" if R.open(sim, sim.p, "stellar") else "Requires Interstellar Propulsion", scale == "stellar"],
  ["Cosmic web", app.open_cosmos, "" if R.open(sim, sim.p, "galactic") else "Requires Black Hole Singularity or Space Navigation", scale == "galactic"]]
 for j in 4: ui.btn(app.hud, ways[j][0], 430 + j * 146, 752, 140, 40, ways[j][1] if not ways[j][2] and not ways[j][3] else Callable(), 3 if ways[j][3] else 0, ways[j][2], 15)
 ui.btn(app.hud, "End turn", 1186, 722, 236, 70, app.space_turn, 1, "Space or Enter", 24, true)

static func left(app, scale):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var r = R.state(f)
 var d = ui.panel(app.hud, 18, 72, 330, 650, ui.INK, ui.LINE, 4)
 var pages = ["Realm", "Contacts"] if scale == "stellar" else ["Realm"]
 if scale != "stellar": app.realm_left = 0
 for j in pages.size(): if pages.size() > 1: ui.btn(d, pages[j], 12 + j * 156, 10, 150, 32, func(): app.realm_left = j; app.rebuild(), 3 if app.realm_left == j else 0, "", 15)
 if app.realm_left == 1: return contacts(app, d)
 var y = 50 if pages.size() > 1 else 10
 var at = [y]
 var say = func(words, col = ui.TEXT, h = 24, size = 14):
  ui.txt(d, words, 14, at[0], 302, h, size, col, false, 0, true)
  at[0] += h
 # Dangers first.
 var alarms = []
 if scale == "planetary" and sim.turn - r.storm < 3: alarms.append("Solar storm: no energy for %s" % turns(3 - sim.turn + r.storm))
 if scale == "stellar": for k in r.raid: alarms.append("Raiders hold %s   ·   strength %d" % [k, r.raid[k]])
 if scale == "galactic" and r.hush: alarms.append("The Hush holds %d of %d clusters" % [r.hush.size(), sim.cosmos.nodes.size()])
 for a in alarms:
  var b = ui.btn(d, a, 12, at[0], 306, 32, func():
   if scale == "stellar": for k in r.raid: if k in a: app.pick_place(k), 5, "Send a fleet there or raise a bastion" if scale == "stellar" else "", 13)
  at[0] += 38
 ui.txt(d, "WHAT IT YIELDS", 14, at[0], 300, 22, 13, ui.GOLD)
 at[0] += 24
 match scale:
  "planetary": say.call("Structures: %d   ·   worlds surveyed: %d   ·   %+d energy a turn" % [r.built.values().reduce(func(s, a): return s + a.size(), 0), f.space.probed.size(), R.income(sim, f).Energy], ui.TEXT, 40)
  "stellar": say.call("%d systems claimed   ·   the next costs %d antimatter   ·   %+.1f a turn" % [r.claims.size(), R.claim_cost(f), R.income(sim, f).Antimatter], ui.TEXT, 40)
  "galactic": say.call("%d of %d clusters joined to home by open filaments   ·   %+d dark energy a turn" % [R.network(sim, f).size(), sim.cosmos.nodes.size(), R.income(sim, f)["Dark energy"]], ui.TEXT, 40)
 say.call("At home:  +%d food,  +%d production,  +%d science" % [R.yields(sim, f, "food"), R.yields(sim, f, "prod"), R.yields(sim, f, "sch")], ui.SEA, 24, 13)
 at[0] += 6
 ui.txt(d, "UNDER WAY", 14, at[0], 300, 22, 13, ui.GOLD)
 at[0] += 24
 var jobs = []
 for w in r.work: if R.PROJECTS[w.kind][0] == scale: jobs.append([w.kind, w.place, w.get("since", w.due - R.PROJECTS[w.kind][5]), w.due])
 if scale == "planetary": for m in f.space.missions: jobs.append([m.kind, m.target, m.launched, m.arrive])
 if scale == "stellar": for v in f.stars.get("voyages", []): jobs.append([v.get("kind", "Voyage"), v.target, v.get("launched", sim.turn), v.get("arrive", sim.turn + 1)])
 if scale == "galactic": for e in f.stars.get("expeditions", []): jobs.append(["Expedition", e.target, e.get("launched", sim.turn), e.get("arrive", sim.turn + 1)])
 if not jobs: say.call("Nothing. Choose a place and send something there.", ui.MUTED, 24, 13)
 for j in jobs.slice(0, 5):
  var b = ui.btn(d, "", 12, at[0], 306, 42, app.pick_place.bind(j[1]), 0, "Look at " + j[1])
  ui.icon(b, sim.Emblems.of(j[0]), 8, 7, 26)
  ui.fit(ui.txt(b, "%s   ·   %s" % [j[0], j[1]], 42, 1, 180, 24, 14, ui.PALE), 180)
  ui.txt(b, turns(maxi(1, j[3] - sim.turn)), 220, 1, 78, 24, 13, ui.SEA, false, 2)
  ui.meter(b, 42, 30, 254, float(sim.turn - j[2]) / maxf(1.0, j[3] - j[2]), ui.GOLD)
  at[0] += 47
 at[0] += 6
 if scale == "galactic": 
  ui.txt(d, "HOW IT WORKS", 14, at[0], 300, 22, 13, ui.GOLD)
  at[0] += 24
  return say.call("Chart galaxies, then raise filament gates. A gate opens its cluster and the filaments leading from it. Charted galaxies joined to home send dark energy. The Hush closes clusters one by one: beacons hold it off, the Lantern drives it back and the Rekindling ends it.", ui.TEXT, 150, 13)
 ui.txt(d, "FLEETS", 14, at[0], 300, 22, 13, ui.GOLD)
 at[0] += 24
 var ships = r.fleet.filter(func(s): return s.scale == scale)
 if not ships: return say.call("Select any unit on the planet and choose Send to orbit. It will circle your world here." if scale == "planetary" else "Fleets at your home world can leave for the stars.", ui.MUTED, 44, 13)
 var a = ui.scroll(d, 10, at[0], 314, 640 - at[0], ships.size() * 50)
 for j in ships.size():
  var s = ships[j]
  var on = app.fleet_sel == s.unit.uid
  var b = ui.btn(a, "", 2, j * 50, 294, 45, func(): app.fleet_sel = s.unit.uid; app.realm_tab = 3; app.pick_place(s.at), 3 if on else 0, "Choose this fleet, then a place to send it to")
  ui.icon(b, sim.Emblems.of(sim.title(s.unit.kind)), 8, 8, 28)
  ui.fit(ui.txt(b, sim.unit_name(s.unit), 44, 2, 170, 22, 14, ui.PALE), 170)
  ui.txt(b, ("To %s   ·   %s" % [s.to, turns(maxi(1, s.due - sim.turn))]) if s.to else "At " + s.at, 44, 22, 240, 20, 12, ui.SEA if s.to else ui.MUTED)
  ui.txt(b, "%d HP" % s.unit.hp, 216, 2, 70, 22, 12, ui.MUTED, false, 2)

## Interstellar neighbours: relations, treaties and messages in flight at light speed.
static func contacts(app, d):
 var ui = app.ui
 var sim = app.sim
 var c = sim.ties.contacts(sim.p)
 if c.is_empty(): return ui.txt(d, "Survey systems with warp probes to meet other star-faring peoples.", 14, 56, 302, 60, 15, ui.MUTED, false, 0, true)
 var a = ui.scroll(d, 10, 52, 314, 590, c.size() * 172)
 var y = 0
 for name in c:
  var row = c[name]
  var q = sim.galaxy.polity(name)
  ui.txt(a, name, 6, y, 200, 26, 17, Color(q.color) if q else ui.GOLD, true)
  ui.txt(a, "Relations %+d" % row.rel, 190, y + 2, 100, 24, 13, ui.MUTED, false, 2)
  ui.txt(a, ("Treaties: " + ", ".join(row.treaties) if row.treaties else "No treaties") + "   ·   replies take %s" % turns(sim.ties.reply_turns(sim, sim.p, q) if q else 2), 6, y + 26, 286, 38, 13, ui.TEXT, false, 0, true)
  var k = 0
  for kind in sim.ties.PROPOSALS:
   if kind in row.treaties or (kind == "Greetings" and row.rel > q.temper if q else false): continue
   var waiting = row.pending.any(func(x): return x.kind == kind)
   ui.btn(a, kind + ("  ·  sent" if waiting else ""), 4 + (k % 2) * 146, y + 70 + int(k / 2) * 40, 141, 34, app.send_proposal.bind(name, kind) if not waiting else Callable(), 0, sim.ties.PROPOSALS[kind].tip, 13)
   k += 1
   if k >= 4: break
  y += 172

const INFO = {"Star": "Everything here lives by its light. Collectors turn it into energy.", "Terrestrial": "Rocky world. Surface sites can host outposts and later colonies.", "Gas giant": "Hydrogen giant. Fuel can be skimmed from its atmosphere.", "Ice giant": "Cold giant of water and methane ices.", "Dwarf": "Small icy world at the edge of the system.",
 "Belt": "Thousands of metal and stone fragments. Rich ground for foundries.", "Comet": "An icy wanderer on a long ellipse.", "Moon": "Natural satellite. Low gravity makes it a stepping stone.", "Home": "Your world. Stations and fleets circle it.",
 "Black hole": "A collapsed star. Its spin can be tapped, and its pull bends every lane nearby.", "Nebula": "A cloud of gas and dust where stars are born.", "Neutron star": "The dense ember of an exploded star, ticking like a clock.", "Star cluster": "Hundreds of young stars packed close together.", "Binary": "Two stars orbit one another."}

static func right(app, scale, place, heading, under, facts, missions):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var kind = R.kind(sim, scale, place)
 var d = ui.panel(app.hud, 1092, 72, 330, 640, ui.INK, ui.LINE, 4)
 ui.block(d, 1, 1, 328, 66, Color("2f9a955c"))
 ui.fit(ui.txt(d, heading, 16, 6, 300, 32, 22, ui.PALE, true), 296)
 ui.txt(d, under, 16, 38, 300, 24, 14, ui.MUTED)
 var tabs = TABS if scale != "galactic" else TABS.slice(0, 3)
 app.realm_tab = mini(app.realm_tab, tabs.size() - 1)
 for j in tabs.size(): ui.btn(d, tabs[j], 8 + j * (314 / tabs.size()), 74, 314 / tabs.size() - 4, 32, func(): app.realm_tab = j; app.rebuild(), 3 if app.realm_tab == j else 0, "", 13)
 var a = ui.scroll(d, 8, 114, 318, 518, 10)
 var y = 0
 match app.realm_tab:
  0:
   for w in facts:
    var h = 22 * ceili(w.length() / 40.0) + 4
    ui.txt(a, w, 8, y, 288, h, 14, ui.TEXT, false, 0, true)
    y += h
   for k in R.stands(f, place):
    ui.txt(a, "✓  " + k, 8, y, 288, 24, 14, ui.SEA)
    y += 24
   if missions: ui.txt(a, "MISSIONS", 8, y + 6, 288, 22, 13, ui.GOLD)
   y += 34 if missions else 0
   for m in missions: y = row(app, a, y, m[0], m[1], m[2], m[3], m[4])
  1, 2:
   var list = R.STRUCTURES if app.realm_tab == 1 else R.PROJECTS
   for k in list:
    var r = list[k]
    if r[0] != scale or kind not in r[4]: continue
    var why = R.build_check(sim, f, k, place) if app.realm_tab == 1 else R.project_check(sim, f, k, place)
    var price = "%d components" % r[2] + ("   ·   %d %s" % [r[3], R.money(scale).to_lower()] if r[3] else "") + ("   ·   " + turns(r[5]) if app.realm_tab == 2 else "")
    y = row(app, a, y, k, sim.Emblems.of(r[7]) if app.realm_tab == 1 else sim.Emblems.of(k), price + "\n" + (r[6] if app.realm_tab == 1 else r[7]), why, (app.realm_build if app.realm_tab == 1 else app.realm_begin).bind(k))
   if y == 0:
    ui.txt(a, "Nothing can be %s here. Other places offer more:" % ["built", "begun"][app.realm_tab - 1], 8, 4, 288, 44, 14, ui.MUTED, false, 0, true)
    y = 50
    for k in list: if list[k][0] == scale:
     ui.txt(a, "%s   ·   %s" % [k, ", ".join(list[k][4]).to_lower()], 8, y, 288, 38, 13, ui.TEXT, false, 0, true)
     y += 40
  3:
   var s = null
   for q in R.state(f).fleet: if q.scale == scale and q.unit.uid == app.fleet_sel: s = q
   if s == null:
    ui.txt(a, "Choose a fleet on the left, then a place to send it to.", 8, 4, 288, 50, 14, ui.MUTED, false, 0, true)
    y = 60
   else:
    ui.icon(a, sim.Emblems.of(sim.title(s.unit.kind)), 8, 4, 44)
    ui.txt(a, sim.unit_name(s.unit), 62, 2, 230, 26, 17, ui.PALE, true)
    ui.txt(a, "Strength %d   ·   %d HP" % [R.power(sim, s), s.unit.hp], 62, 27, 230, 24, 13, ui.MUTED)
    ui.txt(a, ("On the way to %s, %s left" % [s.to, turns(maxi(1, s.due - sim.turn))]) if s.to else "Circling " + s.at, 8, 58, 288, 24, 14, ui.SEA)
    y = 90
    var why = R.send_check(sim, f, s, place)
    var gone = "" if why else "%s   ·   %d %s" % [turns(R.trip(sim, f, s, place)), R.fare(s), R.money(scale).to_lower()]
    y = row(app, a, y, "Send to " + heading, "Next", gone if gone else "Click another place on the map", why, app.fleet_send)
    if scale == "planetary":
     var no = R.land_check(sim, f, s)
     y = row(app, a, y, "Return to the planet", "Home", "Lands beside one of your cities", no, app.fleet_land)
     no = "" if not s.to and R.kind(sim, "planetary", s.at) == "Home" else "Return to your home world first"
     if not R.open(sim, f, "stellar"): no = "Requires Interstellar Propulsion"
     elif sim.UNITS[s.unit.kind][7] != "Space": no = "Only spacecraft can cross between stars"
     y = row(app, a, y, "Leave for the stars", "Space", "Joins your fleets in the galaxy view", no, app.fleet_shift)
    else:
     var at_home = s.at == sim.galaxy.systems[sim.galaxy.home].name and not s.to
     y = row(app, a, y, "Enter the solar system", "Home", "Circles your home world again", "" if at_home else "Return to your home system first", app.fleet_shift)
 a.custom_minimum_size.y = y + 10

## One thing to do: icon, name, price or reason, and a button over all of it.
static func row(app, a, y, name, sign, words, why, act):
 var ui = app.ui
 var b = ui.btn(a, "", 2, y, 298, 76, act if why == "" else Callable(), 0, words + ("\n" + why if why else ""))
 ui.icon(b, sign, 10, 20, 36, ui.GOLD if why == "" else ui.MUTED)
 ui.fit(ui.txt(b, name, 56, 2, 236, 24, 16, ui.PALE if why == "" else ui.MUTED), 234)
 ui.txt(b, words, 56, 25, 236, 32 if why else 48, 12, ui.TEXT, false, 0, true)
 if why: ui.fit(ui.txt(b, why, 56, 55, 236, 20, 12, Color("ecac78")), 234)
 return y + 81

# ---- the three maps

static func solar(app):
 var sim = app.sim
 var sys = sim.system
 top(app, "planetary", "%s system   ·   class %s star" % [sys.star.name, sys.star["class"]])
 left(app, "planetary")
 var place = app.body_sel
 if place != "Star" and sys.find(place) == null: return
 var kind = sim.Realms.kind(sim, "planetary", place)
 var f = sim.p
 var b = sys.find(place) if place != "Star" else {}
 var host = sys.parent_of(place) if place != "Star" else null
 var facts = [INFO.get(kind, "")]
 if b.has("period"): facts.append("Year: %.1f turns" % b.period)
 if kind not in ["Home", "Star"]:
  var plan = sys.transfer(place, sim.turn)
  facts.append("Transfer: %s" % turns(plan[0]) + ("   ·   window opens in %d" % plan[1] if plan[1] else "   ·   window open"))
 if f.space.probed.has(place): facts.append("Surveyed")
 if f.space.sites.has(place): facts.append("Site: " + f.space.sites[place])
 var missions = []
 if f.space.probed.has(place) and kind in ["Terrestrial", "Moon", "Dwarf"]: missions.append(["View the surface", "Atlas", "Look around, raise habitats and terraform", "", app.open_surface.bind(place)])
 for k in sys.MISSIONS:
  var m = sys.MISSIONS[k]
  if kind not in m[3]: continue
  missions.append([k, sim.Emblems.of({"Probe": "Satellite", "Mining station": "Mine", "Colony": "Settler", "Outpost": "Lunar port"}.get(k, "Orbital station")), "%d component%s   ·   %s" % [m[1], "" if m[1] == 1 else "s", m[2]], sim.mission_check(k, place), app.send_mission.bind(k)])
 right(app, "planetary", place, "Home world" if kind == "Home" else (sys.star.name if place == "Star" else place), {"Home": "Terrestrial", "Star": "Class %s star" % sys.star["class"]}.get(kind, kind) + ("   ·   moon of " + host.name if host else ("   ·   %.2f AU" % b.a if b.has("a") else "")), facts, missions)

static func galaxy(app):
 var sim = app.sim
 var gx = sim.galaxy
 var f = sim.p
 var st = f.stars
 top(app, "stellar", "The galaxy   ·   %d charted systems" % gx.systems.size())
 left(app, "stellar")
 var i = gx.find(app.star_sel)
 if i < 0: return
 var sys = gx.systems[i]
 var facts = [INFO[sys.kind]] if INFO.has(sys.kind) and sys.kind != "Star" else []
 if i != gx.home: facts.append("%d light years from home   ·   messages take %s" % [int(gx.distance(i)), turns(gx.voyage(i, "Warp probe")[1])])
 facts.append(("%d worlds, %d habitable" % [sys.worlds, sys.habitable]) if st.probed.has(sys.name) or i == gx.home else "Unsurveyed")
 if st.colonies.has(sys.name):
  var cs = sim.colony_state(f, sys.name)
  facts.append("Colony, %s old%s" % [turns(cs.age), "   ·   autonomous: its culture has drifted from home" if cs.autonomous else ""])
 var q = gx.polity_of(i)
 if q: facts.append(("Sphere of the " + q.name) if sim.ties.contacts(f).has(q.name) else "Inside a foreign sphere, not yet contacted")
 if sim.Realms.state(f).claims.has(sys.name): facts.append("Claimed by your people")
 var missions = []
 if i != gx.home:
  missions.append(["Claim this system", "Pin", "%d antimatter   ·   +0.5 antimatter a turn and room to build" % sim.Realms.claim_cost(f), sim.Realms.claim_check(sim, f, sys.name), app.claim_system])
  for k in gx.VOYAGES:
   var v = gx.VOYAGES[k]
   missions.append([k, sim.Emblems.of({"Warp probe": "Satellite", "Generation ship": "Star ark"}.get(k, "Settler")), "%d components   ·   %s   ·   %s" % [v[1], turns(gx.voyage(i, k)[0]), v[3]], sim.voyage_check(k, sys.name), app.send_voyage.bind(k)])
 if st.colonies.has(sys.name) and sim.colony_state(f, sys.name).autonomous and sys.name not in st.get("charters", []): missions.push_front(["Grant a charter", "Government", "20 gold   ·   an autonomous colony without one may declare independence", "", app.grant_charter.bind(sys.name)])
 right(app, "stellar", sys.name, sys.name, sys.kind if sys.kind != "Star" else "Class %s star" % sys.cls, facts, missions)

static func cosmos(app):
 var sim = app.sim
 var cs = sim.cosmos
 var f = sim.p
 var known = sim.has("Space Navigation")
 top(app, "galactic", "The cosmic web   ·   %d galaxies on %d filaments" % [cs.galaxies.size(), cs.filaments.size()] if known else "The cosmic web   ·   uncharted")
 left(app, "galactic")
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
 right(app, "galactic", g.name, g.name if known or i == 0 or chart.has(g.name) else "Unnamed galaxy", g.kind + (" galaxy in a cluster" if g.cluster else " galaxy on a filament"), facts, missions)
