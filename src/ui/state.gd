extends RefCounted
## Government, culture and the paths to victory. Each splits its panel: choices to one side, the detail to the other.

static func card(app, parent, x, y, w, h, sign, title, text, state, action, foot = 4):
 # States: 0 open, 1 chosen, 2 locked, 3 empty slot.
 var ui = app.ui
 var b = ui.btn(parent, "", x, y, w, h, action, 3 if state == 1 else 0, "")
 if state in [1, 3]: b.modulate = Color.WHITE
 if state == 1: b.add_theme_stylebox_override("disabled", ui.box(Color("2f918ad0"), ui.SEA, 5))
 elif state == 3: b.add_theme_stylebox_override("disabled", ui.box(Color("12444a90"), Color(ui.LINE, 0.55), 5))
 elif state == 2: b.modulate = Color(0.85, 0.9, 0.9, 0.7)
 # A long text takes the room of a big picture.
 var wordy = sign != "" and ui.BODY.get_multiline_string_size(text, 1, w - 14, 12).y > h - 94 - foot
 var px = 30 if wordy else (38 if h < 160 else 46)
 if sign: ui.icon(b, sign, (w - px) / 2.0, 7 if wordy or h < 160 else 16, px, ui.GOLD if state == 1 else (ui.MUTED if state in [2, 3] else ui.PALE))
 var top = (38 if wordy else (50 if h < 160 else 70)) if sign else 12
 ui.fit(ui.txt(b, title, 4, top, w - 8, 24, 15, ui.PALE if state < 2 else ui.MUTED, true, 1), w - 14)
 # The words shrink a little, then break off, before they run into what stands below them.
 var room = h - top - 24 - foot
 var size = 12
 while size > 9 and ui.BODY.get_multiline_string_size(text, 1, w - 14, size).y > room: size -= 1
 var words = ui.txt(b, text, 7, top + 24, w - 14, room, size, ui.TEXT if state < 2 else ui.MUTED, false, 1, true)
 # No air between the lines: the room above was measured without any, and the last words would be cut off.
 words.add_theme_constant_override("line_spacing", 0)
 words.max_lines_visible = maxi(1, int(room / ui.BODY.get_height(size)))
 words.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD_ELLIPSIS
 if b.tooltip_text == "": b.tooltip_text = "%s\n%s" % [title, text]
 return b

# ---- government

