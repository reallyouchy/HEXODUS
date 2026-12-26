extends RefCounted
## The ground of another world. Everything here is the interface of the home world: the bar and rulers along the top, a
## town's menu at the left with its stores at the right, the unit in hand at the bottom, the small map and the turn button.
const Realms = preload("res://src/ui/realms.gd")

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var f = sim.p
 var place = app.body_sel
 app.top_bar()
 app.leader_row()
 ui.btn(app.hud, "‹   Leave " + place, 580, 100, 280, 42, app.close_surface, 1, "Up to its star system   ·   Esc", 17, true)
 var O = app.outland
 O.marks = {}
 var mine = app.lands.get(f.id, [{}])[0]
 if app.shaping: for t in mine: if sim.region_check(place, app.shaping[0], app.shaping[1], t) == "": O.marks[t] = true
 if app.town_sel not in sim.outposts(f, place): app.town_sel = -1
 var s = app.fleet_here()
 if s and app.surf_tile < 0: app.surf_tile = app.landing_tile(s)
 O.settle(app.surf_tile if s else -1)
 if app.town_sel >= 0:
  app.place_shut = false
  var many = sim.outposts(f, place).size()
  var under = "%s on %s   ·   %d of 6" % ["Town" if sim.breathable(f, place) else "Dome city", place, many]
  var t = app.surface.w.tiles[app.town_sel]
  var m = sim.made(f, place)
  var facts = ["Built on %s, %s." % [t.bio.to_lower(), t.kind.to_lower()] if t.bio != t.kind else "Built on %s." % t.bio.to_lower(), "People can breathe under the open sky." if sim.breathable(f, place) else ("Thin air. Cities need domes." if m.Air > 0 else "No air. Cities need domes.")]
  for k in ["Air", "Warmth", "Water"]: if m[k]: facts.append("%s changed by %+d" % [{"Air": "Air", "Warmth": "Warmth", "Water": "Seas"}[k], m[k]])
  Realms.left(app, "planetary", place, sim.outpost(f, place, app.town_sel), under, [], facts, true)
  if app.city_tab != "Population": Realms.right(app, place)
 var todo = app.ground_todo()
 var b = ui.btn(app.hud, todo[0] if todo else "End Turn", 1186, 722, 182 if todo else 236, 70, app.ground_next, 1, "Space or Enter" + ("   ·   Shift+Enter ends the turn now" if todo else ""), 15 if todo else 25, true)
 if todo: ui.glyph(app.hud, "Skip", 1372, 722, 50, 70, app.ground_skip, "Skip   ·   " + todo[0].to_lower(), 0, 24)
 else: ui.icon(b, "Next", 194, 20, 30, ui.DARK)
 Realms.corner(app)
 if not app.debug_on: preload("res://src/ui/notes.gd").show(app)
 app.research_box(app.ready_techs())
 Realms.fleet(app, "planetary")
