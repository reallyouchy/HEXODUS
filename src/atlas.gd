extends Control
const Almanac = preload("res://src/almanac.gd")
const Arms = preload("res://src/heraldry.gd")
const Holdings = preload("res://src/holdings.gd")
const Lenses = preload("res://src/lenses.gd")
const ENEMY = Color("e2322b")
var game
var globe
var ui
var mini_mat
## Where on the way round the world the middle of the small map lies, from 0 to 1. It is the home of the people in play.
var mini_mid = 0.0
var mini_world = null
var mini_seen = -1
var mini_who = -1
var weather = []
var elapsed = 0.0
var hovered = -1
var last_mouse = Vector2.ZERO
var last_view = Vector3.ZERO
var wind = 0
var guiding = false
var cloud = false
var land_marks = {}
var site_marks = {}
var site_dim = {}  # notes about the ground itself, and whether they are bad news
var site_notes = {}
var placing = ""  # the building a place is being chosen for
## The city whose residents are being placed, or null.
var people_marks = null
var route_marks = {}
var dig_marks = []
## Choosing a tile for a strike or a patrol: {from, spots, mode, plane}.
var aim = null
var ACCENT = {"strike": Color("ff4433"), "bombard": Color("ff4433"), "patrol": Color("6fc3ff"), "rebase": Color("6fc3ff")}

var camp_boxes = {}
## The barbarian camp whose name lies under the pointer, or null.
func camp_under(at):
 for b in game.beasts: if camp_boxes.get(b.uid, null) and camp_boxes[b.uid].grow(4).has_point(at): return b
 return null

## The shot or flight now shown: [from, to, colour, plane], or []. It is drawn as a ribbon like every other route.
func shot():
 if aim:
  if hovered < 0 or hovered == aim.from or not ACCENT.has(aim.mode): return []
  return [aim.from, hovered, (ATTACK if aim.mode in ["strike", "bombard"] else ACCENT[aim.mode]) if aim.spots.has(hovered) else Color("8593a0"), aim.plane]
 if strike_from >= 0 and hovered in strike_marks[0]: return [strike_from, hovered, ATTACK, false]
 if not walking():
  if mover and mover in game.units and mover.get("patrol", -1) >= 0: return [mover.at, mover.patrol, ACCENT.patrol, true]
  return []
 var path = movement_path()
 if path:
  var stand = firing(path).back()
  if stand != path.back(): return [stand, path.back(), ATTACK, false]
 return []

func draw_aim():
 var tint = ACCENT[aim.mode]
 if aim.spots.size() < 90:
  for id in aim.spots:
   var pt = globe.screen(id, 0.05)
   if pt.x > -900: draw_arc(pt, 9, 0, TAU, 20, Color(tint, 0.75), 2.0, true)
 if hovered < 0 or hovered == aim.from: return
 var ok = aim.spots.has(hovered)
 var pt = globe.screen(hovered, 0.05)
 if pt.x < -900: return
 draw_arc(pt, 24, 0, TAU, 40, tint if ok else Color("8593a0"), 3.0, true)
 for q in 4: draw_line(pt + Vector2.from_angle(q * PI / 2) * 17, pt + Vector2.from_angle(q * PI / 2) * 31, tint if ok else Color("8593a0"), 3.0, true)

## Tiles the selected unit can strike, and bases it can fly to.
var strike_marks = [[], []]
## Where a ranged shot would leave from, or -1 when the selected unit fights hand to hand.
var strike_from = -1
var seats = {}
var last_lanes = {}
var flash_until = 0
## The city whose trade tab is open. Its routes show as gold arrows.
var trade_city = null
var flash_partner = -1
var flash_owner = -1
## "yield" is the food on the ground: 0 never, 1 where it is needed, 2 on all known land.
var show = {"wonders": true, "res": true, "yield": 1, "names": true, "units": true}
var mover = null
var route_key = []
var preview = []
var map_origin = Vector2(26, 651)
const SIZE = Vector2(236, 118)

func rebuild(full=true):
 var partners = []
 for lane in game.p.get("lanes", []):
  if lane.partner != game.active and lane.partner not in partners:
   partners.append(lane.partner)
   if game.active in last_lanes and lane.partner not in last_lanes[game.active]: flash_trade(lane.partner)
 last_lanes[game.active] = partners
 route_key = []
 # The number of tiles seen is no sign of a change by itself: a new world, or the next player, may have seen just as many.
 if game.p.seen.size() != mini_seen or mini_world != game.world or mini_who != game.p.id: smooth_minimap()
 else: paint_holders()
 weather.clear()
 var rng = RandomNumberGenerator.new()
 rng.seed = game.turn
 for j in 135: weather.append(Vector2(rng.randf() * 1440, rng.randf() * 810))

func _process(delta):
 if not visible or not game: return
 elapsed += delta
 if elapsed < 0.038: return
 if globe.ribbons:
  globe.ribbons.sync(routes())
  reach()
 wind += 1
 point()
 queue_redraw()
 elapsed = 0.0

## What the pointer is on. It is looked up again whenever the pointer or the view moves, and a few times a second besides,
## since a turn, a rising sea or a panel that has closed can change what lies there. Over a panel it is on nothing.
func point(mouse = get_global_mouse_position()):
 var view = Vector3(globe.lat, globe.lon, globe.range_now)
 if mouse == last_mouse and last_view.is_equal_approx(view) and wind % 6: return
 var app = get_parent()
 while app and not app.has_method("on_map"): app = app.get_parent()
 hovered = -1 if app and not app.on_map(mouse) else globe.pick(mouse)
 last_view = view
 last_mouse = mouse

var plates = {}
## A name plate like the panels of the interface: slightly rounded, a thin bright rim over a deep ground.
func plate(rect, rim, ground, wide = 1):
 # Three stops instead of one colour make a gradient, as on the crests.
 if ground is Array:
  draw_style_box(ui.skin(ground, rect.size.x, rect.size.y, 0.0, rim), rect)
  return
 var key = [rim, ground, wide]
 if not plates.has(key):
  var st = ui.box(Color(ground, 0.94), rim, 6, wide)
  st.shadow_color = Color(0, 0, 0, 0.35)
  st.shadow_size = 4
  plates[key] = st
 draw_style_box(plates[key], rect)

## The rim of a name plate, broken into dashes of a second colour: a place that is held but not ruled in person.
func dashes(rect, tone):
 var at = rect.position + Vector2(5, 1)
 while at.x < rect.end.x - 8:
  for y in [rect.position.y + 1, rect.end.y - 1]: draw_line(Vector2(at.x, y), Vector2(at.x + 5, y), tone, 2.4)
  at.x += 10
 for x in [rect.position.x + 1, rect.end.x - 1]: draw_line(Vector2(x, rect.get_center().y - 4), Vector2(x, rect.get_center().y + 4), tone, 2.4)

## Marks end here, below the top bar: its glass is clear enough that they would show behind its figures.
const BAR = 66.0
## Labels keep out from under the panels of an open city.
func covered(rect):
 if rect.position.y < 52.0: return true
 var app = get_parent()
 while app and app.get("settle") == null and app.get("hud") == null: app = app.get_parent()
 if app == null or app.get("settle") == null or app.get("actor") != null: return false
 return rect.intersects(Rect2(18, 116, 344, 694)) or (app.settle.owner == game.active and rect.intersects(Rect2(1078, 114, 344, 520)))

## The residents of a city in a ring. In your own it fills green toward the next one, stands yellow when nothing grows, and
## turns orange and then red as hunger takes hold. Others wear their own colour.
const HUNGER = [Color("67d87a"), Color("f0cd4a"), Color("f0954c"), Color("e2574c")]
## The names are drawn anew in every picture while the camera moves, but the books of a city do not change with the view.
## What they say is kept for a fifth of a second, and thrown away whenever the panels are built anew (rebuild in main.gd).
const KEPT = 200
var books = {}
func book(c, k, work: Callable):
 var now = Time.get_ticks_msec()
 var key = [c.at, k]
 var e = books.get(key)
 if e != null and now < e[0] and is_same(e[1], c): return e[2]
 var out = work.call()
 # Not all at once: each city's page runs out at a moment of its own.
 books[key] = [now + KEPT + c.at % 7 * 12, c, out]
 return out
func hunger(c):
 var spare = game.income(c)[0]
 var grow = game.Life.growth(game, c, spare)
 if grow[1] > 0: return [clampf(grow[0], 0.0, 1.0), HUNGER[0]]
 if grow[1] == 0: return [1.0, HUNGER[1]]
 # Short by more than a quarter of a meal for each resident is famine.
 return [1.0, HUNGER[3 if -spare > maxf(1.0, c.pop * 0.25) else 2]]
func people_ring(hub, c, tone = null):
 draw_circle(hub, 15, Color("0a282de8"))
 draw_arc(hub, 13, 0, TAU, 40, Color(0, 0, 0, 0.5), 3.5, true)
 if c.get("owner", -1) == game.active and tone == null:
  var state = book(c, 0, func(): return hunger(c))
  if state[0] > 0.0: draw_arc(hub, 13, -PI / 2, -PI / 2 + TAU * state[0], 40, state[1], 3.5, true)
 else: draw_arc(hub, 13, 0, TAU, 40, Color(tone if tone != null else Arms.main(game, c.owner), 0.8), 2.0, true)
 draw_string(ui.BODY, hub + Vector2(-13, 5), str(c.pop), HORIZONTAL_ALIGNMENT_CENTER, 26, 13 if c.pop < 100 else 11, ui.PALE)

## With "room" given, as what hangs [before, after, under] it, a tag that would lie over another name is left out.
func tag(pos, caption, col = Color("f0cf8d"), r = 14, signs = [], rim = null, ground = null, tail = [], room = null):
 var w = ui.BODY.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, r).x
 var px = r + 6.0
 var whole = w + 18 + signs.size() * (px + 3) + tail.size() * (px + 3) + (3 if tail else 0)
 var rect = Rect2(pos - Vector2(whole / 2.0, 14), Vector2(whole, 27))
 if covered(rect): return
 if room:
  var wide = Rect2(rect.position - Vector2(room[0], 0), rect.size + Vector2(room[0] + room[1], room[2])).grow(2)
  if taken.any(func(q): return q.intersects(wide)): return
 plate(rect, col if rim == null else rim, ui.INK if ground == null else ground, 1 if rim == null else 2)
 var x = rect.position.x + 9
 for s in signs:
  picture(s[0], Vector2(x + px / 2.0, rect.get_center().y), px, s[1])
  x += px + 3
 draw_string(ui.BODY, Vector2(x, rect.position.y + 18), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, r, col)
 x += w + 6
 for s in tail:
  picture(s[0], Vector2(x + px / 2.0, rect.get_center().y), px, s[1])
  x += px + 3
 return rect

# ---- where to settle
## Settlers in hand show it by themselves. For a band of hunters, or with nobody in hand, it is a lens of the small map.
const SETTLERS = ["Settler", "Colonist"]
const FOUNDERS = ["Settler", "Colonist", "Hunter-gatherer"]
const SETTLING = 11
const GROUND = {"best": Color("ffd75e"), "water": Color("4aa8ff"), "dry": Color("7fd46a"), "far": Color("ff9a3c"), "no": Color("e2483c")}
## What the hover box has to say about the ground under the pointer.
var told = {}
var ground_key = []
var ground = {}
## Red ground is closed to a new settlement, green is open, blue is open with fresh water at the door and gold are the few
## best places. The colors are painted by the globe like any other lens; only the marks of the best places are drawn here.
var ground_view = -1
var looked = -1
func read_ground(u):
 if u == null:
  if ground_key: globe.survey_ground({})
  ground_key = []
  ground = {}
  ground_view = -1
  return
 var seen = globe.pick(Vector2(720, 405))
 if seen >= 0 and (ground_view < 0 or game.world.near(seen, ground_view) > 2.5): ground_view = seen
 var key = [u.uid, u.at, game.turn, game.cities.size(), game.p.seen.size(), ground_view]
 if key == ground_key: return
 ground_key = key
 ground = game.settle_lens(u, ground_view)
 var got = {}
 for i in ground: got[i] = GROUND[ground[i][0]]
 globe.survey_ground(got)