static func government(app):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var d = app.frame("Government", 1300, 740)
 app.gov_tabs(d)
 var free = sim.gov_is_free("")
 ui.block(d, 650, 84, 1, 640, Color(ui.LINE, 0.7))
 # Right, above: the slots of this government. Below: the deck to fill them from.
 var slots = sim.policy_slots(p)
 var window = sim.policy_window()
 ui.txt(d, "POLICY SLOTS   ·   %d OF %d IN USE" % [p.policies.size(), slots], 668, 82, 400, 26, 14, ui.GOLD)
 if p.gov and not window: ui.btn(d, "Rewrite early", 1112, 82, 160, 28, app.early_policies, 5, "Opens every slot for this turn. Costs %s4 loyalty and strains the country for 4 turns." % ("%d gold and " % sim.policy_price() if sim.has("Currency") else ""), 14)
 else: ui.txt(d, "Free to change this turn" if p.gov else "Choose a government first", 1038, 82, 234, 26, 14, ui.SEA if p.gov else ui.MUTED, false, 2)
 var many = maxi(slots, 5)
 var wide = minf(113.0, (606.0 - (many - 1) * 8.0) / many)
 for j in many:
  var k = p.policies[j] if j < p.policies.size() else ""
  var x = 668 + j * (wide + 8)
  if k:
   var held = card(app, d, x, 114, wide, 166, sim.Emblems.of(k), k, sim.Gifts.plus(sim.POLICIES[k][1], "POLICIES", k), 1, app.set_policy.bind(k) if window else Callable())
   held.tooltip_text = "Click to take this policy back" if window else "Policies can be changed again when the window opens"
  else:
   var e = card(app, d, x, 114, wide, 166, "" if j < slots else "Lock", "Empty slot" if j < slots else "Locked", "Drop a policy here" if j < slots else "More with other governments", 3, Callable())
   if j < slots and window: ui.welcome(e, func(what): return what is Array and what[0] == "policy", func(what): app.set_policy(what[1]))
 ui.rule(d, 668, 292, 606)
 ui.txt(d, "AVAILABLE POLICIES   ·   DRAG INTO A SLOT, OR CLICK", 668, 298, 600, 26, 14, ui.GOLD)
 var keys = sim.POLICIES.keys().filter(func(k): return k not in p.policies and not sim.policy_past(k))
 var open = keys.filter(func(k): return sim.has(sim.POLICIES[k][0]))
 keys = open + keys.filter(func(k): return k not in open)
 var a = ui.scroll(d, 668, 328, 610, 396, ceili(keys.size() / 4.0) * 176)
 app.keep_scroll(a)
 for j in keys.size():
  var k = keys[j]
  var known = k in open
  var can = known and p.gov and window and p.policies.size() - sim.policy_foes(k).filter(func(q): return q in p.policies).size() < slots
  var b = card(app, a, j % 4 * 149, int(j / 4) * 176, 143, 170, sim.Emblems.of(k), k, sim.Gifts.plus(sim.POLICIES[k][1], "POLICIES", k) if known else sim.POLICIES[k][0], 0 if known else 2, app.set_policy.bind(k) if can else Callable())
  if can:
   ui.carry(b, ["policy", k], k)
   var foes = sim.policy_foes(k).filter(func(q): return q in p.policies)
   if foes: b.tooltip_text = "Takes the place of %s" % " and ".join(foes)
  elif known: b.tooltip_text = "Every slot is full" if window and p.gov else "Policies are settled for now"
 # Left: who rules, and every other way to.
 ui.txt(d, "GOVERNMENT", 28, 82, 120, 26, 14, ui.GOLD)
 ui.txt(d, sim.Creeds.text(sim.root(p.civ)), 150, 78, 482, 34, 12, ui.PALE, false, 2, true)
 var seat = ui.panel(d, 28, 114, 604, 122, ui.BLUE, ui.SEA if p.gov else ui.LINE, 5, false)
 if p.gov:
  ui.icon(seat, sim.Emblems.of(p.gov), 18, 26, 66, ui.GOLD)
  ui.txt(seat, p.gov, 102, 8, 490, 36, 25, ui.PALE, true)
  ui.txt(seat, "%s per settlement%s   ·   %s\n%s" % [sim.GOVS[p.gov][2], ", on every world" if sim.Heavens.away(sim, p) else "", app.slots_text(p.gov), sim.Gifts.words("GOVS", p.gov)], 102, 40, 490, 50, 12, ui.TEXT, false, 0, true)
  if sim.turmoil(p): ui.txt(seat, "Turmoil for %d turns" % (p.turmoil - sim.turn), 102, 90, 300, 22, 14, Color("ff9783"))
  if sim.towns(p.id).size() > 1: ui.btn(seat, "Choose a capital", 420, 86, 172, 28, app.pick_seat.bind("capital"), 1 if sim.capital_free() else 0, sim.capital_terms(), 14)
  if app.capital_waits(): ui.alert(seat, 578, 78)
 else: ui.txt(seat, "Choose your first government", 10, 40, 584, 40, 23, ui.PALE, true, 1)
 var note = "Settled until turn %d. Changing sooner costs %s25 loyalty and two harvests, then 8 turns of turmoil." % [p.get("lock", 0), "%d gold, " % sim.gov_price() if sim.has("Currency") else ""]
 var fresh = app.new_govs()
 if fresh:
  ui.txt(d, "A change of government is free now", 28, 242, 400, 38, 13, ui.SEA)
  ui.btn(d, "Keep " + p.gov, 432, 245, 200, 30, app.keep_government, 0, "Lets the new governments pass until the next change", 14)
 else: ui.txt(d, note if p.gov and not free else "A change of government is free now", 28, 242, 604, 38, 13, ui.MUTED, false, 1, true)
 # Three ways to rule side by side, and an era to each row.
 var govs = sim.GOVS.keys()
 var kinds = sim.RULE.keys()
 for j in 3:
  ui.txt(d, sim.RULE[kinds[j]][0].to_upper(), 92 + j * 181, 280, 176, 18, 12, ui.GOLD, false, 1)
  ui.txt(d, sim.RULE[kinds[j]][1], 92 + j * 181, 295, 176, 16, 11, ui.MUTED, false, 1)
 for e in sim.ERAS.size():
  var y = 316 + e * 82
  if e % 2 == 0: ui.block(d, 28, y - 3, 604, 82, Color(1, 1, 1, 0.035))
  ui.txt(d, sim.ERAS[e][0], 28, y + 26, 66, 24, 12, ui.GOLD if sim.era_of(p.age) == e else ui.MUTED, true)
 for k in govs:
  var row = sim.GOVS[k]
  var known = sim.has(row[0])
  var b = ui.btn(d, "", 92 + kinds.find(row[4]) * 181, 316 + row[5] * 82, 176, 76, app.set_gov.bind(k) if known and p.gov != k and not sim.gov_past(k) else Callable(), 3 if p.gov == k else (0 if sim.gov_is_free(k) else 5))
  if p.gov == k: b.modulate = Color.WHITE
  if p.gov == k: b.add_theme_stylebox_override("disabled", ui.box(Color("2f918ad0"), ui.SEA, 4))
  var past = p.gov != k and sim.gov_past(k)
  if not known: b.modulate.a = 0.7
  b.tooltip_text = "%s\n%s per settlement   ·   %s\n%s" % [k, row[2], app.slots_text(k), sim.Gifts.words("GOVS", k)]
  if past:
   b.modulate = Color(0.6, 0.62, 0.62, 0.55)
   b.tooltip_text += "\nOutgrown since " + sim.gov_end(k)
  ui.icon(b, sim.Emblems.of(k), 8, 8, 28, ui.GOLD if p.gov == k else ui.PALE)
  ui.fit(ui.txt(b, k, 42, 8, 128, 28, 15, ui.PALE, true), 128)
  ui.fit(ui.txt(b, row[2], 10, 38, 158, 18, 12, ui.TEXT), 158)
  ui.fit(ui.txt(b, ("In office" if p.gov == k else ("Outgrown" if past else app.slots_text(k))) if known else row[0], 10, 55, 158, 17, 11, ui.SEA if p.gov == k else ui.MUTED), 158)
  if k in fresh:
   b.add_theme_stylebox_override("normal", ui.box(ui.ACTIVE, ui.GOLD, 4, 2))
   ui.txt(b, "NEW", 118, 57, 50, 16, 11, ui.GOLD, false, 2)

