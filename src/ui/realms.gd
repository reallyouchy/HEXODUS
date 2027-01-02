extends RefCounted
## The screens of the three ages beyond the planet. They are laid out like a city's: the chosen place on the left with
## what it is and what stands there, the work it can take on at the right, the fleet in hand at the bottom, a small map
## in the corner and the same bar and menus along the top as on the ground.
const Stores = preload("res://src/ui/stores.gd")
const Info = preload("res://src/ui/bodyinfo.gd")
const Lens = preload("res://src/ui/skylens.gd")
const VIEWS = {"planetary": "solar", "stellar": "galaxy", "galactic": "cosmos"}

static func turns(n): return "%d turn%s" % [n, "" if n == 1 else "s"]

static func top(app, scale):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 app.top_bar()
 app.space_view().bare = app.place_shut
 # One button takes you to whatever is chosen on the map.
 var goal = app.place_now()
 if goal: ui.btn(app.hud, "Travel to %s   ›" % goal, 580, 100, 280, 42, app.travel, 1, app.travel_words(), 17, true)
 # The same row of rulers as on the ground.
 app.leader_row()
 # One button leads through everything that waits, as on the ground, and then ends the turn.
 var todo = app.space_todo()
 ui.btn(app.hud, todo[0] if todo else "End turn", 1186, 722, 196 if todo else 236, 70, app.space_next, 1, "Space or Enter", 17 if todo else 24, true)
 if todo: ui.glyph(app.hud, "Skip", 1386, 722, 36, 70, app.space_skip, "Not this turn", 0, 18)
 corner(app)
 if not app.debug_on: preload("res://src/ui/notes.gd").show(app)
 fleet(app, scale)

## The number of whoever else lives at a place, or -1.
static func host(app, scale, place):
 var sim = app.sim
 var F = sim.Starfolk
 var name = F.at(sim, place)
 if name and F.row(sim, name).scale == scale and F.known(sim, sim.p, name): return F.id_of(sim, name)
 for f in sim.players: if f.id != sim.p.id and f.has("realm") and sim.Armada.holds(sim, f, scale, place): return f.id
 return -1

## The four maps, from the ground to the web, let down from the Space button.
static func views(app, x):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var ways = [["Home world", "Home", app.go_home, "", app.mode in ["play", "map"]],
  ["Solar system", "Space", app.open_solar, "" if sim.Projects.stargazing(f) else "Complete the Moon landing", app.mode == "solar" and app.orrery.system.own],
  ["Galaxy", "Star", app.open_galaxy, "" if R.open(sim, f, "stellar") else "Requires Interstellar Propulsion", app.mode == "galaxy"],
  ["Cosmic web", "Atlas", app.open_cosmos, "" if R.open(sim, f, "galactic") else "Requires Black Hole Singularity or Space Navigation", app.mode == "cosmos"]]
 var d = ui.panel(app.hud, x, 111, 250, 16 + 44 * 4, ui.INK, ui.GOLD, 4)
 d.name = "Views"
 d.z_index = 20
 for j in 4:
  var e = ways[j]
  var go = func():
   app.views_open = false
   if e[4] and j > 0: app.rebuild()
   else: e[2].call()
  var b = ui.btn(d, "", 8, 8 + 44 * j, 234, 40, go if e[3] == "" else Callable(), 3 if e[4] else 0, e[3])
  ui.icon(b, e[1], 9, 8, 24, ui.PALE if e[3] == "" else ui.MUTED)
  ui.fit(ui.txt(b, e[0], 42, 2 if e[3] else 8, 186, 24, 15, ui.PALE if e[3] == "" else ui.MUTED), 184)
  if e[3]: ui.fit(ui.txt(b, e[3], 42, 21, 186, 18, 11, Color("ff9783")), 184)

static func named(k, pick, local):
 if k == "Life": return ("Plant " if local else "Seed ") + pick.to_lower()
 if k == "Land" and not local and not pick.begins_with("Raise") and not pick.begins_with("Level"): return "Shape: " + pick.to_lower()
 return {"Thicken": "Thicken the air", "Thin": "Thin the air", "Warmer": "Warm the world", "Cooler": "Cool the world", "Fill a lake": "Fill a lake", "Drain it": "Drain into land", "Warm it": "Warm the air", "Cool it": "Cool the air", "Level it": "Level the ground"}.get(pick, pick)

## Remaking a world, as rows for the list of projects: [name, icon, price, why not, what a click does, what it is, lit].
## A station works on the whole world. A city works on the land under its sky dome.
static func remaking(app, place, local):
 var sim = app.sim
 var T = sim.Terraform
 var f = sim.p
 var out = []
 if not T.solid(sim, place) or not local and not sim.Realms.station_at(f, place) or local and not T.home(sim, place) and not sim.settled(f, place): return out
 var under = T.cover(sim, f, place) if local else {}
 var ground = sim.world if T.home(sim, place) else (app.surface.w if app.surface and app.mode == "surface" else null)
 if local and under: out.append(["Work on: %s" % ("the whole dome" if app.brush_wide else "one tile"), "Target", "Click to change   ·   the whole dome costs %d times one tile" % T.WIDE, "", app.swap_brush, "Lakes are always placed one at a time", app.brush_wide])
 for k in sim.ENGINES:
  var row = sim.ENGINES[k]
  if not sim.has(row[1] if local else sim.WHOLE[k], f): continue
  for pick in sim.LOCAL[k][1] if local else T.picks(sim, place, k):
   if pick == "Raise a sky dome": continue
   if local and under.is_empty(): continue
   var due = T.price(sim, k, pick, app.brush_wide and k != "Water", T.home(sim, place)) if local else [row[2], row[3], row[4]]
   var price = "%d components%s   ·   %s" % [due[0], ", %d electricity" % due[1] if due[1] else "", turns(due[2])]
   var why = ""
   if local:
    var first = ""
    var fits = false
    for i in under:
     var no = sim.region_check(place, k, pick, i, ground, app.brush_wide)
     if no == "":
      fits = true
      break
     if first == "" or no.begins_with("Needs "): first = no
    if not fits: why = first
   else: why = sim.engineer_check(place, k, pick)
   out.append([named(k, pick, local), row[5], price, why, app.shape_land.bind(k, pick) if local else app.engineer_ask.bind(k, pick), sim.LOCAL[k][0] if local else row[6], app.shaping == [k, pick]])
 return out

## The sky dome of a town on another world, among the structures it can raise.
static func dome_row(app, place):
 var sim = app.sim
 var T = sim.Terraform
 if not T.solid(sim, place) or not sim.has(sim.ENGINES.Air[1]): return []
 var tiles = app.lands.get(sim.p.id, [{}])[0].keys()
 var why = "Found a town here first"
 for i in tiles:
  why = sim.region_check(place, "Air", "Raise a sky dome", i, app.surface.w if app.surface else null)
  if why == "": break
 return [[T.DOME, "../production/dome", "%d components, %d electricity   ·   %s" % [T.RAISE[0], T.RAISE[1], turns(T.RAISE[2])], why, app.shape_land.bind("Air", "Raise a sky dome"), sim.LOCAL.Air[0] + ". Room for 4 more residents. Draws 2 electricity a turn", app.shaping == ["Air", "Raise a sky dome"]]]

## One row of work in a list.
static func work_row(ui, a, m, y):
 var b = ui.btn(a, "", 4, y, 302, 44, m[4] if m[3] == "" else Callable(), 3 if m.size() > 6 and m[6] else 0, m[0] + ("\n" + m[5] if m.size() > 5 else "") + "\n" + m[2] + ("\n" + m[3] if m[3] else ""))
 ui.icon(b, m[1], 6, 8, 28, ui.PALE if m[3] == "" else ui.MUTED)
 ui.fit(ui.txt(b, m[0], 42, 1, 250, 24, 14, ui.PALE), 248)
 ui.fit(ui.txt(b, m[3] if m[3] else m[2], 42, 23, 254, 18, 11, Color("ff9783") if m[3] else ui.MUTED), 252)

## What a route to the place under the pointer would bring, in a box over that place.
static func deal(app, s, place):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var plan = R.forecast(sim, sim.p, s, place)
 var why = R.route_check(sim, sim.p, s, place)
 var at = app.space_view().cam.unproject_position(app.space_view().spot_at(place))
 var d = ui.panel(app.hud, clampf(at.x - 165, 372, 742), clampf(at.y - 212, 112, 440), 330, 176, ui.INK, ui.GOLD, 5, false)
 d.name = "RouteDeal"
 d.z_index = 18
 ui.fit(ui.txt(d, "%s   ↔   %s" % [s.at, place], 14, 7, 302, 28, 17, ui.PALE, true), 300)
 ui.txt(d, "Round trip %s" % turns(plan.turns), 14, 36, 150, 22, 14, ui.MUTED)
 ui.txt(d, "+%d gold" % plan.gold + ("   +%d science" % plan.science if plan.science else ""), 150, 36, 166, 22, 14, ui.GOLD, false, 2)
 for j in 2:
  var load_ = plan[["out", "back"][j]]
  ui.txt(d, ["Carries out", "Brings back"][j], 14, 62 + 30 * j, 96, 24, 13, ui.MUTED)
  if load_.is_empty():
   ui.txt(d, ("Gold and knowledge" if plan.with else "Coin of the free port") if j and (plan.with or R.port_at(sim, place)) else ("Goods for their market" if R.port_at(sim, place) else "Nothing to spare yet"), 112, 62 + 30 * j, 206, 24, 13, ui.TEXT)
  var x = 112
  for m in load_:
   ui.icon(d, "res/" + m, x, 60 + 30 * j, 22).tooltip_text = m
   ui.txt(d, str(int(load_[m])), x + 27, 62 + 30 * j, 60, 24, 14, ui.PALE)
   x += 70
 ui.block(d, 14, 126, 302, 1, ui.LINE)
 ui.fit(ui.txt(d, why if why else "Click it to start this route", 14, 134, 302, 28, 15, Color("ff9783") if why else ui.SEA, false, 1), 300)
 return d

