extends RefCounted
## The bargaining table. A deal has two sides and the treaties sworn over them:
## {"give": {"goods": {name: amount}, "terms": [..]}, "take": {the same}, "pacts": [..]}
## "give" is what the one who proposes puts down, "take" what they want in return. A ruler weighs every item in
## gold, by what they lack, what they have too much of and how they feel, then agrees, names their price or walks out.

const PACTS = ["Make peace", "Embassy", "Trade pact", "Open borders", "Non-aggression", "Research pact", "Migration accord", "Defensive pact", "Alliance"]
## What a treaty is worth to the one asked, before they look at who is asking.
const WORTH = {"Make peace": 0, "Embassy": 4, "Trade pact": 14, "Open borders": 0, "Non-aggression": 6, "Research pact": 16, "Migration accord": 2, "Defensive pact": 4, "Alliance": 6}
## The regard each treaty asks for. Below it they want paying, and far below it nothing will do.
const REGARD = {"Make peace": -999, "Embassy": -20, "Trade pact": -10, "Open borders": 5, "Non-aggression": -5, "Research pact": 10, "Migration accord": 5, "Defensive pact": 18, "Alliance": 24}
const GOODS = {"Bronze": 14, "Steel": 20, "Components": 45, "Gold": 1}
const PATIENCE = 5
const Envoys = preload("res://src/envoys.gd")
## Whether one of the two comes from another star.
static func far(f, g): return f.has("folk") or g.has("folk")
static func pacts(sim, f, g): return Envoys.pacts(sim) if far(f, g) else PACTS

static func blank(): return {"give": {"goods": {}, "terms": []}, "take": {"goods": {}, "terms": []}, "pacts": []}
static func empty(d): return not d.pacts and not d.give.goods and not d.give.terms and not d.take.goods and not d.take.terms
static func flip(d): return {"give": d.take.duplicate(true), "take": d.give.duplicate(true), "pacts": d.pacts.duplicate()}

## Everything a people could lay on the table before another: goods with how much they hold, and terms.
const SPACE = {"Components": "Rocketry", "Helium-3": "Fusion Power", "Antimatter": "Interstellar Propulsion"}
static func goods(sim, f, g):
 if far(f, g): return Envoys.goods(sim, f)
 var out = []
 var money = sim.has("Currency", f) and sim.has("Currency", g)
 if money: out.append(["Gold", int(f.stock.get("Gold", 0))])
 for k in sim.industry.LEDGER + ["Components"]:
  if k == "Gold" or k in out: continue
  var need = {"Bronze": "Bronze", "Steel": "Steel", "Components": "Rocketry"}.get(k, sim.REVEAL.get(k, ""))
  if need and not sim.has(need, f): continue
  # What only the other worlds yield is not spoken of until both have learned to go and get it.
  if SPACE.has(k) and not (sim.has(SPACE[k], f) and sim.has(SPACE[k], g)): continue
  out.append([k, int(f.stock.get(k, 0))])
 return out

static func terms(sim, f, g):
 if far(f, g): return Envoys.terms(sim, f, g)
 var out = ["Maps"]
 for x in sim.players:
  if x.id in [f.id, g.id] or x.has("dormant") or not sim.towns(x.id) or not sim.met(f, x): continue
  if x.id in f.war: out.append("Peace with %d" % x.id)
  else: out.append("War on %d" % x.id)
 if sim.Intrigue.imposed(sim, f, g): out.insert(0, "Lift sanctions")
 for w in f.works: out.append("Work:" + w)
 for c in sim.towns(f.id): if not sim.is_capital(c) and not c.get("camp", false) and not c.has("holy"): out.append("City:%d" % c.at)
 return out

static func word(sim, t):
 if t.begins_with("War on "): return "War on " + sim.label(int(t.get_slice(" ", 2)))
 if t.begins_with("Peace with "): return "Peace with " + sim.label(int(t.get_slice(" ", 2)))
 if t.begins_with("Work:"): return t.trim_prefix("Work:")
 if t.begins_with("City:"):
  var c = sim.city_at(int(t.trim_prefix("City:")))
  return "The city of " + c.name if c else "A lost city"
 return {"Maps": "Your maps of the world"}.get(t, t)

static func short(sim, t): return word(sim, t).replace("Your maps of the world", "Maps").replace("The city of ", "")

