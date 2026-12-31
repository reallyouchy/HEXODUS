extends RefCounted
## The stack of notices at the right edge: one square for each kind of news, the newest at the bottom.
## A click goes to what it is about, its small cross or a right click puts it away.
const KEEP = 3
## [what the message says, icon, color, where a click leads when no place is known]
const KINDS = [
["(swarm|storm|quake|cascade|Comet strike|burst|plague|Supernova|star|flare|collision|tide) \\(.*struck|has passed at", "Pillage", "f0b070", "Chronicle"],
["^Agent |agent |Agents|Agitators|Saboteurs|prisoner talks|^Exchanged|missing from the treasury|was murdered in", "Citizen", "f0a0a0", "Intelligence"],
["Governor", "Government", "9fe0b8", "Government"],
["under siege|siege of|Rebels|burns   |is no more|Refugees|destroyed in the razing|Order returned|fires in", "Pillage", "f0846c", "Chronicle"],
["was destroyed|perished|killed your|fell to|destroyed your|shot down|was lost in|has fallen|captured your|disbanded|nuclear|within the blast|ash", "Military", "e8604c", "Chronicle"],
["struck your|fired on your|attacked your|raided|pillaged a|Supply to|bar the road|on guard: |fought off", "Fortify", "f0954c", "Chronicle"],
["war with|declared war|pact|signed|denounced|declined|vassal|proposal|accepted|protest|peace|First contact|entered history|World Congress|session|assembly|council|Council|election|annexed|puppet of|put .* to the torch", "Diplomacy", "8fb8f0", "Diplomacy"],
["suzerain|asks a favor|thanks you|sends you soldiers|under your protection|camp is broken|its gift|drove off", "Power", "d8b0f0", "Diplomacy"],
["faith|Missionaries|Schism|holy city|Reformation|reached .* faith", "Religion", "e8d890", "Religion"],
["joins your people|welcomes|holds the|finished a task|dig|great find", "Legends", "f0c464", "Legends"],
["completed", "Victory", "f0c464", "Chronicle"],
["^Discovery: ", "Idea", "f0d060", "Knowledge"],
["^Learned|^Discovered", "Pin", "8fe0c0", "Chronicle"],
["Unrest|Revolt|Crime|loyalty|seceded|turmoil|strained|chose to join|joined you", "Citizen", "f0a0a0", "Government"],
["merchant|Merchants|route", "Gold", "f0d060", "Chronicle"],
["finished a|needs|no tile left|spreads|grew together|thinning|exhausted|ecumenopolis|covers", "Workshop", "b8d8c8", "Chronicle"],
["established|surveyed|Colony|Launched|Habitat|Terraforming|Wormhole|Expedition", "Space", "a8c0ff", "Space"],
["Meteorite|meteorite|Avalanche|avalanche|Sandstorm|sandstorm|Locusts|locusts|Tornado|tornado|Wildfire|Earthquake|earthquake|erupt|Erupt|flood|Flood|storm|Hurricane|drought|Drought|fire|blizzard|Blizzard|tsunami|Tsunami|quake", "Pillage", "f0b070", "Chronicle"],
["victory within reach", "Victory", "e8604c", "Victory"],
["", "Ability", "cfe0dc", "Chronicle"]]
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

