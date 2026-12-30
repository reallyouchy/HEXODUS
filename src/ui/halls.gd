extends RefCounted
## The council halls of the three space ages. The rows of seats lie as in every other hall, and what surrounds them changes: the Planetary
## hall is plates, consoles and a docking ring, the Stellar hall white shells and gold, and the Galactic hall black, with purple light in the floor.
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
## A band of floor whose colour runs from one shade at its inner edge to another at its outer one.
static func wash(h, mid, r0, r1, a0, a1, c0, c1, n = 60):
 for k in n:
  var u = Vector2.from_angle(lerpf(a0, a1, k / float(n)))
  var v = Vector2.from_angle(lerpf(a0, a1, (k + 1.04) / n) if k < n - 1 else a1)
  h.draw_polygon(PackedVector2Array([mid + u * r0, mid + u * r1, mid + v * r1, mid + v * r0]), PackedColorArray([c0, c1, c1, c0]))

## Light that fades across a band. Unlike a wash it may be seen through, so its pieces meet and never overlap.
static func glow(h, mid, r0, r1, a0, a1, c0, c1, n = 60):
 for k in n:
  var u = Vector2.from_angle(lerpf(a0, a1, k / float(n)))
  var v = Vector2.from_angle(lerpf(a0, a1, (k + 1) / float(n)))
  if r0 <= 0.0: h.draw_polygon(PackedVector2Array([mid, mid + u * r1, mid + v * r1]), PackedColorArray([c0, c1, c1]))
  else: h.draw_polygon(PackedVector2Array([mid + u * r0, mid + u * r1, mid + v * r1, mid + v * r0]), PackedColorArray([c0, c1, c1, c0]))

## A thin dust of stars over the open floor.
static func dust(h, mid, r0, r1, n, c):
 for j in n:
  var u = Vector2.from_angle(PI + PI * fposmod(j * 0.61803 + sin(j * 3.7) * 0.03, 1.0))
  var q = mid + u * lerpf(r0, r1, sqrt(fposmod(j * 0.75488 + 0.13, 1.0)))
  h.draw_circle(q, [0.8, 1.1, 0.8, 1.6, 0.9][j % 5], Color(c, [0.4, 0.6, 0.3, 0.9, 0.45][j % 5]), true, -1.0, true)

static func draw(h, mid, wide):
 match h.look.kind:
  "star": hull(h, mid, wide)
  "spiral": shell(h, mid, wide)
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
 # The floor goes down to the dais in four broad steps, each lit from the middle and in shade under the next.
 for j in 4:
  var r0 = lerpf(100.0, wide - 12.0, j / 4.0)
  var r1 = lerpf(100.0, wide - 12.0, (j + 1) / 4.0)
  var c = k_.pit.lerp(k_.low, 0.62 - 0.15 * j)
  wash(h, mid, r0, r1, PI, TAU, c.lightened(0.05), c.darkened(0.3))
 # The hull: one thick, plain band.
 sector(h, mid, wide - 14, wide, PI, TAU, k_.wall, 90)
 h.draw_arc(mid, wide - 14, PI, TAU, 160, k_.dark, 2.0, true)
 # Smooth tiers, and a screen let into the desk before every seat.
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
    var m = a + at[1] / 2.0
    h.draw_arc(mid, r - px - 7, m - 15.0 / r, m + 15.0 / r, 8, k_.stairs.darkened(0.35), 7.0, true)
    h.draw_arc(mid, r - px - 7, m - 12.0 / r, m + 12.0 / r, 8, k_.line, 2.2, true)
 # The sill of the hull.
 h.draw_line(mid - Vector2(wide, 0), mid + Vector2(wide, 0), k_.wall, 10.0, true)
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

