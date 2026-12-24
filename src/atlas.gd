extends Control
const Almanac = preload("res://src/almanac.gd")
var game
var globe
var ui
var mini_mat
var mini_world = null
var mini_seen = -1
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
## The city whose residents are being placed, or null.
var people_marks = null
var route_marks = {}
var dig_marks = []
## Choosing a tile for a strike or a patrol: {from, spots, mode, plane}.
var aim = null
var ACCENT = {"strike": Color("ff4433"), "bombard": Color("ff4433"), "patrol": Color("6fc3ff"), "rebase": Color("6fc3ff")}

func draw_arc_path(from, to, tint, plane):
 var line = PackedVector2Array()
 for k in 49:
  var pt = globe.screen_at(globe.arc_point(from, to, k / 48.0, plane))
  if pt.x < -900: continue
  line.append(pt)
 if line.size() < 4: return
 draw_polyline(line, Color(0.02, 0.05, 0.08, 0.8), 8.0, true)
 draw_polyline(line, tint, 4.0, true)
 var tip = line[-1]
 var way = (tip - line[-3]).normalized()
 if way == Vector2.ZERO: way = Vector2.DOWN
 draw_colored_polygon(PackedVector2Array([tip + way * 5.0, tip - way * 17.0 + way.orthogonal() * 10.0, tip - way * 17.0 - way.orthogonal() * 10.0]), tint)

func draw_aim():
 var tint = ACCENT[aim.mode]
 if aim.spots.size() < 90:
  for id in aim.spots:
   var pt = globe.screen(id, 0.05)
   if pt.x > -900: draw_arc(pt, 9, 0, TAU, 20, Color(tint, 0.75), 2.0, true)
 if hovered < 0 or hovered == aim.from: return
 var ok = aim.spots.has(hovered)
 draw_arc_path(aim.from, hovered, tint if ok else Color("8593a0"), aim.plane)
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
var show = {"wonders": true, "res": false, "yield": false, "names": true, "units": true}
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
 if game.p.seen.size() != mini_seen: smooth_minimap()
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
 var mouse = get_global_mouse_position()
 var view = Vector3(globe.lat, globe.lon, globe.range_now)
 if mouse != last_mouse or not last_view.is_equal_approx(view):
  last_view = view
  hovered = globe.pick(mouse)
  last_mouse = mouse
 queue_redraw()
 elapsed = 0.0

func tag(pos, caption, col = Color("f0cf8d"), r = 14):
 var w = ui.BODY.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, r).x + 19
 var rect = Rect2(pos - Vector2(w / 2.0, 14), Vector2(w, 27))
 draw_rect(rect, Color("153f42ea"))
 draw_rect(rect, col, false, 1.0)
 draw_string(ui.BODY, rect.position + Vector2(9, 18), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, r, col)
 return rect

## Each deposit has its own painted coin. Its rim tells plants, animals and minerals apart.
const GRAIN = preload("res://art/icons/Grain.svg")
const RIMS = {"Plant": Color("8fce5a"), "Animal": Color("f0a765"), "Material": Color("9cc3dc"), "Energy": Color("ffd76a")}
var coins = {}
func coin(pos, k, r = 16.0):
 if pos.x < -900: return
 if not coins.has(k):
  var path = "res://art/icons/res/%s.svg" % k
  coins[k] = load(path) if ResourceLoader.exists(path) else null
 draw_circle(pos + Vector2(0, 2), r + 1.5, Color(0, 0, 0, 0.35))
 draw_circle(pos, r, Color("194b4ff2"))
 draw_arc(pos, r, 0, TAU, 40, RIMS.get(game.Works.RES.get(k, ["Material"])[0], ui.TEXT), 2.0, true)
 if coins[k]: draw_texture_rect(coins[k], Rect2(pos - Vector2.ONE * r * 0.76, Vector2.ONE * r * 1.52), false)
 else: draw_string(ui.BODY, pos + Vector2(-r, 5), k.left(2), HORIZONTAL_ALIGNMENT_CENTER, r * 2, 14, ui.TEXT)

## The round marks beside a city's name: a star for a capital, the sign of a faith for its holy city.
func seal(pos, icon, tone):
 if not ui.icons.has(icon): ui.icons[icon] = load("res://art/icons/%s.svg" % icon)
 draw_circle(pos, 14, ui.INK)
 draw_arc(pos, 13, 0, TAU, 40, tone, 2.0, true)
 draw_texture_rect(ui.icons[icon], Rect2(pos - Vector2(9, 9), Vector2(18, 18)), false, ui.PALE)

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
 bar(Rect2(pos.x - w / 2, y, w, 7), f, Color("e2574c").lerp(Color("79c86a"), smoothstep(0.25, 0.8, f)))

