extends RefCounted
## Great people, in one long row. What they make is kept in the museum.

static func show(app):
 var ui = app.ui
 var sim = app.sim
 var d = app.frame("Great People", 1060, 690)
 ui.btn(d, "People", 34, 84, 96, 34, func(): pass, 3, "", 15)
 ui.btn(d, "Museum", 134, 84, 96, 34, app.open.bind("Museum"), 0, "Every great work, relic and artifact you hold", 15)
 if app.news("Museum"): ui.alert(d, 228, 86)
 people(app, d)

const Troupe = preload("res://src/cast.gd")
const Living = preload("res://src/living.gd")
static func portrait(k):
 var own = Troupe.portrait(Troupe.of_person(k))
 if own: return own
 var path = "res://art/people/%s.webp" % k.to_snake_case().validate_filename().replace(" ", "_")
 return path if ResourceLoader.exists(path) else ""

static func years(sim, k):
 var y = sim.BORN[k]
 if y < 1300: return "c. %d %s" % [absi(y), "BCE" if y < 0 else "CE"]
 return "born %d" % y

## Choose the great person or the relic to follow.
static func seek(app, group, k):
 var why = app.sim.Greats.choose(app.sim, app.sim.p, group, k)
 app.toast(why if why else "Your quest   ·   " + k)
 if not why: app.sfx("discover")
 app.rebuild()

## A quest is an offer, not a duty.
static func leave(app, group):
 var k = app.sim.Greats.drop(app.sim, app.sim.p, group)
 if k: app.toast("Quest cancelled   ·   " + k)
 app.sfx("tap")
 app.rebuild()

