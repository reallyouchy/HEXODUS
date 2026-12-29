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
var hold = ""             # what a click on the map does: "", "city", "army", "state", "camp", "move", or a brush: "ground", "sight", "work"
var give = true           # whether the brush gives land, sight or works, or takes them away
var work = "Farm"         # what the works brush lays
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

const Paint = preload("res://src/paint.gd")
func brushing(): return hold in ["ground", "sight", "work"] and not picking.is_valid() and not (hold == "work" and standing(work))
## A building or a wonder, which is set on one tile and not laid with a brush.
func standing(k): return not Paint.Works.INFRA.has(k)

func blank():
 past = []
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
 if s.has("works") and not s.works is Dictionary: s.erase("works")
 for k in ["camps", "hidden", "absent"]: if s.has(k) and not s[k] is Array: s.erase(k)
 who = s.get("you", "")
 var map = s.get("map", {})
 taking = true
 if map.has("paint") and maker.Paint.sound(map.paint): maker.load_map(map.paint)
 else:
  maker.grown({"freq": int(map.freq)} if map.has("freq") else {"depth": int(map.get("depth", 5))}, int(map.get("seed", 1775)), map.get("type", "terra") == "terra")
 taking = false
 maker.title = s.get("name", "")
 measure()
 return true

## A map of another size has other tiles. What was painted on the old ones moves to the new ones that lie in the same place.
var taking = false
func resize(old, new):
 if taking or s.peoples.is_empty() and s.states.is_empty(): return
 var from = PackedInt32Array()
 from.resize(new.tiles.size())
 var hint = 0
 for i in new.tiles.size():
  hint = old.nearest(new.tiles[i].p) if i % 500 == 0 else old.locate(new.tiles[i].p, hint)
  from[i] = hint
 var move = func(row):
  var had = {}
  for i in Paint.unruns(row, old.tiles.size()): had[i] = true
  return Paint.runs(range(from.size()).filter(func(i): return had.has(from[i])))
 for f in s.peoples.values() + s.states: for k in ["ground", "sight"]: if f.has(k): f[k] = move.call(f[k])
 for k in s.get("works", {}): s.works[k] = move.call(s.works[k])
 for f in s.peoples.values(): for c in f.get("cities", []): c.erase("sites")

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
 for q in s.states:
  if q.get("overlord", "") == id: q.erase("overlord")
  if q.has("opinion"): q.opinion.erase(id)
 for f in s.peoples.values():
  for k in ["war", "allies"]: f[k].erase(id)
  for k in ["opinion", "pacts"]: if f.has(k): f[k].erase(id)
  for c in f.cities: for k in ["hearts", "faiths"]: if c.has(k): c[k].erase(id)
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
 # Each place is looked up once for as long as the map keeps its size.
 var key = [maker.w.tiles.size(), float(at[0]), float(at[1])]
 if not places.has(key): places[key] = maker.w.locate(maker.w.from_latlon(float(at[0]), float(at[1])), 0)
 return places[key]
var places = {}