func bar(rect, f, col):
 draw_rect(rect.grow(1), Color("153f42ea"))
 draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(f, 0.0, 1.0), rect.size.y)), col)

func _draw():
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
 var idx = globe.current
 var moving = mover and mover in game.units
 var path = movement_path() if moving and game.UNITS[mover.kind][7] not in ["Air", "Missile"] else []
 var previewing = not path.is_empty() and path.back() == hovered
 if globe.range_now < 14:
  for i in game.p.seen if globe.lens == 3 or show.res else []:
   var t = game.world.tiles[i]
   if not t.res or t.cooldown: continue
   var r = game.shown_res(t)
   if not r: continue
   if previewing and i == hovered and globe.lens != 3: continue
   coin(globe.screen(i, 0.23), r)
 if show.yield and globe.range_now < 12:
  for i in game.p.seen:
   var t = game.world.tiles[i]
   var pos = globe.screen(i, 0.1)
   if pos.x < 0 or pos.y < 70 or pos.x > 1440 or pos.y > 810: continue
   var food = game.food_yield(t)
   # Rows of up to six stalks, so that rich land stays tidy.
   for k in food:
    var row = int(k / 6)
    var across = mini(6, food - row * 6)
    draw_texture_rect(GRAIN, Rect2(pos + Vector2((k % 6 - (across - 1) / 2.0) * 15.0 - 11, row * 20.0 - 11), Vector2(22, 22)), false)
 if show.wonders and globe.range_now < 18:
  for i in game.world.naturals:
   if game.world.tiles[i].get("natural_id", -1) == 0:
    var nearest = {}
    for j in game.world.polar_cells:
     if j not in game.p.seen: continue
     var pt = globe.screen(j, 0.72)
     if pt.x < 0.0 or pt.x > 1440.0 or pt.y < 8.0 or pt.y > 760.0: continue
     var pole = game.world.tiles[j].p.y > 0.0
     if not nearest.has(pole) or pt.distance_squared_to(Vector2(720, 405)) < nearest[pole].distance_squared_to(Vector2(720, 405)): nearest[pole] = pt
    for pole in nearest: tag(nearest[pole], "✦  " + ("Aurora Borealis" if pole else "Aurora Australis"), Color("b0f7df"), 14)
   elif i in game.p.seen: tag(globe.screen(i, 0.9), "✦  " + game.world.tiles[i].natural, Color("ffd27a"), 14)
 for c in game.cities:
  if show.names and c.at in game.p.seen:
   var pos = globe.screen(c.at, 0.42)
   if pos.x < -900: continue
   var left = game.camp_left(c) if c.owner == game.active else -1
   var extra = ("   ·   %d turn%s left" % [left, "" if left == 1 else "s"]) if left >= 0 else ""
   var tone = Color(game.CIVS[game.players[c.owner].civ][7])
   var box = tag(pos, "%s   ·   %d%s" % [c.name, c.pop, extra], tone, 16)
   var mark = Vector2(box.position.x - 15, box.get_center().y)
   if game.is_capital(c):
    seal(mark, "../production/capital", Color("ffd76a"))
    mark.x -= 30
   if c.has("holy"): seal(mark, game.Emblems.of(game.players[c.holy].mark) if game.players[c.holy].get("mark", "") else "Religion", tone)
   city_bars(c, pos)
   if game.p.war.has(c.owner) or c.owner == game.active:
    if game.Siege.besieged(game, c): tag(pos + Vector2(0, 44), "Under siege", Color("ff8a70"), 12)
   if game.asks(game.active).any(func(o): return o.from == c.owner): alarm(Vector2(box.end.x + 9, box.position.y))
 for q in game.posts:
  if q.at not in game.p.seen: continue
  var pos = globe.screen(q.at, 0.5)
  if pos.x < -900: continue
  var box = tag(pos, q.label, Color("ff8a70") if q.id in game.p.war else (ui.SEA if q.get("overlord", -1) == game.active else ui.PALE))
  if q.hp < 100: bar(Rect2(box.position.x, box.end.y + 3, box.size.x, 6), q.hp / 100.0, Color("e2574c").lerp(Color("79c86a"), q.hp / 100.0))
  if game.Clans.waiting(q, game.active): alarm(Vector2(box.end.x + 9, box.position.y))
 if show.wonders and globe.range_now < 10.0:
  for c in game.cities:
   for k in c.get("sites", {}):
    if k in game.WONDERS and k in c.built and c.sites[k] in game.p.seen: tag(globe.screen(c.sites[k], 0.5), k, Color("ffe3a8"), 13)
 for b in game.beasts:
  if not show.units or b.at not in game.p.vision or globe.range_now > 9.0: continue
  var spec = game.Wildlife.KINDS[b.kind]
  var pos = globe.screen(b.at, 0.24)
  var tone = Color("ef7c62") if spec[5] == "hunt" else (Color("e9b769") if spec[5] == "stand" else Color("a8d58c"))
  # The same round badge that people's units wear, with a paw in it and a rim that says how the animal takes to people.
  pos.y -= 26
  draw_circle(pos, 14, Color("2a2f1e"))
  draw_arc(pos, 13, -PI / 2, TAU * float(b.hp) / spec[1] - PI / 2, 30, tone, 2.4, true)
  paw(pos, tone.lightened(0.45))
 var done = {}
 var walled = {}
 for c in game.cities: walled[c.at] = true
 for u in game.units:
  if not show.units: break
  if u.at in done or (u.owner != game.active and u.at not in game.p.vision): continue
  done[u.at] = 1
  var pos = globe.screen(u.at, globe.unit_badge(u))
  if walled.has(u.at): pos.x += 42
  var col = Color(game.CIVS[game.players[u.owner].civ][7])
  draw_circle(pos, 16, ui.INK)
  draw_arc(pos, 15, -PI / 2, TAU * u.hp * 0.01 - PI / 2, 30, col, 2.4, true)
  if u.has("trade") and u.owner == game.active: draw_circle(pos + Vector2(12, -12), 5, Color(1.0, 0.76, 0.16))
  var k = "Hunter" if u.kind in game.CIVIL else "Military"
  if k in ui.icons: draw_texture_rect(ui.icons[k], Rect2(pos - Vector2(10, 10), Vector2(20, 20)), false, ui.PALE)
  if u.has("link"): draw_arc(pos, 18.5, 0, TAU, 30, ui.SEA, 1.6, true)
  if u.at == idx: draw_colored_polygon([pos + Vector2(-5, 19), pos + Vector2(5, 19), pos + Vector2(0, 26)], ui.PALE)
 if hovered in game.p.seen and last_mouse.y < 645 and last_mouse.y > 140 and people_marks == null and last_mouse.x > 338 and last_mouse.x < 1210 and globe.lens != 3:
  var t = game.world.tiles[hovered]
  var caption = t.kind + ("   ·   " + t.bio if t.bio != t.kind else "")
  if t.river >= 0: caption += "   ·   " + ("Navigable river" if t.get("navigable", false) else "River")
  if t.get("floodplain", false): caption += "   ·   Floodplain"
  if t.get("canyon", false): caption += "   ·   Canyon"
  if t.get("falls", false): caption += "   ·   Falls"
  if t.kind == "Volcano": caption += "   ·   " + ["Dormant", "Active", "Erupting"][game.world.vent_state(hovered, game.turn)]
  for k in game.Planet.sources(t):caption+="   ·   "+k
  if t.has("natural_id") and show.wonders: caption += "   ·   " + t.natural + ("   ·   impassable" if game.world.barred(hovered) else "")
  for work in [t.get("wonder", ""), t.get("building", ""), t.improvement, t.get("road", "")]:
   if work: caption += "   ·   " + (game.title(work, game.players[t.owner]) if t.owner >= 0 and t.owner < game.players.size() else work)
  var held = game.shown_res(t)
  if held and not previewing and show.res: caption += "   ·   " + held
  var herd = game.beast_at(hovered) if hovered in game.p.vision else null
  if herd: caption = "%s   ·   %d%% health   ·   %s" % [herd.kind, 100 * herd.hp / game.Wildlife.KINDS[herd.kind][1], {"flee": "will bolt", "stand": "stands its ground", "hunt": "hunts people"}[game.Wildlife.KINDS[herd.kind][5]]]
  var offset = Vector2(0, 40)
  if previewing:
   if hovered in game.world.tiles[mover.at].adj: caption += "   ·   %d MP" % game.move_cost(mover, mover.at, hovered)
   var res = game.shown_res(t)
   if res and show.res and not t.cooldown and globe.range_now < 14: caption += "   ·   " + res
   var delta = globe.screen(hovered, 0.08) - globe.screen(mover.at, 0.08)
   offset = Vector2(0, 44 if delta.y >= 0 else -44)
  tag(last_mouse + offset, caption, ui.TEXT, 14)
 if path: draw_route(path)
 if aim: draw_aim()
 elif moving and mover.get("patrol", -1) >= 0: draw_arc_path(mover.at, mover.patrol, ACCENT.patrol, true)
 if people_marks: draw_people(people_marks)
 for id in strike_marks[0]:
  var hit = globe.screen(id, 0.1)
  draw_arc(hit, 25, 0, TAU, 36, Color("ff5b4a"), 3.0, true)
  for q in 4: draw_line(hit + Vector2.from_angle(q * PI / 2) * 19, hit + Vector2.from_angle(q * PI / 2) * 31, Color("ff5b4a"), 3.0, true)
 if strike_from >= 0 and aim == null and hovered in strike_marks[0]: draw_arc_path(strike_from, hovered, ACCENT.strike, false)
 for id in strike_marks[1]: draw_arc(globe.screen(id, 0.1), 25, 0, TAU, 36, Color("6fc3ff"), 3.0, true)
 for id in dig_marks:
  var pt = globe.screen(id, 0.2)
  if pt.x < 0 or globe.range_now > 14.0: continue
  draw_circle(pt, 13, ui.INK)
  draw_arc(pt, 13, 0, TAU, 28, Color("d8b080"), 2.0, true)
  draw_line(pt + Vector2(-5, 6), pt + Vector2(5, -5), Color("ffe3a8"), 2.4, true)
  draw_arc(pt + Vector2(1, -1), 7, -PI * 0.85, PI * 0.35, 14, Color("ffe3a8"), 2.4, true)
 for id in route_marks:
  var pt = globe.screen(id, 0.3)
  if pt.x < -900: continue
  var m = route_marks[id]
  tag(pt + Vector2(0, 34), "%s   ·   %s   ·   %d tiles" % m, ui.GOLD if hovered == id or route_at(last_mouse) == id else ui.SEA, 15)
 for id in site_marks:
  var pt = globe.screen(id, 0.05)
  var glow = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.004)
  draw_circle(pt, 15.0, Color(ui.INK, 0.85))
  draw_arc(pt, 15.0, 0, TAU, 28, Color(ui.GOLD, glow), 2.5, true)
  draw_rect(Rect2(pt - Vector2(4, 4), Vector2(8, 8)), ui.GOLD)
 for id in price_boxes():
  var rect = boxes[id]
  var info = land_marks[id]
  var hover = rect.has_point(last_mouse)
  var tint = ui.GOLD if info[1] else ui.SEA
  if info[0] > game.p.stock.Gold: tint = Color("ef967e")
  draw_rect(rect, Color("1d585b") if hover else ui.INK)
  draw_rect(rect, tint, false, 2.0 if hover or info[1] else 1.0)
  draw_string(ui.BODY, rect.position + Vector2(0, 19), "%d g" % info[0], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 15, tint)
  if info[1]: tag(rect.get_center() - Vector2(0, 28), "Next ~%dt" % info[1], ui.GOLD, 13)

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
  var tint = ui.GOLD if pinned else (ui.SEA if on else Color("8297a3"))
  draw_circle(pt, 18, Color("153f42f0") if on else Color("153f42b0"))
  draw_arc(pt, 18, 0, TAU, 32, ui.PALE if hot else tint, 2.6 if on or hot else 1.2, true)
  if "Citizen" not in ui.icons: ui.icons["Citizen"] = load("res://art/icons/Citizen.svg")
  draw_texture_rect(ui.icons["Citizen"], Rect2(pt - Vector2(13, 14), Vector2(26, 26)), false, tint)
  if pinned:
   draw_rect(Rect2(pt + Vector2(8, 6), Vector2(11, 9)), ui.GOLD)
   draw_arc(pt + Vector2(13.5, 6), 3.6, PI, TAU, 10, ui.GOLD, 2.0, true)
  # What the tile gives each turn.
  var v = game.Works.yields(game, t, game.players[c.owner])
  var row = [[v[0] + game.food_yield(t), Color("b8dd7c")], [v[1], Color("f0a868")], [v[2] if game.has("Currency") else 0, Color("ffd76a")], [v[3], Color("86c8ff")], [v[4], Color("d9a0f0")]].filter(func(e): return e[0] > 0)
  var res = game.shown_res(t)
  if res in game.p.stock and res != "Gold": row.append(["+", Color("e8ecee")])
  if row.is_empty(): continue
  var w = row.size() * 14.0
  draw_rect(Rect2(pt + Vector2(-w / 2.0 - 3, 20), Vector2(w + 6, 17)), Color("153f42e0"))
  for j in row.size(): draw_string(ui.BODY, pt + Vector2(-w / 2.0 + j * 14.0, 33), str(row[j][0]), HORIZONTAL_ALIGNMENT_CENTER, 14, 13, row[j][1])