# ---- culture

static func culture(app):
 var ui = app.ui
 var sim = app.sim
 var d = app.frame("Culture", 1240 if app.culture_tab else 1400, 720)
 for j in 2: ui.btn(d, ["Traditions", "Tourism"][j], 28 + j * 168, 82, 160, 36, func(): app.culture_tab = j; app.rebuild(), 3 if app.culture_tab == j else 0, "", 16)
 ui.txt(d, "Influence   %+d a turn       ·       %+d%% against the average people" % [roundi(sim.influence(sim.p, true)), sim.influence_lead(sim.p)], 560 if app.culture_tab else 720, 82, 650, 36, 18, ui.GOLD, false, 2)
 if app.culture_tab == 0: traditions(app, d)
 else: tourism(app, d)

static func traditions(app, d):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var A = app.Arms.Archetypes
 var ages = sim.AGES.size()
 app.page = clampi(app.page, 0, ages - 1)
 ui.txt(d, "ONE TRADITION FOR EACH AGE", 28, 128, 600, 26, 14, ui.GOLD)
 var row = ui.strip(d, 28, 156, 1344, 220, ages * 128)
 if not app.has_meta("trad_scroll") or app.get_meta("trad_scroll") != p.age:
  app.set_meta("trad_scroll", p.age)
  row.get_parent().set_deferred("scroll_horizontal", maxi(0, (p.age - 7) * 128))
 for k in ages:
  var held = p.trad.get(k, "")
  var open = k <= p.age and sim.has("Language")
  var kind = sim.trad_kind(held) if held else ""
  var b = card(app, row, k * 128, 0, 120, 200, A.sign(kind) if kind else ("" if open else "Lock"), sim.TRAD_NAMES[kind][k] if kind else ("Empty slot" if open else "Locked"), "\n".join(sim.trad_words(kind, k).slice(0 if k == p.age else 1)) if kind else ("Drop a tradition here" if open else ""), 1 if kind else (0 if open and k == app.page else 3), app.to_page.bind(k), 26)
  ui.txt(b, sim.AGES[k], 2, 178, 116, 18, 11, ui.GOLD, false, 1)
  if kind: mark(ui, b, A, kind, 120, 200, true)
  if k == app.page: ui.block(b, 8, 197, 104, 2, ui.GOLD)
  if open and not held: ui.welcome(b, func(what): return what is Array and what[0] == "trad", func(what): app.page = k; app.adopt(what[1]))
 ui.rule(d, 28, 384, 1344)
 var held = p.trad.get(app.page, "")
 var open = app.page <= p.age and sim.has("Language") and not held
 ui.txt(d, "TRADITIONS OF THE %s AGE" % sim.AGES[app.page].to_upper(), 28, 392, 500, 26, 14, ui.GOLD)
 ui.txt(d, "Adopted for good" if held else ("Drag a card into a slot, or click it. Choices are permanent." if open else ("Learn Language first" if not sim.has("Language") else "This age has not come yet")), 520, 392, 852, 26, 14, ui.SEA if open else ui.MUTED, false, 2)
 var offer = sim.trad_options(p) if open else []
 var kinds = sim.TRAD_KINDS.keys()
 for j in kinds.size():
  var k = kinds[j]
  var mine = held and sim.trad_kind(held) == k
  var can = open and k in offer
  var b = card(app, d, 28 + j * 135, 426, 128, 278, A.sign(k), sim.TRAD_NAMES[k][app.page], "\n\n".join(sim.trad_words(k, app.page)), 1 if mine else (0 if can else 2), app.adopt.bind(k) if can else Callable(), 46)
  mark(ui, b, A, k, 128, 278, can or mine)
  ui.txt(b, k.to_upper(), 4, 234, 120, 20, 11, A.hue(k).lightened(0.35), false, 1)
  var n = sim.trad_count(p, k)
  if n: ui.txt(b, "%d held" % n, 4, 252, 120, 20, 12, ui.SEA, false, 1)
  if can: ui.carry(b, ["trad", k], sim.TRAD_NAMES[k][app.page])
  # Either of the two deeds is enough.
  var asks = sim.trad_needs(p)[k]
  b.tooltip_text = "%s\nIn this age\t%s\nFor good\t%s" % [sim.TRAD_NAMES[k][app.page], sim.trad_words(k, app.page)[0].trim_prefix("In this age: "), sim.trad_words(k, app.page)[1].trim_prefix("For good: ")]
  for i in asks.size(): b.tooltip_text += "\n%s\t%s %s (%d of %d)" % ["Either" if i == 0 else "Or", "✓" if asks[i][1] >= asks[i][2] else "✗", asks[i][0], mini(asks[i][1], asks[i][2]), asks[i][2]]

