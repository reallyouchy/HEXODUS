extends RefCounted
## The council halls of the three space ages, each built in its own way. The Planetary hall is a hull of thick plates with windows, the Stellar
## hall stands on tall ribs with sails of light between them, and the Galactic hall hardly stands at all: its tiers float round free rings.
## Everything is drawn on the chamber `h`, from above, round the point `mid`.

static func sector(h, mid, r0, r1, a0, a1, c, n = 10):
 var p = PackedVector2Array()
 for k in n + 1: p.append(mid + Vector2.from_angle(lerpf(a0, a1, k / float(n))) * r1)
 for k in n + 1: p.append(mid + Vector2.from_angle(lerpf(a1, a0, k / float(n))) * r0)
 h.draw_colored_polygon(p, c)
static func polygon(mid, r, n, turn):
 var p = PackedVector2Array()
 for k in n + 1: p.append(mid + Vector2.from_angle(turn + TAU * k / n) * r)
 return p
## Where the seats of a tier are: the angle where they begin, and the step from one to the next. See seat_all.
static func seats(h, side, ring): return [h.ends(side)[0] + (0.015 if side == 0 else 0.03), (h.SWEEP - 0.045) / ring[2]]
## How far the open floor reaches on one side before the first tier.
static func well(h, wide, side):
 var r = wide - 60.0
 for ring in h.rings[side]: r = minf(r, ring[0] - ring[1] - 28.0)
 return r

static func draw(h, mid, wide):
 match h.look.kind:
  "star": hull(h, mid, wide)
  "spiral": sails(h, mid, wide)
  "web": afloat(h, mid, wide)

