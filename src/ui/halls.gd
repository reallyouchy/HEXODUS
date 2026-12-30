extends RefCounted
## The council halls of the three space ages. The rows of seats lie as in every other hall, and what surrounds them changes: the Planetary
## hall is plates, consoles and a docking ring, the Stellar hall gold and inlay with steps that widen, and the Galactic hall floats.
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
  "spiral": gilded(h, mid, wide)
  "web": afloat(h, mid, wide)

## The rows of seats lie where they lie in every hall of the game: one unbroken step for each, with one long desk before it.
static func row(h, mid, ring, side, deck, desk, edge, lit):
 var r = ring[0]
 var px = ring[1]
 var a0 = h.ends(side)[0]
 var a1 = h.ends(side)[1]
 h.draw_arc(mid, r - px - 19.0, a0, a1, 120, Color(0, 0, 0, 0.34), 7.0, true)
 h.draw_arc(mid, r, a0, a1, 120, deck, px * 2.0 + 26.0, true)
 h.draw_arc(mid, r - px - 7.0, a0, a1, 120, desk, 11.0, true)
 h.draw_arc(mid, r - px - 2.0, a0, a1, 120, edge, 1.5, true)
 h.draw_arc(mid, r - px - 14.0, a0, a1, 120, Color(lit, 0.7), 2.4, true)

# ---------------------------------------------------------------- Planetary: plates and consoles
static func hull(h, mid, wide):
 var k_ = h.look
 h.half(mid, wide - 8, k_.pit)
 # The floor: staggered plates, light and dark, with guide lights let into the seams.
 var rows = maxi(4, int((wide - 154.0) / 46.0))
 for j in rows:
  var r0 = lerpf(118.0, wide - 14.0, j / float(rows))
  var r1 = lerpf(118.0, wide - 14.0, (j + 1) / float(rows))
  var n = 8 + j * 3
  for x in n:
   var a = PI + PI * x / n
   sector(h, mid, r0 + 1.2, r1 - 1.2, a + 1.6 / r0, a + PI / n - 1.6 / r0, k_.pit.lightened([0.07, 0.13, 0.1][(x + j * 2) % 3]), 5)
  if j % 2 == 1: for x in n * 2: h.draw_arc(mid, r0, PI + PI * (x + 0.3) / (n * 2.0), PI + PI * (x + 0.7) / (n * 2.0), 6, Color(k_.line, 0.5), 2.0, true)
 # The hull: one thick, plain band.
 sector(h, mid, wide - 14, wide, PI, TAU, k_.wall, 90)
 h.draw_arc(mid, wide - 14, PI, TAU, 160, k_.dark, 2.0, true)
 # Tiers with plate seams, and a screen let into the desk before every seat.
 for side in 2:
  var n = h.rings[side].size()
  for j in n:
   var ring = h.rings[side][j]
   var r = ring[0]
   var px = ring[1]
   var at = seats(h, side, ring)
   row(h, mid, ring, side, k_.low.lerp(k_.high, float(n - j) / n), k_.desk, k_.edge, k_.line)
   for x in ring[2]:
    var a = at[0] + at[1] * x
    if x: h.draw_line(mid + Vector2.from_angle(a) * (r - px), mid + Vector2.from_angle(a) * (r + px + 12), Color(0, 0, 0, 0.22), 2.0, true)
    var m = a + at[1] / 2.0
    h.draw_arc(mid, r - px - 7, m - 15.0 / r, m + 15.0 / r, 8, k_.stairs.darkened(0.35), 7.0, true)
    h.draw_arc(mid, r - px - 7, m - 12.0 / r, m + 12.0 / r, 8, k_.line, 2.2, true)
 # The sill of the hull, in blocks.
 for side in [-1, 1]: for j in 9:
  var x0 = lerpf(112.0, wide, j / 9.0)
  h.draw_rect(Rect2(mid.x + (x0 + 1.5 if side > 0 else -x0 - (wide - 112.0) / 9.0 + 1.5), mid.y - 5, (wide - 112.0) / 9.0 - 3, 11), k_.wall if j % 2 else k_.wall.darkened(0.15))
 # A gangway of grating between two rails.
 h.draw_line(mid + Vector2(0, -112), mid + Vector2(0, -wide + 14), k_.dark, 34.0)
 for y in range(116, int(wide) - 16, 7): h.draw_line(mid + Vector2(-13, -y), mid + Vector2(13, -y), k_.stairs, 3.0)
 for y in range(130, int(wide) - 24, 42): h.draw_polyline(PackedVector2Array([mid + Vector2(-9, -y), mid + Vector2(0, -y - 8), mid + Vector2(9, -y)]), k_.line, 2.4, true)
 for x in [-16, 16]: h.draw_line(mid + Vector2(x, -112), mid + Vector2(x, -wide + 14), k_.wall, 4.0)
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