func person_at(pos):
 for id in seats: if seats[id].distance_to(pos) < 19: return id
 return -1

func route_at(pos):
 for id in route_marks: if absf(globe.screen(id, 0.3).x - pos.x) < 110 and absf(globe.screen(id, 0.3).y + 34 - pos.y) < 15: return id
 return -1

var boxes = {}
func price_boxes():
 boxes.clear()
 for id in land_marks:
  var pt = globe.screen(id, 0.06)
  if pt.x < 390 or pt.y < 142 or pt.x > 1405 or pt.y > 778: continue
  var box = Rect2(pt - Vector2(28, 14), Vector2(56, 28))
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
   if c.at not in game.p.seen: continue
   var at = globe.screen(c.at, 0.16)
   for j in 5:
    draw_circle(at, 5 + j * 4, Color(1, 0.63, 0.11, 0.13 * globe.night))
## Routes glow on the globe itself. The selected unit's supply line is green and shows only while the unit
## is away from its own land.
var supply_key = []
var supply_line = []
func routes():
 var out = {}
 if trade_city:
  var k = 0
  for row in game.Trade.calls(game, trade_city):
   k += 1
   if row.path.size() > 1: out["city%d" % k] = [row.path, Color("9d93ad") if row.held else Color(1.0, 0.76, 0.16)]
  return out
 var flash = flash_owner == game.active and Time.get_ticks_msec() < flash_until
 if globe.lens in [1, 8] or flash:
  var n = 0
  for lane in game.p.get("lanes", []):
   n += 1
   if lane.path.size() > 1 and (globe.lens in [1, 8] or lane.partner == flash_partner): out["trade%d" % n] = [lane.path, Color("9d93ad") if lane.raided else Color(1.0, 0.76, 0.16)]
 if mover and mover in game.units and mover.has("trade") and mover.trade.path.size() > 1: out.trade = [mover.trade.path, Color(1.0, 0.76, 0.16)]
 if walking():
  var path = movement_path()
  if path: out.walk = [[mover.at] + path, ATTACK if game.fights_at(mover, path.back()) else WALK]
 if mover and mover in game.units and mover.supply != -1 and game.world.tiles[mover.at].owner != mover.owner:
  var key = [mover.uid, mover.at, mover.supply, game.turn]
  if key != supply_key:
   supply_key = key
   supply_line = game.supply_path(mover)
  if supply_line.size() > 1: out.supply = [supply_line, Color(0.25, 0.95, 0.38)]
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