# ---------------------------------------------------------------- Planetary: plates, windows and consoles
static func hull(h, mid, wide):
 var k_ = h.look
 h.half(mid, wide - 20, k_.pit)
 # The floor: staggered plates, light and dark, with guide lights let into the seams.
 var rows = maxi(4, int((wide - 154.0) / 46.0))
 for j in rows:
  var r0 = lerpf(118.0, wide - 36.0, j / float(rows))
  var r1 = lerpf(118.0, wide - 36.0, (j + 1) / float(rows))
  var n = 8 + j * 3
  for x in n:
   var a = PI + PI * x / n
   sector(h, mid, r0 + 1.2, r1 - 1.2, a + 1.6 / r0, a + PI / n - 1.6 / r0, k_.pit.lightened([0.07, 0.13, 0.1][(x + j * 2) % 3]), 5)
  if j % 2 == 1: for x in n * 2: h.draw_arc(mid, r0, PI + PI * (x + 0.3) / (n * 2.0), PI + PI * (x + 0.7) / (n * 2.0), 6, Color(k_.line, 0.5), 2.0, true)
 # The hull: thirteen thick segments, every second one standing out, with a window in each.
 sector(h, mid, wide - 37, wide - 9, PI, TAU, k_.dark, 90)
 for j in 13:
  var a0 = PI + PI * j / 13.0 + 0.007
  var a1 = PI + PI * (j + 1) / 13.0 - 0.007
  var out = wide + (3.0 if j % 2 == 0 else -6.0)
  var c = k_.wall if j % 2 == 0 else k_.wall.darkened(0.12)
  sector(h, mid, wide - 36, out, a0, a1, c.darkened(0.3))
  sector(h, mid, wide - 33, out - 3, a0 + 0.004, a1 - 0.004, c)
  h.draw_arc(mid, wide - 34, a0, a1, 16, Color(k_.line, 0.7), 2.0, true)
  var m = (a0 + a1) / 2.0
  var span = 0.066
  var r = wide - 17.0
  for e in [[17.0, c.darkened(0.38)], [12.0, Color("081621")]]:
   h.draw_arc(mid, r, m - span, m + span, 14, e[1], e[0], true)
   for x in [-span, span]: h.draw_circle(mid + Vector2.from_angle(m + x) * r, e[0] / 2.0, e[1], true, -1.0, true)
  for x in 4: h.draw_circle(mid + Vector2.from_angle(m - 0.06 + 0.12 * fposmod(j * 0.37 + x * 0.29, 1.0)) * (r - 3.5 + 7.0 * fposmod(j * 0.61 + x * 0.43, 1.0)), 0.9, Color(1, 1, 1, 0.8), true, -1.0, true)
  h.draw_arc(mid, r + 3.0, m - 0.05, m + 0.02, 8, Color(1, 1, 1, 0.22), 1.5, true)
  for x in [a0 + 0.018, a1 - 0.018]: for y in [wide - 28.0, out - 8.0]: h.draw_circle(mid + Vector2.from_angle(x) * y, 1.7, c.darkened(0.45), true, -1.0, true)
 # Tiers of modules bolted side by side, each with a console and its screen.
 for side in 2:
  var n = h.rings[side].size()
  for j in n:
   var ring = h.rings[side][j]
   var r = ring[0]
   var px = ring[1]
   var tone = k_.low.lerp(k_.high, float(n - j) / n)
   var at = seats(h, side, ring)
   var split = maxi(1, int(at[1] * r / 105.0))
   var step = at[1] / split
   sector(h, mid, r - px - 13, r + px + 12, h.ends(side)[0], h.ends(side)[1], tone.darkened(0.45), 40)
   for x in ring[2] * split:
    var a = at[0] + step * x
    sector(h, mid, r - px - 10, r + px + 9, a + 2.0 / r, a + step - 2.0 / r, tone if x % 2 == 0 else tone.lightened(0.07), 6)
    sector(h, mid, r - px - 27, r - px - 10, a + step * 0.1, a + step * 0.9, Color(0, 0, 0, 0.35), 6)
    sector(h, mid, r - px - 25, r - px - 12, a + step * 0.12, a + step * 0.88, k_.desk, 6)
    sector(h, mid, r - px - 22, r - px - 16, a + step * 0.3, a + step * 0.7, k_.stairs.darkened(0.35), 6)
    h.draw_arc(mid, r - px - 19, a + step * 0.34, a + step * 0.66, 8, k_.line, 2.2, true)
 # The sill of the hull, in blocks.
 for side in [-1, 1]: for j in 9:
  var x0 = lerpf(112.0, wide, j / 9.0)
  h.draw_rect(Rect2(mid.x + (x0 + 1.5 if side > 0 else -x0 - (wide - 112.0) / 9.0 + 1.5), mid.y - 5, (wide - 112.0) / 9.0 - 3, 11), k_.wall if j % 2 else k_.wall.darkened(0.15))
 # A gangway of grating between two rails.
 h.draw_line(mid + Vector2(0, -112), mid + Vector2(0, -wide + 36), k_.dark, 34.0)
 for y in range(116, int(wide) - 38, 7): h.draw_line(mid + Vector2(-13, -y), mid + Vector2(13, -y), k_.stairs, 3.0)
 for y in range(130, int(wide) - 46, 42): h.draw_polyline(PackedVector2Array([mid + Vector2(-9, -y), mid + Vector2(0, -y - 8), mid + Vector2(9, -y)]), k_.line, 2.4, true)
 for x in [-16, 16]: h.draw_line(mid + Vector2(x, -112), mid + Vector2(x, -wide + 36), k_.wall, 4.0)
 # The dais: a docking ring of twelve clamps, a gap, and the platform inside it.
 h.draw_circle(mid, 120, Color(0, 0, 0, 0.35), true, -1.0, true)
 h.draw_circle(mid, 116, k_.dark, true, -1.0, true)
 for j in 12:
  var a = TAU * j / 12.0
  sector(h, mid, 101, 115, a + 0.03, a + TAU / 12.0 - 0.03, k_.wall if j % 2 else k_.wall.darkened(0.13), 8)
  h.draw_circle(mid + Vector2.from_angle(a + TAU / 24.0) * 108, 2.6, k_.stairs, true, -1.0, true)
 h.draw_arc(mid, 98, 0, TAU, 100, Color(k_.line, 0.8), 1.6, true)
 h.draw_circle(mid, 93, k_.stairs, true, -1.0, true)
 h.draw_circle(mid, 88, k_.dais, true, -1.0, true)
 for j in 3: h.draw_arc(mid, 42 + j * 18, 0, TAU, 80, Color(k_.line, 0.26), 1.2, true)
 for e in [[42, 0.3], [60, 2.8], [78, 5.6], [78, 3.5]]: h.draw_circle(mid + Vector2.from_angle(e[1]) * e[0], 2.8, Color(k_.line, 0.6), true, -1.0, true)