## Where every city lies and whose the land is, found again after each change, by the rules of `Scenario.parcel` and `grounds`.
## Land is held by the id of a people, or by "@" and the place of a city state in the list.
var spots = []
var land = {}
var pieces = []
var towns_at = {}
var works_at = {}
var sites_at = {}
func measure():
 spots = []
 pieces = []
 land = {}
 towns_at = {}
 works_at = {}
 sites_at = {}
 if not maker or maker.w.tiles.is_empty(): return
 var w = maker.w
 var n = w.tiles.size()
 var order = ([s.you] if s.peoples.has(s.you) else []) + s.peoples.keys().filter(func(id): return id != s.you)
 var seats = []
 for id in order:
  var f = s.peoples[id]
  for c in f.get("cities", []):
   var i = tile(c.at)
   spots.append([i, id, c])
   var pop = int(c.get("pop", 3))
   var wide = int(c.get("land", f.get("land", 0)))
   seats.append([pop + 100 * int(c.name == f.get("capital", "")), i, id, wide if wide else (1 if pop < 4 else (2 if pop < 9 else 3)), [i]])
   for k in c.get("sites", {}): sites_at[int(c.sites[k])] = k
 for k in s.get("states", []).size():
  var q = s.states[k]
  var i = state_tile(q)
  spots.append([i, "@%d" % k, q])
  seats.append([5, i, "@%d" % k, clampi(int(q.get("land", 1)), 1, 4), [i]])
 for q in s.get("camps", []): spots.append([tile(q.at), "!", q])
 for e in spots: if e[1] != "!": towns_at[e[0]] = e
 for q in s.get("hidden", []): spots.append([tile(q.at), "?", q])
 seats.sort_custom(func(a, b): return a[0] > b[0])
 for r in seats: land[r[1]] = r[2]
 for ring in range(1, 6):
  for r in seats:
   if ring > r[3]: continue
   for i in r[4].duplicate():
    for j in w.tiles[i].adj:
     if land.has(j) or w.near(r[1], j) > ring + 0.45 or w.tiles[j].water and w.near(r[1], j) > 1.6: continue
     land[j] = r[2]
     r[4].append(j)
 for id in order:
  var want = {}
  for q in s.peoples[id].get("claims", []): for j in w.patch(tile([q[0], q[1]]), int(q[2]) if q.size() > 2 else 1): if not land.has(j) and not w.tiles[j].water: want[j] = true
  var more = true
  while more:
   more = false
   for i in want.keys(): if w.tiles[i].adj.any(func(j): return land.get(j) == id):
    land[i] = id
    want.erase(i)
    more = true
  for u in s.peoples[id].get("units", []): pieces.append([tile(u.at), id, u])
 # Land that was painted is exactly as it was painted.
 for key in order + range(s.get("states", []).size()).map(func(k): return "@%d" % k):
  var row = holder(key)
  if not row.has("ground"): continue
  for i in land.keys(): if land[i] == key and not towns_at.has(i): land.erase(i)
  for i in Paint.unruns(row.ground, n): if not towns_at.has(i): land[i] = key
 for k in s.get("works", {}): for i in Paint.unruns(s.works[k], n): works_at.get_or_add(i, []).append(k)
 show()

func show():
 maker.show_land(land if open else {}, colour)
 maker.show_sight(found() if open and hold == "sight" and me() != null else null)

## The people or city state that a key of `land` stands for.
func holder(key): return s.states[int(key.trim_prefix("@"))] if key.begins_with("@") else s.peoples[key]
## Whose land the brush lays: the city state in hand, or else the people.
func hand():
 var k = s.states.find(city) if city != null else -1
 return "@%d" % k if k >= 0 else who

## The tiles a people starts with charts of: those painted for it, or what its age would know. See `Scenario.see`.
func found():
 var out = {}
 var f = me()
 var w = maker.w
 if f.has("sight"):
  for i in Paint.unruns(f.sight, w.tiles.size()): out[i] = true
  return out
 if not f.has("known") and not maker.pure.is_empty() and Scenario.Charts.fits({"map": maker.pure}) and f.get("cities", []).all(func(c): return c.at is Array): return Scenario.Charts.seen(w, s, who)
 var how = f.get("known", "all" if int(f.get("age", 5)) >= 9 else 38)
 if who != s.you and how is String: how = 25
 if how is String:
  for i in w.tiles.size(): out[i] = true
  return out
 var home = f.cities.filter(func(c): return c.name == f.get("capital", ""))
 if home.is_empty(): home = f.cities
 if home.is_empty(): return out
 var at = w.tiles[tile(home[0].at)].p
 var edge = cos(deg_to_rad(float(how)))
 for i in w.tiles.size(): if w.tiles[i].p.dot(at) > edge: out[i] = true
 return out

# ---- the brushes for land, sight and works
var stroke = {}
var past = []
## Remembers the scenario as it is, before it is changed on the map.
func mark():
 past.append(s.duplicate(true))
 if past.size() > 30: past.pop_front()
 stroke = {}
 if hold == "sight" and me() != null: stroke = found()

func undo():
 if past.is_empty(): return
 # The story and its words stay as they are now. Only what lies on the map goes back.
 var was = past.pop_back()
 for k in ["you", "peoples", "states", "camps", "works", "hidden"]:
  if was.has(k): s[k] = was[k]
  else: s.erase(k)
 city = null
 army = null
 if not s.peoples.has(who): who = s.you
 done()

func brush(ids):
 var w = maker.w
 match hold:
  "ground":
   var key = hand()
   if key == "": return
   for i in ids:
    # A city always stands on its own people's land, whatever is painted over it.
    if towns_at.has(i) or w.tiles[i].kind == "Deep ocean": continue
    var had = land.get(i)
    if (had == key) if give else (had != key): continue
    if had != null: stroke[had] = true
    stroke[key] = true
    if give: land[i] = key
    else: land.erase(i)
    maker.give(i, key if give else null, colour(key))
  "sight":
   if me() == null: return
   for i in ids:
    if give: stroke[i] = true
    else: stroke.erase(i)
   maker.show_sight(stroke)
  "work":
   for i in ids: lay(i)