## The way itself is a ribbon on the ground. Here go the turns it takes.
func draw_route(path):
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
  else: draw_circle(pt, 4, tone)

func flash_trade(id):
 flash_owner = game.active
 flash_partner = id
 flash_until = Time.get_ticks_msec() + 9000

## What the minimap's shader needs: a rough index of tiles, their centres and neighbours, and a colour for each.
func smooth_minimap():
 mini_seen = game.p.seen.size()
 var tiles = game.world.tiles
 var rows = ceili(tiles.size() / 64.0)
 if not mini_mat:
  mini_mat = ShaderMaterial.new()
  mini_mat.shader = preload("res://art/minimap.gdshader")
 if mini_world != game.world:
  mini_world = game.world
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
    hint = game.world.locate(Vector3(sin(lon) * r, yy, cos(lon) * r), hint)
    ids.encode_u16((y * wd + x) * 2, hint)
  var centers = Image.create(64, rows, false, Image.FORMAT_RGBAF)
  var links = Image.create(384, rows, false, Image.FORMAT_RF)
  for i in tiles.size():
   var v = tiles[i].p
   centers.set_pixel(i % 64, int(i / 64), Color(v.x, v.y, v.z))
   for k in mini(6, tiles[i].adj.size()): links.set_pixel(i % 64 * 6 + k, int(i / 64), Color(tiles[i].adj[k] + 1.0, 0, 0))
  mini_mat.set_shader_parameter("ids", ImageTexture.create_from_image(Image.create_from_data(wd, ht, false, Image.FORMAT_RG8, ids)))
  mini_mat.set_shader_parameter("centers", ImageTexture.create_from_image(centers))
  mini_mat.set_shader_parameter("links", ImageTexture.create_from_image(links))
  mini_mat.set_shader_parameter("spacing", tiles[0].p.distance_to(tiles[tiles[0].adj[0]].p))
 paint_minimap(mini_mat, game.p.seen)

## Lays the colours and rivers of some tiles on a map: those a people has seen, or all of them.
func paint_minimap(mat, shown):
 var tiles = game.world.tiles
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