func draw_ground():
 # On every open tile, what distance from the capital would take from loyalty each turn.
 if globe.range_now < 11.0:
  var size = 19 if globe.range_now < 6.0 else 16
  for i in ground:
   if ground[i].size() < 4 or ground[i][3] < 0.05 or ground[i][0] == "best": continue
   var at = globe.screen(i)
   if at.x < -40 or at.x > 1480 or at.y < 90 or at.y > 850: continue
   var says = "−%d%%" % roundi(ground[i][3] * sim_share())
   var where = at + Vector2(-30, 30 if globe.range_now < 6.0 else 20)
   draw_string_outline(ui.BODY, where, says, HORIZONTAL_ALIGNMENT_CENTER, 60, size, 6, ui.INK)
   draw_string(ui.BODY, where, says, HORIZONTAL_ALIGNMENT_CENTER, 60, size, Color.WHITE if ground[i][3] < 2.0 else Color("ffd0b8"))
 for i in ground:
  if ground[i][0] != "best": continue
  var mid = globe.screen(i)
  if mid.x < -80 or mid.x > 1520 or mid.y < -80 or mid.y > 890: continue
  draw_circle(mid, 15, Color(ui.INK, 0.85))
  draw_arc(mid, 15, 0, TAU, 30, GROUND.best, 2.6, true)
  picture("Camp", mid, 19, GROUND.best)
  if globe.range_now < 9.0: tag(mid + Vector2(0, 30), ground[i][2] + ("   ·   loyalty −%.1f" % ground[i][3] if ground[i][3] >= 0.05 else ""), GROUND.best, 12)

## Both sides of a fight that has not happened yet: the strength each brings to it, and how much health each would have left.
func duel(under, sides, note = ""):
 var w = 316.0
 var rows = mini(8, maxi(sides[0][7].size(), sides[1][7].size()))
 var top = 82.0 if sides[1][5].is_empty() else 107.0
 var tall = top + 12.0 + rows * 15.0 + (19.0 if note else 0.0)
 var at = Vector2(clampf(under.x - w / 2.0, 8.0, 1432.0 - w), under.y + 24)
 if at.y + tall > 800.0: at.y = under.y - tall - 24
 plate(Rect2(at, Vector2(w, tall)), ATTACK, ui.INK, 2)
 for n in 2:
  var s = sides[n]
  var x = at.x + 12 + n * (w / 2.0)
  var wide = w / 2.0 - 24
  if s[1]: picture(game.Emblems.of(s[1]), Vector2(x + 9, at.y + 15), 18, ui.PALE)
  var from = x + (22 if s[1] else 0)
  draw_string(ui.BODY, Vector2(from, at.y + 20), s[0], HORIZONTAL_ALIGNMENT_LEFT, wide - (22 if s[1] else 0), 13, ui.PALE)
  # The stronger side in gold.
  var most = s[6] >= sides[1 - n][6]
  picture("Military", Vector2(x + 8, at.y + 37), 16, ui.GOLD if most else ui.MUTED)
  draw_string(ui.BODY, Vector2(x + 21, at.y + 42), "Strength %d" % s[6], HORIZONTAL_ALIGNMENT_LEFT, wide - 20, 14, ui.GOLD if most else ui.TEXT)
  var y = at.y + 52
  if s[5]:
   outcome(Rect2(x, y, wide, 6), s[5][0], s[5][1], s[5][2], Color("35d6c8"))
   draw_string(ui.BODY, Vector2(x, y + 19), "Walls %d → %d" % [s[5][0], s[5][1]], HORIZONTAL_ALIGNMENT_LEFT, wide, 11, ui.SEA)
   y += 25
  outcome(Rect2(x, y, wide, 8), s[2], s[3], s[4], Color("79c86a"))
  var lost = s[2] - s[3]
  draw_string(ui.BODY, Vector2(x, y + 23), ("%d → %s" % [s[2], str(s[3]) if s[3] > 0 else ("falls" if s[5] or n == 1 and not s[1] else "destroyed")]) if lost else "No damage", HORIZONTAL_ALIGNMENT_LEFT, wide, 13, Color("ff8a70") if lost else ui.SEA)
  # Under the bars, what the strength is made of.
  for j in mini(rows, s[7].size()):
   var r = s[7][j]
   var line = at.y + top + 13 + j * 15
   var tone = ui.TEXT if r[0] == "Base" else (Color("8fe08a") if r[1] > 0 else Color("ff8a70"))
   draw_string(ui.BODY, Vector2(x, line), r[0], HORIZONTAL_ALIGNMENT_LEFT, wide - 34, 12, ui.TEXT if r[0] == "Base" else ui.MUTED)
   draw_string(ui.BODY, Vector2(x, line), str(r[1]) if r[0] == "Base" else "%+d" % r[1], HORIZONTAL_ALIGNMENT_RIGHT, wide, 12, tone)
 var foot = at.y + tall - (19.0 if note else 0.0)
 draw_line(at + Vector2(w / 2.0, 9), Vector2(at.x + w / 2.0, foot - 9), Color(ui.GOLD, 0.35), 1.0)
 if note: draw_string(ui.BODY, Vector2(at.x + 8, foot + 9), note, HORIZONTAL_ALIGNMENT_CENTER, w - 16, 12, Color("ff8a70"))
 return Rect2(at, Vector2(w, tall))

func outcome(rect, was, now, full, col):
 draw_rect(rect.grow(1), Color(0, 0, 0, 0.55))
 draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(float(was) / maxf(1.0, full), 0.0, 1.0), rect.size.y)), Color("e2574c"))
 draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(float(now) / maxf(1.0, full), 0.0, 1.0), rect.size.y)), col)

var nameplates = {}

# ---- unit badges
## Everything on the map that a badge has to keep clear of: names, rings of production, health bars, herds and camps.
var taken = []
## The badges as they were last drawn: [where, the units it stands for].
var badges = []
## The coins of resources in sight: [where, which, how large]. Badges keep off them where there is room, and where there is
## none the coin steps aside.
var ores = []
## Resources fade as the view pulls back, and are gone where the names of cities take over. Their lens keeps them.
func faded(): return 1.0 if globe.lens == 3 else 1.0 - smoothstep(5.0, 11.5, globe.height())
func on_ore(pos): return faded() > 0.5 and ores.any(func(o): return o[0].distance_to(pos) < BADGE + o[2] + 2.0)
const ASIDE = [Vector2(0, 0), Vector2(0, 34), Vector2(34, 0), Vector2(-34, 0), Vector2(0, -34), Vector2(26, 26), Vector2(-26, 26), Vector2(26, -26), Vector2(-26, -26)]
func draw_ores():
 var laid = []
 for o in ores:
  for v in ASIDE:
   var at = o[0] + v
   if badges.any(func(b): return b[0].distance_to(at) < BADGE + o[2] + 1.0) or laid.any(func(q): return q[0].distance_to(at) < q[1] + o[2]): continue
   if taken.any(func(r): return absf(at.x - clampf(at.x, r.position.x, r.end.x)) < o[2] and absf(at.y - clampf(at.y, r.position.y, r.end.y)) < o[2]): continue
   coin(at, o[1], o[2], faded())
   laid.append([at, o[2]])
   break
## Which of the places round its tile a badge took last time, so that it does not hop about while the camera moves.
var seat_of = {}
const BADGE = 16.0
const PLACES = [Vector2(0, 0), Vector2(35, 0), Vector2(-35, 0), Vector2(0, -35), Vector2(0, 35), Vector2(27, -27), Vector2(-27, -27), Vector2(27, 27), Vector2(-27, 27)]

func clear_at(pos):
 for r in taken:
  if absf(pos.x - clampf(pos.x, r.position.x, r.end.x)) < BADGE + 1.0 and absf(pos.y - clampf(pos.y, r.position.y, r.end.y)) < BADGE + 1.0: return false
 for b in badges: if b[0].distance_to(pos) < 2.0 * BADGE + 2.0: return false
 return true

## Every unit in sight gets a badge of its own, and no two ever lie over each other or over a city's ring of production.
## Units on one tile stand side by side. From far away, where there is no room, those of one people share a badge with
## their number on it.
func draw_units(idx):
 badges.clear()
 if not show.units:
  draw_ores()
  return
 var home = {}
 for c in game.cities: home[c.at] = true
 var tiles = {}
 for u in game.units:
  if u.owner != game.active and (u.at not in game.p.vision or not globe.laid(u.at)): continue
  if not tiles.has(u.at): tiles[u.at] = []
  tiles[u.at].append(u)
 # The unit in hand chooses first, then your own, then the rest.
 var order = []
 for at in tiles:
  var first = tiles[at][0]
  var pos = globe.screen(at, globe.unit_badge(first))
  if pos.x < -60 or pos.x > 1500 or pos.y < BAR or pos.y > 870: continue
  # In a city they stand in a row over the middle of the town, under its name and bars.
  if home.has(at): pos = Vector2(nameplates[at].get_center().x, nameplates[at].end.y + 42.0) if nameplates.has(at) else pos
  order.append([0 if mover and mover.at == at else (1 if first.owner == game.active else 2), at, pos])
 order.sort()
 order = gather(order, tiles)
 var dense = globe.height() > NEAR
 for e in order:
  var group = tiles[e[1]]
  if mover in group: group = [mover] + group.filter(func(v): return v != mover)
  var shown = 1 if dense else mini(3, group.size())
  for n in shown:
   var u = group[n]
   var crowd = group.slice(n) if n == shown - 1 else [u]
   # The row is centred on its tile, however many stand there.
   var from = e[2] + Vector2(35.0 * (n - (shown - 1) / 2.0), 0)
   var ways = range(PLACES.size())
   if seat_of.has(u.uid): ways = [seat_of[u.uid]] + ways
   var at = null
   var way = 0
   for clear in [true, false]:
    if at != null: break
    for k in ways:
     if clear_at(from + PLACES[k]) and not (clear and on_ore(from + PLACES[k])):
      at = from + PLACES[k]
      way = k
      break
   if at == null:
    # No room left: it joins the nearest badge of its own people, or waits until the view comes closer.
    var host = null
    for b in badges: if b[1][0].at == u.at and b[1][0].owner == u.owner: host = b
    if host == null: for b in badges: if b[1][0].owner == u.owner and (host == null or b[0].distance_squared_to(from) < host[0].distance_squared_to(from)): host = b
    if host and host[0].distance_to(from) < 90.0: host[1].append_array(crowd)
    continue
   seat_of[u.uid] = way
   badges.append([at, crowd, from if at.distance_to(from) > 40.0 else null])
 draw_ores()
 for b in badges: badge(b, idx)

## The outline of a heater shield round a badge, closed, in even steps from the middle of its top edge.
static var SHIELD = shield()
static func shield():
 var side = [Vector2(0, -18), Vector2(8, -16.4), Vector2(16.5, -17)]
 for k in range(1, 13):
  var f = k / 12.0
  # Straight down at first, then drawn in to the point.
  side.append(Vector2(16.5 * sqrt(maxf(0.0, 1.0 - pow(f, 2.6))), -17 + 38.0 * f))
 var line = side.duplicate()
 for k in range(side.size() - 2, -1, -1): line.append(Vector2(-side[k].x, side[k].y))
 var out = PackedVector2Array()
 for k in range(1, line.size()):
  var n = maxi(1, roundi(line[k].distance_to(line[k - 1]) / 2.0))
  for j in n: out.append(line[k - 1].lerp(line[k], float(j) / n))
 out.append(line[0])
 return out