# ---------------------------------------------------------------- Stellar: white shells and gold round a floor of open space
static func shell(h, mid, wide):
 var k_ = h.look
 var foot = wide - 15.0
 var warm = Color(k_.line, 0.75)
 var none = Color(k_.line, 0.0)
 # The open floor is clear, and what lies under it is deep blue space.
 wash(h, mid, 100.0, wide * 0.6, PI, TAU, Color("1f5fa4"), Color("0f3364"))
 wash(h, mid, wide * 0.6, foot + 2.0, PI, TAU, Color("0f3364"), k_.pit)
 for b in [[PI * 1.17, 0.66, 0.24, Color("4f8fe0")], [PI * 1.29, 0.52, 0.2, Color("5fb4e8")], [PI * 1.36, 0.7, 0.18, Color("3f7fd8")], [PI * 1.7, 0.6, 0.24, Color("4f8fe0")], [PI * 1.84, 0.62, 0.2, Color("5fb4e8")]]:
  glow(h, mid + Vector2.from_angle(b[0]) * wide * b[1], 0.0, wide * b[2], 0.0, TAU, Color(b[3], 0.34), Color(b[3], 0.0), 40)
 dust(h, mid, 128.0, wide - 24.0, 190, Color("eef4ff"))
 # Smooth white tiers, rounded over like shells, with a strip of warm light under each desk.
 for side in 2:
  var rows = h.rings[side].size()
  var a0 = h.ends(side)[0]
  var a1 = h.ends(side)[1]
  for j in rows:
   var ring = h.rings[side][j]
   var r0 = ring[0] - ring[1] - 13.0
   var r1 = ring[0] + ring[1] + 13.0
   var c = k_.low.lerp(k_.high, float(rows - j) / rows)
   glow(h, mid, r0 - 16.0, r0, a0, a1, Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.42))
   glow(h, mid, r0 - 12.0, r0, a0, a1, none, warm)
   wash(h, mid, r0, lerpf(r0, r1, 0.55), a0, a1, c.darkened(0.12), c)
   wash(h, mid, lerpf(r0, r1, 0.55), r1, a0, a1, c, c.darkened(0.16))
   wash(h, mid, r0, r0 + 7.0, a0, a1, k_.desk.darkened(0.1), k_.edge)
   wash(h, mid, r0 + 7.0, r0 + 14.0, a0, a1, k_.edge, k_.desk.darkened(0.14))
   h.draw_arc(mid, r0, a0, a1, 120, k_.line, 3.6, true)
   h.draw_arc(mid, r1 - 2.0, a0, a1, 120, k_.line, 2.6, true)
 # A plain white wall, round in section, with the same light along its foot.
 glow(h, mid, foot - 12.0, foot, PI, TAU, none, Color(k_.line, 0.6), 90)
 wash(h, mid, foot, foot + 8.0, PI, TAU, k_.wall.darkened(0.08), k_.edge, 120)
 wash(h, mid, foot + 8.0, wide - 1.0, PI, TAU, k_.edge, k_.wall.darkened(0.2), 120)
 h.draw_arc(mid, foot, PI, TAU, 180, k_.line, 3.6, true)
 h.draw_arc(mid, wide - 1.0, PI, TAU, 180, k_.line, 3.0, true)
 h.draw_line(mid - Vector2(wide - 1.0, -2), mid + Vector2(wide - 1.0, 2), k_.dark, 7.0, true)
 h.draw_line(mid - Vector2(wide - 1.0, 0), mid + Vector2(wide - 1.0, 0), k_.edge, 4.0, true)
 # One white walk to the middle, brightest along its centre.
 wash(h, mid, 100.0, foot, PI * 1.5 - 0.07, PI * 1.5 + 0.07, k_.edge, k_.stairs, 10)
 for x in [-1, 1]:
  var u = Vector2.from_angle(PI * 1.5 + 0.07 * x)
  h.draw_line(mid + u * 112.0, mid + u * foot, k_.line, 4.0, true)
  h.draw_polygon(PackedVector2Array([mid + Vector2(0, -110), mid + Vector2(0, -foot), mid + Vector2(16.0 * x, -foot), mid + Vector2(16.0 * x, -110)]), PackedColorArray([Color(1, 1, 1, 0.95), Color("cfe2ff", 0.9), Color("cfe2ff", 0.0), Color(1, 1, 1, 0.0)]))
 # The dais: three round white steps, light under each, and a bright middle.
 glow(h, mid, 112.0, 126.0, 0.0, TAU, Color(k_.line, 0.24), none, 90)
 for j in 3:
  var r = 118.0 - j * 9.0
  wash(h, mid, r - 9.0, r, 0.0, TAU, k_.edge, [k_.low, k_.stairs, k_.high][j], 100)
  h.draw_arc(mid, r - 1.0, 0, TAU, 120, k_.line, 4.0, true)
  if j: glow(h, mid, r, r + 5.0, 0.0, TAU, Color(k_.line, 0.7), none, 90)
 wash(h, mid, 0.1, 91.0, 0.0, TAU, Color.WHITE, k_.dais, 90)
 h.draw_arc(mid, 91, 0, TAU, 120, k_.line, 3.0, true)
 glow(h, mid, 0.0, 74.0, 0.0, TAU, Color("ffe9b8", 0.95), Color("ffe9b8", 0.0), 60)

