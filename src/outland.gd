extends Control
## What lies over the ground of another world: the name plates of its towns, the tiles where something may be raised,
## the settlers who are looking for a place, and the small map in the corner. The home world has the same from its atlas.
const Arms = preload("res://src/heraldry.gd")
const Charts = preload("res://src/atlas.gd")
const SIZE = Charts.SIZE
var app
var ui
var globe
var mini_mat = ShaderMaterial.new()
var marks = {}
var hovered = -1
var looked_at = [Vector2(), Vector3(), 0]
var boxes = {}
var chart_of
var party
var party_at = -1
var under = {}
var under_key = -1

func _ready():
 size = Vector2(1440, 810)
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 name = "Outland"
 mini_mat.shader = preload("res://art/minimap.gdshader")

## The small map is laid out anew only for another world. Its colours and borders follow every change.
func chart():
 if chart_of != globe.w:
  chart_of = globe.w
  Charts.grid(mini_mat, globe.w)
  Charts.colour(mini_mat, globe, range(globe.w.tiles.size()))
 var tiles = globe.w.tiles
 var img = Image.create(64, ceili(tiles.size() / 64.0), false, Image.FORMAT_RGBA8)
 for who in app.lands: for i in app.lands[who][0]: img.set_pixel(i % 64, int(i / 64), app.lands[who][1])
 mini_mat.set_shader_parameter("political", 1.35)
 mini_mat.set_shader_parameter("holders", ImageTexture.create_from_image(img))

func _process(_delta):
 visible = app.mode == "surface" and app.modal == "" and not app.cine
 if not visible: return
 var pt = get_global_mouse_position()
 # Looked up again when the pointer or the view moves, and a few times a second besides, as the ground may have changed.
 var view = Vector3(globe.lat, globe.lon, globe.range_now)
 looked_at[2] += 1
 if pt != looked_at[0] or not looked_at[1].is_equal_approx(view) or looked_at[2] % 15 == 0:
  hovered = globe.pick(pt) if app.on_map(pt) else -1
  looked_at[0] = pt
  looked_at[1] = view
 queue_redraw()

## The settlers in hand stand on the tile they mean to settle, as they do at home.
func settle(at):
 if at == party_at and (at < 0 or is_instance_valid(party)): return
 if is_instance_valid(party): party.queue_free()
 party = null
 party_at = at
 if at < 0: return
 var T = globe.troops
 var s = T.assemble(T.ranks("Settler", 100), globe.actors)
 s.grow = T.grow("Settler", false)
 T.stand(s, globe.w.tiles[at].p, at, 0.6)
 party = s.node

func covered(rect):
 return app.town_sel >= 0 and (rect.intersects(Rect2(18, 116, 344, 694)) or rect.intersects(Rect2(1078, 114, 344, 520)))

func tag(pos, words, rim, ground, signs = [], r = 16, col = null):
 var w = ui.BODY.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, r).x
 var px = r + 6.0
 var whole = w + 18 + signs.size() * (px + 3)
 var rect = Rect2(pos - Vector2(whole / 2.0, 14), Vector2(whole, 27))
 if covered(rect): return rect
 draw_style_box(ui.box(Color(ground, 0.94), rim, 6, 2 if r == 16 else 1), rect)
 var x = rect.position.x + 9
 for s in signs:
  picture(s[0], Vector2(x + px / 2.0, rect.get_center().y), px, s[1])
  x += px + 3
 draw_string(ui.BODY, Vector2(x, rect.position.y + 18), words, HORIZONTAL_ALIGNMENT_LEFT, -1, r, col if col else ui.PALE)
 return rect

func picture(k, at, px, tone):
 if ui.art(k): draw_texture_rect(ui.art(k), Rect2(at - Vector2.ONE * px / 2.0, Vector2.ONE * px), false, tone)