## From this height up, units of one people that stand close together on the screen share a badge with their number.
const NEAR = 4.5
func gather(order, tiles):
 if globe.height() <= NEAR: return order
 var reach_ = lerpf(44.0, 72.0, smoothstep(NEAR, 13.0, globe.height()))
 var out = []
 for e in order:
  var who = tiles[e[1]][0].owner
  var host = null
  for o in out: if tiles[o[1]][0].owner == who and o[2].distance_to(e[2]) < reach_ and (host == null or o[2].distance_squared_to(e[2]) < host[2].distance_squared_to(e[2])): host = o
  if host: tiles[host[1]].append_array(tiles[e[1]])
  else: out.append(e)
 return out

## Every icon on the map grows clear as the view pulls back, so that the land shows through. The one under the pointer and
## those of the unit in hand stay solid.
func veil(pos): return 1.0 if last_mouse.distance_to(pos) < BADGE + 4.0 else lerpf(1.0, 0.35, smoothstep(5.0, 12.0, globe.height()))

func badge(b, idx):
 var pos = b[0]
 var u = b[1][0]
 # At war their own colours give way to red, so a foe is plain at a glance.
 var foe = u.owner != game.active and (u.owner in game.p.war or game.active in game.players[u.owner].war)
 var col = ENEMY if foe else game.hue(game.players[u.owner])
 var f = 1.0 if mover in b[1] or u.at == idx else veil(pos)
 if b[2] != null: draw_line(pos, b[2], Color(col, 0.55 * f), 1.4, true)
 var ground = Color("5a1814") if foe else Arms.deep(game, u.owner)
 ground = Color(ground, ground.a * f)
 var tone = Color(col, f)
 var pale = Color(ui.PALE, f)
 var ink = Color(ui.INK, ui.INK.a * f)
 if u.get("fortified", false) or u.get("guard", false) or u.get("defend", false):
  # Whoever has dug in or stands guard carries a shield. Its rim is the health, from the top round by the right.
  var rim = PackedVector2Array()
  for v in SHIELD: rim.append(pos + v)
  draw_colored_polygon(rim, ground)
  draw_polyline(rim, Color(col, 0.28 * f), 2.6, true)
  var part = rim.slice(0, clampi(roundi(float(u.hp) / game.full_hp(u) * (rim.size() - 1)), 1, rim.size() - 1) + 1)
  draw_polyline(part, tone, 2.6, true)
 else:
  draw_circle(pos, 16, ground)
  draw_arc(pos, 15, 0, TAU, 30, Color(col, 0.28 * f), 2.4, true)
  draw_arc(pos, 15, -PI / 2, TAU * u.hp / game.full_hp(u) - PI / 2, 30, tone, 2.4, true)
 if u.has("steward"):
  # Troops under a governor: a broken ring in the governors' colour, and their seal at the shoulder.
  for k in 10: draw_arc(pos + Vector2(0, 1.0 if u.get("fortified", false) else 0.0), 20.5, k * TAU / 10.0, (k + 0.55) * TAU / 10.0, 5, Color(Holdings.GOVERNOR, f), 2.2, true)
  draw_circle(pos + Vector2(-13, -12), 8.0, ink)
  picture("Governor", pos + Vector2(-13, -12), 13, Color(Holdings.GOVERNOR, f))
 if game.stranded(u):
  # Cut off: a wagon, struck through, at the shoulder.
  var hole = pos + Vector2(16, -15)
  var warn = Color("ffb27a") if u.owner == game.active else Color("d8c8b8")
  draw_circle(hole, 12, Color(0.03, 0.09, 0.11, 0.95 * f))
  draw_arc(hole, 12, 0, TAU, 24, Color(warn, f), 1.3, true)
  picture("Supply", hole, 18, Color(warn, f))
  draw_line(hole + Vector2(-8, 8), hole + Vector2(8, -8), Color(1.0, 0.36, 0.28, f), 1.6, true)
 if u.has("trade") and u.owner == game.active: draw_circle(pos + Vector2(12, -12), 5, Color(1.0, 0.76, 0.16, f))
 picture(game.Emblems.of(game.title(u.kind)), pos, 22, pale)
 # Two pips for a division, three for a corps and four for an army.
 if u.get("force", 1) > 1:
  var n = int(u.force)
  for j in n:
   var dot = pos + Vector2((j - (n - 1) * 0.5) * 8.0, 16)
   draw_circle(dot, 4.2, ink)
   draw_circle(dot, 3.0, Color(ui.GOLD, f))
 if u.has("link"): draw_arc(pos, 18.5, 0, TAU, 30, Color(ui.SEA, f), 1.6, true)
 if u.at == idx: draw_colored_polygon([pos + Vector2(-5, 19), pos + Vector2(5, 19), pos + Vector2(0, 26)], pale)
 if b[1].size() > 1:
  draw_circle(pos + Vector2(12, 11), 8.5, ink)
  draw_arc(pos + Vector2(12, 11), 8.5, 0, TAU, 20, tone, 1.4, true)
  draw_string(ui.BODY, pos + Vector2(3, 15.5), str(b[1].size()), HORIZONTAL_ALIGNMENT_CENTER, 18, 12, pale)

## The people a badge stands for, whoever they belong to.
func crowd_at(pos):
 for b in badges: if b[0].distance_to(pos) < BADGE + 2.0: return b[1]
 return []

func badge_at(pos):
 for b in badges: if b[0].distance_to(pos) < BADGE + 4.0: return b[1][0]
 return null
func stack_of(u):
 for b in badges: if u in b[1]: return b[1].filter(func(v): return v.owner == game.active)
 return [u]

## The town or city whose name lies under the pointer.
func plate_at(pos):
 for at in nameplates: if nameplates[at].has_point(pos): return at
 return -1

func picture(k, at, px, tone = Color.WHITE):
 if ui.art(k): draw_texture_rect(ui.art(k), Rect2(at - Vector2.ONE * px / 2.0, Vector2.ONE * px), false, tone)

## Each deposit has its own painted coin. Its rim tells plants, animals and minerals apart.
const GRAIN = preload("res://art/icons/Grain.svg")
## Green for whatever can be eaten, purple for the fine things, blue for materials and yellow for fuel.
const RIMS = {"Plant": Color("63c94f"), "Animal": Color("63c94f"), "Material": Color("4f9be8"), "Energy": Color("ffd76a")}
const FINE = Color("b06cf0")
func rim(k): return FINE if game.Works.RES.get(k, []).size() > 7 and game.Works.RES[k][7] else RIMS.get(game.Works.RES.get(k, ["Material"])[0], ui.TEXT)
var coins = {}
func coin(pos, k, r = 16.0, f = 1.0):
 if pos.x < -900: return
 if not coins.has(k):
  var path = "res://art/icons/res/%s.svg" % k
  coins[k] = load(path) if ResourceLoader.exists(path) else null
 draw_circle(pos + Vector2(0, 2), r + 1.5, Color(0, 0, 0, 0.35 * f))
 draw_circle(pos, r, Color(Color("145054"), 0.85 * f))
 draw_arc(pos, r, 0, TAU, 40, Color(rim(k), f), 2.6, true)
 if coins[k]: draw_texture_rect(coins[k], Rect2(pos - Vector2.ONE * r * 0.76, Vector2.ONE * r * 1.52), false, Color(1, 1, 1, f))
 else: draw_string(ui.BODY, pos + Vector2(-r, 5), k.left(2), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 14, Color(ui.TEXT, f))

func paw(pos, tone):
 draw_circle(pos + Vector2(0, 3.0), 4.4, tone)
 for v in [Vector2(-5.6, -1.2), Vector2(-2.2, -5.2), Vector2(2.2, -5.2), Vector2(5.6, -1.2)]: draw_circle(pos + v, 2.1, tone)

func alarm(pos):
 draw_circle(pos, 11, ui.PALE)
 draw_circle(pos, 9.5, Color("d8402f"))
 draw_string(ui.BODY, pos + Vector2(-10, 6), "!", HORIZONTAL_ALIGNMENT_CENTER, 20, 16, Color.WHITE)

## Health under a city's name, with its armor above it once it has any.
func city_bars(c, pos):
 var w = 88.0
 var y = pos.y + 15
 var full = game.armor_max(c)
 if full > 0:
  bar(Rect2(pos.x - w / 2, y, w, 7), float(game.armor_of(c)) / full, Color("35d6c8"))
  y += 9
 var f = clampf(float(c.hp) / game.city_max(c), 0.0, 1.0)
 if f < 1.0 or full > 0: bar(Rect2(pos.x - w / 2, y, w, 7), f, Color("e2574c").lerp(Color("79c86a"), smoothstep(0.25, 0.8, f)))

func bar(rect, f, col):
 draw_rect(rect.grow(1), Color("1c6468d0"))
 draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(f, 0.0, 1.0), rect.size.y)), col)

## The cities in the order they get their names on a crowded map: your own, then capitals, then the largest.
func by_weight():
 var rows = game.cities.map(func(c): return [0 if c.owner == game.active else 1, 0 if game.is_capital(c) else 1, -c.pop, c.at, c])
 rows.sort_custom(func(x, y): return x.slice(0, 4) < y.slice(0, 4))
 return rows.map(func(r): return r[4])

## Stands for a city whose name has no room until the view comes closer.
func speck(pos, tone):
 if covered(Rect2(pos, Vector2.ZERO)) or taken.any(func(r): return r.has_point(pos)): return
 draw_circle(pos, 6.0, Color("0a282de8"))
 draw_circle(pos, 4.2, tone.lightened(0.2))

# ---- food on the ground
## Where the food of the ground is told: round people who gather or look for a home, and round the pointer while they are in
## hand. Where a city places its people, draw_people tells it with the rest. The option shows it all.
func food_spots():
 if not show.yield or people_marks != null: return []
 if int(show.yield) == 2: return game.p.seen.keys()
 if mover and mover.kind in FOUNDERS and mover.owner == game.active:
  var out = game.world.patch(mover.at, 2)
  if hovered >= 0: for i in game.world.patch(hovered, 1): if i not in out: out.append(i)
  return out
 return []

const PLENTY = 4
const RIM = [Vector2(-1.3, 0), Vector2(1.3, 0), Vector2(0, -1.3), Vector2(0, 1.3), Vector2(1, 1), Vector2(-1, 1)]
## One small mark to a tile: a stalk and how much. Nothing on the open sea or over a name.
func draw_food():
 if globe.height() >= 12: return
 for i in food_spots():
  var pos = globe.screen(i, 0.1)
  if pos.x < 0 or pos.y < 70 or pos.x > 1440 or pos.y > 810 or not globe.laid(i): continue
  var t = game.world.tiles[i]
  if t.water and t.adj.all(func(j): return game.world.tiles[j].water): continue
  var food = game.food_yield(t) + food_bonus(i)
  if food <= 0: continue
  pos.y += clampf(150.0 / maxf(globe.range_now, 1.0), 12.0, 24.0)
  var wide = 29.0 if food < 10 else 37.0
  var box = Rect2(pos - Vector2(wide / 2.0, 9), Vector2(wide, 18))
  if covered(box) or taken.any(func(r): return r.intersects(box)): continue
  # No box behind it: a thin dark edge round stalk and number keeps them clear of sand, grass and snow.
  # Plenty is told by a brighter, larger number.
  var rich = food >= PLENTY
  var size = 17 if rich else 14
  var grain = Rect2(box.position + (Vector2(-1, 0.5) if rich else Vector2(1, 1.5)), Vector2.ONE * (17.0 if rich else 14.5))
  for d in RIM: draw_texture_rect(GRAIN, Rect2(grain.position + d, grain.size), false, Color(0, 0, 0, 0.5))
  draw_texture_rect(GRAIN, grain, false, Color(1.25, 1.25, 1.1) if rich else Color.WHITE)
  var at = box.position + Vector2(17, 15 if rich else 14)
  draw_string_outline(ui.BODY, at, str(food), HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(0.02, 0.07, 0.05, 0.85))
  draw_string(ui.BODY, at, str(food), HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("d6ff8c") if rich else ui.PALE)