## Why something cannot be built on a tile, or "".
func refuses(i, k):
 var t = maker.w.tiles[i]
 var rule = Paint.Works.INFRA.get(k, Paint.Works.SITES.get(k, {}))
 var boats = rule.get("river", false) and t.has("wide")
 if t.water != rule.get("water", false) and not boats: return "It belongs on the water" if rule.get("water", false) else "It belongs on land"
 if t.kind == "Volcano" or t.kind == "Mountains" and "Mountains" not in rule.get("kinds", []): return "Too steep"
 if t.has("marvel"): return "Nothing can be built on a natural wonder"
 if towns_at.has(i) and not Paint.Works.INFRA.get(k, {}).get("link", false): return "The city covers this tile"
 return ""

func slot(k): return {"Power lines": "cable", "Water main": "pipe", "Levee": "dyke", "Floodwall": "dyke"}.get(k, "road" if Paint.Works.INFRA[k].get("link", false) else "field")
func lay(i):
 var here = works_at.get(i, [])
 if not give:
  if here.is_empty(): return
  for k in here: stroke[k] = true
  works_at.erase(i)
  return
 if work in here or refuses(i, work): return
 for k in here.filter(func(o): return slot(o) == slot(work)):
  here.erase(k)
  stroke[k] = true
 here.append(work)
 works_at[i] = here
 stroke[work] = true

func fresh_marks(): maker.marks.queue_redraw()

## The end of a stroke: what was painted goes into the scenario.
func lift():
 match hold:
  "ground": for key in stroke: holder(key).ground = Paint.runs(land.keys().filter(func(i): return land[i] == key))
  "sight": if me() != null: me().sight = Paint.runs(stroke.keys())
  "work":
   if not s.has("works"): s.works = {}
   for k in stroke:
    var all = works_at.keys().filter(func(i): return k in works_at[i])
    if all: s.works[k] = Paint.runs(all)
    else: s.works.erase(k)
   if s.works.is_empty(): s.erase("works")
 done()

func state_tile(q): return tile(q.at) if q.has("at") else tile(maker.Planet.Earth.STATE_HOMES.get(q.get("look", q.name), [0, 0]))
func colour(id):
 if id == "!": return Color("d8402f")
 if id == "?": return Color("7a4fb0")
 if id.begins_with("@"):
  # A city state wears the colour of its archetype here as it will in the game.
  var q = s.states[int(id.trim_prefix("@"))]
  var A = app.sim.Heraldry.Archetypes
  var kind = [q.get("archetype", ""), A.named(q.get("name", "")), A.named(q.get("look", "")), "Cultural"].filter(func(k): return A.ALL.has(k))[0]
  return A.hue(kind).darkened(0.1)
 if not s.peoples.has(id): return Color("1c1c22")
 var f = s.peoples[id]
 if f.get("color", ""): return Color(f.color)
 return Color(app.sim.RULERS.filter(func(r): return r[6] == f.look)[0][7])