## The small map, where the planet's own small map stands.
static func corner(app):
 var ui = app.ui
 var shut = app.mini_shut
 # Any small map out here can be opened large over the middle of the screen, and put back.
 var big = app.mini_big and not shut
 # Opened large it takes the same place and size as the world map does on the ground.
 var box = Rect2(120, 55, 1200, 700) if big else Rect2(18, 628 if not shut else 754, 256, 164 if not shut else 38)
 var m = ui.panel(app.hud, box.position.x, box.position.y, box.size.x, box.size.y, Color(ui.INK, 1.0) if big else ui.INK, ui.GOLD if big else ui.LINE, 5 if big else 4)
 m.name = "SpaceMinimap"
 if big:
  m.z_index = 30
  ui.block(m, 3, 3, box.size.x - 6, box.size.y - 6, Color("0d2f33"))
 var w = box.size.x
 Lens.head(app, m, w)
 Lens.menus(app, box)
 if shut: return
 if big: ui.txt(m, {"solar": "Star system", "galaxy": "Galaxy", "cosmos": "Cosmic web", "surface": app.body_sel}.get(app.mode, ""), 170, 5, w - 340, 28, 18, ui.PALE, true, 1)
 var drawn = corner_map(app, m, box, big)
 app.zoomers(m, drawn, w - (80 if big else 39), 60 if big else 41, 28 if big else 24)
 # The same two buttons inside the map as on the ground.
 var foot = box.size.y - 36
 ui.glyph(m, "Expand", 13, foot, 26, 24, func(): app.mini_big = not app.mini_big; app.rebuild(), "Make the small map smaller again" if big else "Open the small map large", 3 if big else 2, 16)
 ui.glyph(m, "Target", w - 39, foot, 26, 24, app.space_home, "Go to your home", 0, 18)

static func corner_map(app, m, box, big):
 var ui = app.ui
 var w = box.size.x
 if app.mode == "surface":
  var land = ui.put(m, preload("res://src/minimap.gd").new(), 40 if big else 10, 52 if big else 38, w - (80 if big else 20), box.size.y - (92 if big else 46), true)
  land.atlas = app.outland
  land.clip_contents = true
  land.big = big
  return land
 var map = ui.put(m, preload("res://src/spacemap.gd").new(), 40 if big else 10, 52 if big else 38, w - (80 if big else 20), box.size.y - (92 if big else 46), true)
 map.app = app
 map.clip_contents = true
 return map