## Whether a label may stand on a tile: its people have found it, and the cloud has lifted from it. A scenario can open on
## charts of the whole world, and its ground is then uncovered over the first moments.
func bare(i): return i in game.p.seen and globe.laid(i)

func _draw():
 told = {}
 if not game or not globe or not visible: return
 effects()
 if cloud and globe.motion and globe.local_weather != "" and globe.range_now < 10.0:
  for start in weather:
   var snow = globe.local_weather == "Snow"
   var pos = (start + Vector2(-wind * 2.0, wind * (1.7 if snow else 13.0))).posmodv(Vector2(1440, 810))
   if snow: draw_circle(pos, 1.8, Color(1, 1, 1, 0.66))
   else: draw_line(pos, pos + Vector2(-4, 13), Color(0.6, 0.85, 1, 0.35), 1.4)
 if globe.motion and globe.range_now < 6.0 and globe.center_id in game.p.seen:
  var tile = game.world.tiles[globe.center_id]
  if tile.bio in ["Forest", "Swamp", "Grassland"] and absf(tile.p.y) > 0.34 and Almanac.season(game.turn, tile.p.y) == 2:
   for j in mini(26, weather.size()):
    var leaf = (weather[j] + Vector2(1.45 * wind + 24 * sin(0.06 * wind + j), wind * (0.8 + j * 0.028))).posmodv(Vector2(1440, 810))
    draw_line(leaf, leaf + Vector2.from_angle(0.087 * wind + j) * 5.0, Color("d2853cb8") if j % 2 else Color("dfad4eb0"), 2.0)
 var band = mover if mover and mover.kind in SETTLERS and mover.owner == game.active else null
 if band == null and globe.lens == SETTLING:
  # With nobody in hand who could settle, the best places are sought where the player is looking.
  if mover and mover.kind in FOUNDERS and mover.owner == game.active: band = mover
  else:
   var seen = globe.pick(Vector2(720, 405))
   if seen >= 0 and (looked < 0 or looked >= game.world.tiles.size() or game.world.near(seen, looked) > 2.5): looked = seen
   if looked >= 0: band = {"uid": -1, "at": looked, "owner": game.active}
 read_ground(band)
 if band and globe.range_now < 16.0: draw_ground()
 var idx = globe.current
 var moving = mover and mover in game.units
 var market = route_at(last_mouse) if moving else -1
 var path = movement_path() if moving and market < 0 and game.UNITS[mover.kind][7] not in ["Air", "Missile"] else []
 var previewing = not path.is_empty() and path.back() == hovered
 ores.clear()
 if globe.height() < 14 and faded() > 0.04:
  for i in game.p.seen if globe.lens == 3 or show.res else []:
   var t = game.world.tiles[i]
   if t.cooldown: continue
   var spot = globe.screen(i, 0.23)
   if spot.x < -30 or spot.x > 1470 or spot.y < BAR or spot.y > 840 or not globe.laid(i): continue
   var r = game.shown_res(t)
   if not r:
    # What still lies in the ground has the same coin, or two smaller ones side by side where there is oil as well as ore.
    var low = game.Works.buried(game, i)
    for n in low.size(): ores.append([spot + Vector2(24.0 * n - 12.0 * (low.size() - 1), 0), low[n], 10.5 if low.size() > 1 else 16.0])
    continue
   if previewing and i == hovered and globe.lens != 3: continue
   ores.append([spot, r, 16.0])
 if show.wonders and globe.height() < 18:
  for i in game.world.naturals:
   if game.world.tiles[i].get("natural_id", -1) == 0:
    var nearest = {}
    for j in game.world.polar_cells:
     if not bare(j): continue
     var pt = globe.screen(j, 0.72)
     if pt.x < 0.0 or pt.x > 1440.0 or pt.y < 8.0 or pt.y > 760.0: continue
     var pole = game.world.tiles[j].p.y > 0.0
     if not nearest.has(pole) or pt.distance_squared_to(Vector2(720, 405)) < nearest[pole].distance_squared_to(Vector2(720, 405)): nearest[pole] = pt
    for pole in nearest: named(nearest[pole], "Aurora Borealis" if pole else "Aurora Australis", -1, "Star")
   elif bare(i): named(globe.screen(i, 0.9), game.world.tiles[i].natural, game.world.tiles[i].owner, "Star")
 if globe.lens in [6, 7]: draw_flows()
 if globe.lens == 5: draw_moves()
 if globe.lens == 8: draw_lanes()
 nameplates.clear()
 taken.clear()
 var asking = {}
 for o in game.asks(game.active): asking[o.from] = true
 var under = 62.0 if globe.lens in [5, 6, 7] else 20.0
 for c in by_weight() if show.names else []:
  if not bare(c.at): continue
  var pos = globe.screen(c.at, 0.42)
  if pos.x < -120 or pos.x > 1560 or pos.y < -60 or pos.y > 870: continue
  var left = maxi(game.camp_left(c), game.Colonies.left(game, c)) if c.owner == game.active else -1
  var signs = []
  if game.is_capital(c): signs.append(["../production/capital", Color("ffd76a")])
  if c.has("holy"): signs.append(["../production/holycity", Color("ffe9b6")])
  # Whoever gives the orders here, if not the people themselves.
  var rule_ = "vassal" if Holdings.lord(game, c.owner) >= 0 else Holdings.kind(c)
  var ruler = Holdings.trim(game, rule_, c.owner, Arms) if rule_ else null
  if rule_: signs.append([Holdings.SIGN[rule_], ruler])
  # Your own agents, which nobody else sees.
  if game.Agents.hidden(game.p, c.owner, c.at): signs.append(["../production/eye", Color("9fe8d0")])
  # Behind the name: whose culture leads here, then whose faith.
  var tail = []
  var folk = Arms.leader(game, c.culture)
  tail.append([Arms.crest(game, folk if folk >= 0 else c.owner), Arms.main(game, folk if folk >= 0 else c.owner).lightened(0.25)])
  var creed = Arms.leader(game, c.faith)
  if creed >= 0 and game.players[creed].faith: tail.append([Arms.faith_sign(game, creed), Arms.main(game, creed).lightened(0.45)])
  # The name with the bars under it, the ring of a camp before it, and what is being made after it.
  var after = 57.0 if c.owner == game.active and c.job else (20.0 if asking.has(c.owner) else 0.0)
  var ill = c.owner == game.active and c.get("loyalty", 100.0) < 40.0 or c.get("plague", 0) > game.turn
  var before = 36.0 + 34.0 * int(left >= 0) + 32.0 * int(ill)
  var box = tag(pos, c.name, ui.PALE, 16, signs, Arms.main(game, c.owner), Arms.deep(game, c.owner), tail, [before, after, under])
  if box == null: speck(pos, Arms.main(game, c.owner))
  if box:
   if rule_: dashes(box, ruler)
   nameplates[c.at] = box
   taken.append(Rect2(box.position - Vector2(before, 0), box.size + Vector2(before + after, under)))
  # Under the panels of an open city there is no name, and nothing may be hung from it.
  if box == null: continue
  city_bars(c, pos)
  people_ring(Vector2(box.position.x - 19, box.get_center().y), c)
  if rule_ == "governor": draw_arc(Vector2(box.position.x - 19, box.get_center().y), 15.5, 0, TAU, 40, Holdings.GOVERNOR, 1.6, true)
  if left >= 0:
   # Left of its people, the turns a camp has left stand in a ring that empties.
   var hub = Vector2(box.position.x - 53, box.get_center().y)
   var share = left / float(maxi(1, game.Colonies.LIFE if game.Colonies.young(c) else game.camp_span(c)))
   draw_circle(hub, 15, Color("0a282de8"))
   draw_arc(hub, 13, 0, TAU, 40, Color(0, 0, 0, 0.5), 4.0, true)
   draw_arc(hub, 13, -PI / 2, -PI / 2 + TAU * share, 40, Arms.fading(share), 4.0, true)
   draw_string(ui.BODY, hub + Vector2(-13, 5), str(left), HORIZONTAL_ALIGNMENT_CENTER, 26, 13, Arms.fading(share))
  if c.owner == game.active and c.job:
   # What is being made, in a ring that fills, and the turns it still needs.
   var hub = Vector2(box.end.x + 19, box.get_center().y)
   var page = book(c, 1, func(): return [float(maxi(1, game.city_cost(c, c.job))), maxi(1, game.income(c)[1])])
   var cost = page[0]
   var rate = page[1]
   draw_circle(hub, 15, Color("0a282de8"))
   draw_arc(hub, 13, 0, TAU, 40, Color(0, 0, 0, 0.5), 3.5, true)
   draw_arc(hub, 13, -PI / 2, -PI / 2 + TAU * clampf(game.progress(c) / cost, 0.0, 1.0), 40, ui.SEA, 3.5, true)
   picture(game.Emblems.of(game.title(game.order_name(c.job))), hub, 17, ui.PALE)
   draw_string(ui.BODY, hub + Vector2(16, 5), str(maxi(1, ceili((cost - game.progress(c)) / rate))), HORIZONTAL_ALIGNMENT_LEFT, 30, 13, ui.SEA)
  if game.p.war.has(c.owner) or c.owner == game.active:
   if game.Siege.besieged(game, c): tag(pos + Vector2(0, 66 if globe.lens in [5, 6, 7] else 44), "Under siege", Color("ff8a70"), 12)
  if c.owner == game.active and c.get("loyalty", 100.0) < 40.0 or c.get("plague", 0) > game.turn: picture("../production/plague" if c.get("plague", 0) > game.turn else "../production/rebel", Vector2(box.position.x - (87 if left >= 0 else 53), box.get_center().y), 24, Color("ff8a70"))
  if asking.has(c.owner): alarm(Vector2(box.end.x + 9, box.position.y))
  if globe.lens in [5, 6, 7]: city_lens(c, Vector2(pos.x, pos.y + (42 if game.armor_max(c) > 0 or c.hp < game.city_max(c) else 27)))
 for q in game.posts if show.names else []:
  if q.at < 0 or not bare(q.at): continue
  # The name lies on the ground before the envoy or chief, never over them.
  if q.type == "Envoy" and q.has("city"):
   # A city state wears the same plate as any city: its name, its people, its colours, and who leads its faith and favour.
   var at = globe.screen(q.at, 0.42)
   if at.x < -120 or at.x > 1560 or at.y < -60 or at.y > 870: continue
   var hue = game.tone(q.id)
   var signs = [["../production/capital", hue.lightened(0.3)]]
   if q.get("overlord", -1) >= 0: signs.append([Holdings.SIGN.vassal, Holdings.trim(game, "vassal", q.id, Arms)])
   if q.id in game.p.war: signs.append(["../production/rebel", Color("ff5a4e")])
   if game.Agents.hidden(game.p, q.id, q.at): signs.append(["../production/eye", Color("9fe8d0")])
   var lord = q.get("overlord", -1)
   var tail = [[Arms.Archetypes.emblem(q), hue.lightened(0.25)]] + ([[Arms.crest(game, lord), Arms.main(game, lord).lightened(0.25)]] if lord >= 0 else [])
   var plate_ = tag(at, q.label, ui.PALE, 16, signs, hue, ui.field(Arms.BLACK), tail, [36.0, 20.0, 20.0])
   if plate_ == null:
    speck(at, hue)
    continue
   if lord >= 0: dashes(plate_, Holdings.trim(game, "vassal", q.id, Arms))
   taken.append(Rect2(plate_.position - Vector2(36, 0), plate_.size + Vector2(56, 20)))
   people_ring(Vector2(plate_.position.x - 19, plate_.get_center().y), q.city, hue)
   city_bars(q.city, at)
   if game.Clans.waiting(q, game.active): alarm(Vector2(plate_.end.x + 9, plate_.position.y))
   continue
  var pos = globe.screen(q.at, 0.0)
  if pos.x < -900: continue
  pos.y += clampf(150.0 / maxf(globe.range_now, 1.0), 26.0, 64.0)
  # Barbarian clans fly red whatever they have agreed to.
  var tone = Color("ff5a4e") if q.type == "Warden" or q.id in game.p.war else (ui.SEA if q.get("overlord", -1) == game.active else ui.PALE)
  var mark = "../production/rebel" if q.has("rebel") else ("../production/free" if q.type == "Free" else "")
  var box = tag(pos, q.label + ("   ·   joins %s in %d" % [game.label(q.suitor), maxi(1, q.joins - game.turn)] if q.type == "Free" and q.get("suitor", -1) >= 0 else ""), tone, 14, ([[mark, tone]] if mark else []) + ([["../production/eye", Color("9fe8d0")]] if game.Agents.hidden(game.p, q.id, q.at) else []), null, null, [[Arms.HORDES, tone]] if q.type == "Warden" else [], [0.0, 20.0, under if q.type == "Free" else 9.0])
  if box == null: continue
  if q.type == "Free" and globe.lens in [5, 6, 7]: city_lens(q.city, pos + Vector2(0, 27))
  taken.append(Rect2(box.position, box.size + Vector2(20, under if q.type == "Free" else 9.0)))
  if q.hp < 100: bar(Rect2(box.position.x, box.end.y + 3, box.size.x, 6), q.hp / 100.0, Color("e2574c").lerp(Color("79c86a"), q.hp / 100.0))
  if game.Clans.waiting(q, game.active): alarm(Vector2(box.end.x + 9, box.position.y))
 if show.wonders and globe.height() < 10.0:
  for c in game.cities:
   for k in c.get("sites", {}):
    if k in game.WONDERS and k in c.built and bare(c.sites[k]): named(globe.screen(c.sites[k], 0.5), k, c.owner, game.Emblems.of(k))
 camp_boxes.clear()
 for b in game.beasts:
  if not show.units or b.at not in game.p.vision or not globe.laid(b.at): continue
  # Herds are for those who look closely. Raiders and their camps show from any height.
  if not b.has("tribe") and faded() < 0.05: continue
  var pos = globe.screen(b.at, 0.24)
  if pos.x < -900 or pos.y < BAR + 26: continue
  var tone = ENEMY if not b.has("tribe") else Arms.RED.lightened(0.12)
  # The same round badge that people's units wear, with a paw in it and the red rim of an enemy.
  pos.y -= 26 if not b.has("tribe") else 26 + clampf(70.0 / maxf(globe.range_now, 1.0), 8.0, 40.0)
  taken.append(Rect2(pos - Vector2(14, 14), Vector2(28, 28)))
  var f = veil(pos) if b.has("tribe") or veil(pos) == 1.0 else faded()
  draw_circle(pos, 14, Color(Color("120c0d") if b.has("tribe") else Color("2a2f1e"), f))
  draw_arc(pos, 13, -PI / 2, TAU * float(b.hp) / game.Wildlife.full(b) - PI / 2, 30, Color(tone, f), 2.4, true)
  if b.kind == "Barbarian camp":
   picture(Arms.HORDES, pos, 20, Color(Color("ffb09a"), f))
   var calm = b.get("paid", {}).get(game.active, -99) > game.turn
   if show.names and globe.height() < 9.0: camp_boxes[b.uid] = tag(pos - Vector2(0, 30), b.tribe + ("   ·   truce" if calm else ""), Color("8fe0c0") if calm else Color("ff5a4e"), 14, [], null if calm else Arms.RED, Color("120c0dee"), [[Arms.HORDES, Color("8fe0c0") if calm else Color("ff5a4e")]], [0.0, 0.0, 0.0])
   if camp_boxes.get(b.uid): taken.append(camp_boxes[b.uid])
  elif b.has("tribe"): picture(game.Emblems.of(b.get("unit", "Spearmen")), pos, 20, Color(Color("ffb09a"), f))
  else: paw(pos, Color(tone.lightened(0.45), f))
 draw_food()
 draw_units(idx)
 if market < 0 and hovered >= 0 and bare(hovered) and people_marks == null:
  var t = game.world.tiles[hovered]
  # Over an enemy in reach of the unit in hand only the fight itself is told: one box, both sides.
  var fate = verdict(path if previewing else [])
  var fight = fate and fate.size() > 2
  if fight: duel(last_mouse, fate[2], ("   ·   ".join(fate[0].filter(func(k): return k.begins_with("An act of war")))))
  # What lies under the pointer, sorted for the hover box.
  var rows = []
  var here = game.city_at(hovered)
  var state = game.posts.filter(func(q): return q.at == hovered)
  var title = here.name if here else (state[0].label if state else (t.natural if t.has("natural_id") else (t.bio if t.bio == t.kind or t.water else "%s %s" % [t.bio, t.kind.to_lower()])))
  var lie = [t.kind + ("  ·  " + t.bio if t.bio != t.kind else "")] if title in [t.get("natural", ""), here.name if here else "", state[0].label if state else ""] else []
  if t.get("canyon", false): lie.append("Canyon")
  if t.get("falls", false): lie.append("Falls")
  if t.kind == "Volcano": lie.append(["Dormant", "Active", "Erupting"][game.world.vent_state(hovered, game.turn)])
  if lie: rows.append(["Land", "  ·  ".join(lie), null])
  if t.owner >= 0: rows.append(["Territory", game.label(t.owner), game.tone(t.owner).lightened(0.35)])
  if t.owner >= 0:
   var seat = game.cities.filter(func(c): return c.owner == t.owner and hovered in game.territory(c))
   var held_as = Holdings.words(game, seat[0] if seat else null, t.owner)
   if held_as: rows.append(["Rule", held_as, Holdings.GOVERNOR if held_as.begins_with("Run by") else ui.GOLD])
  if t.river >= 0: rows.append(["Water", "Navigable river" if t.get("navigable", false) else "River", null])
  elif game.world.riverside(t): rows.append(["Water", "Fresh water", null])
  var held = game.shown_res(t)
  if held: rows.append(["Resource", held, ui.GOLD])
  elif placing == "":
   var ores = game.Works.buried(game, hovered)
   if ores: rows.append(["Resource", "  ·  ".join(ores), ui.GOLD])
  var works = []
  for work in [t.get("wonder", ""), t.get("building", ""), t.improvement, t.get("road", ""), "Power lines" if t.get("cable", false) else "", "Water main" if t.get("pipe", false) else "", game.Highways.Dykes.named(t)]:
   if work: works.append(game.title(work, game.players[t.owner]) if t.owner >= 0 and t.owner < game.players.size() else work)
  if works: rows.append(["Built", "  ·  ".join(works), null])
  var scar = game.Perils.scars(t, game.turn)
  if scar and game.Perils.soil(t, game.turn): rows.append(["Fertile", scar, Color("a8d88a")])
  elif scar: rows.append(["Scarred by", scar, Color("ffb09a")])
  for e in game.hazards.live: if e.kind in game.Perils.ROVE and (hovered == e.at or hovered in game.world.tiles[e.at].adj): rows.append(["Disaster", "%s (%s), on the move" % [e.kind, game.hazards.grade_name(e.kind, e.grade)], Color("ff8a70")])
  var herd = game.beast_at(hovered) if hovered in game.p.vision else null
  if herd: rows.append(["Barbarians" if game.Hordes.ours(herd) else "Animals", "%s  ·  %d%% health  ·  %s" % [game.Hordes.title(herd), 100 * herd.hp / game.Wildlife.full(herd), {"flee": "will bolt", "stand": "stands its ground", "hunt": "hunts people", "raid": "raids and burns", "camp": "sends out raiders"}[game.Wildlife.KINDS[herd.kind][5]]], Color("ffb09a")])
  if t.has("natural_id"):
   var row = game.Planet.NATURALS[t.natural_id]
   var gains = []
   for j in 3: if row[4 + j]: gains.append("+%d %s" % [row[4 + j], ["food", "production", "culture"][j]])
   var more = game.Gifts.words("NATURALS", row[1])
   var all = ([", ".join(gains) + " each turn"] if gains else []) + ([more] if more else [])
   if game.world.barred(hovered): rows.append(["Passage", "Impassable", null])
   if all: rows.append(["Natural wonder", "\n".join(all), ui.GOLD if t.owner == game.active else ui.SEA])
  # On the settling lens, whether a settlement can stand here and why not.
  if ground.has(hovered) and not previewing:
   var kind = mover.kind if mover and mover.kind in FOUNDERS and mover.owner == game.active else "Settler"
   var why = game.site_why(hovered, kind)
   if why == "" and ground[hovered][0] == "far": why = "Too far from the capital  ·  loyalty −%.1f each turn. Send colonists" % ground[hovered][3]
   rows.append(["Settling", why if why else "Open to a settlement" + ("  ·  fresh water at hand" if ground[hovered][1] else "") + ("  ·  loyalty −%.1f each turn" % ground[hovered][3] if ground[hovered].size() > 3 and ground[hovered][3] >= 0.05 else ""), GROUND[ground[hovered][0]].lightened(0.3)])
  if previewing and hovered in game.world.tiles[mover.at].adj: rows.append(["Movement", "%d points" % game.move_cost(mover, mover.at, hovered), null])
  for k in fate[0].size() if fate else 0: rows.append(["Order" if k == 0 else "", fate[0][k].replace("   ·   ", "  ·  "), Color("ff8a70") if fate[1] or fate[0][k].begins_with("An act of war") else ui.PALE])
  if not fate and not previewing and site_marks.has(hovered):
   # What the ground holds, or what sky and water give, for the building being placed.
   var tells = game.Works.tells(game, hovered, placing)
   if tells: rows.append(["Placement", tells[0], ui.GOLD if tells[1] else ui.MUTED])
  if not fight:
   told = {"title": title, "rows": rows}
   # On a badge the box tells of the unit, on the ground of the tile. Either way it says what joining up would make.
   var crowd = crowd_at(last_mouse)
   var here_ = crowd if crowd else game.units.filter(func(u): return u.at == hovered and u.owner == game.active and u != mover)
   if crowd: told = game.Bands.card(game, crowd, mover)
   if here_:
    for u in here_:
     var joint = game.Bands.merger(game, mover, u)
     if joint:
      told.rows.push_front(joint)
      break
 if path: draw_route(path)
 if aim: draw_aim()
 if people_marks:
  draw_people(people_marks)
  var place = person_at(last_mouse)
  if place < 0: place = hovered
  if place >= 0 and place in game.territory(people_marks): told = tell_place(people_marks, place)
 for id in strike_marks[0]:
  var hit = globe.screen(id, 0.1)
  draw_arc(hit, 25, 0, TAU, 36, Color("ff5b4a"), 3.0, true)
  for q in 4: draw_line(hit + Vector2.from_angle(q * PI / 2) * 19, hit + Vector2.from_angle(q * PI / 2) * 31, Color("ff5b4a"), 3.0, true)
 for id in strike_marks[1]: draw_arc(globe.screen(id, 0.1), 25, 0, TAU, 36, Color("6fc3ff"), 3.0, true)
 for id in dig_marks:
  var pt = globe.screen(id, 0.2)
  if pt.x < 0 or globe.height() > 14.0: continue
  draw_circle(pt, 13, ui.INK)
  draw_arc(pt, 13, 0, TAU, 28, Color("d8b080"), 2.0, true)
  draw_line(pt + Vector2(-5, 6), pt + Vector2(5, -5), Color("ffe3a8"), 2.4, true)
  draw_arc(pt + Vector2(1, -1), 7, -PI * 0.85, PI * 0.35, 14, Color("ffe3a8"), 2.4, true)
 for id in route_marks:
  var pt = globe.screen(id, 0.3)
  if pt.x < -900: continue
  var m = route_marks[id]
  if id != market: tag(pt + Vector2(0, 34), "%s   ·   %s   ·   %d tiles" % [m.name, "%d gold" % m.value if game.has("Currency") else "Barter", m.path.size() - 1], ui.SEA, 15)
 if market >= 0: draw_deal(route_marks[market])
 for id in site_marks:
  var pt = globe.screen(id, 0.05)
  var glow = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.004)
  draw_circle(pt, 15.0, Color(ui.INK, 0.85))
  draw_arc(pt, 15.0, 0, TAU, 28, Color(ui.GOLD, glow), 2.5, true)
  draw_rect(Rect2(pt - Vector2(4, 4), Vector2(8, 8)), ui.GOLD)
  if site_notes.has(id) and pt.x > -900 and not (hovered == id and site_dim.has(id)): tag(pt + Vector2(0, 32), site_notes[id], ui.MUTED if site_dim.get(id, false) else (ui.GOLD if hovered == id else ui.SEA), 14)
 draw_swaps()
 for id in price_boxes():
  var rect = boxes[id]
  var info = land_marks[id]
  if covered(rect): continue
  var hover = rect.has_point(last_mouse)
  var tint = ui.GOLD if info[1] else ui.SEA
  if info[0] > game.p.stock.Gold: tint = Color("ef967e")
  var poor = info[0] > game.p.stock.Gold
  # A plate with a coin and the price, and a small point that shows which tile it is for.
  var foot = Vector2(rect.get_center().x, rect.end.y)
  draw_colored_polygon(PackedVector2Array([foot + Vector2(-6, -1), foot + Vector2(6, -1), foot + Vector2(0, 7)]), tint)
  plate(rect, tint, Color("2f918a") if hover and not poor else ui.INK, 2 if hover or info[1] else 1)
  var coin = rect.position + Vector2(15, rect.size.y / 2.0)
  var gild = Color("8a7a68") if poor else Color("f2c14e")
  draw_circle(coin, 8.0, gild.darkened(0.45))
  draw_circle(coin, 6.6, gild)
  draw_arc(coin, 4.2, 0, TAU, 20, gild.darkened(0.35), 1.2, true)
  draw_string(ui.BODY, rect.position + Vector2(27, 20), game.Money.sum(game.p, info[0]) if game.Money.sum(game.p, info[0]).length() < 7 else str(info[0]), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 30, 15, tint if poor else ui.PALE)
  if hover: tag(rect.get_center() - Vector2(0, 30), "Needs %d more gold" % (info[0] - int(game.p.stock.Gold)) if poor else "Buy this tile", tint, 13)
  elif info[1]: tag(rect.get_center() - Vector2(0, 30), "Free in %d turn%s" % [info[1], "" if info[1] == 1 else "s"], ui.GOLD, 13)