const ROADS = {"Path": Color("8a6a45"), "Stone road": Color("a89f8f"), "Road": Color("d9c9a4"), "Highway": Color("2b2d33"), "Railroad": Color("7a2f22"), "cable": Color("ffd24a"), "pipe": Color("58b7e6"), "Levee": Color("8a7a4a"), "Floodwall": Color("b4b1a8")}
func emblem(k): return app.sim.Emblems.of(k)
func draw(m):
 if not open: return
 var px = m.cell()
 var view = Rect2(Vector2.ZERO, m.size).grow(px)
 var on = func(i):
  var at = m.spot(m.w.tiles[i].p, m.lift_of(m.w.tiles[i]))
  return at if at != null and view.has_point(at) else null
 # Roads and lines first, from tile to tile, then what stands on the ground.
 for i in works_at:
  var at = on.call(i)
  if at == null: continue
  for k in works_at[i]:
   var way = slot(k)
   if way == "field": continue
   var off = Vector2(0, px * {"road": 0.0, "cable": -0.16, "pipe": 0.16, "dyke": 0.08}[way])
   var col = ROADS.get(k, ROADS.get(way))
   var joined = false
   for j in m.w.tiles[i].adj:
    var o = works_at.get(j, []).filter(func(x): return slot(x) == way)
    if o.is_empty() and not towns_at.has(j): continue
    joined = true
    if o and j < i: continue
    var to = m.spot(m.w.tiles[j].p, m.lift_of(m.w.tiles[j]))
    if to == null or absf(to.x - at.x) > m.size.x * 0.5: continue
    m.marks.draw_line(at + off, to + off, Color(0, 0, 0, 0.55), maxf(2.0, px * 0.16), true)
    m.marks.draw_line(at + off, to + off, col, maxf(1.2, px * 0.09), true)
   if not joined: m.marks.draw_circle(at + off, maxf(1.5, px * 0.1), col, true, -1.0, true)
 if px > 6.0:
  for i in works_at:
   var k = works_at[i].filter(func(x): return slot(x) == "field")
   var at = on.call(i) if k and not sites_at.has(i) else null
   if at != null: m.badge(at, clampf(px * 0.27, 3.5, 14.0), Color("8fd0c4"), m.pic(emblem(k[0])), Color("e9f6ee"), Color("1f5a52"))
 for i in sites_at:
  var at = on.call(i)
  if at != null: m.badge(at, clampf(px * 0.34, 4.0, 17.0), Color("ffd76a"), m.pic(emblem(sites_at[i])), Color("fff0c2"), Color("4a3413"))
 # Troops: one badge for each tile, in the colour of their people, with how many stand there.
 var hosts = {}
 for e in pieces: hosts.get_or_add(e[0], []).append(e)
 for i in hosts:
  var at = on.call(i)
  if at == null: continue
  var group = hosts[i]
  var top = group[0]
  for e in group: if e[2] == army: top = e
  var r = clampf(px * 0.3, 4.0, 14.0)
  if towns_at.has(i): at += Vector2(0, clampf(px * 0.36, 5.0, 15.0) + r + 2)
  if px < 7.0 and not towns_at.has(i) or top[2] == army or px >= 7.0:
   m.badge(at, r, Color.WHITE if top[2] == army else colour(top[1]).lightened(0.25), m.pic(emblem(top[2].unit)) if r > 5.0 else null, Color.WHITE, colour(top[1]).darkened(0.55))
   var many = group.reduce(func(a, e): return a + int(e[2].get("count", 1)), 0)
   if many > 1 and r > 8.0: m.caption(at + Vector2(r * 0.9, r * 0.75), str(many), 12, Color.WHITE)
 # Towns, the greatest first, so that a name gives way to a greater one.
 var rows = spots.duplicate()
 var weight = func(e): return 1000 * int(e[2] == city) + 100 * int(not e[1].begins_with("@") and e[1] not in ["!", "?"] and s.peoples[e[1]].get("capital", "") == e[2].name) + int(e[2].get("pop", 3))
 rows.sort_custom(func(a, b): return weight.call(a) > weight.call(b))
 var taken = []
 var font = app.ui.BODY
 var size = clampi(int(px * 0.55), 12, 17)
 for e in rows:
  var at = on.call(e[0])
  if at == null: continue
  var seat = weight.call(e) % 1000 >= 100
  var camp = e[1] == "!"
  var find = e[1] == "?"
  var state = e[1].begins_with("@")
  var r = clampf(px * 0.36, 4.5, 15.0) * (1.15 if seat else 1.0)
  var hue = colour(e[1])
  var look = "../production/rebel" if camp else (treasure_icon(e[2].name) if find else ("../production/free" if state else "../civilizations/" + str(s.peoples[e[1]].look)))
  m.badge(at, r, Color.WHITE if e[2] == city else (Color("ffd76a") if seat else (hue.lightened(0.45) if state else Color("f2ead6"))), m.pic(look) if r > 6.0 else null, Color.WHITE if hue.get_luminance() < 0.6 else Color("20242a"), Color("5a1712") if camp else hue)
  if px < 7.0 and not seat and e[2] != city: continue
  var words = str(e[2].get("name", e[2].get("clan", ""))) + ("" if camp or not e[2].has("pop") else "   %d" % int(e[2].pop))
  var wide = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 14
  var box = Rect2(at + Vector2(-wide * 0.5, -r - size - 10), Vector2(wide, size + 7))
  if e[2] != city and taken.any(func(o): return o.intersects(box)): continue
  taken.append(box)
  m.marks.draw_style_box(plate(hue if not camp else Color("d8402f")), box)
  m.marks.draw_string(font, box.position + Vector2(7, size + 1), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("ffe9b6") if e[2] == city or seat else Color("f3efe4"))