## The left side, laid out as a city's: its name and people, how it grows, and the tabs for production, population and trade.
## A world, a star system and a galaxy all use this one panel.
static func left(app, scale, place, heading, under, missions, facts, town = false, ways = []):
 if app.place_shut: return
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var T = sim.Townships
 var f = sim.p
 var tall = (746 if app.mini_shut and app.fleet_here() == null else 620) - 116
 var d = ui.panel(app.hud, 18, 116, 340, tall, ui.INK, ui.LINE, 4)
 d.name = "PlacePanel"
 var near = R.home(sim, place)
 var live = near or T.lived(sim, f, scale, place)
 ui.block(d, 1, 1, 338, 66, Color("2f9a955c"))
 ui.icon(d, "Home" if town else "../production/capital" if near else ("Star" if scale == "stellar" else ("Atlas" if scale == "planetary" else "Space")), 14, 15, 34)
 # Whoever else lives here has their emblem beside the name. It leads to them, as a click on a city state does on the ground.
 var them = -1 if town else host(app, scale, place)
 if town and app.renaming == -7000 - app.town_sel:
  var field = ui.put(d, LineEdit.new(), 56, 3, 190, 32, true)
  field.text = heading
  field.max_length = 18
  field.add_theme_font_override("font", ui.BODY)
  field.add_theme_font_size_override("font_size", 16)
  field.text_submitted.connect(app.name_outpost)
  field.grab_focus.call_deferred()
 else:
  ui.fit(ui.txt(d, heading, 60, 5, 240, 31, 21, ui.PALE, true), 236 if them < 0 else 190)
  if town: ui.glyph(d, "Rename", 64 + minf(166, ui.ROMAN.get_string_size(heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x), 8, 26, 26, func(): app.renaming = -7000 - app.town_sel; app.rebuild(), "Rename this town", 2, 15)
 ui.fit(ui.txt(d, under, 61, 34, 270, 24, 14, ui.MUTED), 268 if them < 0 else 190)
 ui.glyph(d, "Close", 302, 4, 33, 35, app.shut_place, "Put these menus away   ·   click a place to have them back", 2, 18)
 if them >= 0:
  var b = ui.btn(d, "", 256, 12, 42, 42, app.audience_for.bind(them), 0, "%s %s here. Talk to them" % [sim.label(them), "also live" if live else "live"])
  b.name = "Host"
  if them < sim.players.size(): ui.icon(b, "../civilizations/" + sim.CIVS[sim.players[them].civ][6], 6, 6, 30, sim.hue(sim.players[them]))
  else: ui.icon(b, sim.Starfolk.sigil(sim, sim.Starfolk.called(sim, them)), 8, 8, 26, Color(sim.Starfolk.row(sim, sim.Starfolk.called(sim, them)).color).lightened(0.3))
 ui.rule(d, 1, 66, 338)
 var n = T.people(sim, f, scale, place)
 # Travel to the place below is a way to go, not a project: it has buttons of its own under the name.
 # Travel down to the place below is the Travel button at the top of the screen, not an order of this menu.
 var y0 = 72
 var stationed = R.footing(sim, f, scale, place) == ""
 if town:
  app.hub = ""
 if near:
  var c_ = R.counts(sim, f)
  var count = {"planetary": "%d planet%s" % [c_.planets, "" if c_.planets == 1 else "s"], "stellar": "%d star system%s" % [c_.systems, "" if c_.systems == 1 else "s"], "galactic": "%d galax%s" % [c_.galaxies, "y" if c_.galaxies == 1 else "ies"]}[scale]
  var folk_ = sim.population(f.id)
  ui.txt(d, "%d residents   ·   %s settled" % [folk_, count], 4, y0, 332, 24, 13, ui.TEXT, false, 1)
  ui.txt(d, "Its cities grow on the ground", 4, 98, 332, 22, 13, ui.MUTED, false, 1)
 elif live:
  var got = T.makes(sim, f, scale, place)
  ui.fit(ui.txt(d, "   ".join(got.keys().map(func(k): return "%s +%.1f" % [NAMES.get(k, k), got[k]])) if got else "Nobody is at work", 4, 72, 332, 24, 13, ui.TEXT, false, 1), 330)
  var more = T.growth(sim, f, scale, place)
  ui.meter(d, 16, 98, 308, n - floorf(n), Color("aed776"))
  ui.txt(d, "Grows in %s" % turns(maxi(1, ceili((floorf(n) + 1.0 - n) / more))) if more > 0.001 else "Full", 16, 107, 150, 22, 13, ui.SEA)
  ui.txt(d, "%d of %d residents" % [n, T.room(sim, f, scale, place)], 170, 107, 154, 22, 13, ui.PALE, false, 2)
 elif place == "Star":
  ui.txt(d, "The home star   ·   worked from the home world", 4, y0, 332, 24, 13, ui.SEA, false, 1)
  ui.txt(d, "It draws on the stores of home", 4, 98, 332, 22, 13, ui.MUTED, false, 1)
 elif R.station_at(f, place): ui.txt(d, "Your station circles here   ·   settlers can live here", 4, y0, 332, 24, 13, ui.SEA, false, 1)
 else:
  var seen_ = R.probed(sim, f, scale, place)
  ui.txt(d, "Surveyed   ·   no station of yours here" if seen_ else "Not yet surveyed", 4, y0, 332, 24, 14, ui.MUTED, false, 1)
  ui.txt(d, "Send a probe to look before anyone settles" if not seen_ else "Send settlers to live here, or a station to work from orbit", 4, 98, 332, 22, 13, ui.MUTED, false, 1)
 # Without a station or people of yours, only what can be seen from afar: no production, no trade, no close detail.
 if not stationed:
  var a = ui.scroll(d, 8, 132, 330, tall - 138, 10)
  app.keep_scroll(a)
  var y = basic(app, a, scale, place, facts, 0)
  a.custom_minimum_size.y = y + 10
  return
 var tabs = ["Production", "Population", "Trade"]
 if app.city_tab not in tabs: app.city_tab = "Production"
 for j in 3:
  var k = tabs[j]
  var swap = func():
   app.city_tab = k
   app.city_scroll = 0
   app.rebuild()
  var tab = ui.btn(d, k, 12 + j * 107, 132, 102, 32, swap, 3 if app.city_tab == k else 0, ["What is made here, by work or for money", "What this place is, who lives here and in all your realm", "Routes, merchants and banks"][j], 14)
  if k == "Trade" and sim.Economy.Bank.space_here(sim.p, place) and sim.Economy.Bank.full(sim, sim.p): ui.alert(tab, 98, 5)
 match app.city_tab:
  "Production": produce(app, d, scale, place, missions, tall)
  "Population":
   var top_ = 172
   if live and not near: top_ = focus(app, d, scale, place)
   var a = ui.scroll(d, 8, top_, 330, tall - 6 - top_, 10)
   app.keep_scroll(a)
   var y = spot(app, a, scale, place, facts, 0)
   y = realm(app, a, scale, y + 8)
   a.custom_minimum_size.y = y + 10
  _:
   var a = ui.scroll(d, 8, 172, 330, tall - 178, 10)
   app.keep_scroll(a)
   var y = trade(app, a, scale, place)
   a.custom_minimum_size.y = y + 10

const NAMES = {"prod": "Industry", "food": "Food", "sch": "Science"}

## What can be told of a place from afar: what it is and how it moves. A probe adds what it is like close up.
static func basic(app, a, scale, place, facts, y):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var seen_ = R.probed(sim, sim.p, scale, place)
 ui.txt(a, "THIS PLACE", 8, y, 288, 22, 13, ui.GOLD)
 y += 26
 var shown = facts if seen_ else facts.filter(func(w): return w.begins_with("Year") or w.begins_with("Goes round") or w.begins_with("Transfer") or w.ends_with("light years from home") or "light years from home" in w or w.ends_with("away") or w == facts[0])
 for w in shown:
  var h = 21 * ceili(w.length() / 41.0) + 3
  ui.txt(a, w, 8, y, 288, h, 14, ui.TEXT, false, 0, true)
  y += h
 y += 6
 var hint = "A probe of yours has looked here. Send settlers to live here or a station to work from orbit, then production opens." if seen_ else "Build a probe in a settlement of yours and send it here to learn more, or to see its surface."
 ui.txt(a, hint, 8, y, 288, 66, 13, ui.SEA if seen_ else ui.MUTED, false, 0, true)
 return y + 70

static func focus(app, d, scale, place):
 var ui = app.ui
 var sim = app.sim
 var T = sim.Townships
 var f = sim.p
 var now = T.focus(f, place)
 var i = 0
 for k in T.FOCUS:
  var tip = k + "   ·   " + ("brings up %s" % T.lode(sim, scale, place)[0].to_lower() if k == "Mining" else "each resident makes " + ", ".join(T.MAKES[k].keys().map(func(m): return "%.1f %s" % [T.MAKES[k][m], NAMES.get(m, m).to_lower()])))
  ui.glyph(d, T.FOCUS[k], 14 + i * 53, 170, 48, 34, func(): T.set_focus(sim, f, scale, place, k); app.rebuild(), tip, 3 if now == k else 0, 20)
  i += 1
 var many = T.sectors(sim, scale, place)
 var busy = mini(int(T.people(sim, f, scale, place)), many)
 ui.txt(d, "%d of %d sectors worked   ·   %s" % [busy, many, now.to_lower()], 14, 206, 312, 22, 13, ui.MUTED)
 var wide = 312.0 / many
 for k in many: ui.block(d, 14 + k * wide, 230, maxf(2.0, wide - 3.0), 7, ui.GOLD if k < busy else Color("24505a"))
 return 244

## Who governs this place, and the switch between their hand and yours. Orders of yours come first either way.
static func governed(app, d, place, y):
 var ui = app.ui
 var sim = app.sim
 var f = sim.p
 if sim.Realms.home(sim, place): return 0
 var g = sim.Governors.over(sim, f, place)
 if g == null:
  if sim.Realms.footing(sim, f, app.scale_now(), place): return 0
  var alone = sim.Stewards.far_self(sim, f, place)
  ui.fit(ui.txt(d, "The colonists run this" if alone else "You run this", 14, y + 2, 170, 24, 14, ui.SEA if alone else ui.MUTED), 168)
  var bar = sim.Stewards.hold_bar(sim, f, place) if alone else ""
  ui.btn(d, "Make it a holding" if alone else "Let it run itself", 184, y, 142, 26, func():
   app.toast(sim.Stewards.far_hold(sim, f, place, alone) if bar else ("You rule %s in person now" % place if alone else "%s looks after itself" % place))
   if bar == "": sim.Stewards.far_hold(sim, f, place, alone)
   app.rebuild(), 0, bar if bar else ("Rule it in person, as you rule your own cities" if alone else "Its people choose their own work, trade and guard. What you order there still comes first"), 13)
  return 32
 var name_ = "Governor " + g.name
 if not sim.Governors.seated(sim, g):
  ui.txt(d, "%s arrives in %s" % [name_, turns(g.ready - sim.turn)], 14, y, 312, 24, 14, ui.SEA)
  return 28
 var rules = sim.Stewards.far_chief(sim, f, place) != null
 ui.fit(ui.txt(d, name_ + (" runs this   ·   " + g.get("focus", "Balanced").to_lower() if rules else " waits"), 14, y + 2, 190, 24, 14, ui.SEA if rules else ui.MUTED), 188)
 var b = ui.btn(d, "Run it yourself" if rules else "Hand it over", 208, y, 118, 26, func(): sim.Stewards.far_keep(sim, f, place, rules); app.sfx("select"); app.rebuild(), 0, "They choose the work, trade and guard of this place whenever nothing of yours is waiting. Set their aim under Governors" if not rules else "You alone choose what is made here. Their crafts go on helping", 13)
 b.name = "FarHand"
 return 32

## What is being made, what waits behind it, and everything this place could take on.
static func produce(app, d, scale, place, missions, tall):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var minted = sim.has("Currency")
 var cash = minted and app.paying
 var y = 172
 if minted:
  ui.btn(d, "Work", 14, 168, 154, 28, func(): app.paying = false; app.rebuild(), 3 if not cash else 0, "Orders take turns and join the queue", 14)
  ui.btn(d, "Buy   ·   " + sim.Money.sum(f, f.stock.Gold), 172, 168, 154, 28, func(): app.paying = true; app.rebuild(), 3 if cash else 0, "Pay with money and have it at once. What it is built of must lie here", 14)
  y = 202
 y += governed(app, d, place, y)

 # The station overhead makes craft and works in orbit. The towns on the ground make what stands on the ground.
 var town = app.mode == "surface"
 var line = R.lane(f, place, town)
 # Probes and ships on their way here are this place's projects under way.
 var bound = []
 if scale == "planetary": for m in f.space.missions: if m.target == place: bound.append([m.kind, m.launched, m.arrive])
 if scale == "planetary": for t in sim.Terraform.tasks(sim, f, place): bound.append([named(t.kind, t.pick, t.has("tile")), t.due - sim.Terraform.span(sim, t), t.due, sim.ENGINES[t.kind][5]])
 if scale == "stellar": for v in f.stars.get("voyages", []): if v.target == place: bound.append([v.kind, v.launched, v.arrive])
 if scale == "galactic": for e in f.stars.get("expeditions", []): if e.target == place: bound.append(["Wormhole expedition", e.launched, e.arrive])
 for m in bound:
  var now = ui.panel(d, 14, y, 312, 44, ui.BLUE, ui.GOLD)
  ui.icon(now, m[3] if m.size() > 3 else "../production/satellite", 8, 6, 26)
  ui.fit(ui.txt(now, m[0], 42, 2, 160, 24, 15, ui.PALE, true), 158)
  ui.txt(now, turns(maxi(1, m[2] - sim.turn)), 204, 3, 98, 22, 13, ui.SEA, false, 2)
  ui.meter(now, 42, 30, 260, float(sim.turn - m[1]) / maxf(1.0, m[2] - m[1]), ui.GOLD)
  y += 49
 if line.is_empty() and bound.is_empty():
  ui.txt(d, "Nothing under way. Choose an order.", 14, y, 312, 24, 14, ui.MUTED)
  y += 28
 elif line:
  var j = line[0]
  var now = ui.panel(d, 14, y, 312, 52, ui.BLUE, ui.SEA)
  ui.icon(now, mark(sim, j.kind), 8, 3, 28)
  ui.fit(ui.txt(now, title(sim, j.kind), 42, 3, 140, 26, 16, ui.PALE, true), 138)
  if j.due >= 0:
   if cash and j.kind not in R.WONDERS and not R.PROJECTS.has(j.kind):
    var cost = R.rush_price(sim, f, j)
    ui.btn(now, "%d gold" % cost, 184, 4, 90, 24, app.realm_rush.bind(j) if f.stock.Gold >= cost else Callable(), 1, "Pay for the turns that are left", 12)
   else: ui.txt(now, turns(maxi(1, j.due - sim.turn)), 184, 4, 90, 24, 14, ui.SEA, false, 2)
   ui.meter(now, 10, 34, 292, float(sim.turn - j.since) / maxf(1.0, j.due - j.since))
  else: ui.fit(ui.txt(now, R.dues(sim, f, j.kind, place), 10, 28, 292, 20, 12, Color("ff9783")), 290)
  ui.glyph(now, "Close", 278, 4, 28, 24, func(): R.cancel(sim, f, j); app.redraw_realm(); app.rebuild(), "Cancel this order   ·   what was paid comes back", 2, 14)
  y += 58
 if line.size() > 1:
  var h = mini(78, (line.size() - 1) * 26)
  var list = ui.scroll(d, 8, y, 330, h, (line.size() - 1) * 26)
  for n in range(1, line.size()):
   var j = line[n]
   var at = (n - 1) * 26
   ui.txt(list, "%d." % (n + 1), 14, at, 24, 24, 14, ui.MUTED)
   ui.icon(list, mark(sim, j.kind), 38, at + 1, 22)
   ui.fit(ui.txt(list, title(sim, j.kind), 68, at, 176, 24, 14, ui.TEXT), 174)
   if n > 1: ui.glyph(list, "Next", 248, at, 26, 24, func(): R.sooner(f, j); app.redraw_realm(); app.rebuild(), "Do this sooner", 2, 14)
   ui.glyph(list, "Close", 278, at, 26, 24, func(): R.cancel(sim, f, j); app.redraw_realm(); app.rebuild(), "Remove from queue", 2, 14)
  y += h
 var A = sim.Armada
 var kind = R.kind(sim, scale, place)
 var G = sim.Groundworks
 var works = R.STRUCTURES.keys().filter(func(k): return R.STRUCTURES[k][0] == scale and kind in R.STRUCTURES[k][4] and k not in R.stands(f, place) and not G.on(sim, k, place))
 if town: works = G.list(sim, place)
 var yard = A.YARD[scale] in R.stands(f, place)
 var ships = R.ships(sim, f, scale).filter(func(k): return yard or R.ship_check(sim, f, k, place, scale) == "")
 if town: ships = []
 var arms = A.arsenal(sim, scale) if yard and not town else []
 # Five kinds, each under a tab of its own: civilian units, combat units, structures, projects and wonders.
 var groups = [["Civilian units", ships.filter(func(k): return A.civilian(sim, k)), false], ["Combat units", ships.filter(func(k): return not A.civilian(sim, k)) + arms, false], ["Structures", works.filter(func(k): return k not in R.WONDERS), false], ["Projects", [] if cash else R.PROJECTS.keys().filter(func(k): return R.PROJECTS[k][0] == scale and kind in R.PROJECTS[k][4]), true], ["Wonders", [] if cash else works.filter(func(k): return k in R.WONDERS), false]]
 if town: for g in groups: if g[0] in ["Projects", "Wonders"]: g[1] = []
 # A station is built up like a city: what is joined to it are its buildings, what flies by itself is its infrastructure.
 if not town:
  groups[2] = ["Station buildings", works.filter(func(k): return R.hall(k) and k not in R.WONDERS), false]
  groups.insert(3, ["Infrastructure in orbit", works.filter(func(k): return not R.hall(k) and k not in R.WONDERS), false])
 if scale == "planetary" and not cash:
  # Whole worlds are the work of the station overhead, and the land round a town is the work of the town.
  if app.mode == "surface":
   groups[2] = ["Structures", groups[2][1], true, dome_row(app, place)]
   groups.insert(3, ["Under the sky dome", [], true, remaking(app, place, true)])
  else: groups.insert(4, ["Remake this world", [], true, remaking(app, place, false)])
 var sorts = [["All", "Everything that can be made here"], ["Civil", "Civilian units: settlers, merchants, probes and stations"], ["Combat", "Combat units and great weapons"], ["Works", "Buildings of the station and infrastructure around it" if not town else "Structures"], ["Project", "Projects"], ["Wonder", "Wonders"]]
 if app.prod_tab not in sorts.map(func(e): return e[0]): app.prod_tab = "All"
 for j in sorts.size():
  var t_ = sorts[j][0]
  ui.btn(d, t_, 14 + j * 52, y + 4, 49, 26, func(): app.prod_tab = t_; app.city_scroll = 0; app.rebuild(), 3 if app.prod_tab == t_ else 0, sorts[j][1], 10)
 y += 32
 var tab_of = {"Civilian units": "Civil", "Combat units": "Combat", "Structures": "Works", "Station buildings": "Works", "Infrastructure in orbit": "Works", "Projects": "Project", "Under the sky dome": "Project", "Remake this world": "Project", "Wonders": "Wonder"}
 if app.prod_tab != "All": groups = groups.filter(func(g): return tab_of[g[0]] == app.prod_tab)
 var a = ui.scroll(d, 8, y + 4, 330, tall - 12 - y, 10)
 app.keep_scroll(a)
 var ry = 0
 for g in groups:
  var jobs = g[3] if g.size() > 3 else missions
  if g[1].is_empty() and not (g[2] and jobs and not cash): continue
  ui.txt(a, g[0].to_upper(), 8, ry + 6, 280, 24, 13, ui.GOLD)
  ry += 34
  if g[2]: for m in jobs:
   work_row(ui, a, m, ry)
   ry += 48
  for k in g[1]:
   var row = R.costs(sim, k)
   var due = R.bill(sim, k)
   var why = R.buy_check(sim, f, k, place, scale) if cash else R.any_check(sim, f, k, place, scale)
   var poor = R.dues(sim, f, k, place) if why == "" else ""
   var spec = A.spec(sim, k) if not R.STRUCTURES.has(k) and not R.PROJECTS.has(k) else []
   var gives = (row[6] + ("   ·   draws %d %s a turn" % [R.draw(k), {"Energy": "electricity"}.get(R.money(scale), R.money(scale).to_lower())] if R.draw(k) else "") + (". Built on the ground by a town" if town else "")) if R.STRUCTURES.has(k) else (row[7] + ("   ·   draws %d dark energy a turn while under way" % R.draw(k) if R.draw(k) else "") if R.PROJECTS.has(k) else ({"Merchant": "Trades between places", "Settler": "Founds a town on another world, or settles a star"}[k] if k in ["Merchant", "Settler"] else (spec[9] if A.civilian(sim, k) and spec.size() > 9 and spec[2] == 0 else (("Strength %d · range %d · speed %d" % [spec[2], spec[3], spec[4]] if spec[2] else "") + (("   ·   " if spec[2] else "") + spec[9] if spec.size() > 9 else ("   ·   " + A.trade(k) if A.role(k) else ""))))))
   if A.weapon(sim, k): gives += ". Fires beside a warship or a battery" + ("" if sim.Doom.ARMS[k][4] else ", and is used up")
   var act = Callable() if why else (app.realm_buy if cash and not town else ((app.ground_work if town else app.realm_build) if R.STRUCTURES.has(k) else (app.realm_begin if R.PROJECTS.has(k) else app.realm_ship))).bind(k)
   var tip = title(sim, k) + "\n" + gives + ("\n" + why if why else ("\n" + poor + ". It waits in the queue until there is enough" if poor else ""))
   var count = line.filter(func(j): return j.kind == k).size()
   var price = "%d gold" % R.gold(sim, f, k) if cash else "   ·   ".join(due.keys().map(func(m): return "%d %s" % [due[m], m.to_lower()]))
   var b = ui.btn(a, "", 4, ry, 258, 44, act, 3 if count else 0, tip)
   ui.icon(b, mark(sim, k), 6, 8, 28, tint(sim, k, why != "" and not count))
   ui.fit(ui.txt(b, title(sim, k), 42, 1, 140, 24, 14, ui.PALE), 138)
   ui.fit(ui.txt(b, why if why and not count else price + "   ·   " + gives, 42, 23, 210, 18, 11, Color("ff9783") if why and not count or poor else ui.MUTED), 208)
   ui.txt(b, "At once" if cash else ("Queued" if count else turns(R.term(k))), 182, 1, 70, 22, 11, ui.SEA, false, 2)
   ui.btn(a, "+" if act.is_valid() else "–", 266, ry, 40, 44, act, 0, ("Buy" if cash else "Add to queue") if act.is_valid() else why, 18)
   ry += 48
 if town:
  ui.txt(a, "Craft and works in orbit are ordered at the station overhead. Both draw on one store.", 8, ry + 4, 290, 40, 13, ui.MUTED, false, 0, true)
  ry += 46
 elif not yard and kind in R.STRUCTURES[A.YARD[scale]][4]:
  ui.txt(a, "Raise a%s %s here to lay down warships and great weapons." % ["n" if scale == "planetary" else "", A.YARD[scale].to_lower()], 8, ry + 4, 290, 40, 13, ui.MUTED, false, 0, true)
  ry += 46
 if ry == 0: ui.txt(a, "Nothing can be made here. Look at another place.", 8, 6, 290, 40, 14, ui.MUTED, false, 0, true)
 a.custom_minimum_size.y = ry + 8

static func title(sim, k): return sim.Armada.label(sim, k) if sim.UNITS.has(k) else k
## The same colours a city's production has: units of war, other units, wonders and all the rest.
static func tint(sim, k, dim = false):
 const Skin = preload("res://src/ui.gd")
 if dim: return Skin.MUTED
 if not sim.Realms.STRUCTURES.has(k) and not sim.Realms.PROJECTS.has(k) and not sim.WONDERS.has(k): return Skin.SEA if sim.Armada.civilian(sim, k) else Color("f0a48c")
 return Skin.GOLD if k in sim.Realms.WONDERS or k in sim.WONDERS else Skin.PALE
static func mark(sim, k): return sim.Emblems.of(sim.Realms.STRUCTURES[k][7] if sim.Realms.STRUCTURES.has(k) else (title(sim, k) if title(sim, k) in sim.Emblems.ICONS else k))

## What this place is, how its people live, what stands here and who lies overhead.
static func spot(app, a, scale, place, facts, y, brief = false):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var T = sim.Townships
 if T.lived(sim, sim.p, scale, place) and not brief:
  var glad = T.mood(sim, sim.p, scale, place)
  var trust = sim.Heavens.loyal(sim.p, place)
  var stands = sim.Loyalty.words(sim.Heavens.state(sim.p).get("stand", {}).get(place, {}), trust, sim.turn)
  for e in [["Contentment", glad / 100.0, "%d" % glad], ["Loyalty", -1.0, "%d%%   ·   %s" % [trust, stands[0] if stands[1] == "Steady" else stands[1]]], ["Room", T.people(sim, sim.p, scale, place) / maxf(1.0, T.room(sim, sim.p, scale, place)), "%d of %d" % [T.people(sim, sim.p, scale, place), T.room(sim, sim.p, scale, place)]]]:
   ui.txt(a, e[0], 6, y, 110, 22, 13, ui.MUTED)
   ui.txt(a, e[2], 102, y, 206, 22, 13, ui.TEXT, false, 2)
   if e[1] >= 0.0: ui.meter(a, 6, y + 22, 302, minf(1.0, e[1]), Color("5fcf74") if e[1] > 0.5 else Color("f0cd4a"))
   y += 32 if e[1] >= 0.0 else 26
  ui.txt(a, "Defense", 6, y, 96, 22, 13, ui.MUTED)
  ui.txt(a, "People %d   ·   Guns %d" % [T.people(sim, sim.p, scale, place) * 9 + 30, sim.Armada.shield(sim, sim.p, place)], 102, y, 206, 22, 13, ui.TEXT, false, 2)
  y += 28
 ui.txt(a, "THIS PLACE", 8, y, 288, 22, 13, ui.GOLD)
 y += 26
 var q = sim.Aliens.of(sim, place if scale == "stellar" else sim.star_of(place)) if scale != "galactic" else null
 var seen = q and (sim.p.stars.probed.has(sim.galaxy.systems[q.home].name) or sim.ties.contacts(sim.p).has(q.name))
 if seen and (scale == "stellar" or sim.sky_of(place).find(place) and sim.sky_of(place).find(place).get("living", false)):
  portrait(ui, a, 8, y, 110, 130, sim.Aliens.figure(sim.Aliens.species(sim, q)))
  var sp = sim.Aliens.species(sim, q)
  ui.fit(ui.txt(a, q.name, 126, y, 170, 26, 17, Color(q.color), true), 168)
  ui.txt(a, "%s Age\n%s\nStrength %d" % [sim.AGES[sim.Aliens.age(sim, q)], sim.Aliens.TRAITS[sp.base].capitalize().left(1) + sim.Aliens.TRAITS[sp.base].substr(1), R.garrison(sim, sim.p, q)], 126, y + 26, 170, 100, 13, ui.TEXT, false, 0, true)
  y += 138
  y = company(ui, a, y, sim, sp, sim.Aliens.age(sim, q))
  # The beasts are known once a probe has walked among them.
  if sim.p.stars.probed.has(sim.galaxy.systems[q.home].name):
   var wild = sim.Aliens.wild(sim, place if scale != "stellar" else sim.galaxy.systems[q.home].name)
   var beasts = Legions.fauna(wild)
   if beasts:
    ui.txt(a, "THEIR ANIMALS", 8, y, 288, 22, 13, ui.GOLD)
    var rows = []
    for k in 10: rows.append([beasts[k * 7 % beasts.size()].mesh, 0.5, (k % 5 - 2) * 0.62, 0.56 - 0.6 * int(k / 5)])
    portrait(ui, a, 8, y + 24, 296, 116, Legions.line_up(rows))
    y += 150
 var who = sim.Starfolk.at(sim, place)
 if who and sim.Starfolk.known(sim, sim.p, who) and not seen:
  var e = sim.Starfolk.row(sim, who)
  portrait(ui, a, 8, y, 110, 130, sim.Aliens.figure(sim.Starfolk.body(sim, who)))
  ui.fit(ui.txt(a, who, 126, y, 170, 26, 17, Color(e.color), true), 168)
  ui.txt(a, "%s\n%s\nStrength %d" % [{"empire": "Their star", "port": "Free port", "corsair": "Corsair den"}[e.kind], e.leader, sim.Starfolk.walls(sim, e, place)], 126, y + 26, 170, 100, 13, ui.TEXT, false, 0, true)
  y += 138
  y = company(ui, a, y, sim, sim.Starfolk.body(sim, who), sim.Starfolk.age(sim, who))
 var wonder = sim.Finds.marvel(sim, place)
 if wonder and (sim.p.stars.probed.has(place) or sim.p.space.probed.has(place) or sim.p.stars.get("charted", {}).has(place)):
  var row = sim.Finds.MARVELS[wonder]
  ui.icon(a, "../production/" + row[3], 8, y + 4, 34, Color(row[4]))
  ui.fit(ui.txt(a, wonder, 52, y, 244, 26, 17, Color(row[4]), true), 242)
  ui.txt(a, "%s. %s a turn for whoever holds it" % [row[5], ", ".join(row[2].keys().map(func(m): return "+%d %s" % [row[2][m], {"sch": "science", "culture": "influence"}.get(m, m.to_lower())]))], 52, y + 26, 244, 66, 13, ui.TEXT, false, 0, true)
  y += 98
 for e in sim.Tempests.here(sim, place): if sim.Tempests.seen(sim, sim.p, e): facts = [sim.Tempests.words(sim, e) + ". " + sim.Tempests.KINDS[e.kind][11]] + facts
 var others = sim.players.filter(func(o): return o.id != sim.p.id and o.has("realm") and sim.Armada.holds(sim, o, scale, place))
 if others and not R.home(sim, place): facts = ["Shared with " + ", ".join(others.map(func(o): return sim.label(o.id)))] + facts
 for w in facts:
  var h = 21 * ceili(w.length() / 41.0) + 3
  ui.txt(a, w, 8, y, 288, h, 14, ui.TEXT, false, 0, true)
  y += h
 return y

## What stands at a place and which fleets lie there, listed at the right as a city lists its buildings.
static func standing(app, a, scale, place, y):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var works = []
 for f in sim.players:
  if f.id != sim.p.id and not f.has("realm"): continue
  for k in R.stands(f, place): works.append([k, f])
 if R.station_at(sim.p, place):
  ui.txt(a, "YOUR STATION", 8, y + 6, 288, 22, 13, ui.GOLD)
  var b0 = ui.btn(a, "", 4, y + 32, 292, 34, func(): pass, 2, "The settlement of this place. It makes craft and works in orbit, lets settlers land, and shares one store with every town below")
  ui.icon(b0, sim.Emblems.of(sim.Armada.STATIONS[scale]), 6, 5, 24, ui.SEA)
  ui.fit(ui.txt(b0, R.station_name(sim, scale, place), 38, 5, 180, 24, 15, ui.PALE), 180)
  ui.txt(b0, "Since turn %d" % R.stations(sim.p)[place], 186, 6, 100, 22, 12, ui.MUTED, false, 2)
  y += 72
 if works:
  ui.txt(a, "WHAT STANDS HERE", 8, y + 6, 288, 22, 13, ui.GOLD)
  y += 32
  for e in works:
   var b = ui.btn(a, "", 4, y, 292, 34, func(): pass, 2, R.STRUCTURES[e[0]][6])
   ui.icon(b, sim.Emblems.of(R.STRUCTURES[e[0]][7]), 6, 5, 24, sim.hue(e[1]))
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
   ui.icon(b, sim.Emblems.of(sim.title(s.unit.kind)), 6, 7, 24, sim.hue(e[1]))
   ui.fit(ui.txt(b, sim.unit_name(s.unit), 38, 3, 160, 22, 14, ui.PALE), 160)
   ui.txt(b, "%d HP" % s.unit.hp, 206, 4, 78, 22, 12, Color("ff8a70") if e[1].id in sim.p.war else ui.MUTED, false, 2)
   ui.meter(b, 38, 28, 244, s.unit.hp * 0.01, Color("93c487"))
   y += 42
 if not works and not ships: ui.txt(a, "Nothing stands here yet, and no fleet lies here.", 8, y + 6, 290, 44, 13, ui.MUTED, false, 0, true)
 return y + 50

## A small stage with one figure on it, turning slowly.
## What a people sends into the field, one of each work, as they are in its present age.
const Legions = preload("res://src/legions.gd")
static func company(ui, a, y, _sim, sp, age):
 ui.txt(a, "THEIR COMPANIES", 8, y, 288, 22, 13, ui.GOLD)
 var strain = Legions.strain(sp)[0]
 ui.txt(a, strain.left(1).to_upper() + strain.substr(1) + " strain", 150, y, 154, 22, 13, ui.MUTED, false, 2)
 var roles = Legions.ROLES.keys()
 var rows = []
 for k in roles.size(): rows.append([Legions.unit(sp, roles[k], age), 0.5, (k % 5 - 2) * 0.62, 0.56 - 0.6 * int(k / 5)])
 var hold = portrait(ui, a, 8, y + 24, 296, 116, Legions.line_up(rows))
 # A name for each of them under the pointer.
 for k in roles.size():
  var tip = ui.put(hold.get_parent(), Control.new(), 8 + (k % 5) * 59, y + 24 + int(k / 5) * 58, 59, 58)
  tip.tooltip_text = Legions.title(sp, roles[k], age)
 return y + 150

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
 # One figure turns to and fro. In a row each turns on its own spot.
 for f in (figure.get_children() if figure is not MeshInstance3D else [figure]):
  f.rotation.y = -0.4
  var tw = f.create_tween().set_loops()
  tw.tween_property(f, "rotation:y", 0.5, 3.5).set_trans(Tween.TRANS_SINE)
  tw.tween_property(f, "rotation:y", -0.4, 3.5).set_trans(Tween.TRANS_SINE)
 var cam = Camera3D.new()
 vp.add_child(cam)
 cam.fov = 30
 cam.position = Vector3(0, 0.62, 2.35)
 cam.look_at_from_position(cam.position, Vector3(0, 0.5, 0))
 return hold

## Your people on every map, and what this one yields.
static func realm(app, a, scale, from):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var r = R.state(f)
 var at = [from]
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
 var c = sim.Townships.census(sim, f)
 say.call("ALL YOUR PEOPLE", ui.GOLD, 24, 13)
 for e in [["Home world", c.home], ["Other worlds", c.planetary], ["Among the stars", c.stellar], ["Other galaxies", c.galactic]]:
  if e[1] < 1.0 and e[0] != "Home world": continue
  ui.txt(a, e[0], 10, at[0], 160, 22, 14, ui.TEXT)
  ui.txt(a, "%d residents" % e[1], 170, at[0], 130, 22, 14, ui.PALE, false, 2)
  at[0] += 22
 at[0] += 4
 say.call(R.SCALES[scale][0] + ". " + R.SCALES[scale][3], ui.SEA, 44, 13)
 say.call("WHAT IT YIELDS", ui.GOLD, 24, 13)
 match scale:
  "planetary": say.call("%d planets settled   ·   %d works   ·   %d worlds surveyed   ·   %+d electricity a turn" % [R.counts(sim, f).planets, r.built.values().reduce(func(s, e): return s + e.size(), 0), f.space.probed.size(), R.income(sim, f).Energy], ui.TEXT, 40)
  "stellar": say.call("%d star systems settled   ·   %d stations   ·   %+.1f antimatter a turn" % [R.counts(sim, f).systems, R.stations(f).keys().filter(func(k): return sim.galaxy.find(k) >= 0).size(), R.income(sim, f).Antimatter], ui.TEXT, 40)
  "galactic": say.call("%d of %d clusters joined to home   ·   %d dark energy a turn, %d drawn" % ([R.network(sim, f).size(), sim.cosmos.nodes.size()] + R.dark(sim, f)), ui.TEXT, 40)
 say.call("At home:  +%d food,  +%d production,  +%d science" % [R.yields(sim, f, "food"), R.yields(sim, f, "prod"), R.yields(sim, f, "sch")], ui.SEA, 24, 13)
 var far = sim.Aliens.exotics(sim, f)
 if far: say.call("Goods from other worlds: %s. Each brings 2 gold a turn and a little happiness to every city" % ", ".join(far), ui.SEA, 20 + 18 * ceili(far.size() / 2.0), 13)
 at[0] += 6
 say.call("UNDER WAY", ui.GOLD, 24, 13)
 var jobs = []
 for w in r.work: if R.PROJECTS[w.kind][0] == scale: jobs.append([w.kind, w.place, w.get("since", w.due - R.PROJECTS[w.kind][5]), w.due])
 for j in r.get("yard", []): if j.due >= 0 and R.costs(sim, j.kind)[0] == scale: jobs.append([j.kind, j.place, j.since, j.due])
 if scale == "planetary": for m in f.space.missions: jobs.append([m.kind, m.target, m.launched, m.arrive])
 if scale == "stellar": for v in f.stars.get("voyages", []): jobs.append([v.get("kind", "Voyage"), v.target, v.get("launched", sim.turn), v.get("arrive", sim.turn + 1)])
 if scale == "galactic": for e in f.stars.get("expeditions", []): jobs.append(["Expedition", e.target, e.get("launched", sim.turn), e.get("arrive", sim.turn + 1)])
 if not jobs: say.call("Nothing. Choose a place and give it work under Production.", ui.MUTED, 38, 13)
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
  say.call("Chart galaxies, then raise filament gates. A gate opens its cluster and the filaments leading from it. Every charted galaxy joined to home gives 1 dark energy a turn, and void wells and quasar taps give more. Like electricity, it powers your works each turn and cannot be stored: when they draw more than you make, all of them do less. The Hush closes clusters one by one: beacons hold it off, the Lantern drives it back and the Rekindling ends it.", ui.TEXT, 222, 14)
 if true:
  say.call("YOUR FLEETS", ui.GOLD, 24, 13)
  var ships = r.fleet.filter(func(s): return s.scale == scale)
  if not ships: say.call("Select any unit on the planet and choose Send to orbit, or build ships at an orbital shipyard." if scale == "planetary" else "None yet. Build ships at a shipyard here, or bring them up from the map below.", ui.MUTED, 44, 13)
  for s in ships:
   var b = ui.btn(a, "", 6, at[0], 294, 45, app.pick_fleet.bind(s.unit.uid), 3 if app.fleet_sel == s.unit.uid else 0, "Take this fleet in hand")
   ui.icon(b, sim.Emblems.of(sim.title(s.unit.kind)), 8, 8, 28)
   ui.fit(ui.txt(b, sim.unit_name(s.unit), 44, 2, 170, 22, 14, ui.PALE), 170)
   ui.txt(b, ("To %s   ·   %s" % [sim.Armada.goal_of(s), turns(maxi(1, sim.Armada.due_of(s) - sim.turn))]) if s.to else "At " + s.at + ("   ·   " + sim.Armada.trade(s.unit.kind) if sim.Armada.role(s.unit.kind) else ""), 44, 22, 240, 20, 12, ui.SEA if s.to else ui.MUTED)
   ui.txt(b, "%d HP" % s.unit.hp, 212, 2, 74, 22, 12, ui.MUTED, false, 2)
   at[0] += 49
 return at[0]

const INFO = {"Ruins": "Rubble where a world used to be. In time it can be gathered into a new one.", "Void": "Nothing. A galaxy was here.", "Star": "Everything here lives by its light. Collectors turn it into energy.", "Terrestrial": "Rocky world. Surface sites can host outposts and later colonies.", "Gas giant": "Hydrogen giant. Fuel can be skimmed from its atmosphere.", "Ice giant": "Cold giant of water and methane ices.", "Dwarf": "Small icy world at the edge of the system.",
 "Belt": "Thousands of metal and stone fragments. Rich ground for foundries.", "Comet": "An icy wanderer on a long ellipse.", "Moon": "Natural satellite. Low gravity makes it a stepping stone.", "Home": "Your world. Stations and fleets circle it.",
 "Black hole": "A collapsed star. Its spin can be tapped, and its pull bends every lane nearby.", "Nebula": "A cloud of gas and dust where stars are born.", "Neutron star": "The dense ember of an exploded star, ticking like a clock.", "Star cluster": "Hundreds of young stars packed close together.", "Binary": "Two stars orbit one another."}

## The right side: what lies in the stores of this place, as beside a city.
static func right(app, place, scale = "planetary"):
 if app.place_shut: return
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var near = R.home(sim, place)
 var stationed = near or R.footing(sim, f, scale, place) == ""
 if not stationed: return
 var d = ui.panel(app.hud, 1082, 114, 340, 520, ui.INK, ui.LINE, 4)
 d.name = "PlaceStores"
 # With the population tab open the right side lists structures and units, as beside a city.
 if app.city_tab == "Population":
  ui.fit(ui.txt(d, "Structures and units", 14, 6, 312, 30, 18, ui.PALE, true), 310)
  var l = ui.scroll(d, 8, 40, 330, 472, 10)
  l.custom_minimum_size.y = standing(app, l, scale, place, 0) + 10
  return
 ui.fit(ui.txt(d, "Stockpile of " + place, 14, 6, 312, 30, 18, ui.PALE, true), 310)
 var a = ui.scroll(d, 8, 40, 330, 472, 10)
 var y = 0
 for e in [["ALL CITIES TOGETHER" if near or place == "Star" else "IN STORE HERE", place]] + ([] if near or place == "Star" else [["AT HOME", sim.system.bodies[2].name]]):
  ui.txt(a, e[0], 4, y, 306, 20, 11, ui.GOLD)
  y += 24
  var lies = R.lying(sim, f, e[1])
  if e[1] != place: for m in lies.keys(): if m not in ["Energy", "Components", "Helium-3", "Antimatter"]: lies.erase(m)
  if lies.is_empty():
   ui.txt(a, "Nothing yet. A merchant's route brings supplies.", 4, y, 306, 24, 13, ui.MUTED)
   y += 30
  y = squares(app, a, lies, y, e[1]) + 10
 a.custom_minimum_size.y = y + 10

## The freight that comes and goes, and merchants waiting for a route.
static func trade(app, a, scale, place):
 var ui = app.ui
 var sim = app.sim
 var R = sim.Realms
 var f = sim.p
 var y = 0
 var near = R.home(sim, place)
 var fleet_ = R.state(f).fleet
 for s in fleet_.filter(func(s): return R.trader(s) and not s.has("route") and not s.to and s.scale == scale):
  ui.btn(a, "%s at %s   ·   choose a route" % [sim.Armada.label(sim, s.unit.kind), s.at], 4, y, 304, 38, app.pick_fleet.bind(s.unit.uid), 1, "Take this merchant in hand. Every place it can trade with is marked in gold", 13)
  y += 44
 if sim.Economy.Bank.space_here(f, place):
  y = preload("res://src/ui/economy.gd").deposit_box(app, a, 8, y, 292) + 10
  ui.rule(a, 8, y, 292)
  y += 10
 ui.txt(a, "TRADE ROUTES", 8, y, 288, 24, 13, ui.GOLD)
 y += 28
 var runs = fleet_.filter(func(s): return s.has("route") and (s.route.a == place or s.route.b == place or near and (R.home(sim, s.route.a) or R.home(sim, s.route.b))))
 for s in runs:
  var d = ui.btn(a, "", 4, y, 304, 62, app.pick_fleet.bind(s.unit.uid), 0, "Go to this merchant")
  ui.icon(d, sim.Emblems.of("Merchant"), 9, 11, 26)
  ui.fit(ui.txt(d, "%s   ↔   %s" % [s.route.a, s.route.b], 44, 3, 250, 24, 14, ui.PALE), 248)
  ui.fit(ui.txt(d, "Held up by the enemy" if R.shut(sim, f, s) else "%s   ·   %s in %s" % [aboard(s), s.to, turns(maxi(1, s.due - sim.turn))], 44, 25, 250, 20, 12, ui.SEA), 248)
  ui.meter(d, 44, 50, 250, float(sim.turn - s.since) / maxf(1.0, s.due - s.since), ui.GOLD)
  y += 67
 if runs.is_empty():
  ui.txt(a, "None here. Build a merchant under Production, take it in hand and open a route. What lies in a place stays there until one carries it.", 8, y, 292, 66, 13, ui.MUTED, false, 0, true)
  y += 70
 return y

## What a place holds, in the same squares a city's stores are kept in.
static func squares(app, a, lies, y, place):
 var keys = lies.keys()
 for i in keys.size():
  var m = keys[i]
  Stores.square(app, a, i, y, "res/" + m, str(int(lies[m])), "%s   ·   %d on %s" % [m, lies[m], place], Callable(), false).modulate = Color.WHITE
 return y + ceili(keys.size() / 5.0) * 66

static func aboard(s):
 var out = []
 for m in s.route.load: out.append("%d %s" % [s.route.load[m], m.to_lower()])
 return ", ".join(out) if out else "Empty"

## The fleet in hand, in the same box at the bottom as any unit on the ground.
static func fleet(app, scale):
 var s = app.fleet_now()
 if s == null or app.fleet_here() == null: return
 var sim = app.sim
 var ui = app.ui
 var R = sim.Realms
 var A = sim.Armada
 var arm = A.weapon(sim, s.unit.kind)
 var f = sim.p
 var acts = []
 var words = app.Controls.word() + " a place to move there, or an enemy to attack. Point at it first to see the way."
 if arm: words = "%s   ·   %s" % [sim.Doom.ARMS[s.unit.kind][5], sim.Doom.platform(sim, f, s) + " will aim it" if sim.Doom.platform(sim, f, s) else "needs a warship or battery beside it"]
 if app.fleet_aim: words = "Click the place it should go to. Rings mark what one leg can reach."
 if app.doom_aim: words = "Click what it should destroy. Red rings mark what it can reach."
 if s.to: words = "Bound for %s   ·   %s left" % [A.goal_of(s), turns(maxi(1, A.due_of(s) - sim.turn))]
 if s.to and s.get("path", []): acts.append(["Close", "Stop at " + s.to, app.fleet_halt, 0, "Breaks off the voyage at the next stop."])
 acts.append(["Move", "Move", app.fleet_aiming if not s.to else Callable(), 3 if app.fleet_aim else 1, "Then click a place on the map." + ("" if app.Controls.order == "Left" else " A right click does the same.") if not s.to else "Still under way"])
 var trader = R.trader(s)
 if trader:
  if s.has("route"):
   words = "%s   ↔   %s   ·   %s   ·   %s in %s" % [s.route.a, s.route.b, aboard(s), s.to, turns(maxi(1, s.due - sim.turn))]
   acts = [["Close", "End the trade route", app.route_stop, 0, "The cargo is put down and the merchant is free again."]]
  elif not s.to: words = "Point at a place marked in gold to weigh a route, then click it to start." if R.settlement(sim, f, scale, s.at) else "Bring this merchant into a settlement of yours to open a trade route."
 var folk = R.settler(s)
 if folk:
  if not s.to: words = "Settlers. Send them to a world, a star or a galaxy where nobody lives, and settle it."
  var bar = A.found_check(sim, f, s)
  acts.append(["Home", "Land and settle" if scale == "planetary" else "Settle here", (app.settle_down.bind(s) if scale == "planetary" else app.fleet_found) if bar == "" else Callable(), 1, bar if bar else ("Goes down to %s, where you choose the ground for the town." % s.at if scale == "planetary" else "Your people make %s their own." % s.at)])
 if A.role(s.unit.kind) and not s.to and not app.fleet_aim: words = "%s   ·   %s. %s" % [A.trade(s.unit.kind), A.WAYS[A.role(s.unit.kind)], words]
 if A.probe(s):
  if not s.to: words = "A probe. Send it to a place, then survey it: its riches, its surface and what lives there show."
  var bar = R.survey_check(sim, f, s)
  acts.append(["Target", "Survey " + s.at if bar == "" else "Survey", app.fleet_survey if bar == "" else Callable(), 1, bar if bar else "The probe goes down to look at %s and is spent." % s.at])
 if A.station(s):
  if not s.to: words = "A station. Send it to a place a probe has looked at, then establish it there as your settlement."
  var bar = R.establish_check(sim, f, s)
  acts.append(["Home", "Establish station", app.fleet_establish if bar == "" else Callable(), 1, bar if bar else "Settles into orbit over %s. Production opens there." % s.at])
 if arm:
  var bar = sim.Doom.ready(sim, f, s)
  var row = sim.Doom.ARMS[s.unit.kind]
  if row[3] == "City":
   var prey = sim.Doom.targets(sim, f)
   app.doom_pick = clampi(app.doom_pick, 0, maxi(0, prey.size() - 1))
   var c = prey[app.doom_pick] if prey else null
   if bar == "": bar = sim.Doom.check(sim, f, s, s.at, c)
   if prey: ui.choose(app.hud, 772, 612, 300, 34, prey.map(func(q): return "%s   ·   %s" % [q.name, sim.label(q.owner)]), app.doom_pick, func(i): app.doom_pick = i; app.rebuild(), "The city to fire on")
   if s.unit.kind == "Disaster engine": ui.choose(app.hud, 555, 612, 211, 34, sim.Doom.STORMS, app.storm_pick, func(i): app.storm_pick = i; app.rebuild(), "Which disaster to loose")
   acts.append(["Bomb", "Fire on " + c.name if c else "Fire", app.doom_fire if bar == "" else Callable(), 5 if bar == "" else 0, bar if bar else row[5] + (". An act of war" if c.owner not in f.war else "") + "."])
  else: acts.append(["Bomb", "Choose a target", app.doom_aiming if bar == "" else Callable(), 5 if bar == "" else 0, bar if bar else row[5] + ". An act of war against whoever is there."])
 elif A.warship(sim, s) or A.role(s.unit.kind) == "Ballistic":
  var here = app.place_now()
  if A.strike_check(sim, f, s, here): here = s.at
  var no = A.strike_check(sim, f, s, here)
  acts.append(["Bomb", "Attack" + (" at " + here if no == "" else ""), app.fleet_strike.bind(here) if no == "" else Callable(), 5 if no == "" else 0, no if no else A.odds(sim, f, s, here)])
  if A.warship(sim, s): acts.append(["Target", "Hunting" if s.get("hunt", false) else "Hunt the enemy", app.fleet_hunt, 3 if s.get("hunt", false) else 0, "Looks for the enemy by itself every turn, fights them, and goes back to a shipyard to mend. Press again to take it back."])
  if A.warship(sim, s): acts.append(["Guard", "On guard" if s.get("guard", false) else "Guard", app.fleet_guard if not s.to else Callable(), 3 if s.get("guard", false) else 0, "+30% strength in defense until it moves or attacks."])
  var below = R.marks(sim, f, s)
  if below:
   app.bomb_pick = mini(app.bomb_pick, below.size() - 1)
   var c = below[app.bomb_pick]
   no = R.bombard_check(sim, f, s, c)
   var e = R.fuel(f)
   ui.choose(app.hud, 861, 612, 211, 34, below.map(func(q): return q.name), app.bomb_pick, func(i): app.bomb_pick = i; app.rebuild(), "The city to fire on")
   acts.append(["Target", "Bombard " + c.name, app.fleet_bombard.bind(c) if no == "" else Callable(), 5 if no == "" else 0, no if no else "Fires on the city below%s. A battery or planetary defense blunts it and fires back." % (" for %d %s" % [e[1], e[0].to_lower()] if e[1] else "")])
 var then = A.heir(sim, f, s.unit.kind) if not A.weapon(sim, s.unit.kind) and not A.HIRE.has(s.unit.kind) and not s.to else ""
 if then and then not in A.TRADERS.values():
  var bar_ = A.refit_check(sim, f, s)
  acts.append(["Promote", "Rebuild as " + then.to_lower(), app.fleet_refit if bar_ == "" else Callable(), 1, bar_ if bar_ else "Costs %d gold. It can set out next turn" % A.refit_price(sim, f, s)])
 if s.unit.kind in sim.Treasures.DIGGERS:
  var no = sim.Strata.sky_check(sim, f, s)
  var old = s.unit.kind == "Archeologist"
  var lost = sim.Strata.sky_sites(sim, f, scale, s.at) if old else []
  if not s.to: words = "Under the ground here: %s" % sim.Strata.the(sim.Strata.sky_top(sim, s.at).what) if old and not no else ("Remains known on this map: %s" % ", ".join(lost.slice(0, 5)) if lost else ("No remains known on this map. Survey more places." if old else "Worlds where life could stand may hide its bones."))
  acts.append(["Pin", "Excavate" if old else "Search for fossils", app.fleet_dig if no == "" else Callable(), 1, no if no else ("Open the top layer. What is found goes to your museums." if old else "Search this world once.")])
 # Down on the ground a settler has the same orders as one at home.
 if app.mode == "surface":
  words = "Settlers. %s a tile to walk there, then found the town." % app.Controls.word()
  var no = "Choose dry ground first" if app.surf_tile < 0 else sim.settle_check(s, app.surf_tile)
  acts = [["Camp", "Found floating city" if R.kind(sim, "planetary", s.at) in ["Gas giant", "Ice giant"] else ("Found town" if sim.breathable(f, s.at) else "Found dome city"), app.settle_here if no == "" else Callable(), 1, no if no else ("They build a city that floats over the clouds here." if R.kind(sim, "planetary", s.at) in ["Gas giant", "Ice giant"] else "They settle on this %s and become its first residents." % app.surface.w.tiles[app.surf_tile].bio.to_lower())],
   ["Space", "Return to orbit", app.close_surface, 0, "Back up to the star system, with these settlers in hand."],
   ["Skip", "Skip turn", app.skip_settler, 0, "No orders for these settlers this turn."]]
 var doors = A.beyond(sim, f, s) if app.mode != "surface" else []
 if doors: acts.append(["../production/splitgate", "Step through the gate", app.gate_step, 3 if app.gate_open else 1, "Any other gate of yours is one turn away: " + ", ".join(doors.slice(0, 4))])
 if doors and app.gate_open:
  var g = ui.panel(app.hud, 732, 606 - 38 * mini(8, doors.size()), 290, 8 + 38 * mini(8, doors.size()), ui.INK, ui.GOLD, 4)
  for j in mini(8, doors.size()): ui.fit(ui.btn(g, doors[j] + ("   ·   " + sim.galaxy.place_of(doors[j]) if scale == "stellar" and sim.galaxy.place_of(doors[j]) != sim.galaxy.place_of(s.at) else ""), 6, 6 + 38 * j, 278, 34, app.gate_to.bind(doors[j]), 0, "", 13), 278)
 var consort = sim.Bands.consort(sim, f, s) if app.mode != "surface" else null
 if consort: acts.append(["Combine", "Combine into " + sim.Siege.grown(s.unit), app.fleet_combine, 1, "Joins the other %s here. Strength %d%% of one ship." % [sim.unit_name(consort.unit).to_lower(), roundi(sim.Siege.WEIGHT[int(s.unit.get("force", 1))] * 100)]])
 if app.mode != "surface" and scale == "planetary" and sim.Descent.ship(sim, s.unit) and R.kind(sim, "planetary", s.at) == "Home":
  var no = sim.Descent.check(sim, f, s)
  acts.append(["Target", "Go down to the surface", app.fleet_descend if no == "" else Callable(), 1, no if no else "Choose any ground you have seen. It can attack at once and hits very hard, but whatever stands below can shoot back, and air defenses, batteries and space age troops fire on it as it comes down."])
 elif app.mode != "surface" and scale == "planetary" and sim.Descent.ship(sim, s.unit) and not s.to and sim.Descent.below(sim, f, s.at):
  var no = sim.Descent.raid_check(sim, f, s)
  var o = sim.Descent.raid_odds(sim, f, s, sim.Descent.below(sim, f, s.at))
  acts.append(["Target", "Go down and attack the towns", app.fleet_raid if no == "" else Callable(), 5 if no == "" else 0, no if no else "Takes about %d of their %d strength. The garrison%s will cost it about %d HP." % [o[0], sim.Armada.town_guard(sim, sim.Descent.below(sim, f, s.at), "planetary", s.at), " and batteries" if o[2] else "", o[1]]])
 if app.mode != "surface" and scale == "planetary" and sim.UNITS.has(s.unit.kind):
  var no = R.land_check(sim, f, s) if not s.has("route") else "Close its trade route first"
  acts.append(["Skip" if folk else "Home", "Return to the planet", app.fleet_land if no == "" else Callable(), 0, no if no else "Lands beside one of your cities."])
 for up in [true, false]:
  if app.mode == "surface" or up and scale == "galactic" or not up and scale == "planetary": continue
  var no = A.shift_check(sim, f, s, up)
  acts.append(["Star" if up else "Space", ("Leave for the stars" if scale == "planetary" else "Leave the galaxy") if up else ("Enter the star system" if scale == "stellar" else "Enter " + s.at), app.fleet_shift.bind(up) if no == "" else Callable(), 0, no if no else ("Rises to the next map." if up else "Goes down to the map below.")])
 acts.append(["Pin", "Go to it", app.surface.focus.bind(maxi(0, app.surf_tile)) if app.mode == "surface" else app.pick_place.bind(s.at), 0, "Centers the map on this fleet."])
 acts.append(["Delete", "Press again to disband" if app.confirming == s.unit.uid else "Disband", app.fleet_disband, 5, "Removes this unit for good. Nothing is refunded."])
 var d = ui.panel(app.hud, 289, 652, 862, 140, ui.INK, ui.LINE, 6)
 d.name = "FleetCommands"
 ui.block(d, 1, 1, 260, 138, Color("2f9a955c"))
 ui.block(d, 260, 12, 1, 116, ui.LINE)
 ui.icon(d, sim.Emblems.of(sim.title(s.unit.kind)), 15, 13, 31)
 ui.fit(ui.txt(d, sim.unit_name(s.unit), 56, 8, 194, 36, 18, ui.PALE, true), 192)
 ui.txt(d, "HP  %d" % s.unit.hp, 16, 48, 85, 23, 15, ui.TEXT)
 ui.txt(d, "Under way" if s.to else ("Acted" if s.get("spent", -1) == sim.turn else ("On guard" if s.get("guard", false) else "Ready")), 85, 48, 157, 23, 14, ui.SEA, false, 2)
 ui.meter(d, 16, 76, 226, s.unit.hp * 0.01, Color("93c487"))
 ui.txt(d, "Holds  %d of %d goods" % [R.LOAD, R.HOLD] if trader else ("One use" if arm and not sim.Doom.ARMS[s.unit.kind][4] else "Strength  %d" % R.might(sim, f, s)), 16, 88, 136, 25, 15)
 if s.scale == "stellar": ui.txt(d, "Tank  %d" % s.get("tank", 0), 141, 88, 101, 25, 15, ui.TEXT, false, 2)
 if s.to: ui.meter(d, 16, 120, 226, float(sim.turn - s.since) / maxf(1.0, s.due - s.since), ui.GOLD)
 ui.glyph(d, "Close", 821, 7, 33, 31, app.pick_fleet.bind(-1), "Deselect", 2, 16)
 ui.fit(ui.txt(d, words, 276, 7, 540, 30, 14, ui.MUTED), 540)
 var info = ui.panel(app.hud, 289, 552, 330, 92, ui.INK, ui.GOLD, 4, false)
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
   info.position.x = clampf(289 + x + 33 - 165.0, 289.0, 821.0)
   info.visible = true)
  b.mouse_exited.connect(func(): info.visible = false)

