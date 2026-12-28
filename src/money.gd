extends RefCounted
## Money of a people's own. Until Fiat Currency everyone pays in gold. After it a people mints a currency with a
## name, a sign and one strength. It passes from hand to hand like a faith or a culture: every city's residents
## keep their savings in some coin, their own or a neighbour's, and the exchange rate follows the size of the
## economy behind it, how widely it is held and how much gold backs it.
const NEED = "Fiat Currency"
const SIGNS = ["$", "€", "£", "¥", "₹", "₩", "₿", "₺", "₽", "₴", "ƒ", "₡"]
const BOONS = {
"Trade coin": ["Merchants bring home a fifth more", "Trade"],
"Easy credit": ["Everything bought costs 12% less", "Economy"],
"Reserve coin": ["Every foreign city that saves in it pays you 3 a turn", "Gold"],
"Sound money": ["The exchange rate never falls below par", "Fortify"],
"Common purse": ["+4 loyalty a turn where most people save in it", "Citizen"]}
const NAMES = {"Egypt": "Pound", "Macedon": "Drachma", "Mali": "Dinar", "Inca": "Sol", "Tang": "Yuan", "Norse": "Krone", "Persia": "Daric", "Japan": "Yen", "Aztec": "Peso", "Rome": "Denarius", "Maurya": "Rupee", "Mongolia": "Tögrög", "England": "Pound", "Zulu": "Rand", "France": "Franc", "United States": "Dollar", "Franks": "Denier", "Ottomans": "Lira", "Mughals": "Rupee", "Russia": "Ruble", "Korea": "Won", "Byzantium": "Solidus", "Prussia": "Mark", "Castile": "Real", "Brazil": "Real", "Portugal": "Escudo", "Netherlands": "Guilder", "Israel": "Shekel", "Poland": "Zloty", "Sweden": "Krona", "Denmark": "Krone", "Siam": "Baht", "Hungary": "Forint", "Morocco": "Dirham", "Georgia": "Lari", "Austria": "Schilling", "Athens": "Drachma", "Sparta": "Obol", "Qin": "Banliang", "Khmer": "Riel", "Aksum": "Birr", "Carthage": "Shekel", "Babylon": "Shekel", "Sumer": "Shekel", "Akkad": "Shekel", "Assyria": "Mina", "Abbasids": "Dinar", "Ayyubids": "Dinar"}

static func ready(sim, f): return sim.has(NEED, f) and not f.get("coin", {})
static func issued(f): return not f.get("coin", {}).is_empty()
static func boon(f, k): return f.get("coin", {}).get("boon", "") == k
static func suggest(sim, f): return NAMES.get(sim.RULERS[sim.root(f.civ)][0], "Crown")

static func mint(sim, f, name, sign, strength):
 if not ready(sim, f): return "Learn %s first" % NEED
 name = name.strip_edges()
 if not name: return "Name it first"
 if strength not in BOONS: return "Choose its strength"
 f.coin = {"name": name.left(14), "sign": sign, "boon": strength, "rate": 1.0, "past": [1.0], "since": sim.turn}
 for c in sim.towns(f.id): c.coin = {f.id: maxi(1, ceili(c.pop * 0.5))}
 for o in sim.players: sim.log_event(o.id, "%s issues its own currency, the %s" % [sim.label(f.id), f.coin.name])
 return ""

## What money is called in this people's books.
static func unit(f): return f.coin.name if issued(f) else "Gold"
static func sum(f, n):
 if not issued(f): return "%d gold" % n
 return "%s%d" % [f.coin.sign, n]

static func rate(f): return f.get("coin", {}).get("rate", 1.0)
## One of f's coins in the coins of g.
static func cross(f, g): return rate(f) / maxf(0.01, rate(g))

## Whose money most people in a city keep, or -1 while they still trust gold alone.
static func lead(c):
 var best = -1
 for id in c.get("coin", {}): if c.coin[id] * 2 > c.pop and (best < 0 or c.coin[id] > c.coin[best]): best = id
 return best

static func users(sim, f): return sim.cities.filter(func(c): return lead(c) == f.id)

## Work a rate out from what stands behind it.
static func strength(sim, f):
 var pop = 0
 var made = 0
 for c in sim.towns(f.id):
  pop += c.pop
  made += c.built.size()
 return 10.0 + pop * 1.5 + made + sqrt(maxf(0.0, f.stock.Gold + f.bank)) * 1.2 + 4.0 * users(sim, f).size() + 5.0 * f.routes.size() - 25.0 * f.get("weariness", 0.0) - 12.0 * f.war.size()

static func turn(sim, f):
 if sim.has(NEED, f) and not issued(f) and f.id >= sim.humans: mint(sim, f, suggest(sim, f), SIGNS[f.civ % SIGNS.size()], BOONS.keys()[(f.civ + f.id) % BOONS.size()])
 if not issued(f): return
 var all = sim.players.filter(func(o): return issued(o) and sim.towns(o.id))
 var mean = 0.0
 for o in all: mean += strength(sim, o)
 mean /= maxf(1.0, all.size())
 var goal = clampf(pow(maxf(0.1, strength(sim, f)) / maxf(1.0, mean), 0.6), 0.4, 2.5) if all.size() > 1 else 1.0
 if boon(f, "Sound money"): goal = maxf(goal, 1.0)
 f.coin.rate = snappedf(lerpf(f.coin.rate, goal, 0.25), 0.001)
 f.coin.past.append(f.coin.rate)
 if f.coin.past.size() > 24: f.coin.past.pop_front()
 # It spreads at home by habit and abroad along the roads merchants keep.
 for c in sim.towns(f.id):
  if not c.has("coin"): c.coin = {}
  sim.spread(c, "coin", f.id, 1 + int(f.coin.rate > 1.05))
  if boon(f, "Common purse") and lead(c) == f.id: c.loyalty = minf(100.0, c.get("loyalty", 100.0) + 4.0)
 if (sim.turn + f.id) % 3 == 0:
  for r in sim.Trade.running(sim, f):
   var to = sim.city_at(r.trade.to)
   if to and to.owner != f.id and to.owner < sim.players.size():
    var host = sim.players[to.owner]
    if sim.has("Currency", host) and f.coin.rate >= rate(host):
     if not to.has("coin"): to.coin = {}
     sim.spread(to, "coin", f.id, 1)

## Gold a people gains or loses each turn to whose money is used where.
static func flow(sim, f):
 var sum_ = 0
 for c in sim.cities:
  var id = lead(c)
  if id < 0 or id == c.owner: continue
  if id == f.id: sum_ += 1 + int(c.pop / 4.0) + 3 * int(boon(f, "Reserve coin"))
  elif c.owner == f.id and not sim.Ledger.member(sim, f): sum_ -= 1 + int(c.pop / 5.0)
 return sum_

## A strong currency buys more, a weak one less.
static func dear(f, n):
 n *= 1.0 + f.get("inflation", 0.0) / 100.0
 if not issued(f): return maxi(1, roundi(n))
 return maxi(1, roundi(n * (0.88 if boon(f, "Easy credit") else 1.0) / clampf(rate(f), 0.75, 1.4)))
