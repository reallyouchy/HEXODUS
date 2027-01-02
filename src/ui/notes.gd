extends RefCounted
## The stack of notices at the right edge: one square for each kind of news with a count of what it holds, the newest at the bottom.
## Attacks, demands and whatever else cannot wait stand by themselves at the top. A click goes to what a square is about, or opens
## it where it holds more than one thing. Its small cross or a right click puts all of it away.
const KEEP = 3
## [what the message says, icon, color, where a click leads when no place is known, what several of them are called]
const KINDS = [
["(swarm|storm|quake|cascade|Comet strike|burst|plague|Supernova|star|flare|collision|tide) \\(.*struck|has passed at", "Pillage", "f0b070", "Chronicle", "%d blows from the sky"],
["^Agent |agent |Agents|Agitators|Saboteurs|prisoner talks|^Exchanged|missing from the treasury|was murdered in", "Citizen", "f0a0a0", "Intelligence", "%d reports from agents"],
["Governor", "Government", "9fe0b8", "Government", "%d notes about governors"],
["under siege|siege of|Rebels|burns   |is no more|Refugees|destroyed in the razing|Order returned|fires in", "Pillage", "f0846c", "Chronicle", "%d places in turmoil"],
["was destroyed|perished|killed your|fell to|destroyed your|shot down|was lost in|has fallen|captured your|disbanded|nuclear|within the blast|ash", "Military", "e8604c", "Chronicle", "%d losses"],
["struck your|fired on your|attacked your|raided|pillaged a|Supply to|bar the road|on guard: |fought off", "Fortify", "f0954c", "Chronicle", "%d skirmishes"],
["war with|declared war|pact|signed|denounced|declined|vassal|proposal|accepted|protest|peace|First contact|entered history|World Congress|session|assembly|council|Council|election|annexed|puppet of|put .* to the torch", "Diplomacy", "8fb8f0", "Diplomacy", "%d words from other peoples"],
["suzerain|asks a favor|thanks you|sends you soldiers|under your protection|camp is broken|its gift|drove off", "Power", "d8b0f0", "Diplomacy", "%d matters of city states"],
["faith|Missionaries|Schism|holy city|Reformation|reached .* faith", "Religion", "e8d890", "Religion", "%d events of faith"],
["joins your people|welcomes|holds the|finished a task|dig|great find", "Legends", "f0c464", "Legends", "%d great people and finds"],
["completed|finished a", "Victory", "f0c464", "Chronicle", "%d works finished"],
["^Discovery: ", "Idea", "f0d060", "Knowledge", "%d discoveries"],
["^Learned|^Discovered", "Pin", "8fe0c0", "Chronicle", "%d things learned"],
["Unrest|Revolt|Crime|loyalty|seceded|turmoil|strained|chose to join|joined you", "Citizen", "f0a0a0", "Government", "%d signs of unrest"],
["merchant|Merchants|route", "Gold", "f0d060", "Chronicle", "%d words from merchants"],
["needs|no tile left|spreads|grew together|thinning|exhausted|ecumenopolis|covers", "Workshop", "b8d8c8", "Chronicle", "%d changes in your cities"],
["established|surveyed|Colony|Launched|Habitat|Terraforming|Wormhole|Expedition", "Space", "a8c0ff", "Space", "%d events in space"],
["Meteorite|meteorite|Avalanche|avalanche|Sandstorm|sandstorm|Locusts|locusts|Tornado|tornado|Wildfire|Earthquake|earthquake|erupt|Erupt|flood|Flood|storm|Hurricane|drought|Drought|fire|blizzard|Blizzard|tsunami|Tsunami|quake", "Pillage", "f0b070", "Chronicle", "%d disasters"],
["victory within reach", "Victory", "e8604c", "Victory", "%d rivals near victory"],
["", "Ability", "cfe0dc", "Chronicle", "%d other events"]]
## What cannot wait. Each place where it happens has a square of its own.
const URGENT = "under siege|siege of|struck your|fired on your|attacked your|raided|pillaged a|Rebels|has fallen to|captured your|destroyed your|declared war|nuclear|within the blast|victory within reach|cannot feed|breaks up in"
## What the player did with their own hands needs no notice.
const OWN = "bound for|dealt|Captured |Pillaged|Collected|Brought down|Tamed|retrained|breaks camp|leaves|You are at war| founded$|struck open|(Learned|Discovered) .* · "

static var rules = {}
static func hit(pattern, text):
 if not rules.has(pattern): rules[pattern] = RegEx.create_from_string(pattern)
 return rules[pattern].search(text) != null

static func kind(text):
 if hit(OWN, text) and not hit("^Discovered .*first to find|^Discovery: ", text): return -1
 for k in KINDS.size(): if hit(KINDS[k][0], text): return k
 # Anything else still earns a square, with the plain scroll of the chronicle on it.
 return KINDS.size() - 1