# ---------------------------------------------------------------- Stellar: gold and inlay
static func gilded(h, mid, wide):
 var k_ = h.look
 var foot = wide - 15.0
 h.half(mid, foot + 3, k_.dark)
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
 # Tiers edged with gold, and a small lozenge between each seat and the next.
 for side in 2:
  var rows = h.rings[side].size()
  for j in rows:
   var ring = h.rings[side][j]
   var r = ring[0]
   var at = seats(h, side, ring)
   row(h, mid, ring, side, k_.low.lerp(k_.high, float(rows - j) / rows), k_.desk, k_.edge, k_.line)
   h.draw_arc(mid, r + ring[1] + 11.0, h.ends(side)[0], h.ends(side)[1], 120, Color(k_.line, 0.8), 1.6, true)
   for x in range(1, ring[2]):
    var u = Vector2.from_angle(at[0] + at[1] * x)
    var g = mid + u * r
    h.draw_colored_polygon(PackedVector2Array([g + u * 9, g + u.orthogonal() * 5, g - u * 9, g - u.orthogonal() * 5]), Color(k_.line, 0.55))
 # The wall is a plain band of gold.
 h.draw_arc(mid, wide - 7, PI, TAU, 180, k_.wall, 13.0, true)
 h.draw_arc(mid, wide - 13, PI, TAU, 180, k_.wall.darkened(0.35), 2.0, true)
 h.draw_line(mid - Vector2(wide, -2), mid + Vector2(wide, 2), k_.wall.darkened(0.25), 7.0, true)
 h.draw_line(mid - Vector2(wide, 0), mid + Vector2(wide, 0), k_.line, 2.0, true)
 # A cascade of steps that widens as it climbs.
 var y = 112.0
 var x = 0
 while y < foot - 4:
  var deep = minf(13.0 + x * 0.35, foot - y)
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
 # No wall and no edge. The dark thins out until nothing is left of it.
 for j in 24: h.half(mid, wide - 1.0 - j * 1.2, Color(k_.pit, 0.095))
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
 # Pale tiers that rest on nothing, each with its shadow far below it and a blade of light for a desk.
 for side in 2:
  var rows = h.rings[side].size()
  for j in rows:
   var ring = h.rings[side][j]
   var r = ring[0]
   var px = ring[1]
   var a0 = h.ends(side)[0]
   var a1 = h.ends(side)[1]
   h.draw_arc(mid, r - px - 16.0, a0, a1, 120, Color(0, 0, 0, 0.4), 14.0, true)
   h.draw_arc(mid, r, a0, a1, 120, k_.low.lerp(k_.high, float(rows - j) / rows), px * 2.0 + 16.0, true)
   h.draw_arc(mid, r + px + 8.0, a0, a1, 120, k_.edge, 2.0, true)
   h.draw_arc(mid, r - px - 13.0, a0, a1, 120, Color(k_.line, 0.3), 9.0, true)
   h.draw_arc(mid, r - px - 13.0, a0, a1, 120, k_.edge, 3.0, true)
 # Steps that touch nothing.
 var y = 134
 var x = 0
 while y < int(wide) - 18:
  var at = mid + Vector2(0, -y)
  h.draw_set_transform(at, 0.0, Vector2(1.0, 0.42))
  h.draw_circle(Vector2(0, 9), 17, Color(0, 0, 0, 0.35), true, -1.0, true)
  h.draw_circle(Vector2.ZERO, 17, k_.stairs.lerp(k_.high, 0.5 * (x % 2)), true, -1.0, true)
  h.draw_arc(Vector2.ZERO, 17, 0, TAU, 40, k_.edge, 1.8, true)
  h.draw_set_transform(Vector2.ZERO)
  y += 23
  x += 1
 # The line of the floor fades as it leaves the middle.
 for side in [-1, 1]: for j in 16: h.draw_line(mid + Vector2(side * lerpf(122.0, wide - 8.0, j / 16.0), 0), mid + Vector2(side * lerpf(122.0, wide - 8.0, (j + 0.7) / 16.0), 0), Color(k_.edge, 0.95 - 0.055 * j), 2.2, true)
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

## Seats are round as in every hall. Only the frame round them tells the ages apart.
static func frame(h, pt, px, rim, known, out):
 var k_ = h.look
 match k_.kind:
  "star":
   h.draw_circle(pt, rim, k_.chair, true, -1.0, true)
   for j in 4: h.draw_arc(pt, rim + 1.5, out + PI / 4.0 + j * PI / 2.0 - 0.36, out + PI / 4.0 + j * PI / 2.0 + 0.36, 10, k_.wall if known else k_.wall.darkened(0.35), 5.5, true)
  "spiral":
   h.draw_circle(pt, rim, k_.chair, true, -1.0, true)
   h.draw_arc(pt, rim + 1.0, 0, TAU, 60, k_.line if known else k_.line.darkened(0.4), 2.4, true)
  "web":
   h.draw_circle(pt, rim + 1.0, k_.pit, true, -1.0, true)
   h.draw_arc(pt, rim + 1.5, 0, TAU, 60, k_.edge if known else Color(k_.chair, 0.9), 1.8, true)
