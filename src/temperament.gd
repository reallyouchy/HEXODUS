extends RefCounted
## How each ruler deals with the world. A character sets how readily they fight, whether they keep the forms of war,
## how much a bargain must pay, whether they work in the shadows and how soon they forgive. What a ruler admires
## in others comes on top. History decides both unless the campaign says otherwise.

## name: [war, honour, greed, guile, trade, forgiveness, warmth, what to expect]
const KINDS = {
"Conqueror": [0.95, 0.45, 0.5, 0.35, 0.4, 0.4, -9, "Wants land and takes it from whoever looks weak"],
"Raider": [0.85, 0.15, 0.7, 0.75, 0.3, 0.3, -11, "Strikes without warning, at merchants first"],
"Schemer": [0.5, 0.25, 0.6, 0.95, 0.6, 0.35, -2, "Smiles at court and pays others to do harm"],
"Opportunist": [0.65, 0.3, 0.7, 0.55, 0.6, 0.55, -4, "Joins the strong and turns on the weak"],
"Merchant": [0.2, 0.6, 0.85, 0.4, 1.0, 0.7, 6, "Hates closed roads and pays well to open them"],
"Builder": [0.25, 0.7, 0.45, 0.2, 0.65, 0.65, 3, "Would rather raise walls and wonders than armies"],
"Scholar": [0.15, 0.75, 0.35, 0.25, 0.7, 0.75, 7, "Values learning and those who share it"],
"Zealot": [0.7, 0.6, 0.4, 0.3, 0.35, 0.2, -5, "Loyal to the faithful and slow to forgive"],
"Guardian": [0.4, 0.95, 0.35, 0.15, 0.5, 0.35, 0, "Keeps every oath and never forgets a wrong"],
"Diplomat": [0.25, 0.85, 0.45, 0.3, 0.75, 0.75, 6, "Gathers friends and treaties"],
"Peacemaker": [0.03, 0.95, 0.25, 0.05, 0.75, 1.0, 11, "Goes to war only when wronged"],
"Isolationist": [0.2, 0.7, 0.4, 0.15, 0.2, 0.5, -1, "Wants to be left alone"]}
const PARTS = ["war", "honour", "greed", "guile", "trade", "forgive"]

## What a ruler admires: [what pleases them, what they say of those who have it, and of those who lack it]
const VALUES = {
"Arms": ["strong armies", "Respects your army", "Scorns your weak army"],
"Peace": ["peoples at peace", "Admires your peace", "Dislikes your wars"],
"Oaths": ["kept oaths", "Trusts your word", "Remembers your broken faith"],
"Commerce": ["busy trade routes", "Admires your merchants", "Thinks little of your trade"],
"Wonders": ["wonders of the world", "Admires your wonders", "Finds your cities plain"],
"Learning": ["science", "Admires your scholars", "Finds you backward"],
"Faith": ["their own faith", "Shares your faith", "Distrusts your faith"],
"Realm": ["neighbours who stay small", "Is easy with your borders", "Fears your growing realm"],
"Freedom": ["free peoples", "Honours your freedom", "Hates that you rule over others"]}

