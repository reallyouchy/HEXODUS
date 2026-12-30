extends RefCounted
## A place on the maps of space, looked at as a whole: what is known of it on the left, and on the right the station that
## circles it, the towns on its ground and every craft that lies there. The station opens the menu of the settlement.
const Realms = preload("res://src/ui/realms.gd")
const Worldface = preload("res://src/worldface.gd")
const GOODS = {"prod": "Industry", "food": "Food", "sch": "Science", "culture": "Influence", "gold": "Gold"}

## Whether the settlement of a place can be opened: its station, its people, or the home world for its own star.
static func opens(app, scale, place): return place != "" and app.sim.Realms.footing(app.sim, app.sim.p, scale, place) == ""

static func station(sim, scale, place):
 var R = sim.Realms
 if R.station_at(sim.p, place): return R.station_name(sim, scale, place)
 if place == "Star": return "Works round the home star"
 return {"planetary": "Orbital yard", "stellar": "Interstellar yard", "galactic": "Intergalactic yard"}[scale]

static func show(app, scale, place, heading, under, facts):
 if app.place_shut: return
 left(app, scale, place, heading, under, facts)
 right(app, scale, place)

static func owners(app, scale, place):
 var sim = app.sim
 var out = []
 if opens(app, scale, place): out.append("Yours")
 var who = Realms.host(app, scale, place)
 if who >= 0: out.append(sim.label(who))
 for f in sim.players: if f.id not in [sim.p.id, who] and f.has("realm") and sim.Armada.holds(sim, f, scale, place): out.append(sim.label(f.id))
 return out

static func left(app, scale, place, heading, under, facts):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var T = sim.Townships
 var f = sim.p
 var tall = (746 if app.mini_shut and app.fleet_here() == null else 620) - 116
 var d = ui.panel(app.hud, 18, 116, 340, tall, ui.INK, ui.LINE, 4)
 d.name = "PlacePanel"
 var near = R.home(sim, place)
 var ours = opens(app, scale, place)
 var seen = R.probed(sim, f, scale, place)
 var live = near or T.lived(sim, f, scale, place)
 var them = Realms.host(app, scale, place)
 ui.block(d, 1, 1, 338, 66, Color("2f9a955c"))
 ui.icon(d, "Star" if scale == "stellar" or R.kind(sim, scale, place) == "Star" else ("Atlas" if scale == "planetary" else "Space"), 14, 15, 34)
 ui.fit(ui.txt(d, heading, 60, 5, 240, 31, 21, ui.PALE, true), 236 if them < 0 else 190)
 ui.fit(ui.txt(d, under, 61, 34, 270, 24, 14, ui.MUTED), 268 if them < 0 else 190)
 ui.glyph(d, "Close", 302, 4, 33, 35, app.shut_place, "Put these menus away   ·   click a place to have them back", 2, 18)
 if them >= 0:
  var b = ui.btn(d, "", 256, 12, 42, 42, app.audience_for.bind(them), 0, "%s live here. Talk to them" % sim.label(them))
  b.name = "Host"
  if them < sim.players.size(): ui.icon(b, "../civilizations/" + sim.CIVS[sim.players[them].civ][6], 6, 6, 30, sim.hue(sim.players[them]))
  else: ui.icon(b, sim.Starfolk.sigil(sim, sim.Starfolk.called(sim, them)), 8, 8, 26, Color(sim.Starfolk.row(sim, sim.Starfolk.called(sim, them)).color).lightened(0.3))
 ui.rule(d, 1, 66, 338)
 var y0 = 76
 if ours:
  var b = ui.btn(d, "Open " + station(sim, scale, place).to_lower(), 12, y0, 316, 36, app.open_station.bind(place), 1, "Production, population and trade", 15, true)
  b.name = "OpenStation"
  y0 += 44
 var a = ui.scroll(d, 8, y0, 330, tall - y0 - 6, 10)
 app.keep_scroll(a)
 var rows = []
 if seen and scale == "planetary" and R.kind(sim, scale, place) not in ["Star", "Belt", "Comet", "Ruins"]:
  var air = Worldface.climate(sim, f, place)
  rows += [["Air", air[0]], ["Temperature", air[1]]]
 if seen and not near: rows.append(["Riches", T.lode(sim, scale, place)[0]])
 var who = owners(app, scale, place)
 rows.append(["Held by", ", ".join(who) if who else "Nobody"])
 if near: rows.append(["Residents", str(sim.towns(f.id).reduce(func(n, c): return n + c.pop, 0))])
 elif live: rows.append(["Residents", "%d of %d" % [T.people(sim, f, scale, place), T.room(sim, f, scale, place)]])
 var made = gives(sim, f, scale, place) if ours else {}
 if made: rows.append(["Makes a turn", ", ".join(made.keys().map(func(k): return "%s %s" % [("%+.1f" % made[k]).trim_suffix(".0"), GOODS.get(k, {"Energy": "Electricity"}.get(k, k)).to_lower()]))])
 var y = 2
 for r in rows:
  var h = 21 * maxi(1, ceili(r[1].length() / 27.0)) + 3
  ui.txt(a, r[0], 6, y, 108, 22, 13, ui.MUTED)
  ui.txt(a, r[1], 114, y, 194, h, 14, ui.TEXT, false, 0, true)
  y += h
 var lies = R.lying(sim, f, place) if ours else {}
 if lies:
  ui.txt(a, "SHARED BY ALL ITS TOWNS" if not near else "IN STORE", 6, y + 8, 300, 20, 11, ui.GOLD)
  y = Realms.squares(app, a, lies, y + 32, place) + 6
 y = Realms.spot(app, a, scale, place, facts, y + 8, true)
 if not ours:
  ui.txt(a, "A probe of yours has looked here. Send settlers to live here or a station to work from orbit, then production opens." if seen else "Build a probe in a settlement of yours and send it here to learn more, or to see its surface.", 8, y + 6, 288, 66, 13, ui.SEA if seen else ui.MUTED, false, 0, true)
  y += 72
 a.custom_minimum_size.y = y + 10

