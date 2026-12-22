extends Control
const Almanac = preload("res://src/almanac.gd")
var game
var globe
var ui
var mini = []
var mini_tex
var mini_ids = PackedInt32Array()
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
var last_lanes = {}
var flash_until = 0
var flash_partner = -1
var flash_owner = -1
var show = {"wonders": true, "res": false, "yield": false, "names": true, "units": true}
var mover = null
var route_key = []
var preview = []
var map_origin = Vector2(26, 651)
const SIZE = Vector2(236, 118)

func rebuild():
 var partners = []
 for lane in game.p.get("lanes", []):
  if lane.partner != game.active and lane.partner not in partners:
   partners.append(lane.partner)
   if game.active in last_lanes and lane.partner not in last_lanes[game.active]: flash_trade(lane.partner)
 last_lanes[game.active] = partners
 route_key = []
 mini.clear()
 for i in game.p.seen:
  var t = game.world.tiles[i]
  var v = t.p
  var pt = Vector2(atan2(v.x, v.z) / TAU + 0.5, (1.0 - v.y) * 0.5)
		# Each explored cell as a filled hexagon in map space, nudged across the date line.
  var poly = PackedVector2Array()
  for c in t.corners:
   var q = Vector2(atan2(c.x, c.z) / TAU + 0.5, (1.0 - c.y) * 0.5)
   if q.x - pt.x > 0.5: q.x -= 1.0
   elif pt.x - q.x > 0.5: q.x += 1.0
   poly.append(q.lerp(pt, -0.04))
		# A cell centered on a pole has a full turn of longitude. Project it
		# as a thin cap so its boundary cannot cross itself at the map seam.
  if absf(v.y) > 0.999999:
   var edge = poly[0].y
   poly = PackedVector2Array([Vector2(0, pt.y), Vector2(1, pt.y), Vector2(1, edge), Vector2(0, edge)])
  mini.append([pt * SIZE, globe.tint(i), poly])
 if game.p.seen.size() != mini_seen: smooth_minimap()
 weather.clear()
 var rng = RandomNumberGenerator.new()
 rng.seed = game.turn
 for j in 135: weather.append(Vector2(rng.randf() * 1440, rng.randf() * 810))