## A card's picture and top edge in the colour of its archetype.
static func mark(ui, b, A, k, w, _h, bright):
 var c = A.hue(k).lightened(0.12)
 for x in b.get_children(): if x is TextureRect: x.modulate = Color(c, 1.0 if bright else 0.7)
 ui.block(b, 6, 3, w - 12, 3, Color(c, 1.0 if bright else 0.55))

static func tourism(app, d):
 var ui = app.ui
 var sim = app.sim
 var p = sim.p
 var goal = sim.Life.DATA.influence_lead
 var made = sim.influence_lead(p)
 var pace = sim.influence(p, true)
 var ready = sim.has("Aviation")
 var rows = []
 var sum = 0
 for c in sim.towns(p.id):
  var v = sim.income(c)
  var w = c.built.filter(func(x): return x in sim.WONDERS).size()
  rows.append([c, 3 * c.works.size(), 2 * w, int(v[4] / 8.0), v[5], c.works.size(), w])
  sum += v[5]
 # Worlds, stars and galaxies where people live are settlements like any other.
 for k in sim.Heavens.places(sim, p) if sim.Heavens.away(sim, p) else []:
  var v = sim.Heavens.drawn(sim, p, k)
  rows.append([{"name": k, "place": k}, 3 * v[0], 2 * v[1], v[2], v[3], v[0], v[1]])
  sum += v[3]
 rows.sort_custom(func(a, b): return a[1] + a[2] + a[3] > b[1] + b[2] + b[3])
 var side = ui.panel(d, 28, 130, 380, 560, ui.BLUE, ui.LINE, 4, false)
 ui.txt(side, "%+d%%" % made, 10, 14, 360, 60, 46, ui.PALE, true, 1)
 ui.txt(side, "influence against the average people   ·   +%d%% wins" % goal, 10, 72, 360, 26, 14, ui.MUTED, false, 1)
 ui.meter(side, 24, 106, 332, minf(1.0, float(made) / goal), ui.GOLD)
 ui.txt(side, "%d influence each turn%s" % [roundi(pace), ", %d visitors" % sum if ready else ""], 10, 118, 360, 30, 17, ui.SEA if ready else ui.GOLD, false, 1)
 ui.txt(side, "It also takes the lead in %d%% of all settlements" % int(100 * sim.Life.DATA.cultural_share), 10, 146, 360, 24, 13, ui.MUTED, false, 1)
 ui.rule(side, 16, 180, 348)
 var y = 190
 for e in [["Painting", "Great works", "+3 visitors for each work, relic or artifact on show"], ["Wonder", "Wonders", "+2 visitors for each wonder"], ["Culture", "Influence", "+1 visitor for every 8 influence a city makes"], ["Gold", "Visitors pay", "Each brings 1 gold, and carries your culture to towns abroad"]]:
  ui.icon(side, sim.Emblems.of(e[0]) if e[0] in ["Painting", "Wonder"] else e[0], 18, y + 8, 34)
  ui.txt(side, e[1], 66, y, 300, 26, 17, ui.PALE, true)
  ui.txt(side, e[2], 66, y + 25, 300, 40, 13, ui.TEXT, false, 0, true)
  y += 72
 ui.txt(side, "The leading peoples", 18, 484, 340, 22, 13, ui.GOLD)
 var best = sim.players.duplicate()
 best.sort_custom(func(a, b): return sim.influence_lead(a) > sim.influence_lead(b))
 for j in 2: if j < best.size(): ui.txt(side, "%s   ·   %+d%%" % [sim.label(best[j].id), sim.influence_lead(best[j])], 18, 504 + j * 24, 340, 24, 14, app.Arms.main(sim, best[j].id))
 var x = [0, 230, 400, 560, 700]
 for j in 5: ui.txt(d, ["SETTLEMENT", "GREAT WORKS", "WONDERS", "INFLUENCE", "VISITORS"][j], 430 + x[j], 132, 160 if j else 200, 24, 13, ui.GOLD, false, 0)
 var peoples = sim.ties.contacts(p).keys() if sim.Heavens.away(sim, p) else []
 var a = ui.scroll(d, 424, 160, 790, 530, rows.size() * 48 + 40 + (peoples.size() * 48 + 40 if peoples else 0))
 for j in rows.size():
  var r = rows[j]
  var b = ui.btn(a, "", 0, j * 48, 768, 43, app.focus_city.bind(r[0]) if r[0].has("at") else app.focus_place.bind(r[0].place), 0, "Go to " + r[0].name)
  ui.txt(b, r[0].name, 8, 6, 210, 30, 17, ui.PALE, true)
  ui.txt(b, "%d   ·   +%d" % [r[5], r[1]], 236, 6, 150, 30, 15)
  ui.txt(b, "%d   ·   +%d" % [r[6], r[2]], 406, 6, 140, 30, 15)
  ui.txt(b, "+%d" % r[3], 566, 6, 100, 30, 15)
  ui.txt(b, "%d" % (r[4] if ready else 0), 706, 6, 54, 30, 17, ui.SEA)
 if not rows: ui.txt(a, "Found a settlement first", 0, 20, 760, 30, 16, ui.MUTED, false, 1)
 # Alien peoples come under the influence of a culture as foreign cities do, and may join whoever they admire most.
 var top = rows.size() * 48 + 8
 if peoples: ui.txt(a, "ALIEN PEOPLES   ·   YOUR INFLUENCE OVER THEM", 0, top, 760, 26, 13, ui.GOLD)
 peoples.sort_custom(func(m, n): return sim.Heavens.state(p).sway.get(m, 0.0) > sim.Heavens.state(p).sway.get(n, 0.0))
 for j in peoples.size():
  var k = peoples[j]
  var held = sim.Heavens.state(p).sway.get(k, 0.0)
  var why = sim.Heavens.invite_check(sim, p, k)
  var b = ui.panel(a, 0, top + 30 + j * 48, 768, 43, ui.BLUE, ui.LINE, 4, false)
  b.mouse_filter = Control.MOUSE_FILTER_PASS
  ui.fit(ui.txt(b, k, 8, 6, 210, 30, 17, ui.PALE, true), 206)
  ui.meter(b, 236, 18, 150, held / 100.0, ui.GOLD)
  ui.txt(b, "%d%%   ·   %+.1f a turn" % [held, sim.Heavens.pull(sim, p, k)], 400, 6, 150, 30, 14)
  if why: ui.txt(b, why, 540, 6, 218, 30, 13, ui.MUTED, false, 2)
  else: ui.btn(b, "Welcome them", 610, 5, 150, 33, app.welcome_people.bind(k), 1, "Their star becomes yours", 14)