## The settlements within a place: towns on a world, stations round a star, star systems in a galaxy.
static func within(sim, f, scale, place):
 var R = sim.Realms
 match scale:
  "planetary": return [] if R.home(sim, place) else Array(sim.outposts(f, place))
  "stellar":
   var out = R.stations(f).keys() if f.has("realm") else []
   if f.has("space"): for k in f.space.get("worlds", {}): if k not in out and sim.outposts(f, k): out.append(k)
   if R.home(sim, place): out.push_front(sim.system.bodies[2].name)
   var seen = {}
   return out.filter(func(k):
    if seen.has(k) or sim.galaxy.find(k) >= 0 or sim.cosmos.find(k) >= 0: return false
    seen[k] = true
    return sim.star_of(k) == place)
 var all = R.stations(f).keys() + f.stars.colonies.keys() if f.has("realm") else []
 if R.home(sim, place): all.push_front(sim.galaxy.systems[sim.galaxy.home].name)
 var once = {}
 for k in all: if sim.galaxy.find(k) >= 0 and sim.galaxy.place_of(k) == place: once[k] = true
 return once.keys()

## What a place gives, counting every settlement inside it.
static func gives(sim, f, scale, place):
 var out = sim.Groundworks.gives(sim, f, scale, place)
 if scale != "planetary":
  var below = {"stellar": "planetary", "galactic": "stellar"}[scale]
  for k in within(sim, f, scale, place):
   if sim.Realms.home(sim, k): continue
   var part = gives(sim, f, below, k)
   for g in part: out[g] = out.get(g, 0.0) + part[g]
 return out