static func show(m):
 var sim = m.sim
 var p = sim.p
 var rows = []
 var shelf = p.get("notes", []).filter(func(n): return sim.turn - n[0] < KEEP)
 if p.has("notes"): p.notes = shelf
 var groups = {}
 for n in shelf:
  var k = kind(n[1])
  if k < 0: continue
  # News of one kind in one turn shares a square.
  var key = "%d:%d" % [n[0], k]
  if not groups.has(key):
   groups[key] = {"kind": k, "list": []}
   rows.append(groups[key])
  groups[key].list.append(n)
 # Requests and promotions are put away by a name of their own, so the same one stays gone.
 var gone = p.get("put_away", [])
 for u in sim.troops(p.id):
  if sim.Warfare.ready(sim, u) and mark({"unit": u}) not in gone: rows.append({"unit": u})
 for o in sim.asks(sim.active): if mark({"ask": o}) not in gone: rows.append({"ask": o})
 # City states and clans who wait for an answer share one square. A click speaks with the first of them.
 var waiting = []
 for q in sim.posts:
  if sim.Clans.found(sim, p, q) and sim.Clans.waiting(q, sim.active) and mark({"post": q, "quest": sim.Clans.quest(q, sim.active)}) not in gone: waiting.append(q)
 if waiting: rows.append({"post": waiting[0], "all": waiting})
 # Dangers of one sort on one map share a square as well, so ten storms do not crowd out everything else.
 var sorts = {}
 for t in threats(sim, p): if t.name not in gone:
  var key = t.icon + t.scale
  if sorts.has(key): sorts[key].all.append(t)
  else:
   sorts[key] = {"threat": t, "all": [t]}
   rows.append(sorts[key])
 # The stack always stands at the edge. Beyond the planet it is put away while the stockpile of a place lies over it.
 var above = m.mode in ["solar", "galaxy", "cosmos"]
 if above and not m.place_shut: return
 var x = 1378
 var foot = 624 if m.net.active() else 670
 var room = int((foot - 150) / 50.0) + 1
 if rows.size() > room: rows = rows.slice(rows.size() - room)
 for j in rows.size():
  var r = rows[rows.size() - 1 - j]
  var y = foot - 50 * j
  var tip = ""
  var icon = ""
  var color = m.ui.GOLD
  var go
  var away = func():
   if r.has("threat"):
    p.put_away = p.get("put_away", []).slice(-40) + r.all.map(func(t): return t.name)
    m.rebuild()
    return
   var names = r.all.map(func(q): return mark({"post": q, "quest": sim.Clans.quest(q, sim.active)})) if r.has("post") else [mark(r)]
   p.put_away = p.get("put_away", []).slice(-40) + names
   m.rebuild()
  var count = 0
  if r.has("threat"):
   icon = r.threat.icon
   color = r.threat.color
   count = r.all.size()
   tip = "\n".join(r.all.slice(0, 7).map(func(t): return t.tip.split("\n")[0])) if count > 1 else r.threat.tip
   go = m.fly_to.bind(r.threat.scale, r.threat.place)
  elif r.has("ask"):
   var row = sim.CIVS[sim.players[r.ask.from].civ]
   icon = "../civilizations/" + row[6]
   color = Color(row[7])
   tip = "%s of %s offers: %s" % [row[1], row[0], r.ask.kind]
   go = m.audience_for.bind(r.ask.from)
  elif r.has("post"):
   icon = "Power"
   color = Color("d8b0f0")
   count = r.all.size()
   tip = "%s has something to ask of you" % r.post.label if count == 1 else "%d peoples have something to ask of you\n%s" % [count, "\n".join(r.all.slice(0, 7).map(func(q): return q.label))]
   go = m.audience_for.bind(r.post.id)
  elif r.has("unit"):
   icon = "Promote"
   color = Color("f0c464")
   tip = "%s has earned a promotion" % sim.unit_name(r.unit)
   go = func():
    if above: m.leave_solar()
    m.focus_unit(r.unit)
  else:
   var k = KINDS[r.kind]
   icon = k[1]
   color = Color(k[2])
   count = r.list.size()
   tip = "\n".join(r.list.slice(-7).map(func(n): return n[1]))
   var at = -1
   for n in r.list: if n[2] >= 0: at = n[2]
   away = func():
    for n in r.list: p.notes.erase(n)
    m.rebuild()
   go = func():
    for n in r.list: p.notes.erase(n)
    var sky = sim.hazards.recent.filter(func(e): return e.has("place") and r.list.any(func(n): return n[1] == e.msg))
    if sky: m.fly_to(sky[0].scale, sky[0].place)
    elif at >= 0:
     if above: m.leave_solar()
     m.look(at)
    else: m.open(k[3])
  var b = m.ui.btn(m.hud, "", x, y, 44, 44, go, 0, tip)
  b.name = "Notice%d" % j
  m.ui.block(b, 0, 0, 3, 44, color)
  m.ui.icon(b, icon, 8, 7, 30, color)
  if count > 1: m.ui.txt(b, str(count), 26, 25, 16, 18, 12, m.ui.PALE, true, 2)
  if r.has("ask") or r.has("post") or r.has("unit") or r.has("threat"): m.ui.alert(m.hud, x + 3, y + 3, r.has("ask") or r.has("threat"))
  # A small cross in the corner puts it away; so does the right button.
  var cross = m.ui.btn(b, "", 28, 0, 16, 16, func(): away.call_deferred(), 2, "Put away")
  m.ui.txt(cross, "×", 0, -3, 16, 18, 13, m.ui.MUTED, false, 1)
  b.gui_input.connect(func(e):
   if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
    b.accept_event()
    away.call_deferred())