var plates = {}
func plate(hue):
 if not plates.has(hue):
  var b = StyleBoxFlat.new()
  b.bg_color = Color(hue.darkened(0.72), 0.92)
  b.border_color = hue.lightened(0.15)
  b.set_border_width_all(2)
  b.set_corner_radius_all(4)
  plates[hue] = b
 return plates[hue]

func click(i):
 if i < 0: return
 if picking.is_valid():
  var act = picking
  picking = Callable()
  act.call(here(i))
  return done()
 var there = null
 for e in spots: if e[0] == i: there = e
 var t = maker.w.tiles[i]
 var bars = "A city needs dry, open ground" if t.water or t.kind in ["Mountains", "Volcano"] else ("Ships pass here. Choose the bank" if t.has("wide") else ("Nobody settles on a natural wonder" if t.has("marvel") else ("Leave a tile free between two towns" if t.adj.any(func(a): return towns_at.has(a) and (hold != "move" or towns_at[a][2] != city)) else "")))
 match hold:
  "city", "state", "camp", "hidden", "move":
   if there and hold != "move": take_city(there)
   elif hold == "city" and me() == null: app.toast("Add a people first")
   elif bars and (hold not in ["camp", "hidden"] and not hides(city) or t.water or t.kind in ["Mountains", "Volcano"]): app.toast(bars)
   elif there and there[2] != city: app.toast("A town stands there already")
   else:
    mark()
    match hold:
     "city": place_city(i)
     "state": place_state(i)
     "camp": place_camp(i)
     "hidden": place_find(i)
     "move":
      if city != null: move_city(i)
      hold = ""
  "army":
   if me() == null: app.toast("Add a people first")
   else:
    mark()
    place_army(i)
  "work": set_work(i)
  _:
   if there: take_city(there)
   else: for e in pieces: if e[0] == i:
    who = e[1]
    army = e[2]
    city = null
    tab = "Cities"
 done()
func take_city(e):
 if not e[1].begins_with("@") and e[1] not in ["!", "?"]: who = e[1]
 city = e[2]
 army = null
 tab = "Cities"
func place_city(i):
 var used = all_cities()
 var row = app.sim.RULERS.filter(func(r): return r[6] == me().look)[0]
 var names = [row[2]] + Array(app.sim.Names.POOL.get(row[0], "").split("|", false))
 var free = names.filter(func(k): return k not in used)
 city = {"name": free[0] if free else "City %d" % (used.size() + 1), "at": here(i), "pop": 4, "loyalty": 80, "fixed": true}
 me().cities.append(city)
 root(i, who)
 if me().cities.size() == 1: me().capital = city.name
 army = null
func place_army(i):
 var at = here(i)
 for e in spots: if e[0] == i and e[1] == who: at = e[2].name
 army = {"unit": kind, "at": at, "count": 1}
 if kind == "Great person":
  var free = free_people()
  if free.is_empty(): return
  army.person = free[0]
 me().units.append(army)
 city = null
## A town brings the ground it stands on and what is free around it to the land its people have painted.
func root(i, key):
 for id in s.peoples: if id != key and s.peoples[id].has("ground"): s.peoples[id].ground = Paint.runs(Paint.unruns(s.peoples[id].ground, maker.w.tiles.size()).filter(func(j): return j != i))
 var row = holder(key)
 if not row.has("ground"): return
 var all = Paint.unruns(row.ground, maker.w.tiles.size())
 for j in maker.w.patch(i, 1): if j not in all and (j == i or not land.has(j)): all.append(j)
 row.ground = Paint.runs(all)
func move_city(i):
 city.at = here(i)
 if city.has("clan") or hides(city): return
 city.fixed = true
 var key = hand() if city in s.states else ""
 for id in s.peoples: if city in s.peoples[id].cities: key = id
 root(i, key)
func place_camp(i):
 if not s.has("camps"): s.camps = []
 var names = app.sim.Clans.CLANS.map(func(r): return r[0])
 var free = names.filter(func(k): return not s.camps.any(func(q): return q.clan == k))
 city = {"clan": (free if free else names)[0], "at": here(i)}
 s.camps.append(city)
 army = null