## What hangs over a people beyond the planet: disasters on their way or raging, and places held by raiders.
static func threats(sim, f):
 var out = []
 if not f.has("realm"): return out
 for e in sim.Tempests.all(sim): if sim.Tempests.seen(sim, f, e):
  var row = sim.Tempests.KINDS[e.kind]
  out.append({"name": "sky:%s:%s:%d" % [e.kind, e.place, e.due], "icon": "../production/" + row[9], "color": Color(row[10]), "tip": sim.Tempests.words(sim, e) + "\n" + row[11], "scale": e.scale, "place": e.place})
 for k in f.realm.get("raid", {}):
  var on = "planetary" if sim.sky_of(k).find(k) else ("galactic" if sim.cosmos.find(k) >= 0 else "stellar")
  var who = f.realm.get("raid_by", {}).get(k, ["Raiders", 0])[0]
  out.append({"name": "raid:%s:%s" % [who, k], "icon": "../production/rebel", "color": Color("ff7a5a"), "tip": "%s hold %s\nNothing is made there until a warship of yours drives them off" % [who, k], "scale": on, "place": k})
 return out

## A lasting name for a notice that is not news.
static func mark(r):
 if r.has("threat"): return r.threat.name
 if r.has("unit"): return "unit:%d:%d" % [r.unit.get("uid", -1), r.unit.get("rank", 0)]
 if r.has("ask"): return "ask:%d" % hash([r.ask.from, r.ask.kind, r.ask.get("turn", 0)])
 return "post:%d" % hash([r.post.id, r.quest.get("kind", ""), r.quest.get("until", r.quest.get("turn", 0))])

## What a square is called that holds several things.
static func title(k, list):
 var towns = {}
 for n in list: if n[2] >= 0: towns[n[2]] = true
 if "works finished" in KINDS[k][4] and towns.size() > 1: return "%d cities finished building" % towns.size()
 return KINDS[k][4] % list.size()

## Every square of the stack, from the top: {key, icon, color, title, mark, items}. mark is 0, 1 for what waits for an answer and
## 2 for what is pressing. Each item is {text, go, drop}: where it leads and how it is put away.
static func stack(m):
 var sim = m.sim
 var p = sim.p
 var above = m.mode in ["solar", "galaxy", "cosmos"]
 var gone = p.get("put_away", [])
 var hide = func(name): p.put_away = p.get("put_away", []).slice(-40) + [name]
 var shelf = p.get("notes", []).filter(func(n): return sim.turn - n[0] < KEEP)
 if p.has("notes"): p.notes = shelf
 var pressing = []
 var rows = []
 var groups = {}
 for n in shelf:
  var k = kind(n[1])
  if k < 0: continue
  var urgent = hit(URGENT, n[1])
  var key = "%d:%d" % [k, n[2]] if urgent else str(k)
  if not groups.has(key): groups[key] = {"key": key, "icon": KINDS[k][1], "color": Color(KINDS[k][2]), "kind": k, "list": [], "mark": 2 * int(urgent), "items": []}
  var g = groups[key]
  # The square with the latest news is the lowest.
  (pressing if urgent else rows).erase(g)
  (pressing if urgent else rows).append(g)
  g.list.append(n)
  g.items.append({"text": n[1], "drop": func(): p.notes.erase(n), "go": func():
   p.notes.erase(n)
   var sky = sim.hazards.recent.filter(func(e): return e.has("place") and n[1] == e.msg)
   if sky: m.fly_to(sky[0].scale, sky[0].place)
   elif n[2] >= 0:
    if above: m.leave_solar()
    m.look(n[2])
   else: m.open(KINDS[k][3])})
 for g in groups.values(): g.title = title(g.kind, g.list)
 # Requests and promotions are put away by a name of their own, so the same one stays gone.
 var risen = []
 for u in sim.troops(p.id):
  var name = mark({"unit": u})
  if sim.Warfare.ready(sim, u) and name not in gone: risen.append({"text": "%s has earned a promotion" % sim.unit_name(u), "drop": hide.bind(name), "go": func():
   if above: m.leave_solar()
   m.focus_unit(u)})
 if risen: rows.append({"key": "risen", "icon": "Promote", "color": Color("f0c464"), "title": "%d promotions to choose" % risen.size(), "mark": 1, "items": risen})
 # City states and clans who wait for an answer share one square.
 var waiting = []
 for q in sim.posts:
  if not sim.Clans.found(sim, p, q) or not sim.Clans.waiting(q, sim.active): continue
  var name = mark({"post": q, "quest": sim.Clans.quest(q, sim.active)})
  if name not in gone: waiting.append({"text": "%s has something to ask of you" % q.label, "drop": hide.bind(name), "go": m.audience_for.bind(q.id)})
 if waiting: rows.append({"key": "posts", "icon": "Power", "color": Color("d8b0f0"), "title": "%d peoples have something to ask of you" % waiting.size(), "mark": 1, "items": waiting})
 # Dangers of one sort on one map share a square as well, so ten storms do not crowd out everything else.
 var sorts = {}
 for t in threats(sim, p):
  if t.name in gone: continue
  var key = t.icon + t.scale
  if not sorts.has(key):
   sorts[key] = {"key": key, "icon": t.icon, "color": t.color, "title": "", "mark": 2, "items": []}
   pressing.append(sorts[key])
  sorts[key].items.append({"text": t.tip, "drop": hide.bind(t.name), "go": m.fly_to.bind(t.scale, t.place)})
  sorts[key].title = ("%d places held by raiders" if "rebel" in t.icon else "%d dangers in the sky") % sorts[key].items.size()
 # Every offer of another ruler waits for an answer of its own.
 for o in sim.asks(sim.active):
  var name = mark({"ask": o})
  if name in gone: continue
  var row = sim.CIVS[sim.players[o.from].civ]
  pressing.append({"key": name, "icon": "../civilizations/" + row[6], "color": Color(row[7]), "title": "", "mark": 2, "items": [{"text": "%s of %s offers: %s" % [row[1], row[0], o.kind], "drop": hide.bind(name), "go": m.audience_for.bind(o.from)}]})
 pressing.reverse()
 return [pressing, rows]