# ---------------------------------------------------------------- Stellar: ribs, sails and terraces
static func sails(h, mid, wide):
 var k_ = h.look
 var n = 15
 var foot = wide - 46.0
 h.half(mid, foot + 3, k_.dark)
 # Sails hang between the ribs. Their upper hems sag inward, so the hall has the outline of a flower.
 for j in n:
  var a0 = PI + PI * j / n
  for layer in 4:
   var hem = PackedVector2Array()
   var inset = layer * 0.012
   for x in 15:
    var f = x / 14.0
    hem.append(mid + Vector2.from_angle(lerpf(a0 + inset, a0 + PI / n - inset, f)) * (wide - 2.0 - layer * 5.0 - 24.0 * sin(f * PI)))
   var p = hem.duplicate()
   for x in 15: p.append(mid + Vector2.from_angle(lerpf(a0 + PI / n - inset, a0 + inset, x / 14.0)) * foot)
   h.draw_colored_polygon(p, [k_.stairs.darkened(0.25), k_.stairs, k_.high, k_.high.lightened(0.28)][layer])
   if layer == 0: h.draw_polyline(hem, k_.line, 2.2, true)
 # The floor of the well is inlaid: a wheel of long blades, light on dark, with a band of lozenges round it.
 h.half(mid, foot, k_.pit)
 var ends = [well(h, wide, 0), well(h, wide, 1)]
 for j in 30:
  var end = ends[int(j >= 15)]
  if end < 180.0: continue
  var a = PI + PI * (j + 0.5) / 30.0
  var u = Vector2.from_angle(a)
  var swell = lerpf(118.0, end, 0.62)
  var broad = swell * PI / 60.0 * 0.92
  h.draw_colored_polygon(PackedVector2Array([mid + u * 116, mid + u * swell + u.orthogonal() * broad, mid + u * (end - 26), mid + u * swell - u.orthogonal() * broad]), k_.low.lightened(0.14) if j % 2 else k_.low.darkened(0.12))
  h.draw_line(mid + u * 124, mid + u * (end - 30), Color(k_.line, 0.32), 1.0, true)
  var g = mid + u * (end - 14)
  h.draw_colored_polygon(PackedVector2Array([g + u * 8, g + u.orthogonal() * 6, g - u * 8, g - u.orthogonal() * 6]), Color(k_.line, 0.55))
 for side in 2: if ends[side] >= 180.0: for r in [ends[side] - 26, ends[side] - 2]: h.draw_arc(mid, r, h.ends(side)[0], h.ends(side)[1], 90, Color(k_.line, 0.6), 1.4, true)
 # Terraces: every seat has a round one of its own, joined along the back, with a desk bent round it.
 for side in 2:
  var rows = h.rings[side].size()
  for j in rows:
   var ring = h.rings[side][j]
   var r = ring[0]
   var px = ring[1]
   var tone = k_.low.lerp(k_.high, float(rows - j) / rows)
   var at = seats(h, side, ring)
   var spots = range(ring[2]).map(func(x): return at[0] + at[1] * (x + 0.5))
   h.draw_arc(mid, r + px * 0.35, spots[0], spots[-1], 90, k_.line.darkened(0.25), px * 0.9 + 4.0, true)
   for a in spots:
    h.draw_circle(mid + Vector2.from_angle(a) * r + Vector2(0, 4), px + 16.5, Color(0, 0, 0, 0.3), true, -1.0, true)
    h.draw_circle(mid + Vector2.from_angle(a) * r, px + 15.0, k_.line.darkened(0.15), true, -1.0, true)
   h.draw_arc(mid, r + px * 0.35, spots[0], spots[-1], 90, tone, px * 0.9, true)
   for a in spots:
    var seat = mid + Vector2.from_angle(a) * r
    h.draw_circle(seat, px + 13.0, tone, true, -1.0, true)
    h.draw_arc(seat, px + 9.5, a + PI - 1.05, a + PI + 1.05, 30, k_.dark, 9.0, true)
    h.draw_arc(seat, px + 10.5, a + PI - 1.0, a + PI + 1.0, 30, k_.desk, 6.0, true)
    h.draw_arc(seat, px + 13.0, a + PI - 0.95, a + PI + 0.95, 30, k_.edge, 1.3, true)
 # The ribs: gilded blades that taper to a point above the sails.
 for j in n + 1:
  var a = PI + PI * j / n
  var u = Vector2.from_angle(a)
  var v = u.orthogonal()
  h.draw_colored_polygon(PackedVector2Array([mid + u * (foot - 6), mid + u * (foot + 6) + v * 6.5, mid + u * (wide + 6), mid + u * (foot + 6) - v * 6.5]), k_.wall.darkened(0.3))
  h.draw_colored_polygon(PackedVector2Array([mid + u * (foot - 4), mid + u * (foot + 6) + v * 5.0, mid + u * (wide + 4), mid + u * (foot + 6)]), k_.wall.lightened(0.2))
  h.draw_circle(mid + u * (foot + 6), 3.4, k_.edge, true, -1.0, true)
 h.draw_line(mid - Vector2(wide, -2), mid + Vector2(wide, 2), k_.wall.darkened(0.25), 7.0, true)
 h.draw_line(mid - Vector2(wide, 0), mid + Vector2(wide, 0), k_.line, 2.0, true)
 # A cascade of steps that widens as it climbs.
 var y = 112.0
 var x = 0
 while y < foot - 8:
  var deep = 13.0 + x * 0.35
  sector(h, mid, y, y + deep, PI * 1.5 - 0.075, PI * 1.5 + 0.075, k_.desk.darkened(0.12 if x % 2 else 0.34), 6)
  h.draw_arc(mid, y + deep, PI * 1.5 - 0.075, PI * 1.5 + 0.075, 8, k_.line, 1.4, true)
  y += deep
  x += 1
 # The dais: three steps, twelve sided, each turned against the one below.
 h.draw_circle(mid, 121, Color(0, 0, 0, 0.3), true, -1.0, true)
 for j in 3:
  var p = polygon(mid, 118.0 - j * 12.0, 12, PI / 12.0 * (j % 2))
  h.draw_colored_polygon(p.slice(0, 12), [k_.wall.darkened(0.25), k_.stairs, k_.dais][j])
  h.draw_polyline(p, k_.line, 1.8, true)
 for arm in 4:
  var arc = PackedVector2Array()
  for j in 40: arc.append(mid + Vector2.from_angle(TAU * arm / 4.0 + j / 39.0 * 3.4) * lerpf(8.0, 84.0, j / 39.0))
  h.draw_polyline(arc, Color(k_.line, 0.34 if arm % 2 == 0 else 0.2), 1.8 if arm % 2 == 0 else 1.2, true)

