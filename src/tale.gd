extends RefCounted
## The scenario on the maker's table: the same dictionary that a scenario file holds, and every change the maker makes to it.
## The map lies in the maker beside it, and joins the file when it is saved. See src/scenario.gd for what each field does.
const Scenario = preload("res://src/scenario.gd")
var app
var maker
var s = {}
var open = false          # whether the story side is shown, and not the brushes
var tab = "Scenario"
var who = ""              # the people in hand
var city = null           # the city in hand, one of who's
var army = null           # the troops in hand
var hold = ""             # what a click on the map does: "", "city", "army", "land", "state", "capital"
var kind = "Musketeers"
var picking = Callable()  # a place asked for by a form, instead
var owners = {}
var goal = 0
var event = 0
var file = ""

func _init(a, m):
 app = a
 maker = m
 blank()

func blank():
 s = {"format": 1, "name": "New scenario", "about": "", "brief": "", "start": {"year": 1000, "month": 1}, "step": 12, "you": "", "peoples": {}, "states": [], "goals": [], "events": []}
 who = ""
 city = null
 army = null
 goal = 0
 event = 0
 file = ""

## Opens a file, with the map it is played on.
func take(path):
 var got = Scenario.open(path)
 if got == null: return false
 blank()
 s = got
 file = path if path.begins_with("user://") else ""
 for k in ["peoples"]: if not s.get(k) is Dictionary: s[k] = {}
 for k in ["states", "goals", "events"]: if not s.get(k) is Array: s[k] = []
 for id in s.peoples: for k in ["cities", "units", "claims", "war", "allies"]: if not s.peoples[id].get(k) is Array: s.peoples[id][k] = []
 who = s.get("you", "")
 var map = s.get("map", {})
 if map.has("paint") and maker.Paint.sound(map.paint): maker.load_map(map.paint)
 else:
  maker.grown({"freq": int(map.freq)} if map.has("freq") else {"depth": int(map.get("depth", 5))}, int(map.get("seed", 1775)), map.get("type", "terra") == "terra")
 maker.title = s.get("name", "")
 measure()
 return true

## The whole scenario as it would be written down. The Earth as the game makes it is only named. A painted map is written out.
func whole():
 var out = s.duplicate(true)
 var map = s.get("map", {})
 if maker.pure.is_empty():
  out.map = {"paint": maker.map()}
  for k in ["wonders", "plenty"]: if map.has(k): out.map[k] = map[k]
 else:
  out.map = maker.pure.duplicate()
  for k in ["wonders", "plenty"]: if map.has(k): out.map[k] = map[k]
 return out

func save():
 var out = whole()
 file = Scenario.keep(out, file.get_file().get_basename() if file else "")
 return file

# ---- peoples
func me(): return s.peoples.get(who, null)
func fresh_id(taken, stem):
 var n = 1
 while taken.has("%s%d" % [stem, n]): n += 1
 return "%s%d" % [stem, n]
func free_looks(but = ""): return app.sim.RULERS.map(func(r): return r[6]).filter(func(k): return k == but or not s.peoples.values().any(func(f): return f.get("look", "") == k))
func add_people(look = ""):
 if not look: look = free_looks()[0]
 var row = app.sim.RULERS.filter(func(r): return r[6] == look)[0]
 var id = fresh_id(s.peoples, "p")
 s.peoples[id] = {"look": look, "name": row[0], "ruler": row[1], "age": 5, "cities": [], "units": [], "claims": [], "war": [], "allies": []}
 if s.you == "": s.you = id
 who = id
 city = null
 army = null
 return id
func drop_people():
 var id = who
 s.peoples.erase(id)
 for f in s.peoples.values():
  for k in ["war", "allies"]: f[k].erase(id)
  for k in ["opinion", "pacts"]: if f.has(k): f[k].erase(id)
  for c in f.cities: if c.has("hearts"): c.hearts.erase(id)
 who = s.peoples.keys()[0] if s.peoples else ""
 if s.you == id: s.you = who
 city = null
 army = null
 measure()
## "peace", "war" or "allied", the same on both sides however the file says it.
func terms(a, b):
 for pair in [[a, b], [b, a]]:
  if pair[1] in s.peoples[pair[0]].get("war", []): return "war"
  if pair[1] in s.peoples[pair[0]].get("allies", []): return "allied"
 return "peace"
