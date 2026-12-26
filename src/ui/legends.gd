extends RefCounted
## Great people, in one long row. What they make is kept in the museum.

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var d = app.frame("Great People", 1060, 690)
 ui.btn(d, "People", 34, 84, 96, 34, func(): pass, 3, "", 15)
 ui.btn(d, "Museum", 134, 84, 96, 34, app.open.bind("Museum"), 0, "Every great work, relic and artifact you hold", 15)
 ui.btn(d, "Past", 234, 84, 96, 34, app.open.bind("Past"), 0, "What each age left behind, and where to dig", 15)
 if app.news("Museum"): ui.alert(d, 228, 86)
 people(app, d)

const Troupe = preload("res://src/cast.gd")
const Living = preload("res://src/living.gd")
const Figures = preload("res://src/ui/realms.gd")
static func portrait(k):
 var own = Troupe.portrait(Troupe.of_person(k))
 if own: return own
 var path = "res://art/people/%s.webp" % k.to_snake_case().validate_filename().replace(" ", "_")
 return path if ResourceLoader.exists(path) else ""

static func years(sim, k):
 var y = sim.BORN[k]
 if y < 1300: return "c. %d %s" % [absi(y), "BCE" if y < 0 else "CE"]
 return "born %d" % y

const CARD = 236
const FILTERS = ["All", "Within reach", "Waiting", "Yours", "Prophet", "Artist"]
const FILTER_AT = [586, 636, 742, 830, 892, 966, 1032]
## One long row, from the first of them to the last. Each asks for three deeds, and none comes before their time.
static func people(app, d):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var claims = p.get("claims", [])
 var keys = sim.PEOPLE.keys()
 var steps = {}
 for k in keys: steps[k] = sim.Greats.peek(p, "deeds", k).count(true)
 keys.sort_custom(func(a, b): return sim.BORN[a] < sim.BORN[b])
 match app.legend_filter:
  1: keys = keys.filter(func(k): return not sim.legends.has(k) and sim.Greats.age(k) <= p.age + 1)
  2: keys = claims.duplicate()
  3: keys = keys.filter(func(k): return k in p.people)
  4, 5: keys = keys.filter(func(k): return sim.PEOPLE[k][0] == FILTERS[app.legend_filter])
 if app.legend_filter == 1: keys.sort_custom(func(a, b): return steps[a] > steps[b] or (steps[a] == steps[b] and sim.Greats.age(a) < sim.Greats.age(b)))
 for j in FILTERS.size(): ui.btn(d, FILTERS[j] + ("  %d" % claims.size() if j == 2 and claims else ""), FILTER_AT[j], 84, FILTER_AT[j + 1] - FILTER_AT[j] - 4, 34, func(): app.legend_filter = j; app.rebuild(), 3 if app.legend_filter == j else 0, "", 11)
 # Whoever waits for an answer stands first.
 keys = keys.filter(func(k): return k in claims) + keys.filter(func(k): return k not in claims)
 var a = ui.strip(d, 34, 132, 992, 536, maxi(1, keys.size()) * CARD - 12)
 if not keys: ui.txt(a, "Nobody here yet", 0, 200, 980, 40, 20, ui.MUTED, true, 1)
 var first = -1
 for j in keys.size():
  var k = keys[j]
  var item = sim.PEOPLE[k]
  var mine = k in p.people
  var asks = k in claims
  var owner = sim.legends.get(k, -1)
  if mine and first < 0: first = j
  var b = ui.panel(a, j * CARD, 0, CARD - 12, 514, ui.BLUE if mine or asks else ui.INK, ui.GOLD if mine or asks else ui.LINE, 3, false)
  b.mouse_filter = Control.MOUSE_FILTER_PASS
  var pic = ui.put(b, Living.new(), 7, 7, CARD - 26, CARD - 26)
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
  if portrait(k): pic.texture = load(portrait(k))
  if Living.has(Troupe.of_person(k)): pic.begin(Troupe.of_person(k), 0 if app.calm else int(app.g.visuals.cards), a.get_parent())
  elif not portrait(k): ui.icon(b, sim.Emblems.of(sim.Treasures.kind(sim.Treasures.works_of(k)[0]) + " work") if sim.Treasures.works_of(k) else "Legends", 47, 47, 130, ui.GOLD)
  if owner >= 0 and not mine and not asks: pic.modulate = Color(0.5, 0.55, 0.6)
  ui.txt(b, k, 6, 218, CARD - 24, 28, 16 if k.length() < 19 else 14, ui.PALE if owner < 0 or mine or asks else ui.MUTED, true, 1)
  ui.txt(b, "%s   ·   %s" % [item[0] + (", " + sim.Heavens.KIN[k] if sim.Heavens.KIN.has(k) else ""), years(sim, k)], 6, 244, CARD - 24, 22, 13, ui.SEA, false, 1)
  ui.rule(b, 14, 270, CARD - 40)
  var early = sim.Greats.age(k) > p.age
  ui.txt(b, "From the %s Age" % sim.AGES[sim.Greats.age(k)], 6, 274, CARD - 24, 22, 13, ui.MUTED if not early else Color("ecac78"), false, 1)
  var got = sim.Greats.peek(p, "deeds", k)
  var codes = sim.Greats.codes(sim, k)
  for s in 3:
   var done = got[s] or mine or asks
   ui.txt(b, "✓" if done else str(s + 1), 10, 300 + s * 34, 18, 32, 14, ui.SEA if done else ui.GOLD)
   ui.txt(b, sim.Greats.words(codes[s]), 28, 300 + s * 34, CARD - 50, 32, 13, ui.SEA if done else ui.TEXT, false, 0, true)
  var made = sim.Treasures.works_of(k)
  ui.txt(b, ("Creates " + ", ".join(made)) if made and item[0] == "Artist" else item[2], 10, 404, CARD - 32, 52, 13, ui.MUTED, false, 1, true)
  if asks:
   var gold = sim.Greats.gift(p) if sim.has("Currency") else 0
   ui.btn(b, "Claim", 12, 462, 98, 40, app.welcome_person.bind(k), 1, k + " joins your people")
   ui.btn(b, "Pass" + (" +%d" % gold if gold else ""), 114, 462, 98, 40, app.pass_person.bind(k), 0, "Let them go. Any other people may earn them" + ("  ·  +%d gold" % gold if gold else ""), 15)
  elif mine and not sim.troops(sim.active).any(func(u): return u.get("person", "") == k): ui.btn(b, "Use", 14, 462, CARD - 40, 40, app.use_person.bind(k), 1)
  else: ui.txt(b, "On the map" if mine else (sim.label(owner) if owner >= 0 else ("Passed on" if k in p.get("passed", []) else ("You have had 3 prophets" if sim.Faiths.sated(sim, p, k) else "Unclaimed"))), 12, 466, CARD - 36, 30, 15, ui.SEA if mine else ui.MUTED, false, 1)
 if first > 1 and app.legend_filter == 0 and not claims: a.get_parent().set_deferred("scroll_horizontal", first * CARD - CARD)