# ---------------------------------------------------------------- Galactic: black space and purple light
## A band of stars and lit dust that crosses the floor from low on the left to high on the right, thick in the middle and thin at its ends.
static func stream(h, mid, wide):
 var along = func(t): return mid + Vector2(lerpf(-0.8, 0.62, t), -(0.17 + 0.4 * t + 0.14 * sin(t * PI))) * wide
 for j in 22:
  var t = (j + 0.5) / 22.0
  var body = sin(t * PI)
  var at = along.call(t) + Vector2(sin(j * 5.3), cos(j * 3.1)) * wide * 0.03
  glow(h, at, 0.0, wide * (0.09 + 0.13 * body), 0.0, TAU, Color(Color("7434c8").lerp(Color("b04fd0"), 0.5 + 0.5 * sin(j * 2.3)), 0.2), Color("7434c8", 0.0), 36)
  glow(h, at, 0.0, wide * (0.03 + 0.055 * body), 0.0, TAU, Color("e6c4ff", 0.2), Color("e6c4ff", 0.0), 30)
 for j in 620:
  var t = fposmod(j * 0.61803, 1.0)
  var off = Vector2(fposmod(j * 0.75488, 1.0) + fposmod(j * 0.56984, 1.0) - 1.0, fposmod(j * 0.32471, 1.0) + fposmod(j * 0.81917, 1.0) - 1.0)
  var q = along.call(t) + off * wide * (0.06 + 0.1 * sin(t * PI))
  h.draw_circle(q, 0.6 + 0.9 * pow(fposmod(j * 0.41421, 1.0), 5.0), Color("f0e2ff", 0.25 + 0.6 * fposmod(j * 0.23607, 1.0)), true, -1.0, true)