const CARD = 236
## The row can be sorted so that one kind of great person comes first.
const SORTS = ["Any type", "Prophet", "Artist", "Scientist", "Engineer", "Merchant", "General", "Admiral", "Writer", "Musician", "Explorer"]
## One row of the great people of this era. Those who wait for an answer stand first, and those already claimed by anyone stand last.
static func people(app, d):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var claims = p.get("claims", [])
 var keys = sim.PEOPLE.keys().filter(func(k): return sim.Greats.of_time(sim, p, k))
 for k in claims + p.people: if sim.PEOPLE.has(k) and k not in keys: keys.append(k)
 var open = keys.filter(func(k): return not sim.legends.has(k)).size()
 var kinds = SORTS.filter(func(t): return t == "Any type" or sim.PEOPLE.values().any(func(r): return r[0] == t))
 for r in sim.PEOPLE.values(): if r[0] not in kinds: kinds.append(r[0])
 app.legend_filter = clampi(app.legend_filter, 0, kinds.size() - 1)
 var pick = kinds[app.legend_filter]
 ui.txt(d, "Sort", 836, 84, 50, 34, 14, ui.MUTED, false, 2)
 ui.choose(d, 892, 84, 134, 34, kinds, app.legend_filter, func(i): app.legend_filter = i; app.rebuild(), "Bring one type of great person to the front")
 var now = sim.Greats.quest(p, "deeds")
 var band = func(k): return 0 if k in claims else (1 if k == now else (4 if sim.legends.has(k) or k in p.people else (3 if sim.Greats.refuse(sim, p, "deeds", k) else 2)))
 keys.sort_custom(func(x, y):
  var bx = band.call(x)
  var by = band.call(y)
  if bx != by: return bx < by
  if pick != "Any type":
   var tx = int(sim.PEOPLE[x][0] != pick)
   var ty = int(sim.PEOPLE[y][0] != pick)
   if tx != ty: return tx < ty
  return sim.BORN[x] < sim.BORN[y])
 var a = ui.strip(d, 34, 132, 992, 536, maxi(1, keys.size()) * CARD - 12)
 var era = sim.era_of(p.age)
 ui.txt(d, "%s Era   ·   %s" % [sim.ERAS[era][0], "your quest: " + now if now else "seek one if you like"], 244, 84, 586, 34, 15, ui.GOLD)
 if not keys: ui.txt(a, "Great people come with the %s Age" % sim.AGES[sim.ERAS[1][1]] if era == 0 else "Nobody here yet", 0, 200, 980, 40, 20, ui.MUTED, true, 1)
 var first = -1
 for j in keys.size():
  var k = keys[j]
  var item = sim.PEOPLE[k]
  var mine = k in p.people
  var asks = k in claims
  var owner = sim.legends.get(k, -1)
  if mine and first < 0: first = j
  var b = ui.panel(a, j * CARD, 0, CARD - 12, 514, ui.BLUE if mine or asks or k == now else ui.INK, ui.GOLD if mine or asks or k == now else ui.LINE, 3, false)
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
  ui.txt(b, "From the %s Age" % sim.AGES[sim.Greats.age(k)], 6, 274, CARD - 24, 22, 13, ui.MUTED, false, 1)
  var got = sim.Greats.peek(p, "deeds", k)
  var codes = sim.Greats.plan(sim, p, "deeds", k)
  var why = sim.Greats.refuse(sim, p, "deeds", k)
  for s in 3:
   var done = got[s] or mine or asks
   ui.txt(b, "✓" if done else str(s + 1), 10, 300 + s * 34, 18, 32, 14, ui.SEA if done else ui.GOLD)
   var far = sim.Greats.count(sim, p, "deeds", codes[s]) if k == now and s == got.find(false) else []
   ui.txt(b, sim.Greats.words(codes[s]) + ("   ·   %d of %d" % far if far else ""), 28, 300 + s * 34, CARD - 50, 32, 13, ui.SEA if done else (ui.TEXT if k != now or s == got.find(false) else ui.MUTED), false, 0, true)
  var made = sim.Treasures.works_of(k)
  ui.txt(b, ("Creates " + ", ".join(made)) if made and item[0] == "Artist" else item[2], 10, 404, CARD - 32, 52, 13, ui.MUTED, false, 1, true)
  if asks:
   var gold = sim.Greats.gift(p) if sim.has("Currency") else 0
   ui.btn(b, "Claim", 12, 462, 98, 40, app.welcome_person.bind(k), 1, k + " joins your people")
   ui.btn(b, "Pass" + (" +%d" % gold if gold else ""), 114, 462, 98, 40, app.pass_person.bind(k), 0, "Let them go. Any other people may earn them" + ("  ·  +%d gold" % gold if gold else ""), 15)
  elif mine and not sim.troops(sim.active).any(func(u): return u.get("person", "") == k): ui.btn(b, "Use", 14, 462, CARD - 40, 40, app.use_person.bind(k), 1)
  elif k == now:
   ui.txt(b, "Your quest", 12, 466, 88, 32, 15, ui.GOLD, true)
   ui.btn(b, "Cancel", 114, 462, 98, 40, leave.bind(app, "deeds"), 5, "Give up this quest. Steps already done are kept if you take it up again", 15)
  elif not mine and not why: ui.btn(b, "Seek", 14, 462, CARD - 40, 40, seek.bind(app, "deeds", k), 1 if not now else 0, "Follow this quest" + (" instead of " + now if now else ""))
  else: ui.txt(b, "On the map" if mine else (sim.label(owner) if owner >= 0 else why), 12, 466, CARD - 36, 30, 15 if why.length() < 26 else 13, ui.SEA if mine else ui.MUTED, false, 1, true)

## The moment one of them joins: their own scene across the whole screen, their name and a line of theirs.
static func arrive(app):
 var ui = app.ui
 var sim = app.sim
 var k = app.visiting
 var kin = sim.Heavens.KIN.get(k, "")
 var key = Troupe.of_person(k)
 var d = ui.panel(app.hud, 0, 0, 1440, 810, Color.BLACK, Color(0, 0, 0, 0), 0)
 app.cover_world(d)
 if kin: key = app.Xeno.cast(k, sim.Heavens.look(k), sim.Heavens.lines(k), {}, true)
 app.stage_view(d, 1440, 810, key)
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
 ui.txt(a, "“" + app.Stages.line(key, "greet") + "”", 0, 112, 530, 90, 22, ui.PALE, true, 0, true)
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