func _draw():
 var sim = app.sim
 var place = app.body_sel
 boxes = {}
 var line = sim.Realms.lane(sim.p, place, true)
 for f in sim.players: for t in sim.outposts(f, place):
  var pos = globe.screen(t, 0.42)
  if not Rect2(-120, -60, 1680, 930).has_point(pos): continue
  var folk = "   %d" % maxi(1, sim.Townships.people(sim, f, "planetary", place) / sim.outposts(f, place).size()) if f.id == sim.p.id else ""
  var box = tag(pos, sim.outpost(f, place, t) + folk, Arms.main(sim, f.id), Arms.deep(sim, f.id), [[Arms.crest(sim, f.id), Arms.main(sim, f.id).lightened(0.25)]])
  boxes[t] = box
  if f.id == sim.p.id and line and line[0].due >= 0 and t == sim.outposts(f, place)[0] and not covered(box):
   # What is being made, in a ring that fills, and the turns it still needs.
   var j = line[0]
   var hub = Vector2(box.end.x + 19, box.get_center().y)
   draw_circle(hub, 15, Color("0d2b30e8"))
   draw_arc(hub, 13, 0, TAU, 40, Color(0, 0, 0, 0.5), 3.5, true)
   draw_arc(hub, 13, -PI / 2, -PI / 2 + TAU * clampf(float(sim.turn - j.since) / maxf(1.0, j.due - j.since), 0.0, 1.0), 40, ui.SEA, 3.5, true)
   picture(app.RealmUI.mark(sim, j.kind), hub, 17, ui.PALE)
   draw_string(ui.BODY, hub + Vector2(18, 5), str(maxi(1, j.due - sim.turn)), HORIZONTAL_ALIGNMENT_LEFT, 30, 13, ui.SEA)
 # The country of the people born here.
 for who in app.lands: if who is String:
  var pos = globe.screen(app.lands[who][0].keys()[0], 0.3)
  if Rect2(-120, -60, 1680, 930).has_point(pos): tag(pos, who, app.lands[who][1], Color(app.lands[who][1]).darkened(0.72), [["Star", app.lands[who][1]]])
 # Ground that is being worked on.
 for t in sim.Terraform.tasks(sim, sim.p, place): if t.has("tile"):
  var pt = globe.screen(t.tile, 0.1)
  if pt.x > -900: tag(pt + Vector2(0, 30), "%s   ·   %d" % [app.RealmUI.named(t.kind, t.pick, true), maxi(1, t.due - sim.turn)], ui.SEA, ui.INK, [[sim.ENGINES[t.kind][5], ui.GOLD]], 13)
 for id in marks:
  var pt = globe.screen(id, 0.05)
  if pt.x < -900: continue
  draw_circle(pt, 15.0, Color(ui.INK, 0.85))
  draw_arc(pt, 15.0, 0, TAU, 28, Color(ui.GOLD, 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.004)), 2.5, true)
  draw_rect(Rect2(pt - Vector2(4, 4), Vector2(8, 8)), ui.GOLD)
 if party_at >= 0:
  var pos = globe.screen(party_at, 0.29 * globe.cell_scale() * 1.5)
  if pos.x > -900:
   draw_circle(pos, 16, Arms.deep(sim, sim.p.id))
   draw_arc(pos, 15, 0, TAU, 30, Arms.main(sim, sim.p.id), 2.4, true)
   picture(sim.Emblems.of("Settler"), pos, 22, ui.PALE)
   draw_colored_polygon([pos + Vector2(-5, 19), pos + Vector2(5, 19), pos + Vector2(0, 26)], ui.PALE)
 var pt = get_global_mouse_position()
 if hovered < 0 or hovered >= globe.w.tiles.size() or boxes.values().any(func(b): return b.grow(6).has_point(pt)): return
 var t = globe.w.tiles[hovered]
 if under_key != app.ground_key:
  under_key = app.ground_key
  under = sim.Terraform.cover(sim, sim.p, place)
 var had = sim.worlds(sim.p).get(place, {}).get("patch", {}).get(hovered, {})
 # A giant has no ground to name, only its clouds and the storms in them.
 var words = t.get("deck", t.kind + ("   ·   " + t.bio if t.bio != t.kind else ""))
 if t.res and not t.get("deck", ""): words += "   ·   " + (app.Biota.title(globe.w.wild, t.res) if globe.w.wild else t.res)
 elif is_instance_valid(app.biota) and app.mode == "surface" and app.biota.dwellers(hovered): words += "   ·   " + app.biota.dwellers(hovered)
 if t.has("natural_id"): words += "   ·   " + t.natural
 words += ("   ·   Sky dome" if had.get("dome", false) else ("   ·   Under a sky dome" if under.has(hovered) else ""))
 for who in app.lands: if app.lands[who][0].has(hovered): words += "   ·   " + (sim.label(who) if who is int else who)
 for f in sim.players: if hovered in sim.outposts(f, place): words += "   ·   " + sim.outpost(f, place, hovered)
 for f in sim.players: if app.Groundworks.spots(f, place).has(hovered): words += "   ·   " + app.Groundworks.spots(f, place)[hovered]
 var box = tag(pt + Vector2(0, 40 if pt.y < 690 else -44), words, ui.LINE, ui.INK, [], 14, ui.TEXT)
 if app.shaping and not marks.has(hovered):
  var why = app.shape_check(hovered)
  tag(Vector2(box.get_center().x, box.end.y + 15), why if why else "Outside your land", ui.LINE, ui.INK, [], 13, Color("ff9783"))