## Why a treaty cannot be on this table, or "".
static func bar(sim, f, g, k, pacts = []):
 if far(f, g): return Envoys.bar(sim, f, g, k, pacts)
 var war = g.id in f.war
 var mine = sim.accords(f).get(g.id, [])
 if k == "Make peace": return "" if war else "You are not at war"
 if war and "Make peace" not in pacts: return "Make peace first"
 if k in mine or (k == "Alliance" and g.id in f.allies): return "Already agreed"
 match k:
  "Embassy": if not (sim.has("Writing", f) and sim.has("Writing", g)): return "Both peoples need Writing"
  "Trade pact": if not (sim.has("Trade", f) and sim.has("Trade", g)): return "Both peoples need Trade"
  "Alliance": pass
  _:
   if "Embassy" not in mine and "Embassy" not in pacts: return "Needs an embassy"
   if k == "Research pact" and not (sim.has("Scholasticism", f) and sim.has("Scholasticism", g)): return "Both peoples need Scholasticism"
 if "Sanctions" in mine and k == "Trade pact": return "Sanctions stand between you"
 return ""

## How the ruler g feels about f, from bitter to devoted.
static func mood(sim, g, f): return g.opinion[f.id] + (sim.Temperament.warmth(sim, g) if g.id >= sim.humans and not g.has("folk") else 0) - g.get("grudges", {}).get(f.id, 0.0)

## What so much of a good is worth to one who gains or loses it.
static func price(sim, g, k, n, losing):
 var each = float(GOODS.get(k, sim.industry.PRICES.get(k, 8)))
 if k == "Gold": return n * 1.0
 var held = g.stock.get(k, 0)
 var sum = 0.0
 for i in mini(n, 60):
  var at = held - i if losing else held + i
  sum += each * (1.7 if at < 4 else (1.1 if at < 14 else (0.75 if at < 40 else 0.45)))
 return sum

static func term_price(sim, g, f, t, losing):
 if far(f, g): return Envoys.term_price(sim, g, f, t, losing)
 # Open roads are worth what they carried. A ruler who closed them wants amends as well.
 if t == "Lift sanctions": return 8.0 + sim.Intrigue.trade_worth(sim, f, g) * 0.35 + maxf(0.0, -mood(sim, g, f)) * 1.6 if losing else sim.Intrigue.trade_worth(sim, g, f)
 if t == "Maps":
  var fresh = 0
  var mine = f.seen if not losing else g.seen
  var known = g.seen if not losing else f.seen
  for i in mine: if not known.has(i): fresh += 1
  return minf(40.0, 4.0 + fresh * 0.05) if not losing else 6.0 + minf(18.0, fresh * 0.03) + maxf(0.0, 8.0 - mood(sim, g, f))
 if t.begins_with("War on "):
  var foe = int(t.get_slice(" ", 2))
  if not losing: return 45.0 if foe in g.war else maxf(0.0, -g.opinion[foe] * 0.8)
  if foe in g.allies: return 9999.0
  var odds = float(sim.might(foe) + 10) / (sim.might(g.id) + 10)
  return clampf(50.0 + g.opinion[foe] * 1.5 + 60.0 * (odds - 0.7), 30.0, 900.0)
 if t.begins_with("Peace with "):
  var foe = int(t.get_slice(" ", 2))
  return 25.0 + 40.0 * clampf(float(sim.might(g.id) + 5) / (sim.might(foe) + 5), 0.2, 4.0) if losing else 15.0
 if t.begins_with("Work:"): return 130.0 if losing else 85.0
 if t.begins_with("City:"):
  var c = sim.city_at(int(t.trim_prefix("City:")))
  if c == null: return 0.0
  var v = 120.0 + 45.0 * c.pop + 18.0 * c.built.size()
  return v * (3.5 if losing else 0.8)
 return 0.0

