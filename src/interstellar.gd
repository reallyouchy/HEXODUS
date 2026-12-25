extends RefCounted

## Politics among the stars. Surveys and colonies reveal other star-faring peoples; every
## message to them travels at light speed, so a proposal waits a round trip for its answer.
## Distant colonies drift toward independence unless granted a charter, and a free colony
## becomes a polity of its own that remembers how it parted.
const PROPOSALS = {
"Greetings": {"need": 0, "tip": "Open relations; costs nothing"},
"Star charts": {"need": 10, "tip": "Swap surveys of each other's sphere"},
"Trade compact": {"need": 20, "tip": "+8 gold and +2 components each turn"},
"Non-aggression": {"need": 15, "tip": "Ends friction over colonies in their sphere"},
"Union charter": {"need": 45, "tip": "Found or join a galactic union; needs two treaties"}}

func contacts(f):
 var st = f.stars
 if not st.has("contacts"): st.contacts = {}
 return st.contacts

func delay(sim, q):
 return sim.galaxy.voyage(q.home, "Warp probe")[1]

## Turns for a reply: light-lagged relays, halved once wormholes carry messages.
func reply_turns(sim, f, q):
 var t = max(2, delay(sim, q))
 if sim.has("Black Hole Singularity", f): t = max(2, t / 2)
 return t

## New contacts from what a people has surveyed or settled.
func discover(sim, f):
 var gx = sim.galaxy
 var c = contacts(f)
 var places = f.stars.probed.keys() + f.stars.colonies.keys()
 for name in places:
  var i = gx.find(name)
  if i < 0: continue
  var q = gx.polity_of(i)
  if q and not c.has(q.name):
   c[q.name] = {"met": sim.turn, "rel": q.temper, "treaties": [], "pending": []}
   sim.log_event(f.id, ("First contact   ·   the %s answered from %s" % [q.name, gx.systems[q.home].name]) if sim.Aliens.radio(sim, q) else ("Life   ·   the %s live at %s, in their %s age" % [q.name, gx.systems[q.home].name, sim.AGES[sim.Aliens.age(sim, q)].to_lower()]))

func propose(sim, f, name, kind):
 var c = contacts(f)
 if not c.has(name): return "No contact"
 var row = c[name]
 var who = sim.galaxy.polity(name)
 if who and not sim.Aliens.radio(sim, who) and kind not in ["Greetings", "Trade compact"]: return "They have never heard a voice from the sky"
 if kind in row.treaties: return "Already agreed"
 if row.pending.any(func(x): return x.kind == kind): return "Awaiting their reply"
 if kind == "Union charter" and row.treaties.size() < 2: return "Agree two treaties first"
 var q = sim.galaxy.polity(name)
 var free = q == null
 var lag = 2 if free else reply_turns(sim, f, q)
 row.pending.append({"kind": kind, "due": sim.turn + max(1, lag)})
 return ""

func turn(sim, f, rng):
 discover(sim, f)
 var gx = sim.galaxy
 for name in contacts(f):
  var row = contacts(f)[name]
  var q = gx.polity(name)
  var temper = q.temper if q else row.get("temper", 0)
  for m in row.pending.duplicate():
   if sim.turn < m.due: continue
   row.pending.erase(m)
   var need = PROPOSALS[m.kind].need
   if m.kind == "Greetings" or row.rel + temper * 0.5 + rng.randf_range(-6, 6) >= need:
    if m.kind != "Greetings": row.treaties.append(m.kind)
    row.rel += 6 if m.kind == "Greetings" else 4
    sim.log_event(f.id, "The %s accepted: %s" % [name, m.kind.to_lower()])
    if m.kind == "Star charts" and q:
     for i in gx.systems.size():
      if gx.systems[i].pos.distance_to(gx.systems[q.home].pos) <= q.sphere: f.stars.probed[gx.systems[i].name] = true
   else:
    row.rel -= 2
    sim.log_event(f.id, "The %s declined: %s" % [name, m.kind.to_lower()])
  if "Trade compact" in row.treaties:
   if sim.has("Currency", f): f.stock.Gold += 8
   sim.gain(f, "Components", 2)
  if q and not "Non-aggression" in row.treaties:
   for col in f.stars.colonies:
    var i = gx.find(col)
    if i >= 0 and gx.polity_of(i) == q:
     row.rel -= 1
     if rng.randf() < 0.04: sim.log_event(f.id, "The %s protest your colony at %s" % [name, col])
  row.rel = clamp(row.rel, -60, 80)
 independence(sim, f, rng)

## Autonomous colonies without a charter may break away.
func independence(sim, f, rng):
 var charters = f.stars.get("charters", [])
 for col in f.stars.colonies.keys():
  var cs = sim.colony_state(f, col)
  if not cs.autonomous or col in charters: continue
  if sim.statecraft.active(sim, "Colonial rights"): continue
  if rng.randf() < 0.035:
   f.stars.colonies.erase(col)
   var name = "Free " + col
   contacts(f)[name] = {"met": sim.turn, "rel": -5, "treaties": [], "pending": [], "temper": 2, "system": col}
   sim.log_event(f.id, "%s declared independence and became a polity of its own" % col)

func charter(sim, f, col):
 if not f.stars.colonies.has(col): return "Not your colony"
 if not sim.has("Currency", f) or f.stock.Gold < 20: return "A charter costs 20 gold"
 if not f.stars.has("charters"): f.stars.charters = []
 if col in f.stars.charters: return "Already chartered"
 f.stock.Gold -= 20
 f.stars.charters.append(col)
 sim.log_event(f.id, "Charter granted to " + col + "   ·   it governs itself and stays loyal")
 return ""

func union_member(f):
 for row in f.get("stars", {}).get("contacts", {}).values():
  if "Union charter" in row.treaties: return true
 return false