# ---- the three maps

## Whether the menu of the settlement is open, and not just the place itself.
static func hub(app, scale, place): return app.hub == place and Info.opens(app, scale, place)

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
 var Kinds = sim.Starkinds
 if place == sys.key and not sys.own and Kinds.sort(sys.star)[2]: facts.push_front(Kinds.sort(sys.star)[2] + ".")
 if b.has("sort"): facts = [b.sort[5] + "."]
 if b.get("living", false):
  facts = [b.nature.words + ".", "A living world. Its seas, plants and beasts are like nothing at home."]
  var goods = sim.Aliens.goods(sim, sys.star.name)
  if goods: facts.append("Goods: " + ", ".join(goods.map(func(g): return "%s (like %s)" % [g.name, g.like.to_lower()])))
  if goods: facts.append("Country: " + ", ".join(goods.map(func(g): return g.biome)))
  facts.append("   ·   ".join(sim.Aliens.notes(sim.Aliens.wild(sim, place))))
 if b.has("period"): facts.append("%s: %.1f turns" % ["Year" if not host else "Goes round in", absf(b.period)] + ("   ·   backward" if b.period < 0.0 else ""))
 if b.has("turning"): facts.append(Kinds.spin_words(b))
 if kind not in ["Home", "Star"]:
  var plan = sys.transfer(place, sim.turn)
  facts.append("Transfer: %s" % turns(plan[0]) + ("   ·   window opens in %d" % plan[1] if plan[1] else "   ·   window open"))
 if f.space.probed.has(place): facts.append("Surveyed")
 if f.space.sites.has(place): facts.append("Site: " + f.space.sites[place])
 var missions = []
 var ways = []
 if kind in ["Terrestrial", "Moon", "Dwarf", "Gas giant", "Ice giant"]: ways.append(["Travel to the surface", "Atlas", "Floating cities ride its clouds" if kind in ["Gas giant", "Ice giant"] else "Walk its ground, found towns and change the land", "" if sim.surface_open(f, place) else "Send a probe here first", app.open_surface.bind(place)])
 for k in sys.MISSIONS:
  var m = sys.MISSIONS[k]
  if kind not in m[3] or k in ["Colony", "Probe", "Orbital station"]: continue
  if f.space.missions.any(func(e): return e.target == place and e.kind == k) or k == "Probe" and f.space.probed.has(place) or f.space.sites.get(place, "") == k: continue
  missions.append([k, sim.Emblems.of({"Probe": "Satellite", "Mining station": "Mine", "Colony": "Settler", "Outpost": "Lunar port"}.get(k, "Orbital station")), "%d component%s   ·   %s" % [m[1], "" if m[1] == 1 else "s", m[2]], sim.mission_check(k, place), app.send_mission.bind(k)])
 var under = {"Home": "Terrestrial", "Star": Kinds.words(sys.star) if not sys.own else "Class %s star" % sys.star["class"]}.get(kind, b.sort[0] if b.has("sort") else kind) + ("   ·   moon of " + host.name if host else ("   ·   %.2f AU" % b.a if b.has("a") else ""))
 if not hub(app, "planetary", place): return Info.show(app, "planetary", place, "Home world" if kind == "Home" else (sys.star.name if place == sys.key else place), under, facts)
 left(app, "planetary", place, "Home world" if kind == "Home" else (sys.star.name if place == sys.key else place), under, missions, facts, false, ways)
 right(app, place)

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
 if i != gx.home and sim.Starkinds.sort(sys)[2]: facts = [sim.Starkinds.sort(sys)[2] + "."]
 if sys.has("in"): facts.append("In %s, another galaxy" % sys["in"])
 elif i != gx.home: facts.append("%d light years from home   ·   messages take %s" % [int(gx.distance(i)), turns(gx.voyage(i, "Warp probe")[1])])
 facts.append(("%d worlds, %d living" % [sys.worlds, sys.habitable]) if seen else "Nobody has looked at it yet")
 if seen and i != gx.home:
  var goods = sim.Aliens.goods(sim, sys.name)
  if goods: facts.append("Goods: " + ", ".join(goods.map(func(g): return g.name)))
 if st.colonies.has(sys.name):
  var cs = sim.colony_state(f, sys.name)
  facts.append("Colony, %s old%s" % [turns(cs.age), "   ·   autonomous: its culture has drifted from home" if cs.autonomous else ""])
 var q = gx.polity_of(i)
 if q: facts.append(("Sphere of the " + q.name) if sim.ties.contacts(f).has(q.name) else "Inside a foreign sphere, not yet contacted")
 if sim.Realms.station_at(f, sys.name): facts.append("An interstellar station of yours is here")
 var missions = []
 var ways = [["Enter the star system", "Space", "See its worlds, build there and send missions", "" if seen and sim.sky(sys.name).bodies else ("Send a star probe first" if not seen else "No worlds circle it"), app.enter_system.bind(sys.name)]]
 if sys.has("in"): ways.append(["Back to the cosmic web", "Atlas", "Leave %s" % sys["in"], "", app.open_cosmos])
 if i != gx.home:
  for k in gx.VOYAGES:
   var v = gx.VOYAGES[k]
   # People go out as settlers, built and flown like any other ship.
   if k != "Warp probe" or seen or sys.has("in") or st.voyages.any(func(e): return e.target == sys.name): continue
   missions.append([k, sim.Emblems.of({"Warp probe": "Satellite", "Generation ship": "Star ark"}.get(k, "Settler")), "%d components   ·   %s   ·   %s" % [v[1], turns(gx.voyage(i, k)[0]), v[3]], sim.voyage_check(k, sys.name), app.send_voyage.bind(k)])
 if st.colonies.has(sys.name) and sim.colony_state(f, sys.name).autonomous and sys.name not in st.get("charters", []): missions.push_front(["Grant a charter", "Government", "20 gold   ·   an autonomous colony without one may declare independence", "", app.grant_charter.bind(sys.name)])
 if not hub(app, "stellar", sys.name): return Info.show(app, "stellar", sys.name, sys.name if i != gx.home else "Home system", sim.Starkinds.words(sys) if i != gx.home else "Class %s star" % sys.cls, facts)
 left(app, "stellar", sys.name, sys.name if i != gx.home else "Home system", sim.Starkinds.words(sys) if i != gx.home else "Class %s star" % sys.cls, missions, facts, false, ways)
 right(app, sys.name, "stellar")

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
 var form = cs.sort(g)
 var facts = ["Home. Filaments of galaxies run out from here between vast empty voids."] if i == 0 else ["%d million light years away" % int(g.pos.length() * 3.26)]
 if i: facts.push_front(form[4] + ".")
 if chart.has(g.name): facts.append("Charted on turn %d   ·   +3 science" % chart[g.name])
 facts.append("The Hush holds this cluster" if node in R.state(f).hush else ("This cluster is joined to home" if R.network(sim, f).has(node) else "No open filament leads here yet"))
 var stars_ = sim.galaxy.inside(g.name)
 if i and g.name in sim.galaxy.entered: facts.append("%d systems, %d of them seen" % [stars_.size(), stars_.filter(func(x): return f.stars.probed.has(x.name)).size()])
 var ways = [["Go in among its stars", "Star", "Every galaxy has suns, worlds and peoples of its own", "" if app.galaxy_way() else "Send a void probe first", app.open_galaxy.bind(g.name)]]
 var missions = ([["Wormhole expedition", "Space", "%d components   ·   %s   ·   charts this galaxy, +3 science" % [cs.EXPEDITION.components, turns(cs.turns_to(i))], cs.check(sim, f, g.name), app.launch_expedition]] if i and not chart.has(g.name) else [])
 if not hub(app, "galactic", g.name): return Info.show(app, "galactic", g.name, g.name if known or i == 0 or chart.has(g.name) else "Unnamed galaxy", form[0] + ("   ·   in a cluster" if g.cluster else "   ·   on a filament"), facts)
 left(app, "galactic", g.name, g.name if known or i == 0 or chart.has(g.name) else "Unnamed galaxy", form[0] + ("   ·   in a cluster" if g.cluster else "   ·   on a filament"), missions, facts, false, ways)
 right(app, g.name, "galactic")