## The name of a wonder, in the colours of the people who hold it.
func named(pos, caption, owner, sign):
 if pos.x < -200 or pos.x > 1640: return
 if owner >= 0 and owner < game.players.size(): tag(pos, caption, ui.PALE, 13, [[sign, Color("ffd27a")]], Arms.main(game, owner), Arms.deep(game, owner))
 else: tag(pos, caption, Color("ffd27a"), 13, [[sign, Color("ffd27a")]])

# ---- lenses

## An arrow bowed to the right of the straight way, so that pressure in both directions can be read.
func bow(from, to, tone, wide):
 var a = game.world.tiles[from].p
 var b = game.world.tiles[to].p
 var side = a.cross(b).normalized()
 var far = a.distance_to(b)
 var line = PackedVector2Array()
 for k in range(3, 38):
  var f = k / 40.0
  var v = (a.slerp(b, f) + side * sin(f * PI) * far * 0.12).normalized()
  var pt = globe.screen_at(v * (globe.R + 0.12 + sin(f * PI) * far * 1.6))
  if pt.x > -900: line.append(pt)
 if line.size() < 6: return Vector2(-999, -999)
 draw_polyline(line, Color(0.02, 0.05, 0.08, 0.7), wide + 3.0, true)
 draw_polyline(line, tone, wide, true)
 var tip = line[-1]
 var way = (tip - line[-4]).normalized()
 if way == Vector2.ZERO: way = Vector2.DOWN
 var big = 9.0 + wide
 draw_colored_polygon(PackedVector2Array([tip + way * big * 0.5, tip - way * big + way.orthogonal() * big * 0.62, tip - way * big - way.orthogonal() * big * 0.62]), tone)
 return line[line.size() / 2]