func _process(delta):
 if not visible or not game: return
 elapsed += delta
 if elapsed < 0.038: return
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
 draw_rect(rect, Color("071826ea"))
 draw_rect(rect, col, false, 1.0)
 draw_string(ui.BODY, rect.position + Vector2(9, 18), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, r, col)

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
 var path = movement_path() if moving else []
 var previewing = not path.is_empty() and path.back() == hovered
 if globe.range_now < 14:
  for i in game.p.seen:
   var t = game.world.tiles[i]
   var r = game.shown_res(t)
   if not r or t.cooldown or (globe.lens != 3 and i != hovered and not show.res): continue
   if previewing and i == hovered and globe.lens != 3: continue
   tag(globe.screen(i, 0.23), r, ui.TEXT, 14)
 if show.yield and globe.range_now < 12:
  for i in game.p.seen:
   var t = game.world.tiles[i]
   var pos = globe.screen(i, 0.1)
   if pos.x < 0 or pos.y < 70 or pos.x > 1440 or pos.y > 810: continue
   var food = game.food_yield(t)
   var w = 10 * food
   draw_rect(Rect2(pos - Vector2(w / 2.0 + 3, 6), Vector2(w + 6, 12)), Color("071826c0"))
   for k in food: draw_circle(pos + Vector2(-w / 2.0 + 5 + k * 10, 0), 3.6, Color("bfd382"))
 if show.wonders and globe.range_now < 18:
  for i in game.world.naturals:
   if game.world.tiles[i].get("natural_id", -1) == 0:
    var nearest = {}
    for j in game.world.polar_cells:
     if j not in game.p.seen: continue
     var pt = globe.screen(j, 0.72)
     if pt.x < 0.0 or pt.x > 1440.0 or pt.y < 60.0 or pt.y > 760.0: continue
     var pole = game.world.tiles[j].p.y > 0.0
     if not nearest.has(pole) or pt.distance_squared_to(Vector2(720, 405)) < nearest[pole].distance_squared_to(Vector2(720, 405)): nearest[pole] = pt
    for pole in nearest: tag(nearest[pole], "✦  " + ("Aurora Borealis" if pole else "Aurora Australis"), Color("b0f7df"), 14)
   elif i in game.p.seen: tag(globe.screen(i, 0.9), "✦  " + game.world.tiles[i].natural, Color("ffd27a"), 14)
 for c in game.cities:
  if show.names and c.at in game.p.seen: tag(globe.screen(c.at, 0.62), "%s   ·   %d" % [c.name, c.pop], Color(game.CIVS[game.players[c.owner].civ][7]), 16)
 for q in game.posts:
  if q.at in game.p.seen: tag(globe.screen(q.at, 0.5), q.label)
 if show.wonders and globe.range_now < 10.0:
  for c in game.cities:
   for k in c.get("sites", {}):
    if k in game.WONDERS and k in c.built and c.sites[k] in game.p.seen: tag(globe.screen(c.sites[k], 0.5), k, Color("ffe3a8"), 13)
 for b in game.beasts:
  if not show.units or b.at not in game.p.vision or globe.range_now > 9.0: continue
  var spec = game.Wildlife.KINDS[b.kind]
  var pos = globe.screen(b.at, 0.24)
  var tone = Color("ef7c62") if spec[5] == "hunt" else (Color("e9b769") if spec[5] == "stand" else Color("a8d58c"))
  draw_circle(pos, 5.5, ui.INK)
  draw_circle(pos, 3.8, tone)
  if b.hp < spec[1]: draw_arc(pos, 8.0, -PI / 2, TAU * float(b.hp) / spec[1] - PI / 2, 20, tone, 2.0, true)
 var done = {}
 for u in game.units:
  if not show.units: break
  if u.at in done or (u.owner != game.active and u.at not in game.p.vision): continue
  done[u.at] = 1
  var pos = globe.screen(u.at, globe.unit_badge(u))
  if game.city_at(u.at): pos.x += 42
  var col = Color(game.CIVS[game.players[u.owner].civ][7])
  draw_circle(pos, 16, ui.INK)
  draw_arc(pos, 15, -PI / 2, TAU * u.hp * 0.01 - PI / 2, 30, col, 2.4, true)
  var k = "Hunter" if u.kind in game.CIVIL else "Military"
  if k in ui.icons: draw_texture_rect(ui.icons[k], Rect2(pos - Vector2(10, 10), Vector2(20, 20)), false, ui.PALE)
  if u.at == idx: draw_colored_polygon([pos + Vector2(-5, 19), pos + Vector2(5, 19), pos + Vector2(0, 26)], ui.PALE)
 if hovered in game.p.seen and last_mouse.y < 645 and last_mouse.y > 140 and last_mouse.x > 338 and last_mouse.x < 1210 and globe.lens != 3:
  var t = game.world.tiles[hovered]
  var caption = t.kind + ("   ·   " + t.bio if t.bio != t.kind else "")
  if t.river >= 0: caption += "   ·   " + ("Navigable river" if t.get("navigable", false) else "River")
  if t.get("floodplain", false): caption += "   ·   Floodplain"
  if t.get("canyon", false): caption += "   ·   Canyon"
  if t.get("falls", false): caption += "   ·   Falls"
  if t.kind == "Volcano": caption += "   ·   " + ["Dormant", "Active", "Erupting"][game.world.vent_state(hovered, game.turn)]
  if t.has("natural_id") and show.wonders: caption += "   ·   " + t.natural
  for work in [t.get("wonder", ""), t.get("building", ""), t.improvement, t.get("road", "")]:
   if work: caption += "   ·   " + work
  var herd = game.beast_at(hovered) if hovered in game.p.vision else null
  if herd: caption = "%s   ·   %d%% health   ·   %s" % [herd.kind, 100 * herd.hp / game.Wildlife.KINDS[herd.kind][1], {"flee": "will bolt", "stand": "stands its ground", "hunt": "hunts people"}[game.Wildlife.KINDS[herd.kind][5]]]
  var offset = Vector2(0, 40)
  if previewing:
   if hovered in game.world.tiles[mover.at].adj: caption += "   ·   %d MP" % game.move_cost(mover, mover.at, hovered)
   var res = game.shown_res(t)
   if res and not t.cooldown and globe.range_now < 14: caption += "   ·   " + res
   var delta = globe.screen(hovered, 0.08) - globe.screen(mover.at, 0.08)
   offset = Vector2(0, 44 if delta.y >= 0 else -44)
  tag(last_mouse + offset, caption, ui.TEXT, 14)
 if path: draw_route(path)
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
  draw_rect(rect, Color("224854") if hover else ui.INK)
  draw_rect(rect, tint, false, 2.0 if hover or info[1] else 1.0)
  draw_string(ui.BODY, rect.position + Vector2(0, 19), "%d g" % info[0], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 15, tint)
  if info[1]: tag(rect.get_center() - Vector2(0, 28), "Next ~%dt" % info[1], ui.GOLD, 13)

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
 var flash = flash_owner == game.active and Time.get_ticks_msec() < flash_until
 if globe.lens in [1, 8] or flash:
  for lane in game.p.get("lanes", []):
   if globe.lens in [1, 8] or lane.partner == flash_partner: trade_arrow(lane)
 if globe.lens == 1:
  for u in game.troops(game.active):
   if u.supply >= 0: route(u.at, u.supply, ui.SEA)

