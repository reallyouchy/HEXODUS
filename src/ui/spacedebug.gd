extends RefCounted
## Testing tools for the maps beyond the planet. They act on the place that is chosen, on whichever map is open.
static var tab = 0
static var unit = 0
static var work = 0
static var side = 0
static var power = 0
static var storm = 0
static var hunt = -1

static func meet(sim, f, name):
 var e = sim.Starfolk.row(sim, name)
 survey(sim, f, e.scale, e.seat)
 if e.kind == "empire" and not sim.ties.contacts(f).has(name): sim.ties.contacts(f)[name] = {"met": sim.turn, "rel": 0, "treaties": [], "pending": [], "temper": 0}

static func scale(app): return "planetary" if app.mode == "surface" else app.scale_now()

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var A = sim.Armada
 var f = sim.p
 var at = app.place_now() if app.mode != "surface" else app.body_sel
 var map = scale(app)
 var d = ui.panel(app.hud, 372, 146, 696, 180, Color("1a0f18e0"), Color("e07060"), 4)
 d.name = "SpaceDebug"
 d.z_index = 15
 ui.txt(d, "DEBUG   ·   F12 to hide", 12, 4, 200, 24, 13, Color("e07060"))
 ui.fit(ui.txt(d, "%s   ·   %s, %s   ·   %d units of yours   ·   %d fps" % [at, R.SCALES[map][0], R.kind(sim, map, at).to_lower(), R.state(f).fleet.size(), Engine.get_frames_per_second()], 200, 4, 484, 24, 12, ui.MUTED, false, 2), 484)
 var tabs = ["Place", "Units", "Realm", "Rivals", "Powers", "Sky", "Maps", "Turns"]
 for j in tabs.size(): ui.btn(d, tabs[j], 10 + j * 85, 30, 81, 28, func(): tab = j; app.rebuild(), 3 if tab == j else 0, "", 12)
 var kinds = ["Merchant", "Settler"] + A.AGES.keys() + A.CRAFT.keys() + sim.Doom.ARMS.keys()
 var works = R.STRUCTURES.keys().filter(func(k): return R.STRUCTURES[k][0] == map and R.kind(sim, map, at) in R.STRUCTURES[k][4])
 unit = mini(unit, kinds.size() - 1)
 work = clampi(work, 0, maxi(0, works.size() - 1))
 side = side % sim.players.size()
 var pick = func(what, list, now, done): return [what + ": " + list[now] + "  ▾", func(): app.dbg_pick = {"what": what, "list": list, "at": list[now], "done": done, "find": ""}]
 var here = app.fleet_now()
 var powers = sim.Starfolk.all(sim).keys()
 power = mini(power, maxi(0, powers.size() - 1))
 var storms = sim.Tempests.KINDS.keys().filter(func(k): return sim.Tempests.KINDS[k][0] == map and R.kind(sim, map, at) in sim.Tempests.KINDS[k][1])
 storm = clampi(storm, 0, maxi(0, storms.size() - 1))
 var rows = [
  [["Survey this place", survey.bind(sim, f, map, at)], ["Take it as yours", own.bind(sim, f, map, at)], ["+5 residents", func(): own(sim, f, map, at); if not R.home(sim, at): sim.Townships.folk(f)[at] = {"n": sim.Townships.people(sim, f, map, at) + 5.0, "focus": sim.Townships.focus(f, at)}], ["+50 of everything here", func(): for m in ["Components", "Energy", "Helium-3", "Antimatter", "Dark energy"]: R.put(sim, f, at, m, 50)], ["Finish the queue", finish.bind(sim, f, at)]] + ([pick.call("Work", works, work, func(k): work = works.find(k)), ["Raise " + works[work], func(): raise(sim, f, at, works[work])], ["Raise every work", func(): for k in works: if k not in R.WONDERS: raise(sim, f, at, k)]] if works else []),
  [pick.call("Unit", kinds, unit, func(k): unit = kinds.find(k)), ["For " + sim.label(side), func(): side = (side + 1) % sim.players.size()], ["Spawn it here", func(): spawn(app, side, kinds[unit], map, at)], ["Bring the unit here", func(): if here and here.scale == map: here.at = at; here.to = ""; here.path = []; here.erase("route")], ["Arrive now", func(): for s in R.state(f).fleet.duplicate(): while s.to and not s.has("route"): A.arrive(sim, f, s)], ["Refresh all units", func(): for s in R.state(f).fleet: s.erase("spent"); s.erase("ready"); s.unit.hp = 100; s.tank = 3], ["Remove the unit", func(): if here: R.state(f).fleet.erase(here); app.fleet_sel = -1]],
  [["All discoveries", app.dbg_space], ["+500 gold, +50 goods", app.dbg_rich], ["+50 of each realm", func(): for m in ["Components", "Antimatter", "Helium-3", "Energy", "Dark energy"]: R.put(sim, f, sim.system.bodies[2].name, m, 50)], ["Survey everything", func(): for k in A.places(sim, map, at): survey(sim, f, map, k)], ["Meet every people", func(): for q in sim.galaxy.polities: if not sim.ties.contacts(f).has(q.name): sim.ties.contacts(f)[q.name] = {"met": sim.turn, "rel": q.temper, "treaties": [], "pending": []}], ["Raiders seize this star", func(): if map == "stellar" and not R.home(sim, at): own(sim, f, map, at); f.realm.raid[at] = 90.0], ["The Hush takes this cluster", func(): if map == "galactic" and at != "Home galaxy" and R.node_of(sim, at) not in f.realm.hush: f.realm.hush.append(R.node_of(sim, at))], ["Solar storm", func(): f.realm.storm = sim.turn]],
  [["For " + sim.label(side), func(): side = (side + 1) % sim.players.size()], ["Give them this place", func(): if side != f.id: own(sim, sim.players[side], map, at)], ["War with them", func(): if side != f.id: A.wage(sim, f, sim.players[side], "Declared from the debug panel")], ["Peace with them", func(): f.war.erase(side); sim.players[side].war.erase(f.id)], ["Enemy fleet here", func(): var o = side if side != f.id else (f.id + 1) % sim.players.size(); if o != f.id: spawn(app, o, {"planetary": "Orbital fleet", "stellar": "Warp frigate", "galactic": "Phase skirmisher"}[map], map, at); A.wage(sim, f, sim.players[o], "Declared from the debug panel")]],
  [pick.call("Power", powers, power, func(k): power = powers.find(k)), ["Go to them", func(): meet(sim, f, powers[power]); app.fly_to.call_deferred(sim.Starfolk.row(sim, powers[power]).scale, sim.Starfolk.row(sim, powers[power]).seat)], ["A ship of theirs here", func(): var e = sim.Starfolk.row(sim, powers[power]); if e.scale == map: sim.Starfolk.launch(sim, powers[power]).at = at], ["+20 relations", func(): meet(sim, f, powers[power]); sim.Starfolk.shift(sim, f, powers[power], 20)], ["War", func(): sim.Starfolk.wage(sim, f, powers[power], true)], ["Peace", func(): var q = sim.Starfolk.post(sim, powers[power]); (f.war if q else sim.Starfolk.row(sim, powers[power]).war).erase(q.id if q else f.id)], ["Speak with them", func(): meet(sim, f, powers[power]); app.audience_for.call_deferred(sim.Starfolk.id_of(sim, powers[power]))], ["They send every ship", func(): var rng = RandomNumberGenerator.new(); sim.Starfolk.orders(sim, powers[power], sim.Starfolk.row(sim, powers[power]), rng)], ["Finish every mission", finish_missions.bind(sim, f)], ["They spy on you", func(): var rng = RandomNumberGenerator.new(); rng.randomize(); sim.Shadows.strike(sim, f, powers[power], rng)]] if powers else [["Muster the powers", func(): sim.Starfolk.muster(sim)]],
  ([pick.call("Disaster", storms, storm, func(k): storm = storms.find(k)), ["Warn of " + storms[storm], func(): sim.Tempests.brew(sim, storms[storm], at)], ["Strike with it now", func(): sim.Tempests.brew(sim, storms[storm], at).due = sim.turn + 1; pass_.call_deferred(app, 1)]] if storms else []) + [["Clear the sky", func(): sim.Tempests.all(sim).clear()], ["Go to a marvel", func(): var all = sim.Finds.marvels(sim).keys().filter(func(k): return sim.Finds.MARVELS[sim.Finds.marvel(sim, k)][0] == map); if all: hunt = (hunt + 1) % all.size(); survey(sim, f, map, all[hunt]); app.fly_to.call_deferred(map, all[hunt])], ["Go to a discovery", func(): var all = A.places(sim, map, at).filter(func(k): return sim.Finds.at(sim, map, k) != ""); if all: hunt = (hunt + 1) % all.size(); app.fly_to.call_deferred(map, all[hunt])], ["Search this place", func(): if here and here.at == at: sim.Finds.open(sim, f, here)]],
  [["Into this galaxy", func(): if map == "galactic": survey(sim, f, map, at); app.open_galaxy.call_deferred(at)], ["Solar system", func(): app.dbg_space(); app.open_solar()], ["Galaxy", func(): app.dbg_space(); app.open_galaxy()], ["Cosmic web", func(): app.dbg_space(); app.open_cosmos()], ["Home world", app.leave_solar], ["Into this star system", func(): if map == "stellar" and sim.sky(at).bodies: survey(sim, f, map, at); app.enter_system(at)]],
  [["+1 turn", pass_.bind(app, 1)], ["+5 turns", pass_.bind(app, 5)], ["+20 turns", pass_.bind(app, 20)]]]
 var x = 10
 var y = 66
 for item in rows[tab]:
  var w = 222 if item[0].ends_with("▾") or item[0].begins_with("Raise ") or item[0].length() > 23 else 164
  if x + w > 690:
   x = 10
   y += 36
  ui.fit(ui.btn(d, item[0], x, y, w, 32, press.bind(app, item[1]), 0, "", 13), w)
  x += w + 6
 if app.dbg_pick: app.dbg_choose(d)