func set_terms(a, b, how):
 for pair in [[a, b], [b, a]]:
  for k in ["war", "allies"]:
   if not s.peoples[pair[0]].has(k): s.peoples[pair[0]][k] = []
   s.peoples[pair[0]][k].erase(pair[1])
 if how == "war": s.peoples[a].war.append(b)
 if how == "allied": s.peoples[a].allies.append(b)
func pacts(a, b): return s.peoples[a].get("pacts", {}).get(b, []) + s.peoples[b].get("pacts", {}).get(a, [])
func set_pact(a, b, k, yes):
 for pair in [[a, b], [b, a]]:
  var f = s.peoples[pair[0]]
  if f.has("pacts") and f.pacts.has(pair[1]):
   f.pacts[pair[1]].erase(k)
   if f.pacts[pair[1]].is_empty(): f.pacts.erase(pair[1])
 if yes:
  if not s.peoples[a].has("pacts"): s.peoples[a].pacts = {}
  s.peoples[a].pacts.get_or_add(b, []).append(k)

# ---- names that others point to
func all_cities():
 var out = []
 for f in s.peoples.values(): for c in f.get("cities", []): out.append(c.name)
 return out
func rename_city(c, to):
 var was = c.name
 c.name = to
 for f in s.peoples.values():
  if f.get("capital", "") == was: f.capital = to
  for u in f.get("units", []): if u.get("at") is String and u.at == was: u.at = to
 for g in s.goals: if g.has("cities"): g.cities = g.cities.map(func(k): return to if k == was else k)
 for e in s.events:
  for r in e.get("when", []) + e.get("then", []):
   if r.get("city", "") == was: r.city = to
   if r.get("at") is String and r.at == was: r.at = to
func rename_event(e, to):
 for o in s.events: for r in o.get("when", []): if r.get("event", "") == e.id: r.event = to
 e.id = to

# ---- the map
func here(i):
 var ll = maker.w.latlon(maker.w.tiles[i].p)
 return [snappedf(ll[0], 0.01), snappedf(ll[1], 0.01)]
func tile(at):
 if at is String:
  for f in s.peoples.values(): for c in f.get("cities", []): if c.name == at: return tile(c.at)
  return -1
 if not at is Array: return clampi(int(at), 0, maker.w.tiles.size() - 1)
 return maker.w.nearest(maker.w.from_latlon(float(at[0]), float(at[1])))

## Where every city lies and whose the land is, found again after each change.
var spots = []
var land = {}
var pieces = []
func measure():
 spots = []
 pieces = []
 land = {}
 if not maker or maker.w.tiles.is_empty(): return
 for id in s.peoples:
  for c in s.peoples[id].get("cities", []):
   var i = tile(c.at)
   spots.append([i, id, c])
   land[i] = id
 for e in spots:
  for j in maker.w.patch(e[0], int(e[2].get("land", 1 if int(e[2].get("pop", 3)) < 4 else 2))):
   if not land.has(j) and not (maker.w.tiles[j].water and maker.w.near(j, e[0]) > 1.6): land[j] = e[1]
 for id in s.peoples:
  for q in s.peoples[id].get("claims", []):
   for j in maker.w.patch(tile([q[0], q[1]]), int(q[2]) if q.size() > 2 else 1): if not land.has(j) and not maker.w.tiles[j].water: land[j] = id
  for u in s.peoples[id].get("units", []): pieces.append([tile(u.at), id, u])
 for q in s.get("states", []): spots.append([state_tile(q), "", q])

func state_tile(q): return tile(q.at) if q.has("at") else tile(maker.Planet.Earth.STATE_HOMES.get(q.get("look", q.name), [0, 0]))
func colour(id):
 if not s.peoples.has(id): return Color("1c1c22")
 var f = s.peoples[id]
 if f.get("color", ""): return Color(f.color)
 return Color(app.sim.RULERS.filter(func(r): return r[6] == f.look)[0][7])