# ---- paths to victory

const PATHS = {
"Domination": ["Military", "Hold half of all rival capitals and at least four settlements of your own."],
"Cultural": ["Culture", "Lead the culture of most settlements in the world and draw visitors to your works and wonders."],
"Religious": ["Religion", "Found a faith, keep its holy city and win most of the world to it."],
"Economic": ["Economy", "Hold the greater part of the world's wealth and trade abroad."],
"Scientific": ["Knowledge", "Learn all there is to learn, then lead the way into space."],
"Diplomatic": ["Diplomacy", "Bind five peoples to you in alliance."]}

## What each path still asks, as [wording, progress 0-1, state].
static func demands(sim, f, path):
 var D = sim.Life.DATA
 var everyone = sim.cities.filter(func(c): return c.owner < sim.players.size())
 var n = maxi(1, everyone.size())
 var out = []
 var add = func(text, have, need): out.append([text, clampf(float(have) / maxf(0.001, need), 0.0, 1.0), "%d of %d" % [have, need]])
 match path:
  "Domination":
   var held = sim.players.filter(func(x):
    if x.id == f.id: return false
    var home = sim.city_at(x.home)
    return (home and home.owner == f.id) or (not sim.towns(x.id) and not sim.troops(x.id))).size()
   add.call("Rival capitals held", held, sim.crowns_needed())
   add.call("Settlements of your own", sim.towns(f.id).size(), 4)
  "Cultural":
   var lead = everyone.filter(func(c): return c.culture.get(f.id, 0) * 2 >= c.pop).size()
   add.call("Settlements your culture leads", lead, ceili(n * D.cultural_share))
   add.call("Percent of influence above the average people", maxi(0, sim.influence_lead(f)), D.influence_lead)
   add.call("Settlements in the world", n, 12)
  "Religious":
   var lead = everyone.filter(func(c): return f.faith and c.faith.get(f.id, 0) * 2 >= c.pop)
   var folk = {}
   for c in lead: folk[c.owner] = true
   var holy = sim.holy_city(f.id)
   out.append(["Found a religion", 1.0 if f.faith else 0.0, f.faith if f.faith else "Not yet"])
   out.append(["Hold your holy city", 1.0 if holy != null and holy.owner == f.id else 0.0, holy.name if holy != null else "None"])
   add.call("Settlements your faith leads", lead.size(), ceili(n * D.faith_share))
   add.call("Peoples who share it", folk.size(), D.faith_peoples)
   add.call("Settlements in the world", n, 12)
  "Economic":
   add.call("Percent of the gold the world earns", int(100.0 * sim.Life.share(sim, f)), int(D.economic_share * 100))
   add.call("Gold and savings, 3 turns of the world's earnings", f.stock.Gold + f.bank, sim.Life.fortune(sim))
   add.call("Trade partners", f.routes.size(), 1)
  "Scientific":
   if sim.win_age() < sim.PLANETARY and not sim.Scenario.on(sim):
    for a in sim.win_age() + 1:
     var known = sim.lore.tally(f, a)
     add.call("%s technologies" % sim.AGES[a], known[0], known[1])
    return out
   out.append(["Launch pad", 1.0 if sim.Projects.pad(sim, f) >= 0 or f.projects else 0.0, "Built" if sim.Projects.pad(sim, f) >= 0 else ("Done" if f.projects else "Not yet")])
   for k in sim.Projects.ROAD.slice(0, 3 if sim.win_age() == 12 and sim.options.get("even", false) else (4 if sim.win_age() == 13 and sim.options.get("even", false) else 5)): out.append([k, 1.0 if k in f.projects else 0.0, "Complete" if k in f.projects else sim.Projects.ROWS[k][0]])
  "Diplomatic":
   add.call("Alliances. A galactic union counts as two", f.allies.size() + 2 * int(sim.ties.union_member(f)), 5)
 if sim.wide(path):
  if sim.options.get("even", false):
   var top = sim.Expanse.leader(sim)
   var who = "nobody yet" if top[0] == null else ("you" if top[0].id == f.id else (sim.label(top[0].id) if sim.met(f, top[0]) else "a people you have not met"))
   var need = sim.hold_needed()
   var mine = sim.hold(f)
   out.push_front(["%s held   ·   in the lead: %s%s" % [sim.hold_words()[0].to_upper() + sim.hold_words().substr(1), who, " with %d" % top[1] if top[1] else ""], clampf(mine / float(need), 0.0, 1.0), sim.Expanse.short(sim, f)])
  else: add.call("Worlds beyond home where your people live", sim.abroad(f), 1)
 return out