## Whatever a button did, the map and the panels show it at once.
static func press(app, act):
 act.call()
 if app.mode in ["solar", "galaxy", "cosmos"]: app.redraw_realm()
 app.rebuild()

static func survey(sim, f, map, k):
 match map:
  "planetary": f.space.probed[k] = true
  "stellar": f.stars.probed[k] = true
  _:
   if not f.stars.has("charted"): f.stars.charted = {}
   if k != "Home galaxy" and not f.stars.charted.has(k): f.stars.charted[k] = sim.turn

static func own(sim, f, map, k):
 var R = sim.Realms
 R.state(f)
 if R.home(sim, k): return
 survey(sim, f, map, k)
 R.stations(f)[k] = sim.turn
 match map:
  "planetary":
   if R.kind(sim, map, k) in ["Terrestrial", "Moon"]: f.space.sites[k] = "Colony"
   else: f.space.sites[k] = "Outpost"
   if not sim.sky_of(k).own: f.realm.claims[sim.star_of(k)] = sim.turn
  "stellar": f.stars.colonies[k] = sim.turn
  _: sim.Armada.galaxies(f)[k] = sim.turn

static func raise(sim, f, at, k):
 var b = sim.Realms.state(f).built
 if not b.has(at): b[at] = []
 if k not in b[at]: b[at].append(k)