func draw(m):
 if not open: return
 var px = m.cell()
 var view = Rect2(Vector2.ZERO, m.size).grow(px)
 for i in land:
  var at = m.spot(m.w.tiles[i].p)
  if at == null or not view.has_point(at): continue
  m.marks.draw_circle(at, px * 0.5, Color(colour(land[i]), 0.42))
 var font = app.ui.BODY
 var size = clampi(int(px * 0.55), 12, 19)
 for e in pieces:
  var at = m.spot(m.w.tiles[e[0]].p)
  if at == null or not view.has_point(at): continue
  at += Vector2(0, px * 0.55 + 5)
  m.marks.draw_rect(Rect2(at - Vector2(5, 5), Vector2(10, 10)), colour(e[1]))
  m.marks.draw_rect(Rect2(at - Vector2(5, 5), Vector2(10, 10)), Color.WHITE if e[2] == army else Color.BLACK, false, 1.5)
 for e in spots:
  var at = m.spot(m.w.tiles[e[0]].p)
  if at == null or not view.has_point(at): continue
  var r = clampf(px * 0.32, 5.0, 11.0)
  m.marks.draw_circle(at, r + 2.0, Color.WHITE if e[2] == city else Color(0, 0, 0, 0.8))
  m.marks.draw_circle(at, r, colour(e[1]))
  if e[1] and s.peoples[e[1]].get("capital", "") == e[2].name: m.marks.draw_circle(at, r * 0.4, Color.WHITE)
  if px < 7.0 and not (e[1] and s.peoples[e[1]].get("capital", "") == e[2].name) and e[2] != city: continue
  m.marks.draw_string_outline(font, at + Vector2(r + 5, 5), e[2].name, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(0, 0, 0, 0.85))
  m.marks.draw_string(font, at + Vector2(r + 5, 5), e[2].name, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("ffe9b6"))

func click(i):
 if i < 0: return
 if picking.is_valid():
  var act = picking
  picking = Callable()
  act.call(here(i))
  return done()
 var found = null
 for e in spots: if e[0] == i: found = e
 match hold:
  "city":
   if found: take_city(found)
   elif me() == null: app.toast("Add a people first")
   elif maker.w.tiles[i].water or maker.w.tiles[i].kind in ["Mountains", "Volcano"]: app.toast("A city needs dry, open ground")
   else: place_city(i)
  "army":
   if me() == null: app.toast("Add a people first")
   else: place_army(i)
  "land":
   if me() == null: app.toast("Add a people first")
   else:
    var mine = me().claims.filter(func(q): return tile([q[0], q[1]]) == i)
    if mine: for q in mine: me().claims.erase(q)
    elif not maker.w.tiles[i].water: me().claims.append(here(i) + [0])
  "state":
   if found == null: place_state(i)
  _:
   if found: take_city(found)
   else: for e in pieces: if e[0] == i:
    who = e[1]
    army = e[2]
    city = null
    tab = "Cities"
 done()
func take_city(e):
 if e[1] == "": city = e[2]; army = null; who = who; tab = "Cities"; return
 who = e[1]
 city = e[2]
 army = null
 tab = "Cities"
func place_city(i):
 var used = all_cities()
 var row = app.sim.RULERS.filter(func(r): return r[6] == me().look)[0]
 var names = [row[2]] + Array(app.sim.Names.POOL.get(row[0], "").split("|", false))
 var free = names.filter(func(k): return k not in used)
 city = {"name": free[0] if free else "City %d" % (used.size() + 1), "at": here(i), "pop": 4, "loyalty": 80}
 me().cities.append(city)
 if me().cities.size() == 1: me().capital = city.name
 army = null
func place_army(i):
 var at = here(i)
 for e in spots: if e[0] == i and e[1] == who: at = e[2].name
 army = {"unit": kind, "at": at, "count": 1}
 me().units.append(army)
 city = null
func place_state(i):
 var free = app.sim.Clans.STATES.map(func(r): return r[0]).filter(func(k): return not s.states.any(func(q): return q.get("look", q.name) == k))
 if free.is_empty(): return
 city = {"name": free[0], "look": free[0], "at": here(i)}
 s.states.append(city)
func erase():
 if city != null:
  for f in s.peoples.values(): if city in f.cities:
   f.cities.erase(city)
   if f.get("capital", "") == city.name: f.capital = f.cities[0].name if f.cities else ""
  s.states.erase(city)
 if army != null: for f in s.peoples.values(): f.units.erase(army)
 city = null
 army = null
func done():
 measure()
 maker.marks.queue_redraw()
 app.rebuild()