## What the treaty is worth to g when f asks for it: below nothing when they must be paid to swear it.
static func pact_price(sim, g, f, k):
 if k == "Make peace" and far(f, g): return Envoys.peace_price(sim, g, f)
 if k == "Make peace":
  var mine = sim.might(g.id) + 5.0
  var theirs = sim.might(f.id) + 5.0
  var since = sim.turn - g.get("war_since", {}).get(f.id, sim.turn)
  return clampf(60.0 * (theirs / mine - 1.0), -140.0, 150.0) + 2.5 * since + 40.0 * g.get("weariness", 0.0) - 8.0
 var gap = REGARD[k] - mood(sim, g, f)
 if k == "Alliance" and g.war.any(func(x): return x in f.war): gap -= 20.0
 if gap > 30.0: return -9999.0
 return WORTH[k] - maxf(0.0, gap) * 2.2 + minf(8.0, maxf(0.0, -gap) * 0.25)

## What the whole deal is worth to g, who is asked. Above nothing they agree.
static func score(sim, g, f, d):
 var sum = 0.0
 for k in d.give.goods: sum += price(sim, g, k, d.give.goods[k], false)
 for t in d.give.terms: sum += term_price(sim, g, f, t, false)
 var lost = 0.0
 for k in d.take.goods: lost += price(sim, g, k, d.take.goods[k], true)
 for t in d.take.terms: lost += term_price(sim, g, f, t, true)
 # Friends round down, others want a little over.
 sum -= lost * clampf(1.12 + (0.24 * (sim.Temperament.part(g, "greed") - 0.5) if g.id >= sim.humans and not g.has("folk") else 0.0) - mood(sim, g, f) * 0.006, 0.85, 1.6)
 for k in d.pacts: sum += pact_price(sim, g, f, k)
 return sum

## Whether both sides can still do what the deal says.
static func check(sim, f, g, d):
 if empty(d): return "There is nothing on the table"
 # Nothing changes hands between enemies, unless it is part of making peace.
 if (g.id in f.war or f.id in g.war) and "Make peace" not in d.pacts: return "You cannot trade with a people you are at war with. Make peace first"
 for side in [[f, d.give], [g, d.take]]:
  for k in side[1].goods: if side[0].stock.get(k, 0) < side[1].goods[k]: return "%s cannot cover %d %s" % [sim.label(side[0].id), side[1].goods[k], k.to_lower()]
  for t in side[1].terms: if t not in terms(sim, side[0], g if side[0] == f else f): return "%s can no longer be promised" % word(sim, t)
 for k in d.pacts:
  var why = bar(sim, f, g, k, d.pacts)
  if why: return k + "   ·   " + why
 return ""

const YES = ["Agreed. Let it be written down.", "Done, and gladly.", "Fair. Bring the seals.", "We have a bargain."]
const PRICE = ["Not for that. This is my price.", "Close, but my treasurers would weep. Like this, perhaps.", "I would sooner agree to these terms.", "You ask much. Then so shall I."]
const NO = ["No. Not for anything you could carry here.", "You insult this court.", "We are finished with this subject.", "There is no price for that."]
const TIRED = "You have haggled long enough. Come back another day."

static func say(sim, list, g): return list[absi(hash([sim.turn, g.id, list.size(), g.get("parley", {}).get("n", 0)])) % list.size()]

## g answers f: [verdict, words, the deal as g would have it]. Verdicts: "yes", "counter", "no".
static func weigh(sim, f, g, d):
 var row = g.get("parley", {})
 if row.get("turn", -1) != sim.turn or row.get("with", -1) != f.id: row = {"turn": sim.turn, "with": f.id, "n": 0}
 g.parley = row
 if g.has("folk"): sim.Starfolk.row(sim, g.folk).parley = row
 var why = check(sim, f, g, d)
 if why: return ["no", why, d]
 if row.n >= PATIENCE: return ["no", TIRED, d]
 row.n += 1
 var s = score(sim, g, f, d)
 if s >= 0.0: return ["yes", say(sim, YES, g), d]
 if s < -1500.0 or (s < -260.0 and s < -3.0 * (f.stock.get("Gold", 0) + 60.0)):
  if far(f, g): sim.Starfolk.shift(sim, f, g.folk, -1)
  else: sim.shift(g, f.id, -1)
  return ["no", say(sim, NO, g), d]
 var c = fair(sim, f, g, d)
 if c == null: return ["no", say(sim, NO, g), d]
 return ["counter", say(sim, PRICE, g), c]