static func finish(sim, f, at):
 var R = sim.Realms
 for j in R.queue(f, at):
  f.realm.yard.erase(j)
  R.raise(sim, f, j)

static func spawn(app, who, k, map, at):
 var sim = app.sim
 var R = sim.Realms
 var f = sim.players[who]
 R.state(f)
 R.raise(sim, f, {"kind": k, "place": at, "since": sim.turn, "due": sim.turn, "scale": map})
 f.realm.fleet.back().tank = 3
 # Settlers put down by hand find a station of their people already there, so they can go down at once.
 if sim.Armada.settler(f.realm.fleet.back()) and not R.home(sim, at):
  R.stations(f)[at] = sim.turn
  survey(sim, f, map, at)
 if who == sim.p.id: app.fleet_sel = f.realm.fleet.back().unit.uid
 for v in [app.orrery, app.starmap, app.webmap]: v.held = app.fleet_sel

static func pass_(app, n):
 for k in n:
  if app.modal or is_instance_valid(app.megawork): return
  app.space_turn()

static func finish_missions(sim, f):
 var rng = RandomNumberGenerator.new()
 rng.randomize()
 for o in sim.statecraft.ops(f): o.merge({"left": 1, "way": 0}, true)
 sim.statecraft.run(sim, f, rng)