# ---- great people, works, relics and artifacts
## Everyone and everything that has a place in the scenario already. There is one of each.
func given():
 var out = {}
 for k in s.get("absent", []): out[k] = true
 for q in s.get("hidden", []): out[q.get("name", "")] = true
 for f in s.peoples.values():
  for u in f.units: if u.has("person"): out[u.person] = true
  for k in f.get("treasures", []): out[k] = true
  for c in f.cities: for k in c.get("treasures", []): out[k] = true
 for e in s.events: for a in e.get("then", []): if a.kind in ["great", "treasure"]: out[a.get("person", a.get("item", ""))] = true
 return out
## Great people who could still join, those of the age of the people in hand first.
func free_people(age = -1):
 var had = given()
 var G = app.sim.Greats
 var now = age if age >= 0 else int(me().get("age", 5) if me() else 5)
 var all = app.sim.PEOPLE.keys().filter(func(k): return not had.has(k))
 var far = {}
 for j in all.size(): far[all[j]] = absi(G.age(all[j]) - now) * 1000 + j
 all.sort_custom(func(a, b): return far[a] < far[b])
 return all
const SORTS = ["Relic", "Artifact", "Painting", "Writing", "Music"]
func free_items():
 var had = given()
 var T = app.sim.Treasures
 var out = []
 for k in SORTS: out.append_array(T.ITEMS.keys().filter(func(n): return T.kind(n) == k and not had.has(n)))
 return out
func treasure_icon(k): return emblem({"Relic": "Temple", "Artifact": "Museum", "Music": "Theater"}.get(app.sim.Treasures.kind(k), app.sim.Treasures.kind(k) + " work"))
func hides(row): return row is Dictionary and s.get("hidden", []).any(func(q): return is_same(q, row))
func place_find(i):
 var free = free_items()
 if free.is_empty(): return
 if not s.has("hidden"): s.hidden = []
 city = {"name": free[0], "at": here(i), "first": true}
 s.hidden.append(city)
 army = null
## A building or a wonder goes on one tile, and belongs to the nearest town of whoever holds that land.
func set_work(i):
 var why = refuses(i, work)
 if not give:
  for f in s.peoples.values(): for c in f.cities: for k in c.get("sites", {}).keys(): if int(c.sites[k]) == i:
   mark()
   c.sites.erase(k)
   c.built.erase(k)
  return
 var mine = spots.filter(func(e): return e[1] == land.get(i) and not e[1].begins_with("@"))
 if not why and mine.is_empty(): why = "It has to lie on the land of a people with a city"
 if why: return app.toast(why)
 mark()
 var c = mine.reduce(func(a, b): return a if maker.w.near(a[0], i) <= maker.w.near(b[0], i) else b)[2]
 if work in app.sim.WONDERS: for f in s.peoples.values(): for o in f.cities: if work in o.get("built", []):
  o.built.erase(work)
  o.get("sites", {}).erase(work)
 if not c.has("built"): c.built = []
 if work not in c.built: c.built.append(work)
 if not c.has("sites"): c.sites = {}
 for k in c.sites.keys(): if int(c.sites[k]) == i: c.sites.erase(k)
 c.sites[work] = i
func place_state(i):
 var free = app.sim.Clans.STATES.map(func(r): return r[0]).filter(func(k): return not s.states.any(func(q): return q.get("look", q.name) == k))
 if free.is_empty(): return
 city = {"name": free[0], "look": free[0], "at": here(i), "fixed": true}
 s.states.append(city)
func erase():
 if city != null or army != null: mark()
 if city != null:
  for id in s.peoples: if city in s.peoples[id].cities:
   var f = s.peoples[id]
   # The land it held goes with it, unless another town of its people is nearer.
   if f.has("ground"):
    var rest = f.cities.filter(func(c): return c != city).map(func(c): return tile(c.at))
    var was = tile(city.at)
    f.ground = Paint.runs(Paint.unruns(f.ground, maker.w.tiles.size()).filter(func(j): return rest.any(func(o): return maker.w.near(o, j) < maker.w.near(was, j))))
   f.cities.erase(city)
   if f.get("capital", "") == city.name: f.capital = f.cities[0].name if f.cities else ""
  s.states.erase(city)
  if s.has("camps"):
   s.camps.erase(city)
   if s.camps.is_empty(): s.erase("camps")
  if s.has("hidden"):
   s.hidden = s.hidden.filter(func(q): return not is_same(q, city))
   if s.hidden.is_empty(): s.erase("hidden")
 if army != null: for f in s.peoples.values(): f.units.erase(army)
 city = null
 army = null
func done():
 measure()
 maker.marks.queue_redraw()
 app.rebuild()