## The nearest deal to this one that g would sign, or null.
static func fair(sim, f, g, d):
 var c = d.duplicate(true)
 var ask = goods(sim, f, g)
 # First ask for more: gold, then whatever they themselves are short of.
 ask.sort_custom(func(a, b): return (0 if a[0] == "Gold" else g.stock.get(a[0], 0) + 1) < (0 if b[0] == "Gold" else g.stock.get(b[0], 0) + 1))
 for e in ask:
  if e[0] in c.take.goods: continue
  while score(sim, g, f, c) < 0.0 and c.give.goods.get(e[0], 0) < e[1]:
   var gap = -score(sim, g, f, c)
   var step = clampi(ceili(gap / (1.0 if e[0] == "Gold" else maxf(2.0, GOODS.get(e[0], sim.industry.PRICES.get(e[0], 8)) * 1.2))), 1, 40)
   c.give.goods[e[0]] = mini(e[1], c.give.goods.get(e[0], 0) + step)
  if score(sim, g, f, c) >= 0.0: return tidy(c)
 # Then give less.
 for k in c.take.goods.keys():
  while score(sim, g, f, c) < 0.0 and c.take.goods.get(k, 0) > 0: c.take.goods[k] -= maxi(1, int(c.take.goods[k] / 5.0))
  if score(sim, g, f, c) >= 0.0: return tidy(c)
 for t in c.take.terms.duplicate():
  c.take.terms.erase(t)
  if score(sim, g, f, c) >= 0.0: return tidy(c) if not empty(tidy(c)) and (c.take.goods.values().any(func(n): return n > 0) or c.take.terms or c.pacts) else null
 return null

static func tidy(c):
 for side in [c.give, c.take]: for k in side.goods.keys(): if side.goods[k] <= 0: side.goods.erase(k)
 return c

## "What would you give me for this?": g fills their own side as far as they are willing.
static func answer(sim, f, g, d):
 var c = d.duplicate(true)
 c.take = {"goods": {}, "terms": []}
 if empty(c): return overture(sim, f, g)
 if score(sim, g, f, c) < 0.0: return fair(sim, f, g, c)
 var pay = goods(sim, g, f)
 pay.sort_custom(func(a, b): return (999 if a[0] == "Gold" else a[1]) > (999 if b[0] == "Gold" else b[1]))
 var kinds = 0
 for e in pay:
  if e[0] in c.give.goods or kinds >= 3: continue
  var keep = 10 if e[0] == "Gold" else 4
  var n = 0
  for step in [25, 10, 5, 1]:
   while n + step <= e[1] - keep and n + step <= 400:
    c.take.goods[e[0]] = n + step
    if score(sim, g, f, c) < 0.0: break
    n += step
  if n > 0:
   c.take.goods[e[0]] = n
   kinds += 1
  else: c.take.goods.erase(e[0])
 if not c.take.goods and "Maps" not in c.give.terms:
  c.take.terms.append("Maps")
  if score(sim, g, f, c) < 0.0: c.take.terms.erase("Maps")
 return tidy(c)

## Rulers who care little for trade are too proud to ask.
static func pact_open(sim, g): return g.has("folk") or sim.Temperament.part(g, "trade") >= 0.4

## A deal g would like, seen from f's side of the table: something g is short of, paid with something it has.
static func overture(sim, f, g):
 var c = blank()
 var short_ = goods(sim, f, g).filter(func(e): return e[0] != "Gold" and e[1] >= 8 and g.stock.get(e[0], 0) < 6)
 var spare = goods(sim, g, f).filter(func(e): return e[1] >= (30 if e[0] == "Gold" else 12) and (e[0] == "Gold" or f.stock.get(e[0], 0) < 12))
 if g.id in f.war:
  c.pacts.append("Make peace")
  return c if score(sim, g, f, c) >= 0.0 else fair(sim, f, g, c)
 for k in ["Embassy", "Trade pact", "Research pact", "Open borders", "Defensive pact", "Alliance"]:
  if bar(sim, f, g, k) == "" and pact_price(sim, g, f, k) > 2.0 and c.pacts.size() < 1: c.pacts.append(k)
 # Nothing matters more to a trading people than a road that was closed to them.
 if not far(f, g) and sim.Intrigue.imposed(sim, f, g) and pact_open(sim, g):
  var plea = blank()
  plea.give.terms.append("Lift sanctions")
  plea = answer(sim, f, g, plea)
  if plea and plea.take.goods: return plea
 if short_ and spare:
  short_.sort_custom(func(a, b): return g.stock.get(a[0], 0) < g.stock.get(b[0], 0))
  c.give.goods[short_[0][0]] = mini(6, int(short_[0][1] / 2.0))
  var pay = spare[absi(hash([sim.turn, g.id])) % spare.size()][0]
  if pay != short_[0][0]:
   for n in range(1, 200):
    c.take.goods[pay] = n
    if n > g.stock.get(pay, 0) or score(sim, g, f, c) < 0.0:
     c.take.goods[pay] = n - 1
     break
 return null if empty(tidy(c)) or (c.give.goods and not c.take.goods and not c.pacts) else c