func route(a, b, color):
 var p = game.world.tiles[a].p
 var q = game.world.tiles[b].p
 for j in 52:
  var t = fposmod(j / 52.0 + wind * 0.001, 1.0)
  var pos = globe.shell.to_global(p.slerp(q, t) * (10.28 + 0.31 * sin(PI * t)))
  if (globe.cam.global_position - pos).dot(pos) > 0: draw_circle(globe.cam.unproject_position(pos), 2.15, color)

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

func draw_route(path):
 var turns = game.path_turns(mover, path)
 var prev = globe.screen(mover.at, 0.08)
 for k in path.size():
  var pt = globe.screen(path[k], 0.08)
  if pt.x > -900 and prev.x > -900:
   draw_line(prev, pt, ui.INK, 5.0, true)
   draw_line(prev, pt, Color("f4d698"), 3.0, true)
  prev = pt
 for k in path.size():
  var pt = globe.screen(path[k], 0.08)
  if pt.x < -900: continue
  var last = k == path.size() - 1 or turns[k + 1] != turns[k]
  if last:
   draw_circle(pt, 11, ui.INK)
   draw_arc(pt, 11, 0, TAU, 24, Color("f4d698"), 2.0, true)
   var txt = str(turns[k])
   var w = ui.BODY.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
   draw_string(ui.BODY, pt + Vector2(-w / 2.0, 5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("f4d698"))
  else: draw_circle(pt, 4, Color("f4d698"))

func flash_trade(id):
 flash_owner = game.active
 flash_partner = id
 flash_until = Time.get_ticks_msec() + 9000

func trade_arrow(lane):
 var path = lane.path
 var clock = Time.get_ticks_msec() * 0.001
 var pulse = 0.5 + 0.5 * sin(clock * 5.0)
 var color = Color("ff6751") if lane.raided else Color(1.0, 0.79 + 0.18 * pulse, 0.08, 0.8 + 0.2 * pulse)
 var a = globe.screen(path[0], 0.14)
 for k in range(1, path.size()):
  var b = globe.screen(path[k], 0.14)
  if a.x > -900 and b.x > -900 and a.distance_to(b) > 2.0:
   var dir = a.direction_to(b)
   draw_line(a, b, Color(0.15, 0.08, 0.01, 0.76), 7.0 + 2.0 * pulse, true)
   draw_line(a, b, color, 2.8 + 1.8 * pulse, true)
   var head = a.lerp(b, 0.12 + 0.84 * fposmod(clock * 1.26, 1.0))
   var span = clampf(a.distance_to(b) * 0.36, 4.0, 13.0)
   var back = head - dir * span
   var wing = dir.orthogonal() * span * 0.54
   draw_colored_polygon([head, back + wing, back - wing], color)
  a = b



func smooth_minimap():
 mini_seen = game.p.seen.size()


 var wd = 480
 var ht = 240
 var img = Image.create(wd, ht, false, Image.FORMAT_RGBA8)
 var dark = Color("0d2435")

 if mini_ids.size() != wd * ht or mini_world != game.world:
  mini_world = game.world
  mini_ids.resize(wd * ht)
  var hint = 0
  for y in ht:
   var yy = 1.0 - 2.0 * (y + 0.5) / ht
   var r = sqrt(maxf(0.0, 1.0 - yy * yy))
   for x in wd:
    var lon = ((x + 0.5) / wd - 0.5) * TAU
    hint = game.world.locate(Vector3(sin(lon) * r, yy, cos(lon) * r), hint)
    mini_ids[y * wd + x] = hint
 var tints = {}
 for y in ht:
  for x in wd:
   var id = mini_ids[y * wd + x]
   if not tints.has(id): tints[id] = globe.tint(id) if game.p.seen.has(id) else dark
   img.set_pixel(x, y, tints[id])
 img.resize(wd / 2, ht / 2, Image.INTERPOLATE_BILINEAR)
 mini_tex = ImageTexture.create_from_image(img)
