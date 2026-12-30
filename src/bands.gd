extends RefCounted
## Bands of founders: how many people travel with them, what they gather for a city, and how a people ends when its last
## hearth and its last band are gone. Also what the hover box tells of a unit.
const FOUNDERS = ["Hunter-gatherer", "Settler", "Colonist"]

static func founder(u): return u.kind in FOUNDERS

## Everyone a people counts: its residents, and one for each band of hunter-gatherers, settlers or colonists on the way.
static func people(sim, id):
 var n = sim.troops(id).filter(founder).size()
 for c in sim.towns(id): n += c.pop
 return n

## Whether a people can still go on: a settlement, here or on another world, or somebody who can found one.
static func alive(sim, f):
 if sim.towns(f.id) or sim.founders(f.id): return true
 if f.has("realm") and f.realm.get("fleet", []).any(func(s): return sim.Realms.settler(s)): return true
 for name in f.get("space", {}).get("worlds", {}): if sim.outposts(f, name): return true
 return sim.Heavens.away(sim, f) and not sim.Heavens.places(sim, f).is_empty()

## Peoples led by the computer that have lost their last hearth and their last band scatter, whatever troops they had left.
static func bury(sim):
 for f in sim.players:
  if f.id < sim.humans or f.has("gone") or not sim.eliminated(f): continue
  f.gone = sim.turn
  for u in sim.troops(f.id): sim.units.erase(u)
  for o in sim.players:
   o.war.erase(f.id)
   o.allies.erase(f.id)
   if o.id != f.id and sim.met(o, f): sim.log_event(o.id, "%s has passed into history" % sim.label(f.id))
  f.war.clear()
  f.allies.clear()

# ---- hunting and gathering for a city
static func city_of(sim, u):
 if sim.world.tiles[u.at].owner != u.owner: return null
 for c in sim.towns(u.owner): if u.at in sim.territory(c): return c
 return null

## What a day on this tile brings home: {good: how much}. The same goods a resident would work it for.
static func spoils(sim, u):
 var t = sim.world.tiles[u.at]
 var f = sim.players[u.owner]
 var v = sim.Works.yields(sim, t, f)
 var out = {"Food": sim.food_yield(t) + v[0], "Industry": v[1], "Gold": v[2] if sim.has("Currency", f) else 0, "Culture": v[4]}
 var key = sim.shown_res(t, f)
 if key in sim.industry.RAW: out[key] = 1
 else: for k in sim.Planet.sources(t): out[k] = 1
 for k in out.keys(): if out[k] <= 0: out.erase(k)
 return out

static func words(out): return ", ".join(out.keys().map(func(k): return "+%d %s" % [out[k], k.to_lower()]))

## [what the order would do, whether it can be given, what it says about itself]
static func plan(sim, u):
 var t = sim.world.tiles[u.at]
 if sim.gathered(u.at): return ["Already gathered here", false, "This ground needs time to recover. Move on to fresh ground."]
 var heal = mini(100 - u.hp, sim.forage_heal(t))
 if heal > 0: return ["Hunt and gather to heal", true, "Heals %d HP from %d food on this tile. Takes the rest of the turn." % [heal, sim.food_yield(t)]]
 var c = city_of(sim, u)
 if c == null: return ["Hunt and gather", false, "The band is in full health. In your own territory it can gather for a city instead."] if u.hp >= 100 else ["Nothing to gather here", false, "No food on this tile."]
 var got = spoils(sim, u)
 if got.is_empty(): return ["Nothing to gather here", false, "This ground yields nothing."]
 return ["Gather for " + c.name, true, "Brings %s to %s. Takes the rest of the turn." % [words(got), c.name]]

static func gather(sim, u):
 var c = city_of(sim, u)
 if c == null: return "The band is in full health" if u.hp >= 100 else "Nothing to gather here"
 var got = spoils(sim, u)
 if got.is_empty(): return "Nothing to gather here"
 var f = sim.players[u.owner]
 var before = c.pop
 for k in got:
  match k:
   "Industry": c.prod += got[k]
   "Culture": sim.honor(f, got[k])
   _: sim.gain(f, k, got[k], c)
 u.mp = 0
 sim.world.tiles[u.at].gathered = sim.turn
 sim.act("gather")
 var tally = ""
 if got.has("Food"): tally = "   ·   %d%% of the way to the next resident" % roundi(100.0 * clampf(sim.Life.folk(c) + 0.5 - c.pop, 0.0, 1.0)) if c.pop == before else "   ·   a new resident arrives"
 sim.log_event(u.owner, "Hunted and gathered for %s   ·   %s%s" % [c.name, words(got), tally], u.at)
 return ""