## Carry out what both have agreed.
static func seal(sim, f, g, d):
 var why = check(sim, f, g, d)
 if why: return why
 if far(f, g): return Envoys.seal(sim, f, g, d)
 for side in [[f, g, d.give], [g, f, d.take]]:
  var a = side[0]
  var b = side[1]
  for k in side[2].goods:
   sim.spend(a, k, side[2].goods[k])
   # Goods that change hands over the table are carried to the capital.
   sim.gain(b, k, side[2].goods[k], sim.capital(b.id))
  for t in side[2].terms: honor(sim, a, b, t)
 for k in PACTS: if k in d.pacts: swear(sim, f, g, k)
 var kind = 2 + mini(6, int((d.give.goods.size() + d.take.goods.size() + d.pacts.size())))
 sim.shift(f, g.id, kind)
 for pair in [[f, g], [g, f]]: sim.log_event(pair[0].id, "A bargain struck with %s   ·   %s" % [sim.label(pair[1].id), line(sim, d if pair[0] == f else flip(d))])
 sim.tally(f)
 sim.tally(g)
 for x in [f, g]: x.acts.deal = x.acts.get("deal", 0) + 1
 return ""

static func swear(sim, f, g, k):
 match k:
  "Make peace":
   f.war.erase(g.id)
   g.war.erase(f.id)
   sim.truce(f, g)
   sim.truce(g, f)
   sim.remember(g, f.id, -5.0, "Peace with " + sim.label(f.id))
   f.opinion[g.id] = maxf(f.opinion[g.id], -5)
   g.opinion[f.id] = f.opinion[g.id]
   sim.herald_peace(f, g.id)
   sim.herald_peace(g, f.id)
  "Alliance":
   if g.id not in f.allies: f.allies.append(g.id)
   if f.id not in g.allies: g.allies.append(f.id)
   sim.shift(f, g.id, 10)
  _:
   sim.sign_accord(f, g, k)
   if k == "Embassy":
    sim.see(f, g.home, 2)
    sim.see(g, f.home, 2)
   sim.shift(f, g.id, 4)

static func honor(sim, a, b, t):
 if t == "Maps": b.seen.merge(a.seen)
 elif t == "Lift sanctions": sim.Intrigue.lift(sim, a, b)
 elif t.begins_with("War on "):
  var was = sim.p
  sim.p = a
  sim.diplomacy(int(t.get_slice(" ", 2)), "Declare war")
  sim.p = was
 elif t.begins_with("Peace with "): swear(sim, a, sim.players[int(t.get_slice(" ", 2))], "Make peace")
 elif t.begins_with("Work:"):
  var w = t.trim_prefix("Work:")
  a.works.erase(w)
  b.works.append(w)
  sim.legends[w] = b.id
 elif t.begins_with("City:"):
  var c = sim.city_at(int(t.trim_prefix("City:")))
  if c:
   c.stock = {} if not c.has("stock") else c.stock
   c.owner = b.id
   sim.recount()
   c.job = ""
   c.queue = []
   c.loyalty = 60.0
   sim.claim_land()
   sim.refresh_vision(b)
   sim.refresh_vision(a)

static func side_line(sim, s): return ", ".join(s.goods.keys().map(func(k): return "%d %s" % [s.goods[k], k.to_lower()]) + s.terms.map(func(t): return short(sim, t)))
static func line(sim, d):
 var out = []
 if d.pacts: out.append(", ".join(d.pacts))
 if d.give.goods or d.give.terms: out.append("you give " + side_line(sim, d.give))
 if d.take.goods or d.take.terms: out.append("you receive " + side_line(sim, d.take))
 return "   ·   ".join(out)