static func paths(app):
 var ui = app.ui
 var sim = app.sim
 var d = app.frame("Paths to victory", 1200, 700)
 var rows = sim.standings(sim.p)
 app.victory_tab = clampi(app.victory_tab, 0, rows.size() - 1)
 ui.block(d, 470, 84, 1, 600, Color(ui.LINE, 0.7))
 for j in rows.size():
  var r = rows[j]
  var on = app.victory_tab == j
  var held = sim.p.get("streak", {}).get(r[0], 0)
  var b = ui.btn(d, "", 26, 86 + j * 99, 426, 92, func(): app.victory_tab = j; app.rebuild(), 3 if on else 0)
  ui.icon(b, PATHS[r[0]][0], 14, 20, 46, ui.GOLD if on else ui.PALE)
  ui.txt(b, r[0], 76, 5, 230, 30, 20, ui.PALE, true)
  ui.txt(b, "%d%%" % int(r[1] * 100), 320, 5, 92, 30, 20, ui.SEA, false, 2)
  ui.meter(b, 76, 39, 336, r[1], ui.GOLD if r[1] >= 0.75 else ui.SEA)
  ui.txt(b, ("Held %d of 3 turns   ·   " % held if held else "") + r[2], 76, 48, 336, 38, 12, ui.GOLD if held else ui.MUTED, false, 0, true)
 var r = rows[app.victory_tab]
 var what = PATHS[r[0]]
 ui.icon(d, what[0], 494, 92, 60)
 ui.txt(d, r[0] + " victory", 572, 86, 600, 40, 28, ui.PALE, true)
 ui.txt(d, what[1], 572, 126, 600, 26, 15, ui.TEXT)
 ui.txt(d, "Hold it for 3 turns, from turn %d on   ·   the ending is called \"%s\"" % [sim.claim_turn(), r[4]], 572, 150, 600, 24, 13, ui.MUTED)
 ui.rule(d, 494, 184, 680)
 ui.txt(d, "WHAT IT ASKS", 494, 192, 300, 24, 14, ui.GOLD)
 var y = 220
 for e in demands(sim, sim.p, r[0]):
  var done = e[1] >= 1.0
  ui.txt(d, ("✓   " if done else "·    ") + e[0], 494, y, 440, 24, 15, ui.SEA if done else ui.TEXT)
  ui.txt(d, e[2], 940, y, 234, 24, 15, ui.SEA if done else ui.PALE, false, 2)
  ui.meter(d, 494, y + 26, 680, e[1], ui.SEA if done else ui.GOLD)
  y += 37
 y = maxi(y + 8, 446)
 ui.txt(d, "HOW OTHERS STAND ON THIS PATH", 494, y, 500, 24, 14, ui.GOLD)
 var others = []
 var strangers = 0
 for o in sim.players:
  if o.id == sim.p.id or o.has("dormant"): continue
  if sim.towns(o.id).any(func(c): return c.at in sim.p.seen): others.append([o, sim.standings(o)[app.victory_tab][1], "   ·   " + sim.Expanse.short(sim, o) if sim.wide(r[0]) and sim.options.get("even", false) else ""])
  else: strangers += 1
 others.sort_custom(func(a, b): return a[1] > b[1])
 var a = ui.scroll(d, 494, y + 28, 684, 680 - y - 28, others.size() * 38 + 30)
 for j in others.size():
  var o = others[j][0]
  var held = o.get("streak", {}).get(r[0], 0)
  ui.icon(a, app.Arms.crest(sim, o.id), 0, j * 38 + 2, 28, app.Arms.main(sim, o.id))
  ui.txt(a, sim.label(o.id), 38, j * 38, 196, 32, 16, app.Arms.main(sim, o.id).lightened(0.25))
  if others[j][2]: ui.txt(a, others[j][2].trim_prefix("   ·   "), 236, j * 38, 130, 32, 14, ui.PALE)
  ui.meter(a, 380 if others[j][2] else 270, j * 38 + 14, 140 if others[j][2] else 250, others[j][1], ui.GOLD if others[j][1] >= 0.75 else ui.SEA)
  ui.txt(a, "%d%%%s" % [int(others[j][1] * 100), "   ·   held %d of 3" % held if held else ""], 536, j * 38, 126, 32, 15, ui.GOLD if held else ui.TEXT, false, 2)
 if strangers: ui.txt(a, "%d more people%s you have not met" % [strangers, "" if strangers == 1 else "s"], 0, others.size() * 38, 600, 28, 14, ui.MUTED)