# ---------------------------------------------------------------- Galactic: floating tiers and free rings
static func afloat(h, mid, wide):
 var k_ = h.look
 # No wall. The dark thins out toward the edge.
 for j in 12: h.half(mid, wide - 4.0 - j * 9.0, Color(k_.pit, 0.17))
 # What holds the hall shows only as bent lines of force in the open floor.
 var ends = [well(h, wide, 0), well(h, wide, 1)]
 for j in 46:
  var end = ends[int(j >= 23)]
  if end < 160.0: continue
  var a = PI + PI * (j + 0.5) / 46.0
  var line = PackedVector2Array()
  for x in 22:
   var f = x / 21.0
   var bent = a + (0.34 * f * f) * (1.0 if a < PI * 1.5 else -1.0) * sin((a - PI) * 2.0)
   line.append(mid + Vector2.from_angle(clampf(bent, PI, TAU)) * lerpf(126.0, end + 10.0, f))
  h.draw_polyline(line, Color(k_.high, 0.36 if j % 3 == 0 else 0.17), 1.3, true)
  if j % 3 == 0: h.draw_circle(line[13 + j % 5], 2.2, Color(k_.edge, 0.85), true, -1.0, true)
 for j in 4:
  for side in 2:
   if ends[side] < 170.0: continue
   var r = lerpf(148.0, ends[side] - 4.0, j / 3.0)
   for x in 3: h.draw_arc(mid, r, h.ends(side)[0] + h.SWEEP * (x + 0.12 + 0.07 * j) / 3.0, h.ends(side)[0] + h.SWEEP * (x + 0.72 + 0.05 * j) / 3.0, 30, Color(k_.line, 0.34), 1.3, true)
 # Three broken edges of light stand where a wall would be.
 for e in [[wide - 1.0, 5, 0.06, 0.94, 3.2, 1.0], [wide - 13.0, 7, 0.2, 0.86, 1.6, 0.75], [wide - 22.0, 11, 0.3, 0.7, 1.2, 0.5]]:
  for x in e[1]:
   var a0 = PI + PI * (x + e[2]) / e[1]
   var a1 = PI + PI * (x + e[3]) / e[1]
   h.draw_arc(mid, e[0], a0, a1, 40, Color(k_.line, 0.14 * e[5]), e[4] * 4.0, true)
   h.draw_arc(mid, e[0], a0, a1, 40, Color(k_.edge, e[5]), e[4], true)
 # Every seat floats on a slab of its own, with a shadow far below it and a blade of light for a desk.
 for side in 2:
  var rows = h.rings[side].size()
  for j in rows:
   var ring = h.rings[side][j]
   var r = ring[0]
   var px = ring[1]
   var tone = k_.low.lerp(k_.high, float(rows - j) / rows)
   var at = seats(h, side, ring)
   for x in ring[2]:
    var a = at[0] + at[1] * (x + 0.5)
    var span = minf(at[1] * 0.5 - 5.0 / r, (px + 17.0) / r)
    sector(h, mid + Vector2(0, 9), r - px - 6, r + px + 10, a - span, a + span, Color(0, 0, 0, 0.32), 10)
    sector(h, mid, r - px - 8, r + px + 9, a - span * 0.86, a + span, Color(k_.line, 0.3), 10)
    sector(h, mid, r - px - 6, r + px + 7, a - span * 0.84, a + span * 0.97, tone, 10)
    h.draw_arc(mid, r + px + 8, a - span * 0.86, a + span, 14, k_.edge, 2.4, true)
    h.draw_arc(mid, r - px - 16, a - span * 0.7, a + span * 0.7, 14, Color(k_.line, 0.28), 9.0, true)
    h.draw_arc(mid, r - px - 16, a - span * 0.66, a + span * 0.66, 14, k_.edge, 2.6, true)
 # Steps that touch nothing.
 var y = 134
 var x = 0
 while y < int(wide) - 12:
  var at = mid + Vector2(0, -y)
  h.draw_set_transform(at, 0.0, Vector2(1.0, 0.42))
  h.draw_circle(Vector2(0, 9), 17, Color(0, 0, 0, 0.35), true, -1.0, true)
  h.draw_circle(Vector2.ZERO, 17, k_.stairs.lerp(k_.high, 0.5 * (x % 2)), true, -1.0, true)
  h.draw_arc(Vector2.ZERO, 17, 0, TAU, 40, k_.edge, 1.8, true)
  h.draw_set_transform(Vector2.ZERO)
  y += 23
  x += 1
 # The line of the floor fades as it leaves the middle.
 for side in [-1, 1]: for j in 16: h.draw_line(mid + Vector2(side * lerpf(122.0, wide, j / 16.0), 0), mid + Vector2(side * lerpf(122.0, wide, (j + 0.7) / 16.0), 0), Color(k_.edge, 0.95 - 0.055 * j), 2.2, true)
 # The dais: free rings, one inside the other, round a still dark pool.
 h.draw_circle(mid, 92, Color(k_.dais, 0.95), true, -1.0, true)
 for j in 5: h.draw_circle(mid, 92 - j * 15, Color(k_.pit, 0.2), true, -1.0, true)
 h.draw_arc(mid, 92, 0, TAU, 100, Color(k_.line, 0.8), 1.4, true)
 for j in 3:
  var a = TAU * j / 3.0 + 0.5
  h.draw_arc(mid, 103, a, a + 1.75, 50, Color(k_.high, 0.95), 7.0, true)
  h.draw_arc(mid, 103, a, a + 1.75, 50, k_.edge, 1.6, true)
 h.draw_arc(mid, 117, 0, TAU, 110, Color(k_.line, 0.2), 9.0, true)
 h.draw_arc(mid, 117, 0, TAU, 110, k_.edge, 2.4, true)
 var knots = range(26).map(func(k): return Vector2.from_angle(k * 2.39996) * 82.0 * sqrt((k + 0.6) / 26.0) + Vector2(sin(k * 7.1), cos(k * 4.3)) * 4.0)
 for j in knots.size():
  var near = range(knots.size())
  near.sort_custom(func(a, b): return knots[a].distance_squared_to(knots[j]) < knots[b].distance_squared_to(knots[j]))
  for i in near.slice(1, 4): h.draw_line(mid + knots[j], mid + knots[i], Color(k_.line, 0.2), 1.0, true)
 for q in knots: h.draw_circle(mid + q, 1.6, Color(k_.line, 0.5), true, -1.0, true)

## The frame of a seat: a collar of four clamps, a gilded frame of eight sides, or a thin ring that stands free.
static func frame(h, pt, px, rim, known, out):
 var k_ = h.look
 match k_.kind:
  "star":
   h.draw_circle(pt, rim, k_.chair, true, -1.0, true)
   for j in 4: h.draw_arc(pt, rim + 1.5, out + PI / 4.0 + j * PI / 2.0 - 0.36, out + PI / 4.0 + j * PI / 2.0 + 0.36, 10, k_.wall if known else k_.wall.darkened(0.35), 5.5, true)
  "spiral":
   var p = polygon(pt, rim + 5.0, 8, out + PI / 8.0)
   h.draw_colored_polygon(p.slice(0, 8), k_.chair)
   h.draw_polyline(p, k_.line if known else k_.line.darkened(0.4), 2.4, true)
  "web":
   h.draw_circle(pt, rim + 1.0, k_.pit, true, -1.0, true)
   h.draw_arc(pt, rim + 1.5, 0, TAU, 60, k_.edge if known else Color(k_.chair, 0.9), 1.8, true)