var flow_key = []
var flow_list = []
var growing = {}
func draw_flows():
 var key = [globe.lens, game.turn, game.active, game.cities.size()]
 if key != flow_key:
  flow_key = key
  flow_list = Lenses.flows(game, "culture" if globe.lens == 6 else "faith").filter(func(e): return e.to in game.p.seen and e.from in game.p.seen and e.n >= 0.05)
  flow_list.sort_custom(func(x, y): return x.n > y.n)
 var notes = []
 for e in flow_list.slice(0, 90):
  var tone = Arms.main(game, e.id).lightened(0.12)
  var mid = bow(e.from, e.to, tone, clampf(1.6 + e.n * 0.7, 2.0, 7.0))
  if mid.x > 0 and mid.x < 1440 and mid.y > 60 and mid.y < 810: notes.append([mid, "+%.1f" % e.n if e.n < 10.0 else "+%d" % e.n, tone])
 var taken = []
 for n in notes:
  if taken.any(func(q): return q.distance_to(n[0]) < 26.0): continue
  taken.append(n[0])
  tag(n[0], n[1], ui.PALE, 13, [], n[2])

## Where people have moved in the last ten turns, in the colours of the place they went to.
func draw_moves():
 for c in game.cities:
  if c.owner >= game.players.size() or c.at not in game.p.seen: continue
  for m in game.society.traffic(game, c):
   if m[1] <= 0 or m[0].at not in game.p.seen: continue
   var tone = Arms.main(game, c.owner).lightened(0.15)
   var mid = bow(m[0].at, c.at, tone, clampf(1.8 + m[1] * 0.5, 2.0, 7.0))
   if mid.x > 0 and mid.x < 1440 and mid.y > 60 and mid.y < 810: tag(mid, "%.1fk moved   ·   %s" % [m[1], m[2].to_lower()], ui.PALE, 13, [], tone)

## Under a name: how fast a town grows, or how its people are divided.
func city_lens(c, at):
 if globe.lens == 5:
  if growing.get("key") != [game.turn, game.active]: growing = {"key": [game.turn, game.active]}
  if not growing.has(c.at): growing[c.at] = Lenses.growth(game, c)
  var g = growing[c.at]
  var word = game.Life.ahead(g[1]).to_lower()
  tag(at, "%+.1f%% a turn   ·   %s" % [g[0], word], Color("ff9783") if g[1] < 0 else (Color("b8dd7c") if g[1] > 0 else ui.MUTED), 13)
  return
 var rows = Arms.shares(game, c, "culture" if globe.lens == 6 else "faith").slice(0, 4)
 var rest = 100.0 - rows.reduce(func(s, r): return s + r[1], 0.0)
 if rest >= 1.0: rows.append([-1, rest])
 var w = maxf(110.0, rows.size() * 62.0)
 plate(Rect2(at.x - w / 2.0 - 5, at.y - 13, w + 10, 33), ui.LINE, ui.INK)
 var x = at.x - w / 2.0
 for r in rows:
  draw_rect(Rect2(x, at.y - 8, w * r[1] / 100.0, 6), Arms.main(game, r[0]) if r[0] >= 0 else Color("7d8a8c"))
  x += w * r[1] / 100.0
 x = at.x - w / 2.0
 var step = w / rows.size()
 for r in rows:
  if r[0] >= 0: picture(Arms.crest(game, r[0]) if globe.lens == 6 else Arms.faith_sign(game, r[0]), Vector2(x + 9, at.y + 9), 15, Arms.main(game, r[0]).lightened(0.2))
  draw_string(ui.BODY, Vector2(x + (20 if r[0] >= 0 else 4), at.y + 14), "%d%%%s" % [roundi(r[1]), "" if r[0] >= 0 else " none"], HORIZONTAL_ALIGNMENT_LEFT, step, 12, ui.PALE)
  x += step

## Every route that touches your settlements, with what it earns and who runs it.
func draw_lanes():
 for lane in lanes():
  var mid = globe.screen(lane.path[lane.path.size() / 2], 0.34)
  if mid.x < 0 or mid.x > 1440 or mid.y < 70: continue
  var what = "%s – %s" % [lane.a, lane.b]
  if lane.gold: what += "   ·   %d gold a trip" % lane.gold
  tag(mid, what + ("   ·   barred by raiders" if lane.raided else ""), Color("c9bfda") if lane.raided else (ui.GOLD if lane.mine else ui.SEA), 13)

var lane_key = []
var lane_list = []
func lanes():
 var key = [game.turn, game.active, game.units.size(), game.p.get("lanes", []).size()]
 if key == lane_key: return lane_list
 lane_key = key
 lane_list = []
 for f in game.players:
  for lane in f.get("lanes", []):
   if lane.path.size() < 2 or f.id != game.active and lane.partner != game.active: continue
   lane_list.append({"path": lane.path, "raided": lane.raided, "gold": lane.gold, "mine": f.id == game.active, "a": lane.a, "b": lane.b})
 return lane_list

## Food that improvements and bonuses add to a tile: all of them on the player's own land, those of the people on land that
## nobody holds. Kept until something about the player's cities changes.
var bonus_key = []
var bonus_food = {}
var bonus_city = {}
func food_bonus(i):
 var f = game.p
 var key = [game.get_instance_id(), game.turn, game.active, f.tech.size(), f.stock.get("Gold", 0), f.policies.size()]
 for c in game.towns(f.id): key.append([c.at, c.pop, c.focus, c.built.size(), hash(c.locked), hash(c.get("desks", {})), c.get("land", []).size()])
 if key != bonus_key:
  bonus_key = key
  bonus_food.clear()
  bonus_city.clear()
  for c in game.towns(f.id): for j in game.territory(c): bonus_city[j] = c
 if bonus_food.has(i): return bonus_food[i]
 var t = game.world.tiles[i]
 var n = 0
 if bonus_city.has(i):
  n = game.Works.yields(game, t, f)[0]
  for e in game.Gifts.parts(game, bonus_city[i], i): if e[0] == 0: n += e[1]
 elif t.owner < 0: n = game.Gifts.per_tile(game, f, i, game.Gifts.laws(game, f))[0]
 bonus_food[i] = n
 return n

const YIELD_TONE = [["Food", "b8dd7c"], ["Industry", "f0a868"], ["Gold", "ffd76a"], ["Science", "86c8ff"], ["Influence", "d9a0f0"]]
## The food of the ground itself, told apart: the land, its water, what lives and what is built on it.
func ground_parts(t, f):
 var all = game.food_yield(t)
 var out = []
 var sum = 0
 for e in game.world.food_parts(t, game.shown_res(t, f)):
  out.append(("%d %s" if out.is_empty() and e[1] > 0 else "%+d %s") % [e[1], e[0]])
  sum += e[1]
 var sky_ = game.Climate.Epochs.harvest(game, t)
 if sky_ and sum + sky_ >= 0:
  out.append("%+d %s" % [sky_, game.Climate.Epochs.harvest_name(game)])
  sum += sky_
 sum = maxi(0, sum)
 if t.get("natural_id", 0) > 0 and all > sum: return ["%d %s" % [all, t.natural]]
 if all < sum: out.append("%d damaged land" % (all - sum))
 return out