static func right(app, scale, place):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var ours = opens(app, scale, place)
 var inner = within(sim, f, scale, place)
 var ships = []
 for o in sim.players: if o.has("realm"): for s in o.realm.fleet: if s.scale == scale and (s.at == place and not s.to or s.to and sim.Armada.goal_of(s) == place and o == f): ships.append([s, o])
 var others = sim.players.filter(func(o): return o != f and o.has("realm") and (R.station_at(o, place) or scale == "planetary" and sim.outposts(o, place))) if R.probed(sim, f, scale, place) else []
 var works = []
 for o in [f] + others: if o.has("realm"): for k in R.stands(o, place): works.append([k, o])
 var guests = guests_at(app, place)
 if not (ours or inner or ships or others or works or guests): return
 var d = ui.panel(app.hud, 1082, 114, 340, 520, ui.INK, ui.LINE, 4)
 d.name = "PlaceStores"
 ui.fit(ui.txt(d, "Station and units", 14, 6, 312, 30, 18, ui.PALE, true), 310)
 var a = ui.scroll(d, 8, 40, 330, 472, 10)
 var y = 0
 if ours:
  ui.txt(a, "SETTLEMENT", 4, y, 306, 20, 11, ui.GOLD)
  var line = R.lane(f, place, false)
  var busy = "%s   ·   %s" % [Realms.title(sim, line[0].kind), Realms.turns(maxi(1, line[0].due - sim.turn)) if line[0].due >= 0 else "waits for goods"] if line else "Nothing under way"
  var b = row(app, a, y + 22, sim.Emblems.of(sim.Armada.STATIONS[scale]), station(sim, scale, place), busy, "", ui.PALE, app.open_station.bind(place), "Open its production, population and trade", false)
  b.name = "StationRow"
  y += 72
 if inner:
  ui.txt(a, {"planetary": "TOWNS ON THE GROUND", "stellar": "SETTLED WORLDS", "galactic": "SETTLED STAR SYSTEMS"}[scale], 4, y, 306, 20, 11, ui.GOLD)
  y += 22
  var line = R.lane(f, place, true) if scale == "planetary" else []
  for k in inner:
   if scale == "planetary":
    var no = "" if sim.surface_open(f, place) else "The ground cannot be seen from here"
    row(app, a, y, "Home", sim.outpost(f, place, k), "%s   ·   %s" % [Realms.title(sim, line[0].kind), Realms.turns(maxi(1, line[0].due - sim.turn)) if line[0].due >= 0 else "waits for goods"] if line and k == inner[0] else "Its works share the store of the station", "", ui.PALE, app.visit_town.bind(place, k) if no == "" else Callable(), no if no else "Go down to it", false)
   else:
    row(app, a, y, sim.Emblems.of(sim.Armada.STATIONS["planetary" if scale == "stellar" else "stellar"]), k, "%s of yours" % ("Home" if R.home(sim, k) else "A settlement"), "", ui.PALE, app.visit_place.bind("planetary" if scale == "stellar" else "stellar", k), "Go to it", false)
   y += 48
  y += 6
 if ships or guests:
  ui.txt(a, "UNITS", 4, y, 306, 20, 11, ui.GOLD)
  y += 22
  ships.sort_custom(func(m, n): return int(m[1] == f) > int(n[1] == f))
  for e in ships:
   var s = e[0]
   var mine = e[1] == f
   var foe = e[1].id in f.war
   var says = ("On its way here   ·   " + Realms.turns(maxi(1, sim.Armada.due_of(s) - sim.turn))) if s.to else ((sim.Armada.trade(s.unit.kind) if sim.Armada.role(s.unit.kind) else "Craft") if mine else sim.label(e[1].id))
   var tone = Realms.tint(sim, s.unit.kind) if mine else (Color("ff8a70") if foe else sim.hue(e[1]))
   var b = row(app, a, y, sim.Emblems.of(sim.title(s.unit.kind)), sim.unit_name(s.unit), says, "%d HP" % s.unit.hp, tone, app.pick_fleet.bind(s.unit.uid) if mine else Callable(), "Take it in hand" if mine else "Belongs to " + sim.label(e[1].id), app.fleet_sel == s.unit.uid)
   ui.meter(b, 42, 40, 256, s.unit.hp * 0.01, Color("93c487") if not foe else Color("ff8a70"))
   if mine: b.name = "Unit%d" % s.unit.uid
   y += 50
  for g in guests:
   row(app, a, y, sim.Emblems.of(g.unit.kind), sim.title(g.unit.kind), g.who, "%d HP" % g.unit.get("hp", 100), Color("ff8a70") if sim.Starfolk.hostile(sim, f, g.who) else ui.MUTED, Callable(), "Belongs to " + g.who, false)
   y += 50
  y += 6
 if works or others:
  ui.txt(a, "WHAT STANDS HERE", 4, y, 306, 20, 11, ui.GOLD)
  y += 22
  for o in others:
   var n = sim.outposts(o, place).size() if scale == "planetary" else 0
   row(app, a, y, "../civilizations/" + sim.CIVS[o.civ][6], sim.label(o.id), "Station" + ("   ·   %d towns" % n if n else "") if R.station_at(o, place) else "%d town%s" % [n, "" if n == 1 else "s"], "", sim.hue(o), app.audience_for.bind(o.id), "Talk to them", false)
   y += 48
  for e in works:
   var ground = sim.Groundworks.on(sim, e[0], place)
   row(app, a, y, Realms.mark(sim, e[0]), e[0], ("On the ground" if ground else "Docked to the station" if R.hall(e[0]) and scale == "planetary" else "In orbit" if scale == "planetary" and place != "Star" else R.STRUCTURES[e[0]][6]) + ("" if e[1] == f else "   ·   " + sim.label(e[1].id)), "", Realms.tint(sim, e[0]) if e[1] == f else sim.hue(e[1]), Callable(), R.STRUCTURES[e[0]][6], false)
   y += 48
 if ours and not ships and not guests:
  ui.txt(a, "No craft lies here. Build one at the station.", 4, y + 2, 306, 24, 13, ui.MUTED)
  y += 30
 a.custom_minimum_size.y = y + 10

## Craft of the peoples who are not players, where they can be seen.
static func guests_at(app, place):
 var view = app.space_view()
 var out = []
 for g in view.plates.guests: if g.place == place: out.append({"who": g.name, "unit": {"kind": g.kind, "hp": g.hp}})
 return out

static func row(app, a, y, icon, name, words, side, tone, act, tip, lit):
 var ui = app.ui
 var b = ui.btn(a, "", 4, y, 306, 44, act if act.is_valid() else func(): pass, 3 if lit else (0 if act.is_valid() else 2), tip)
 ui.icon(b, icon, 7, 8, 28, tone)
 ui.fit(ui.txt(b, name, 42, 1, 190 if side else 256, 24, 15, ui.PALE), 188 if side else 254)
 ui.fit(ui.txt(b, words, 42, 21, 256, 18, 12, ui.MUTED), 254)
 if side: ui.txt(b, side, 232, 2, 66, 22, 12, ui.MUTED, false, 2)
 return b