static func afloat(h, mid, wide):
 var k_ = h.look
 # No wall. The dusk thins out until nothing is left of it.
 for j in 24: h.half(mid, wide - 1.0 - j * 1.2, Color(k_.pit, 0.095))
 # Violet light stands over the middle and dies away toward the rim, and the floor under it is deep space with a dust of stars.
 wash(h, mid, 90.0, wide * 0.55, PI, TAU, Color("451c82"), Color("150a28"))
 wash(h, mid, wide * 0.55, wide - 14.0, PI, TAU, Color("150a28"), k_.pit)
 dust(h, mid, 128.0, wide - 24.0, 260, Color("dccbff"))
 stream(h, mid, wide)
 # Dark tiers that rest on nothing, purple where the light reaches them.
 for side in 2:
  var rows = h.rings[side].size()
  var a0 = h.ends(side)[0]
  var a1 = h.ends(side)[1]
  for j in rows:
   var ring = h.rings[side][j]
   var r0 = ring[0] - ring[1] - 13.0
   var r1 = ring[0] + ring[1] + 13.0
   var c = k_.low.lerp(k_.high, float(rows - j) / rows)
   glow(h, mid, r0 - 18.0, r0, a0, a1, Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.55))
   wash(h, mid, r0, r1, a0, a1, c.lightened(0.08), c.darkened(0.45))
   glow(h, mid, r0, r0 + 16.0, a0, a1, Color(k_.edge, 0.55), Color(k_.edge, 0.0))
   h.draw_arc(mid, r0, a0, a1, 120, k_.edge, 2.4, true)
 # Steps of soft light that hang over the stars, wider as they climb.
 var y = 138.0
 while y < wide - 20.0:
  h.draw_set_transform(mid + Vector2(0, -y), 0.0, Vector2(1.0, 0.4))
  var r = 15.0 + (y - 138.0) * 0.025
  glow(h, Vector2.ZERO, 0.0, r * 1.5, 0.0, TAU, Color(k_.line, 0.5), Color(k_.line, 0.0), 36)
  h.draw_circle(Vector2.ZERO, r, Color("8a5ad8").lerp(Color("4a2a86"), clampf((y - 138.0) / wide, 0.0, 1.0)), true, -1.0, true)
  h.draw_set_transform(Vector2.ZERO)
  y += 24.0
 # The line of the floor fades as it leaves the middle.
 for side in [-1, 1]:
  h.draw_polygon(PackedVector2Array([mid + Vector2(side * 120.0, -1.2), mid + Vector2(side * (wide - 10.0), -1.2), mid + Vector2(side * (wide - 10.0), 1.2), mid + Vector2(side * 120.0, 1.2)]), PackedColorArray([Color(k_.edge, 0.9), Color(k_.edge, 0.0), Color(k_.edge, 0.0), Color(k_.edge, 0.9)]))
 # The dais: a dark round floor in a halo of violet, with the same stars under it.
 glow(h, mid, 116.0, 140.0, 0.0, TAU, Color(k_.edge, 0.4), Color(k_.edge, 0.0), 90)
 h.draw_circle(mid, 119, k_.dais, true, -1.0, true)
 glow(h, mid, 0.0, 119.0, 0.0, TAU, Color("6a30c0", 0.5), Color("6a30c0", 0.04), 80)
 h.draw_arc(mid, 119, 0, TAU, 120, k_.edge, 2.2, true)
 for j in 90:
  var q = Vector2.from_angle(j * 2.39996) * 113.0 * sqrt((j + 0.5) / 90.0) + Vector2(sin(j * 7.1), cos(j * 4.3)) * 3.0
  h.draw_circle(mid + q, [0.8, 1.2, 0.7, 1.5][j % 4], Color("e6d6ff", [0.4, 0.6, 0.3, 0.75][j % 4]), true, -1.0, true)

## Seats are round as in every hall. Only the frame round them tells the ages apart.
static func frame(h, pt, rim, known):
 var k_ = h.look
 match k_.kind:
  "star":
   h.draw_circle(pt, rim, k_.chair, true, -1.0, true)
   h.draw_arc(pt, rim, 0, TAU, 60, k_.chair.lightened(0.22) if known else k_.chair.lightened(0.1), 1.5, true)
  "spiral":
   h.draw_circle(pt, rim, k_.chair, true, -1.0, true)
   h.draw_arc(pt, rim + 1.0, 0, TAU, 60, k_.line if known else k_.line.darkened(0.4), 2.4, true)
  "web":
   h.draw_circle(pt, rim + 1.0, k_.pit, true, -1.0, true)
   h.draw_arc(pt, rim + 1.5, 0, TAU, 60, k_.edge if known else Color(k_.chair, 0.9), 1.8, true)