## The moment one of them joins: their own scene across the whole screen, their name and a line of theirs.
static func arrive(app):
 var ui = app.ui
 var sim = app.sim
 var k = app.visiting
 var kin = sim.Heavens.KIN.get(k, "")
 var key = Troupe.of_person(k)
 var d = ui.panel(app.hud, 0, 0, 1440, 810, Color.BLACK, Color(0, 0, 0, 0), 0)
 app.cover_world(d)
 if key: app.stage_view(d, 1440, 810, key)
 else:
  # Nobody has built a stage for the other species yet, so they stand before a plain backdrop.
  ui.put(d, ColorRect.new(), 0, 0, 1440, 810).color = Color("16202e")
  Figures.portrait(ui, d, 60, 70, 760, 670, sim.Aliens.figure(sim.Heavens.look(k)))
 var shade = ui.put(d, TextureRect.new(), 560, 0, 880, 810)
 shade.texture = GradientTexture2D.new()
 shade.texture.gradient = Gradient.new()
 shade.texture.gradient.colors = PackedColorArray([Color(0.01, 0.03, 0.04, 0.0), Color(0.01, 0.03, 0.04, 0.82)])
 shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
 for y in [-6, 740]:
  var bar = ui.put(d, ColorRect.new(), -6, y, 1452, 76)
  bar.color = Color.BLACK
  bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var a = ui.put(d, Control.new(), 850, 500, 530, 220)
 a.mouse_filter = Control.MOUSE_FILTER_IGNORE
 ui.txt(a, "%s   ·   %s" % [sim.PEOPLE[k][0] + (", " + kin if kin else ""), years(sim, k)], 0, 0, 530, 26, 16, ui.GOLD)
 ui.txt(a, k, 0, 28, 530, 60, 46 if k.length() < 16 else (36 if k.length() < 21 else 30), ui.TEXT, true)
 ui.rule(a, 0, 98, 530)
 ui.txt(a, "“" + app.Stages.line(key, "greet") + "”" if key else sim.Heavens.SAID.get(k, ""), 0, 112, 530, 90, 22, ui.PALE, true, 0, true)
 ui.btn(d, "Continue", 1220, 752, 160, 44, back.bind(app), 1, k + " has joined your people")
 if not app.calm:
  a.modulate.a = 0.0
  var tw = a.create_tween()
  tw.tween_interval(1.4)
  tw.tween_property(a, "modulate:a", 1.0, 1.1)

static func back(app): app.open("Legends")

const SIZE = 74
static func tile(app, parent, w, x, y, action, tip, chosen = false):
 var ui = app.ui
 var b = ui.btn(parent, "", x, y, SIZE, SIZE, action, 3 if chosen else 0, tip)
 if w:
  var glow = ui.put(b, ColorRect.new(), 3, 3, SIZE - 6, SIZE - 6)
  glow.color = preload("res://src/pedestal.gd").hue(app.sim.Treasures.kind(w)).lerp(Color(0.34, 0.34, 0.36), 0.6)
  glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
  var pic = ui.put(b, TextureRect.new(), 6, 6, SIZE - 12, SIZE - 12)
  pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
  pic.texture = load(app.sim.Treasures.shown(w))
 return b