## The hover box while people are given their places: every yield of the tile, and where each part of it comes from.
func tell_place(c, i):
 var t = game.world.tiles[i]
 var f = game.players[c.owner]
 var land = [game.food_yield(t), 0, 0, 0, 0]
 var made = game.Works.yields(game, t, f)
 var more = game.Gifts.parts(game, c, i)
 var rows = []
 var on = i in game.work(c)
 var peak = t.kind in ["Mountains", "Volcano"] and not t.has("natural_id")
 rows.append(["Work", "Nobody can work here" if peak else ("Pinned here" if i in c.locked else ("Worked" if on else "Free   ·   what it would give")), ui.SEA if on else ui.MUTED])
 var money = game.has("Currency", f)
 for k in 5:
  if k == 2 and not money: continue
  var bits = []
  var sum = land[k] + made[k]
  if k == 0: bits.append_array(ground_parts(t, f))
  elif land[k]: bits.append("%d land" % land[k])
  if made[k]: bits.append("%+d %s" % [made[k], (t.improvement if t.improvement else (game.shown_res(t, f) if game.shown_res(t, f) else "land")).to_lower()])
  # One source can have several bonuses for the same ground.
  var by_name = {}
  for e in more:
   if e[0] != k: continue
   sum += e[1]
   by_name[e[2]] = by_name.get(e[2], 0) + e[1]
  for name_ in by_name: bits.append("%+d %s" % [by_name[name_], name_])
  if sum == 0: continue
  rows.append([YIELD_TONE[k][0], str(sum) + ("   ·   " + ",  ".join(bits) if bits.size() > 1 or more.any(func(e): return e[0] == k) or k == 0 else ""), Color(YIELD_TONE[k][1])])
 var res = game.shown_res(t, f)
 if res: rows.append(["Resource", res, ui.GOLD])
 var room = game.Works.seats(t, f)
 if room > 1:
  var by = game.Works.helping([made[0] + land[0], made[1], made[2], made[3], made[4]])
  var each = []
  for k in 5: if by[k] and (k != 2 or money): each.append("+%d %s" % [by[k], YIELD_TONE[k][0].to_lower()])
  rows.append(["Room", "%d of %d people%s" % [int(on) + game.assign(c).crew.get(i, 0), room, "   ·   each further one " + ", ".join(each) if each else ""], null])
 var rate = game.Gifts.city(game, c).rate
 var whole = []
 for k in 5:
  var name_ = ["food", "prod", "gold", "sci", "cult"][k]
  if rate.get(name_, 0): whole.append("%+d%% %s" % [rate[name_], YIELD_TONE[k][0].to_lower()])
 if whole: rows.append(["Whole city", ", ".join(whole), null])
 return {"title": c.name if i == c.at else (t.natural if t.has("natural_id") else (t.bio if t.bio == t.kind or t.water else "%s %s" % [t.bio, t.kind.to_lower()])), "rows": rows}

## A figure over every tile the city can work: teal where someone works, gold where they are pinned.
func draw_people(c):
 seats.clear()
 var worked = game.work(c)
 for id in game.territory(c):
  var t = game.world.tiles[id]
  if t.kind in ["Mountains", "Volcano"] and not t.has("natural_id"): continue
  var pt = globe.screen(id, 0.1)
  if pt.x < 372 or pt.x > 1068 or pt.y < 74 or pt.y > 790: continue
  seats[id] = pt
  var on = id in worked
  var pinned = id in c.locked
  var hot = last_mouse.distance_to(pt) < 19
  if on:
   # Somebody works here: a full disc, gold where they are pinned, with a dark figure on it.
   var fill = Color("f2c65a") if pinned else Color("35d8c4")
   draw_circle(pt + Vector2(0, 2), 21, Color(0, 0, 0, 0.45))
   draw_circle(pt, 20, Color("fffbe9"))
   draw_circle(pt, 17.5, fill.lightened(0.25) if hot else fill)
   draw_texture_rect(ui.art("Citizen"), Rect2(pt - Vector2(14, 15), Vector2(28, 28)), false, Color("06262c"))
   if pinned:
    draw_circle(pt + Vector2(15, 12), 9, Color("06262c"))
    draw_rect(Rect2(pt + Vector2(10.5, 11), Vector2(9, 7)), ui.GOLD)
    draw_arc(pt + Vector2(15, 11), 3.2, PI, TAU, 10, ui.GOLD, 1.8, true)
  else:
   # Nobody does: a small open ring of dashes with a faint plus, which lights up under the pointer.
   var faint = ui.PALE if hot else Color(0.95, 0.97, 0.95, 0.92)
   draw_circle(pt, 14, Color(0.02, 0.06, 0.08, 0.8 if hot else 0.6))
   for q in 8: draw_arc(pt, 13, q * TAU / 8.0, (q + 0.55) * TAU / 8.0, 6, faint, 1.8, true)
   draw_line(pt - Vector2(5, 0), pt + Vector2(5, 0), faint, 1.8, true)
   draw_line(pt - Vector2(0, 5), pt + Vector2(0, 5), faint, 1.8, true)
  # What the tile gives each turn.
  var v = game.Works.yields(game, t, game.players[c.owner])
  for e in game.Gifts.parts(game, c, id): v[e[0]] += e[1]
  var row = [[v[0] + game.food_yield(t), Color("b8dd7c")], [v[1], Color("f0a868")], [v[2] if game.has("Currency") else 0, Color("ffd76a")], [v[3], Color("86c8ff")], [v[4], Color("d9a0f0")]].filter(func(e): return e[0] > 0)
  var res = game.shown_res(t)
  if res in game.p.stock and res != "Gold": row.append(["+", Color("e8ecee")])
  if row.is_empty(): continue
  var step = 20.0 if row.any(func(e): return str(e[0]).length() > 1) else 14.0
  var w = row.size() * step
  var low = 23.0 if on else 16.0
  for j in row.size():
   var foot = pt + Vector2(-w / 2.0 + j * step, low + 14)
   draw_string_outline(ui.BODY, foot, str(row[j][0]), HORIZONTAL_ALIGNMENT_CENTER, step, 15, 6, Color(0.04, 0.05, 0.06, 0.95 if on else 0.65))
   draw_string(ui.BODY, foot, str(row[j][0]), HORIZONTAL_ALIGNMENT_CENTER, step, 15, row[j][1].lightened(0.25) if on else Color(row[j][1], 0.75))

func person_at(pos):
 for id in seats: if seats[id].distance_to(pos) < 19: return id
 return -1

## The marked city under the pointer: its ground, its name or its tag.
func route_at(pos):
 if route_marks.is_empty(): return -1
 for id in route_marks:
  if nameplates.has(id) and nameplates[id].has_point(pos): return id
  if absf(globe.screen(id, 0.3).x - pos.x) < 110 and absf(globe.screen(id, 0.3).y + 34 - pos.y) < 15: return id
 var i = globe.pick(pos)
 return i if route_marks.has(i) else -1