## One line for each people in Rules.CIVS, in the same order: how its ruler is remembered.
const HISTORY = [
["Schemer", "Commerce"], ["Conqueror", "Arms"], ["Merchant", "Faith"], ["Guardian", "Oaths"], ["Builder", "Realm"], ["Schemer", "Learning"], ["Diplomat", "Oaths"], ["Raider", "Arms"],
["Diplomat", "Freedom"], ["Conqueror", "Arms"], ["Zealot", "Faith"], ["Guardian", "Freedom"], ["Builder", "Wonders"], ["Builder", "Realm"], ["Peacemaker", "Peace"], ["Conqueror", "Commerce"],
["Schemer", "Commerce"], ["Conqueror", "Arms"], ["Conqueror", "Realm"], ["Isolationist", "Freedom"], ["Zealot", "Learning"], ["Guardian", "Oaths"], ["Conqueror", "Wonders"], ["Diplomat", "Faith"],
["Guardian", "Freedom"], ["Opportunist", "Learning"], ["Raider", "Freedom"], ["Scholar", "Learning"], ["Opportunist", "Realm"], ["Peacemaker", "Oaths"], ["Schemer", "Freedom"], ["Zealot", "Wonders"],
["Opportunist", "Arms"], ["Zealot", "Faith"], ["Scholar", "Learning"], ["Conqueror", "Realm"], ["Conqueror", "Learning"], ["Diplomat", "Oaths"], ["Builder", "Wonders"], ["Builder", "Faith"],
["Isolationist", "Realm"], ["Builder", "Oaths"], ["Builder", "Arms"], ["Scholar", "Wonders"], ["Guardian", "Arms"], ["Conqueror", "Realm"], ["Opportunist", "Arms"], ["Zealot", "Commerce"],
["Merchant", "Commerce"], ["Scholar", "Peace"], ["Raider", "Commerce"], ["Merchant", "Learning"], ["Guardian", "Freedom"], ["Zealot", "Faith"], ["Raider", "Freedom"], ["Diplomat", "Freedom"],
["Builder", "Commerce"], ["Conqueror", "Wonders"], ["Diplomat", "Oaths"], ["Opportunist", "Learning"], ["Merchant", "Faith"], ["Diplomat", "Wonders"], ["Builder", "Peace"], ["Zealot", "Learning"],
["Conqueror", "Faith"], ["Diplomat", "Realm"], ["Merchant", "Peace"], ["Guardian", "Faith"], ["Builder", "Faith"], ["Conqueror", "Oaths"], ["Opportunist", "Commerce"]]

## What a seat can be set to in a new campaign.
static func choices(): return ["Historic", "Random"] + KINDS.keys()

static func past(civ): return HISTORY[civ] if civ < HISTORY.size() else ["Diplomat", "Peace"]

## Settle who a ruler is when the campaign begins. A historic ruler carries no mark at all.
static func cast(f, pick, s):
 if pick == "Random":
  var rng = RandomNumberGenerator.new()
  rng.seed = hash([s, f.id, "character"])
  f.persona = KINDS.keys()[rng.randi() % KINDS.size()]
  f.values = VALUES.keys()[rng.randi() % VALUES.size()]
 elif KINDS.has(pick): f.persona = pick

static func kind(f): return f.get("persona", past(f.civ)[0])
static func values(f): return f.get("values", past(f.civ)[1])
static func part(f, k): return KINDS[kind(f)][PARTS.find(k)]
static func warmth(sim, f): return KINDS[f.persona][6] if f.has("persona") else sim.TEMPER[sim.root(f.civ)]
static func about(f): return "%s. Admires %s" % [KINDS[kind(f)][7], VALUES[values(f)][0]]

## Whether f finds in g what they admire: 1, 0 or -1.
static func regard(sim, f, g):
 var wars = g.war.filter(func(i): return i < sim.players.size()).size()
 match values(f):
  "Arms":
   var ratio = float(sim.might(g.id)) / maxf(1.0, sim.might(f.id))
   return 1 if ratio >= 0.9 else (-1 if ratio < 0.4 else 0)
  "Peace": return 1 if wars == 0 else -1
  "Oaths": return -1 if sim.turn - g.get("faithless", -99) < 40 else (1 if sim.accords(g).values().any(func(r): return r.size() > 1) else 0)
  "Commerce":
   var n = g.get("lanes", []).filter(func(l): return l.partner != g.id).size()
   return 1 if n >= 2 else (-1 if n == 0 and sim.has("Trade", g) and sim.turn > 60 else 0)
  "Wonders": return 1 if sim.towns(g.id).any(func(c): return c.built.any(func(b): return b in sim.WONDERS)) else 0
  "Learning":
   var gap = g.tech.size() - f.tech.size()
   return 1 if gap >= -1 else (-1 if gap < -6 else 0)
  "Faith": return 0 if not f.faith or not g.faith else (1 if f.faith == g.faith else -1)
  "Realm":
   var gap = sim.towns(g.id).size() - sim.towns(f.id).size()
   return -1 if gap >= 2 else (1 if gap <= 0 else 0)
  "Freedom": return -1 if sim.players.any(func(o): return o.get("overlord", -1) == g.id) else 1
 return 0

static func verdict(sim, f, g):
 var n = regard(sim, f, g)
 return VALUES[values(f)][1 if n > 0 else 2] if n else ""
