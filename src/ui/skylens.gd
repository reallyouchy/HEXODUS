extends RefCounted
## The small map beyond the ground has the same head as the one on the ground: a lens to choose, options for what is drawn,
## and a button that folds it away. A lens colours every place of the map it stands over, on the small map and round the
## places themselves.
const LENSES = ["Terrain", "Borders", "Climate", "Resources", "Hazards", "Population", "Religion", "Trade", "Diplomacy", "Settling"]
## The ground of another world has the lenses that a world without cities can answer.
const GROUND = [["Terrain", 0], ["Borders", 1], ["Climate", 2], ["Resources", 3]]
static var lens = 0
static var show = {"names": true, "units": true, "signs": true, "borders": true, "storms": true}

const COLD = Color("5f9be8")
const HOT = Color("ff6a3a")
const ORES = {"Iron": "d08a5a", "Aluminium": "cfd8de", "Copper": "e0904a", "Helium-3": "7fe0e8", "Antimatter": "ff7ad0", "Dark energy": "a07aff"}
const KEYS = {
"Climate": [["ff6a3a", "Hot"], ["9bd08a", "Mild"], ["5f9be8", "Cold"]],
"Resources": [["d08a5a", "Iron"], ["cfd8de", "Aluminium"], ["e0904a", "Copper"], ["7fe0e8", "Helium-3"], ["ff7ad0", "Antimatter"], ["a07aff", "Dark energy"]],
"Hazards": [["ff5a40", "Raiders"], ["ffb04a", "A disaster, now or coming"], ["b04a6a", "Black hole or the Hush"], ["8a8f96", "In ruins"]],
"Population": [["fff0a0", "Many live there"], ["5a7a4a", "Few live there"]],
"Religion": [["f0c464", "Follows your faith"], ["b08ad8", "Follows another faith"], ["5a6a74", "Your people, no single faith"]],
"Trade": [["f0c464", "On a trade route of yours"], ["67d8c4", "Could trade with you"]],
"Diplomacy": [["7deedb", "Yours"], ["e04a3a", "At war with you"], ["67d87a", "Allies"], ["b0a080", "At peace with you"]],
"Settling": [["7ae07a", "You can settle here"], ["e8c860", "Needs a probe first"], ["c0564a", "Somebody lives there"]]}

static var was = []
static var held = {}
## The colour of every place under the chosen lens: {place: colour}. Read again only when something could have changed.
static func tints(sim, view, scale):
 if lens == 0 or sim == null: return {}
 var key = [lens, sim.turn, sim.active, scale, view.get_instance_id(), view.nodes.size(), sim.p.get("realm", {}).get("fleet", []).size()]
 if key == was: return held
 was = key
 held = {}
 var R = sim.Realms
 var me = sim.p
 var seats = preload("res://src/domains.gd").seats(sim, view, scale)
 match LENSES[lens]:
  "Borders": for s in seats: held[s[0]] = s[2]
  "Climate": for k in view.nodes:
   var warm = 0.5
   if scale == "planetary":
    var b = view.system.find(k)
    if b == null or k == view.system.key: continue
    var mid = view.system.parent_of(k)
    warm = clampf(1.0 / sqrt(maxf(0.05, (mid if mid else b).get("a", 1.0))) - 0.5, 0.0, 1.0)
   elif scale == "stellar":
    var i = sim.galaxy.find(k)
    if i < 0: continue
    var at = "MKGFABO".find(sim.galaxy.systems[i].cls) if sim.galaxy.systems[i].cls else 0
    warm = maxf(0.0, at / 6.0)
   else: warm = 0.5
   held[k] = COLD.lerp(Color("9bd08a"), warm * 2.0) if warm < 0.5 else Color("9bd08a").lerp(HOT, warm * 2.0 - 1.0)
  "Resources": for k in view.nodes: if R.probed(sim, me, scale, k) and R.kind(sim, scale, k) != "": held[k] = Color(ORES.get(sim.Townships.lode(sim, scale, k)[0], "9aa4ab"))
  "Hazards":
   for k in view.nodes:
    var what = R.kind(sim, scale, k)
    if what in ["Black hole", "Neutron star"]: held[k] = Color("b04a6a")
    elif what == "Ruins": held[k] = Color("8a8f96")
   if me.has("realm"):
    for k in me.realm.get("hush", []): if view.nodes.has(k): held[k] = Color("b04a6a")
    for k in me.realm.get("raid", {}): if view.nodes.has(k): held[k] = Color("ff5a40")
   for e in sim.Tempests.all(sim): if e.scale == scale and view.nodes.has(e.place) and sim.Tempests.seen(sim, me, e): held[e.place] = Color("ffb04a")
  "Population": for s in seats:
   if s[1] < 0 or s[1] >= sim.players.size(): continue
   var f = sim.players[s[1]]
   if not f.has("space") or not f.has("stars") or not f.has("realm"): continue
   held[s[0]] = Color("5a7a4a").lerp(Color("fff0a0"), clampf(log(1.0 + sim.Townships.people(sim, f, scale, s[0])) / 5.0, 0.0, 1.0))
  "Religion": for s in seats:
   if s[1] < 0 or s[1] >= sim.players.size(): continue
   var f = sim.players[s[1]]
   var firm = f.get("faith", "") != "" and (R.home(sim, s[0]) or sim.Heavens.faithful(f, s[0]))
   if firm: held[s[0]] = Color("f0c464") if f.faith == me.faith else Color("b08ad8")
   elif f == me: held[s[0]] = Color("5a6a74")
  "Trade":
   for s in seats: if s[1] == me.id or s[1] >= 0 and s[1] < sim.players.size() and s[1] not in me.war: held[s[0]] = Color("67d8c4")
   if me.has("realm"): for s in me.realm.fleet: if s.has("route"): for k in [s.route.a, s.route.b]: if view.nodes.has(k): held[k] = Color("f0c464")
  "Diplomacy": for s in seats: held[s[0]] = Color("7deedb") if s[1] == me.id else (Color("e04a3a") if s[1] in me.war else (Color("67d87a") if s[1] in me.get("allies", []) else Color("b0a080")))
  "Settling":
   var taken = {}
   for s in seats: taken[s[0]] = s[1]
   for k in view.nodes:
    var what = R.kind(sim, scale, k)
    if what in ["", "Void", "Ruins"]: continue
    if taken.has(k): held[k] = Color("7deedb") if taken[k] == me.id else Color("c0564a")
    elif scale == "planetary" and what not in ["Terrestrial", "Moon", "Dwarf", "Gas giant", "Ice giant"]: continue
    elif scale == "stellar" and sim.galaxy.find(k) >= 0 and sim.galaxy.systems[sim.galaxy.find(k)].worlds == 0: continue
    else: held[k] = Color("7ae07a") if R.probed(sim, me, scale, k) else Color("e8c860")
 return held

