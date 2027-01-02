extends "res://src/rules.gd"
const Life = preload("res://src/livelihood.gd")
const Almanac = preload("res://src/almanac.gd")
const Planet = preload("res://src/planet.gd")
const Knowledge = preload("res://src/knowledge.gd")
const Industry = preload("res://src/industry.gd")
const StarSystem = preload("res://src/system.gd")
const Galaxy = preload("res://src/galaxy.gd")
const Hazards = preload("res://src/disasters.gd")
const Statecraft = preload("res://src/statecraft.gd")
const Weather = preload("res://src/weather.gd")
const Interstellar = preload("res://src/interstellar.gd")
const Cosmos = preload("res://src/cosmos.gd")
const Civics = preload("res://src/civics.gd")
const Works = preload("res://src/works.gd")
const Wildlife = preload("res://src/wildlife.gd")
const Hordes = preload("res://src/hordes.gd")
const Patrons = preload("res://src/patrons.gd")
const Economy = preload("res://src/economy.gd")
const Society = preload("res://src/society.gd")
const Clans = preload("res://src/clans.gd")
const Emblems = preload("res://src/emblems.gd")
const Warfare = preload("res://src/warfare.gd")
const Faiths = preload("res://src/religion.gd")
const Trade = preload("res://src/trade.gd")
const Saves = preload("res://src/saves.gd")
const Taxes = preload("res://src/taxes.gd")
const Market = preload("res://src/market.gd")
const Instead = preload("res://src/instead.gd")
const Treasures = preload("res://src/treasures.gd")
const Strata = preload("res://src/strata.gd")
const Perils = preload("res://src/perils.gd")
const Strike = preload("res://src/strike.gd")
const Descent = preload("res://src/descent.gd")
const Doom = preload("res://src/doom.gd")
const Armada = preload("res://src/armada.gd")
const Townships = preload("res://src/townships.gd")
const Muster = preload("res://src/muster.gd")
const Bands = preload("res://src/bands.gd")
const Siege = preload("res://src/siege.gd")
const Governors = preload("res://src/governors.gd")
const Boons = preload("res://src/boons.gd")
const Gifts = preload("res://src/gifts.gd")
const Creeds = preload("res://src/creeds.gd")
const Stewards = preload("res://src/stewards.gd")
const Standing = preload("res://src/standing.gd")
const Highways = preload("res://src/highways.gd")
const Greats = preload("res://src/greats.gd")
const Sparks = preload("res://src/sparks.gd")
const Lines = preload("res://src/lines.gd")
const Rival = preload("res://src/rival.gd")
const Expanse = preload("res://src/expanse.gd")
const Projects = preload("res://src/projects.gd")
const Loyalty = preload("res://src/loyalty.gd")
const Colonies = preload("res://src/colonies.gd")
const Realms = preload("res://src/realms.gd")
const Groundworks = preload("res://src/groundworks.gd")
const Heavens = preload("res://src/heavens.gd")
const Parley = preload("res://src/parley.gd")
const Heraldry = preload("res://src/heraldry.gd")
const Money = preload("res://src/money.gd")
const Climate = preload("res://src/climate.gd")
const Temperament = preload("res://src/temperament.gd")
const Intrigue = preload("res://src/intrigue.gd")
const Ledger = preload("res://src/ledger.gd")
const Stocks = preload("res://src/stocks.gd")
const Scenario = preload("res://src/scenario.gd")
const Seasons = preload("res://src/seasons.gd")
var society = Society.new()
## Infrastructure by name: [discovery, what it does].
var RURAL = Works.INFRA.keys().reduce(func(d, k): d[k] = [Works.INFRA[k].tech, Works.INFRA[k].note]; return d, {})
var ties = Interstellar.new()
var cosmos = Cosmos.new()
var skies = Weather.new()
var statecraft = Statecraft.new()
var congress = {}
var hazards = Hazards.new()
var system = StarSystem.new()
const Marvels = preload("res://src/marvels.gd")
const Starkinds = preload("res://src/starkinds.gd")
const Aliens = preload("res://src/aliens.gd")
const Starfolk = preload("res://src/starfolk.gd")
const Shadows = preload("res://src/shadows.gd")
const Agents = preload("res://src/agents.gd")
const Tempests = preload("res://src/tempests.gd")
const Finds = preload("res://src/finds.gd")
const Outset = preload("res://src/outset.gd")
const Nature = preload("res://src/nature.gd")
const Names = preload("res://src/names.gd")
## The worlds of other stars, worked out when somebody first looks.
var suns = {}
func sky(name):
 var i = galaxy.find(name)
 if i < 0 or i == galaxy.home: return system
 if not suns.has(name):
  suns[name] = StarSystem.new()
  suns[name].foreign(galaxy.systems[i], world.world_seed)
 return suns[name]
## The star system a body belongs to. Every world but ours carries the name of its star.
func sky_of(place):
 if place == "Star" or system.find(place): return system
 return sky(place.get_slice(" ", 0))
func star_of(place):
 var s = sky_of(place)
 return galaxy.systems[galaxy.home].name if s.own else s.star.name
var galaxy = Galaxy.new()
## Its stars are laid out the first time anyone looks inside.
func enter_galaxy(gal):
 var i = cosmos.find(gal)
 if i <= 0 or gal in galaxy.entered: return
 galaxy.enter(gal, cosmos.galaxies[i].kind, world.world_seed)
 if not options.has("inside"): options.inside = []
 if gal not in options.inside: options.inside.append(gal)
 Starfolk.muster(self)
var industry = Industry.new()
var world = Planet.new()
var lore = Knowledge.new()
var players = []
var units = []
## Roaming animals, apart from any people's units.
var beasts = []
var cities = []
var posts = []
var legends = {}
var wonders = {}
var active = 0
var humans = 1
var turn = 1
var winner = -1
## Per-turn snapshots for the end-of-game replay: [turn, owner bytes, stats per player].
var history = []
var win_path = ""
## Great people who appeared this turn, by unit id, for their arrival scene.
var arrivals = []
var ending = ""
## Great works finished since the last screen, as [people, work], for their unveiling scene.
var unveiled = []
var p
func _init(): lore.keeper = weakref(self)

## Stores. Gold is the one thing a whole people holds in common. Every other material lies in the city that dug,
## cut or bought it, in c.stock, and is spent there. f.stock keeps the count of all of them, for show and for
## discoveries. A people with no city carries the goods of its last camp in u.pack, until it founds another. Food is
## never stored: each city's surplus feeds its own growth, turn by turn.
func held(f, k): return f.stock.get(k, 0)

func unload(u, c):
 var pack = u.get("pack", {})
 for k in pack: gain(players[u.owner], k, pack[k], c)
 u.erase("pack")

## What a city can put its hands on.
func at_hand(c, k): return players[c.owner].stock.get("Gold", 0) if k == "Gold" else c.get("stock", {}).get(k, 0)

## Count a people's stores again. The band's goods go to the first city that can hold them.
func tally(f):
 var mine = towns(f.id)
 if mine: for u in units: if u.owner == f.id and u.has("pack"): unload(u, nearest(f, u.at))
 var pack = f.get("pack", {})
 if mine.is_empty() and pack:
  # Without a city, common goods go on the shoulders of a band.
  for u in units:
   if u.owner != f.id or u.kind not in ["Hunter-gatherer", "Settler", "Colonist"]: continue
   if not u.has("pack"): u.pack = {}
   for k in pack: if pack[k] > 0: u.pack[k] = u.pack.get(k, 0) + pack[k]
   f.pack = {}
   pack = f.pack
   break
 if mine and pack:
  var c = capital(f.id)
  if c == null: c = mine[0]
  if not c.has("stock"): c.stock = {}
  for k in pack: c.stock[k] = c.stock.get(k, 0) + pack[k]
  f.pack = {}
  pack = f.pack
 for k in f.stock: if k != "Gold": f.stock[k] = pack.get(k, 0)
 for c in mine: for k in c.get("stock", {}): f.stock[k] = f.stock.get(k, 0) + c.stock[k]
 if mine: return
 for u in units: if u.owner == f.id: for k in u.get("pack", {}): if k != "Food": f.stock[k] = f.stock.get(k, 0) + u.pack[k]

## Set what a people holds of one good, all of it in the capital or on the band's shoulders.
func stash(f, k, n):
 if k == "Gold":
  f.stock.Gold = n
  return
 var mine = towns(f.id)
 for c in mine: c.get("stock", {}).erase(k)
 f.pack = f.get("pack", {})
 f.pack.erase(k)
 for u in units: if mine.is_empty() and u.owner == f.id and u.has("pack"): u.pack.erase(k)
 var c = capital(f.id)
 if c == null and mine: c = mine[0]
 if c:
  if not c.has("stock"): c.stock = {}
  c.stock[k] = n
 else: f.pack[k] = n
 f.stock[k] = n

func tally_all(): for f in players: tally(f)

## A camp that strikes carries its goods to the nearest sister, or back on the band's shoulders.
func carry_off(c):
 var f = players[c.owner]
 var goods = c.get("stock", {})
 c.stock = {}
 var next = null
 for o in towns(f.id): if o != c and (next == null or world.near(o.at, c.at) < world.near(next.at, c.at)): next = o
 if next == null: if not f.has("pack"): f.pack = {}
 if next and not next.has("stock"): next.stock = {}
 var into = next.stock if next else f.pack
 for k in goods: into[k] = into.get(k, 0) + goods[k]

## How much one city can cart to a sister each turn.
func cart(f): return 2 + 2 * int(has("Wheel", f)) + 3 * int(has("Steam Engine", f)) + 5 * int(has("Aviation", f))

## Sister cities share what they can spare. A city short of something for the work in hand, or whose people have
## called for it, is sent some each turn by the nearest city that has more than it needs.
func haul(f):
 var mine = towns(f.id)
 if mine.size() < 2: return
 for c in mine:
  if Siege.besieged(self, c): continue
  var want = {}
  for k in [c.job] + c.get("queue", []).slice(0, 1):
   if not k or paid(c, k): continue
   var short = lacking(c, k)
   for m in short: want[m] = maxi(want.get(m, 0), short[m])
  for m in c.get("waits", {}): want[m] = maxi(want.get(m, 0), c.waits[m] - at_hand(c, m))
  for m in c.get("calls", {}): want[m] = maxi(want.get(m, 0), 12 - at_hand(c, m))
  for m in want:
   if want[m] <= 0 or m == "Gold": continue
   var best = null
   for o in mine:
    if o == c or at_hand(o, m) < 2 or o.get("calls", {}).has(m) or Siege.besieged(self, o): continue
    if best == null or world.near(o.at, c.at) < world.near(best.at, c.at): best = o
   if best == null: continue
   var n = mini(want[m], mini(cart(f), at_hand(best, m) - 1))
   move_goods(best, c, m, n)
   c.came = c.get("came", {})
   c.came[m] = [n, best.name, turn]

func move_goods(from, to, k, n):
 n = mini(n, at_hand(from, k))
 if n <= 0: return 0
 from.stock[k] -= n
 if not to.has("stock"): to.stock = {}
 to.stock[k] = to.stock.get(k, 0) + n
 if from.owner != to.owner:
  players[from.owner].stock[k] = maxi(0, players[from.owner].stock.get(k, 0) - n)
  players[to.owner].stock[k] = players[to.owner].stock.get(k, 0) + n
 return n

func nearest(f, at):
 var best = null
 for c in towns(f.id): if best == null or world.near(c.at, at) < world.near(best.at, at): best = c
 return best

func gain(f, k, n, c = null):
 if k == "Food":
  if c: feed(c, n)
  return
 f.stock[k] = f.stock.get(k, 0) + n
 if k == "Gold": return
 if c == null or c.get("owner", -1) != f.id: c = capital(f.id)
 if c == null:
  var mine = towns(f.id)
  if mine: c = mine[0]
 if c:
  if not c.has("stock"): c.stock = {}
  c.stock[k] = c.stock.get(k, 0) + n
 else:
  if not f.has("pack"): f.pack = {}
  f.pack[k] = f.pack.get(k, 0) + n

## Food from beyond a city's own fields, such as game or a merchant's load, counts at once: see Life.store. Whoever it brings is
## there straight away.
func feed(c, n):
 var before = c.pop
 Life.store(c, n)
 if c.pop == before: return
 shifts.clear()
 work_cache.clear()

## Harvests fail for a while: floods, raids and turmoil.
func blight(c, turns): c.drought = maxi(c.get("drought", 0), turns)

## Paid from the city named first. What it cannot cover, and what no city is named for, comes from the fullest stores.
func spend(f, k, n, c = null):
 n = mini(n, f.stock.get(k, 0))
 if n <= 0: return
 f.stock[k] -= n
 if k == "Gold": return
 if c and c.get("stock", {}).has(k):
  var part = mini(n, c.stock[k])
  c.stock[k] -= part
  n -= part
 if n > 0 and f.get("pack", {}).get(k, 0) > 0:
  var part = mini(n, f.pack[k])
  f.pack[k] -= part
  n -= part
 if towns(f.id).is_empty():
  for u in units:
   if n <= 0: return
   if u.owner != f.id or not u.has("pack"): continue
   var part = mini(n, u.pack.get(k, 0))
   if part <= 0: continue
   n -= part
   u.pack[k] -= part
   if u.pack[k] <= 0: u.pack.erase(k)
   if u.pack.is_empty(): u.erase("pack")
 while n > 0:
  var best = null
  for o in towns(f.id): if at_hand(o, k) > (at_hand(best, k) if best else 0): best = o
  if best == null: return
  var part = mini(n, best.stock[k])
  best.stock[k] -= part
  n -= part

## Older campaigns held one stockpile in common, and the oldest kept goods that are no longer made.
const RETIRED = {"Hides": "Wood", "Tools": "Iron", "Machinery": "Steel", "Fuel": "Oil", "Electronics": "Aluminium", "Natural gas": "Oil"}
func share_stores():
 for c in cities:
  if c.has("stock"): c.stock.erase("Food")
  for k in ["Gas well", "Gas plant"]:
   c.job = c.job.replace(k, k.replace("Gas", "Oil"))
   c.queue = c.get("queue", []).map(func(q): return q.replace(k, k.replace("Gas", "Oil")))
 for f in players:
  f.stock.erase("Food")
  for k in RETIRED:
   if f.stock.has(k): f.stock[RETIRED[k]] = f.stock.get(RETIRED[k], 0) + f.stock[k]
   f.stock.erase(k)
  if not f.has("pack"):
   # The old common store is dealt out: half to the capital, the rest shared round.
   f.pack = {}
   var mine = towns(f.id)
   for k in f.stock:
    if k == "Gold" or f.stock[k] <= 0: continue
    var each = int(f.stock[k] / (2.0 * mine.size())) if mine.size() > 1 else 0
    for c in mine if each else []:
     if not c.has("stock"): c.stock = {}
     c.stock[k] = c.stock.get(k, 0) + each
    f.pack[k] = int(f.stock[k]) - each * mine.size()
  f.erase("prices")
 tally_all()
 for t in world.tiles:
  if t.res == "Natural gas": t.res = "Oil"
  if t.res == "Gems": t.res = Works.GEMS[absi(hash(t.p)) % Works.GEMS.size()]
  if t.improvement in ["Gas well", "Gas plant"]: t.improvement = t.improvement.replace("Gas", "Oil")
 for u in units:
  if not u.has("trade"): continue
  for part in ["cargo", "sent", "got"]:
   for k in u.trade.get(part, {}).keys():
    if RETIRED.has(k):
     u.trade[part][RETIRED[k]] = u.trade[part].get(RETIRED[k], 0) + u.trade[part][k]
     u.trade[part].erase(k)

## Work orders are plain names, except improvements, which carry their tile: "Farm@412".
func order_name(k): return k.get_slice("@", 0)
func order_site(k): return int(k.get_slice("@", 1)) if "@" in k else -1

## Materials an order needs on top of labor.
## A farm takes labor alone: a camp on bare plains has no wood and nobody to fetch it, and must still be able to settle.
const RURAL_BILL = {"Farm": {}, "Airport": {"Steel": 3, "Stone": 3}, "Pasture": {"Wood": 2}, "Camp": {"Wood": 1}, "Plantation": {"Wood": 2}, "Mine": {"Wood": 2}, "Quarry": {"Wood": 2}, "Lumber mill": {"Wood": 1, "Stone": 1}, "Fishing boats": {"Wood": 2}, "Fish trap": {"Wood": 1}, "Moai": {"Stone": 3}, "Mulberry grove": {"Wood": 2}, "Canal garden": {"Wood": 1, "Stone": 1}, "Reef islet": {"Stone": 2}, "Pearl bank": {"Wood": 2}, "Gold dredge": {"Wood": 2, "Stone": 1}, "Platform mound": {"Wood": 1, "Stone": 1}, "Windmill": {"Wood": 2, "Stone": 1}, "Fort": {"Stone": 3}, "Sky dome": {}, "Sea wall": {"Stone": 3, "Steel": 1}, "Oil well": {"Steel": 1}, "Power lines": {"Copper": 1}, "Water main": {"Stone": 1}, "Stone road": {"Stone": 1}, "Road": {"Stone": 2}, "Highway": {"Stone": 1, "Oil": 1}, "Levee": {}, "Floodwall": {"Stone": 2}}
const MADE = ["Bronze", "Steel", "Aluminium", "Components", "Uranium"]
const MOUNTED = ["Horseman", "Knight", "MountedBow", "Chariot", "Companion", "Mandekalu"]
const MOTORED = ["Armor", "Plane", "Jet", "Destroyer"]
var bills = {}
func bill(k):
 k = order_name(k)
 if bills.has(k): return bills[k]
 var out = {}
 if Projects.ROWS.has(k): out = Projects.ROWS[k][3].duplicate()
 elif k in UNITS:
  var d = UNITS[k]
  # Gatherers live off the land they walk, so a new band costs nothing but the time to raise it.
  # A merchant sets out with the goods of others, and costs nothing but the time as well.
  # Settlers take nothing along but themselves: the city gives up a resident.
  if k in ["Hunter-gatherer", "Merchant", "Settler"]:
   bills[k] = out
   return out
  # An axe is one copper head on whatever stick lies nearest.
  if k == "Axemen":
   bills[k] = {"Copper": 1}
   return bills[k]
  out[d[5]] = 1 + int(d[1] / (45.0 if d[5] in MADE else 20.0)) + 2 * int(k == "Colonist")
  if d[7] == "Sea": out[d[5]] += 1
  elif d[7] in ["Land", "Siege"] and d[5] in ["Copper", "Iron", "Bronze"]: out["Wood"] = 1
  if d[6] in MOUNTED and k not in ["Camel archer", "Hospitaller"]: out["Horses"] = 1
  if d[6] in MOTORED or k == "Helicopter": out["Oil"] = 1
  if d[7] == "Siege" and d[5] != "Steel": out["Stone"] = 2
  if Instead.for_hire(self, k): out = {}
 elif k in BUILD:
  var d = BUILD[k]
  var era = address(d[0])[0]
  var n = 1 + int(d[1] / 12.0)
  if era < 2: out = {"Wood": n}
  elif era < 6: out = {"Wood": ceili(n * 0.5), "Stone": ceili(n * 0.6)}
  elif era < 10: out = {"Wood": ceili(n * 0.35), "Stone": ceili(n * 0.6), "Iron": 1 + int(n / 4.0)}
  elif era < 11: out = {"Stone": ceili(n * 0.6), "Steel": 1 + int(n / 5.0)}
  else: out = {"Stone": ceili(n * 0.4), "Steel": 2, "Aluminium": 1}
  if k in WONDERS: out["Stone"] = out.get("Stone", 0) + 2 + int(d[1] / 20.0)
  if k in ["Foundry", "Factory", "Refinery", "Electronics plant"]: out = {"Stone": 4, "Iron": 2, "Wood": 2}
 elif k in Works.INFRA:
  out = RURAL_BILL.get(k, {}).duplicate()
  out.merge(Works.INFRA[k].get("cost", {}), true)
 bills[k] = out
 return out

## What the stockpile still lacks for an order.
## What an order takes from the stores of this city. Mending something broken takes half.
func bill_here(c, k):
 if c.owner < players.size() and Creeds.spared(self, players[c.owner], k): return {}
 var need = bill(k)
 if not Instead.repairs(self, c, k): return need
 need = need.duplicate()
 for m in need: need[m] = ceili(need[m] / 2.0)
 return need

func lacking(c, k):
 var out = {}
 var need = bill_here(c, k)
 for m in need:
  var have = at_hand(c, m)
  if have < need[m]: out[m] = need[m] - have
 return out

func settle_bill(c, k):
 var need = bill_here(c, k)
 for m in need: spend(players[c.owner], m, need[m], c)

func bill_text(k, sep = ", ", c = null):
 var need = bill_here(c, k) if c else bill(k)
 if need.is_empty() and Instead.for_hire(self, k): return "For gold alone"
 return sep.join(need.keys().map(func(m): return "%d %s" % [need[m], m.to_lower()]))

## Materials are handed over the moment an order joins the queue. An order given up returns them.
func paid(c, k): return c.get("paid", {}).get(k, 0) > 0
func pay_order(c, k):
 if not lacking(c, k).is_empty(): return false
 settle_bill(c, k)
 if not c.has("paid"): c.paid = {}
 c.paid[k] = c.paid.get(k, 0) + 1
 return true

func use_paid(c, k):
 c.paid[k] -= 1
 if c.paid[k] <= 0: c.paid.erase(k)

func refund(c, k):
 if not paid(c, k): return
 use_paid(c, k)
 var need = bill(k)
 for m in need: gain(players[c.owner], m, need[m], c)

## Give up the order in hand (-1) or one further down the queue.
func cancel_order(c, i = -1):
 var k = c.job if i < 0 else c.queue[i]
 if not k: return
 refund(c, k)
 if i < 0:
  c.job = ""
  c.waiting = 0
  next_in_queue(c)
 else: c.queue.remove_at(i)

## Make this now, in place of everything that was ordered. Work done on the others is kept for when they are ordered again.
func order_only(k, c):
 var old = ([c.job] if c.job else []) + c.get("queue", [])
 var had = k in old
 if not had and not can_queue(k, c): return false
 if had: old.erase(k)
 c.queue = []
 c.job = k if had else ""
 c.waiting = 0
 for x in old: refund(c, x)
 return true if had else enqueue(k, c)

## Move an order to another place in line. The order in hand has place 0.
func move_order(c, from, to):
 var line = ([c.job] if c.job else []) + c.get("queue", [])
 if from < 0 or from >= line.size(): return
 var k = line.pop_at(from)
 line.insert(clampi(to, 0, line.size()), k)
 if line[0] != c.job: c.waiting = 0
 c.job = line[0]
 c.queue = line.slice(1)

## Gold that would bring the missing materials in from the market.
func import_price(c, k):
 var short = lacking(c, k)
 var total = 0
 for m in short: total += ceili(short[m] * industry.price(players[c.owner], m) * 1.5)
 return total

func import_missing(c, k):
 var f = players[c.owner]
 var cost_g = import_price(c, k)
 if not has("Currency", f) or cost_g > f.stock.Gold: return false
 f.stock.Gold -= cost_g
 var short = lacking(c, k)
 for m in short: gain(f, m, short[m], c)
 return true

## Orders that newer knowledge has replaced: [discovery that ends them, what follows].
const OBSOLETE = {"Mercenary": ["Steel", "Soldiers of fortune"], "Privateer": ["Steel", "Commerce raider"], "Buccaneer sloop": ["Steel", "Commerce raider"], "Barbary corsair": ["Steel", "Commerce raider"],
 "Watermill": ["Electricity", "Factory"], "Stable": ["Internal Combustion", ""], "Granary": ["Electricity", ""], "Amphitheater": ["Telecommunications", "Theater"], "Sawmill": ["Electricity", "Factory"], "Camp": ["Electricity", ""], "Windmill": ["Electricity", "Wind farm"],
 "Workshop": ["Automation", "Factory"], "Bathhouse": ["Electricity", "Hospital"], "Barracks": ["Rocketry", ""], "Market": ["Fiat Currency", "Stock exchange"], "Foundry": ["Nanobots", ""], "Broadcast tower": ["Social Media", ""], "Refinery": ["Fusion Power", ""],
 "Standing stone": ["Writing", ""], "Stone alignment": ["Writing", ""], "Stone circle": ["Religion", ""], "Coal plant": ["Fusion Power", "Fusion plant"], "Oil plant": ["Fusion Power", "Fusion plant"], "Oil well": ["Antimatter", ""], "Lumber mill": ["Nanobots", ""], "Road": ["Artificial Gravity", "Highway"],
 "Garden": ["Botany", "Park"], "Guild hall": ["Mechanization", "Factory"], "Manor": ["Mechanization", ""], "Aqueduct": ["Pharmacology", "Hospital"], "Monument": ["Telecommunications", "Museum"], "Library": ["Internet", "Research lab"],
 "Observatory": ["Reusable Heavy-Lift Spacecraft", "Research lab"], "Laboratory": ["Quantum Computing", "Quantum lab"], "Research lab": ["Superintelligent Systems", "Quantum lab"], "Fort": ["Rocketry", ""],
 "Papyrus house": ["Printing Press", "University"], "Scriptorium": ["Printing Press", "Theater"], "Murex dye works": ["Chemistry", ""], "Printing quarter": ["Internet", "Research lab"]}
## The last age in which a people still raises these.
const LAST_AGE = {"Earth mound": 3, "Earth tomb": 3, "Platform mound": 8, "Moai": 8, "Apollo Program": 12}
## A wonder is begun in its own age and the three after it, and none after the Stellar Age.
const WONDER_SPAN = 3
var last_ages = {}
func last_age(k):
 if last_ages.is_empty():
  for w in WONDERS: last_ages[w] = mini(lore.nodes[BUILD[w][0]].age + WONDER_SPAN, 13)
  last_ages.merge(LAST_AGE, true)
 return last_ages.get(k, -1)
var successors = {}
func successor(k):
 if not successors.has(k): successors[k] = find_successor(k)
 return successors[k]

func find_successor(k):
 if OBSOLETE.has(k): return OBSOLETE[k]
 # A leader's own building goes out of use with the common one it stands for.
 if Instead.WORKS.has(k): return OBSOLETE.get(Instead.WORKS[k], ["", ""])
 if k not in UNITS or k in CIVIL: return ["", ""]
 if Instead.for_hire(self, k): return ["", ""]
 var then = Lines.next(self, k)
 return [UNITS[then][0], then] if then else ["", ""]
func obsolete(k, f = null):
 var last = last_age(k)
 if last >= 0: return (f if f else p).age > last and not Scenario.wants(self, k)
 if k in UNITS and UNITS[k][7] == "Space": return Armada.heir(self, f if f else p, k) != ""
 if k in UNITS and not OBSOLETE.has(k): return not Instead.for_hire(self, k) and Lines.heir(self, k, f) != ""
 var by = successor(k)[0]
 return by != "" and has(by, f)

## Behind the times: nobody begins it any more. What is paid for is still finished, and what lies broken is still mended.
func outdated(k, c):
 if not obsolete(k): return false
 return k in UNITS or not (paid(c, k) or Instead.repairs(self, c, k))
func mendable(k, id): return not LAST_AGE.has(k) and world.tiles[id].get("broken", "") == k
## Until when a structure or a wonder can be begun, and what follows it: ["the end of the Iron Age", ""], or ["Electricity", "Factory"].
func until(k):
 var last = last_age(k)
 return ["the end of the %s Age" % AGES[last], ""] if last >= 0 else successor(k)
## What a unit of this people would be retrained as today: the newest of its line, whatever lies between.
func heir(k, f = null):
 if k in UNITS and UNITS[k][7] == "Space": return Lines.heir(self, k, f)
 return "" if k not in UNITS or k in CIVIL or not obsolete(k, f) else (successor(k)[1] if OBSOLETE.has(k) else Lines.heir(self, k, f))
## The structures that go out of use with a technology.
func ends(name): return OBSOLETE.keys().filter(func(k): return OBSOLETE[k][0] == name and k not in UNITS)

func upgrade_price(u):
 var next = heir(u.kind, players[u.owner])
 return maxi(8, 2 * (item_cost(next) - item_cost(u.kind) / 2)) * int(pow(2, u.get("force", 1) - 1)) if next else 0
func upgrade_check(u):
 var next = heir(u.kind)
 if not next or not has(UNITS[next][0]): return "Nothing newer to train them as"
 if world.tiles[u.at].owner != u.owner: return "Return to your own territory first"
 if not has("Currency"): return "Requires Currency"
 if p.stock.Gold < upgrade_price(u): return "Costs %d gold" % upgrade_price(u)
 return ""
func upgrade(u):
 var why = upgrade_check(u)
 if why: return why
 p.stock.Gold -= upgrade_price(u)
 var next = heir(u.kind)
 log_event(p.id, "%s retrained as %s" % [unit_name(u), next])
 u.kind = next
 u.mp = 0
 return ""
## Rulers who wear another ruler's face in a scenario: {their key: the face}.
var faces = {}
## The rulers whose looks a scenario lends a second time, for the seats behind the end of the table.
var lent = []
func root(civ): return civ if civ < RULERS.size() else lent[civ - RULERS.size()]
var offers = []
var speed = 1
var uid = 0
var sandbox = false
## New-game options. civs: leader per seat; difficulty scales AI output; victories lists enabled paths.
const DEFAULTS = {"civs": [0, 1, 2, 3], "difficulty": 1, "turn_limit": 540, "span": 600, "win_age": 12, "begin": 0, "victories": ["Domination", "Cultural", "Religious", "Economic", "Scientific", "Diplomatic"], "reveal": false, "map": {}, "disasters": 1, "minors": 8, "true_time": false, "aliens": true, "outset": 0, "spread": 0, "home_look": 0, "ports": 2, "corsairs": 1}
var options = DEFAULTS.duplicate(true)

func setup(s, civ, human_count, pace = 1, opts = {}):
 reset_routes()
 options = DEFAULTS.duplicate(true)
 options.merge(opts, true)
 # A limit without a word about the length of the ages is the length of the whole calendar, as it always was.
 if opts.has("turn_limit") and not opts.has("span"): options.erase("span")
 options.even = true
 options.erase("finds")
 options.campaign = Saves.new_id()
 Scenario.rename(self)
 Strata.bind(self)
 # Two city states for every people, unless the players asked for another number.
 if not opts.has("minors"): options.minors = Clans.share(opts.civs.size() if opts.has("civs") else 4)
 congress = {}
 skies.fronts = []
 hazards.live = []
 hazards.recent = []
 society.warming = 0.0
 history = []
 if not opts.has("civs"): options.civs = [civ, (civ + 1) % 4, (civ + 2) % 4, (civ + 3) % 4]
 var seats = options.civs.size()
 if options.map.get("type", "") == "terra":
  if options.has("scenario"): pass
  elif options.map.get("tsl", true):
   var berths = Clans.berths(self, s, options.civs, options.map, int(options.minors), human_count, options.true_time, options.get("pool", []))
   options.waiting = berths.waiting
   options.minors = berths.minors
   options.map.bag = {"order": berths.order, "names": berths.names}
   options.map.homes = berths.homes
   options.map.waits = berths.waits
   options.map.placed = true
  else:
   for k in ["homes", "placed", "bag", "waits"]: options.map.erase(k)
 options.map = options.map.duplicate(true)
 options.map.start_civs = options.civs.map(root)
 options.map.seats = seats
 options.map.lands = Clans.lands(Clans.roll(s, int(options.minors), 10 * options.map.freq * options.map.freq + 2 if options.map.has("freq") else 10 * int(pow(4, options.map.get("depth", 4))) + 2, options.get("pool", [])))
 options.map.minors = options.map.lands.size()
 if options.get("pool", []): options.minors = mini(int(options.minors), options.pool.size())
 options.map.states = mini(int(options.minors), Clans.STATES.size())
 if Planet.Pace.on: await world.generate(s, options.map)
 else: world.generate(s, options.map)
 # The drawing is in the land now, and no save has to carry it.
 if options.map.has("paint"):
  options.map.erase("paint")
  options.map.drawn = true
 # The real Earth has the real planets round it. Campaigns begun before that keep the worlds they know.
 options.sol = options.map.get("type", "earth") == "terra"
 system.generate(s, options.sol)
 suns.clear()
 galaxy.aliens = options.get("aliens", true)
 galaxy.generate(s)
 cosmos.generate(s)
 humans = human_count
 speed = pace
 for i in seats:
  var index = options.civs[i]
  var start = world.starts[i]
  if world.waterway(start):
   # A people opens on the bank, not in the river.
   for j in world.rings(start, 6):
    if not world.waterway(j) and not world.hallowed(j) and world.tiles[j].kind not in ["Mountains", "Volcano"] and j not in world.starts:
     start = j
     world.starts[i] = j
     break
  # Rivers and climate settle after the starts are chosen, so check for wood and stone once more.
  world.provision(start)
  var blank = []
  # One opinion for every people, city state and clan in the world.
  blank.resize(maxi(32, seats + int(options.minors) + 32))
  blank.fill(0)
  p = {"id": i, "civ": index, "age": 0, "tech": ["Hunting & Gathering"], "hailed": [], "target": "Stone Tools", "knowledge": 0, "progress": {}, "acts": {}, "influence": 0.0, "heritage": 0.0, "stock": {"Gold": 0, "Wood": 0, "Stone": 0, "Horses": 0, "Copper": 0, "Bronze": 0, "Iron": 0, "Steel": 0, "Coal": 0, "Oil": 0, "Uranium": 0, "Aluminium": 0, "Components": 0}, "gov": "", "lock": 0, "swapped": 0, "policies": [], "trad": {}, "faith": "", "mark": "", "site": "", "holy": "", "belief": [], "works": [], "people": [], "routes": [], "opinion": blank, "war": [], "allies": [], "bank": 0, "tourism": 0, "victories": 0, "projects": [], "seen": {}, "vision": {}, "events": [], "home": start, "quests": [], "space": {"missions": [], "sites": {}, "probed": {}}, "stars": {"voyages": [], "colonies": {}, "probed": {}}}
  players.append(p)
  var worn = options.get("hues", {}).get(index, [])
  if worn: p.hues = worn.duplicate()
  if i < options.get("characters", []).size(): Temperament.cast(p, options.characters[i], s)
  spawn(i, "Hunter-gatherer", start)
  see_unit(p, units.back())
  if options.reveal:
   for j in world.tiles.size(): p.seen[j] = true
 Clans.setup(self, int(options.minors))
 claim_land()
 Works.lay_veins(self, true)
 if options.true_time: true_time()
 # Nobody is turned away for want of a homeland: they wait, and come as soon as history has room for them.
 for f in players:
  if f.id < humans or f.civ not in options.get("waiting", []) or f.has("dormant"): continue
  f.dormant = turn + WAIT
  units = units.filter(func(u): return u.owner != f.id)
 Boons.reserve(self)
 Scenario.begin(self)
 # A campaign that begins in a later age finds its peoples settled before the climate of that age is laid over the land.
 var late = int(options.begin) > 0 or int(options.outset) > 0
 if not late: Climate.Epochs.dawn(self)
 Wildlife.populate(self)
 # On a small island there is nowhere to run, so no beast of prey waits beside the first fire of a people that begins on one.
 for f in players:
  if root(f.civ) in Planet.ISLANDERS: beasts = beasts.filter(func(b): return Wildlife.KINDS[b.kind][5] != "hunt" or world.near(b.at, f.home) > 5.0)
 active = 0
 p = players[0]
 Outset.begin(self)
 if late: Climate.Epochs.dawn(self)

## With true-time starts a people enters history when it did in ours. The game opens in the first
## player's own era; those who come later arrive with what the world already knows.
const ERA = {"Mansur": 1549, "Quanah": 1700, "Lincoln": 1789, "Darius": -522, "Timur": 1370, "MariaTheresa": 976, "Samudragupta": 319, "Rajaraja": 848, "Tamar": 1008, "Casimir": 966, "Askia": 1000, "Gustavus": 970, "Cnut": 936, "Ram": 1238, "Otto": 962, "Stephen": 895, "Conqueror": 911, "David": -1010, "Cleopatra": -3100, "Amanirenas": -2500, "WuZetian": -2000, "Pakal": -2000, "Tomyris": -900, "Augustus": -753, "Alexander": -808, "Cyrus": -550, "Ashoka": -322, "Nobunaga": 188, "Kamehameha": 400, "Mansa": 1235, "Harald": 872, "Elizabeth": 927, "Napoleon": 843, "Genghis": 1206, "Moctezuma": 1325, "Pachacuti": 1200, "Shaka": 1709, "Washington": 1607, "Charlemagne": 481, "Saladin": 1171, "Suleyman": 1299, "Akbar": 1526, "Bolivar": 1499, "Catherine": 862, "Boudicca": -800, "Sejong": 918, "Gajah": 1293, "Hiawatha": 1142, "Nzinga": 1390, "Justinian": 330, "Frederick": 1525, "Isabella": 711, "Harun": 750, "Sargon": -2334, "Ashurbanipal": -2025, "Gilgamesh": -3500, "Nebuchadnezzar": -626, "Jayavarman": 802, "Kupe": 950, "Hammurabi": -1894, "Ramses": -1550, "Pericles": -800, "Leonidas": -900, "QinShiHuang": -770, "Julius": -509, "Ezana": -50, "Dido": -814, "PedroII": 1500, "Attila": 370, "JohnII": 1139, "William": 1100}
func true_time():
 var years = players.map(func(f): return ERA.get(CIVS[f.civ][6], -3000))
 # Two rulers of one people are never on the map together. The earlier of them leads it from its first year, and the
 # later takes over in the year of their own.
 var hour = func(f): return Scenario.HOUR.get(CIVS[f.civ][6], 9999)
 for f in players:
  var kin = players.filter(func(e): return e != f and CIVS[e.civ][0] == CIVS[f.civ][0] and hour.call(e) < hour.call(f))
  if kin.is_empty(): continue
  var e = kin[0]
  years[e.id] = mini(years[e.id], years[f.id])
  years[f.id] = hour.call(f)
  if f.id == 0 and humans == 1:
   # The player waits for that year, and the seat is led by the earlier ruler until then.
   options.crown = {"civ": f.civ, "turn": turn_of(years[0]), "hues": f.get("hues", []), "persona": f.get("persona", ""), "values": f.get("values", "")}
   enthrone(f, e)
   years[0] = years[e.id]
   years[e.id] = 99999
   e.unborn = true
   humans = 0
   options.observe = true
  else: f.heir = e.id
 # A lone player whose people come late watches the world grow until their hour strikes.
 var watch = (humans == 1 or options.has("crown")) and players.size() > 1
 var opens = years.min() if watch else years.slice(0, humans).min()
 # A few generations of grace lets the first people settle before its neighbors arrive.
 turn = maxi(1, turn_of(opens) - (6 if range(maxi(1, humans)).any(func(i): return years[i] == opens) else 0))
 for f in players:
  if f.get("unborn", false):
   f.dormant = turn + 100000
   units = units.filter(func(u): return u.owner != f.id)
  elif (watch or f.id >= humans) and turn_of(years[f.id]) - (6 if f.id < humans else 0) > turn:
   f.dormant = turn_of(years[f.id]) - (6 if f.id < humans else 0)
   units = units.filter(func(u): return u.owner != f.id)
  else: inherit(f)
 # A city state is founded in its own year too. Until then its ground is open country.
 for q in posts:
  if q.type != "Envoy": continue
  var due = turn_of(Clans.FOUNDED.get(q.label, -3000))
  if due > turn: Clans.sleep(q, due)
 if posts.any(func(q): return q.has("due")): claim_land()
 if players[0].has("dormant"): refresh_vision(players[0])

## Give a people the discoveries of the present age.
func inherit(f):
 var age = age_at(turn)
 for name in lore.order:
  if lore.nodes[name].age < age and name not in f.tech: f.tech.append(name)
 f.age = maxi(f.age, age)
 if age > 1:
  for k in ["Wood", "Stone", "Copper", "Iron"]: gain(f, k, 3 * age)
  f.stock.Gold += 12 * age
  # Whoever arrives late walks on ground that others have camped on.
  var ground = world.patch(f.home, 5).filter(func(i): return not world.tiles[i].water and not world.tiles[i].has("natural_id") and world.tiles[i].kind in ["Plains", "Hills"])
  for n in mini(3, ground.size()):
   var i = ground[absi(hash([world.world_seed, f.id, n])) % ground.size()]
   var old = Strata.layer(self, "Forgotten camp" if n < 2 else "Lost town", -1, 1 if n < 2 else 3, "abandoned long ago", maxi(0, turn - 90), 0 if n < 2 else 3, "home")
   old.turn = turn - 60
   Strata.lay(self, i, old)
  if "Agriculture" in f.tech:
   for u in troops(f.id): if u.kind == "Hunter-gatherer": u.kind = "Settler"
   spawn(f.id, "Merchant" if "Trade" in f.tech else "Settler", Siege.berth(self, f.id, "Settler", f.home))
   spawn(f.id, "Spearmen" if age < 6 else "Crossbowmen", Siege.berth(self, f.id, "Spearmen", f.home))

## A ruler takes the seat of another of the same people, with its towns, troops, treaties and debts.
func enthrone(seat, from):
 seat.civ = from.civ
 for k in ["hues", "persona", "values"]:
  if from.get(k): seat[k] = from[k]
  else: seat.erase(k)

## The player's own hour, when the seat they looked after is led by another ruler until then.
func crown_due():
 if not options.has("crown") or turn < options.crown.turn: return
 var f = players[0]
 enthrone(f, options.crown)
 options.erase("crown")
 shut_eyes()
 options.observe = false
 humans = 1
 options.entered = turn
 # Whatever became of the people meanwhile, the player gets a start.
 if not f.has("dormant") and not towns(0) and not troops(0): awaken(f)
 for o in players: if o != f and not o.has("dormant"): log_event(o.id, "%s now leads %s" % [CIVS[f.civ][1], CIVS[f.civ][0]])

func awaken(f):
 if f.has("heir"):
  var e = players[f.heir]
  # A people led by a player keeps its ruler for as long as it lives.
  var alive = not e.has("dormant") and (towns(e.id) or troops(e.id))
  if alive:
   if e.id >= humans:
    enthrone(e, f)
    for o in players: if not o.has("dormant"): log_event(o.id, "%s now leads %s" % [CIVS[e.civ][1], CIVS[e.civ][0]])
   f.dormant = turn + 100000
   f.unborn = true
   return
 if f.id < maxi(1, humans):
  options.entered = turn
  if not options.reveal: f.seen.clear()
 f.vision.clear()
 var at = f.home
 var free = func(i): return i >= 0 and world.tiles[i].owner < 0 and not crowded(i) and unit_at(i) == null
 if options.map.has("placed") and not free.call(at):
  # Another place that people truly held. With none of them free it never enters history, unless a player waits for it.
  for h in [HOMELANDS[root(f.civ)]] + Planet.Earth.SECOND.get(RULERS[root(f.civ)][6], []):
   if free.call(world.home_tile(h)):
    at = world.home_tile(h)
    break
  if not free.call(at):
   # A city of its old lands that is tired of its rulers opens the gates to it.
   var c = ripe(f)
   if c: return rise_in(f, c)
   if f.id >= maxi(1, humans):
    f.dormant = turn + WAIT
    return
 f.erase("dormant")
 if world.tiles[at].owner >= 0 or city_at(at):
  var ring = world.rings(at, 14)
  for j in ring:
   var t = world.tiles[j]
   if not t.water and t.owner < 0 and not world.hallowed(j) and t.kind not in ["Mountains", "Volcano"] and not t.get("navigable", false) and unit_at(j) == null:
    at = j
    break
 f.home = at
 spawn(f.id, "Hunter-gatherer", at)
 inherit(f)
 for o in players: if o != f and not o.has("dormant"): log_event(o.id, "A new people has entered history: %s" % CIVS[f.civ][0])

## Turns before a people that found no room looks again.
const WAIT = 5
## How far from its homelands a people still counts a city as its own, in degrees.
const OLD_LANDS = 12.0
func old_lands(f): return [HOMELANDS[root(f.civ)]] + Planet.Earth.SECOND.get(RULERS[root(f.civ)][6], [])
## The least loyal city in the historic lands of a people, or null. A free city has no ruler to be loyal to and goes first.
## Nobody loses their capital this way.
func ripe(f):
 var near = cos(deg_to_rad(OLD_LANDS))
 var homes = old_lands(f).map(func(h): return world.from_latlon(h[0], h[1]))
 var best = null
 var least = Loyalty.UNREST
 for c in cities + posts.filter(func(q): return q.type == "Free" and not q.get("fallen", false)).map(func(q): return q.city):
  var loose = c not in cities
  if not homes.any(func(v): return world.tiles[c.at].p.dot(v) > near): continue
  if not loose and (is_capital(c) or c.owner == f.id or c.pop < 2 or turn < c.get("born", 0) + 10): continue
  var l = -1.0 if loose else float(c.get("loyalty", 100.0))
  if l < least:
   least = l
   best = c
 return best
func rise_in(f, c):
 var loose = posts.filter(func(q): return q.type == "Free" and not q.get("fallen", false) and is_same(q.city, c))
 var old = loose[0].get("from", -1) if loose else c.owner
 if loose.is_empty():
  Loyalty.secede(self, c)
  loose = posts.filter(func(q): return q.type == "Free" and not q.get("fallen", false) and is_same(q.city, c))
 f.erase("dormant")
 f.erase("unborn")
 f.home = c.at
 Loyalty.join(self, loose[0], f.id)
 # They were its people all along.
 c.culture = {f.id: c.pop}
 c.taken = -99
 inherit(f)
 seat()
 redraw_borders()
 refresh_vision(f)
 for o in players: if not o.has("dormant"): log_event(o.id, "%s rises for %s%s, and a new people has entered history" % [c.name, CIVS[f.civ][0], " against %s" % label(old) if old >= 0 and old != f.id else ""], c.at)

## The calendar runs from the last ice age to the stars, slowing as history quickens. Every age has the same share of it:
## AGE_TURNS turns in an ordinary game, 600 in all. Campaigns begun before 0.66 keep the calendar they were begun with.
const AGE_TURNS = 40
const CALENDAR = [[0 / 15.0, -12000], [1 / 15.0, -10000], [2 / 15.0, -8000], [3 / 15.0, -5000], [4 / 15.0, -3300], [5 / 15.0, -1200], [6 / 15.0, 500], [7 / 15.0, 1000], [8 / 15.0, 1300], [9 / 15.0, 1500], [10 / 15.0, 1760], [11 / 15.0, 1970], [12 / 15.0, 2060], [13 / 15.0, 2300], [14 / 15.0, 2700], [15 / 15.0, 3000]]
const OLD_CALENDAR = [[0.0, -12000], [0.0708, -10000], [0.1333, -8000], [0.1958, -5000], [0.2625, -3300], [0.35, -1200], [0.4375, 500], [0.5125, 1000], [0.5833, 1300], [0.6458, 1500], [0.7125, 1760], [0.7833, 1970], [0.8416, 2060], [0.9, 2300], [0.9541, 2700], [1.0, 3000]]
## The name of the length of this game.
const LENGTHS = preload("res://src/saves.gd").LENGTHS
func length(): return preload("res://src/saves.gd").length(options)
func calendar(): return CALENDAR if options.get("even", false) else OLD_CALENDAR
func span():
 var limit = options.get("span", options.get("turn_limit", 320))
 return float(limit if limit > 0 else options.get("years", 320))
## Whether this is a story, with a pace and a calendar of its own.
func told(): return Scenario.on(self) and not Scenario.flows(options.scenario)
## How long this game is against an ordinary one.
func breadth(): return 1.0 if Scenario.on(self) else span() / (600.0 if options.get("even", false) else 480.0)
## The turns the calendar gives to one age.
func age_length(): return span() / 15.0
func year(at = -1):
 if Scenario.on(self): return Scenario.date_at(options.scenario, turn if at < 0 else at).year
 var f = clampf((turn if at < 0 else at) / span(), 0.0, 4.0)
 for k in range(1, calendar().size()):
  if f <= calendar()[k][0] or k == calendar().size() - 1:
   var a = calendar()[k - 1]
   var b = calendar()[k]
   return roundi(lerpf(a[1], b[1], (f - a[0]) / (b[0] - a[0])))
 return 0
func turn_of(y):
 if Scenario.on(self): return Scenario.turn_of(options.scenario, {"year": y})
 for k in range(1, calendar().size()):
  if y <= calendar()[k][1]:
   var a = calendar()[k - 1]
   var b = calendar()[k]
   return maxi(1, int(span() * lerpf(a[0], b[0], float(y - a[1]) / (b[1] - a[1]))))
 return int(span())
func age_at(at):
 if Scenario.on(self): return players.reduce(func(a, f): return maxi(a, f.age), 0)
 for k in range(calendar().size() - 1, -1, -1): if at / span() >= calendar()[k][0]: return mini(k, AGES.size() - 1)
 return 0
## The turn on which the calendar comes to an age. An accelerated game comes to it sooner.
func age_opens(k): return ceili(calendar()[clampi(k, 0, AGES.size() - 1)][0] * span() / float(speed))
func date():
 if Scenario.on(self): return Scenario.say(options.scenario, turn)
 var y = year()
 var step = 100 if y < -3000 else (10 if y < 1500 else 1)
 y = int(y / float(step)) * step
 return "%s BCE" % spaced(-y) if y < 0 else ("%d CE" % maxi(1, y) if y < 1000 else str(y))
func spaced(n): return str(n) if n < 10000 else "%d,%03d" % [n / 1000, n % 1000]

func beast_at(id): return Wildlife.at(self, id)

## Tiles promised to buildings and wonders still under construction, by name.
func reserved(owner):
 var out = {}
 for c in towns(owner):
  for k in c.get("sites", {}):
   if k == c.job or k in c.get("queue", []): out[c.sites[k]] = k
 return out

func log_event(who, msg, at = -1):
 if who < maxi(1, humans): note(who, msg, at)
 var a = players[who].events
 a.push_front(msg)
 if a.size() > 40: a.pop_back()

## The same news, kept with its place and turn for the stack of notices at the edge of the screen.
func note(who, msg, at = -1):
 var f = players[who]
 if f.has("dormant"): return
 if at < 0:
  for c in cities:
   if c.name in msg:
    at = c.at
    break
 if at < 0:
  for q in posts:
   if q.at >= 0 and q.label in msg:
    at = q.at
    break
 if not f.has("notes"): f.notes = []
 f.notes.append([turn, msg, at])
 if f.notes.size() > 60: f.notes.pop_front()

func reveal_cell(f, j):
 var t = world.tiles[j]
 if t.has("natural_id") and j not in f.seen:
  var center = t.get("wonder_center", j)
  if t.natural_id == 0:
   if not f.get("aurora_found", false):
    found_natural(f, j)
    f.aurora_found = true
  elif center not in f.seen:
   found_natural(f, center)
   f.seen[center] = true
 f.seen[j] = true
 f.vision[j] = true

func see(f, id, r):
 for j in world.patch(id, r): reveal_cell(f, j)

const THICK = ["Forest", "Jungle", "Taiga", "Swamp", "Mangroves"]
## Which water a people's land troops can cross: 0 none, 1 shallows, lakes and rivers, 2 open ocean.
func sailing(f): return mini(2, (2 if has("Sailing", f) else int(has("Seafaring", f))) + int(Gifts.rule(self, f, "sail") > 0))

## People on foot who carry little can paddle a raft. Everyone else waits for ships.
func light(kind):
 var a = Warfare.ARMS.get(kind, ["", 0])
 return kind in CIVIL or a[0] == "Scouts" or a[0] in ["Melee", "Ranged", "Anti-cavalry"] and a[1] <= 8

## Only troops who fight hand to hand can take a settlement. Bows, engines, aircraft and shells cannot hold a street.
func storms(kind):
 var d = UNITS[kind]
 if d[2] == 0 or kind in CIVIL or kind == "Scout" or d[7] not in ["Land", "Armor", "Sea"] or d[6] == "MountedBow": return false
 var a = Warfare.arm(kind)
 return a in ["Melee", "Light cavalry", "Heavy cavalry", "Anti-cavalry", "Light naval", "Heavy naval"] or a == "" and d[3] == 1

func dark(): return Almanac.hour(turn) == 2

func sight(u):
 var t = world.tiles[u.at]
 if UNITS[u.kind][7] in ["Air", "Space"]: return 5
 var base = 3 if u.kind == "Scout" or UNITS[u.kind][7] == "Sea" else 2
 if UNITS[u.kind][7] == "Sea": base += Boons.rule(self, players[u.owner], "searchlight")
 base += Gifts.rule(self, players[u.owner], "sight") + Gifts.trained(u, "sight")
 # Before a people carries fire, midnight closes in around it.
 return maxi(1, base + int(t.kind == "Hills") - int(t.bio in THICK) - int(dark() and Almanac.moon(turn) != 4 and not has("Fire", players[u.owner])))

func see_unit(f, u):
 survey(f, u.at, sight(u), UNITS[u.kind][7] in ["Air", "Space"])
 # Whoever comes first to a hiding place of a scenario finds what lies there.
 if f.id < players.size() and u.at >= 0 and world.tiles[u.at].has("hoard"): Scenario.pick_up(self, f, u.at)

## The tiles between two places. They never move, so each line is worked out once.
var views = {}
func sight_line(at, j, far):
 var key = Vector2i(at, j)
 if views.has(key): return views[key]
 if views.size() > 60000: views.clear()
 var out = PackedInt32Array()
 for k in range(1, far): out.append(world.locate(world.tiles[at].p.slerp(world.tiles[j].p, float(k) / far), at))
 views[key] = out
 return out

## A settlement looks out over its land by the same rules: hills carry its sight, thick woods shorten it.
func town_sight(c): return 3 + int(world.tiles[c.at].kind == "Hills") - int(world.tiles[c.at].bio in THICK)

func see_town(f, c):
 survey(f, c.at, town_sight(c))
 # People always know the land they hold nearby.
 for j in world.rings(c.at, 3):
  if world.tiles[j].owner == c.owner: reveal_cell(f, j)

## Look out from a tile. Mountains, and from low ground hills and thick woods, hide what lies behind them.
func survey(f, at, reach, high = false):
 var source = world.tiles[at]
 var elevated = source.kind == "Hills"
 var rings = world.rings(at, reach)
 for j in rings:
  var clear = true
  if not high and rings[j] > 1:
   for id in sight_line(at, j, rings[j]):
    var t = world.tiles[id]
    if t.kind in ["Mountains", "Volcano"] or (not elevated and (t.kind == "Hills" or t.bio in THICK)) or (t.kind == "Hills" and t.bio in THICK):
     clear = false
     break
  if clear: reveal_cell(f, j)

## Finding a natural wonder adds to a people's culture. The first to see it gains most.
var natural_finds = []
## Discoveries made since the screen last told of them: [people, technology].
var sparked = []
func found_natural(f, j):
 var t = world.tiles[j]
 var first = not players.any(func(o): return o != f and (o.get("aurora_found", false) if t.natural_id == 0 else o.seen.has(j)))
 honor(f, 5 if first else 2)
 if f.id < players.size(): log_event(f.id, "Discovered %s%s" % [t.natural, "   ·   first to find it" if first else ""])
 natural_finds.append([f.id, j])

var everywhere = {}
func refresh_vision(f):
 if f.has("dormant"):
  # History can be watched from above before a people enters it.
  for i in world.tiles.size():
   f.seen[i] = true
   f.vision[i] = true
  return
 f.vision.clear()
 Strike.settle(self)
 for u in troops(f.id):
  see_unit(f, u)
  if u.get("patrol", -1) >= 0: see(f, u.patrol, 3)
 for c in towns(f.id): see_town(f, c)
 for q in posts: if q.get("overlord", -1) == f.id and q.at >= 0: survey(f, q.at, 3)
 # Whoever drops a nuclear weapon keeps watch over the ash until it settles.
 for i in f.get("scars", []).duplicate():
  if Strike.hot(self, i): see(f, i, 0)
  else: f.scars.erase(i)
 if "Satellite" in f.projects:
  if everywhere.size() != world.tiles.size():
   everywhere = {}
   for i in world.tiles.size(): everywhere[i] = true
  f.vision.merge(everywhere)
  if f.seen.size() < everywhere.size(): f.seen.merge(everywhere)

## The seat of a people: the settlement its rulers chose first, or the oldest one left if that is lost.
func capital(id):
 if id < 0 or id >= players.size(): return null
 var mine = towns(id)
 if not mine: return null
 for c in mine: if c.at == players[id].get("capital", -1): return c
 players[id].capital = mine[0].at
 return mine[0]

## Makes a city the seat of government. The palace and the court move there.
func crown(c):
 var f = players[c.owner]
 var before = f.get("capital", -1)
 f.capital = c.at
 f.erase("choose_capital")
 f.erase("capital_free")
 c.loyalty = minf(100.0, Loyalty.share(self, c) + MOVE_GRUDGE)
 seat()
 work_cache.clear()
 log_event(f.id, "%s is the seat of government" % c.name if before == c.at else "%s becomes the capital" % c.name, c.at)

## A change of government lets the court move for free until the end of the next turn. At any other time it costs gold
## and the loyalty of everyone who is left behind.
const MOVE_GRUDGE = 15.0
func capital_free(): return turn <= p.get("capital_free", -1)
func capital_price(): return gov_price() if has("Currency") else 0
func capital_check(c):
 if c.owner != p.id: return "Not your settlement"
 if is_capital(c): return "Already the capital"
 if Siege.puppet(c) or Siege.besieged(self, c) or Siege.revolting(self, c) or c.has("razing") or c.has("fell"): return "This city is in no state to hold the court"
 if not capital_free() and p.stock.Gold < capital_price(): return "Moving the court now costs %d gold" % capital_price()
 return ""
## What moving there means, in words.
func capital_terms(): return "Free with the change of government" if capital_free() else "Costs %s%d loyalty in every other city, and twice that in the old capital" % ["%d gold, " % capital_price() if capital_price() else "", int(MOVE_GRUDGE)]

func move_capital(c):
 var why = capital_check(c)
 if why: return why
 if not capital_free():
  p.stock.Gold -= capital_price()
  for o in towns(p.id): o.loyalty = maxf(5.0, o.get("loyalty", 100.0) - MOVE_GRUDGE * (2.0 if is_capital(o) else 1.0))
 crown(c)
 return ""

func is_capital(c):
 var seat_of = capital(c.owner)
 return seat_of != null and seat_of.at == c.at

## A palace stands in every capital from its village days on, and moves with the court.
func seat():
 for c in cities:
  var due = stage(c) > 0 and is_capital(c) and not Strike.hot(self, c.at)
  if due == ("Palace" in c.built): continue
  if due: c.built.append("Palace")
  else: c.built.erase("Palace")

## The towns of a people, in the order they were founded. Asked for tens of thousands of times a turn, so the roll is kept
## until a town comes, goes or changes hands (recount).
var rolls = {}
var rolls_for = [null, -1, null]
func recount(): rolls_for[1] = -1
func towns(id):
 if cities.is_empty(): return []
 call_rolls()
 return rolls[id].duplicate() if rolls.has(id) else []

## Every town by its people and by its tile.
var sited = {}
func call_rolls():
 var n = cities.size()
 if rolls_for[1] != n or not is_same(rolls_for[0], cities) or not is_same(rolls_for[2], cities[n - 1]):
  rolls = {}
  sited = {}
  for c in cities:
   if not sited.has(c.at): sited[c.at] = c
   if rolls.has(c.owner): rolls[c.owner].append(c)
   else: rolls[c.owner] = [c]
  rolls_for = [cities, n, cities[n - 1]]

## Which discovery lets a people notice each deposit. Unlisted resources are known from the start.
const REVEAL = {"Horses": "Domestication", "Sheep": "Domestication", "Furs": "Domestication", "Deer": "Domestication", "Bison": "Domestication", "Boar": "Domestication", "Gazelle": "Domestication", "Reindeer": "Domestication", "Grapes": "Pottery", "Cotton": "Shelter", "Sugar": "Domestication", "Spices": "Trade", "Coffee": "Herblism", "Dates": "Hunting & Gathering", "Bananas": "Domestication", "Whales": "Fishing", "Pearls": "Fishing", "Salt": "Pottery", "Marble": "Construction", "Silver": "Metallurgy", "Emeralds": "Metallurgy", "Jade": "Metallurgy", "Sapphires": "Metallurgy", "Rubies": "Metallurgy", "Opals": "Metallurgy", "Cattle": "Domestication", "Fish": "Fishing", "Copper": "Pottery", "Gold": "Currency", "Iron": "Bronze", "Coal": "Iron", "Oil": "Petroleum", "Aluminium": "Electricity", "Tea": "Herblism", "Cocoa": "Domestication", "Diamonds": "Metallurgy", "Uranium": "Quantum Mechanics", "Crabs": "Fishing", "Lobsters": "Fishing", "Dyes": "Fishing", "Sea turtles": "Fishing", "Camels": "Domestication", "Llamas": "Domestication", "Ivory": "Domestication", "Silk": "Pottery", "Incense": "Ritual", "Obsidian": "Stone Tools", "Amber": "Pottery", "Meteorite": "Metallurgy"}

## The resource a people can see and use on a tile, or "" while it is still unrecognised.
func shown_res(t, f = null):
 if not t.res: return ""
 if f == null: f = p
 if t.res in Works.ORES and not t.get("struck", false) and t.improvement not in ["Mine", "Oil well"]: return ""
 var need = REVEAL.get(t.res, "")
 return t.res if need == "" or need in f.tech else ""

## A material stands in the top bar once its people know how to find or make it, or have some in store.
func stocks(k):
 if k in ["Wood", "Stone"] or p.stock.get(k, 0) > 0: return true
 return has({"Bronze": "Bronze", "Steel": "Steel"}.get(k, REVEAL.get(k, "")))

## Who serves whom, kept while nobody joins or falls, for a big world asks thousands of times a turn.
var ranks = {}
var ranks_for = [null, -1, null]
func troops(id):
 var n = units.size()
 if n == 0: return []
 if ranks_for[1] != n or not is_same(ranks_for[0], units) or not is_same(ranks_for[2], units[n - 1]):
  ranks = {}
  for u in units:
   if ranks.has(u.owner): ranks[u.owner].append(u)
   else: ranks[u.owner] = [u]
  ranks_for = [units, n, units[n - 1]]
 return ranks[id].duplicate() if ranks.has(id) else []

func city_at(id):
 if cities.is_empty(): return null
 call_rolls()
 return sited.get(id)

## Whoever stands on a tile, soldiers before the civilians they guard.
func unit_at(id, owner = -1):
 var found_one = null
 for u in units:
  if u.at != id or owner >= 0 and owner != u.owner or u.get("aboard", -1) >= 0: continue
  if UNITS[u.kind][2] > 0 and u.kind not in CIVIL: return u
  if found_one == null or civilian(found_one): found_one = u
 return found_one

func post_at(id):
 for q in posts:
  if q.at == id: return q
 return null

func label(id):
 if id >= statecraft.FAR: return galaxy.polities[id - statecraft.FAR].name
 return CIVS[players[id].civ][0] if id < players.size() else posts[id - players.size()].label

func has(tech, f = null):
 return tech == "" or tech in (p if f == null else f).tech

## Whether a people can cross the deep: with the Compass, or from Sailing on for the seafarers of the islands:
## Hawaii, Majapahit, the Māori and Denmark.
const WAYFARERS = [6, 28, 40, 65]
func deep_sea(f = null):
 var who = p if f == null else f
 return has("Compass", who) or has("Sailing", who) and root(who.civ) in WAYFARERS

func cost(a, b):
 return lore.work(TREE[a][b])

func address(name):
 for a in TREE.size():
  if name in TREE[a]: return [a, TREE[a].find(name)]
 return [lore.nodes[name].age, -1] if lore.nodes.has(name) else [-1, -1]

func within_reach(name):
 return lore.status(self, p, name, lore.context(self, p))[0]

func auto_target():
 if p.id >= humans:
  var key = Rival.aim(self, p)
  if key: return key
 return lore.suggest(self, p)

## Science the people in hand make in a turn. All of it goes into the discovery being studied.
func science(): return lore.output(self, p)

func act(key, n = 1):
 if not p.has("acts"): p.acts = {}
 p.acts[key] = p.acts.get(key, 0) + n
 if key == "hunt": Gifts.event(self, p, "hunt")
 Sparks.deed(self, p, key)

func research():
 Sparks.mingle(self, p)
 Sparks.look(self, p, lore.context(self, p))
 var found = lore.advance(self, p)
 for name in found: discovered(name)
 if found:come_of_age()
 next_study()
 for name in found: Gifts.event(self, p, "tech")
 return found

## A new age can widen the government's policy slots, which opens them for a free choice.
func come_of_age():
 var before=policy_slots(p)
 var was = p.age
 p.age=max(p.age,lore.age_of(self,p))
 retire_policies(p)
 if p.age > was: Strata.new_age(self, p, was)
 if p.age > was: Creeds.aged(self, p)
 for i in p.age - was: Gifts.event(self, p, "age")
 if policy_slots(p)>before:p.policy_free=turn+1

## What follows from a new discovery.
func discovered(name):
 log_event(p.id, "Learned " + name + "   ·   " + lore.nodes[name].opens)
 # New forms of rule open a free choice through the end of the people's next turn.
 for k in GOVS:
  if GOVS[k][0]==name and p.gov!=k:
   if not p.has("gov_offer"):p.gov_offer=[]
   p.gov_offer.append(k)
   p.gov_free=turn+1
 for k in POLICIES:
  if POLICIES[k][0]==name:p.policy_free=turn+1

## Begin a discovery and make it the one in hand: the science of every city goes into it. It is learned at a later turn's end.
func study(key):
 if not key or key in p.tech or not lore.nodes.has(key): return "Choose a technology"
 if not lore.open(p, key):
  var gate = lore.gate_age(key)
  var have = lore.tally(p, gate)
  return "First learn everything from the %s Age   ·   %d of %d known" % [AGES[gate], have[0], have[1]]
 if not lore.begun(p, key):
  var st = lore.status(self, p, key, lore.context(self, p))
  if not st[1]: return "Learn its prerequisites first"
  if not st[2]: return "Its requirement is not met yet"
  lore.begin(self, p, key)
 p.target = key
 # A step on the way to what is queued keeps the queue. Anything else puts it aside.
 if key not in lore.itinerary(p): p.ahead = []
 return ""

## Aim at a discovery far ahead. Everything on the way to it is researched first, one after another.
func queue_study(key, fresh = false):
 if key in p.tech or not lore.nodes.has(key): return "Choose a technology"
 if not p.has("ahead"): p.ahead = []
 if fresh: p.ahead = []
 if key in p.ahead: return "Already in the queue"
 p.ahead.append(key)
 # What is in hand is finished first.
 if not lore.begun(p, p.target) or p.target in p.tech:
  p.target = ""
  next_study()
 return ""

func unqueue_study(key):
 p.get("ahead", []).erase(key)

## The same without the wait, for the debug menu and the tests.
func learn_now(key):
 var why = study(key)
 if why: return why
 lore.grant(p, key)
 discovered(key)
 come_of_age()
 next_study()
 return ""

## Once a goal is learned the next one is only a suggestion, until the player picks.
func next_study():
 if p.target and p.target not in p.tech and not (p.get("ahead", []) and not lore.begun(p, p.target)): return
 if p.has("ahead"): p.ahead = p.ahead.filter(func(k): return k not in p.tech)
 if p.get("ahead", []):
  var step = lore.next_step(self, p)
  if step:
   if lore.status(self, p, step, lore.context(self, p))[0]: lore.begin(self, p, step)
   p.target = step
   p.suggested = ""
   return
 p.target = lore.suggest(self, p)
 p.suggested = p.target

func studying(f): return f.target != "" and f.target not in f.tech and (lore.begun(f, f.target) or f.target != f.get("suggested", ""))

func moves(i, k):
 var f = players[i]
 var domain = UNITS[k][7]
 return UNITS[k][4] + Civics.moves(self, f, k) + (lore.bonus(f, "land") if domain == "Land" else 0) + (lore.bonus(f, "sea") if domain == "Sea" else 0) + (1 + Boons.rule(self, f, "sea") if domain == "Sea" else 0)

## Movement for one unit, training included.
## In boats the land's own troops go twice as far.
func pace(u): return (moves(u.owner, u.kind) * (2 if UNITS[u.kind][7] == "Land" and not players[u.owner].war.is_empty() and Creeds.has(self, players[u.owner], "marches") else 1) + (Boons.rule(self, players[u.owner], "march") if UNITS[u.kind][7] == "Land" and world.tiles[u.at].owner == u.owner else 0) + Gifts.trained(u, "step")) * afloat(u, u.at)
func afloat(u, at): return 2 if UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and not u.has("trade") and world.waterway(at) and city_at(at) == null else 1

## The figures that set the pace of the first camps and of every party that leaves for new land:
## order: the residents a place needs before it can order hunter-gatherers, settlers or colonists. One of them leaves with it.
## spare: the food a family alone at its fire always finds beyond what it eats, before the hearth adds to it.
## band: the share of a unit's usual work that a band of hunter-gatherers takes. dearer: what each one made adds to the next.
static var CAMP = {"order": 2, "spare": 2, "band": 0.5, "dearer": 0.25}
const NOMAD = 10
const FIRESIDE = 5
## What hunter-gatherers found is a camp, and a camp never outlives the game around it: five turns by an open fire, ten once
## its people build shelters. A farm on its land or a trade route to a village ends the wandering: see roots.
## Settlers bring seed and tools, so what they found is a village from the start. Settlements older than this rule
## go by whether their people know Agriculture.
func nomadic(c): return c.owner < players.size() and not c.get("camp", false) and c.get("roving", not has("Agriculture", players[c.owner]))
## A band that can leave within so many turns of the end is waited for too, but no longer than that.
const LAST_CALL = 3
func turns_for(c, k): return ceili(float(city_cost(c, k) - progress(c, k)) / maxi(1, income(c)[1]))
func band_due(c):
 var late = turn - c.get("born", turn) - camp_span(c)
 if late < 0 or late >= LAST_CALL or c.job != "Hunter-gatherer" or not paid(c, c.job): return false
 return turns_for(c, c.job) <= LAST_CALL - late
## What makes a village of a camp, in words, or nothing while it is one: a farm of its own, or a merchant's road to a village or
## anything larger, of its own people or of any it is at peace with. A people that never ploughs keeps herds instead.
func roots(c):
 var fields = ["Farm"] + (["Pasture"] if Creeds.has(self, players[c.owner], "herds") else [])
 for i in territory(c): if world.tiles[i].improvement in fields and not world.tiles[i].has("broken"): return "it has its own %s" % world.tiles[i].improvement.to_lower()
 for u in units:
  if not u.has("trade") or u.trade.held or c.at not in [u.trade.from, u.trade.to]: continue
  var o = city_at(u.trade.to if u.trade.from == c.at else u.trade.from)
  if o and stage(o) > 0 and (o.owner == c.owner or o.owner not in players[c.owner].war): return "a trade route joins it to " + o.name
 return ""
## From then on it is a village for good, whatever becomes of the farm or the road.
func plant(c):
 c.roving = false
 if c.job == "Hunter-gatherer": c.job = "Settler" if has("Agriculture", players[c.owner]) else ""
 if c.has("queue"): c.queue = c.queue.filter(func(k): return k != "Hunter-gatherer")
 work_cache.clear()
func take_root(c):
 var why = roots(c) if nomadic(c) else ""
 if why == "": return false
 plant(c)
 seat()
 log_event(c.owner, "%s is a village now, for good   ·   %s" % [c.name, why], c.at)
 return true
func settle_down(f): for c in towns(f.id): take_root(c)
func camp_life(f): return NOMAD if has("Shelter", f) else FIRESIDE
## What a camp builds keeps its people there longer, every time it is built, and so do its projects. Every structure older than Agriculture counts, roads aside:
## one to three turns by its materials and its work, stone weighing twice as much as wood. Two wonders were worth staying for.
## Stones that others left behind do not count, and neither does a sacred site, which needs a prophet of a later age.
const GREAT_KEEP = {"Göbekli Tepe": 10, "Stonehenge": 10}
var keep_table = {}
func keeps(k):
 if keep_table.has(k): return keep_table[k]
 var row = Works.INFRA.get(k, {})
 var tech = BUILD[k][0] if k in BUILD else row.get("tech", "")
 var n = GREAT_KEEP.get(k, 0)
 var era = address(tech)[0]
 if not n and era >= 0 and era < address("Agriculture")[0] and not row.get("link", false) and k != "Sacred site":
  var goods = bill(k)
  var labor = 2 * (BUILD[k][1] if k in BUILD else 6 + 4 * era)
  n = clampi(ceili((goods.get("Wood", 0) + 2 * goods.get("Stone", 0) + labor / 12.0) / 2.0), 1, 3)
 keep_table[k] = n
 return n
func keep_words(k): return "%d turn%s longer" % [keeps(k), "" if keeps(k) == 1 else "s"]
func camp_span(c):
 var n = camp_life(players[c.owner]) + int(c.get("stay", 0))
 for k in c.get("keeps", []): n += keeps(k)
 for k in c.built: if k not in c.get("keeps", []): n += keeps(k)
 return n
func settle_in(c, k):
 if not keeps(k) or not nomadic(c): return
 if not c.has("keeps"): c.keeps = []
 c.keeps.append(k)
 log_event(p.id, "%s has its %s   ·   the camp stays %s" % [c.name, title(k) if k in WONDERS else title(k).to_lower(), keep_words(k)], c.at)
## A project of the stone ages keeps a camp together too: a turn for every twelve of its industry.
func project_keeps(k):
 var row = Projects.COMMON.get(k, [])
 return maxi(1, roundi(Projects.price(k) / 12.0)) if row and row[2] <= 2 else 0
func linger(c, k):
 if not nomadic(c) or not project_keeps(k): return
 c.stay = int(c.get("stay", 0)) + project_keeps(k)
 log_event(p.id, "%s   ·   %s keeps the camp together %d turn%s longer" % [c.name, k, project_keeps(k), "" if project_keeps(k) == 1 else "s"], c.at)
## Turns until a camp breaks up, or -1 for a settlement that stays.
func camp_left(c):
 return maxi(int(band_due(c)), camp_span(c) - (turn - c.get("born", turn))) if nomadic(c) else -1

## The bands and camps of a people that still live off wild country.
func wanderers(f): return troops(f.id).filter(func(u): return u.kind == "Hunter-gatherer").size() + towns(f.id).filter(func(c): return nomadic(c)).size()

## How many settlements a people can govern well: more with writing, roads and whatever else carries orders (see seasons.gd), and one more for every four courthouses, up to a third of that.
## Camps do not count, since nobody governs a camp.
const STRETCH_GROWTH = 0.08
const STRETCH_LOYALTY = 1.6
func reach_of_rule(f): return 999 if Creeds.has(self, f, "satrapy") else Seasons.rule(f) + mini(int(Seasons.rule(f) / 3.0), int(towns(f.id).filter(func(c): return "Courthouse" in c.built).size() / 4.0))
func governed(f): return towns(f.id).filter(func(c): return stage(c) > 0 and not Siege.puppet(c) and not Creeds.light(self, f, c)).size()
## Settlements held beyond that.
func stretch(f): return maxi(0, governed(f) - reach_of_rule(f))

func founders(id): return troops(id).any(Bands.founder)

func break_camps():
 settle_down(p)
 var gone = Colonies.advance(self, p)
 for c in towns(p.id):
  var left = camp_left(c)
  if left < 0: continue
  if left == 2: log_event(p.id, "Game is thinning around %s   ·   the camp breaks up in 2 turns%s" % [c.name, "" if towns(p.id).size() == 1 else "   ·   its people will move to your other settlements"])
  if left > 0: continue
  gone = true
  for j in world.tiles.size(): if world.tiles[j].owner == p.id and j in land_of(c): world.tiles[j].owner = -1
  carry_off(c)
  cities.erase(c)
  Strata.town_fell(self, c, "left when the game moved on")
  var fate = Bands.part(self, c)
  gain(p, "Wood", 1 + c.built.filter(func(k): return k != "Palace").size())
  p.works.append_array(c.works)
  honor(p, 2)
  log_event(p.id, "%s breaks up   ·   %s   ·   +2 culture, +1 wood" % [c.name, fate], c.at)
 if lean_years(): gone = true
 if not gone: return
 seat()
 reset_routes()
 claim_land()

## A settlement whose land cannot feed it loses its people to hunger and to better places, by the ordinary numbers. When the
## last family is gone it stands empty and is given up. A capital keeps its court, and nobody leaves where there is bread.
func waning(c): return c.get("food", 0) <= 0 and stage(c) > 0 and not c.get("planetary", false) and not is_capital(c) and not Colonies.young(c)
## Turns until the last family has gone, or -1 where that is not in sight.
func last_days(c):
 if c.pop > 1 or not waning(c): return -1
 var each = Life.gain(self, c, Life.rates(self, c, c.food)) + c.get("flow", 0.0)
 return maxi(1, ceili((Life.folk(c) - Life.EMPTY) / -each)) if each < -0.0005 else -1
func lean_years():
 var gone = false
 for c in towns(p.id):
  var was = c.get("counted", c.pop)
  c.counted = c.pop
  if not waning(c):
   c.erase("warned")
   continue
  if Life.folk(c) >= Life.EMPTY:
   if c.pop < was: log_event(p.id, "%s is shrinking, %d resident%s left   ·   %s" % [c.name, c.pop, "" if c.pop == 1 else "s", "it has %d food too little" % -c.food if c.food < 0 else "it has no food to spare"], c.at)
   var left = last_days(c)
   if left > 0 and not c.has("warned"):
    c.warned = turn
    log_event(p.id, "%s cannot feed its people   ·   the last of them are gone in %d turn%s unless it finds food" % [c.name, left, "" if left == 1 else "s"], c.at)
   continue
  gone = true
  carry_off(c)
  p.works.append_array(c.works)
  for i in world.tiles.size(): if world.tiles[i].owner == p.id and i in land_of(c): world.tiles[i].owner = -1
  for i in c.get("urban", []): world.tiles[i].erase("urban")
  for u in troops(p.id): if u.supply == c.at: u.supply = -1
  Strata.town_fell(self, c, "left when its people went hungry")
  cities.erase(c)
  log_event(p.id, "%s is deserted   ·   its people starved or moved away" % c.name, c.at)
 return gone

## Until a people keeps records in clay, country out of sight slips from memory.
const MEMORY = "Pottery"
func forget(f):
 if has(MEMORY, f) or options.reveal: return
 if not f.has("fresh"): f.fresh = {}
 for j in f.vision: f.fresh[j] = turn
 for j in f.seen.keys():
  if world.tiles[j].has("natural_id") or world.tiles[j].get("wonder_center", -1) == j: continue
  if turn - f.fresh.get(j, turn - 1) > 5:
   f.seen.erase(j)
   f.fresh.erase(j)

## Paths that merchants wear into the land are raised one tile a turn, a grade at a time, with stone from the city at
## their start: to stone roads, paved roads and highways, or a railway where there is steel to spare.
func pave():
 var top = Highways.best(self, p)
 if top in ["", "Path"]: return
 for l in p.get("lanes", []):
  var from = city_at(l.path.front())
  if l.sea or from == null or from.owner != p.id or at_hand(from, "Stone") < 5: continue
  var rail = has("Steam Engine") and at_hand(from, "Steel") > 3
  for i in l.path:
   var t = world.tiles[i]
   var road = t.get("road", "")
   if t.water or world.hallowed(i) or road == "Railroad": continue
   var n = Highways.GRADES.find(road) + 1
   if n > Highways.GRADES.find(top) and not rail: continue
   t.road = "Railroad" if rail and n >= 3 else Highways.GRADES[mini(n, Highways.GRADES.find(top))]
   if t.road == road: continue
   spend(p, "Stone", 1, from)
   if t.road == "Railroad": spend(p, "Steel", 1, from)
   return

func spawn(i, k, at):
 uid += 1
 var u = {"owner": i, "kind": k, "at": at, "hp": 100, "mp": moves(i, k), "xp": 0, "rank": 0, "force": 1, "supply": -1, "defend": false, "uid": uid, "road": false}
 Instead.enlist(self, u, k)
 units.append(u)
 u.hp = full_hp(u)
 return u


var territory_cache = {}
var lane_cache = {}
var approaches = {}
var sites = {}
func reset_routes():
 lane_cache.clear()
 lane_trees.clear()
 lane_ground.clear()
 views.clear()
 redraw_borders()

## Land changed hands. Sea lanes and roads follow the ground, not its owner, so they are kept.
func redraw_borders():
 territory_cache.clear()
 approaches.clear()
 sites.clear()
 no_site.clear()

func territory(c):
 if not territory_cache.has(c.at) or territory_cache[c.at][0] != c.owner:
  territory_cache[c.at] = [c.owner, land_of(c).filter(func(j): return world.tiles[j].owner == c.owner)]
 return territory_cache[c.at][1].duplicate()

## A settlement's claimed tiles: its own hex and the six around it, then one more at a time.
func land_of(c):
 if not c.has("land"): c.land = world.patch(c.at, 1 if c.pop < 4 else 2)
 return c.land

func claim_land():
 tally_all()
 territory_cache.clear()
 sites.clear()
 no_site.clear()
 for t in world.tiles: t.owner = -1
 for c in cities:
  for n in land_of(c):
   if world.tiles[n].owner < 0: world.tiles[n].owner = c.owner
 # City states hold the ring about them, and free cities the land they left with. Clans hold only their camp.
 for q in Clans.live(self):
  if q.type not in ["Envoy", "Free"]: continue
  Clans.seat(self, q)
  for n in (land_of(q.city) if q.has("city") else world.patch(q.at, 1)):
   if world.tiles[n].owner < 0: world.tiles[n].owner = q.id

## The colour of whoever holds land: a people's own, or a paler one for each city state.
## The colour a people goes by: the one chosen for them before the campaign, or that of their civilization.
func hue(f): return Color(f.hues[0]) if f.get("hues", []) else Color(CIVS[f.civ][7])
## One colour that tells every power apart, for maps and lenses.
func tone(id): return Heraldry.main(self, id)

## Culture pushes the border out one tile at a time, toward the most useful unclaimed tile nearby.
## Every tile costs more than the last, and more again the farther out it lies.
func border_cost(c, id = -2):
 var held = land_of(c).size()
 var base = 10 + 5 * maxi(0, held - 7) + held * held / 9
 if id == -2:
  var ids = border_choices(c)
  id = ids[0] if ids else -1
 base = roundi(base * land_worth(c))
 return base if id < 0 else roundi(base * reach_toll(c, id))

## How much dearer a tile is for lying far from the centre: next door 1, the second ring 1.4, the third 2.1.
func reach_toll(c, id):
 var d = world.near(c.at, id)
 return 1.0 + 0.4 * maxf(0.0, d - 1.0) + 0.15 * pow(maxf(0.0, d - 2.0), 2.0)

func border_rate(c):
 return (1.0 + c.pop * 0.5 + c.built.size() * 0.3) * (1.0 + (Gifts.rule(self, players[c.owner], "reach") / 100.0 if c.owner < players.size() else 0.0))

func border_choices(c):
 var scores = {}
 var f = players[c.owner] if c.owner < players.size() else p
 for i in territory(c):
  for n in world.tiles[i].adj:
   if n in scores: continue
   var t = world.tiles[n]
   var d = world.near(c.at, n)
   if t.owner >= 0 or n in c.land or n in scores or d > 3.6 or post_at(n) != null and post_at(n).type != "Warden" and not c.get("urban", []).any(func(x): return world.near(x, n) < 2.1): continue
   # Inner rings fill first, and gaps between tiles already held before any long finger is pushed out.
   var held = world.tiles[n].adj.filter(func(j): return j in c.land).size()
   scores[n] = food_yield(t) * 1.4 + 3.0 * int(shown_res(t, f) != "") - roundf(d) * 9.0 - d * 0.9 + minf(held, 4) * 2.2 - 1.5 * int(t.water) + 2.0 * int(t.has("natural_id"))
 var ids = scores.keys()
 ids.sort_custom(func(a, b): return scores[a] > scores[b] if scores[a] != scores[b] else a < b)
 return ids

func annex(c, id):
 territory_cache.clear()
 c.land.append(id)
 world.tiles[id].owner = c.owner
 clear_camp(id, c.owner)
 if c.owner < players.size(): see(players[c.owner], id, 1)

func grow_border(c, amount):
 c.border = c.get("border", 0.0) + amount
 # Nothing is ever cheaper than this, so most turns need no search.
 if c.border < border_cost(c, -1): return
 var ids = border_choices(c)
 var price = border_cost(c, ids[0] if ids else -1)
 if ids.is_empty():
  c.border = price
  return
 if c.border < price: return
 c.border -= price
 annex(c, ids[0])

## Land grows dearer as a people advances.
func land_worth(c): return 1.0 + 0.16 * players[c.owner].age if c.owner < players.size() else 1.0
func land_price(c, id):
 var t = world.tiles[id]
 return Money.dear(players[c.owner], roundi((1.0 / 3.0 if Creeds.has(self, players[c.owner], "oxhide") else 1.0) * land_worth(c) * raw_land(c, id, t)))
func raw_land(c, id, t):
 return int((6 + 2 * maxi(0, c.land.size() - 7)) * reach_toll(c, id)) + int(world.near(c.at, id) * 4) + 4 * int(shown_res(t) != "") + 10 * int(t.has("natural_id"))

func buy_land(c, id):
 if not has("Currency"): return false
 if c.owner != active or c not in cities or id not in border_choices(c): return false
 var price = land_price(c, id)
 if p.stock.Gold < price: return false
 p.stock.Gold -= price
 annex(c, id)
 return true

## Tiles that this city can take over from its sisters: {tile: the city that holds it}. The tile lies within reach, touches
## land the city already has, is not of the ring round the other city nor built on, and leaves the other's land in one piece.
func swap_choices(c):
 var out = {}
 if c.owner >= players.size(): return out
 var mine = land_of(c)
 for o in towns(c.owner):
  if o == c: continue
  for i in land_of(o):
   if i == o.at or i in world.tiles[o.at].adj or i in mine or out.has(i) or world.tiles[i].owner != c.owner or world.near(c.at, i) > 3.6: continue
   if not world.tiles[i].adj.any(func(j): return j in mine) or built_on(i) or not whole_without(o, i): continue
   out[i] = o
 return out

func whole_without(o, id):
 var land = land_of(o).filter(func(j): return j != id)
 var found = {o.at: true}
 var todo = [o.at]
 while todo:
  for j in world.tiles[todo.pop_back()].adj: if j in land and not found.has(j):
   found[j] = true
   todo.append(j)
 return land.all(func(j): return found.has(j) or not world.tiles[id].adj.has(j))

func swap_tile(c, id):
 if c.owner != active or c not in cities: return "Choose a city of your own"
 var from = swap_choices(c).get(id)
 if from == null: return "That tile cannot change hands"
 from.land.erase(id)
 for who in cities: if who != c and who.has("land"): who.land.erase(id)
 c.land.append(id)
 for who in [from, c]:
  if who.has("locked"): who.locked.erase(id)
 territory_cache.clear()
 sites.clear()
 no_site.clear()
 work_cache.clear()
 redraw_borders()
 return ""

func gold_cost(k, c = null):
 return Money.dear(p, int(Market.surge(self, p, k) * Creeds.gold(self, p, k, c) * Civics.gold_rate(p) * item_cost(k) * (1.5 if Instead.for_hire(self, k) else (0.5 if c and Instead.repairs(self, c, k) else 1.0))))

## What an order costs in this city, with whatever its governor saves.
func city_cost(c, k):
 if "@" in k and Highways.link(order_name(k)): return Highways.cost(self, c, order_name(k), order_site(k))
 if k == "Upgrade walls": return maxi(8, roundi(item_cost(k, players[c.owner]) * (0.6 + 0.6 * era_of(players[c.owner].age))))
 var less = Governors.sum(self, c, "army%") if order_name(k) in UNITS else Governors.sum(self, c, "build%")
 return maxi(1, roundi(item_cost(k, players[c.owner]) * maxi(35, 100 - less) / (200.0 if Instead.repairs(self, c, k) else 100.0)))

## The name players see: a house of worship goes by the name its faith gives it.
func title(k, f = null):
 if f == null: f = p
 return f.site if k == "Sacred site" and f.get("site", "") else k

func about(k, f = null):
 if f == null: f = p
 if k in Faiths.UNITS: return Faiths.UNITS[k][0]
 if k == "Sacred site" and f.get("site", ""): return "%s. Spreads faith and holds one work" % Faiths.SITES[f.site][0]
 var slows = Life.effect(self, k)
 return BUILD[k][2] + (". In this city " + slows if slows else "") + (". Opens one more job here in each %s" % " and ".join(opens_jobs(k).map(func(o): return o.to_lower())) if opens_jobs(k) else "") + (". " + Boons.text(k) if Boons.DATA.has(k) else (". " + Gifts.words("BUILD", k) if Gifts.Data.BUILD.has(k) else "")) if k in BUILD else ""

## A lake city stands on ground its people made: stakes, reeds and mud heaped up until the water gave way.
func raise_bed(i):
 var t = world.tiles[i]
 var top = t.get("level", t.height) + 0.012
 t.merge({"kind": "Plains", "bio": "Marsh", "form": "", "water": false, "river": -1, "res": "", "lakebed": true, "height": top, "base": maxf(top, t.get("base", 0.0)), "wet": 1.0}, true)
 society.changed.append(i)
 Climate.settle(self)

func item_cost(k, f = null): return Civics.price(self, f if f else p, k)

## Gold replaces labor, never materials, and no wonder was ever bought.
func buy_check(c, k):
 if not has("Currency"): return "Requires Currency"
 if c.owner != active or c not in cities: return "Not your city"
 if order_name(k) in WONDERS and not Gifts.can(self, p, "buywonder"): return "Wonders cannot be bought"
 if Highways.link(order_name(k)): return "This is laid tile by tile and cannot be bought"
 if not allowed(k, c): return "Not available here"
 if k == "Merchant" and Trade.full(self, p): return Trade.FULL
 if p.stock.Gold < gold_cost(k, c): return "Needs %d gold" % gold_cost(k, c)
 if k in Projects.ROWS and Projects.ROWS[k][5]: return "Space projects cannot be bought"
 return ""

## Gold buys the thing ready made, so its materials are not asked for. What was already paid in for an order stays with it.
func buy(c, k):
 if buy_check(c, k): return false
 var cost = gold_cost(k, c)
 p.stock.Gold -= cost
 Creeds.spent(self, p, cost)
 Market.bought(self, p, k)
 if not paid(c, k):
  if not c.has("paid"): c.paid = {}
  c.paid[k] = 1
 var last = uid
 complete_item(c, k)
 # Whoever was paid for musters this turn and marches from the next. Only hired swords come ready for the road.
 if k in UNITS and k not in Intrigue.FLAGLESS: for u in units: if u.uid > last and u.owner == c.owner: u.mp = 0
 if k in UNITS and not Stewards.acting: for u in units: if u.uid > last: u.erase("steward")
 if k not in UNITS:
  if c.has("queue"): c.queue.erase(k)
  if c.job == k:
   c.job = ""
   next_in_queue(c)
 refresh_vision(p)
 return true

## A city's health is its people and buildings; its armor is what stands in front of them. Armor takes the
## blow first and is patched up each turn.
## Whether a tile lies in the ring that a people's Great Wall encloses: the land about its city, but neither the city
## itself, nor water, nor mountains.
func behind_wall(at, owner) -> bool:
 var t = world.tiles[at]
 if t.water or t.kind in ["Mountains", "Volcano"]: return false
 return cities.any(func(c): return c.owner == owner and "Great Wall" in c.built and at in world.tiles[c.at].adj)

## Only walls defend a city. Until they fall they hold off most of a blow, and once they are down they must be repaired.
func city_max(c): return 100 + 50 * int("Great Wall" in c.built)
## The era the walls were built for. They are raised to a newer one by order, city by city.
func wall_era(c): return c.get("wall", era_of(players[c.owner].age) if c.owner < players.size() else 1)
func armor_max(c):
 var walls = [50, 80, 130, 190, 270][wall_era(c)] * int("City walls" in c.built) + 50 * int("Great Wall" in c.built)
 return walls + (6 * stage(c) + Governors.sum(self, c, "armor") if c.owner < players.size() else 18) if walls else 0
func armor_of(c): return mini(c.get("armor", armor_max(c)), armor_max(c))

func stage(c):
 if c.get("camp", false) or nomadic(c): return 0
 if c.get("planetary", false): return 7
 if c.get("merged", []): return 6
 var cap = 0
 for t in ["Agriculture", "Metallurgy", "Iron", "Scientific Method", "Steel"]:
  if has(t, players[c.owner] if c.owner < players.size() else p): cap += 1
 var size = 0
 for n in [1, 3, 5, 8, 11]:
  if c.pop >= n: size += 1
 return maxi(1, mini(cap, size)) if c.has("roving") else mini(cap, size)

## Pipes and drains: an aqueduct, or a hospital once nobody builds aqueducts any more.
func drained(c): return "Aqueduct" in c.built or "Hospital" in c.built and obsolete("Aqueduct", players[c.owner])

## Health falls with crowding and dirty air, and rises with fresh water, medicine and clean streets.
func health(c):
 var f = players[c.owner]
 var t = world.tiles[c.at]
 var v = 58 + 10 * int(t.river >= 0 or world.riverside(t) or shore(c) >= 0)
 for k in ["Medicine", "Anatomy", "Pharmacology", "Engineering", "Genetic Engineering"]:
  if has(k, f): v += 7
 v += rule_bonus(f, "health") + Faiths.local(self, c, "health") + Governors.sum(self, c, "health") - 12 * int(Siege.besieged(self, c)) + 9 * int(Clans.granted(self, f, "Peaceful plazas"))
 # Dense quarters breed sickness until pipes and drains reach them.
 v -= int(maxi(0, c.pop - 6) * (0.8 if drained(c) else 1.6))
 v += 12 * int("Aqueduct" in c.built) + 15 * int("Hospital" in c.built) + 10 * int("Bathhouse" in c.built) + 5 * int("Park" in c.built)
 if c.has("tonic") and c.tonic[1] > turn: v += c.tonic[0]
 v -= int(c.get("pollution", 0.0) * 0.6) + 20 * int(c.get("plague", 0) > turn)
 return clampi(v, 5, 100)

## Residents by occupation: farmers and laborers work tiles, specialists staff buildings.
func occupations(c):
 var roles = assign(c)
 var farmers = 0
 var laborers = roles.idle
 for i in roles.tiles:
  if material_tile(world.tiles[i], players[c.owner]): laborers += 1
  else: farmers += 1
 return {"Farmers": farmers, "Laborers": laborers, "Specialists": roles.desks.values().reduce(func(a, b): return a + b, 0)}

## Tradition kind stored for an age: an archetype. Old saves stored 0 or 1, and later ones the families' former names.
func trad_kind(v):
 if v is int: return "Agrarian" if v == 0 else "Scientific"
 return Heraldry.Archetypes.FORMER.get(v, v)

## The first age reached that has no tradition yet, or -1. One discovery can carry a people past a whole age.
func trad_due(f):
 for age in f.age + 1: if not f.trad.has(age): return age
 return -1

## What each family of traditions asks of a people's own history: [[what, how far, how much]]. One of the two is enough.
func trad_needs(f):
 var acts = f.get("acts", {})
 var mine = towns(f.id)
 var land = func(list): return mine.reduce(func(n, c): return n + territory(c).filter(func(i): return world.tiles[i].improvement in list).size(), 0)
 return {
  "Agrarian": [["Raise 3 improvements", acts.get("farm", 0), 3], ["Have 2 farms at work", land.call(["Farm"]), 2]],
  "Scientific": [["Know 14 technologies", f.tech.size(), 14], ["Make 3 discoveries of your own", f.get("found", {}).values().filter(func(v): return v is Dictionary and v.get("by", "") is String and v.get("by", "") == "deed").size(), 3]],
  "Coastal": [["Hold 2 coastal settlements", mine.filter(func(c): return shore(c) >= 0).size(), 2], ["Sail 10 tiles of water", acts.get("voyage", 0), 10]],
  "Pastoral": [["Hunt 8 times", acts.get("hunt", 0), 8], ["Keep a pasture or a hunting camp", land.call(["Pasture", "Camp"]), 1]],
  "Military": [["Fight 3 battles", acts.get("battle", 0), 3], ["Keep 4 companies under arms", troops(f.id).filter(func(u): return u.kind not in CIVIL).size(), 4]],
  "Economic": [["Bring 3 merchants home", acts.get("trade", 0), 3], ["Trade with 2 other peoples", f.routes.size(), 2]],
  "Productive": [["Finish 8 works in your settlements", acts.get("build", 0), 8], ["Own a wonder", wonders.values().count(f.id), 1]],
  "Religious": [["Follow a faith of your own", int(f.faith != ""), 1], ["Worship 3 times", acts.get("worship", 0), 3]],
  "Cultural": [["Own a great work, relic or artifact", held_works(f), 1], ["Make 60 culture", int(f.get("heritage", 0.0)), 60]],
  "Diplomatic": [["Strike 2 bargains", acts.get("deal", 0), 2], ["Be the friend of a city state", friends_of(f), 1]]}

func held_works(f): return towns(f.id).reduce(func(n, c): return n + c.works.size(), f.get("works", []).size())
func friends_of(f): return posts.filter(func(q): return Clans.standing(self, f, q) > 0).size()

## Every tradition family that a people has earned by one of its two deeds, the one that suits it best first. Whoever has
## earned none yet may still take the one it comes nearest to.
func trad_options(f):
 var acts = f.get("acts", {})
 var mine = towns(f.id)
 var coastal = mine.filter(func(c): return shore(c) >= 0).size()
 var scholars = 0
 var faithful_n = 0
 for c in mine:
  scholars += income(c)[2]
  if f.faith and c.faith.get(f.id, 0) * 2 >= c.pop: faithful_n += 1
 var score = {
  "Agrarian": acts.get("farm", 0) * 2 + acts.get("gather", 0) * 0.5,
  "Scientific": scholars * 2.0 + f.tech.size() * 0.3,
  "Coastal": acts.get("voyage", 0) * 0.6 + coastal * 8,
  "Pastoral": acts.get("hunt", 0) * 0.8 + troops(f.id).filter(func(u): return u.kind == "Hunter-gatherer").size() * 3,
  "Military": acts.get("battle", 0) * 3 + troops(f.id).filter(func(u): return u.kind not in CIVIL).size() * 2,
  "Economic": acts.get("trade", 0) * 0.8 + f.routes.size() * 6,
  "Productive": acts.get("build", 0) * 2.0,
  "Religious": faithful_n * 8 + int(f.faith != "") * 6,
  "Cultural": held_works(f) * 5 + f.get("heritage", 0.0) * 0.04,
  "Diplomatic": acts.get("deal", 0) * 3 + friends_of(f) * 6}
 var keys = TRAD_KINDS.keys()
 keys.sort_custom(func(a, b): return score[a] > score[b] or (score[a] == score[b] and TRAD_KINDS.keys().find(a) < TRAD_KINDS.keys().find(b)))
 var needs = trad_needs(f)
 var open = keys.filter(func(k): return needs[k].any(func(row): return row[1] >= row[2]))
 return open if open else keys.slice(0, 1)

## A card in words: what it gives while its age lasts, and what it leaves for good.
func trad_words(kind, age):
 var card = "%s %d" % [kind, age]
 return ["In this age: " + Gifts.words("TRADS_NOW", card), "For good: " + Gifts.words("TRADS", card)]

func trad_count(f, kind):
 return f.trad.values().filter(func(v): return trad_kind(v) == kind).size()

## Cultures present in a settlement: the leading one, or a blend when two each hold a third.
func identity(c):
 var ranked = c.culture.keys().filter(func(k): return c.culture[k] > 0)
 ranked.sort_custom(func(a, b): return c.culture[a] > c.culture[b])
 if ranked.is_empty(): return "No shared culture yet"
 var lead = CIVS[players[ranked[0]].civ][0] if ranked[0] < players.size() else "Local"
 if ranked.size() > 1 and c.culture[ranked[1]] * 3 >= c.pop and c.culture[ranked[0]] * 3 >= c.pop:
  var second = CIVS[players[ranked[1]].civ][0] if ranked[1] < players.size() else "local"
  return "Blended %s and %s culture" % [lead, second]
 return lead + " culture"

## Hasty reform brings unrest.
func unrest(f):
 if not f.gov:return 0.
 return clamp(0.4*int(turmoil(f))+.12*int(strained(f)),0.,1.)

## A government changed before its time leaves the country in turmoil; hasty policy reform only strains it.
func turmoil(f):return f.get("turmoil",0)>turn
func strained(f):return f.get("strain",0)>turn

## What a people's government and policies add per settlement, or to the whole people for "pow".
func rule_bonus(f,key):
 var total=0
 if GOVS.has(f.gov):total+=GOVS[f.gov][3].get(key,0)
 for k in f.people:
  if PEOPLE.has(k):total+=Patrons.PASSIVE[PEOPLE[k][0]][0].get(key,0)
 for k in f.policies:
  if POLICIES.has(k):total+=POLICIES[k][2].get(key,0)
 return total

## Something shook people's trust in those who rule: every city loses a little loyalty.
func shake(f, n):
 for c in towns(f.id): c.loyalty = clampf(c.get("loyalty", 100.0) - n, 5.0, 100.0)

## Everything a people has ever made of its culture: each city's yield every turn, and what great deeds add at once.
## The cultural victory counts it.
func honor(f, n): f.heritage = f.get("heritage", 0.0) + n

## Culture is held by people, not stored. Influence is population times its bonuses, and it is what
## carries a culture into its own settlements and those nearby.
func city_influence(c,v=null):
 if c.owner>=players.size():return 0.
 if v==null:v=income(c)
 return c.pop*(1.+v[4]*.1)

## How far a people's influence stands above or below the average of every living people, in percent.
func influence_lead(f):
 var sum = 0.0
 var n = 0
 for o in players:
  if o.has("dormant") or not towns(o.id): continue
  sum += influence(o)
  n += 1
 return 0 if n < 2 or sum <= 0.0 else roundi(100.0 * (influence(f) * n / sum - 1.0))

## Culture made so far, with the visitors who came to see it.
func legacy(f): return int(f.get("heritage", 0.0) + 10.0 * f.tourism)

func influence(f,live=false):
 if live or not f.has("influence"):
  f.influence=0.
  for c in towns(f.id):f.influence+=city_influence(c)
  f.influence+=Heavens.influence_all(self,f)
 return f.influence

## Every servant of a faith can spread it to a settlement on or beside its tile, a set number of times.
## The last time spends the unit.
func preach_target(u):
 for i in [u.at] + world.tiles[u.at].adj:
  var c = city_at(i)
  if c == null:
   var q = post_at(i)
   if q and q.type == "Free" and q.id not in p.war: c = q.city
  if c and c.owner not in p.war and c.faith.get(p.id, 0) < c.pop: return c
 return null

func preach(u):
 if not p.faith: return "Found a faith first"
 if not u.mp: return "No movement left"
 var target = preach_target(u)
 if target == null: return "Stand on or beside a settlement that is not fully converted"
 var spent = Faiths.convert(self, u, target)
 act("worship")
 log_event(p.id, "%s reached %s%s" % [p.faith, target.name, "" if spent else "   ·   %d more" % u.charges])
 if target.owner < players.size() and target.owner != p.id: log_event(target.owner, "Missionaries of " + p.faith + " reached " + target.name)
 if spent:
  if u.has("person"): p.people.erase(u.person)
  units.erase(u)
 return ""

## Two empty tiles lie between any two settlements, whether they belong to a great people or a city state. Barbarians
## keep only the ground right beside their fires: see beside_camp.
func crowded(id, but = null):
 var ring = world.patch(id, 2)
 return cities.any(func(c): return c.at in ring) or posts.any(func(q): return not is_same(q, but) and q.type != "Warden" and q.at in ring) or beside_camp(id, but)

## Whether a barbarian camp stands on a tile or right beside it.
func beside_camp(id, but = null):
 var ring = [id] + world.tiles[id].adj
 return beasts.any(func(b): return b.kind == Hordes.CAMP and b.at in ring) or posts.any(func(q): return q.type == "Warden" and not is_same(q, but) and q.at in ring)

## Border guards clear out a barbarian camp on ground that a settlement takes in.
func clear_camp(id, owner):
 var f = players[owner] if owner < players.size() else null
 for b in beasts.duplicate(): if b.kind == Hordes.CAMP and b.at == id: Hordes.evict(self, f, b)
 for q in posts: if q.type == "Warden" and q.at == id and not q.has("star") and not q.get("fallen", false): Clans.evict(self, f, q)

## A tile that a city has built on stays with that city.
func built_on(id):
 var t = world.tiles[id]
 return t.has("urban") or t.get("wonder", "") != "" or cities.any(func(c): return id in c.get("sites", {}).values())

## A new settlement takes its hex and the free ones around it, and the hexes of its own people that no older city stands beside or has built on.
func share_land(id, who):
 var land = []
 for j in [id] + world.tiles[id].adj:
  var holder = null
  for c in cities: if j in land_of(c): holder = c
  if holder != null:
   if holder.owner != who or j != id and (j in world.tiles[holder.at].adj or built_on(j)): continue
   for c in cities: c.land.erase(j)
  land.append(j)
 return land

## Why no settlement can stand on a tile, or "" where one can.
func settle_why(i, who = active):
 var t = world.tiles[i]
 if world.waterway(i) and not (t.kind == "Lake" and Gifts.can(self, players[who], "lakecity") and not t.has("natural_id")): return "Water"
 if t.get("natural_id", 0) > 0: return "A natural wonder"
 if t.has("shelf"): return "The sea will come back over this ground"
 if t.kind in ["Mountains", "Volcano"]: return "Too steep"
 if t.owner not in [-1, who] or post_at(i): return "Held by another people"
 if built_on(i): return "A city has built here"
 if t.get("fallout", 0) > turn: return "Radioactive ash"
 if beside_camp(i): return "Barbarians camp right beside it"
 if crowded(i): return "Too close to another settlement"
 return ""

## The same for one kind of settler. Colonists go only where others would be too far from home.
func site_why(i, kind, who = active):
 var why = settle_why(i, who)
 return Colonies.check(self, players[who], i) if why == "" and kind == "Colonist" else why

## The ground round a band of settlers: {tile: [no, far, dry, water or best, whether fresh water is at hand, what speaks for it]}
func settle_lens(u, view = -1):
 var out = {}
 var kind = u.get("kind", "Settler")
 var rank = []
 # The best places are sought near the band and wherever the player is looking.
 var close = {}
 for i in world.patch(u.at, 9): close[i] = true
 if view >= 0 and world.near(view, u.at) > 2.5: for i in world.patch(view, 9): close[i] = true
 for i in p.seen:
  if world.tiles[i].water and world.tiles[i].kind != "Lake": continue
  if site_why(i, kind, u.owner):
   out[i] = ["no", false, ""]
   continue
  var t = world.tiles[i]
  var wet = Life.spring(self, {"at": i})
  # What distance would take from the loyalty of a settlement here, each turn.
  var toll = Colonies.cost(self, players[u.owner], i, kind == "Colonist")
  if kind == "Settler" and Colonies.beyond(self, players[u.owner], i) > 0.0:
   out[i] = ["far", wet, "", toll]
   continue
  out[i] = ["water" if wet else "dry", wet, "", toll]
  if not close.has(i): continue
  var score = 7.0 * int(wet) + 2.0 * int(t.form == "Coast") - world.near(u.at, i) * 0.5
  var food = 0
  var goods = []
  for j in [i] + t.adj:
   if j not in p.seen: continue
   var n = food_yield(world.tiles[j])
   food += n
   score += n * 1.2
   var r = shown_res(world.tiles[j])
   if r and r not in goods:
    goods.append(r)
    score += 3.0 if Works.RES.has(r) and Works.RES[r][7] else 1.5
  rank.append([score, i, food, goods])
 rank.sort()
 rank.reverse()
 var best = []
 for r in rank:
  if best.size() >= 3: break
  if best.any(func(b): return world.near(b, r[1]) < 2.5): continue
  best.append(r[1])
  out[r[1]] = ["best", out[r[1]][1], "   ·   ".join([ "Fresh water" if out[r[1]][1] else "No fresh water", "%d food" % r[2]] + r[3].slice(0, 2)), out[r[1]][3]]
 return out

func found(u):
 if not u.mp: return "No movement left"
 var t = world.tiles[u.at]
 if u.kind == "Hunter-gatherer" and not has("Fire"): return "Learn Fire to build a camp"
 if u.kind not in ["Hunter-gatherer", "Settler", "Colonist"]: return "A settler is needed"
 var afloat = t.kind == "Lake" and Gifts.can(self, p, "lakecity") and not t.has("natural_id")
 if world.waterway(u.at) and not afloat: return "A settlement needs dry ground. The river is for boats"
 if t.has("shelf"): return "This is dry sea floor. The sea comes back as the ice melts"
 if t.get("natural_id", 0) > 0: return "Nobody settles on a natural wonder. Found the town beside it"
 if t.kind in ["Mountains", "Volcano"] or t.owner not in [-1, p.id] or post_at(u.at): return "Choose habitable land that no other people holds"
 if built_on(u.at): return "A city has already built here"
 if world.tiles[u.at].get("fallout", 0) > turn: return "Radioactive ash covers this ground"
 if beside_camp(u.at): return "Barbarians camp right beside this ground. Break their camp first"
 if crowded(u.at): return "Leave two empty tiles between this and any city or city state"
 var venture = u.kind == "Colonist"
 if venture and Colonies.check(self, p, u.at): return Colonies.check(self, p, u.at)
 var count = towns(p.id).size()
 # The first name of the people's own list that no settlement bears: one that is gone gives its name back.
 var name = Names.next(self, p)
 var c = {"at": u.at, "owner": p.id, "name": name, "pop": 1, "people": 1.0, "census": 1, "food": 0, "desks": {}, "prod": 0, "job": "", "built": [], "culture": {}, "faith": {}, "works": [], "focus": "Balanced", "hp": 100, "locked": [], "born": turn, "first_age": p.age, "roving": u.kind == "Hunter-gatherer"}
 if not venture: c.bound = p.id
 c.roots = p.id
 if u.kind == "Hunter-gatherer":
  if count == 0 and not p.get("camped", false): gain(p, "Wood", 1)
  p.camped = true
 elif count:
  gain(p, "Wood", 2)
  gain(p, "Stone", 1)
 world.tiles[u.at].improvement = ""
 if afloat: raise_bed(u.at)
 c.land = share_land(u.at, p.id)
 cities.append(c)
 Creeds.founded(self, p, c)
 claim_land()
 if not c.has("loyalty"): c.loyalty = Loyalty.plain(self, c)
 u.mp = 0
 # The band that founds a camp settles down and becomes its first residents.
 unload(u, c)
 if count:
  Gifts.event(self, p, "found", c)
  act("found")
 tally(p)
 units.erase(u)
 see_town(p, c)
 seat()
 log_event(p.id, name + " founded")
 if stretch(p): log_event(p.id, "You hold %d settlements and can govern %d   ·   every one grows more slowly, and the farthest turn from you first" % [governed(p), reach_of_rule(p)])
 if venture: Colonies.start(self, c)
 return ""

## A day of hunting and gathering mends the band by the food of the tile. In full health, on its own people's land, the band
## brings what the tile yields to the city there: see Bands.gather.
## Ground that has been hunted over and picked bare is left alone for some turns, whoever was there. Players are not told how many.
const FORAGE = 10
const FALLOW = 5
func gathered(i): return turn - world.tiles[i].get("gathered", -FALLOW) < FALLOW
func forage_heal(t): return FORAGE * food_yield(t)
func harvest(u):
 if u.owner != active or u.kind != "Hunter-gatherer": return "A hunter-gatherer is needed"
 if u.mp <= 0: return "No movement left"
 if gathered(u.at): return "Already gathered here"
 var healed = mini(full_hp(u) - u.hp, forage_heal(world.tiles[u.at]))
 if healed <= 0: return Bands.gather(self, u)
 u.hp += healed
 u.mp = 0
 world.tiles[u.at].gathered = turn
 act("forage")
 log_event(p.id, "Hunted and gathered   ·   +%d HP" % healed)
 return ""

func food_yield(t):
 # Worked wonders give the food they are known for, even where the ground itself bears none.
 if t.get("natural_id", 0) > 0: return maxi(Planet.NATURALS[t.natural_id][4], ground_food(t))
 return ground_food(t)

## Ground that was burnt, drowned, parched or buried in ash gives less until it has healed, and for some turns after that more.
func ground_food(t):
 var n = sound_food(t)
 if t.water: return n
 return (n if t.get("ill", -1) < turn else int(n * Perils.bounty(t, turn) + 0.4)) + Perils.silt(t, turn)

## Game feeds whoever hunts there, long before anyone thinks of the herds as something to keep.
func sound_food(t): return maxi(0, world.tile_food(t, t.res if t.res in Planet.ANIMALS else shown_res(t)) + Climate.Epochs.harvest(self, t))

func material_tile(t, f):
 var key = shown_res(t, f)
 return key in industry.RAW or Works.RES.get(key, ["", 0, 0])[2] > 0 or Works.INFRA.get(t.improvement, {}).get("prod", 0) > 0 or not Planet.sources(t).is_empty()

## Jobs that need schooling: one place, and one more for each of these in the same city, up to three. Everything else can be done
## by anyone: one place in early buildings, two from the Middle Ages on and three in the works of the industrial age.
const MOST_PLACES = 3
const SCHOOLED = {"Library": ["School", "University"], "School": ["Library", "University"], "University": ["Library", "Laboratory"], "Observatory": ["School", "University"],
 "Bank": ["Library", "University"], "National bank": ["School", "University"], "Stock exchange": ["School", "University"], "Hospital": ["School", "University"], "Broadcast tower": ["School", "University"],
 "Laboratory": ["School", "University"], "Electronics plant": ["University", "Laboratory"], "Research lab": ["University", "Laboratory"], "Quantum lab": ["University", "Research lab"]}
func schooled(k): return SCHOOLED.get(Instead.WORKS.get(k, k), [])
## How many can work in this building of this city.
func places(c, k):
 var job = desk(k)
 if not job: return 0
 var by = schooled(k)
 return mini(MOST_PLACES, 1 + by.filter(func(o): return o in c.built).size()) if by else job[0]
## The kinds of building that find more places when this one stands.
func opens_jobs(k): return SCHOOLED.keys().filter(func(o): return k in SCHOOLED[o])

## Jobs inside a city's buildings: [places, which yield, how much each worker adds]. See places for those that need schooling.
## Yields run food, industry, gold, science, culture.
var desk_cache = {}
func desk(k):
 if desk_cache.has(k): return desk_cache[k]
 var out = []
 if k in BUILD and k not in WONDERS:
  var text = BUILD[k][2]
  var era = address(BUILD[k][0])[0]
  var n = 1 + int(era >= 6) + int(era >= 10)
  if "science" in text: out = [n, 3, 3]
  elif "gold" in text: out = [n, 2, 3]
  elif "food" in text: out = [n, 0, 3]
  elif "influence" in text: out = [n, 4, 2]
  elif "industry" in text or "per resident" in text or "into" in text: out = [n, 1, 3]
  elif k in ["Museum", "Sacred site"]: out = [n, 4, 2]
  elif k == "Barracks": out = [1, 1, 2]
  elif k == "Hospital": out = [1, 3, 2]
 desk_cache[k] = out
 return out

const FOCUS = ["Balanced", "Food", "Production", "Gold", "Science", "Culture"]
## How each focus values [food, industry, gold, science, culture, raw materials].
const FOCUS_WEIGHTS = {"Balanced": [1.0, 0.5, 0.5, 0.5, 0.5, 2.0], "Food": [2.4, 0.3, 0.3, 0.3, 0.3, 0.4], "Production": [0.8, 1.6, 0.2, 0.2, 0.2, 6.0], "Gold": [0.8, 0.2, 2.6, 0.2, 0.2, 0.5], "Science": [0.8, 0.2, 0.2, 2.6, 0.2, 0.5], "Culture": [0.8, 0.2, 0.2, 0.2, 2.8, 0.5]}
var trade_web = {}  # who trades with whom this turn, see Trade.fineries
var work_cache = {}
var snapshot = false

## Where every resident works: tiles on the land, places in buildings, and hands left over in the center.
## Pinned places are filled first. Everyone else follows the city's focus, and a hungry city looks for food.
## While a turn is being worked out, a town's posts are kept until something about the town changes.
var brisk = false
var shifts = {}
func assign(c):
 if snapshot and work_cache.has(c.at): return work_cache[c.at]
 var mark = 0
 if brisk:
  mark = hash([turn, active, c.pop, c.built, c.focus, c.owner, p.id, players[c.owner].tech.size() if c.owner < players.size() else 0, c.locked, c.get("desks", {}), c.get("urban", [])])
  if shifts.has(c.at) and shifts[c.at][0] == mark: return shifts[c.at][1]
 var f = players[c.owner] if c.owner < players.size() else p
 var spots = []
 var ground: Array = world.tiles
 var fishing: bool = has("Fishing", f)
 var laws: Array = Gifts.laws(self, f, c) if c.owner < players.size() else []
 for i: int in territory(c):
  var t: Dictionary = ground[i]
  var land: String = t.kind
  if (land == "Mountains" or land == "Volcano") and not t.has("natural_id") or t.get("fallout", 0) > turn: continue
  if not fishing and t.get("navigable", false) and i != c.at and t.improvement == "": continue
  var v = Works.yields(self, t, f)
  v[0] += food_yield(t)
  v.append(int(material_tile(t, f)))
  var bare = v
  if laws:
   # What the people's bonuses add here counts in the choice too.
   var more = Gifts.per_tile(self, f, i, laws)
   v = v.duplicate()
   for j in 5: v[j] += more[j]
  spots.append([i, v])
  var room: int = Works.seats(t, f)
  if room > 1:
   var by = Works.helping(bare) + [0]
   for n in range(1, room): spots.append([Vector2i(i, n), by])
 for k in c.built:
  var d = desk(k)
  if not d or c.pop < 2: continue
  var v = [0, 0, 0, 0, 0, 0]
  v[d[1]] = d[2]
  if d[1] == 2 and not has("Currency", f): continue
  for n in places(c, k): spots.append([k, v])
 var out = {}
 var pinned = c.get("desks", {})
 for hungry in 2:
  var w = FOCUS_WEIGHTS.get(c.focus, FOCUS_WEIGHTS.Balanced).duplicate()
  if hungry: w[0] = maxf(w[0] * 2.5, 2.4)
  # Best first, then by name. Plain arrays compare natively, which a sorting function cannot match for speed.
  # Places nobody would take are left out from the start.
  var order = []
  for e: Array in spots:
   var score: float = 0.0
   var gives: Array = e[1]
   for j: int in 6: score += w[j] * gives[j]
   if score > 0.3: order.append([-score, str(e[0]), e[0]])
  order.sort()
  # The first family always works the center of the settlement.
  out = {"tiles": [c.at], "desks": {}, "crew": {}, "idle": 0}
  var left = c.pop - 1
  var food = 1 - 2 * c.pop + hearth(c)
  for i in c.locked:
   if left <= 0: break
   if i in out.tiles:
    if i != c.at and out.crew.get(i, 0) + 1 < Works.seats(world.tiles[i], f):
     out.crew[i] = out.crew.get(i, 0) + 1
     left -= 1
    continue
   if not spots.any(func(e): return e[0] is int and e[0] == i): continue
   out.tiles.append(i)
   left -= 1
  for k in pinned:
   if k not in c.built or not desk(k): continue
   var n = mini(left, mini(pinned[k], places(c, k)))
   if n <= 0: continue
   out.desks[k] = n
   left -= n
  for e: Array in order:
   if left <= 0: break
   var place = e[2]
   if place is int:
    if place in out.tiles: continue
    out.tiles.append(place)
   elif place is Vector2i:
    if place.x not in out.tiles or out.crew.get(place.x, 0) >= place.y: continue
    out.crew[place.x] = out.crew.get(place.x, 0) + 1
   else:
    if out.desks.get(place, 0) >= places(c, place): continue
    out.desks[place] = out.desks.get(place, 0) + 1
   left -= 1
  out.idle = left
  for e in spots:
   if e[0] is int and e[0] in out.tiles or e[0] is Vector2i and out.crew.get(e[0].x, 0) >= e[0].y: food += e[1][0]
  for k in out.desks: if desk(k)[1] == 0: food += 3 * out.desks[k]
  if food >= 0: break
 if snapshot: work_cache[c.at] = out
 if brisk: shifts[c.at] = [mark, out]
 return out

func work(c): return assign(c).tiles

## The center tile feeds at least two, whatever the ground.
func hearth(c): return maxi(0, 2 - food_yield(world.tiles[c.at]))

## Industry spent on an order so far. Nothing is stored: work belongs to the order it was done for, and an
## order put aside keeps what was done on it.
func progress(c, k = ""):
 if not k: k = c.job
 if not k: return 0
 var kept = c.get("spent", {}).get(k, 0)
 var on = c.get("on", "")
 if on == k: return c.prod
 return kept + (c.prod if on == "" and k == c.job else 0)

func settle_work(c):
 var on = c.get("on", "")
 if on == c.job: return
 if not c.has("spent"): c.spent = {}
 if on:
  if c.prod > 0: c.spent[on] = c.prod
  c.prod = 0
 if c.job:
  c.prod += c.spent.get(c.job, 0)
  c.spent.erase(c.job)
 c.on = c.job

## Pin or release a resident on a tile. When everyone is pinned the oldest pin gives way.
func pin_tile(c, id):
 if id == c.at: return
 # Each click pins one more until every place is taken. The next lets them all go.
 if id in c.locked and c.locked.count(id) >= Works.seats(world.tiles[id], players[c.owner]):
  while id in c.locked: c.locked.erase(id)
 elif id in territory(c):
  while pins(c) >= c.pop - 1 and drop_pin(c): pass
  c.locked.append(id)
 work_cache.clear()
 shifts.clear()

func pin_desk(c, k, more = true):
 if not c.has("desks"): c.desks = {}
 var n = c.desks.get(k, 0)
 if more and desk(k) and n < places(c, k):
  while pins(c) >= c.pop - 1 and drop_pin(c): pass
  c.desks[k] = c.desks.get(k, 0) + 1
 elif not more and n > 0: c.desks[k] = n - 1
 if c.desks.get(k, 0) == 0: c.desks.erase(k)
 work_cache.clear()
 shifts.clear()

func pins(c): return c.locked.size() + c.get("desks", {}).values().reduce(func(a, b): return a + b, 0)
func drop_pin(c):
 if c.locked:
  c.locked.pop_front()
  return true
 for k in c.get("desks", {}):
  c.desks[k] -= 1
  if c.desks[k] <= 0: c.desks.erase(k)
  return true
 return false

func follows(c):
 return c.culture.get(c.owner, 0) * 2 >= c.pop

## The city where a faith began. It preaches far beyond its walls, draws pilgrims, and a people must hold it
## to win the world over to that faith.
## The first prophet can preach at any city in the world, a later one only where most people already follow the faith.
const SHRINES = 3
func holy_cities(id): return cities.filter(func(c): return c.get("holy", -1) == id)
func holy_ground(u, first):
 if u == null: return null
 for i in [u.at] + world.tiles[u.at].adj:
  var c = city_at(i)
  if c == null or c.has("holy") or c.get("camp", false): continue
  if first or c.faith.get(u.owner, 0) * 2 >= c.pop and holy_cities(u.owner).size() < SHRINES: return c
 return null
func bearer(k):
 for u in units: if u.get("person", "") == k: return u
 return null

func consecrate(f, chosen = null):
 var mine = towns(f.id)
 if chosen: mine = [chosen]
 if not mine: return
 var best = mine[0]
 for c in mine: if "Sacred site" in c.built and "Sacred site" not in best.built: best = c
 best.holy = f.id
 # The first shrine goes up where the prophet spoke.
 if "Sacred site" not in best.built: best.built.append("Sacred site")
 if chosen and best.owner != f.id and f.faith: spread(best, "faith", f.id, 3)
 log_event(f.id, "%s is now %s holy city of your faith" % [best.name, "the" if holy_cities(f.id).size() < 2 else "a"])

## The first holy city of a faith that its own people hold, or else any that it has.
func holy_city(id):
 var all = holy_cities(id)
 for c in all: if c.owner == id: return c
 return all[0] if all else null

func faithful(c):
 return c.faith.get(c.owner, 0) * 2 >= c.pop

func slots(c): return Treasures.slots(c).size()

## Only facilities and their power supply modify output per resident.
const BASE_MEANS = 3
## The world gives a little less than it might: fields and workshops alike.
const LEAN = 0.93
const TOIL = 0.86

## The luxuries a city brings in: worked by its people and improved as they ask to be. Each is counted once.
## While the peoples of the machine think, what a town works and has near it is read once a turn.
var wares = {}
func ware(what, c, find):
 var now = [turn, c.owner, c.pop, players[c.owner].tech.size() if c.owner < players.size() else 0]
 var hit = wares.get([what, c.at])
 if hit == null or hit[0] != now:
  hit = [now, find.call()]
  wares[[what, c.at]] = hit
 return hit[1].duplicate()

func luxuries(c, worked = null):
 if brisk and worked == null: return ware("fine", c, func(): return luxuries(c, work(c)))
 var out = []
 var f = players[c.owner] if c.owner < players.size() else null
 if f == null: return out
 for i in (worked if worked != null else work(c)):
  var t = world.tiles[i]
  var row = Works.RES.get(shown_res(t, f))
  # Whoever settles on a deposit works it from the town itself, once they know the craft that it takes.
  if row and row[7] and (row[6] == t.improvement or underfoot(c, i, f)) and t.res not in out: out.append(t.res)
 return out
## Whether a settlement stands on a deposit that its people can see and know how to work.
func underfoot(c, i, f = null):
 if i != c.at: return false
 if f == null: f = players[c.owner]
 var row = Works.RES.get(shown_res(world.tiles[i], f))
 return row != null and (row[6] == "" or not Works.INFRA.has(row[6]) or has(Works.INFRA[row[6]].tech, f))

func city_means(c):
 var rate = BASE_MEANS
 for key in c.built: rate += PRODUCTION_RATES.get(key, 0)
 if "Factory" in c.built and ("Fusion plant" in c.built or c.get("powered", false)): rate += 2
 return rate

## What a city makes. While a round is worked through, what others ask about a city that is not on the move is read once a turn.
var yields_read = {}
func income(c, worked = null):
 if not brisk or worked != null or c.owner == p.id and p.id < maxi(1, humans): return earn(c, worked)
 var now = [turn, c.pop, c.built.size(), c.owner]
 var hit = yields_read.get(c.at)
 if hit and hit[0] == now: return hit[1].duplicate()
 var out = earn(c)
 yields_read[c.at] = [now, out]
 return out.duplicate()
## Food a settlement finds for itself, whatever its people work.
## Barren country has no field, herd or fishing ground that gives a family enough, so a village there finds nothing by the way.
## A band at its camp follows the game, and a capital is brought what it needs.
const ENOUGH = 2
var lean_read = {}
func barren(c):
 if stage(c) == 0 or c.get("planetary", false) or is_capital(c): return false
 var hit = lean_read.get(c.at)
 if hit == null or hit[0] != turn or hit[1] != world.tiles[c.at].owner or hit[2] != c.get("prod", 0):
  hit = [turn, world.tiles[c.at].owner, c.get("prod", 0), not territory(c).any(func(i): return food_yield(world.tiles[i]) >= ENOUGH)]
  lean_read[c.at] = hit
 return hit[3]
func home_food(c):
 var f = players[c.owner]
 return int(world.tiles[c.at].river >= 0) + (0 if barren(c) else 1 + int(has("Domestication", f))) + 8 * int(has("Planetary Engineering", f)) + hearth(c)

func earn(c, worked = null):
 var f = players[c.owner]
 var b = c.built
 var food = home_food(c)
 var prod = c.pop * city_means(c) + 38 * int(has("Stellar Megastructures", f)) + 8 * int(has("Automation", f)) + 30 * int("Star ark" in f.projects)
 var sc = c.pop + 3 * int(has("Scholasticism", f))
 var gold = 1 + Taxes.yields(self, c)
 var cult = 0
 var coastal = shore(c) >= 0
 var real = worked == null
 if real: worked = work(c)
 var roles = assign(c)
 for k in roles.desks:
  var d = desk(k)
  var made = d[2] * roles.desks[k]
  match d[1]:
   0: food += made
   1: prod += made
   2: gold += made
   3: sc += made
   4: cult += made
 prod += roles.idle + 1
 # A besieged city cannot reach its fields.
 var cut = Siege.besieged(self, c)
 var fields = 0
 var taken = 0
 var lost = 0.0
 for i in worked:
  var extra = Works.yields(self, world.tiles[i], f)
  var poor = Nature.cut(world.tiles[i]) if not cut else 0.0
  if poor > 0.0: lost += poor * (food_yield(world.tiles[i]) + extra[0])
  if not cut or i == c.at:
   food += food_yield(world.tiles[i]) + extra[0]
   if not world.tiles[i].water:
    fields += food_yield(world.tiles[i]) + extra[0]
    if society.harvest: taken += mini(0, Climate.Epochs.harvest(self, world.tiles[i]))
  prod += extra[1]
  gold += extra[2]
  sc += extra[3]
  cult += extra[4]
  var more = roles.crew.get(i, 0)
  if more:
   # The second and third pair of hands on one piece of land add a little less than the first.
   var by = Works.helping([extra[0] + food_yield(world.tiles[i]), extra[1], extra[2], extra[3], extra[4]])
   if not cut:
    food += by[0] * more
    lost += poor * by[0] * more
    if not world.tiles[i].water: fields += by[0] * more
   prod += by[1] * more
   gold += by[2] * more
   sc += by[3] * more
   cult += by[4] * more
 # The year is felt in the fields and on the hunt: plenty at the harvest, little in winter and in the dry months.
 food += Seasons.season_food(self, c, fields, taken)
 # Where nature fails the land gives less. What the climate took already counts toward it, so nothing is lost twice.
 var worn = maxi(0, roundi(lost) + taken)
 food -= worn
 if real: c.worn = worn
 var center = c.get("urban", []).size()
 prod += 4 * center + 6 * c.get("merged", []).size()
 gold += 4 * center + 6 * c.get("merged", []).size()
 sc += 2 * center + 4 * c.get("merged", []).size()
 cult += 2 * center + 25 * int(c.get("planetary", false))
 for k in c.get("sites", {}):
  if k not in b: continue
  var pair = Works.pair(k, world.tiles[c.sites[k]])
  if pair:
   match pair[1]:
    "food": food += pair[2]
    "industry": prod += pair[2]
    "gold": gold += pair[2]
    "science": sc += pair[2]
    "culture": cult += pair[2]
 # A settlement that meets its electrical demand works longer and learns faster.
 if c.has("energy") and has("Electricity", f) and c.energy[0] > 0:
  prod += int(prod * 0.12 * c.energy[2])
  sc += int(sc * 0.2 * c.energy[2])

 if has("Language", f):
  cult+=1+int(c.pop/2.0)+3*int(has("Painting",f))
  if follows(c):
   food += 1
   cult += 1
 var local_wonders = {}
 for n in territory(c):
  var k = world.tiles[n].get("natural_id", -1)
  if k < 0 or k in local_wonders: continue
  local_wonders[k] = true
  var wonder_bonus = Planet.NATURALS[k]
  # Its culture reaches everyone who lives near. Its food and materials have to be fetched.
  if worked.any(func(j): return world.tiles[j].get("natural_id", -1) == k):
   food += wonder_bonus[4]
   prod += wonder_bonus[5]
  cult += wonder_bonus[6]
 prod+=rule_bonus(f,"prod")
 food+=rule_bonus(f,"food")
 gold+=rule_bonus(f,"gold")
 sc+=rule_bonus(f,"sch")
 cult+=rule_bonus(f,"cult")
 var blessing = Faiths.yields(self, c)
 food += blessing[0]
 prod += blessing[1]
 gold += blessing[2]
 sc += blessing[3]
 cult += blessing[4]
 for key in b:
  if not BUILD.has(key): continue
  if key in PRODUCTION_RATES or key in ["Sacred site", "Great Wall", "Museum", "Hearth"] or Faiths.HOLY.has(key): continue
  if Clans.teacher(key) >= 0 and not Clans.granted(self, f, key): continue
  var detail = BUILD[key][2].split(" ")
  var val = int(detail[0])
  match detail[1]:
   "science": sc += val
   "food": food += val
   "gold": gold += val
   "influence":cult+=int(val/10.)
   "industry": prod += val
 if Clans.granted(self, f, "Golden mile") and world.tiles[c.at].adj.any(func(j): return world.tiles[j].water):
  gold += 2
  food += 2
  cult += 1
 if Clans.granted(self, f, "Whispering oaks"):
  sc += 1
  cult += 1
 if c.get("holy", -1) == c.owner:
  cult += 3
  if has("Currency", players[c.owner]): gold += mini(12, cities.filter(func(o): return o.at != c.at and o.faith.get(c.owner, 0) * 2 >= o.pop).size())
 for w in c.works:
  var gives = Treasures.bonus(w)
  food += gives.get("food", 0)
  prod += gives.get("prod", 0)
  sc += gives.get("sci", 0)
  gold += gives.get("gold", 0)
  cult += gives.get("cult", 0)
 # What each past age is remembered for stays with the capital.
	# Identity: blended settlements trade ideas; a foreign majority strains its rulers.
 var mine = c.culture.get(c.owner, 0)
 if identity(c).begins_with("Blended"):
  cult += 2
  sc += 2
 elif c.pop >= 3 and mine * 3 < c.pop and not c.culture.is_empty(): prod = max(1, prod - 2)
 var drawn = Governors.sum(self, c, "tour")
 # Before there are airliners only half of those who would come ever set out.
 var visitors = (drawn if has("Aviation", f) else int(drawn / 2.0)) + (3 * c.works.size() + 2 * b.filter(func(x): return x in WONDERS).size() + int(cult / 8.0)) if has("Aviation", f) else 0
 if is_capital(c):
  food += space_bonus(f, "food")
  prod += space_bonus(f, "prod")
  sc += space_bonus(f, "sch")
  cult += Marvels.yields(self, f, "culture")
 prod = int(prod * (1.0 - 0.3 * unrest(f) - f.get("weariness", 0.0) * Life.DATA.strain))
 if f.id >= humans:
  var m = Rival.level(self).yield
  sc = int(sc * Rival.level(self).learn)
  prod = int(prod * m)
  food = int(food * (m if food > 0 else 1.0))
 var run_by = Governors.yields(self, c, [food, prod, sc, gold, cult])
 food = run_by[0]
 prod = run_by[1]
 sc = run_by[2]
 gold = run_by[3]
 cult = run_by[4]
 var creed = Creeds.yields(self, c, worked, [food, prod, sc, gold, cult])
 food = creed[0]
 prod = creed[1]
 sc = creed[2]
 gold = creed[3]
 cult = creed[4]
 if cut: gold = gold / 2
 if Siege.puppet(c):
  # A puppet keeps half of what it makes.
  sc = sc / 2
  gold = gold / 2
  cult = cult / 2
 elif Siege.revolting(self, c) or c.has("fell") or c.has("razing"):
  prod = 0
  sc = 0
  gold = 0
 # Every luxury worked in its fields and mines makes a city richer and prouder.
 var finery = luxuries(c, worked).size()
 gold += 2 * finery
 cult += finery
 food = int(food * LEAN)
 if c.pop == 1 and nomadic(c): food = maxi(food, 2 + CAMP.spare)
 food += int("Hearth" in b)
 prod = int(ceil(prod * TOIL))
 if statecraft.active(self, "Heritage accord"): cult += 2
 if statecraft.active(self, "Cosmic heritage"): cult += 3
 return [food - c.pop * 2, prod, sc, (gold + visitors if has("Currency", f) else 0), cult, visitors]

## Troops and buildings that belong to one people alone.
## Troops that belong to one people under any of its leaders, beside the leader's own.
const NATIONAL = {"Legion": "Rome", "Cataphract": "Byzantium"}
## The name an older campaign's unit goes by today. Two ships that belonged to one people are common now, and that people's
## own goes on under a name of its own.
func now_called(k, owner):
 if owner >= 0 and owner < players.size() and CIVS[players[owner].civ][4] in ["Paralos", "Caravela redonda"] and k == {"Paralos": "Trireme", "Caravela redonda": "Caravel"}[CIVS[players[owner].civ][4]]: return CIVS[players[owner].civ][4]
 return Lines.GONE.get(k, k)
func unique_unit(k): return  NATIONAL.has(k) or CIVS.any(func(x): return x[4] == k)
var own_orders = {}
## Settlers and hunter-gatherers that a place could make if more people lived there. The list shows them grey.
func short_handed(k, c):
 if k not in Bands.FOUNDERS or c.pop >= CAMP.order: return false
 var was = c.pop
 c.pop = CAMP.order
 var may = allowed(k, c)
 c.pop = was
 return may

func allowed(k, c):
 # Nothing is mended where the water stands or the fire burns.
 if c and Instead.repairs(self, c, k) and Perils.barred(world.tiles[order_site(k) if "@" in k else c.get("sites", {}).get(k, c.at)], turn): return false
 if "@" in k: return improve_check(c, order_name(k), order_site(k)) == ""
 # Of the roads only the newest is offered, unless its materials are lacking.
 if k in Highways.GRADES:
  var top = Highways.best(self, players[c.owner])
  if k != top and has(Works.INFRA[k].tech) and lacking(c, top).is_empty(): return false
 if k == "Levee" and has(Works.INFRA.Floodwall.tech) and lacking(c, "Floodwall").is_empty(): return false
 if k in Works.INFRA and k not in BUILD: return has(Works.INFRA[k].tech) and (stage(c) == 0 or not Works.INFRA[k].get("camp", false)) and (not obsolete(k) or territory(c).any(func(i): return mendable(k, i))) and (Clans.teacher(k) < 0 or Clans.granted(self, p, k))
 if Projects.ROWS.has(k): return Projects.check(self, players[c.owner], c, k) == ""
 # Camps send out bands, villages send out settlers.
 # Whoever leaves is a resident less, so a camp of one sends nobody.
 if k == "Hunter-gatherer": return stage(c) == 0 and c.pop >= CAMP.order
 if k in ["Settler", "Colonist"] and (stage(c) == 0 or c.pop < CAMP.order): return false
 if k == "Colonist" and Colonies.young(c): return false
 if outdated(k, c): return false
 if own_orders.is_empty():
  for x in CIVS:
   own_orders[x[4]] = true
   own_orders[x[5]] = true
 if own_orders.has(k) and k != CIVS[p.civ][4] and k != CIVS[p.civ][5]: return false
 # Camps lend their own companies, and a leader's own unit or building takes the common one's place.
 if Instead.camp_unit(k) or Instead.replaced(self, p, k): return false
 if NATIONAL.has(k) and NATIONAL[k] != RULERS[root(p.civ)][0]: return false
 # One for the whole people, in a city that already keeps a bank.
 if k == "National bank" and (not Economy.Bank.here(c) or towns(p.id).any(func(o): return k in o.built or o != c and (o.job == k or k in o.get("queue", [])))): return false
 if k in c.built or k in wonders: return false
 if k == "Hearth" and stage(c) != 0: return false
 if k == "Upgrade walls" and (c.get("wall", 9) >= era_of(p.age) or armor_of(c) <= 0 or "City walls" not in c.built): return false
 if k == "Palace" or (Clans.teacher(k) >= 0 and not Clans.granted(self, p, k)): return false
 if k == "Sacred site" and not faithful(c): return false
 if k == "Missionary" and not p.faith: return false
 if Faiths.UNITS.has(k) and k != p.get("holy", ""): return false
 if k == "Atomic bomb" and not troops(p.id).any(func(u): return u.kind in Strike.CARRIERS[k]): return false
 if k == "Nuclear missile" and not (troops(p.id).any(func(u): return Warfare.arm(u.kind) == "Submarine" or u.kind in Strike.CARRIERS[k]) or territory(c).any(func(i): return world.tiles[i].improvement == "Missile silo" and world.tiles[i].owner == p.id)): return false
 if k in UNITS and UNITS[k][7] == "Sea" and shore(c) < 0: return false
 if airborne(k) and not airfield(c): return false
 if Works.building_check(self, c, k): return false
 if k in WONDERS and has(BUILD[k][0]) and Works.wonder_sites(self, c, k).is_empty(): return false
 return has(UNITS[k][0] if k in UNITS else BUILD[k][0])

## What is missing for one more order. Everything ordered earlier has already been paid for.
func shortage(c, k): return lacking(c, k)

## Whether this city could be given any order at all.
func has_choice(c):
 if (UNITS.keys() + BUILD.keys()).any(func(k): return can_queue(k, c) and (k not in WONDERS or Works.wonder_sites(self, c, k).size() > 0)): return true
 return Works.INFRA.keys().any(func(k): return has(Works.INFRA[k].tech, players[c.owner]) and shortage(c, k).is_empty() and improve_sites(c, k).size() > 0)

## An order needs its materials in the stockpile before it can join the queue.
func can_queue(k, c):
 # Mercenaries come for gold. No city trains them.
 if Instead.for_hire(self, k): return false
 # No trader without a route to send it on.
 if k == "Merchant" and Trade.full(self, players[c.owner]): return false
 return shortage(c, k).is_empty() and allowed(k, c) and (k in UNITS or k not in Works.INFRA) and (k in UNITS or (k != c.job and k not in c.get("queue", [])))

func enqueue(k, c):
 if not can_queue(k, c): return false
 if k in WONDERS and place_choice(c, k) < 0: return false
 if "@" in k and towns(c.owner).any(func(o): return ([o.job] + o.get("queue", [])).any(func(x): return order_site(x) == order_site(k) and Highways.link(order_name(x)) == Highways.link(order_name(k)) and (o == c or not Highways.link(order_name(k))))): return false
 if not pay_order(c, k): return false
 if not Stewards.acting and k in UNITS and Stewards.run(c):
  if not c.has("by_hand"): c.by_hand = {}
  c.by_hand[k] = true
 # Steady work never ends, so whatever the player orders in a city that runs itself takes its place at once.
 if not c.job or c.job in Projects.STEADY and Stewards.run(c): c.job = k
 else:
  if not c.has("queue"): c.queue = []
  c.queue.append(k)
 return true

## Where a wonder or a sited building will stand. Wonders always take a tile of their own.
func place_choice(c, k):
 if not c.has("sites"): c.sites = {}
 if Instead.repairs(self, c, k) and c.sites.has(k): return c.sites[k]
 var spots = Works.wonder_sites(self, c, k) if k in WONDERS else Works.building_sites(self, c, k)
 if c.sites.get(k, -1) in spots: return c.sites[k]
 if k not in WONDERS:
  c.sites.erase(k)
  return -1
 if spots.is_empty(): return -1
 c.sites[k] = spots[0]
 return spots[0]

func set_site(c, k, id):
 if not c.has("sites"): c.sites = {}
 if id < 0:
  if k not in WONDERS: c.sites.erase(k)
  return true
 var spots = Works.wonder_sites(self, c, k) if k in WONDERS else Works.building_sites(self, c, k)
 if id not in spots: return false
 c.sites[k] = id
 return true

## Raise a finished work on its tile, clearing what stood there.
func raise_work(c, k):
 var id = place_choice(c, k)
 if id < 0: return
 var t = world.tiles[id]
 if k in Works.HEART and (id == c.at or t.has("urban")): return
 if k in WONDERS:
  Life.clear_forest(self, id)
  t.improvement = ""
  t.wonder = k
 else:
  t.building = k

func shore(c):
 if world.tiles[c.at].get("navigable", false): return world.tiles[c.at].river
 for j in world.tiles[c.at].adj:
  if world.waterway(j): return j
 return -1

## Start the next queued item that is still allowed.
func next_in_queue(c):
 var q = c.get("queue", [])
 while q.size() and not c.job:
  var k = q.pop_front()
  if allowed(k, c): c.job = k
  else: refund(c, k)

func produce(c):
 var k = c.job
 if not k: return
 # Work under water or in the fire waits for the next turn.
 if ("@" in k or Instead.repairs(self, c, k)) and Perils.barred(world.tiles[order_site(k) if "@" in k else c.get("sites", {}).get(k, c.at)], turn): return
 # A party that has begun to make ready waits when the camp loses its second resident for a while.
 if k in Bands.FOUNDERS and c.pop < CAMP.order and paid(c, k): return
 if not allowed(k, c):
  if k in WONDERS and wonders.has(k) and wonders[k] != p.id: log_event(p.id, "%s was finished first elsewhere   ·   %s keeps its work for the next project" % [k, c.name])
  refund(c, k)
  c.job = ""
  next_in_queue(c)
  return
 var cost_p = city_cost(c, k)
 settle_work(c)
 # Orders given by a computer people, or in an older campaign, are paid for when work begins.
 var short = {}
 if not paid(c, k):
  short = lacking(c, k)
  if short and (p.id >= humans or p.get("autopilot", false)) and import_missing(c, k): short = {}
  if not short: pay_order(c, k)
 if short:
  # Labor waits for materials without piling up forever. A computer people ships or buys what it lacks.
  c.prod = cost_p
  c.waiting = c.get("waiting", 0) + 1
  if c.waiting == 1: log_event(p.id, "%s needs %s for %s" % [c.name, ", ".join(short.keys().map(func(m): return "%d %s" % [short[m], m.to_lower()])), order_name(k)])
  if p.id >= humans and c.waiting > 3:
   c.waiting = 0
   c.job = ""
   next_in_queue(c)
  return
 if "@" in k and Highways.link(order_name(k)):
  if Highways.check(self, c, order_name(k), order_site(k)) == "" and not Highways.lay(self, c, order_name(k), order_site(k)): return
  use_paid(c, k)
  var far_end = city_at(order_site(k))
  if order_name(k) in Highways.Dykes.KINDS: log_event(p.id, "%s   ·   %ss stand along the river" % [c.name, order_name(k).to_lower()], order_site(k))
  else: log_event(p.id, "%s   ·   the %s from %s is open" % [far_end.name if far_end else "The frontier", order_name(k).to_lower(), c.name], c.at)
  act("build")
  c.job = ""
  c.on = ""
  next_in_queue(c)
  if not c.job: c.prod = 0
  return
 c.waiting = 0
 if c.prod < cost_p: return
 if not complete_item(c, k): return
 # What is left of this turn's work goes to the next order in line. With none waiting it is lost.
 var over = mini(c.prod - cost_p, maxi(0, income(c)[1]))
 c.job = ""
 c.on = ""
 next_in_queue(c)
 # Steady work goes on until there is something better to do.
 if not c.job and k in Projects.STEADY and allowed(k, c): c.job = k
 c.prod = over + c.get("boost", 0) if c.job else 0
 if c.job: c.erase("boost")

func complete_item(c, k):
 if not paid(c, k) and not pay_order(c, k): return false
 if Projects.ROWS.has(k):
  use_paid(c, k)
  Projects.finish(self, players[c.owner], c, k)
  linger(c, k)
  if k not in Projects.STEADY: log_event(p.id, "%s completed the %s project" % [c.name, k])
  return true
 if "@" in k:
  use_paid(c, k)
  improve(c, order_name(k), order_site(k))
  act("build")
  log_event(p.id, "%s finished a %s" % [c.name, order_name(k).to_lower()])
  settle_in(c, order_name(k))
  return true
 if k in UNITS:
  use_paid(c, k)
  if k in Bands.FOUNDERS:
   # The next one of its kind takes more work: see Civics.price.
   if not p.has("sent"): p.sent = {}
   p.sent[k] = p.sent.get(k, 0) + 1
  if k in Bands.FOUNDERS and c.pop >= 2 and not (k != "Hunter-gatherer" and Creeds.has(self, p, "homestead")):
   # The count of its people (Life.demographics) follows the residents.
   c.pop -= 1
   shifts.clear()
   work_cache.clear()
  var fresh = spawn(p.id, k, Siege.berth(self, p.id, k, shore(c) if UNITS[k][7] == "Sea" else c.at))
  if UNITS[k][2] > 0: fresh.xp += 6 * int("Barracks" in c.built) + Governors.sum(self, c, "xp")
  Civics.trained(self, c, fresh)
  # A unit that the player ordered here waits for the player. The governor's own go under the governor.
  if c.get("by_hand", {}).has(k): c.by_hand.erase(k)
  elif Stewards.run(c) and k not in Stewards.LEAVERS: fresh.steward = c.at
  act("train")
  if UNITS[k][7] == "Sea": act("ships")
  if Warfare.arm(k) != "": act("arm " + Warfare.arm(k))
  if k in ["Merchant", "Settler", "Colonist"]: act(k.to_lower() + "s")
 else:
  if k in WONDERS and place_choice(c, k) < 0:
   log_event(p.id, "%s has no tile left for the %s   ·   %s" % [c.name, k, Works.SITES[k].text])
   return false
  use_paid(c, k)
  if k == "Upgrade walls":
   c.erase("armor")
   c.wall = era_of(p.age)
   act("build")
   log_event(p.id, "The walls of %s are now walls of the %s Era" % [c.name, ERAS[c.wall][0]])
   return true
  c.built.append(k)
  Instead.mended(self, c, k)
  # A leader's own building does the work of the common one as well.
  if Instead.WORKS.has(k) and Instead.WORKS[k] not in c.built:
   c.built.append(Instead.WORKS[k])
   Instead.mended(self, c, Instead.WORKS[k])
  if Instead.WORKS.get(k, k) == "City walls":
   c.erase("armor")
   c.wall = era_of(p.age)
  raise_work(c, k)
  act("raise " + Instead.WORKS.get(k, k))
  Gifts.event(self, p, "build", c)
  Creeds.built(self, p, c, k)
  if k in WONDERS:
   wonders[k] = p.id
   act("wonder")
   Boons.finish(self, c, k)
   Gifts.event(self, p, "wonder", c)
   for other in players:
    if other.id != p.id: log_event(other.id, "%s completed the %s" % [label(p.id), k])
 act("build")
 log_event(p.id, c.name + " completed " + title(k))
 settle_in(c, k)
 return true

## Why a city cannot raise this improvement on a tile, or "".
## Aircraft are built only where they can take off. Helicopters move over land with the army, and need the field as well.
func airborne(k): return k in UNITS and (UNITS[k][7] == "Air" or k == "Helicopter")
func airfield(c): return territory(c).any(func(i): return world.tiles[i].improvement == "Airport")

func improve_check(c, k, id):
 var rule = Works.INFRA[k]
 if not has(rule.tech): return "Requires " + rule.tech
 if k == "Mine" and Creeds.has(self, p, "forest") or k == "Farm" and Creeds.has(self, p, "herds"): return "Your people never build this"
 if obsolete(k) and not mendable(k, id) and not paid(c, "%s@%d" % [k, id]): return "Newer methods have replaced it"
 if Clans.teacher(k) >= 0 and not Clans.granted(self, p, k): return "Only the suzerain of %s builds this" % Clans.STATES[Clans.teacher(k)][0]
 if Highways.link(k): return Highways.check(self, c, k, id)
 if world.hallowed(id): return "Nothing can be built on a natural wonder"
 var t = world.tiles[id]
 if Perils.barred(t, turn): return Perils.barred(t, turn)
 if t.get("fallout", 0) > turn: return "Radioactive ash covers this ground for %d more turns" % (t.fallout - turn)
 if id not in territory(c): return "Outside this city's land"
 if k == Terraform.DOME and territory(c).any(func(i): return world.tiles[i].improvement == k): return "This city has its sky dome"
 # A sky dome may rise in the middle of the city itself.
 if k == Terraform.DOME and id == c.at: return ""
 if k == "Airport" and airfield(c): return "This city has its airport"
 if rule.get("camp", false) and stage(c) > 0: return "Only a camp raises these"
 return "" if Civics.adapts(self, k, id) else Works.improve_check(self, id, k)

## Tiles where a city could raise an improvement, the most useful first.
func improve_sites(c, k):
 if Highways.link(k): return Highways.ends(self, c, k)
 var pool = territory(c)
 var out = pool.filter(func(i): return improve_check(c, k, i) == "")
 var score = func(i):
  var t = world.tiles[i]
  # A mound is heaped on dry ground wherever there is some.
  return 6.0 * int(t.get("broken", "") == k) - 20.0 * int(k == "Earth mound" and (t.river >= 0 or t.get("oasis", false))) + (Works.hope(self, i) if k == "Mine" else 0.0) + 4.0 * int(Works.RES.get(shown_res(t), ["", 0, 0, 0, 0, 0, ""])[6] == k) + food_yield(t) * (1.0 if k == "Farm" else -0.3) - 3.0 * int(t.improvement != "") - 0.4 * world.near(c.at, i) + float(i in c.locked)
 out.sort_custom(func(a, b): return score.call(a) > score.call(b))
 return out

func improve(c, k, id):
 var t = world.tiles[id]
 act("farm")
 act("lay " + k)
 if k in ["Farm", "Pasture", "Plantation", "Solar farm", "Coal plant", "Nuclear plant"]: Life.clear_forest(self, id, c)
 t.improvement = k
 t.erase("broken")
 if k == Terraform.DOME: Terraform.mark(self)
 t.erase("building")
 if k in ["Mine", "Oil well"]: Works.strike(self, id, k)
 var found_res = shown_res(t)
 if found_res in p.stock and Works.RES.get(found_res, ["", 0, 0, 0, 0, 0, ""])[6] == k: gain(p, found_res, 2, c)
 work_cache.clear()
 shifts.clear()
 take_root(c)

func spread(c, aspect, id, amount):
 var tally = c[aspect]
 if aspect == "faith" and statecraft.active(self, "Freedom of faith"): amount = int(ceil(amount * 1.5))
 for j in amount:
  if tally.get(id, 0) >= c.pop: break
  var held_by = 0
  for other in tally: held_by += tally[other]
  if held_by >= c.pop:
   for other in tally:
    if other != id and tally[other] > 0:
     tally[other] -= 1
     break
  tally[id] = tally.get(id, 0) + 1

func tick_city(c):
 if Siege.suffer(self, c): return
 Works.cellar(self, c)
 var worked = work(c)
 var v = income(c, worked)
 Creeds.lend(self, c, v)
 # A people with more settlements than it can govern feeds them all badly.
 var thin = stretch(p)
 if thin and v[0] > 0: v[0] = int(v[0] * maxf(0.3, 1.0 - STRETCH_GROWTH * thin))
 var cut = Siege.besieged(self, c)
 if cut and not c.get("cut", false): log_event(p.id, "%s is under siege   ·   its fields are cut off and it cannot recover" % c.name, c.at)
 elif not cut and c.get("cut", false): log_event(p.id, "The siege of %s is broken" % c.name, c.at)
 c.cut = cut
 if Siege.puppet(c): Siege.steward(self, c)
 elif Stewards.run(c): Stewards.tend(self, c)
 settle_work(c)
 if c.get("drought", 0) > 0:
  c.drought -= 1
  v[0] = min(v[0], int(v[0] * 0.35))
 c.food = v[0]
 if c.job: c.prod += v[1]
 p.stock.Gold += v[3]
 p.tourism += v[5]
 for j in worked:
  var tile = world.tiles[j]
  var key = shown_res(tile)
  if key in p.stock and (key != "Gold" or has("Currency")):
   var dug = 1 + int(Works.RES.get(key, ["", 0, 0, 0, 0, 0, ""])[6] == tile.improvement or underfoot(c, j))
   gain(p, key, dug, c)
   if tile.improvement in ["Mine", "Quarry", "Oil well"]: act("dig " + key, dug)
   society.deplete(self, world.tiles[j])
  if key == "Stone" and tile.improvement != "Quarry": key = ""
  var made = Works.INFRA.get(tile.improvement, {}).get("stock", "")
  if made and made != key:
   gain(p, made, 1, c)
   if tile.improvement in ["Mine", "Quarry", "Oil well"]: act("dig " + made)
  # Every worked hill gives a load of stone, whatever else is done there.
  if tile.kind == "Hills": gain(p, "Stone", 1, c)
  # One tile, one resource: a deposit that is being worked takes the place of loose stone and firewood.
  var offered = Planet.sources(tile) if key == "" and tile.improvement not in ["Farm", "Pasture"] else []
  for k in offered: if k not in [key, made] and k != "Stone": gain(p, k, 1, c)
  if tile.res in Planet.ANIMALS: act("hunt")
  elif key or offered: act("gather")
 grow_border(c, border_rate(c))
 Life.demographics(self, c, v[0])
 if Works.cores(c).size() < Works.core_limit(self, c):
  # Players choose where their megacities spread. Everyone else takes the best tile.
  if c.owner >= humans or p.get("autopilot", false) or Stewards.run(c):
   var wider = Works.core_choice(self, c)
   if wider >= 0: Works.urbanize(self, c, wider)
 # Walls are patched whenever a turn passes without a blow, even under siege. The people mend only when it lifts.
 var struck = c.get("struck", false)
 c.erase("struck")
 c.hp = min(c.hp + (0 if cut else (3 if struck else 8)) + Governors.sum(self, c, "mend"), city_max(c))
 if "City walls" in c.built and not c.has("wall"): c.wall = era_of(p.age)
 c.armor = armor_of(c) if struck else min(armor_of(c) + maxi(6, int(armor_max(c) * 0.12)), armor_max(c))
 var sway = city_influence(c, v)
 if has("Language"): spread(c, "culture", p.id, 1 + int(sway / 6.0))
 if p.faith: spread(c, "faith", p.id, (2 if "Sacred site" in c.built else 1) + Faiths.wide(p, "spread") + Governors.sum(self, c, "faith"))
 if c.has("holy") and players[c.holy].faith:
  # The holy city keeps preaching whoever rules it.
  for other in cities:
   if world.near(c.at, other.at) < 9.0 and (turn + other.at) % 2 == 0: spread(other, "faith", c.holy, 3 if other == c else 2)
 for other in cities:
  if other.owner == p.id: continue
  var close = world.near(c.at, other.at) < 5 or other.owner in p.routes
  if close and follows(c) and has("Language"):
   # Influence builds up abroad until it wins over whole residents.
   if not other.has("sway"):other.sway={}
   other.sway[p.id]=other.sway.get(p.id,0.)+sway/12.+v[5]/3.
   var won=int(other.sway[p.id])
   if won:
    other.sway[p.id]-=won
    spread(other,"culture",p.id,mini(won,4))
  if close and faithful(c): spread(other, "faith", p.id, 1 + int("Sacred site" in c.built) + Faiths.wide(p, "spread"))
 produce(c)

func currency():
 if not has("Currency"): return "Barter"
 var k = "Barter"
 for m in MARKETS:
  if has(m): k = m
 return k

func route_value():
 return 2 + 2 * (MARKETS.find(currency()) + 1) + 2 * int(statecraft.active(self, "Trade standards"))

## Trade lanes join real settlements. Each partner people gets a lane from your best-placed settlement
## to theirs (two after Railways); your own settlements also share food and tools along domestic lanes.
## Value grows with distance, the partner's size, goods you lack, markets and harbors. Enemy troops
## standing on a lane cut it until they leave.
func lane_path(a, b, far = 0):
 var sail = int(has("Seafaring")) + int(has("Sailing") and deep_sea())
 # The pace of ships is part of the question: steam makes a longer way by sea the quicker one.
 var key = Vector4i(a.at, b.at, sail + 4 * roundi(Trade.swell(self, p) * 20.0), far)
 if not lane_cache.has(key):
  var way = trace_lane(a, b, key.z, far)
  # Where the quickest way is longer than the range allows, the shortest one has to do.
  if far > 0 and (way.is_empty() or Trade.span(self, way) > far): way = trace_lane(a, b, sail, far)
  lane_cache[key] = way
 return lane_cache[key]

## The quickest way for a merchant: roads count for what they save, hills, jungle, marsh and unbridged rivers for what they
## cost, and so does every time the goods go on or off a ship.
## With sail 0 only land is open, 1 adds waters in sight of a shore, 2 adds the open ocean.
## One search from a settlement finds the way to every other, so it is kept until the sea ice moves or roads are built.
## Tiles nobody passes through (wonders, closed water) are still reached as the end of a road.
var lane_trees = {}
var lane_ground = PackedByteArray()
func trace_lane(a, b, sail, far = 0):
 var key = Vector3i(a.at, sail, far)
 if not lane_trees.has(key): lane_trees[key] = lane_tree(a.at, sail, far)
 var parent: PackedInt32Array = lane_trees[key]
 var here: int = b.at
 if here != a.at and parent[here] < 0: return []
 var path = []
 while here != -1:
  path.append(here)
  here = parent[here]
 path.reverse()
 return path

## What a tile of land takes from a merchant's turn, in twentieths of a move. Trade.toil says the same of a single step.
const BARE = 20
const LADE = 10
const FORD = 20
var lane_bare = PackedByteArray()
var lane_road = PackedByteArray()
var lane_river = PackedInt32Array()
## The roads of the world when lanes were last laid out.
var lane_roads = 0
func lanes_due():
 var now = 0
 for i in world.tiles.size():
  var k = world.tiles[i].get("road", "")
  if k: now = hash(Vector3i(now, i, Highways.GRADES.find(k)))
 if now == lane_roads: return
 lane_roads = now
 lane_cache.clear()
 lane_trees.clear()
 lane_ground.clear()

func lane_step(a, b, swell20, sail):
 var from = world.tiles[a]
 var to = world.tiles[b]
 var road = to.get("road", "")
 var wet = to.water or sail > 0 and to.get("navigable", false) and not road
 var was = from.water or sail > 0 and from.get("navigable", false) and not from.get("road", "")
 var n = swell20 if wet else roundi(Highways.EASE[road] * 20.0) if road in Highways.EASE else BARE * (1 + int(to.kind == "Hills") + int(to.bio == "Jungle" or to.bio in Planet.WETLANDS))
 if wet != was: n += LADE
 elif not wet and not (road and from.get("road", "")) and (from.river == b or to.river == a): n += FORD
 return n

## 0 never, 1 land, 2 water near a shore, 3 open sea, 4 a navigable river; 8 more for a natural wonder.
func survey_lanes():
 lane_ground.resize(world.tiles.size())
 lane_bare.resize(world.tiles.size())
 lane_road.resize(world.tiles.size())
 lane_river.resize(world.tiles.size())
 for i in world.tiles.size():
  var t = world.tiles[i]
  var code = 1
  if t.bio == "Sea ice" or t.kind in ["Mountains", "Volcano"] and not world.hallowed(i): code = 0
  else:
   if t.water:
    code = 3
    for j in t.adj:
     if not world.tiles[j].water:
      code = 2
      break
   elif t.get("navigable", false): code = 4
   if world.barred(i): code += 8
  lane_ground[i] = code
  var road = t.get("road", "")
  lane_road[i] = int(road != "")
  lane_river[i] = t.river
  lane_bare[i] = roundi(Highways.EASE[road] * 20.0) if road in Highways.EASE else BARE * (1 + int(t.kind == "Hills") + int(t.bio == "Jungle" or t.bio in Planet.WETLANDS))

## With far given, the search stops where a road of that length would.
func lane_tree(from: int, sail: int, far := 0):
 if lane_ground.size() != world.tiles.size(): survey_lanes()
 if sail >= 4: return quick_tree(from, sail & 3, sail >> 2, far)
 var ground: PackedByteArray = lane_ground
 var tiles: Array = world.tiles
 var cost := PackedInt32Array()
 cost.resize(tiles.size())
 cost.fill(1 << 30)
 var parent := PackedInt32Array()
 parent.resize(tiles.size())
 parent.fill(-1)
 cost[from] = 0
 var rings = [[from], [], []]
 var d := 0
 var idle := 0
 while idle < 3 and (far == 0 or d <= far * 2 + 2):
  var ring_now: Array = rings[d % 3]
  rings[d % 3] = []
  idle = 0 if ring_now else idle + 1
  for here: int in ring_now:
   if cost[here] != d: continue
   for i: int in tiles[here].adj:
    var code := ground[i]
    if code == 0: continue
    var kind := code & 7
    var n := d + (2 if kind == 1 or kind == 4 else 1)
    if cost[i] <= n: continue
    cost[i] = n
    parent[i] = here
    if code < 8 and (kind == 1 or sail > 1 or sail == 1 and kind != 3): rings[n % 3].append(i)
  d += 1
 return parent

## The same search by time instead of distance. Half tiles of range are counted along the way, so it stops where the range does.
func quick_tree(from: int, sail: int, swell20: int, far: int):
 var ground: PackedByteArray = lane_ground
 var bare: PackedByteArray = lane_bare
 var road: PackedByteArray = lane_road
 var river: PackedInt32Array = lane_river
 var tiles: Array = world.tiles
 var cost := PackedInt32Array()
 cost.resize(tiles.size())
 cost.fill(1 << 30)
 var gone := PackedInt32Array()
 gone.resize(tiles.size())
 var parent := PackedInt32Array()
 parent.resize(tiles.size())
 parent.fill(-1)
 cost[from] = 0
 const RING = 128
 var rings = []
 for k in RING: rings.append([])
 rings[0].append(from)
 var d := 0
 var idle := 0
 var most := far * 2 + 2 if far > 0 else 1 << 30
 while idle < RING:
  var ring_now: Array = rings[d % RING]
  if ring_now.is_empty():
   idle += 1
   d += 1
   continue
  rings[d % RING] = []
  idle = 0
  for here: int in ring_now:
   if cost[here] != d or gone[here] >= most: continue
   var at := ground[here] & 7
   var was := at == 2 or at == 3 or at == 4 and sail > 0 and road[here] == 0
   for i: int in tiles[here].adj:
    var code := ground[i]
    if code == 0: continue
    var kind := code & 7
    var wet := kind == 2 or kind == 3 or kind == 4 and sail > 0 and road[i] == 0
    var n := d + (swell20 if wet else bare[i])
    if wet != was: n += LADE
    elif not wet and (road[i] == 0 or road[here] == 0) and (river[here] == i or river[i] == here): n += FORD
    if cost[i] <= n: continue
    cost[i] = n
    parent[i] = here
    gone[i] = gone[here] + (1 if kind == 2 or kind == 3 else 2)
    if code < 8 and (kind == 1 or sail > 1 or sail == 1 and kind != 3): rings[n % RING].append(i)
  d += 1
 return parent

func goods_near(c, plain = false):
 if brisk and not plain: return ware("near", c, func(): return goods_near(c, true))
 var out = {}
 for i in [c.at] + world.tiles[c.at].adj:
  var r = shown_res(world.tiles[i], players[c.owner] if c.owner < players.size() else p)
  if r: out[r] = true
 return out

## Trade lanes are the journeys of merchants on the road. Partners are whoever they call on.
func update_lanes(): Trade.sync(self)

func send(id, choice):
 offers.append({"from": p.id, "to": id, "kind": choice, "turn": turn})
 if p.id < humans: return
 if not p.has("asked"): p.asked = {}
 p.asked["%d %s" % [id, choice]] = turn

## Requests from computer-led rulers that a player has yet to answer.
func asks(id):
 return offers.filter(func(o): return o.to == id and o.from >= humans)

## Two peoples have met once either has seen a settlement of the other.
func met(a, b):
 return towns(b.id).any(func(c): return c.at in a.seen) or towns(a.id).any(func(c): return c.at in b.seen)

func shift(f, id, n):
 f.opinion[id] += n
 players[id].opinion[f.id] = f.opinion[id]

## A computer-led ruler takes stock of each player: seek trade, maps or an alliance, press a demand or denounce them.
func petition():
 if (turn + p.id * 2) % 6 or not towns(p.id): return
 for id in humans:
  var f = players[id]
  if id == p.id or f.has("dormant") or not towns(id) or not met(f, p) or asks(id).any(func(o): return o.from == p.id): continue
  # Every so often a ruler comes with a bargain of their own.
  if (turn + p.id * 5) % 12 == 0 and turn - p.get("asked", {}).get("%d Deal" % id, -99) >= 10:
   var mine = Parley.overture(self, f, p)
   if mine and Parley.check(self, f, p, mine) == "":
    send_deal(id, Parley.flip(mine))
    continue
  if id in p.war: continue
  var grudge = p.get("grudges", {}).get(id, 0.0)
  var mood = p.opinion[id] + Temperament.warmth(self, p) - grudge
  var wants = []
  if mood <= -12 or grudge >= 12: wants = ["Ultimatum", "Denounce"]
  else:
   if p.opinion[id] >= 20 and id not in p.allies: wants.append("Alliance")
   if accord_gate(id, "Trade pact") == "": wants.append("Trade pact")
   if p.opinion[id] >= 10: wants.append("Exchange maps")
  for kind in wants:
   if turn - p.get("asked", {}).get("%d %s" % [id, kind], -99) < 20: continue
   diplomacy(id, kind)
   if asks(id).any(func(o): return o.from == p.id): break

func answer(proposal, accept):
 var sender = players[proposal.from]
 if proposal.kind == "Deal":
  offers.erase(proposal)
  if accept: return Parley.seal(self, sender, p, proposal.deal)
  if sender.id >= humans: shift(sender, p.id, -1)
  log_event(sender.id, label(p.id) + " declined your proposal")
  return ""
 if proposal.kind == "Denounce":
  if accept:
   var coin = has("Currency")
   if (p.stock.Gold < 8 if coin else p.stock.Wood < 4): return "Amends cost 8 gold" if coin else "Amends cost 4 wood"
   spend(p, "Gold" if coin else "Wood", 8 if coin else 4)
   if coin and has("Currency", sender): sender.stock.Gold += 8
   if not coin: gain(sender, "Wood", 4)
   remember(sender, p.id, -minf(10.0, sender.get("grudges", {}).get(p.id, 0.0)), label(p.id) + " made amends")
  shift(sender, p.id, 12 if accept else -3)
  if accept: sender.get("denounced", {}).erase(p.id)
  offers.erase(proposal)
  return ""
 offers.erase(proposal)
 if not accept and sender.id >= humans:
  shift(sender, p.id, -10 if proposal.kind == "Ultimatum" else -2)
  if proposal.kind == "Ultimatum": remember(sender, p.id, 6.0, label(p.id) + " refused our demand")
 if not accept:
  log_event(sender.id, label(p.id) + " declined your proposal")
  return ""
 var recipient = p
 p = sender
 var msg = diplomacy(recipient.id, proposal.kind, true)
 p = recipient
 if msg: log_event(p.id, msg)
 return msg

## Military strength a people can bring to bear.
func might(id):
 var total = 0
 for u in troops(id): total += power(u)
 return total

## How an AI people weighs a proposal: interests, temperament, trust and memory of past wrongs.
func weigh(f, choice):
 var them = p.id
 var grudge = f.get("grudges", {}).get(them, 0.0)
 var temper = Temperament.warmth(self, f)
 var mood = p.opinion[f.id] + temper - grudge
 match choice:
  "Trade pact":
   if mood < -10: return "They still resent you. Relations %d, grievance %d" % [p.opinion[f.id], int(grudge)]
  "Exchange maps":
   if grudge >= 10: return "They do not trust you with their maps yet"
  "Alliance":
   var common = p.war.any(func(x): return x in f.war)
   if mood + (20 if common else 0) < 12: return "They see no reason to bind themselves to you"
  "Embassy":
   if mood < -20: return "They will not receive your envoys"
  "Open borders", "Migration accord":
   if mood < 5: return "They do not trust your people inside their borders"
  "Research pact":
   if mood < 10: return "They will not share their scholars with you"
  "Defensive pact":
   if mood < 18: return "They will not bind themselves to defend you"
  "Non-aggression":
   if mood < -5 and might(f.id) > might(them): return "They prefer to keep their options open"
  "Ultimatum":
   if might(f.id) * 1.6 > might(them): return "They refuse your threats"
  "Peace with reparations":
   if might(f.id) > might(them) * 0.8: return "They will not pay to end a war they can still fight"
  "Vassalage":
   if might(f.id) > might(them) * 0.45: return "They would rather fight on"
  "Make peace":
   if Creeds.has(self, p, "honor"): return ""
   var since = f.get("war_since", {}).get(them, turn)
   var weaker = might(f.id) < might(them) * 0.8
   if turn - since < 6 and not weaker: return "They want to press the war a while longer"
   if f.id >= humans and turn - since < 60 and Rival.presses(self, f, them): return "They are winning, and mean to go on until nothing is left to take"
 return ""

func remember(f, who, amount, note):
 if not f.has("grudges"): f.grudges = {}
 f.grudges[who] = f.grudges.get(who, 0.0) + amount
 if not f.has("memory"): f.memory = []
 f.memory.push_front("Turn %d   ·   %s" % [turn, note])
 if f.memory.size() > 6: f.memory.pop_back()

## An act of war: the peace ends at once, whatever was agreed.
func provoke(id):
 if id == p.id or id in p.war: return
 diplomacy(id, "Declare war")
 if Creeds.has(self, p, "dharma"): return
 if id not in p.war: p.war.append(id)
 if id < players.size() and p.id not in players[id].war:
  players[id].war.append(p.id)
  mark_war(p, players[id])

## Why no gift can go to this people, clan or city state now: each takes one a turn.
func gift_bar(id, f = p): return "They had your gift this turn. The next can go out next turn" if f.get("gifted", {}).get(id, -1) == turn else ("You are at war with them" if id < players.size() and id in f.war else "")
func gifted(f, id):
 if not f.has("gifted"): f.gifted = {}
 f.gifted[id] = turn

func diplomacy(id, choice, approved = false):
 if id >= statecraft.FAR: return Starfolk.treat(self, p, galaxy.polities[id - statecraft.FAR].name, choice)
 if choice in ["Offer gift", "Embassy", "Recruit guide", "Peace with reparations", "Ultimatum"] and not has("Currency"): return "Requires Currency"
 var f = players[id] if id < players.size() else null
 if f and choice == "Declare war" and p.id >= humans and Scenario.calm(self): return "The powers wait to see how things fall out"
 if f and id >= humans and not approved and choice in ["Exchange maps", "Trade pact", "Alliance", "Make peace", "Embassy", "Open borders", "Research pact", "Defensive pact", "Non-aggression", "Migration accord", "Ultimatum", "Peace with reparations", "Vassalage"]:
  var refusal = weigh(f, choice)
  if refusal:
   log_event(p.id, label(id) + " declined   ·   " + refusal)
   return refusal
 var gate = accord_gate(id, choice) if f else ""
 if gate: return gate
 if f and id < humans and not approved and choice in ["Exchange maps", "Trade pact", "Alliance", "Make peace", "Embassy", "Open borders", "Research pact", "Defensive pact", "Non-aggression", "Migration accord", "Ultimatum", "Peace with reparations", "Vassalage"]:
  if choice == "Make peace" and has("Currency") and p.stock.Gold < 12: return "Peace costs 12 gold"
  if choice == "Alliance" and p.opinion[id] < 20: return "Reach 20 relations first"
  if choice == "Exchange maps" and p.opinion[id] < 10: return "Reach 10 relations first"
  if p.id >= humans:
   # A ruler sends one envoy at a time and does not repeat a refused request at once.
   if offers.any(func(o): return o.from == p.id and o.to == id): return "An envoy is already waiting"
   if turn - p.get("asked", {}).get("%d %s" % [id, choice], -99) < (8 if choice == "Make peace" else 20): return "They were asked not long ago"
  if not offers.any(func(o): return o.from == p.id and o.to == id and o.kind == choice): send(id, choice)
  return "Your proposal awaits a reply."
 if not f and choice in ["Hire mercenaries", "Become suzerain", "Pay tribute", "Incite raid", "Settle the clan", Clans.JOIN]: return Clans.act(self, p, posts[id - players.size()], choice)
 match choice:
  "Offer gift":
   if gift_bar(id): return gift_bar(id)
   if p.stock.Gold < 8: return "You need 8 gold"
   gifted(p, id)
   p.stock.Gold -= 8
   if f and has("Currency", f): f.stock.Gold += 8
   p.opinion[id] += 15
  "Trade pact":
   if not f: return "Send a merchant instead"
   if statecraft.active(self, "Embargo") and congress.get("target", -1) in [p.id, id]: return "The Congress embargo forbids this pact"
   sign_accord(p, f, "Trade pact")
   p.opinion[id] += 7
  "Alliance":
   if p.opinion[id] < 20: return "Reach 20 relations first"
   if id not in p.allies: p.allies.append(id)
   if f and p.id not in f.allies: f.allies.append(p.id)
   p.opinion[id] += 15
  "Declare war":
   if Creeds.has(self, p, "dharma"): return "He has renounced war for good"
   var tier = Intrigue.cause(self, p, f) if f else 2
   if statecraft.active(self, "Collective security") and f and p.id not in f.war:
    shake(p, 6.0)
    for other in players:
     if other.id != p.id: remember(other, p.id, 6.0, label(p.id) + " broke the peace the assembly guards")
   if f and "Non-aggression" in accords(p).get(id, []):
    shake(p, 5.0)
    for other in players:
     if other.id != p.id: remember(other, p.id, 8.0, label(p.id) + " broke a non-aggression pact")
   if f: unsign_all(p, f)
   for other in players:
    if f and other.id != p.id and other.id != id and "Defensive pact" in accords(other).get(id, []) and p.id not in other.war:
     other.war.append(p.id)
     if other.id not in p.war: p.war.append(other.id)
     mark_war(p, other)
     herald(p, other.id)
     log_event(other.id, "Your defensive pact with %s drew you into war with %s" % [label(id), label(p.id)])
     herald(other, p.id)
     log_event(p.id, "%s honored its pact with %s and declared war on you" % [label(other.id), label(id)])
   if f and f.get("overlord", -1) == p.id: f.erase("overlord")
   offers = offers.filter(func(o): return not (o.from in [p.id, id] and o.to in [p.id, id]))
   Trade.sever(self, p.id, id)
   p.allies.erase(id)
   if id not in p.war: p.war.append(id)
   if not f:
    # A suzerain stands by its city state.
    var post = posts[id - players.size()]
    var patron = post.get("overlord", -1)
    if patron == p.id: Clans.release(self, post)
    elif patron >= 0 and patron not in p.war: diplomacy(patron, "Declare war")
    log_event(p.id, "You are at war with " + post.label)
   else:
    for q in posts:
     if q.get("overlord", -1) == id and q.id not in p.war: p.war.append(q.id)
     if q.get("overlord", -1) == p.id and q.id not in f.war: f.war.append(q.id)
   p.opinion[id] = -40
   if f:
    f.allies.erase(p.id)
    f.war.append(p.id)
    herald(p, id)
    if not f.has("war_since"): f.war_since = {}
    f.war_since[p.id] = turn
    if not p.has("war_since"): p.war_since = {}
    p.war_since[id] = turn
    Intrigue.judge(self, f, tier)
    for other in players:
     if other.id != p.id and other.id != id and id in other.allies: remember(other, p.id, 15.0, label(p.id) + " attacked our ally " + label(id))
  "Make peace":
   if has("Currency"):
    if p.stock.Gold < 12: return "Peace costs 12 gold"
    p.stock.Gold -= 12
   p.war.erase(id)
   if f:
    truce(p, f)
    f.war.erase(p.id)
    herald_peace(p, id)
    herald_peace(f, p.id)
    remember(f, p.id, -5.0, "Peace with " + label(p.id))
   p.opinion[id] = 0
   if f:
    Gifts.event(self, p, "peace")
    Gifts.event(self, f, "peace")
    Creeds.peace(self, p, f)
  "Embassy", "Open borders", "Research pact", "Defensive pact", "Non-aggression", "Migration accord":
   if choice == "Embassy":
    if p.stock.Gold < 5: return "An embassy costs 5 gold"
    p.stock.Gold -= 5
    see(p, f.home, 2)
   sign_accord(p, f, choice)
   p.opinion[id] += 5
  "Sanctions":
   Intrigue.sanction(self, p, f)
  "Lift sanctions": Intrigue.lift(self, p, f)
  "Denounce":
   Intrigue.denounce(self, p, f)
   if p.id >= humans and id < humans: send(id, choice)
  "Ultimatum":
   var pay = min(25, f.stock.Gold)
   f.stock.Gold -= pay
   p.stock.Gold += pay
   remember(f, p.id, 10.0, label(p.id) + " forced tribute from us")
   p.opinion[id] -= 8
  "Peace with reparations":
   var pay = min(30, f.stock.Gold)
   f.stock.Gold -= pay
   p.stock.Gold += pay
   p.war.erase(id)
   f.war.erase(p.id)
   truce(p, f)
   remember(f, p.id, 4.0, "Paid reparations to " + label(p.id))
   p.opinion[id] = -5
  "Vassalage":
   p.war.erase(id)
   f.war.erase(p.id)
   truce(p, f)
   f["overlord"] = p.id
   if id not in p.allies: p.allies.append(id)
   if p.id not in f.allies: f.allies.append(p.id)
   log_event(p.id, label(id) + " became your vassal")
  "Recruit guide":
   if p.stock.Gold < 15: return "A guide costs 15 gold"
   p.stock.Gold -= 15
   spawn(p.id, "Spearmen", posts[id - players.size()].at)
  "Exchange maps":
   if p.opinion[id] < 10: return "Reach 10 relations first"
   if f:
    p.seen.merge(f.seen)
    f.seen.merge(p.seen)
   elif posts[id - players.size()].has("star"): Starfolk.chart(self, p, posts[id - players.size()])
   else: see(p, posts[id - players.size()].at, 6)
 if f:
  f.opinion[p.id] = p.opinion[id]
  log_event(id, label(p.id) + "   ·   " + choice)
 return ""

## Peace between two peoples covers the city states that followed them in.
## The end of a war is told in person, like its beginning.
func herald_peace(f, id):
 if id >= humans: return
 if not players[id].has("peace_news"): players[id].peace_news = []
 if f.id not in players[id].peace_news: players[id].peace_news.append(f.id)

## Lay a deal before a player: {give, take, pacts} as the sender sees it.
func send_deal(id, deal):
 offers = offers.filter(func(o): return not (o.from == p.id and o.to == id and o.kind == "Deal"))
 send(id, "Deal")
 offers[-1].deal = deal

func truce(a, b):
 for pair in [[a, b], [b, a]]: Intrigue.mark(self, pair[0], "peace_at", pair[1].id)
 for q in posts:
  if q.get("overlord", -1) == b.id: a.war.erase(q.id)
  if q.get("overlord", -1) == a.id: b.war.erase(q.id)

## When a war began, kept by both sides, so that either can tell when it has gone on long enough.
func mark_war(a, b):
 for pair in [[a, b], [b, a]]: pair[0].get_or_add("war_since", {})[pair[1].id] = turn

## A declaration of war waits here until the player it was made on has seen it delivered.
func herald(f, id):
 if id >= humans: return
 if not players[id].has("war_news"): players[id].war_news = []
 if f.id not in players[id].war_news: players[id].war_news.append(f.id)

## Treaties between two peoples, kept on both sides.
func accords(f):
 if not f.has("accords"): f.accords = {}
 return f.accords

func sign_accord(a, b, kind):
 for pair in [[a, b], [b, a]]:
  var row = accords(pair[0]).get(pair[1].id, [])
  if kind not in row: row.append(kind)
  accords(pair[0])[pair[1].id] = row
  log_event(pair[0].id, "%s signed with %s" % [kind, label(pair[1].id)])

func unsign_all(a, b):
 accords(a).erase(b.id)
 accords(b).erase(a.id)

func has_accord(a_id, b_id, kind):
 return kind in accords(players[a_id]).get(b_id, []) if a_id < players.size() and b_id < players.size() else false

## What a proposal needs before it can be made at all.
func accord_gate(id, choice):
 var f = players[id]
 var mine = accords(p).get(id, [])
 match choice:
  "Trade pact":
   if not has("Trade"): return "Requires Trade"
   if id in p.war: return "Make peace first"
   if "Trade pact" in mine: return "Already agreed"
   if "Sanctions" in mine: return "Sanctions stand between you"
  "Embassy":
   if not has("Writing"): return "Embassies need Writing"
   if "Embassy" in mine: return "An embassy is already open"
  "Open borders", "Defensive pact", "Non-aggression", "Migration accord", "Research pact":
   if "Embassy" not in mine: return "Open an embassy first"
   if choice in mine: return "Already agreed"
   if choice == "Research pact" and not has("Scholasticism"): return "Research pacts need Scholasticism"
   if id in p.war: return "Make peace first"
  "Sanctions":
   if Intrigue.imposed(self, p, f): return "Sanctions are already in place"
   if id in p.war: return "You are already at war"
   if not has("Trade"): return "Sanctions need Trade"
  "Lift sanctions":
   if not Intrigue.imposed(self, p, f): return "You have placed no sanctions on them"
  "Denounce": return Intrigue.denounce_check(self, p, f)
  "Ultimatum":
   if id in p.war: return "You are already at war"
   if might(p.id) < might(id) * 1.4: return "They do not fear you enough"
  "Peace with reparations":
   if id not in p.war: return "You are not at war"
   if might(p.id) < might(id) * 1.2: return "You are not winning this war"
  "Vassalage":
   if id not in p.war: return "Vassals are made in war"
   if might(id) > might(p.id) * 0.45 or towns(id).size() >= towns(p.id).size(): return "They are not beaten enough"
 return ""

## Ongoing treaty effects for the people whose turn is ending.
func accord_turn():
 for id in accords(p).keys():
  if id >= players.size(): continue
  var f = players[id]
  var row = accords(p)[id]
  if "Research pact" in row:
   var open = Sparks.lessons(self, p, f) if Trade.closed(self, p.id, id) == "" else []
   if open: Sparks.hear(self, p, Sparks.pick(p, open), 1.5, f, "pact")
  if "Sanctions" in row and Intrigue.imposed(self, p, f): f.stock.Gold = max(0, f.stock.Gold - 1)
 var lord = p.get("overlord", -1)
 if lord >= 0 and lord < 4:
  var tribute = max(1, towns(p.id).size())
  var pay = min(tribute, p.stock.Gold)
  p.stock.Gold -= pay
  if has("Currency", players[lord]): players[lord].stock.Gold += pay
  for enemy in players[lord].war:
   if enemy < players.size() and enemy != p.id and enemy not in p.war:
    p.war.append(enemy)
    mark_war(p, players[enemy])

func great_people():
 Boons.turn(self, p)
 Gifts.turn(self, p)
 Creeds.turn(self, p)
 Greats.turn(self, p)
 Treasures.pilgrimage(self, p)

## A prophet founds a religion with the given rites, or adds a belief to the one a people has.
func use_person(k, belief = "", rite = {}):
 if k not in p.people: return ""
 match PEOPLE[k][0]:
  "Prophet":
   if Faiths.closed(self, p): return Faiths.closed(self, p) + ". Send the prophet to spread it"
   var ground = holy_ground(bearer(k), not p.faith)
   var founding = not p.faith
   var why = Faiths.reform(self, p, belief if belief else Faiths.pick_belief(self, p)) if p.faith else Faiths.found(self, p, rite if rite else Faiths.default_rite(self, p, belief), ground)
   if why: return why
   if ground and not founding: consecrate(p, ground)
  "Merchant":
   if has("Currency"): p.stock.Gold += PEOPLE[k][2]
   else: gain(p, "Wood", 8)
  "Statesman":
   honor(p, PEOPLE[k][2])
   shake(p, -10.0)
   for other in players:
    if other.id != p.id: p.opinion[other.id] += 10
  "Explorer":
   if Greats.age(k) >= 12: Heavens.chart(self, p, PEOPLE[k][2])
   else:
    for c in cities: see(p, c.at, PEOPLE[k][2])
  "Astronaut": gain(p, "Components", PEOPLE[k][2])
  "General":
   for u in troops(p.id):
    if Warfare.fights(self, u): u.xp = maxi(u.xp, Warfare.next_level(u))
  "Admiral": p.quests.append("Fleet")
  "Engineer":
   if not towns(p.id): return "Found a settlement first"
   capital(p.id).prod += 2 * PEOPLE[k][2]
  "Scientist":
   # The one being studied first, then whatever lies nearest.
   for n in PEOPLE[k][2]:
    var aim = lore.nearest(self, p)
    if not aim or not lore.inspire(self, p, aim) or not lore.open(p, aim) or not lore.nodes[aim].needs.all(func(x): return x in p.tech): break
    lore.grant(p, aim)
    discovered(aim)
    if p.target == aim: p.target = ""
   come_of_age()
   next_study()
 if not p.has("heroes"): p.heroes = []
 if k not in p.heroes: p.heroes.append(k)
 # Artists, and anyone else remembered for a masterpiece, make one work each time they act.
 var left = Treasures.works_of(k).filter(func(w): return not legends.has(w))
 if left:
  Treasures.acquire(self, p, left[0], "Great work")
  if left.size() > 1 and PEOPLE[k][0] == "Artist":
   for u in units: if u.get("person", "") == k: u.mp = 0
   return ""
 elif PEOPLE[k][0] == "Artist": Treasures.acquire(self, p, "Art of " + k, "Great work")
 p.people.erase(k)
 p.served = p.get("served", 0) + 1
 units = units.filter(func(u): return u.get("person", "") != k)
 if p.has("realm"): p.realm.fleet = p.realm.fleet.filter(func(x): return x.unit.get("person", "") != k)
 return ""

## Where a great person must stand to act: most work from home territory; travellers act anywhere.
func person_ready(u):
 if not u.has("person"): return "Not a great person"
 if u.mp <= 0: return "Rest until next turn"
 var kind = PEOPLE[u.person][0]
 if kind == "Prophet" and Faiths.closed(self, players[u.owner]): return "" if preach_target(u) else "Move beside a settlement to spread your faith"
 if kind == "Prophet" and holy_ground(u, not players[u.owner].faith): return ""
 return Patrons.missing(self, u)

## Hunter-gatherers live off the land like soldiers do, so beyond home ground they need a supply line as well.
func self_fed(k): return k in CIVIL and k != "Hunter-gatherer"
## Turns until a new supply route starts to deliver.
func supply_wait(u): return maxi(0, u.get("supply_due", 0) - turn) if u.supply != -1 else 0
func supplied(u):
 if self_fed(u.kind) or UNITS[u.kind][7] in ["Air", "Space", "Missile"] or Gifts.can(self, players[u.owner], "nosupply"): return true
 return world.tiles[u.at].owner==u.owner or (u.supply!=-1 and supply_wait(u)==0 and not u.get("unpaid",false) and not supply_path(u).is_empty())

## Troops carry stores for the days without a supply line: one turn's worth at first, and more as a people learns to keep food,
## to cart it and to pack it in tins. Foragers make it last longer.
const LARDER = {"Pottery": 1, "Wheel": 1, "Steam Engine": 1, "Automation": 1}
func larder_room(u):
 var n = 1 + int(Gifts.trained(u, "forage"))
 for k in LARDER: n += int(has(k, players[u.owner]))
 return n
func larder(u): return clampi(int(u.get("larder", larder_room(u))), 0, larder_room(u))
## In reach of supply, or still living on what it carries.
func fed(u): return supplied(u) or larder(u) > 0
## With no supply and nothing left to live on, troops fight weaker, are hurt a little more by every blow and do not mend.
const UNSUPPLIED = 0.8
const EXPOSED = 1.1
func wound(u, n): return n if n <= 0 or fed(u) else roundi(n * EXPOSED)
var bare_read = {}
## The same for the map, which asks at every frame: read again when the unit or the turn has moved on.
func stranded(u):
 var key = [turn, u.at, u.supply, u.get("larder"), u.owner, world.tiles[u.at].owner, u.get("unpaid", false)]
 var hit = bare_read.get(u.uid)
 if hit == null or hit[0] != key:
  hit = [key, not fed(u)]
  bare_read[u.uid] = hit
 return hit[1]

## Supply comes for free only inside home territory. Beyond it a route must run from a settlement center:
## up to 6 tiles for 1 food a turn before coinage, and up to 12 for 1 gold afterwards.
const SUPPLY_RANGE=6
func supply_range(f):return SUPPLY_RANGE*(2 if has("Currency",f) else 1)
func supply_cost(f):
 if rule_bonus(f,"supply"):return 0
 return 2 if statecraft.active(self,"Arms limitation") else 1

## The way from a settlement to a unit, or [] if there is none in range. Enemies on the way can be left out of account.
func supply_path(u,from=-1,heed=true):
 if from<0:from=u.supply
 var home_town=city_at(from)
 if home_town==null or home_town.owner!=u.owner:return []
 var f=players[u.owner]
 var limit=supply_range(f)
 var sail=sailing(f)>=(1 if light(u.kind) else 2) or UNITS[u.kind][7]=="Sea"
 var hostile={}
 for v in units:
  if heed and v.owner in f.war:hostile[v.at]=true
 var parent={from:-1}
 var ring_now=[from]
 for depth in limit+1:
  if u.at in parent:
   var path=[]
   var here=u.at
   while here!=-1:
    path.push_front(here)
    here=parent[here]
   return path
  var next=[]
  for i in ring_now:
   for j in world.tiles[i].adj:
    if j in parent:continue
    var t=world.tiles[j]
    if j!=u.at and (t.kind in ["Mountains","Volcano"] and not world.hallowed(j) or world.barred(j) or hostile.has(j) or (world.waterway(j) and not sail) or (t.kind=="Deep ocean" and not deep_sea(f))):continue
    parent[j]=i
    next.append(j)
  ring_now=next
 return []

## Turns to lay a route. The carriers set out at once with 3 movement a turn, and supply begins the moment they arrive.
const SUPPLY_PACE=3
func supply_toil(u,path):
 var n=0
 for k in range(1,path.size()):n+=move_cost(u,path[k-1],path[k])
 return ceili(n/float(SUPPLY_PACE))-1 if n>0 else 0

## Open a supply route from whichever settlement can lay it soonest. It then stays until the unit is out of range.
func establish(u):
 if self_fed(u.kind):return "Civilians need no supply route"
 if world.tiles[u.at].owner==u.owner:return "Already supplied inside your territory"
 var best=[]
 for c in towns(u.owner):
  if world.near(c.at,u.at)>supply_range(players[u.owner])+1.:continue
  var path=supply_path(u,c.at)
  if path and (best.is_empty() or supply_toil(u,path)<supply_toil(u,best)):best=path
 if best.is_empty():return "No settlement within %d tiles can reach this unit"%supply_range(players[u.owner])
 u.supply=best[0]
 u.supply_due=turn+supply_toil(u,best)
 u.erase("unpaid")
 return ""

func pay_supply(u):
 if self_fed(u.kind):u.supply=-1
 if u.supply==-1 or world.tiles[u.at].owner==u.owner:return
 if supply_path(u,-1,false).is_empty():
  u.supply=-1
  u.erase("unpaid")
  log_event(p.id,"Supply to %s was cut   ·   out of range"%unit_name(u))
  return
 # Nothing is owed before the route is open or while enemies stand across it.
 if supply_wait(u)>0 or supply_path(u).is_empty():return
 var why=""
 var price=supply_cost(p)
 var from=city_at(u.supply)
 if has("Currency"):
  if p.stock.Gold<price:why="no gold left"
  else:p.stock.Gold-=price
 elif (at_hand(from,"Wood") if from and from.owner==p.id else held(p,"Wood"))<price:why="no wood left"
 else:spend(p,"Wood",price,from)
 # The route stays, but nothing travels along it until it is paid for again.
 if why and not u.get("unpaid",false):log_event(p.id,"Supply to %s has stopped   ·   %s"%[unit_name(u),why])
 if why:u.unpaid=true
 else:u.erase("unpaid")

func label_city(at):
 var c=city_at(at)
 return c.name if c else "a lost settlement"

func unit_name(u):
 var size = Siege.size_word(u)
 return u.get("name",u.get("person",u.get("company",u.kind)+(" "+size if size else "")))

## Send a unit home for good.
func disband(u):
 if u.owner!=active or u not in units:return "Not your unit"
 if not towns(p.id) and Bands.founder(u) and troops(p.id).filter(Bands.founder).size()<2:return "Your people would vanish with the last who can found a settlement"
 if u.has("person"):p.people.erase(u.person)
 units.erase(u)
 log_event(p.id,unit_name(u)+" disbanded")
 refresh_vision(p)
 return ""

## Strike a camp. Its people move to the other settlements. From the last one a band sets out: see Bands.part.
func disband_camp(c):
 if c.owner!=active or c not in cities:return "Not your settlement"
 if stage(c)>0:return "Only a camp can be disbanded"
 carry_off(c)
 cities.erase(c)
 var fate=Bands.part(self,c)
 Strata.town_fell(self,c,"struck and left behind")
 for u in troops(p.id):
  if u.supply==c.at:u.supply=-1
 claim_land()
 update_lanes()
 seat()
 log_event(p.id,"%s was disbanded   ·   %s"%[c.name,fate],c.at)
 refresh_vision(p)
 return ""

func power(u):
 var f = players[u.owner]
 var v = u.get("might", UNITS[u.kind][2]) + u.rank * 5 + (rule_bonus(f, "pow") + lore.bonus(f, "pow") if UNITS[u.kind][2] > 0 else 0)
 if UNITS[u.kind][7] == "Sea": v += 25 * f.quests.count("Fleet")
 v = Faiths.power(self, u, v)
 if UNITS[u.kind][2] > 0: v += Boons.rule(self, f, "pow") + (Boons.rule(self, f, "war") if f.war else 0) + (Boons.rule(self, f, "home") if world.tiles[u.at].owner == u.owner else 0)
 return roundi(v * (1.0 if fed(u) else UNSUPPLIED) * Siege.weight(u))

func population(id): return Bands.people(self, id)

func can_move(u, id):
 return id in world.tiles[u.at].adj and passable(u, id)

## Two of a people's own that would share a place trade tiles, if both still have moves.
func swap_with(u, id):
 var other = Siege.mate(self, u, id)
 if other == null or other.mp <= 0 or Siege.partner(self, u) or Siege.partner(self, other) or not passable(other, u.at, id): return null
 return other

## Foot, horse and siege troops at arm's length cannot fight across a sea cliff either. Shot can.
func walled_off(u, id):
 return UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and UNITS[u.kind][3] <= 1 and id in world.tiles[u.at].adj and world.edge_cliff(u.at, id)

## `sail` is what sailing() says of its people, for whoever asks about many tiles in a row.
func passable(u, id, origin = -1, sail = -1):
 if origin < 0: origin = u.at
 var mode = UNITS[u.kind][7]
 if mode in ["Missile", "Air"]: return false
 if mode == "Space": return true
 var tile = world.tiles[id]

 if tile.get("bio", "") == "Sea ice": return false
 # A town that an older game let grow on a wonder can still be reached.
 if world.barred(id) and city_at(id) == null: return false
 var here = world.tiles[origin]
 # Nobody steers out of sight of land without a compass. Whoever is already out there may still come home.
 if tile.kind == "Deep ocean" and here.kind != "Deep ocean" and not deep_sea(players[u.owner]): return false
 if mode == "Sea": return world.sailing_link(origin, id)

 # Nobody goes down a cliff to a boat or up one from it, not even at a town.
 if tile.water != here.water and world.edge_cliff(origin, id): return false
 if tile.water and tile.kind == "Lake" and light(u.kind) and Gifts.can(self, players[u.owner], "lakecity"): return true
 if tile.water: return (sail if sail >= 0 else sailing(players[u.owner])) >= (2 if tile.kind == "Deep ocean" or not light(u.kind) else 1)
 if tile.get("navigable", false) and (sail if sail >= 0 else sailing(players[u.owner])) < 1:
  var port = city_at(id)
  return port != null and port.owner == u.owner
 if tile.owner >= 0 and tile.owner < players.size() and tile.owner != u.owner and u.kind not in CIVIL and not Intrigue.hired(u):
  var f = players[u.owner]
  if tile.owner not in f.war and tile.owner not in f.allies and not has_accord(u.owner, tile.owner, "Open borders") and has("Writing", players[tile.owner]): return false
 return tile.kind not in ["Volcano", "Mountains"] or tile.get("natural_id", 0) > 0 or tile.kind == "Mountains" and Gifts.can(self, players[u.owner], "peaks")

## Land units pay terrain costs on entry. A fresh unit may spend its entire turn on a single difficult crossing, and
## starts the next turn with all its moves again.
func move_cost(u, a, b):
 if UNITS[u.kind][7] == "Sea" and world.tiles[a].water and world.tiles[b].water and world.tiles[b].kind != "Lake":
  # Sail and oar feel the ocean currents; engines shrug them off.
  if has("Steam Engine", players[u.owner]): return 1
  return 2 if world.current(world.tiles[a].p).dot((world.tiles[b].p - world.tiles[a].p).normalized()) < -0.55 else 1
 if UNITS[u.kind][7] not in ["Land", "Armor", "Siege"]: return 1
 if Creeds.has(self, players[u.owner], "andes"): return 1
 var t = world.tiles[b]
 var origin = world.tiles[a]
 var crossing = (origin.river == b or t.river == a) and not world.waterway(a) and not world.waterway(b)
 if Highways.ranked(t) > 1 and Highways.ranked(origin) > 1: return 1
 var cost = 1 + int(world.waterway(a) != world.waterway(b)) + int(crossing and not Gifts.can(self, players[u.owner], "fords"))
 if not world.waterway(b) and not t.get("road", ""): cost += int(t.kind == "Hills") + int((t.bio == "Jungle" or t.bio in Planet.WETLANDS) and not Gifts.can(self, players[u.owner], "woodsmen"))
 return cost

## Whether going to a tile means a fight: game in sight, or anyone this people is at war with.
func fights_at(u, id):
 if UNITS[u.kind][2] <= 0 or Warfare.mends(u.kind) or id < 0 or Warfare.boatbound(self, u): return false
 if id in p.vision and beast_at(id): return true
 if civilian(u): return false
 if prey(u, id): return true
 if u.kind in CIVIL: return id in p.vision and city_at(id) == null and units.any(func(v): return v.at == id and Intrigue.fair(self, u, v))
 var town = city_at(id)
 var post = post_at(id)
 if town and town.owner in p.war or post and post.id in p.war: return true
 return id in p.vision and units.any(func(v): return v.at == id and Intrigue.fair(self, u, v))

## Every tile a unit can get to before this turn is over, by the same rules step() goes by, and those
## where it would arrive to fight.
func within(u):
 var out = {}
 if u.mp <= 0 or UNITS[u.kind][7] in ["Air", "Missile"]: return out
 var blocked = {}
 for other in units: if other.owner != u.owner and other.at in p.vision and not Warfare.unseen(self, p, other): blocked[other.at] = true
 for town in cities: if town.owner != u.owner: blocked[town.at] = true
 # People without weapons walk into a free town as guests.
 for q in posts: if not q.get("fallen", false) and u.kind not in CIVIL: blocked[q.at] = true
 for b in beasts: if b.at in p.vision: blocked[b.at] = true
 var full = moves(u.owner, u.kind)
 # Moves left on arrival, kept apart for units that have had their one free ride on the rails.
 var rode = int(u.get("rode", -1) == turn)
 var best = {Vector2i(u.at, rode): u.mp}
 var open = [Vector2i(u.at, rode)]
 while open:
  var at = open.pop_front()
  var left = best[at]
  if left <= 0: continue
  for n in world.tiles[at.x].adj:
   # A step into the unknown is allowed from where the unit stands, not further on.
   if n not in p.seen and at.x != u.at: continue
   if n in blocked:
    # An attack takes any move at all, whatever the ground.
    if not out.has(n) and passable(u, n, at.x) and fights_at(u, n): out[n] = true
    continue
   if not passable(u, n, at.x): continue
   var price = move_cost(u, at.x, n)
   var rail = at.y == 0 and Highways.swift(world.tiles[n]) and Highways.swift(world.tiles[at.x])
   if rail: price = 0
   if left < mini(full, price): continue
   var rest = maxi(0, left - price)
   if rest > 0 and Warfare.held(self, u, at.x, n): rest = 0
   var key = Vector2i(n, 1 if rail else at.y)
   out[n] = true
   if rest <= best.get(key, -1): continue
   best[key] = rest
   open.append(key)
 out[u.at] = true
 return out

## Integer cost buckets give a stable least-cost search on the spherical graph.
## With a limit, the search gives up after looking at that many tiles.
func find_path(u, goal, f = null, explored = true, limit = 1000000):
 if f == null: f = p
 if goal == u.at or (explored and goal not in f.seen): return []
 var blocked = {}
 for other in units:
  if other.owner != u.owner: blocked[other.at] = true
 for town in cities:
  if town.owner != u.owner: blocked[town.at] = true
 for b in beasts:
  if b.at in f.vision: blocked[b.at] = true
 # The same rules step() goes by: armed units do not march through free towns, and an escort comes along.
 if u.kind not in CIVIL:
  for q in posts: if not q.get("fallen", false): blocked[q.at] = true
 var pal = Siege.partner(self, u)
 # Own units that have spent their moves cannot make room this turn. Go round them where that is not far.
 var parked = {}
 for v in units: if v.owner == u.owner and v != u and v.mp <= 0 and Siege.slot(self, v) == Siege.slot(self, u): parked[v.at] = true
 var parent = {u.at: -1}
 var dist = {u.at: 0}
 var buckets = [[u.at]]
 var priority = {u.at: 0}
 var cost: int = 0
 var ground: Array = world.tiles
 var seen: Dictionary = f.seen
 var sail: int = sailing(players[u.owner])
 while cost < buckets.size():
  var bucket: Array = buckets[cost]
  for here: int in bucket:
   if priority[here] != cost: continue
   if here == goal:
    var path = []
    var at = here
    while at != u.at:
     path.push_front(at)
     at = parent[at]
    return path
   limit -= 1
   if limit < 0: return []
   var spent: int = dist[here]
   for n: int in ground[here].adj:
    # Every step costs at least one, so most neighbors can be dismissed before their ground is looked at.
    var known: int = dist.get(n, 1000000)
    if spent + 1 >= known or (explored and not seen.has(n)): continue
    if n != goal and blocked.has(n): continue
    if not passable(u, n, here, sail) or pal and not passable(pal, n, here, sail): continue
    var alt: int = spent + move_cost(u, here, n) + (3 if parked.has(n) else 0) + (1 if ground[n].kind == "Deep ocean" else 0)
    if alt >= known: continue
    dist[n] = alt
    parent[n] = here

    var rank: int = alt if explored else maxi(cost, alt + int(1.45 * world.near(n, goal)))
    priority[n] = rank
    while buckets.size() <= rank: buckets.append([])
    buckets[rank].append(n)
  cost += 1
 return []

## Which turn (1 = this one) the unit reaches each step of a path.
func path_turns(u, path):
 var left = u.mp
 var usual = max(1, moves(u.owner, u.kind))
 var turn_n = 1
 var out = []
 var at = u.at
 for i in path:
  var cost = move_cost(u, at, i)
  var full = usual * afloat(u, at)
  while left < mini(full, cost):
   turn_n += 1
   left = full
  left = maxi(0, left - cost)
  at = i
  out.append(turn_n)
 return out

## Walk a unit along its stored route while it has moves. Stops when blocked or on arrival.
## What stopped the last march short, for the player to read.
var halted = ""
func follow(u):
 halted = ""
 var path = u.get("path", [])
 while path.size() and u.mp > 0 and u in units:
  var next = path[0]
  # Whoever shoots does so as soon as the end of the road is in range, as the map shows.
  if path.size() > 1 and UNITS[u.kind][3] > 1 and prey(u, path.back()):
   halted = step(u, path.back())
   path.clear()
   break
  var foe = unit_at(next)
  var town = city_at(next)
  if path.size() > 1 and ((foe and foe.owner != u.owner) or (town and town.owner != u.owner)):
   path.clear()
   break
  if u.mp < mini(moves(u.owner, u.kind), move_cost(u, u.at, next)): break
  halted = step(u, next)
  if halted != "":
   # A friend in the way may move on by next turn. Anything else ends the march.
   if Siege.mate(self, u, next) == null: path.clear()
   else: halted = "One of your units is in the way. This one goes on next turn"
   break
  path.pop_front()
 if path.is_empty(): u.erase("path")
 else: u.path = path

func march():
 for u in troops(active).duplicate():
  if u.has("path"): follow(u)

func step(u, id):
 Stewards.touch(u)
 if u.mp <= 0: return "Rest until next turn"
 var c = city_at(id)
 var target = unit_at(id)
 if Strike.flies(self, u): return rebase(u, id) if id in bases(u) else Strike.launch(self, u, id)
 var mark = prey(u, id)
 if mark: return attack(u, mark, mark.has("pop"))
 if id not in p.vision and id not in world.tiles[u.at].adj: return "Target outside your field of view"
 var free = post_at(id)
 if free and UNITS[u.kind][2] > 0 and u.kind not in CIVIL and free.id not in p.war: return "Declare war on %s first" % free.label
 if target and target.owner != p.id and not (c and c.owner == target.owner): return attack(u, target, false)
 if c and c.owner != p.id: return attack(u, c, true)
 var wild = beast_at(id)
 if wild and id in p.vision: return Wildlife.strike(self, u, wild)
 if id in world.tiles[u.at].adj and UNITS[u.kind][7] in ["Land", "Armor", "Siege"] and world.edge_cliff(u.at, id): return "Troops cannot embark or land at a cliff. Find a beach or a river mouth"
 if not can_move(u, id): return "Choose a passable adjacent tile"
 var price = move_cost(u, u.at, id)
 if u.get("rode", -1) != turn and Highways.swift(world.tiles[id]) and Highways.swift(world.tiles[u.at]): price = 0
 if u.mp < mini(moves(u.owner, u.kind), price): return "Wait for a fresh turn. This crossing costs %d moves." % price
 var escort = Siege.partner(self, u)
 if escort:
  if escort.mp <= 0: return "%s has no moves left this turn" % unit_name(escort)
  if not passable(escort, id): return "%s cannot follow there" % unit_name(escort)
  if Siege.mate(self, escort, id): return "There is no room there for both"
 var other = Siege.mate(self, u, id)
 if other and escort == null and Siege.fits_with(self, u, other):
  # The same kind and size: the two go on as one.
  Siege.join(self, u, other)
  other = null
 if other:
  other = swap_with(u, id)
  if other == null: return "One fighting unit and one civilian to a tile"
  other.mp = maxi(0, other.mp - move_cost(other, id, u.at))
  other.at = u.at
  for x in ["fortified", "path"]: other.erase(x)
 u.mp = maxi(0, u.mp - price)
 if price == 0: u.rode = turn
 if u.mp > 0 and Warfare.held(self, u, u.at, id): u.mp = 0
 if escort:
  escort.mp = maxi(0, escort.mp - maxi(price, 1 - int(price == 0)))
  if u.mp == 0 and Warfare.held(self, u, u.at, id): escort.mp = 0
  escort.at = id
  escort.erase("fortified")
  see_unit(p, escort)
 u.at = id
 if not Trade.leading: u.erase("escort")
 u.erase("fortified")
 u.erase("blockade")
 if world.waterway(id): act("voyage")
 see_unit(p, u)
 return ""

## Nothing survives at zero health, whatever brought it there.
func bury():
 for u in units.duplicate():
  if u.hp > 0: continue
  units.erase(u)
  Creeds.fallen(self, u)
  log_event(u.owner, "%s perished" % u.get("person", u.kind), u.at)

var last_combat = []

## Terrain, elevation, rivers, weather, fortification, flanking and combined arms.
## Returns [attack multiplier, defense multiplier, notes].
func combat_mods(u, target, is_city):
 var att = 1.0
 var dfn = 1.0
 var notes = []
 # Of those, the ones that speak for the defender.
 var held = []
 var here = world.tiles[u.at]
 var there = world.tiles[target.at]
 var mode = UNITS[u.kind][7]
 var ranged = UNITS[u.kind][3] > 1
 if not ranged and mode == "Land":
  if there.kind == "Hills":
   dfn *= 1.25
   notes.append("hills +25% defense")
   held.append(notes.back())
  if there.bio in ["Forest", "Jungle", "Taiga"]:
   dfn *= 1.2
   notes.append(there.bio.to_lower() + " +20% defense")
   held.append(notes.back())
  if there.bio in Planet.WETLANDS:
   att *= 0.9
   notes.append("wetland -10%")
  if there.river >= 0 and here.river < 0 and not here.water:
   att *= 0.8
   notes.append("river crossing -20%")
  var climb = there.height - here.height
  if climb < -0.03:
   att *= 1.1
   notes.append("high ground +10%")
  elif climb > 0.03:
   att *= 0.9
   notes.append("uphill -10%")
 if Warfare.embarked(self, u):
  att *= 0.5
  notes.append("in boats -50%")
 if not is_city and Warfare.embarked(self, target):
  dfn *= 0.5
  notes.append("in boats -50% defense")
  held.append(notes.back())
 var wx = skies.covering(world, target.at)
 if wx and wx.kind in ["Storm", "Snow", "Cyclone"]:
  att *= 0.7 if (ranged or mode == "Air") else 0.9
  notes.append(wx.kind.to_lower() + (" -30%" if (ranged or mode == "Air") else " -10%"))
 if not is_city and target.get("fortified", false):
  dfn *= 1.3
  notes.append("fortified +30%")
  held.append(notes.back())
 if is_city and "Great Wall" in target.built and armor_of(target) > 0:
  dfn *= 1.2
  notes.append("walls +20%")
  held.append(notes.back())
 if not is_city and behind_wall(target.at, target.owner):
  dfn *= 1.25
  notes.append("Great Wall +25%")
  held.append(notes.back())
 if there.improvement == "Fort" and there.owner == target.owner:
  dfn *= 1.5
  notes.append("fort +50%")
  held.append(notes.back())
 var gift = Gifts.battle(self, u, target, is_city)
 att *= gift[0]
 dfn *= gift[1]
 notes.append_array(gift[2])
 held.append_array(gift[2].filter(func(k): return k.begins_with("their defense")))
 var creed = Creeds.battle(self, u, target, is_city)
 if creed[1]:
  att *= creed[0]
  notes.append(creed[1])
 var fit = Warfare.matchup(self, u, target, is_city)
 att *= fit[0]
 dfn *= fit[1]
 notes.append_array(fit[2])
 held.append_array(fit[3])
 var friends = troops(u.owner).filter(func(v): return v != u and Siege.grips(self, v) and world.near(v.at, target.at) < 1.5)
 if friends.size():
  att *= 1.0 + 0.05 * min(3, friends.size())
  notes.append("support +%d%%" % (5 * min(3, friends.size())))
  # Friends on edges of the target that this unit does not stand beside threaten its flank or its back.
  var flank = friends.filter(func(v): return v.at != u.at and v.at not in here.adj).size() if u.at in there.adj else 0
  if flank:
   att *= 1.2 if flank == 1 else 1.35
   notes.append("flanked +%d%%" % (20 if flank == 1 else 35))
 var kinds = {}
 for v in friends + [u]:
  kinds["ranged" if UNITS[v.kind][3] > 1 else ("siege" if UNITS[v.kind][7] == "Siege" else UNITS[v.kind][7])] = true
 if kinds.size() >= 2:
  att *= 1.15
  notes.append("combined arms +15%")
 return [att, dfn, notes, held]

## Nuclear fallout: poison the land, warm the world and shock every people.
func fallout(at):
 for j in world.patch(at, 2):
  var c = city_at(j)
  if c and not world.tiles[j].get("domed", false): c.pollution = c.get("pollution", 0.0) + 30.0
 work_cache.clear()
 shifts.clear()
 society.warming += 0.15
 for other in players:
  if other.id != p.id:
   remember(other, p.id, 15.0, label(p.id) + " used a nuclear weapon")
   other.opinion[p.id] -= 20
 log_event(p.id, "The world recoils from the nuclear strike")

func fortify(u):
 Stewards.touch(u)
 if UNITS[u.kind][2] == 0: return "Civilians cannot fortify"
 u.fortified = true
 u.erase("guard")
 u.mp = 0
 return ""

## Fortify, but stand up again as soon as an enemy comes into sight.
func stand_guard(u):
 var why = fortify(u)
 if why: return why
 u.guard = true
 return ""

## The nearest enemy or dangerous beast this unit can see, or null.
func threat(u):
 var far = sight(u) + 0.44
 var seen = units.filter(func(v): return v.owner in players[u.owner].war) + beasts.filter(func(b): return Wildlife.KINDS[b.kind][5] in ["hunt", "raid"])
 seen = seen.filter(func(v): return players[u.owner].vision.has(v.at) and world.near(u.at, v.at) <= far)
 seen.sort_custom(func(a, b): return world.near(u.at, a.at) < world.near(u.at, b.at))
 return seen[0] if seen else null

## Guards who see an enemy ask for orders. They keep their cover until they move.
func wake_guards():
 for u in troops(p.id):
  if not u.get("guard", false): continue
  if not u.get("fortified", false):
   u.erase("guard")
   continue
  var foe = threat(u)
  if foe == null: continue
  u.erase("guard")
  u.alert = turn
  log_event(p.id, "%s on guard: %s in sight" % [unit_name(u), (unit_name(foe) if foe.has("uid") and UNITS.has(foe.kind) else foe.kind).to_lower()], u.at)

## People who carry no weapons are taken, not fought.
## Hunter-gatherers carry spears. They hunt, fight other units, guard a merchant or settlers on their tile and die if they are beaten,
## but they storm no settlement and never join into divisions.
func civilian(u): return u.kind in CIVIL and u.kind != "Hunter-gatherer"
## What a unit has when it is whole. Hunter-gatherers are hardier than any single company.
const HARDY = {"Hunter-gatherer": 150}
func full_hp(u): return HARDY.get(u.kind, 100)

func seize(u, target):
 var loser = target.owner
 var name = unit_name(target)
 if target.has("trade"): Trade.pillage(self, u, target)
 target.owner = p.id
 recount()
 target.mp = 0
 target.supply = -1
 for k in ["path", "name", "skip"]: target.erase(k)
 if target.kind == "Great person":
  players[loser].people.erase(target.person)
  p.people.append(target.person)
  legends[target.person] = p.id
 remember(players[loser], p.id, 2.0, label(p.id) + " carried off our people")
 log_event(loser, "%s captured your %s" % [label(p.id), name.to_lower()])
 log_event(p.id, "Captured a %s of %s" % [name.to_lower(), label(loser)])

## Burn what stands on enemy ground, or sack a building of a broken city next door.
func pillage_check(u):
 if u.kind in CIVIL or UNITS[u.kind][7] in ["Air", "Missile", "Space"]: return "Only fighting units pillage"
 if u.mp <= 0: return "Movement spent"
 var t = world.tiles[u.at]
 if t.owner >= 0 and Intrigue.open_to(self, u, t.owner):
  if spoils(t): return ""
  if (t.get("broken", "") or t.get("building", "") and t.get("ruined", false)) and not sacked(u): return "Nothing is left to pillage here until it is mended"
 if sacked(u): return ""
 return "Stand on enemy infrastructure, or beside an enemy city below 60% health"

## What on a tile can still be pillaged: its works first, then the building on it, then roads and lines. Each goes once, and
## cannot be pillaged again before somebody has mended it.
func spoils(t):
 if t.improvement: return "works"
 var k = t.get("building", "")
 if k and not t.get("ruined", false) and k not in WONDERS and k != "Palace" and towns(t.owner).any(func(c): return k in c.built and c.get("sites", {}).has(k) and is_same(world.tiles[c.sites[k]], t)): return "building"
 if Highways.ranked(t) > 1: return "road"
 return "line" if t.get("cable", false) or t.get("pipe", false) else ""

func sacked(u):
 for i in world.tiles[u.at].adj:
  var c = city_at(i)
  if c and c.owner in p.war and c.hp < city_max(c) * 0.6 and armor_of(c) <= 0 and c.built.any(func(k): return k not in WONDERS): return c
 return null

func pillage(u):
 var why = pillage_check(u)
 if why: return why
 var t = world.tiles[u.at]
 var loser = t.owner
 var what = ""
 Strata.blame(self, u.at, "pillaged by %s" % label(p.id))
 var prize = spoils(t) if t.owner >= 0 and Intrigue.open_to(self, u, t.owner) else ""
 if prize == "works":
  what = Instead.wreck(self, u.at)
 elif prize == "building":
  what = t.building
  for c in towns(loser):
   if c.get("sites", {}).get(what, -1) == u.at:
    Instead.damage(self, c, what)
 elif prize == "road":
  what = t.road
  t.road = "Path"
  lane_cache.clear()
 elif prize == "line":
  what = "Power lines" if t.get("cable", false) else "Water main"
  t.erase("cable" if t.get("cable", false) else "pipe")
 else:
  var c = sacked(u)
  loser = c.owner
  what = c.built.filter(func(k): return k not in WONDERS).back()
  c.built.erase(what)
  c.get("sites", {}).erase(what)
  c.get("desks", {}).erase(what)
 var loot = []
 var need = bill(what)
 for m in need:
  var n = maxi(1, int(need[m] / (1.0 if Creeds.has(self, p, "plunder") else 2.0)))
  gain(p, m, n, nearest(p, u.at))
  loot.append("+%d %s" % [n, m.to_lower()])
 if has("Currency"):
  var prize_gold = (4 + 2 * p.age) * (2 if Creeds.has(self, p, "plunder") else 1)
  p.stock.Gold += prize_gold
  loot.append("+%d gold" % prize_gold)
 u.hp = mini(100, u.hp + 15)
 if not Creeds.has(self, p, "plunder"): u.mp = 0
 work_cache.clear()
 shifts.clear()
 # A city state keeps no memory or news of its own.
 if loser < players.size():
  remember(players[loser], p.id, 2.0, label(p.id) + " pillaged our land")
  Intrigue.incident(self, loser, "wreck")
  log_event(loser, "%s pillaged a %s" % [label(p.id), what.to_lower()])
 log_event(p.id, "Pillaged a %s   ·   %s   ·   +15 HP" % [what.to_lower(), ", ".join(loot)])
 return ""

## The enemy unit or city on a tile that this unit could strike right now, or null. Missiles and aircraft reach
## any city on the map you know; everything else must be in sight.
func prey(u, id):
 if UNITS[u.kind][2] == 0 or Warfare.mends(u.kind) or u.mp <= 0 or civilian(u): return null
 if Strike.flies(self, u): return Strike.enemy_at(self, u, id) if Strike.check(self, u, id) == "" else null
 if world.near(u.at, id) > Warfare.reach(self, u) + 0.44 or id not in p.vision or walled_off(u, id): return null
 var c = city_at(id)
 # Whoever stands in a settlement of others fights as part of it: the blow falls on the settlement.
 var soft = null
 if c and c.owner != u.owner: return c if c.owner in p.war and u.kind not in CIVIL else null
 for v in units:
  if v.at != id or not Intrigue.fair(self, u, v) or Strike.flies(self, v) or Warfare.unseen(self, p, v): continue
  if not civilian(v): return v
  soft = v
 if soft: return soft
 var q = post_at(id)
 if q and q.id in p.war and u.kind not in CIVIL: return q
 return null

## Aircraft and missiles do not walk. They fly between friendly cities up to twice their striking range away.
func bases(u):
 if not Strike.flies(self, u) or u.mp <= 0 or UNITS[u.kind][7] != "Air" and u.get("aboard", -1) >= 0: return []
 var far = maxi(8, UNITS[u.kind][3]) * 2 + 0.44
 # A carrier with room on its deck is as good a field as any.
 var decks = Strike.decks(self, u).filter(func(v): return world.near(u.at, v.at) <= far).map(func(v): return v.at)
 return decks + cities.filter(func(c): return c.at != u.at and (c.owner == u.owner or c.owner in p.allies) and world.near(u.at, c.at) <= far).map(func(c): return c.at)

func rebase(u, id):
 if u.mp <= 0: return "Rest until next turn"
 if id not in bases(u): return "Choose a friendly city within %d tiles" % (maxi(8, UNITS[u.kind][3]) * 2)
 u.at = id
 u.erase("aboard")
 if city_at(id) == null: for v in Strike.decks(self, u): if v.at == id: u.aboard = v.uid
 u.mp = 0
 u.defend = false
 u.patrol = -1
 u.erase("fortified")
 see_unit(p, u)
 return ""

## Standing walls carry the guns that fire on enemy troops once a turn. Newer walls hit harder, and from the Modern Era farther.
func town_range(c): return 3 if wall_era(c) >= 3 else 2
func bombard_targets(c):
 if c.get("fired", -1) == turn or stage(c) == 0 or armor_of(c) <= 0: return []
 var f = players[c.owner]
 var out = []
 for v in units:
  if (v.owner in f.war or Intrigue.outlaw(self, f, v)) and v.at not in out and world.near(c.at, v.at) <= town_range(c) + 0.44 and f.vision.has(v.at) and not civilian(v) and not Strike.flies(self, v) and city_at(v.at) == null: out.append(v.at)
 return out

func town_blow(c, v): return wound(v, maxi(4, int((18 + 14 * wall_era(c)) * (1.0 - minf(60.0, Warfare.armor(v)) / 100.0))))

func bombard(c, id):
 if c.get("fired", -1) == turn: return "This city has already fired this turn"
 if armor_of(c) <= 0: return "Only standing walls can bombard"
 if id not in bombard_targets(c): return "No enemy troops there within %d tiles" % town_range(c)
 var v = units.filter(func(u): return u.at == id and (u.owner in players[c.owner].war or Intrigue.outlaw(self, players[c.owner], u)) and not civilian(u))[0]
 c.fired = turn
 var n = town_blow(c, v)
 v.hp -= n
 clashed(v.owner, c.at, id, -1, "Catapult" if players[c.owner].age < 8 else "Artillery", "%s fired on your %s for %d%s" % [c.name, unit_name(v).to_lower(), n, "   ·   destroyed" if v.hp <= 0 else ""])
 log_event(v.owner, "%s fired on your %s for %d" % [c.name, unit_name(v).to_lower(), n], v.at)
 log_event(c.owner, "%s fired on a %s for %d%s" % [c.name, v.kind.to_lower(), n, "   ·   destroyed" if v.hp <= 0 else ""])
 if v.hp <= 0:
  players[c.owner].victories += 1
  units.erase(v)
  log_event(v.owner, "%s was destroyed by the guns of %s" % [unit_name(v), c.name], v.at)
 shot(c.owner, c.at, id, "Catapult" if players[c.owner].age < 8 else "Artillery", v.owner)
 return ""

## Remember a computer people's shot so that the screen can show it.
func shot(owner, from, to, kind, victim):
 if owner >= humans and victim >= humans: strikes.append({"from": from, "to": to, "kind": kind, "nuke": false, "back": false, "stopped": false, "owner": owner, "bomb": "", "victim": victim})

## Strikes from the air this turn, for the screen to show: see Strike.launch.
var strikes = []
## Attacks on a human player while the others moved, for the screen to go through one by one.
var clashes = []
## Battles beyond the planet in which a person was attacked: [who, row for skybattle.gd]. Shown when their turn comes, never saved.
var sky_fights = []
func clashed(victim, from, to, uid, kind, text):
 if victim >= 0 and victim < humans and (active >= humans or uid < 0): clashes.append({"victim": victim, "from": from, "to": to, "uid": uid, "kind": kind, "text": text})

## Great weapons let go since the last picture was drawn.
var dooms = []
var flying = false
func attack(u, target, is_city):
 if civilian(u): return "They are no soldiers. They hunt animals, but attack nobody"
 if u.kind in CIVIL and (is_city or target.has("label") or city_at(target.at)): return "Hunter-gatherers fight units in the open, not settlements"
 if not is_city and not target.has("label"):
  # A unit in a settlement strengthens its defence. What is attacked is the settlement.
  var shelter = city_at(target.at)
  if shelter and shelter.owner != u.owner: return attack(u, shelter, true)
 Stewards.touch(u)
 var post = target if target.has("label") else null
 if is_city and Intrigue.hired(u) and target.owner not in p.war: return "Hired men will not storm a city without a declared war"
 if not (target.id in p.war if post else (target.owner in p.war if is_city else Intrigue.fair(self, u, target))): return "Declare war in diplomacy first"
 # Peacetime harm by hired men is laid at the door of whoever pays them.
 var victim = target.owner if not post and not Intrigue.hired(target) else -1
 var mode = UNITS[u.kind][7]
 var dist = world.near(u.at, target.at)
 if Warfare.mends(u.kind): return "They mend the wounded. They never attack"
 if Warfare.boatbound(self, u): return Warfare.BOATBOUND
 if UNITS[u.kind][2] == 0 or dist > Warfare.reach(self, u) + 0.44: return "Target outside attack range"
 if u.mp <= 0: return "Rest until next turn"
 if walled_off(u, target.at): return "A cliff stands between. Find a beach or a river mouth"
 if Strike.flies(self, u) and not flying: return Strike.launch(self, u, target.at)
 if post:
  if not flying and UNITS[u.kind][3] > 1: shot(u.owner, u.at, target.at, u.kind, u.owner)
  last_combat = []
  act("battle")
  return Clans.assault(self, u, post)
 u.mp = int(Creeds.again(self, u))
 # A submarine that strikes shows where it is until its people's next turn is over.
 if Warfare.arm(u.kind) == "Submarine": u.struck_at = turn
 if not is_city and civilian(target) and UNITS[target.kind][2] == 0 and dist < 1.5 and mode in ["Land", "Armor", "Siege", "Sea"]:
  var ground = u.at
  var robbed = target.has("trade")
  seize(u, target)
  Intrigue.incident(self, victim, "pillage" if robbed else "seize")
  if UNITS[u.kind][3] == 1 and can_move(u, target.at) and city_at(target.at) == null and beast_at(target.at) == null: u.at = target.at
  elif can_move(target, ground) and Siege.mate(self, target, ground) == null: target.at = ground
  last_combat = []
  return ""
 if not flying and UNITS[u.kind][3] > 1: shot(u.owner, u.at, target.at, u.kind, target.owner)
 var mods = combat_mods(u, target, is_city)
 var ours = Warfare.strength(self, u) * mods[0]
 var theirs = (Siege.strength(self, target, u.kind) if is_city else Warfare.strength(self, target)) * mods[1]
 var damage = Warfare.blow(ours, theirs)
 last_combat = mods[2]
 if not is_city: damage = maxi(1, int(damage * Warfare.pierce(u, target)))
 damage = int(damage * u.get("hit", 1.0))
 if is_city:
  var hit = Siege.batter(self, target, damage, u.kind)
  Siege.breach(self, target, hit[0])
  target.hp -= hit[1]
  target.struck = true
  damage = hit[0] + hit[1]
 else:
  damage = wound(target, damage)
  target.hp -= damage
 if dist < 1.5 and Warfare.exposed(self, u): u.hp -= Warfare.answer(self, u, target, is_city, ours, theirs)
 Strata.blood(self, target.at, p.id, target.owner)
 u.xp += 2
 if not is_city and target.kind not in CIVIL: target.xp += 1
 log_event(target.owner, "%s of %s struck your %s for %d" % [unit_name(u), label(p.id), target.name if is_city else unit_name(target).to_lower(), damage], target.at)
 log_event(p.id, "%s dealt %d damage" % [u.kind, damage])
 clashed(target.owner, u.at, target.at, u.uid, u.kind, "%s of %s struck your %s for %d%s" % [unit_name(u), label(p.id), target.name if is_city else unit_name(target).to_lower(), damage, "" if target.hp > 0 else ("   ·   the city falls" if is_city and dist < 1.5 and storms(u.kind) else ("" if is_city else ("   ·   captured" if civilian(target) and dist < 1.5 and mode in ["Land", "Armor", "Siege", "Sea"] else "   ·   destroyed")))])
 # Only troops who fight hand to hand can take a city. Arrows, bombs and shells leave it defenceless.
 if is_city and target.hp <= 0 and (dist > 1.5 or not storms(u.kind)):
  target.hp = 1
  log_event(p.id, "%s has no defences left. Send in melee troops to take it" % target.name)
 if target.hp <= 0:
  p.victories += 1
  Gifts.event(self, p, "win", null, u)
  Creeds.won(self, p, u)
  Faiths.victory(self, u)
  u.xp += 3
  if is_city:
   p.captures = p.get("captures", 0) + 1
   act("sack")
   log_event(target.owner, "%s has fallen to %s" % [target.name, label(p.id)], target.at)
   var loser = target.owner
   Siege.seized(self, target, loser)
   Sparks.reveal(self, p, players[loser], "conquest")
   target.owner = p.id
   recount()
   target.job = ""
   target.queue = []
   target.erase("paid")
   target.taken = turn
   target.loyalty = 45.0
   var gang = Loyalty.rebels(self, target)
   if gang: Loyalty.end(self, gang)
   target.hp = 55
   target.armor = 0
   target.locked.clear()
   target.desks = {}
   claim_land()
   see_town(p, target)
   seat()
   log_event(p.id, "Captured " + target.name)
   Gifts.event(self, p, "sack", target, u)
   Creeds.taken(self, p, target)
   for v in units.duplicate(): if v.at == target.at and v.owner != p.id and v.owner in p.war and civilian(v): seize(u, v)
   if u.hp > 0 and dist < 1.5: enter(u, target.at)
  elif Creeds.prize(self, u, target):
   target.hp = 40
   seize(u, target)
  elif civilian(target) and dist < 1.5 and mode in ["Land", "Armor", "Siege", "Sea"]:
   # Beaten hand to hand, a band is led away like anyone else without a sword.
   target.hp = 30
   seize(u, target)
   if u.hp > 0 and UNITS[u.kind][3] == 1 and can_move(u, target.at) and beast_at(target.at) == null: u.at = target.at
  else:
   if target.has("trade"): Trade.pillage(self, u, target)
   units.erase(target)
   Creeds.fallen(self, target)
   log_event(target.owner, "%s was destroyed by %s" % [unit_name(target), label(p.id)], target.at)
   # Whoever fights hand to hand takes the ground. Archers and guns stay where they shot from.
   if u.hp > 0 and dist < 1.5 and UNITS[u.kind][3] == 1 and mode in ["Land", "Armor", "Sea"] and unit_at(target.at) == null and city_at(target.at) == null and post_at(target.at) == null and beast_at(target.at) == null and passable(u, target.at): u.at = target.at
 Descent.splash(self, p, u, target.at, damage)
 if u.hp <= 0 and mode not in ["Air", "Missile"]: log_event(p.id, "%s was lost in the attack" % unit_name(u), u.at)
 if u.hp <= 0 or mode == "Missile": units.erase(u)
 if u.hp <= 0: Creeds.fallen(self, u)
 Intrigue.incident(self, victim, "attack")
 return ""

## A unit that has just taken a city moves into it. Ships lie in its harbor only where water reaches it.
func enter(u, id):
 if city_at(id) == null or city_at(id).owner != u.owner or Siege.mate(self, u, id) != null: return
 if UNITS[u.kind][7] == "Sea" and not passable(u, id): return
 var pal = Siege.partner(self, u)
 u.at = id
 for x in ["path", "fortified", "guard"]: u.erase(x)
 if pal and Siege.mate(self, pal, id) == null: pal.at = id
 if u.owner == p.id: refresh_vision(p)

func merge(u):
 var v = Siege.twin(self, u)
 if v == null: return "Bring another %s of the same size beside it" % u.kind.to_lower()
 Siege.join(self, u, v)
 return ""

## A government rules undisturbed until this many turns after it took office.
const TENURE=20

## Newer ways of ruling leave the old ones behind for good.
func gov_past(k,f=null):
 return gov_end(k)!="" and has(gov_end(k),f)
func gov_end(k):return GOV_ENDS[GOVS[k][5]] if GOVS.has(k) else ""
## Slots depend on the government alone: one under the first chiefs, five among the stars.
func policy_slots(f,k=""):
 if not k:k=f.gov
 if not GOVS.has(k):return 0
 return Boons.rule(self,f,"policy")+GOVS[k][1]+(int(wonders.values().count(f.id)/3.0) if Creeds.has(self,f,"codex") else 0)

func gov_is_free(k):
 return not p.gov or turn>=p.lock or Creeds.has(self,p,"ballot") or gov_past(p.gov) or (k in p.get("gov_offer",[]) and turn<=p.get("gov_free",0))

func gov_price():return 20+10*p.age
func policy_price():return 8+4*p.age

func change_gov(k):
 if not GOVS.has(k) or not has(GOVS[k][0]):return "Learn %s first"%(GOVS[k][0] if GOVS.has(k) else k)
 if k==p.gov:return "Already in office"
 if gov_past(k):return "%s left this behind"%gov_end(k)
 if not gov_is_free(k):
  if has("Currency"):
   if p.stock.Gold<gov_price():return "Early reform requires %d gold"%gov_price()
   p.stock.Gold-=gov_price()
  p.turmoil=turn+8
  for c in towns(p.id):
   c.loyalty=maxf(5.,c.get("loyalty",100.)-25.)
   blight(c,2)
  log_event(p.id,"The fall of the %s threw the country into turmoil"%p.gov)
 if towns(p.id):
  # Every new government may choose its seat. Players are asked where. Everyone else takes the largest city, and later
  # moves only to one that has far outgrown the old seat.
  var best = towns(p.id).reduce(func(a, b): return b if b.pop > a.pop else a)
  p.capital_free = turn + 1
  if p.id >= humans or p.get("autopilot", false):
   if not p.gov or best.pop >= 1.5 * capital(p.id).pop and capital_check(best) == "": crown(best)
  elif towns(p.id).size() > 1: p.choose_capital = true
  elif not p.gov: crown(best)
 p.gov = k
 if Creeds.has(self,p,"ballot") and k not in p.get("ruled",[]):
  p.ruled=p.get("ruled",[])+[k]
  honor(p,20*(1+p.age))
 p.lock=turn+TENURE
 p.gov_offer=[]
 p.policies=p.policies.slice(0,policy_slots(p))
 p.policy_free=maxi(p.get("policy_free",0),turn)
 return ""

## Decline the new governments on offer.
func keep_gov():
 p.gov_offer=[]

func policy_window():return turn<=p.get("policy_free",0) or Creeds.has(self,p,"edicts")

## Rewrite policies early: all slots open for the rest of the turn, at a price.
func open_policies():
 if policy_window():return ""
 if has("Currency"):
  if p.stock.Gold<policy_price():return "Early policy reform requires %d gold"%policy_price()
  p.stock.Gold-=policy_price()
 shake(p, 4.0)
 p.strain=turn+4
 p.policy_free=turn
 log_event(p.id,"Hasty policy reform strained the "+p.gov)
 return ""

## A policy serves the era it was thought of in and the one after it. Then it belongs to history: it leaves its slot and is
## not offered again.
func policy_past(k, f = null): return era_of((f if f else p).age) >= era_of(address(POLICIES[k][0])[0]) + 2
func policy_open(k, f = null): return has(POLICIES[k][0], f if f else p) and not policy_past(k, f)
func retire_policies(f):
 var gone = f.get("policies", []).filter(func(k): return not POLICIES.has(k) or policy_past(k, f) and not Creeds.has(self, f, "stele"))
 if gone.is_empty(): return
 f.policies = f.policies.filter(func(k): return k not in gone)
 f.policy_free = maxi(f.get("policy_free", 0), turn + 1)
 log_event(f.id, "%s belong%s to another age   ·   the slot%s free" % [" and ".join(gone), "s" if gone.size() == 1 else "", " is" if gone.size() == 1 else "s are"])

func policy(k):
 if not p.gov:return "Form a government first"
 if not has(POLICIES[k][0]):return "Learn %s first"%POLICIES[k][0]
 if policy_past(k) and k not in p.policies:return "%s belongs to another age"%k
 if not policy_window():return "Policies are settled until a new one is learned"
 if k in p.policies:
  if Creeds.has(self,p,"stele"):return "Laws in stone can never be dropped"
  p.policies.erase(k)
  return ""
 # What contradicts the new policy makes way for it.
 var foes=policy_foes(k).filter(func(q):return q in p.policies)
 if foes and Creeds.has(self,p,"stele"):return "%s is set in stone and forbids it"%foes[0]
 if p.policies.size()-foes.size()>=policy_slots(p):return "Every slot is in use. Remove a policy first."
 for q in foes:
  p.policies.erase(q)
  log_event(p.id,"%s cannot stand beside %s and was given up"%[q,k])
 p.policies.append(k)
 return ""
func policy_foes(k):return POLICY_FOES.filter(func(r):return k in r).map(func(r):return r[1] if r[0]==k else r[0])

## A computer people weighs what every policy it knows would bring its cities today, and takes the best: colonial law only
## with colonies to rule, and gates shut only by those who would rather be left alone.
const AIMS={"Scientific":"sci","Cultural":"cult","Economic":"gold","Domination":"prod","Religious":"cult"}
func ai_policies():
 var far=Colonies.held(self,p).size()
 var fits={"Mercantilism":far>=2,"Colonial charters":far>=1}
 for k in OPEN_GATES:fits[k]=false
 for k in SHUT_GATES:fits[k]=Temperament.kind(p)=="Isolationist"
 var home=towns(p.id)
 var made=home.map(func(c):return income(c))
 var aim=AIMS.get(Rival.plan(self,p),"")
 var worth={}
 for k in POLICIES:
  if not policy_open(k) or not fits.get(k,true):continue
  # What its second line adds grows with the age it comes from.
  var n=(2.0+address(POLICIES[k][0])[0])*home.size()+500.0*int(fits.has(k))
  for key in POLICIES[k][2]:
   var much=POLICIES[k][2][key]
   if "%" in key:
    var i=Creeds.KEYS.find(key.get_slice("%",0))
    var when=key.get_slice("%",1)
    for j in home.size():
     if Gifts.holds(self,home[j],when):n+=much*0.01*maxf(0.0,made[j][i]+(home[j].pop*2 if i==0 else 0))*(1.6 if key.begins_with(aim) and aim else 1.0)
   else:n+=much*home.size()*{"pow":1.5 if p.war else 0.4,"health":0.3,"loyal":2.0,"supply":1.0}.get(key,1.0)
  worth[k]=n
 var known=worth.keys()
 known.sort_custom(func(a,b):return worth[a]>worth[b])
 # What is set in stone stays where it is.
 var out=p.policies.duplicate() if Creeds.has(self,p,"stele") else []
 for k in known:
  if k not in out and out.size()<policy_slots(p) and not out.any(func(q):return q in policy_foes(k)):out.append(k)
 return out

## Send a mission to a body in the star system. Launch windows add a wait before departure.
func mission_check(kind, target):
 if not Projects.spacefaring(p): return Projects.waits(p)
 var m = StarSystem.MISSIONS.get(kind)
 if m == null: return "Unknown mission"
 if kind in ["Probe", "Orbital station"]: return "Built as a civilian unit in a settlement and flown there"
 if not Realms.station_at(p, target) and not Realms.home(self, target): return "Establish an orbital station here first"
 if not has(m[0]): return "Requires " + m[0]
 var body_kind = sky_of(target).kind_of(target)
 if not sky_of(target).own and not Realms.held(self, p, star_of(target)): return "Claim this star system first"
 if body_kind not in m[3]: return kind + " cannot go to this body"
 if p.space.sites.has(target): return target + " already has a " + p.space.sites[target]
 if p.space.missions.any(func(x): return x.target == target): return "A mission is already on its way"
 if kind != "Probe" and kind != "Orbital station" and not p.space.probed.has(target): return "Send a probe first"
 if p.stock.get("Components", 0) < m[1]: return "Needs %d components" % m[1]
 return ""

func launch_mission(kind, target):
 var why = mission_check(kind, target)
 if why: return why
 var plan = sky_of(target).transfer(target, turn)
 spend(p, "Components", StarSystem.MISSIONS[kind][1])
 p.space.missions.append({"kind": kind, "target": target, "launched": turn + plan[1], "arrive": turn + plan[1] + plan[0]})
 log_event(p.id, "%s bound for %s, arriving in %d turns" % [kind, target, plan[0] + plan[1]])
 return ""

## Interstellar voyages. Distant colonies grow on their own and drift apart over time.
func voyage_check(kind, target):
 var v = Galaxy.VOYAGES.get(kind)
 if v == null: return "Unknown voyage"
 if not has(v[0]): return "Requires " + v[0]
 var i = galaxy.find(target)
 if i < 0 or i == galaxy.home: return "Choose another star system"
 var st = p.stars
 if st.colonies.has(target): return "Already settled"
 if st.voyages.any(func(x): return x.target == target): return "A voyage is already underway"
 var sys = galaxy.systems[i]
 if kind != "Warp probe":
  if sys.habitable < 1: return "No habitable world known there"
  if galaxy.systems[i].has("in"): return "Too far for a voyage from home. Send a craft of the galactic age"
  if not st.probed.has(target) and kind == "Warp colony": return "Survey it with a warp probe first"
 if p.stock.get("Components", 0) < v[1]: return "Needs %d components" % v[1]
 return ""

func launch_voyage(kind, target):
 var why = voyage_check(kind, target)
 if why: return why
 var plan = galaxy.voyage(galaxy.find(target), kind)
 spend(p, "Components", Galaxy.VOYAGES[kind][1])
 p.stars.voyages.append({"kind": kind, "target": target, "launched": turn, "arrive": turn + plan[0]})
 log_event(p.id, "%s bound for %s, %d turns out" % [kind, target, plan[0]])
 return ""

func colony_state(f, name):
 var founded = f.stars.colonies.get(name, turn)
 var i = galaxy.find(name)
 var delay = galaxy.voyage(i, "Warp probe")[1] if i >= 0 else 0
 var age = turn - founded
 return {"age": age, "delay": delay, "autonomous": age > 20 + delay * 2}

func space_turn():
 if p.has("stars"):
  for v in p.stars.voyages.duplicate():
   if turn < v.arrive: continue
   p.stars.voyages.erase(v)
   p.stars.probed[v.target] = true
   if v.kind == "Warp probe": log_event(p.id, "Warp probe surveyed " + v.target)
   else:
    p.stars.colonies[v.target] = turn
    log_event(p.id, "Colony founded at " + v.target)
  var irng = RandomNumberGenerator.new()
  irng.seed = hash([world.world_seed, turn, p.id, "stars"])
  ties.turn(self, p, irng)
  cosmos.turn(self, p)
  var far = Aliens.exotics(self, p).size()
  if far and has("Currency"): p.stock.Gold += 2 * far
 if not p.has("space"): return
 for m in p.space.missions.duplicate():
  if turn < m.arrive: continue
  p.space.missions.erase(m)
  if m.kind == "Probe": p.space.probed[m.target] = true
  else: p.space.sites[m.target] = m.kind
  p.space.probed[m.target] = true
  log_event(p.id, m.kind + " established at " + m.target if m.kind != "Probe" else "Probe surveyed " + m.target)
 # What is dug stays where it was dug until a supply line takes it away.
 for at in p.space.sites:
  match p.space.sites[at]:
   "Mining station": for e in [["Iron", 3], ["Copper", 1], ["Aluminium", 1]]: Realms.put(self, p, at, e[0], e[1])
   "Helium-3 harvester": Realms.put(self, p, at, "Helium-3", 2)

## Off-world settlement: habitats placed on a body's own surface map, and terraforming.
func worlds(f):
 if not f.space.has("worlds"): f.space.worlds = {}
 return f.space.worlds

func habitat_limit(f, name): return 6 if settled(f, name) else 0

## Settlers come down from orbit and found a town where they land, as they do at home.
func settle_check(s, tile = -1):
 var name = s.at
 if s.to: return "Still under way"
 if s.scale != "planetary" or Realms.kind(self, "planetary", name) not in ["Terrestrial", "Moon", "Dwarf", "Gas giant", "Ice giant"]: return "Nowhere to land here"
 if not surface_open(p, name): return "Send a probe to %s first" % name
 var giant = Realms.kind(self, "planetary", name) in ["Gas giant", "Ice giant"]
 if giant and not has("Engineered Biospheres"): return "Floating cities in the clouds require Engineered Biospheres"
 if not giant and not breathable(p, name) and not has("Engineered Biospheres") and (tile < 0 or Terraform.dome_over(self, p, name, tile) < 0): return "Nobody can breathe here. Dome cities require Engineered Biospheres"
 if not sky_of(name).own and Realms.natives(self, p, star_of(name)): return "Another people lives here"
 for o in players: if o.id != p.id and o.id in p.war and (o.get("space", {}).get("sites", {}).get(name, "") == "Colony" or not sky_of(name).own and o.get("stars", {}).get("colonies", {}).has(star_of(name))): return "%s lives here, and you are at war" % label(o.id)
 var wd = worlds(p).get(name, {"habitats": []})
 if wd.habitats.size() >= 6: return "%s has room for no more than 6 towns" % name
 if tile in wd.habitats: return "A town already stands here"
 var others = neighbors(name)
 if wd.habitats.size() + others.size() >= 9: return "%s is full. %d towns of other peoples stand here" % [name, others.size()]
 if tile in others: return "A town of %s stands here" % label(others[tile])
 return ""

## Towns of the other players on a world, by tile. A planet can be shared.
func neighbors(name):
 var out = {}
 for o in players: if o.id != p.id and o.has("space"): for t in o.space.get("worlds", {}).get(name, {}).get("habitats", []): out[t] = o.id
 return out

## The towns of one people on a world, and what each is called.
const TOWNS = ["New Arden", "Farhope", "Tala Rise", "First Light", "Solana", "Landfall", "Seren", "Haven", "Aster", "Long Watch", "Luma", "Oria", "Dara", "Meridian", "Westering", "Kestrel", "Highgate", "Morrow", "Cinder Hall", "Tidewater", "Vesper", "Halcyon", "Anchor", "Harrow", "Starfall", "Larkspur", "Beacon", "Ostia", "Candle Hill", "Far Reach"]
## How finely another world is divided, and the direction in which each of its tiles lies from its middle.
func world_grid(name):
 # No world out here is larger than the one you came from.
 var most = roundi(sqrt((world.tiles.size() - 2) / 10.0))
 var b = sky_of(name).find(name)
 var n = nature_of(p, name)
 var part = n.size if n else (clampf(b.radius / 0.34, 0.0, 1.0) if b else 0.4)
 return clampi(roundi(lerpf(7.0, most, part)), 7, most)
var spots = {}
var frames = {}
## A bare grid as fine as that world's own, for telling which tiles lie beside which.
func world_frame(name):
 var freq = world_grid(name)
 if not frames.has(freq):
  var bare = Planet.new()
  bare.opts = {"freq": freq}
  bare.lay_grid()
  frames[freq] = bare
 return frames[freq]
func tile_spots(name):
 var freq = world_grid(name)
 if not spots.has(freq): spots[freq] = PackedVector3Array(world_frame(name).tiles.map(func(t): return t.p))
 return spots[freq]

func outposts(f, place): return f.get("space", {}).get("worlds", {}).get(place, {}).get("habitats", [])
func outpost(f, place, tile): return worlds(f).get(place, {}).get("names", {}).get(tile, TOWNS[posmod(hash([place, tile]), TOWNS.size())])
func name_outpost(f, place, tile):
 var used = {}
 for o in players: for k in o.get("space", {}).get("worlds", {}): for t in outposts(o, k): if o.id != f.id or k != place or t != tile: used[outpost(o, k, t)] = true
 var from = posmod(hash([place, tile]), TOWNS.size())
 var wd = worlds(f)[place]
 if not wd.has("names"): wd.names = {}
 for j in TOWNS.size() * 4:
  var name = TOWNS[(from + j) % TOWNS.size()] + ("" if j < TOWNS.size() else " " + str(1 + j / TOWNS.size()))
  if not used.has(name):
   wd.names[tile] = name
   return

func settle_world(s, tile):
 var why = settle_check(s, tile)
 if why: return why
 var name = s.at
 if not worlds(p).has(name): worlds(p)[name] = {"habitats": []}
 worlds(p)[name].habitats.append(tile)
 name_outpost(p, name, tile)
 p.space.probed[name] = true
 if sky_of(name).own: p.space.sites[name] = "Colony"
 elif not p.stars.colonies.has(star_of(name)): p.stars.colonies[star_of(name)] = turn
 Realms.state(p).fleet.erase(s)
 log_event(p.id, ("Town founded on " if breathable(p, name) else "Dome city founded on ") + name)
 return ""

func build_habitat(name, tile):
 if not settled(p, name): return "Settle here first"
 if not breathable(p, name) and not has("Engineered Biospheres"): return "Nobody can breathe here. Dome cities require Engineered Biospheres"
 var wd = worlds(p).get(name, {"habitats": []})
 if tile in wd.habitats: return "A habitat already stands here"
 if wd.habitats.size() >= habitat_limit(p, name): return "%s supports %d habitats" % [name, habitat_limit(p, name)]
 if Realms.purse(self, p, "Components", name) < 2: return "A habitat needs 2 components on " + name
 Realms.charge(self, p, "Components", 2, name)
 wd.habitats.append(tile)
 worlds(p)[name] = wd
 name_outpost(p, name, tile)
 log_event(p.id, ("Town founded on " if breathable(p, name) else "Dome city raised on ") + name)
 return ""

## Remaking a world, one control at a time: [name, discovery, aluminium, power, turns, icon, what it does, choices].
const ENGINES = {
"Air": ["Atmosphere control", "Climate Control", 4, 8, 6, "Environment", "Two steps of air make a sky people can breathe", ["Thicken", "Thin"]],
"Warmth": ["Climate control", "Climate Control", 3, 8, 5, "Power", "Mirrors warm a world and shades cool it", ["Warmer", "Cooler"]],
"Water": ["Water control", "Planetary Engineering", 4, 6, 6, "Water", "Ice and comets fill the low ground, step by step, from lakes to one ocean", ["Raise the seas", "Drain the seas"]],
"Life": ["Biome control", "Engineered Biospheres", 4, 6, 8, "Sow", "Seeds the country of your choice. It needs air and water first", ["Temperate", "Forest", "Jungle", "Savannah", "Swamp", "Desert", "Tundra", "Ice", "Volcanic"]],
"Land": ["Terrain control", "Megastructural Engineering", 6, 12, 10, "Mine", "Lifts and cuts the ground into another shape", ["Island world", "Archipelago", "Earth-like", "Continents", "Inland seas", "Pangaea", "Dry land"]]}

## Turning a whole world takes the science of the stellar age. The planetary age works on one region at a time.
const WHOLE = {"Air": "Stellar Engineering Science", "Warmth": "Stellar Engineering Science", "Water": "Stellar Engineering Science", "Life": "Stellar Megastructures", "Land": "Stellar Megastructures"}
## What can be done to the ground round one place: [what it does, choices].
const LOCAL = {
"Air": ["Holds warm, clean air over the land within 3 tiles, with no wall to see. All of it is then yours to shape", ["Raise a sky dome"]],
"Warmth": ["Sets the air of the dome warmer or colder until the country changes", ["Warm it", "Cool it"]],
"Water": ["Fills a lake, or drains a lake or shallow sea into new land", ["Fill a lake", "Drain it"]],
"Life": ["Plants the ground. Every four living tiles on another world bring 1 food", ["Temperate", "Forest", "Jungle", "Savannah", "Swamp", "Desert", "Tundra", "Ice"]],
"Land": ["Raises the ground or cuts it down", ["Raise mountains", "Raise hills", "Level it"]]}

const Terraform = preload("res://src/terraform.gd")
## Whole worlds remade since the map was last looked at: [{place, pick, by, lost}].
var remade = []
func region_check(name, k, pick, tile, ground = null, wide = false): return Terraform.local_check(self, p, name, k, pick, tile, ground, wide)
func reshape(name, k, pick, tile, ground = null, wide = false): return Terraform.begin_local(self, p, name, k, pick, tile, ground, wide)
## Lay the work done by hand over a world that has just been drawn.
func patch_world(_f, name, planet): Terraform.lay_over(self, name, planet)

## What has been done to a world as a whole. It is the same for everyone, whoever did it.
func made(f, name):
 for o in [f] + players: if o.get("space", {}).get("worlds", {}).get(name, {}).has("made"): return o.space.worlds[name].made
 return {"Air": 0, "Warmth": 0, "Water": 0, "Life": "", "Land": ""}
func born_alive(name):
 var b = sky_of(name).find(name)
 return b != null and (b.get("living", false) or b.get("home", false))
## Whether people can stand under this sky without a dome.
func breathable(f, name): return made(f, name).Air > -2 if born_alive(name) else made(f, name).Air >= 2
func greened(f, name): return born_alive(name) or made(f, name).Air >= 2 and made(f, name).Water >= 1 and made(f, name).Life != ""
func settled(f, name): return f.space.sites.get(name, "") == "Colony" or not f.get("space", {}).get("worlds", {}).get(name, {}).get("habitats", []).is_empty() or not sky_of(name).own and f.stars.colonies.has(star_of(name))
## Whether the ground of another world can be visited: only once a probe has looked at it. A station overhead is not enough.
## Where people of yours live already, one has.
func surface_open(f, name):
 if Realms.kind(self, "planetary", name) not in ["Terrestrial", "Moon", "Dwarf", "Gas giant", "Ice giant"]: return false
 return f.space.probed.has(name) or not outposts(f, name).is_empty()

func engineer_check(name, k, pick): return Terraform.global_check(self, p, name, k, pick)
func engineer(name, k, pick): return Terraform.begin_global(self, p, name, k, pick)
func engineer_turn(f): Terraform.turn(self, f)

## How a world lies after all that has been done to it, in the terms worlds are drawn from. Empty while it is still bare rock.
func nature_of(f, name, m = null):
 var b = sky_of(name).find(name)
 if b == null: return {}
 if m == null: m = made(f, name)
 var alive = born_alive(name)
 var n = b.nature.duplicate(true) if b.has("nature") else {}
 if not alive:
  if m.Air < 1 or m.Water < 1: return {}
  n = {"lay": "Continents", "land": [1.0, 0.72, 0.45, 0.24, 0.08][m.Water], "opts": {}, "climes": [m.Life if m.Life else "Desert"], "size": clampf(b.radius / 0.34, 0.0, 1.0)}
  n.heat = {"ember": 0.3, "sulfur": 0.3, "veil": 0.35, "rust": -0.22, "moon": -0.05}.get(str(b.get("skin", sky_of(name).base(name))).to_lower(), -0.4) + 0.15 * m.Warmth
  n.sterile = not greened(f, name)
 else:
  n.land = clampf(n.land - 0.13 * m.Water, 0.05, 1.0)
  n.heat = 0.15 * m.Warmth
  if m.Life: n.climes = [m.Life]
 if m.Land: for e in StarSystem.LAY: if e[0] == m.Land:
  n.lay = e[0]
  n.opts = e[2]
  # The new shape decides how much land there is. Seas raised or drained since then are counted on top.
  n.land = clampf(e[1] - 0.13 * (m.Water if alive else m.Water - 2), 0.05, 1.0)
 n.words = " and ".join(n.climes) + ", " + n.lay.to_lower() if not n.get("sterile", false) else "Bare land and new seas"
 return n

func terra_level(f, name):
 var m = made(f, name)
 return clampi(int(m.Air >= 1) + int(m.Water >= 1) + int(m.Life != ""), 0, 3)

## Science, food and production from stations and colonies, credited to the capital.
func space_bonus(f, key):
 var total = 0
 for name in f.get("space", {}).get("worlds", {}):
  var wd = f.space.worlds[name]
  var n = wd.habitats.size()
  match key:
   "sch": total += n
   "prod": total += 2 * n
   "food": total += (2 * n if f.space.sites.get(name, "") == "Colony" else 0) + 2 * terra_level(f, name)
 for name in f.get("stars", {}).get("colonies", {}):
  var free = colony_state(f, name).autonomous
  match key:
   "sch": total += 2 if free else 4
   "prod": total += 2 if free else 4
 if key == "sch": total += 3 * cosmos.charted(f)
 for site in f.get("space", {}).get("sites", {}).values():
  match [site, key]:
   ["Orbital station", "sch"]: total += 4
   ["Outpost", "sch"]: total += 2
   ["Colony", "sch"]: total += 3
   ["Colony", "food"]: total += 6
   ["Colony", "prod"]: total += 4
 if key == "food": total += Terraform.harvest(self, f)
 return total + Realms.yields(self, f, key) + Marvels.yields(self, f, key)

## Six paths to victory: [path, progress 0-1, what it measures, won, ending name].
## Culture, faith and coin count only once there is one world to win: from the Information age, see also claim_turn. Before it the wars of the peoples still decide who is left.
const WORLD_AGE = 11
## The first turn on which a path can be held. No path decides the game before the calendar itself comes to the age that the
## players chose for it, however far ahead of it a people has run. A game from before there was a choice opens with the Planetary age.
const PLANETARY = 12
func win_age(): return clampi(int(options.get("win_age", PLANETARY)), 0 if options.get("even", false) else PLANETARY, AGES.size() - 1)
## An age is played before it is won: the paths open when three quarters of it are over. Half an age after its end the campaign
## is decided by what each people leaves behind, so that a game that is to end in an age does end there.
const OPENS = 0.75
const GRACE = 0.5
func last_turn(age = win_age()): return ceili((age + 1 + GRACE) * age_length() / float(speed))
func claim_turn():
 if options.get("even", false) and not Scenario.on(self): return age_opens(win_age()) + int(OPENS * age_length() / float(speed))
 var first = int(Life.DATA.first_claim) + int(options.get("outset_turn", 0))
 return first if Scenario.on(self) else maxi(first, age_opens(win_age()))
## In the Planetary age whoever takes over the home world has won. From the Stellar age on it is only one of many: culture, faith, wealth
## and votes then win for a people that also lives on another one.
const WIDE = ["Cultural", "Religious", "Economic", "Diplomatic"]
func abroad(f): return Townships.places(self, f).size() if f.has("space") and f.has("stars") else 0
## From the Planetary age on all six paths ask for places among the worlds, the stars or the galaxies. A campaign saved before the
## ages were even keeps its own rule, and so do the scenarios.
func wide(path): return not Scenario.on(self) and (win_age() >= PLANETARY if options.get("even", false) else path in WIDE and win_age() > PLANETARY)
func hold(f): return Expanse.mine(self, f)
func hold_needed(): return Expanse.need(self)
func hold_words(): return Expanse.WORDS[Expanse.scale_of(self)][1]
func reaches(f, path):
 if not wide(path): return true
 return hold(f) >= hold_needed() if options.get("even", false) else abroad(f) > 0
## Whoever is the last people left need not wait for it.
func alone(f): return players.size() > 1 and turn >= mini(Life.DATA.first_claim, claim_turn()) and players.all(func(o): return o.id == f.id or not o.has("dormant") and eliminated(o))
## Half of all rival capitals make a conqueror of the world: 2 of 2, 3 of 5, 6 of 11, 12 of 23.
func crowns_needed(): return maxi(1, mini(players.size() - 1, maxi(2, ceili((players.size() - 1) * 0.5))))
## How far a people has come on each path: [path, progress, in words, whether its own terms are met, the name of the ending].
func standings(f):
 var rows = paths_of(f)
 if options.get("even", false): for row in rows: if wide(row[0]):
  row[1] = Expanse.weigh(self, f, row[1], row[3])
  row[2] = Expanse.short(self, f) + "   ·   " + row[2]
 return rows
func paths_of(f):
 var mine = towns(f.id)
 var everyone = cities.filter(func(c): return c.owner < players.size())
 var world_pop = players.reduce(func(n, x): return n + population(x.id), 0)
 var my_pop = population(f.id)
 var rivals = players.filter(func(x): return x.id != f.id)
 var held = rivals.filter(func(x):
  var home = city_at(x.home)
  return (home and home.owner == f.id) or x.id in f.get("sacked", []) or home == null and not x.has("dormant") and not towns(x.id) and not troops(x.id)).size()
 var crowns = crowns_needed()
 var pop_share = float(my_pop) / max(1, world_pop)
 # Two places past the number asked for weigh as much as a rival capital, up to half of them.
 var beyond = mini(crowns / 2, maxi(0, hold(f) - hold_needed()) / 2) if options.get("even", false) and wide("Domination") else 0
 var dom = clamp(0.5 * pop_share / 0.6 + 0.5 * (held + beyond) / crowns, 0.0, 1.0)
 var follow = 0
 var faithful_n = 0
 var faith_civs = {}
 for c in everyone:
  if c.culture.get(f.id, 0) * 2 >= c.pop: follow += 1
  if f.faith and c.faith.get(f.id, 0) * 2 >= c.pop:
   faithful_n += 1
   faith_civs[c.owner] = true
 var n = max(1, everyone.size())
 var cult_share = float(follow) / n
 var lead = influence_lead(f)
 var cult = clamp(0.7 * minf(1.0, cult_share / Life.DATA.cultural_share) + 0.3 * clampf(lead / float(Life.DATA.influence_lead), 0.0, 1.0), 0.0, 1.0)
 var faith_share = float(faithful_n) / n
 var holds = holy_cities(f.id).any(func(c): return c.owner == f.id)
 var rel = clamp(0.8 * faith_share / Life.DATA.faith_share + 0.2 * minf(1.0, float(faith_civs.size()) / Life.DATA.faith_peoples), 0.0, 1.0) if f.faith else 0.0
 var wealth = f.stock.Gold + f.bank
 var goal = Life.fortune(self)
 var wealth_share = Life.share(self, f)
 var eco = clamp(0.4 * wealth_share / Life.DATA.economic_share + 0.3 * min(1.0, float(wealth) / goal) + 0.3 * min(1, f.routes.size()), 0.0, 1.0)
 var mind = learned(f)
 # What counts is weighed from the Information age on, or from the age the game is played for if that comes earlier.
 var ripe_age = mini(WORLD_AGE, win_age())
 var many = 12 if win_age() >= WORLD_AGE else mini(12, 2 * players.filter(func(x): return not eliminated(x)).size())
 var backing = statecraft.support(self, f)
 var dip = 1.0 if f.get("elected", false) else clamp(backing / 0.5, 0.0, 0.99) * (1.0 if statecraft.congress_open(self) else 0.5)
 var accord = ["Diplomatic", dip, "%d%% of council votes lean your way   ·   win a world election with more than half" % int(backing * 100), f.get("elected", false), "League of nations"]
 # Before there is a council to elect anyone, the city states decide whom they look up to.
 if win_age() < Statecraft.COUNCIL_AGE and not Scenario.on(self):
  var free = posts.filter(func(q): return q.type == "Envoy" and not q.has("star") and not q.get("fallen", false))
  var sworn = free.filter(func(q): return q.get("overlord", -1) == f.id).size()
  var bar = maxi(2, ceili(free.size() * 0.4))
  accord = ["Diplomatic", minf(1.0, sworn / float(bar)), "Suzerain of %d of the %d city states it takes" % [sworn, bar], sworn >= bar, "First among cities"]
 return [
  ["Domination", dom, "%d%% of world residents   ·   %d of %d rival capitals%s" % [int(pop_share * 100), held, crowns, "" if beyond == 0 else ", and places worth %d more" % beyond], mine.size() >= 4 and held + beyond >= crowns, "Dominion"],
  ["Cultural", cult, "Your culture leads in %d of %d settlements   ·   influence %+d%% against the average" % [follow, everyone.size(), lead], f.age >= ripe_age and everyone.size() >= many and cult_share >= Life.DATA.cultural_share and lead >= Life.DATA.influence_lead, "World heritage"],
  ["Religious", rel, ("%s leads in %d of %d settlements across %d peoples%s" % [f.faith, faithful_n, everyone.size(), faith_civs.size(), "" if holds else "   ·   take a holy city of your faith"]) if f.faith else "Found a faith with a great prophet", f.age >= ripe_age and f.faith != "" and holds and faith_share >= Life.DATA.faith_share and faith_civs.size() >= Life.DATA.faith_peoples and everyone.size() >= many, "Faith of the world"],
  ["Economic", eco, "earns %d%% of the world's gold   ·   %d of %d gold saved   ·   %d routes" % [int(wealth_share * 100), wealth, goal, f.routes.size()], f.age >= ripe_age and wealth_share >= Life.DATA.economic_share and wealth >= goal and f.routes.size() >= 1, "Economic hegemony"],
  ["Scientific", mind[0], mind[1], mind[2], mind[3]],
  accord]

## What a people of learning has to do depends on the age the game is played for: know everything up to that age while the world is
## one, hold the home system in the Planetary age, launch the star ark in the Stellar, and lead the exodus in the Galactic.
## [how far along, in words, whether it is done, what the ending is called]
func learned(f):
 var road = Projects.ROAD.filter(func(k): return k in f.projects).size()
 var age = win_age()
 if not options.get("even", false) or Scenario.on(self) or age >= 14: return [clampf(0.8 * road / 4.0 + 0.2 * f.tech.size() / float(lore.order.size()), 0.0, 1.0), "%d of 4 space projects   ·   %d technologies" % [mini(road, 4), f.tech.size()], "Exodus" in f.projects, "Galactic exodus"]
 if age < PLANETARY:
  var all = lore.order.filter(func(k): return lore.nodes[k].age <= age)
  var known = all.filter(func(k): return k in f.tech).size()
  return [known / float(all.size()), "%d of the %d technologies up to the %s age" % [known, all.size(), AGES[age]], known >= all.size(), "Age of reason"]
 var goal = "Lunar port" if age == PLANETARY else "Star ark"
 var steps = Projects.ROAD.find(goal) + 1
 return [mini(road, steps) / float(steps), "%d of %d space projects" % [mini(road, steps), steps], goal in f.projects, "Masters of the home system" if age == PLANETARY else "Children of the stars"]

## The exodus needs a people already living among the stars: two colonies and one charted galaxy.
func exodus_missing(f):
 var miss = []
 var cols = f.get("stars", {}).get("colonies", {}).size()
 if cols < 2: miss.append("%d of 2 star colonies" % cols)
 if cosmos.charted(f) < 1: miss.append("a charted galaxy")
 return ", ".join(miss)

## AI star travel: probes to the nearest unsurveyed systems, colonies to habitable ones, then a wormhole expedition.
## Aircraft for a computer people: two at home, and as many more as its carriers have room for.
func wing_wanted(c):
 var wings = troops(p.id).filter(func(u): return UNITS[u.kind][7] == "Air")
 var room = 2
 for v in troops(p.id): room += Strike.deck(self, v.kind)
 if wings.size() >= room: return ""
 var fighters = wings.filter(func(u): return Warfare.arm(u.kind) == "Light aircraft").size()
 for line in (["Light aircraft", "Heavy aircraft"] if fighters * 2 <= wings.size() else ["Heavy aircraft", "Light aircraft"]):
  var k = Lines.newest(self, line, c)
  if k and ai_able(c, k): return k
 return ""

## Those who mend walk behind the company that needs them most, and stop beside it.
func tend_army(u):
 var mates = troops(p.id).filter(func(v): return v != u and Warfare.arm(v.kind) != "Scouts" and not Warfare.mends(v.kind) and UNITS[v.kind][7] in ["Land", "Armor", "Siege"] and v.kind not in CIVIL and world.near(v.at, u.at) < 14.0)
 if mates.is_empty():
  fortify(u)
  return
 var wish = func(v): return world.near(v.at, u.at) - (100 - v.hp) * 0.08
 mates.sort_custom(func(a, b): return wish.call(a) < wish.call(b))
 if world.near(mates[0].at, u.at) < 1.5:
  fortify(u)
  return
 var hop = approach(u, mates[0].at)
 if hop >= 0 and unit_at(hop) == null: step(u, hop)

func ai_stars():
 if not p.has("stars"): return
 var st = p.stars
 if st.voyages.size() >= 2: return
 var gx = galaxy
 var order = range(1, gx.systems.size())
 order.sort_custom(func(a, b): return gx.distance(a) < gx.distance(b))
 for i in order.slice(0, 40):
  var name = gx.systems[i].name
  if i == gx.home: continue
  if gx.systems[i].habitable > 0 and st.probed.has(name) and voyage_check("Warp colony", name) == "":
   launch_voyage("Warp colony", name)
   return
  if gx.systems[i].habitable > 0 and voyage_check("Generation ship", name) == "" and not has("Galactic Charter"):
   launch_voyage("Generation ship", name)
   return
  if not st.probed.has(name) and voyage_check("Warp probe", name) == "":
   launch_voyage("Warp probe", name)
   return
 if cosmos.charted(p) < 1 and not st.get("expeditions", []):
  for j in range(1, 12):
   if cosmos.check(self, p, cosmos.galaxies[j].name) == "":
    cosmos.launch(self, p, cosmos.galaxies[j].name)
    return

## The next step to the stars, taken on by the city that works hardest.
func project():
 if not has("Rocketry") or Projects.done(p, "Exodus"): return
 var mine = towns(p.id)
 if mine.is_empty(): return
 mine.sort_custom(func(a, b): return a.pop * city_means(a) > b.pop * city_means(b))
 var c = mine[0]
 if c.job and (Projects.ROWS.has(c.job) or order_name(c.job) == Projects.PAD or c.job in WONDERS): return
 if Projects.pad(self, p) < 0:
  if mine.any(func(o): return order_name(o.job) == Projects.PAD): return
  var spots = improve_sites(c, Projects.PAD)
  if spots and ai_able(c, Projects.PAD):
   refund(c, c.job)
   c.job = "%s@%d" % [Projects.PAD, spots[0]]
  return
 for k in Projects.ROAD:
  if Projects.check(self, p, c, k) == "" and ai_able(c, k):
   refund(c, c.job)
   c.job = k
   return

# Prefer a short path toward an opponent. Breadth-first search avoids getting stuck at coasts.
## AI settlers pick the best open site near home: food, rivers, coast and deposits, with room to grow where there is some.
var no_site = {}
## Every tile too near a settlement to found another on.
var hemmed = {}
func settle_site(u):
 var best = -1
 var top = -99.0
 if sites.has(u.uid):
  var last = sites[u.uid]
  if world.tiles[last].owner < 0 and not crowded(last) and not Bands.claimed(self, u, last): return last
 if no_site.get(p.id, 0) > turn: return -1
 var anchors = [p.home] + towns(p.id).map(func(c): return c.at)
 var pool = {}
 for a in anchors: for i in world.patch(a, 9): pool[i] = true
 var stamp = [turn, cities.size(), posts.size()]
 if hemmed.get("for") != stamp:
  hemmed = {"for": stamp, "at": {}}
  for q in cities + posts: if q.at >= 0: for i in world.patch(q.at, 2): hemmed.at[i] = true
  # The ground a player waits for is kept for them.
  for f in players.slice(0, maxi(1, humans)): if f.has("dormant") and f.home >= 0: for i in world.patch(f.home, 2): hemmed.at[i] = true
 var taken = hemmed.at
 var worth = {}
 for i in pool:
  var t = world.tiles[i]
  if t.water or t.owner >= 0 or taken.has(i) or t.get("navigable", false) or world.hallowed(i) or t.kind in ["Mountains", "Volcano"]: continue
  if not anchors.any(func(a): return world.near(a, i) < 7.0) or Colonies.beyond(self, p, i) > 0.0 or Bands.claimed(self, u, i): continue
  var score = 0.0
  for j in [i] + t.adj:
   if not worth.has(j): worth[j] = world.tile_food(world.tiles[j]) * 1.5 + (2.0 if world.tiles[j].res else 0.0) + (2.5 if Works.farm_lacks(self, j, p).is_empty() else 0.0)
   score += worth[j]
  score += 7.0 * int(t.river >= 0) + 2.0 * int(t.form == "Coast") - world.near(u.at, i) * 0.6
  if score > top:
   top = score
   best = i
 if best >= 0: sites[u.uid] = best
 else: no_site[p.id] = turn + 3
 return best

func approach(u, goal):

 if u.get("blocked_goal", -1) == goal and u.get("retry", 0) > turn: return -1
 var plan = approaches.get(u.uid, [])
 if plan and plan.back() == goal:
  if plan.front() == u.at: plan.pop_front()
  if plan and plan.front() in world.tiles[u.at].adj and passable(u, plan.front()):
   var unit = unit_at(plan.front())
   var town = city_at(plan.front())
   if beast_at(plan.front()) == null and (plan.front() == goal or ((not unit or unit.owner == p.id) and (not town or town.owner == p.id))):
    return plan.front()
 var path = find_path(u, goal, p, false, 1600)
 if not path:
  u.blocked_goal = goal
  u.retry = turn + 6
 approaches[u.uid] = path
 return path[0] if path else -1

## A worn band looks for the ground beside it that bears the most food, and rests there.
func ai_forage(u):
 var ways = world.tiles[u.at].adj.filter(func(i): return can_move(u, i) and not unit_at(i) and not city_at(i) and not beast_at(i))
 if u.hp < full_hp(u):
  var worth = func(i): return -1 if gathered(i) else food_yield(world.tiles[i])
  ways.sort_custom(func(a, b): return worth.call(a) > worth.call(b))
  if ways and worth.call(ways[0]) > worth.call(u.at): step(u, ways[0])
  harvest(u)
 elif ways: step(u, ways[(u.uid * 7 + turn) % ways.size()])

## Take up the newest government on offer and fill the slots with the newest policies.
func ai_rule():
 var open=GOVS.keys().filter(func(k):return has(GOVS[k][0]) and not gov_past(k))
 # The newest era first, and in it the way of ruling that suits the ruler: hard ones alone, gentle ones with everybody.
 var bent=TEMPER[root(p.civ)%TEMPER.size()]
 var kind="Autocracy" if bent<=-4 else ("Democracy" if bent>=4 else "Oligarchy")
 var score=func(k):return GOVS[k][5]*4+2*int(GOVS[k][4]==kind)+int(k==p.gov)
 if open:
  var best=open.reduce(func(a,b):return b if score.call(b)>score.call(a) else a)
  if p.gov!=best and (not p.gov or gov_is_free(best) or turn>=p.lock):change_gov(best)
 if p.gov and policy_window():
  p.policies=ai_policies()

## The most useful improvement for a computer people's city, as an order, or "".
func ai_road(c):
 if towns(p.id).any(func(o): return Highways.link(order_name(o.job))): return ""
 var wishes = ["Railroad" if has("Steam Engine") and at_hand(c, "Steel") > 6 else Highways.best(self, p)]
 if wishes[0] == "Highway" and lacking(c, "Highway"): wishes[0] = "Road"
 # A town short of power, or with power to spare, strings a line. A dry one lays a pipe.
 if c.has("energy") and c.energy[0] != c.energy[1]: wishes.push_front("Power lines")
 if not Life.fresh(self, c): wishes.push_front("Water main")
 for k in wishes:
  if k == "" or not has(Works.INFRA[k].tech) or lacking(c, k): continue
  for id in Highways.ends(self, c, k).slice(0, 3): if city_at(id).owner == p.id and Highways.missing(self, c, k, id).size() < 14: return "%s@%d" % [k, id]
 return ""

func ai_improvement(c):
 var dyke = Climate.wall_site(self, c)
 if dyke >= 0 and not lacking(c, Climate.WALL): return "%s@%d" % [Climate.WALL, dyke]
 if (turn + c.at) % 9 == 0 and c.pop > 3:
  var held = Highways.Dykes.wish(self, c)
  if held and (turn + c.at) % 2 == 0: return held
  var way = ai_road(c)
  if way: return way
 # A grown city of a late age takes hold of its own sky.
 if c.pop > 9 and has(Works.INFRA[Terraform.DOME].tech) and not world.tiles[c.at].get("domed", false) and not lacking(c, Terraform.DOME):
  for id in world.tiles[c.at].adj: if improve_check(c, Terraform.DOME, id) == "": return "%s@%d" % [Terraform.DOME, id]
 if c.pop > 5 and has(Works.INFRA.Airport.tech) and not airfield(c) and not lacking(c, "Airport"):
  for id in improve_sites(c, "Airport"): if world.tiles[id].improvement in ["", "Farm"]: return "Airport@%d" % id
 var short = c.has("energy") and c.energy[2] < 0.9
 var wood = at_hand(c, "Wood")
 for id in work(c) + (territory(c) if short else []):
  var t = world.tiles[id]
  if id == c.at: continue
  if short and t.improvement in ["", "Farm", "Windmill"]:
   for k in ["Hydro dam", "Geothermal plant", "Nuclear plant", "Solar farm", "Wind farm", "Coal plant", "Oil plant"]:
    if improve_check(c, k, id) == "" and (not Works.INFRA[k].has("burns") or held(p, Works.INFRA[k].burns) > 4): return "%s@%d" % [k, id]
  if t.improvement == "":
   var best = Works.RES.get(shown_res(t), ["", 0, 0, 0, 0, 0, ""])[6]
   for k in [best, "Mine" if t.kind == "Hills" and id % 3 else "", "Quarry" if t.kind == "Hills" else "", "Lumber mill" if wood < 6 else "", "Farm", "Lumber mill", "Mine", "Pasture"]:
    if k and improve_check(c, k, id) == "": return "%s@%d" % [k, id]
 return ""

## A computer people only takes on what its settlements can supply between them, or its treasury can buy.
func ai_able(c, k):
 var need = lacking(c, k)
 if not need: return true
 return need.keys().all(func(m): return held(p, m) >= bill(k)[m] + 1) or (has("Currency") and import_price(c, k) * 2 < p.stock.Gold)

## The water from which a ship can lie against a place: the place itself, or the nearest water beside it.
func berth_by(u, id):
 if world.waterway(id): return id
 var by = world.tiles[id].adj.filter(func(i): return world.waterway(i) and world.tiles[i].kind != "Lake")
 by.sort_custom(func(a, b): return world.near(a, u.at) < world.near(b, u.at) or world.near(a, u.at) == world.near(b, u.at) and a < b)
 return by[0] if by else -1

func ai():
 if "Language" in p.tech:
  while trad_due(p) >= 0: p.trad[trad_due(p)] = trad_options(p)[0]
 ai_rule()
 Rival.survive(self, p)
 if breath.is_valid(): await breathe()
 Rival.spend(self, p)
 for c in towns(p.id):
  if breath.is_valid(): await breathe()
  var foes = bombard_targets(c)
  if foes: bombard(c, foes[0])
 for name in p.people.duplicate():
  for i in 3: if name in p.people: use_person(name)
 if not towns(p.id):
  for u in troops(p.id):
   if u.kind in ["Hunter-gatherer", "Settler"] and has("Fire"):
    # The best ground within a few days' walk, or right here when there is nothing better.
    var spot = settle_site(u)
    if u.hp > 80 and spot >= 0 and spot != u.at and world.near(spot, u.at) < 2.5 and approach(u, spot) >= 0: continue
    found(u)
    break
 if turn % 7 == p.id % 7 and towns(p.id):
  for other in players:
   if other.id == p.id or other.id in p.war or (other.id < humans and not met(other, p)): continue
   var done = false
   for kind in ["Embassy", "Research pact", "Open borders", "Non-aggression", "Migration accord", "Defensive pact"]:
    if accord_gate(other.id, kind) == "" and p.opinion[other.id] >= (-10 if kind == "Embassy" else 10):
     diplomacy(other.id, kind)
     done = true
     break
   if done: break
 for enemy in p.war.duplicate():
  if enemy < players.size() and enemy not in p.get("war_since", {}): mark_war(p, players[enemy])
  var since = p.get("war_since", {}).get(enemy, turn)
  if Rival.presses(self, p, enemy): continue
  if enemy < players.size() and turn - since >= 10:
   for kind in ["Vassalage", "Peace with reparations"]:
    if accord_gate(enemy, kind) == "" and diplomacy(enemy, kind) == "": break
   if enemy not in p.war: continue
  if turn - since >= 12 and (might(p.id) < might(enemy) * 1.1 or p.get("weariness", 0.0) > 16.0 or stretch(p) > 2) and (not has("Currency") or p.stock.Gold >= 12):
   diplomacy(enemy, "Make peace")
 if turn > 8 and turn % 9 == p.id % 9 and has("Trade") and towns(p.id):
  for id in p.routes:
   if id < players.size() and id >= humans and accord_gate(id, "Trade pact") == "":
    diplomacy(id, "Trade pact")
    break
 if breath.is_valid(): await breathe()
 petition()
 if breath.is_valid(): await breathe()
 Life.war_plan(self)
 if breath.is_valid(): await breathe()
 Intrigue.ai(self)
 for c in towns(p.id):
  if breath.is_valid(): await breathe()
  if c in cities and Works.partner(self, c): Works.form_megalopolis(self, c)
  if c in cities and Works.planet_check(self, c) == "": Works.form_planet_city(self, c)
 for c in towns(p.id):
  if breath.is_valid(): await breathe()
  c.focus = "Production" if at_hand(c, "Wood") + at_hand(c, "Stone") < 6 and c.pop > 1 else "Balanced"
  # Nothing helps a camp more than a field of its own: with one it stays for good.
  if nomadic(c) and has("Agriculture") and not c.job.begins_with("Farm@") and not c.job.begins_with("Pasture@"):
   for k in ["Farm"] + (["Pasture"] if Creeds.has(self, p, "herds") else []):
    var acres = improve_sites(c, k).filter(func(i): return allowed("%s@%d" % [k, i], c)) if allowed(k, c) and ai_able(c, k) else []
    if acres and turns_for(c, "%s@%d" % [k, acres[0]]) < camp_left(c):
     c.job = "%s@%d" % [k, acres[0]]
     break
  if c.job: continue
  # A camp that breaks up makes no new camps, so its people go out as bands in good time, the last camp's first of all.
  if nomadic(c) and camp_left(c) <= 5 and allowed("Hunter-gatherer", c) and troops(p.id).filter(Bands.founder).size() + towns(p.id).size() < 4 and troops(p.id).filter(Bands.founder).size() < (2 if towns(p.id).size() == 1 else 1):
   c.job = "Hunter-gatherer"
   continue
  # New settlements come before anything but the fields, one party for every three that are missing.
  var short = Rival.towns(self, p) - towns(p.id).size()
  # Before the plough a people keeps two or three camps, so that one is always feeding while another moves on.
  if not has("Agriculture"): short = mini(short, 2 - towns(p.id).size())
  if short > 0 and c.pop >= (2 if has("Agriculture") or nomadic(c) else 3) and (nomadic(c) or c.built.size() >= 1):
   var kind = "Settler" if allowed("Settler", c) else "Hunter-gatherer"
   var out = troops(p.id).filter(func(v): return v.kind in ["Settler", "Hunter-gatherer"]).size() + towns(p.id).filter(func(v): return v.job in ["Settler", "Hunter-gatherer"]).size()
   if out < 1 + int(short / 3.0) and allowed(kind, c) and ai_able(c, kind) and settle_site({"uid": -1 - p.id, "at": c.at, "kind": kind}) >= 0:
    c.job = kind
    continue
  # A camp with nothing better to do raises stones or earth, and stays longer for it.
  if nomadic(c) and c.built.size() >= 1:
   for k in ["Stone circle", "Earth tomb", "Stone alignment", "Standing stone", "Earth mound"]:
    if c.job or c.get("keeps", []).count(k) >= 2 or not has(Works.INFRA[k].tech) or not ai_able(c, k): continue
    var ground = improve_sites(c, k).filter(func(i): return allowed("%s@%d" % [k, i], c))
    if ground and turns_for(c, k) < camp_left(c): c.job = "%s@%d" % [k, ground[-1]]
   if c.job: continue
  if c.built.size() >= 1 and c.pop >= 2 and (turn + c.at) % 2 == 0:
   var rural = ai_improvement(c)
   if rural and ai_able(c, rural):
    c.job = rural
    continue
  if allowed("Merchant", c) and not Trade.full(self, p) and (turn + c.at) % 4 == 0 and ai_able(c, "Merchant") and not troops(p.id).any(func(v): return v.kind == "Merchant" and not v.has("trade")) and not towns(p.id).any(func(v): return v.job == "Merchant"):
   c.job = "Merchant"
   continue
  if Colonies.in_need(self, p) >= 0 and allowed("Merchant", c) and not Trade.full(self, p) and ai_able(c, "Merchant") and not troops(p.id).any(func(v): return v.kind == "Merchant" and not v.has("trade")) and not towns(p.id).any(func(v): return v.job == "Merchant"):
   c.job = "Merchant"
   continue
  # With every route taken, a merchant gives up another people's custom for a colony that would fail without him.
  if Colonies.in_need(self, p) >= 0 and Trade.running(self, p).size() >= Trade.capacity(self, p) and not troops(p.id).any(func(v): return v.kind == "Merchant" and not v.has("trade")):
   var spare = Trade.running(self, p).filter(func(v): return not towns(p.id).any(func(t): return t.at in [v.trade.from, v.trade.to] and Colonies.young(t)))
   if spare: Trade.cancel(self, spare[0], "sent to open the way to a new colony")
  if turn % 5 == p.id % 5 and c.pop >= 3 and allowed("Colonist", c) and ai_able(c, "Colonist") and not towns(p.id).any(func(v): return v.job == "Colonist") and Trade.running(self, p).size() <= Trade.capacity(self, p) and Colonies.ai_wants(self, p):
   c.job = "Colonist"
   continue
  # Somebody has to look at the world: two scouts while most of it is unknown, one later on.
  var lookout = Lines.newest(self, "Scouts", c)
  if lookout and c.built.size() >= 1 and ai_able(c, lookout) and troops(p.id).filter(func(v): return Warfare.arm(v.kind) == "Scouts" and v.kind != "Hunter-gatherer").size() < (2 if p.seen.size() < world.tiles.size() * 0.45 else 1) and p.age < 10 and not towns(p.id).any(func(v): return v.job == lookout):
   c.job = lookout
   continue
  for k in ["Hearth", CIVS[p.civ][5], "Granary"] + (["Park", "Recycling center"] if Nature.city(self, c) < 0.62 else []) + Rival.intent(self, p).build + ["Granary", "Library", "Workshop", "Smelter", "Watermill", "Garden", "Barracks", "Aqueduct", "City walls", "Upgrade walls", "Temple", "Stable", "Sawmill", "Bathhouse", "School", "Market", "Courthouse", "Hospital", "University", "Factory", "Foundry", "Spaceport", "Electronics plant", "Refinery", "Recycling center", "Fusion plant", "Granary", "Harbor", "Observatory", "Bank", "Laboratory", "Amphitheater", "Stock exchange", "Research lab", "Broadcast tower", "National bank", "Train station", "Theater", "Park", "Arcology", "Quantum lab"] + (WONDERS if c == towns(p.id)[0] and c.pop >= 4 else []):
   if allowed(k, c) and ai_able(c, k):
    if k in WONDERS and (place_choice(c, k) < 0 or Scenario.reserved(self, k)): continue
    var spots = Works.building_sites(self, c, k) if k in Works.PAIRS else []
    if spots: set_site(c, k, spots[0])
    c.job = k
    break
  if c.job: continue
  if stage(c) == 0 and not troops(p.id).any(func(v): return v.kind == "Hunter-gatherer") and turn % 5 == p.id % 5 and ai_able(c, "Hunter-gatherer"):
   c.job = "Hunter-gatherer"
  elif turn % 7 == p.id % 7 and ["Archeologist", "Paleontologist"].any(func(k): return allowed(k, c)) and not troops(p.id).any(func(v): return v.kind in Treasures.DIGGERS) and (Treasures.sites(self, p) or Strata.sky_calls(self, p) or allowed("Paleontologist", c)):
   c.job = "Archeologist" if allowed("Archeologist", c) and (Treasures.sites(self, p) or Strata.sky_calls(self, p)) and (turn % 2 or not allowed("Paleontologist", c)) else "Paleontologist"
  elif p.faith and allowed("Missionary", c) and troops(p.id).filter(func(u): return u.kind in Faiths.PREACHERS).size() < (3 if Rival.plan(self, p) == "Religious" else 1) and turn % (3 if Rival.plan(self, p) == "Religious" else 6) == p.id % 3 and ai_able(c, "Missionary"):
   c.job = p.holy if p.holy in Faiths.PREACHERS and allowed(p.holy, c) and ai_able(c, p.holy) else "Missionary"
  elif (p.war or p.age >= 11) and turn % 3 == p.id % 3 and wing_wanted(c): c.job = wing_wanted(c)
  elif p.war.any(func(w): return w < players.size() and players[w].get("nuked", 0) > 0) and allowed("Atomic bomb", c) and ai_able(c, "Atomic bomb") and not troops(p.id).any(func(u): return u.kind in Strike.NUKES): c.job = "Atomic bomb"
  else:
   var army = troops(p.id).filter(func(u): return Muster.fighter(self, u.kind) and UNITS[u.kind][7] in ["Land", "Siege"])
   var cap = Rival.army(self, p)
   # An army of any size takes somebody along who can mend it: one for every five.
   var healers = troops(p.id).filter(func(u): return Warfare.mends(u.kind)).size() + towns(p.id).filter(func(v): return Warfare.mends(v.job)).size()
   if army.size() >= 4 and healers < army.size() / 5 + int(army.size() >= 4 and p.war.size() > 0) and (turn + c.at) % 3 == 0:
    var healer = Lines.newest(self, "Support", c)
    if healer and ai_able(c, healer):
     c.job = healer
     continue
   # Every so often a port lays down a ship, and an age of rockets a craft for orbit.
   var best = Muster.fleet(self, p, c) if army.size() >= 3 and (turn + c.at) % 4 == 0 else ""
   if not best and p.age >= 11 and army.size() >= 4 and turn % 5 == p.id % 5:
    var orbit = troops(p.id).filter(func(u): return UNITS[u.kind][7] == "Space")
    if orbit.size() < 1 + int(p.age >= 13) + int(not p.war.is_empty()): best = Muster.pick(self, p, c, orbit, ["Space"], 4)
   if best:
    c.job = best
    continue
   best = Muster.pick(self, p, c, army, ["Land", "Siege"])
   if best and army.size() >= cap:
    army.sort_custom(func(a, b): return UNITS[a.kind][2] < UNITS[b.kind][2])
    if (UNITS[army[0].kind][2] + Faiths.growth(p, army[0].kind)) * 1.6 < UNITS[best][2] and not p.war: units.erase(army[0])
    else: best = ""
   if best: c.job = best
 for u in troops(p.id):
  if breath.is_valid(): await breathe()
  if u not in units or not u.mp: continue
  if u.kind == "Hunter-gatherer":
   Bands.lead(self, p, u)
   continue
  if u.kind == "Colonist":
   Colonies.ai_move(self, p, u)
   continue
  if u.kind == "Settler":
   var site = settle_site(u)
   if site == u.at or site < 0:
    if found(u) == "": continue
   else:
    var hop = approach(u, site)
    if hop >= 0:
     step(u, hop)
     if u.at == site and u.mp >= 0: found(u)
     continue
  if u.kind in Faiths.PREACHERS or Faiths.prophetic(self, u) and Faiths.closed(self, p):
   if preach(u) == "": continue
   var goals = cities.filter(func(c): return c.owner not in p.war and c.faith.get(p.id, 0) * 2 < c.pop)
   goals.sort_custom(func(a, b): return world.near(a.at, u.at) < world.near(b.at, u.at))
   if goals:
    var hop = approach(u, goals[0].at)
    if hop >= 0: step(u, hop)
   continue
  if Warfare.arm(u.kind) == "Scouts" and u.hp >= 45 and Rival.explore(self, p, u): continue
  # A ship with no war to fight looks for new shores.
  if UNITS[u.kind][7] == "Sea" and p.war.is_empty() and not in_deep(u) and Rival.explore(self, p, u): continue
  if u.kind == "Scout":
   var roam = world.tiles[u.at].adj.filter(func(i): return can_move(u, i) and not unit_at(i) and not city_at(i) and not beast_at(i))
   if roam:
    roam.sort_custom(func(a, b): return int(p.seen.has(a)) * 20 - world.near(a, p.home) < int(p.seen.has(b)) * 20 - world.near(b, p.home))
    step(u, roam[0] if (u.uid + turn) % 3 else roam[(u.uid * 7 + turn) % roam.size()])
   continue
  if u.kind == "Merchant":
   if not u.has("trade"): Trade.ai_route(self, u)
   continue
  if u.kind in Treasures.DIGGERS:
   if Treasures.excavate(self, u) == "": continue
   var digs = Treasures.sites(self, p, u.kind)
   digs.sort_custom(func(a, b): return world.near(a, u.at) < world.near(b, u.at))
   if digs:
    var hop = approach(u, digs[0])
    if hop >= 0: step(u, hop)
   elif u.kind == "Archeologist" and Strata.sky_calls(self, p):
    # The ground here is read. The next site is on another world.
    if Realms.orbit(self, p, u) and capital(p.id):
     var hop = approach(u, capital(p.id).at)
     if hop >= 0: step(u, hop)
   elif u.kind == "Paleontologist":
    var ways = world.tiles[u.at].adj.filter(func(i): return can_move(u, i) and not unit_at(i) and not city_at(i) and not beast_at(i))
    if ways: step(u, ways[(u.uid * 7 + turn) % ways.size()])
   continue
  # A promotion takes the turn, so it waits while there is an enemy at hand to fight.
  if u.mp and Warfare.ready(self, u) and (u.hp < 75 or p.war.is_empty() or not units.any(func(v): return v.owner in p.war and world.near(u.at, v.at) < 3.5)):
   Warfare.promote(self, u, Warfare.offers(self, u)[0])
   continue
  # At war, or with more troops than towns to hold, two of a kind that meet go on as one.
  if u.kind not in CIVIL and (p.war or troops(p.id).size() > towns(p.id).size() * 2 + 1) and Siege.twin(self, u): Siege.join(self, u, Siege.twin(self, u))
  # A warship that came down climbs away once it is badly hurt or has nobody left to fight.
  if p.has("realm") and Descent.ship(self, u) and (u.hp < 45 or not units.any(func(v): return v.owner in p.war and world.near(u.at, v.at) < 4.0) and not cities.any(func(c): return c.owner in p.war and world.near(u.at, c.at) < 4.0)) and Realms.orbit_check(self, p, u) == "":
   Realms.orbit(self, p, u)
   continue
  if Strike.flies(self, u):
   Strike.ai(self, u)
   continue
  if Warfare.mends(u.kind):
   tend_army(u)
   continue
  # Away from any war, the badly hurt go home to heal rather than sit beside the wolves.
  if u.kind not in CIVIL and u.hp < 50 and p.war.is_empty() and towns(p.id) and UNITS[u.kind][7] in ["Land", "Siege"]:
   if city_at(u.at) and city_at(u.at).owner == p.id:
    fortify(u)
    continue
   var beds = towns(p.id).filter(func(c): return not unit_at(c.at))
   beds.sort_custom(func(a, b): return world.near(a.at, u.at) < world.near(b.at, u.at))
   var hop = approach(u, beds[0].at) if beds else -1
   if hop >= 0:
    step(u, hop)
    continue
  if u.kind not in CIVIL and p.war and (u.hp < 75 or (turn + u.uid) % 3 == 0) and pillage(u) == "": continue
  var targets = []
  var sore = p.has("wronged")
  if Intrigue.ai_unit(self, u): continue
  if u.kind not in CIVIL: targets = (cities + units).filter(func(v): return (v.has("pop") or not Warfare.unseen(self, p, v)) and v.owner in p.war or sore and Intrigue.outlaw(self, p, v) and world.near(v.at, u.at) < 6.0) + posts.filter(func(q): return q.id in p.war and q.at >= 0 and world.near(q.at, p.home) < 14.0)
  # Ships look for what lies on or beside the water, and make for the water nearest to it.
  if UNITS[u.kind][7] == "Sea": targets = targets.filter(func(v): return berth_by(u, v.at) >= 0)
  targets.sort_custom(func(a, b): return world.near(a.at, u.at) < world.near(b.at, u.at))
  # Everyone marches on the same city, and turns aside only for an enemy close at hand.
  if targets and u.kind not in CIVIL and UNITS[u.kind][7] != "Sea" and world.near(targets[0].at, u.at) > 3.5 and Rival.front(self, p) >= 0:
   var mark = city_at(Rival.front(self, p))
   if mark and mark in targets:
    targets.erase(mark)
    targets.push_front(mark)
  if u.kind not in CIVIL and Rival.wits(self) > 0:
   if targets and Rival.retreats(self, p, u): continue
   var mark = Rival.blow(self, p, u, targets) if targets else null
   if mark and attack(u, mark, mark.has("pop")) == "": continue
   if Rival.holds(self, p, u):
    fortify(u)
    continue
   # A siege is laid with company: whoever is far ahead of the others waits for them.
   if targets and Rival.wits(self) >= 3 and targets[0].has("pop") and world.near(u.at, targets[0].at) < 4.5 and world.near(u.at, targets[0].at) > 2.4 and troops(p.id).filter(func(v): return Warfare.fights(self, v) and world.near(v.at, u.at) < 3.2).size() < 3 and (turn + u.uid) % 5: continue
  elif targets and UNITS[u.kind][2] > 0 and prey(u, targets[0].at) and attack(u, prey(u, targets[0].at), prey(u, targets[0].at).has("pop")) == "": continue
  # In time of peace the army drives off the barbarians who camp near its towns.
  if not targets and u.kind not in CIVIL and UNITS[u.kind][7] in ["Land", "Siege"] and u.hp >= 60:
   var foe = Rival.menace(self, p, u)
   if foe != null:
    if world.near(u.at, foe.at) <= UNITS[u.kind][3] + 0.44:
     if Wildlife.strike(self, u, foe) == "": continue
    var hop = approach(u, foe.at)
    if hop >= 0 and beast_at(hop) == null:
     step(u, hop)
     if u in units and u.mp > 0 and foe in beasts and world.near(u.at, foe.at) <= UNITS[u.kind][3] + 0.44: Wildlife.strike(self, u, foe)
     continue
  if not targets and u.kind not in CIVIL and city_at(u.at) and city_at(u.at).owner == p.id:
   fortify(u)
   continue
  var opts = world.tiles[u.at].adj.filter(func(i): return can_move(u, i) and not unit_at(i) and not city_at(i) and not beast_at(i))
  if not opts: continue
  var goal = targets[0].at if targets else p.home
  if targets and UNITS[u.kind][7] == "Sea": goal = berth_by(u, goal)
  opts.sort_custom(func(a, b): return world.near(a, goal) < world.near(b, goal))
  if targets:
   if u.supply==-1 and not supplied(u) and (p.stock.Gold>8 or not has("Currency")):establish(u)
   var hop = approach(u, goal)
   if hop >= 0: step(u, hop)
  elif u.kind == "Settler": step(u, opts.back())
  elif world.near(u.at,p.home)>5 or (u.hp<70 and not fed(u)):step(u,opts[0])
  else: step(u, opts[(u.uid + turn) % opts.size()])
 project()
 if Projects.spacefaring(p): Realms.think(self, p)
 if has("Interstellar Propulsion") or has("Stellar Engineering Science"): ai_stars()
 if Projects.spacefaring(p) and not Projects.done(p, "Exodus"):
  var reserve = 3
  for plan in [["Orbital station", "Home"], ["Probe", "Belt"], ["Mining station", "Belt"], ["Probe", "Titanus"], ["Helium-3 harvester", "Titanus"]]:
   var target = system.bodies[2].name if plan[1] == "Home" else system.part(plan[1])
   if p.stock.get("Components", 0) - StarSystem.MISSIONS[plan[0]][1] >= reserve and mission_check(plan[0], target) == "":
    launch_mission(plan[0], target)
    break

## The open ocean wears down every hull, supplied or not. Merchants on their routes know the way.
const DEEP_TOLL = 15
func in_deep(u): return world.tiles[u.at].kind == "Deep ocean" and UNITS[u.kind][7] in ["Sea", "Land", "Armor", "Siege"] and u.kind not in ["Helicopter", "Recon drones"] and not u.has("trade")

func finish_player():
 shifts.clear()
 if p.id < humans and not p.has("dormant") and options.get("even", false): Seasons.season_news(self, p)
 if p.get("gov_free",0)<=turn:p.gov_offer=[]
 if p.has("dormant"): return
 Stewards.act(self, p)
 var tax = Gifts.rule(self, p, "tribute")
 var levy = Gifts.rule(self, p, "levy")
 if (tax or levy) and towns(p.id):
  for q in posts:
   if tax and has("Currency") and Clans.standing(self, p, q) > 0: p.stock.Gold += tax
   if levy and q.type == "Envoy" and q.get("overlord", -1) == p.id and not q.get("fallen", false): capital(p.id).prod += levy
 if breath.is_valid(): await breathe()
 research()
 var orng = RandomNumberGenerator.new()
 orng.seed = hash([world.world_seed, turn, p.id, "ops"])
 statecraft.run(self, p, orng)
 if breath.is_valid(): await breathe()
 Governors.play(self, p)
 accord_turn()
 Intrigue.turn(self, p)
 if statecraft.active(self, "World's fair"): p.tourism += 3
 if statecraft.active(self, "Orbital commons") and has("Rocketry"): gain(p, "Components", 1)
 if statecraft.active(self, "Galactic commons") and has("Interstellar Propulsion"): gain(p, "Components", 2)
 if p.id >= humans and turn % 3 == p.id % 3: statecraft.ai_spy(self, p, orng)
 if breath.is_valid(): await breathe()
 Works.grid(self, p)
 Highways.pour(self, p)
 if breath.is_valid(): await breathe()
 industry.run(self, p)
 space_turn()
 if breath.is_valid(): await breathe()
 Realms.turn(self, p)
 if breath.is_valid(): await breathe()
 Trade.sync(self, p.id)
 tally(p)
 haul(p)
 if breath.is_valid(): await breathe()
 Money.turn(self, p)
 Economy.turn(self, p)
 Ledger.turn(self, p)
 Stocks.turn(self, p)
 var before = p.stock.Gold
 for c in towns(p.id): tick_city(c)
 var purse = Money.flow(self, p)
 # What a people earns is remembered as the average of its last turns.
 p.takings = lerpf(p.get("takings", 0.0), maxf(0.0, p.stock.Gold - before + purse), 0.2)
 p.stock.Gold = maxi(0, p.stock.Gold + purse)
 act("earn", maxi(0, int(purse)))
 act("science", science())
 Life.pay(self)
 for u in troops(p.id):
  pay_supply(u)
  var adrift = in_deep(u)
  if supplied(u):
   u.larder = larder_room(u)
   if not adrift: u.hp = min(full_hp(u), u.hp + 8 + Gifts.trained(u, "heal") + Gifts.rule(self, p, "heal"))
  elif larder(u) > 0: u.larder = larder(u) - 1
  if adrift: u.hp -= DEEP_TOLL
  elif u.hp > 0 and fed(u): u.hp = maxi(u.hp, mini(full_hp(u), u.hp + Warfare.tending(self, u)))
  u.mp = pace(u)
  u.erase("travel_debt")
  u.road = false
 Faiths.mend(self, p)
 for u in troops(p.id): if u.has("trade"): Trade.advance(self, u)
 if breath.is_valid(): await breathe()
 Trade.sync(self, p.id)
 if p.id >= humans: Treasures.house_all(self, p)
 skies.apply_units(self, p)
 Strike.smoulder(self, p)
 bury()
 great_people()
 break_camps()
 Standing.adopt(self, p)
 Stewards.settle(self, p)
 seat()
 Clans.income(self, p)
 pave()
 for who in p.get("grudges", {}).keys():
  p.grudges[who] = max(0.0, p.grudges[who] - (0.25 + 0.5 * Temperament.part(p, "forgive") if p.id >= humans else 0.5))
 influence(p,true)
 honor(p, p.influence)
 refresh_vision(p)
 forget(p)
 # Nothing is decided while the player only watches, nor in the first years after they enter history.
 if winner < 0 and not sandbox and not players[0].has("dormant") and turn >= options.get("entered", -99) + 40:
		# A path wins only when its conditions hold for three of the people's turns in a row.
  if not p.has("streak"): p.streak = {}
  var claim = claim_turn()
  for row in standings(p):
   var held = (turn >= claim or row[0] == "Domination" and alone(p)) and row[3] and reaches(p, row[0]) and row[0] in options.get("victories", DEFAULTS.victories)
   p.streak[row[0]] = p.streak.get(row[0], 0) + 1 if held else 0
   if held and p.streak[row[0]] == 1: log_event(p.id, "%s victory within reach   ·   hold it for three turns" % row[0])
   if p.streak[row[0]] >= 3:
    ending = row[4]
    win_path = row[0]
    break
  var limit = options.get("turn_limit", 320)
  if not ending and limit > 0 and turn >= limit and p.id == players.size() - 1:
   var high = -1
   for f in players:
    var score=10*f.tech.size()+2*int(influence(f))+f.tourism+f.victories*30+towns(f.id).size()*100
    if score > high:
     winner = f.id
     high = score
   ending = "Legacy of the ages"
   return
  if ending: winner = p.id

## One frame of the replay: who owns each tile, plus each people's headline numbers.
func record():
 var owners = PackedByteArray()
 owners.resize(world.tiles.size())
 for i in world.tiles.size(): owners[i] = world.tiles[i].owner + 1
 var stats = []
 for f in players:
  var pop = population(f.id)
  stats.append([towns(f.id).size(), pop, f.tech.size(), int(influence(f)), int(legacy(f)), int(f.stock.Gold), int(lore.output(self, f)), might(f.id), wonders.values().count(f.id)])
 history.append([turn, owners, stats])

## A people is out of the game once it has no settlement and nobody left who could found one, whatever troops it still has.
func eliminated(f):
 return turn > 1 and not f.has("dormant") and not Bands.alive(self, f)

## The sun and the moon each go dark once a year. Whoever has a city sees it, and its mark lies on them for a season.
const OMEN = 8
var eclipsed = ""
func omens():
 for f in players: for k in f.get("omens", {}).keys(): if turn - f.omens[k] >= OMEN: f.omens.erase(k)
 eclipsed = Almanac.eclipse(turn, world.world_seed)
 if eclipsed == "": return
 for f in players:
  if f.has("dormant") or not towns(f.id): continue
  if not f.has("omens"): f.omens = {}
  var first = not f.get("eclipses", {}).has(eclipsed)
  if not f.has("eclipses"): f.eclipses = {}
  f.eclipses[eclipsed] = turn
  f.omens[eclipsed] = turn
  f.skies = f.get("skies", 0) + 1
  honor(f, 5 if first else 2)
  log_event(f.id, "%s   ·   %s" % [eclipsed, Gifts.words("SKY", eclipsed)])
  Gifts.event(self, f, "eclipse")

## In a crowded world the peoples that no player has met take their decisions every third turn, or every second one while at
## war. Their cities still grow, build and learn every turn, so nothing but their moves is slower.
const CROWD = 20
func idles(f):
 if players.size() < CROWD or (turn - f.id) % (3 if f.war.is_empty() else 2) == 0: return false
 return range(maxi(1, humans)).all(func(id): return f.id not in players[id].war and f.id not in players[id].allies and not met(players[id], f))

## Called before each side moves with its id, "hordes" for the barbarians or "states" for the city states, so that a screen
## can show whose turn it is. Left empty, a round is played in one go.
var turn_watch = Callable()
## Called now and then while the others think, so that the picture never stands still for long. Without it nothing waits.
var breath = Callable()
var breathed = 0
const BITE = 12
func breathe():
 if Time.get_ticks_msec() - breathed < BITE: return
 await breath.call()
 breathed = Time.get_ticks_msec()

func next_turn():
 brisk = true
 await play_round()
 brisk = false
 shifts.clear()

## Whoever won, the world goes on without an ending. A round that stopped at a rival's victory is played to its end first,
## so that it is the player's turn again.
func play_on():
 sandbox = true
 winner = -1
 ending = ""
 if active < maxi(1, humans): return
 resumed = true
 await next_turn()

## Set for a round taken up again where a victory broke it off: whoever won has had their turn already.
var resumed = false
func play_round():
 if approaches.size() > 256: approaches.clear()
 # Whoever is under way goes on as the turn ends, so that everyone stands ready with all their moves when the next begins.
 if active < maxi(1, humans) and not p.has("dormant"): march()
 while true:
  if resumed: resumed = false
  else: await finish_player()
  if winner >= 0: return
  active = (active + 1) % players.size()
  if active == 0:
   record()
   turn += 1
   for t in world.tiles:
    t.cooldown = max(0, t.cooldown - 1)
   if turn % 3 == 0: lanes_due()
   if breath.is_valid(): await breathe()
   omens()
   if breath.is_valid(): await breathe()
   hazards.play_round(self)
   if breath.is_valid(): await breathe()
   Strata.survey(self)
   if breath.is_valid(): await breathe()
   Starfolk.round_(self)
   if turn_watch.is_valid(): await turn_watch.call("hordes")
   Wildlife.play_round(self)
   if breath.is_valid(): await breathe()
   Hordes.play_round(self)
   var srng = RandomNumberGenerator.new()
   srng.seed = hash([world.world_seed, turn, "state"])
   skies.step(world, srng, turn)
   shifts.clear()
   if breath.is_valid(): await breathe()
   await society.play_round(self, srng)
   if breath.is_valid(): await breathe()
   Ledger.round_(self, srng)
   if breath.is_valid(): await breathe()
   Stocks.round_(self, srng)
   shifts.clear()
   if breath.is_valid(): await breathe()
   Life.markets(self)
   for f in players:
    Market.ease(f)
    Taxes.close_books(f)
    if f.id >= humans and not f.has("dormant"): Taxes.ai(self, f)
   if turn_watch.is_valid(): await turn_watch.call("states")
   Clans.play_round(self, srng)
   if breath.is_valid(): await breathe()
   Siege.sort_out(self)
   Bands.bury(self)
   statecraft.schisms(self)
   offers = offers.filter(func(o): return turn - o.get("turn", turn) < 10)
   if breath.is_valid(): await breathe()
   statecraft.congress_round(self, srng)
  p = players[active]
  if p.has("dormant"):
   if turn < p.dormant:
    if active < maxi(1, humans): break
    continue
   if Scenario.on(self): Scenario.arrive(self, p)
   else: awaken(p)
  if active < maxi(1, humans): break
  if idles(p): continue
  if turn_watch.is_valid(): await turn_watch.call(p.id)
  shifts.clear()
  await ai()
  shifts.clear()
  if breath.is_valid(): await breathe()
  Clans.ai(self, p)
 Scenario.play_round(self)
 if breath.is_valid(): await breathe()
 crown_due()
 refresh_vision(p)
 wake_guards()

func state():
 return [5, world.world_seed, world.tiles, players, units, cities, posts, legends, wonders, active, humans, turn, winner, ending, uid, speed, offers, options, congress, skies.fronts, society.warming, history, beasts, hazards.live]

## A finished game never replaces the autosave, so that always holds the last turn that could still be played.
## Nobody plays: the world is only looked at, either for good or until one's own people enter history.
func watched(): return options.get("observe", false) or p != null and p.has("dormant")

## The first seat lends its place to whoever watches. While they look, every tile lies open; while the peoples think, that
## people knows only what it has seen itself.
func open_eyes():
 var f = players[0]
 if f.has("eyes"): return
 f.eyes = [f.seen, f.vision]
 f.seen = {}
 for i in world.tiles.size(): f.seen[i] = true
 f.vision = f.seen.duplicate()
func shut_eyes():
 var f = players[0]
 if not f.has("eyes"): return
 f.seen = f.eyes[0]
 f.vision = f.eyes[1]
 f.erase("eyes")

## One round of a watched world. In observer mode the first people is led like all the others.
func watch_round():
 if not options.get("observe", false):
  next_turn()
  return
 shut_eyes()
 p = players[0]
 if not p.has("dormant"):
  shifts.clear()
  await ai()
  shifts.clear()
  Clans.ai(self, p)
 next_turn()
 # A player who waited for a ruler's hour takes the seat now.
 if options.get("observe", false): open_eyes()

func over(): return winner >= 0 or humans == 1 and not players[0].has("dormant") and eliminated(players[0])

## "campaign" stands for the autosave of the game in hand. Any other name is a file of its own.
func save_game(slot = "campaign", name = ""):
 if slot == "campaign":
  if over(): return true
  slot = Saves.auto(self)
 return Saves.write(self, slot, name)

## Compact state for online play.
func to_bytes():
 var raw = var_to_bytes(state())
 var packed = raw.compress(FileAccess.COMPRESSION_ZSTD)
 var out = PackedByteArray()
 out.resize(4)
 out.encode_u32(0, raw.size())
 return out + packed

func from_bytes(b):
 var size = b.decode_u32(0)
 var raw = b.slice(4).decompress(size, FileAccess.COMPRESSION_ZSTD)
 return apply_state(bytes_to_var(raw))

func load_game(slot = "campaign"):
 if slot == "campaign": slot = Saves.auto(self) if options.has("campaign") else Saves.newest()
 var a = Saves.read(slot) if slot else null
 if a == null or not apply_state(a): return false
 Saves.branch(self, slot)
 return true

## What older campaigns called things that have another name now, or none.
const RENAMED = {"Shieldmen": "Swordsmen", "Fund study": "Fund research", "Wood spearman": "Spear thrower", "Stone throwers": "Spear thrower", "Slingers": "Archers", "Bronze Guard": "Spearmen", "Spearman": "Spearmen", "Shield bearers": "Spearmen", "Javelin throwers": "Archers"}
## Great people an older campaign may still hold. The prophets of the Stone Age left in 0.48.
const PEOPLE_GONE = ["Hammurabi", "Shaman of Hilazon", "Shaman of Dürrenberg", "Mother of Çatalhöyük"]
func rename_orders(c):
 var now = func(k): return "Axemen" if k == "Macemen" else k.replace("Hunting lodge", "Camp").replace("Tin dredge", "Gold dredge")
 if c.has("paid"):
  for k in c.paid.keys():
   if k.begins_with("Hunting lodge"):
    c.paid[now.call(k)] = c.paid[k]
    c.paid.erase(k)
 c.job = now.call(c.get("job", ""))
 if c.has("queue"): c.queue = c.queue.map(now)
 if c.has("paid") and c.paid.has("Macemen"):
  c.paid["Axemen"] = c.paid.Macemen
  c.paid.erase("Macemen")

func apply_state(a):
 reset_routes()
 if not a is Array or a.size() not in [16, 17, 18, 19, 20, 21, 22, 23, 24] or a[0] not in [2, 3, 4, 5]: return false
 world.world_seed = a[1]
 world.tiles = a[2]
 # Game had no kind of its own before 0.39.
 for t in world.tiles:
  if t.res == "Meat": t.res = Planet.pasture(t.bio)
  # Paths were called trails before 0.49.
  if t.get("road", "") == "Trail": t.road = "Path"
  # Camps for hunters were called hunting lodges before 0.50.
  for k in ["improvement", "broken"]: if str(t.get(k, "")) == "Hunting lodge": t[k] = "Camp"
  # Tin left the game in 0.59: its veins hold copper now.
  if t.res == "Tin": t.res = "Copper"
  for k in ["improvement", "broken"]: if str(t.get(k, "")) == "Tin dredge": t[k] = "Gold dredge"
 players = a[3]
 units = a[4]
 cities = a[5]
 for e in players + cities:
  for k in ["stock", "store"]:
   if e.get(k) is Dictionary and e[k].has("Tin"):
    e[k].Copper = e[k].get("Copper", 0) + e[k].Tin
    e[k].erase("Tin")
 # Japan kept a torii gate before Nobunaga raised his keep.
 for c in cities: c.built = c.built.map(func(b): return "Tenshu" if b == "Torii gate" else b)
 posts = a[6]
 legends = a[7]
 wonders = a[8]
 active = a[9]
 humans = a[10]
 turn = a[11]
 winner = a[12]
 ending = a[13]
 # Troops have no morale any more: their health alone is their life.
 for u in units: u.erase("morale")
 uid = a[14]
 # Macemen carry axes since 0.49, and governments come three to an era.
 for u in units: if u.kind == "Macemen": u.kind = "Axemen"
 for c in cities: rename_orders(c)
 for f in players:
  f.gov = GOV_NOW.get(f.get("gov", ""), f.get("gov", ""))
  f.gov_offer = f.get("gov_offer", []).map(func(k): return GOV_NOW.get(k, k)).filter(func(k): return GOVS.has(k))
 speed = a[15]
 offers = a[16] if a.size() >= 17 else []
 options = DEFAULTS.duplicate(true)
 if a.size() >= 18: options.merge(a[17], true)
 Scenario.rename(self)
 congress = a[18] if a.size() >= 19 else {}
 skies.fronts = a[19] if a.size() >= 20 else []
 society.changed.clear()
 society.warming = a[20] if a.size() >= 21 else 0.0
 Climate.Epochs.wake(self)
 history = a[21] if a.size() >= 22 else []
 beasts = a[22] if a.size() >= 23 else []
 hazards.live = a[23] if a.size() >= 24 else []
 # The shores of the true Earth are not stored, so the world has to know what it is.
 world.opts.type = options.get("map", {}).get("type", "earth")
 world.restore()
 if not world.tiles[0].has("navigable"): world.shape_rivers()
 else: world.shoal_rivers()
 for t in world.tiles:
  t.cooldown = 0
  if t.kind in ["Mountains", "Volcano"] or t.res in ["Wood", "Stone", "Clay"]: t.res = ""
  if t.improvement == "Road":
   t.road = "Road"
   t.improvement = ""
  if t.has("natural_id"): t.natural = Planet.NATURALS[t.natural_id][1]
 system.generate(world.world_seed, options is Dictionary and options.get("sol", false))
 suns.clear()
 galaxy.aliens = options.get("aliens", true) if options is Dictionary else true
 galaxy.generate(world.world_seed)
 cosmos.generate(world.world_seed)
 if options is Dictionary: for gal in options.get("inside", []).duplicate(): enter_galaxy(gal)
 Doom.restore(self)
 Strata.migrate(self)
 for who in players:
  lore.migrate(who)
  if not who.has("aurora_found"): who.aurora_found = world.polar_cells.any(func(j): return j in who.seen)
  if not has("Currency", who):
   who.stock.Gold = 0
   who.bank = 0
  for k in Industry.RAW + Industry.GOODS:
   if not who.stock.has(k): who.stock[k] = 0
  if not who.has("progress"): who.progress = {}
  if not who.has("space"): who.space = {"missions": [], "sites": {}, "probed": {}}
  if not who.has("stars"): who.stars = {"voyages": [], "colonies": {}, "probed": {}}
  if not who.has("acts"): who.acts = {}
  if who.has("culture"):
   who.erase("culture")
  if not who.has("influence"):who.influence=0.
  # The ring round a moon of 0.45 is a ring round that moon's planet now.
  if who.has("realm"):
   for place in who.realm.get("built", {}).keys():
    if "Moon ring" not in who.realm.built[place]: continue
    var host = sky_of(place).parent_of(place)
    who.realm.built[place].erase("Moon ring")
    if who.realm.built[place].is_empty(): who.realm.built.erase(place)
    var to = host.name if host else place
    if not who.realm.built.has(to): who.realm.built[to] = []
    who.realm.built[to].append("Planet ring")
   for j in who.realm.get("yard", []):
    if j.kind != "Moon ring": continue
    var host = sky_of(j.place).parent_of(j.place)
    j.kind = "Planet ring"
    if host: j.place = host.name
  Faiths.migrate(self, who)
  Treasures.migrate(who.works)
  # The road to space gained two steps in 0.32. Whoever had a port on the Moon has surely walked there.
  if "Lunar port" in who.projects: for k in ["Moon landing"]: if k not in who.projects: who.projects.append(k)
  # The spacewalk is gone, and the Moon landing opens everything the home station used to open by itself.
  who.projects.erase("Spacewalk")
  if "Moon landing" in who.projects: Projects.open_space(self, who)
  if who.has("realm"):
   for s in who.realm.get("fleet", []): s.unit.kind = Armada.RENAMED.get(s.unit.kind, s.unit.kind)
   for j in who.realm.get("yard", []): j.kind = Armada.RENAMED.get(j.kind, j.kind)
 p = players[active]
 if a.size() < 23: Wildlife.populate(self)
 for t in world.tiles: for k in ["plan", "plan_end", "plan_owner"]: t.erase(k)
 for u in units:
  if u.kind == "Builder": u.kind = "Merchant" if has("Trade", players[u.owner]) else "Settler"
  u.kind = now_called(RENAMED.get(u.kind, u.kind), u.owner)
  if Instead.MATCH.has(u.kind) and u.owner < players.size():
   Instead.enlist(self, u, u.kind)
   u.erase("might")
 for f in players: if f.faith and holy_city(f.id) == null: consecrate(f)
 # Moai were a wonder before Rapa Nui taught them. Those already raised stay on their shore.
 wonders.erase("Moai")
 for k in Treasures.OLD: if legends.has(k): legends[Treasures.OLD[k]] = legends[k]
 Boons.reserve(self)
 for c in cities:
  c.built.erase("Moai")
  c.get("sites", {}).erase("Moai")
 # Until 0.49 an airport was a building in the city.
 for c in cities:
  if "Airport" not in c.built: continue
  c.built.erase("Airport")
  c.get("sites", {}).erase("Airport")
  var field = territory(c).filter(func(i): return i != c.at and world.tiles[i].kind == "Plains" and world.tiles[i].improvement in ["", "Farm", "Pasture"] and not world.tiles[i].get("wonder", "") and not world.hallowed(i))
  if field: world.tiles[field[-1]].improvement = "Airport"
 for t in world.tiles:
  if t.get("wonder", "") == "Moai":
   t.wonder = ""
   t.improvement = "Moai"
 for q in posts:
  for asked in q.get("quests", {}).values():
   if asked.get("kind", "") != "tech": continue
   var now = lore.now_called(asked.arg)
   if now != asked.arg: for k in ["deed", "text"]: asked[k] = asked[k].replace(asked.arg, now)
   asked.arg = now
  if q.get("overlord", -1) >= 0 and q.id not in players[q.overlord].allies: players[q.overlord].allies.append(q.id)
 share_stores()
 Works.lay_veins(self)
 for k in PEOPLE_GONE:
  legends.erase(k)
  units = units.filter(func(u): return u.get("person", "") != k)
  for f in players:
   for list in ["people", "claims", "heroes", "passed", "deeds"]: if f.has(list): f[list].erase(k)
   if f.get("quest", {}).get("deeds", {}).get("k", "") == k: f.quest.erase("deeds")
 for c in cities:
  c.job = now_called(RENAMED.get(c.job, c.job), c.owner)
  c.queue = c.get("queue", []).map(func(k): return now_called(RENAMED.get(k, k), c.owner))
  if not c.has("desks"): c.desks = {}
  if c.focus == "Industry": c.focus = "Production"
  if order_name(c.job) not in UNITS and order_name(c.job) not in BUILD and c.job not in Projects.ROWS and "@" not in c.job: c.job = ""
  c.queue = c.get("queue", []).filter(func(k): return k in UNITS or k in BUILD or k in Projects.ROWS or "@" in k)
  Treasures.migrate(c.works)
  # Older campaigns kept finished wonders in the city. Give each a tile where the land allows.
  if not c.has("sites"):
   c.sites = {}
   for k in c.built.filter(func(x): return x in WONDERS):
    var spots = Works.wonder_sites(self, c, k)
    if spots:
     c.sites[k] = spots[0]
     world.tiles[spots[0]].wonder = k
     world.tiles[spots[0]].improvement = ""
 Siege.sort_out(self)
 return true