const WIDTH = 430
const LINE = 38
static func show(m):
 var sim = m.sim
 # The stack always stands at the edge. Beyond the planet it is put away while the stockpile of a place lies over it.
 if m.mode in ["solar", "galaxy", "cosmos"] and not m.place_shut: return
 var both = stack(m)
 var x = 1378
 var foot = 624 if m.net.active() else 670
 var room = int((foot - 150) / 50.0) + 1
 # Where there is not room for all, older news gives way to what is pressing.
 var top = both[0].slice(0, room)
 var rows = top + both[1].slice(maxi(0, both[1].size() - (room - top.size())))
 var open = m.get_meta("notices_open", [])
 for j in rows.size():
  var r = rows[j]
  var y = foot - 50 * (rows.size() - 1 - j)
  var n = r.items.size()
  var shown = open == [sim.active, r.key] and n > 1
  var away = func():
   for e in r.items: e.drop.call()
   m.rebuild()
  var go = r.items[0].go
  if n > 1: go = func():
   m.set_meta("notices_open", [] if shown else [sim.active, r.key])
   m.rebuild()
  var tip = r.items[0].text if n == 1 else r.title + "\n" + "\n".join(r.items.slice(-4).map(func(e): return "·  " + e.text.split("\n")[0])) + ("\n·  and %d more" % (n - 4) if n > 4 else "")
  var b = m.ui.btn(m.hud, "", x, y, 44, 44, go, 0, tip)
  b.name = "Notice%d" % j
  m.ui.block(b, 0, 0, 7 if shown else 3, 44, r.color)
  m.ui.icon(b, r.icon, 8, 7, 30, r.color)
  if n > 1:
   m.ui.panel(b, 24, 26, 20, 18, m.ui.INK, r.color, 3, false)
   m.ui.txt(b, str(n) if n < 100 else "99", 24, 25, 20, 18, 13, m.ui.PALE, true, 1)
  if r.mark: m.ui.alert(m.hud, x + 3, y + 3, r.mark == 2)
  # A small cross in the corner puts it away; so does the right button.
  var cross = m.ui.btn(b, "", 28, 0, 16, 16, func(): away.call_deferred(), 2, "Put away" if n == 1 else "Put all %d away" % n)
  m.ui.txt(cross, "×", 0, -3, 16, 18, 13, m.ui.MUTED, false, 1)
  on_right(b, away)
  if shown: unfold(m, r, y, away)

static func on_right(b, away):
 b.gui_input.connect(func(e):
  if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
   b.accept_event()
   away.call_deferred())

## The things in a square, in a list beside it, the latest first. Each leads to its place and has its own cross.
static func unfold(m, r, y, away):
 var n = r.items.size()
 var lines = mini(n, 9)
 var high = 46 + lines * LINE + 6
 var d = m.ui.panel(m.hud, 1378 - WIDTH - 8, clampi(y + 44 - high, 120, 714 - high), WIDTH, high, m.ui.BLUE, r.color, 4)
 d.name = "NoticeList"
 m.ui.icon(d, r.icon, 12, 10, 24, r.color)
 m.ui.txt(d, r.title, 46, 7, WIDTH - 140, 30, 17, m.ui.PALE, true)
 m.ui.btn(d, "Put away", WIDTH - 92, 8, 82, 28, func(): away.call_deferred(), 2, "Put all %d away" % n, 13)
 var body = m.ui.scroll(d, 8, 44, WIDTH - 12, lines * LINE + 2, n * LINE)
 for k in n:
  var e = r.items[n - 1 - k]
  var wide = WIDTH - 32
  var b = m.ui.btn(body, "", 0, k * LINE, wide, LINE - 4, e.go, 0, e.text)
  m.ui.block(b, 0, 0, 2, LINE - 4, r.color)
  var said = m.ui.txt(b, e.text.split("\n")[0], 12, 5, wide - 44, 24, 14, m.ui.TEXT)
  said.clip_text = true
  said.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
  var drop = func():
   e.drop.call()
   m.rebuild()
  var cross = m.ui.btn(b, "", wide - 28, 5, 24, 24, func(): drop.call_deferred(), 2, "Put away")
  m.ui.txt(cross, "×", 0, 0, 24, 24, 15, m.ui.MUTED, false, 1)
  on_right(b, drop)