## The head of the small map, with the same three controls in the same places as on the ground.
static func head(app, m, w):
 var ui = app.ui
 var ground = app.mode == "surface"
 var name = LENSES[lens]
 if ground:
  name = "Terrain"
  if app.surface: for e in GROUND: if e[1] == app.surface.lens: name = e[0]
 var picker = ui.btn(m, "", 6, 3, 150, 30, func(): app.lens_open = not app.lens_open; app.map_opts = false; app.rebuild(), 3 if app.lens_open else 2, "Choose a map lens   ·   L for the next one", 16)
 picker.name = "LensPicker"
 ui.txt(picker, name, 10, 1, 108, 28, 16, ui.TEXT)
 var up = app.lens_open
 picker.draw.connect(func(): picker.draw_polyline([Vector2(126, 18), Vector2(132, 12), Vector2(138, 18)] if not up else [Vector2(126, 12), Vector2(132, 18), Vector2(138, 12)], ui.GOLD, 2.0, true))
 ui.glyph(m, "Options", w - 92, 2, 39, 32, func(): app.map_opts = not app.map_opts; app.lens_open = false; app.rebuild(), "Map options", 3 if app.map_opts else 2, 20)
 ui.glyph(m, "Atlas", w - 47, 2, 39, 32, func(): app.mini_shut = not app.mini_shut; app.mini_big = false; app.rebuild(), "Collapse or expand the small map", 2, 21)

static func pick(app, k):
 if app.mode == "surface":
  app.surface.lens = GROUND[k][1]
  app.surface.rebuild()
 else: lens = k
 app.lens_open = false
 app.rebuild()
static func next(app):
 if app.mode == "surface":
  var at = 0
  for j in GROUND.size(): if GROUND[j][1] == app.surface.lens: at = j
  pick(app, (at + 1) % GROUND.size())
 else: pick(app, (lens + 1) % LENSES.size())

## Whatever the head has opened: the list of lenses, the options, or else what the colours of the lens mean.
static func menus(app, box):
 var ui = app.ui
 var ground = app.mode == "surface"
 var big = app.mini_big and not app.mini_shut
 var x = box.position.x + 6 if big else (18.0 if app.place_shut else 366.0)
 var foot = box.position.y - 8 if app.place_shut else 792.0
 var panel = func(h, rim):
  var d = ui.panel(app.hud, x, box.position.y + 40 if big else foot - h, 256, h, ui.INK, rim)
  d.name = "SkyMenu"
  d.z_index = 32
  return d
 if app.lens_open:
  var names = GROUND.map(func(e): return e[0]) if ground else LENSES
  var d = panel.call(names.size() * 31 + 10, ui.GOLD)
  for j in names.size():
   var lit = GROUND[j][1] == app.surface.lens if ground else j == lens
   ui.btn(d, names[j], 6, 6 + j * 31, 244, 28, pick.bind(app, j), 3 if lit else 0, "", 15)
 elif app.map_opts:
  var rows = []
  if ground: rows = [["Hex grid", app.surface.grid > 0.0, func(): app.surface.grid = 0.0 if app.surface.grid > 0.0 else 0.28; app.surface.terrain_mat.set_shader_parameter("grid", app.surface.grid)]]
  else:
   for e in [["Place names", "names"], ["Unit badges", "units"], ["Signs beside names", "signs"], ["Territory", "borders"], ["Storms and dangers", "storms"]]:
    var k = e[1]
    rows.append([e[0], show[k], func(): show[k] = not show[k]])
  var d = panel.call(rows.size() * 36 + 12, ui.LINE)
  for j in rows.size():
   var r = rows[j]
   var b = ui.btn(d, "", 6, 6 + j * 36, 244, 33, func(): r[2].call(); app.rebuild(), 3 if r[1] else 0)
   ui.txt(b, r[0], 12, 4, 160, 25, 15, ui.PALE if r[1] else ui.MUTED)
   ui.txt(b, "On" if r[1] else "Off", 172, 4, 60, 25, 14, ui.SEA if r[1] else ui.MUTED, false, 2)
 elif not ground and KEYS.has(LENSES[lens]) and not big:
  var rows = KEYS[LENSES[lens]]
  var d = panel.call(rows.size() * 24 + 12, ui.LINE)
  for j in rows.size():
   ui.put(d, ColorRect.new(), 12, 10 + j * 24, 14, 14).color = Color(rows[j][0])
   ui.txt(d, rows[j][1], 34, 4 + j * 24, 214, 24, 13, ui.TEXT)