## What a route to the city under the pointer would bring, in a box over that city.
var deal_key = []
var deal = {}
func draw_deal(d):
 var key = [mover.uid, mover.at, d.at, game.turn]
 if key != deal_key:
  deal_key = key
  deal = game.Trade.preview(game, mover, d)
 var bag = func(goods): return ", ".join(goods.keys().map(func(k): return "%d %s" % [goods[k], k.to_lower()])) if goods else "nothing to spare"
 var rows = [["Round trip", "%d turns   ·   %d tiles each way" % [deal.turns, deal.tiles], ui.PALE]]
 if deal.gold: rows.append(["Profit", "+%d gold a trip   ·   about %.1f a turn" % [deal.gold, deal.gold / float(deal.turns)], ui.GOLD])
 rows.append(["Carries out", bag.call(deal.send), ui.PALE])
 rows.append(["Brings back", bag.call(deal.fetch), ui.PALE])
 if deal.ideas: rows.append(["Ideas", "Word of " + deal.ideas, ui.PALE])
 if deal.theirs: rows.append(["They earn", "%d gold a trip" % deal.theirs, ui.PALE])
 for n in deal.notes: rows.append(["", n, ui.SEA])
 rows.append(["", "Click the city to start this route", ui.GOLD])
 var title = "%s   →   %s" % [deal.from, deal.to]
 var wide = ui.BODY.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 28
 for r in rows: wide = maxf(wide, ui.BODY.get_string_size(r[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + (118 if r[0] else 28))
 var tall = 40.0 + rows.size() * 21
 var pt = globe.screen(d.at, 0.3)
 # Above the city, or below it where there is no room.
 var top = pt.y - 46 - tall if pt.y - 46 - tall > 112 else pt.y + 46
 var box = Rect2(clampf(pt.x - wide / 2.0, 12, 1428 - wide), clampf(top, 112, 640 - tall), wide, tall)
 plate(box, ui.GOLD, ui.INK, 2)
 draw_string(ui.BODY, box.position + Vector2(14, 25), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, ui.PALE)
 for k in rows.size():
  var y = 48 + k * 21
  if rows[k][0]: draw_string(ui.BODY, box.position + Vector2(14, y), rows[k][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ui.MUTED)
  draw_string(ui.BODY, box.position + Vector2(104 if rows[k][0] else 14, y), rows[k][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, rows[k][2])

## Tiles that the open city can take over from another of its people: {tile: name of the city that holds it}.
var swap_marks = {}
func swap_at(pos):
 for id in swap_marks: if globe.screen(id, 0.06).distance_to(pos) < 17.0: return id
 return -1

func draw_swaps():
 for id in swap_marks:
  var pt = globe.screen(id, 0.06)
  if pt.x < 380 or pt.y < 130 or pt.x > 1062 or pt.y > 790: continue
  var hover = last_mouse.distance_to(pt) < 17.0
  var tint = ui.GOLD if hover else ui.SEA
  draw_circle(pt, 15, Color("2f918a") if hover else ui.INK)
  draw_arc(pt, 15, 0, TAU, 30, tint, 1.8, true)
  # Two arrows that pass each other.
  for s in [-1.0, 1.0]:
   var a = pt + Vector2(-7 * s, -4 * s)
   var b = pt + Vector2(7 * s, -4 * s)
   draw_line(a, b, tint, 2.0, true)
   for v in [Vector2(-4, -3.5), Vector2(-4, 3.5)]: draw_line(b, b + v * Vector2(s, 1), tint, 2.0, true)
  if hover: tag(pt + Vector2(0, 32), "Take over from %s" % swap_marks[id], ui.GOLD, 13)

var boxes = {}
func price_boxes():
 boxes.clear()
 for id in land_marks:
  var pt = globe.screen(id, 0.06)
  if pt.x < 390 or pt.y < 142 or pt.x > 1062 or pt.y > 778: continue
  var wide = 38 + 9 * str(land_marks[id][0]).length()
  var box = Rect2(pt - Vector2(wide / 2.0, 15), Vector2(wide, 29))
  if boxes.values().any(func(a): return a.intersects(box)): continue
  boxes[id] = box
 return boxes.keys()

func price_at(pos):
 for id in price_boxes():
  if boxes[id].has_point(pos): return id
 return -1

var impact = -1
var impact_time = 0
func battle(i):
 impact = i
 globe.troops.struck(i)
 impact_time = Time.get_ticks_msec()

func effects():
 if impact != -1:
  var elapsed_s = (Time.get_ticks_msec() - impact_time) * 0.001
  if elapsed_s > 0.65: impact = -1
  else:
   var at = globe.screen(impact, 0.2)
   for j in 17:
    var v = Vector2.from_angle(j * 2.4)
    var p = at + v * elapsed_s * (72 + 17 * (j % 4))
    draw_line(p, p + v * 11, Color(1, 0.58, 0.14, 1.0 - elapsed_s / 0.65), 3.5)
 if globe.night > 0.1:
  for c in game.cities:
   if not bare(c.at): continue
   var at = globe.screen(c.at, 0.16)
   for j in 5:
    draw_circle(at, 5 + j * 4, Color(1, 0.63, 0.11, 0.13 * globe.night))
## Routes glow on the globe itself. The selected unit's supply line is green and shows only while the unit
## is away from its own land.
var supply_key = []
var supply_line = []
func routes():
 var out = {}
 var flight = shot()
 if flight: out.shot = [[flight[0], flight[1]], flight[2], flight[3]]
 if trade_city:
  var k = 0
  for row in game.Trade.calls(game, trade_city):
   k += 1
   if row.path.size() > 1: out["city%d" % k] = [row.path, Color("9d93ad") if row.held else Color(1.0, 0.76, 0.16)]
  return out
 var flash = flash_owner == game.active and Time.get_ticks_msec() < flash_until
 if globe.lens == 8:
  var n = 0
  for lane in lanes():
   n += 1
   out["trade%d" % n] = [lane.path, Color("9d93ad") if lane.raided else (Color(1.0, 0.76, 0.16) if lane.mine else Color(0.35, 0.85, 0.8))]
 elif globe.lens == 1 or flash:
  var n = 0
  for lane in game.p.get("lanes", []):
   n += 1
   if lane.path.size() > 1 and (globe.lens in [1, 8] or lane.partner == flash_partner): out["trade%d" % n] = [lane.path, Color("9d93ad") if lane.raided else Color(1.0, 0.76, 0.16)]
 if mover and mover in game.units and mover.has("trade") and mover.trade.path.size() > 1: out.trade = [mover.trade.path, Color(1.0, 0.76, 0.16)]
 var market = route_at(last_mouse) if mover and mover in game.units else -1
 if market >= 0: out.trade = [route_marks[market].path, Color(1.0, 0.76, 0.16)]
 elif walking():
  var path = movement_path()
  if path:
   # Whoever shoots walks only as far as the shot allows. The shot itself is an arc: see draw_route.
   var short = firing(path)
   if short.size() > 1: out.walk = [short, ATTACK if short.back() == path.back() and game.fights_at(mover, path.back()) else WALK]
 if mover and mover in game.units and mover.supply != -1 and game.world.tiles[mover.at].owner != mover.owner:
  var key = [mover.uid, mover.at, mover.supply, game.turn]
  if key != supply_key:
   supply_key = key
   supply_line = game.supply_path(mover)
  if supply_line.size() > 1: out.supply = [supply_line, Color(0.25, 0.95, 0.38) if game.supply_wait(mover) == 0 else Color(0.72, 0.85, 0.4, 0.55)]
 return out

const WALK = Color(0.2, 0.86, 0.84)
## The way turns red when it ends in a fight.
const ATTACK = Color(1.0, 0.2, 0.14)
func walking(): return mover and mover in game.units and game.UNITS[mover.kind][7] not in ["Air", "Missile"]

## Fences the ground the selected unit can cover this turn. Roads, discoveries and the movements of others
## change it as well as the unit itself, so it is worked out afresh a few times a second.
var reach_due = 0
var reach_was = []
func reach():
 if not walking() or mover.mp <= 0 or aim or not visible:
  reach_was = []
  return globe.ribbons.ring({}, null)
 var now = [mover.uid, mover.at, mover.mp, game.turn, game.p.seen.size()]
 if now == reach_was and Time.get_ticks_msec() < reach_due: return
 reach_was = now
 reach_due = Time.get_ticks_msec() + 350
 var area = game.within(mover)
 var list = area.keys()
 list.sort()
 globe.ribbons.ring(area, [[mover.uid, mover.at], list, globe.surface_heights.size()])

## The selected unit's route: its stored orders, or a preview to the tile under the mouse.
func movement_path():
 var path = mover.get("path", [])
 if hovered >= 0 and hovered != mover.at and hovered in game.p.seen:
  var key = [mover.uid, mover.at, hovered, game.turn]
  if key != route_key:
   route_key = key
   preview = game.find_path(mover, hovered)
  if preview: return preview
 return path

## How an attack on the tile under the pointer would end. See Warfare.outlook.
var fate_key = []
var fate_said = []
func verdict(path):
 if hovered < 0: return []
 if mover == null or mover not in game.units:
  return game.Warfare.town_outlook(game, game.city_at(strike_from), hovered) if strike_from >= 0 and hovered in strike_marks[0] and game.city_at(strike_from) else []
 if hovered == mover.at or mover.has("trade"): return []
 var flies = game.Strike.flies(game, mover)
 if flies and not (aim and aim.mode == "strike" and aim.spots.has(hovered)): return []
 var from = mover.at
 if not flies and not game.prey(mover, hovered) and path:
  from = firing(path).back()
  if from == path.back(): from = path[-2] if path.size() > 1 else mover.at
 elif not flies and game.world.near(mover.at, hovered) > game.Warfare.reach(game, mover) + 0.44: return []
 var key = [mover.uid, from, mover.hp, mover.mp, hovered, game.turn, game.units.size(), game.p.war.size()]
 if key != fate_key:
  fate_key = key
  fate_said = game.Warfare.outlook(game, mover, hovered, from)
 return fate_said

## The way itself is a ribbon on the ground. Here go the turns it takes.
## The way to where the selected unit would stand to fight: all of it for hand to hand, less for bows and guns.
func firing(path):
 var way = [mover.at] + path
 if game.UNITS[mover.kind][3] <= 1 or not game.fights_at(mover, path.back()): return way
 var reach = game.Warfare.reach(game, mover) + 0.44
 for k in way.size(): if game.world.near(way[k], path.back()) <= reach: return way.slice(0, k + 1)
 return way

func draw_route(path):
 var way = firing(path)
 if way.back() != path.back():
  path = way.slice(1)
  if path.is_empty(): return
 var turns = game.path_turns(mover, path)
 var tone = Color("ff7a66") if game.fights_at(mover, path.back()) else ui.SEA
 for k in path.size():
  var pt = globe.screen(path[k], 0.08)
  if pt.x < -900: continue
  var last = k == path.size() - 1 or turns[k + 1] != turns[k]
  if last:
   draw_circle(pt, 11, ui.INK)
   draw_arc(pt, 11, 0, TAU, 24, tone, 2.0, true)
   var txt = str(turns[k])
   var w = ui.BODY.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
   draw_string(ui.BODY, pt + Vector2(-w / 2.0, 5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, tone)
  else:
   draw_circle(pt, 4.2, Color(ui.INK, 0.75))
   draw_circle(pt, 2.6, tone.lerp(ui.PALE, 0.45))

func flash_trade(id):
 flash_owner = game.active
 flash_partner = id
 flash_until = Time.get_ticks_msec() + 9000

## What the minimap's shader needs: a rough index of tiles, their centres and neighbours, and a colour for each.
func smooth_minimap():
 mini_seen = game.p.seen.size()
 mini_who = game.p.id
 if not mini_mat:
  mini_mat = ShaderMaterial.new()
  mini_mat.shader = preload("res://art/minimap.gdshader")
  mini_mat.set_shader_parameter("unknown", Color("546880"))
 if mini_world != game.world:
  mini_world = game.world
  grid(mini_mat, game.world)
 var core = game.p.get("home", -1)
 if core >= 0 and core < game.world.tiles.size():
  var v = game.world.tiles[core].p
  mini_mid = atan2(v.x, v.z) / TAU
 mini_mat.set_shader_parameter("middle", mini_mid)
 paint_minimap(mini_mat, game.p.seen)
 paint_holders()

static func grid(mat, world):
 var tiles = world.tiles
 var rows = ceili(tiles.size() / 64.0)
 var wd = 256
 var ht = 128
 var ids = PackedByteArray()
 ids.resize(wd * ht * 2)
 var hint = 0
 for y in ht:
  var yy = 1.0 - 2.0 * (y + 0.5) / ht
  var r = sqrt(maxf(0.0, 1.0 - yy * yy))
  for x in wd:
   var lon = ((x + 0.5) / wd - 0.5) * TAU
   hint = world.locate(Vector3(sin(lon) * r, yy, cos(lon) * r), hint)
   ids.encode_u16((y * wd + x) * 2, hint)
 var centers = Image.create(64, rows, false, Image.FORMAT_RGBAF)
 var links = Image.create(384, rows, false, Image.FORMAT_RF)
 for i in tiles.size():
  var v = tiles[i].p
  centers.set_pixel(i % 64, int(i / 64), Color(v.x, v.y, v.z))
  for k in mini(6, tiles[i].adj.size()): links.set_pixel(i % 64 * 6 + k, int(i / 64), Color(tiles[i].adj[k] + 1.0, 0, 0))
 mat.set_shader_parameter("ids", ImageTexture.create_from_image(Image.create_from_data(wd, ht, false, Image.FORMAT_RG8, ids)))
 mat.set_shader_parameter("centers", ImageTexture.create_from_image(centers))
 mat.set_shader_parameter("links", ImageTexture.create_from_image(links))
 mat.set_shader_parameter("spacing", tiles[0].p.distance_to(tiles[tiles[0].adj[0]].p))

## Territory in the colour of its people, as far as this people knows the land.
var holders_mark = 0
func paint_holders():
 var tiles = game.world.tiles
 var who = PackedInt32Array()
 who.resize(tiles.size())
 who.fill(-1)
 for i in game.p.seen: who[i] = tiles[i].owner
 var mark = hash([who, game.active, game.world.get_instance_id()])
 if mark == holders_mark: return
 holders_mark = mark
 var img = Image.create(64, ceili(tiles.size() / 64.0), false, Image.FORMAT_RGBA8)
 for i in who.size():
  if who[i] >= 0: img.set_pixel(i % 64, int(i / 64), game.tone(who[i]))
 mini_mat.set_shader_parameter("political", 1.35)
 mini_mat.set_shader_parameter("holders", ImageTexture.create_from_image(img))

## Lays the colours and rivers of some tiles on a map: those a people has seen, or all of them.
func paint_minimap(mat, shown): colour(mat, globe, shown, game.world)
static func colour(mat, globe, shown, world = null):
 var tiles = world.tiles if world else globe.w.tiles
 var rows = ceili(tiles.size() / 64.0)
 var tints = Image.create(64, rows, false, Image.FORMAT_RGBA8)
 var streams = Image.create(64, rows, false, Image.FORMAT_RGF)
 for i in shown:
  var c = globe.tint(i)
  # Above 0.75 is land: plains, then hills, then mountains.
  c.a = 0.5 if tiles[i].water else (1.0 if tiles[i].kind in ["Mountains", "Volcano"] else (0.9 if tiles[i].kind == "Hills" else 0.8))
  tints.set_pixel(i % 64, int(i / 64), c)
  if tiles[i].river >= 0 and not tiles[i].water: streams.set_pixel(i % 64, int(i / 64), Color(tiles[i].river + 1.0, 1.0 if tiles[i].get("navigable", false) else clampf(log(maxf(1.0, tiles[i].get("flow", 1.0))) / 5.0, 0.0, 0.8), 0))
 mat.set_shader_parameter("streams", ImageTexture.create_from_image(streams))
 mat.set_shader_parameter("tints", ImageTexture.create_from_image(tints))

## What a point of distance takes from the loyalty of a settlement, in percent.
func sim_share(): return 14.0 * 1.3