# ---- what the hover box tells of a unit
static func state(sim, u):
 var out = []
 if u.has("trade"): out.append("On a trade route")
 if sim.Warfare.embarked(sim, u): out.append("Embarked")
 if u.get("fortified", false): out.append("On guard" if u.get("guard", false) else "Fortified")
 if u.get("defend", false) or u.get("patrol", -1) >= 0: out.append("Guards the sky")
 if u.owner == sim.active:
  if u.has("path"): out.append("On the way")
  if u.has("link"): out.append("Linked")
  if u.has("escort") and sim.Trade.ward(sim, u): out.append("Escorts a merchant")
  if not sim.supplied(u): out.append("On its stores" if sim.larder(u) else "No supply")
  if u.get("skip", -1) == sim.turn: out.append("Waits this turn")
 return out if out else ["Ready" if u.owner != sim.active or u.mp > 0 else "Has moved"]

## The size that two units of a kind would reach together, for the hover box, or [] when they cannot join.
static func merger(sim, mover, u):
 if mover == null or mover not in sim.units or mover.has("link") or not sim.Siege.fits_with(sim, mover, u): return []
 return ["Combine", "Together they become %s  ·  strength %d%% of one unit" % [sim.Siege.grown(u), roundi(sim.Siege.WEIGHT[int(u.force)] * 100)], Color("e8c46a")]

static func card(sim, group, mover):
 var u = group[0]
 var mine = u.owner == sim.active
 var rows = []
 var title = sim.unit_name(u)
 if title != u.kind and not title.begins_with(u.kind): rows.append(["Unit", sim.title(u.kind), null])
 rows.append(["Owner", "Yours" if mine else sim.label(u.owner) + ("  ·  at war with you" if u.owner in sim.p.war else ""), sim.tone(u.owner).lightened(0.35)])
 rows.append(["Health", "%d of 100" % u.hp, null])
 if sim.UNITS[u.kind][2] > 0: rows.append(["Strength", str(roundi(sim.Warfare.strength(sim, u))) + ("  ·  range %d" % sim.Warfare.reach(sim, u) if sim.Warfare.reach(sim, u) > 1 else ""), null])
 if mine: rows.append(["Moves", "%d of %d" % [u.mp, sim.pace(u)], null])
 rows.append(["Status", "  ·  ".join(state(sim, u)), null])
 for v in group.slice(1, 5): rows.append(["Also here", "%s  ·  %d HP" % [sim.unit_name(v), v.hp], null])
 if group.size() > 5: rows.append(["", "and %d more" % (group.size() - 5), null])
 return {"title": title, "rows": rows}

# ---- ships in space
## Another ship of the same kind and size that lies at the same place.
static func consort(sim, f, s):
 if s.to or not sim.Armada.warship(sim, s): return null
 for x in f.realm.get("fleet", []):
  if x != s and not x.to and x.at == s.at and x.scale == s.scale and x.unit.kind == s.unit.kind and x.unit.get("force", 1) == s.unit.get("force", 1) and s.unit.get("force", 1) < 4: return x
 return null

static func convoy(sim, f, s):
 var x = consort(sim, f, s)
 if x == null: return "No ship of the same kind and size here"
 s.unit.force = int(s.unit.get("force", 1)) + 1
 s.unit.hp = ceili((s.unit.hp + x.unit.hp) / 2.0)
 s.unit.xp = maxi(s.unit.get("xp", 0), x.unit.get("xp", 0))
 s.unit.rank = maxi(s.unit.get("rank", 0), x.unit.get("rank", 0))
 if x.get("spent", -1) == sim.turn: s.spent = sim.turn
 if s.has("tank") or x.has("tank"): s.tank = mini(s.get("tank", 0), x.get("tank", 0))
 f.realm.fleet.erase(x)
 sim.log_event(f.id, "%s formed at %s" % [sim.unit_name(s.unit), s.at])
 return ""
