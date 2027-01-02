extends RefCounted
## One language for every bonus in the game. Leaders, buildings, wonders of nature, discoveries, beliefs, great works,
## great people, governors, city states, resolutions and units each carry a line written in it (gifts_data.gd),
## so whatever a people gathers adds up the same way and the words a player reads are made from the rule itself.
##
## A line is a list of parts set apart by commas:
##  food+2   sci%10            a yield in every city, flat or in percent. Held by one city, it counts there only
##  *food+2  ^food+2           from one city to all of them; or only in the capital
##  food/lake=2                2 for each lake tile
##  ...@peace                  only while the condition holds
##  r:sea+1                    a rule for the whole people
##  att:melee/hills+20         percent in battle for a kind of troops on a kind of ground. def: when attacked
##  cost:ships-20  move:ships+1  can:peaks
##  win>honor 8+prod 8         gifts when something happens
##  every 12>troop 1  now>gold 50
const Data = preload("res://src/gifts_data.gd")
const Almanac = preload("res://src/almanac.gd")
const LAND = ["farm", "pasture", "lodge", "plant", "mine", "quarry", "mill", "boats", "windmill", "road", "forest", "jungle", "taiga", "woods", "wild", "desert", "grass", "savannah", "tundra", "ice", "wet", "lake", "shallow", "deep", "sea", "river", "flood", "hills", "natural", "oasis", "herd", "game", "fish", "lux", "metal", "stone", "stones", "shore", "power", "fort"]
const YIELD = ["food", "prod", "sci", "gold", "cult"]
const WORDS = {"food": "food", "prod": "industry", "sci": "science", "gold": "gold", "cult": "influence", "happy": "happiness", "health": "health", "tour": "tourism", "faith": "religious pressure",
 "xp": "XP for new troops", "armor": "city armor", "guard": "city strength", "mend": "city repair", "loyal": "loyalty", "crime": "crime", "clean": "pollution", "build": "buildings", "army": "troops", "draw": "pull on migrants"}
const COUNTS = {"farm": "farm", "pasture": "pasture", "lodge": "camp", "plant": "plantation", "mine": "mine", "quarry": "quarry", "mill": "lumber mill", "boats": "fishing boats", "windmill": "windmill", "road": "road tile",
 "forest": "forest tile", "jungle": "jungle tile", "taiga": "taiga tile", "woods": "wooded tile", "wild": "untouched wood", "desert": "desert tile", "grass": "grassland tile", "savannah": "savannah tile", "tundra": "tundra tile", "ice": "ice tile",
 "wet": "wetland tile", "lake": "lake tile", "shallow": "shallow sea tile", "deep": "deep sea tile", "sea": "sea tile", "river": "river tile", "flood": "desert river tile", "hills": "hill", "peaks": "mountain", "natural": "natural wonder", "oasis": "oasis",
 "herd": "herd", "game": "wild game", "fish": "shoal of fish", "lux": "luxury", "metal": "metal deposit", "stone": "stone or marble", "stones": "standing stone or mound", "shore": "coastal tile", "power": "power plant", "fort": "fort",
 "pop": "3 residents", "built": "3 buildings", "wonders": "wonder here", "works": "great work here", "relic": "relic here", "paint": "painting here", "book": "writing here", "song": "piece of music here", "dig": "artifact here",
 "school": "place of learning", "stage": "place of art", "temple": "temple or house of worship", "wall": "wall, court or barracks", "shop": "market, bank or harbor", "works_": "workshop, mill or factory", "faiths": "faith followed here", "cultures": "culture living here", "guards": "soldier near the city",
 "routes": "trade route", "towns": "other city you hold", "ports": "coastal city you hold", "friends": "people at peace with you", "allies": "ally", "states": "city state you have befriended", "vassals": "city state under you", "beliefs": "belief", "age": "age you have reached",
 "greats": "great person who has served you", "policies": "policy", "ideas": "10 technologies", "ships": "ship", "riders": "mounted troop", "army": "3 troops", "captured": "city you have captured", "camps": "camp you have broken", "allnatural": "natural wonder you hold", "allwonders": "wonder you hold", "allworks": "3 great works you hold", "projects": "project finished", "worlds": "world you have settled", "skies": "eclipse you have seen", "colonies": "colony you founded"}
const CONDS = {"peace": "at peace", "war": "at war", "coast": "in coastal cities", "river": "in river cities", "hills": "in cities beside hills", "faith": "where your faith is followed", "big": "in cities of 8 or more", "small": "in cities under 5", "cap": "in the capital", "spring": "in spring", "summer": "in summer", "autumn": "in autumn", "winter": "in winter",
 "night": "at midnight", "fullmoon": "under a full moon", "newmoon": "under a new moon", "lake": "beside a lake", "desert": "in desert cities", "cold": "in cold lands", "woods": "in cities among woods", "alone": "without allies", "walled": "behind city walls", "rich": "with 200 gold or more", "border": "where two cultures meet", "colony": "in colonies"}
const GROUPS = {"all": "all troops", "melee": "melee troops", "shot": "ranged troops", "siege": "siege engines", "mounted": "mounted troops", "ships": "ships", "spear": "anti-cavalry", "recon": "scouts", "air": "aircraft", "armor": "tanks", "holy": "holy troops", "elephant": "elephants", "land": "land troops", "gun": "firearms", "space": "spacecraft",
 "wonder": "wonders", "settler": "settlers", "build": "buildings", "infra": "improvements", "school": "places of learning", "walls": "city walls", "stage": "places of art", "civil": "civilians"}
const GROUND = {"open": "on open ground", "hills": "in hills", "woods": "in woods", "wet": "in wetlands", "desert": "in the desert", "snow": "in snow and tundra", "city": "against cities", "field": "in the field", "wounded": "against the wounded", "hurt": "while wounded", "home": "on home soil", "away": "beyond your borders", "beside": "beside a friend", "massed": "beside two friends", "alone": "fighting alone",
 "larger": "against larger empires", "coast": "on the coast", "river": "by a river", "night": "at midnight", "dawn": "at dawn", "heretic": "against other faiths", "stronger": "against stronger troops", "mounted": "against riders", "ships": "against ships", "air": "against aircraft", "fort": "against the dug in", "walls": "in your cities", "savannah": "on savannah", "far": "at range", "fresh": "at full health", "armored": "against heavy armor", "faith": "for a faith complete"}
const RULES = {"sea": "+%d movement at sea", "searchlight": "Ships see %d farther", "march": "Land troops move %d farther on home soil", "pow": "+%d power for all troops", "war": "+%d power for all troops at war", "home": "+%d power at home", "policy": "+%d policy slot", "routes": "+%d trade routes", "agents": "+%d agent", "infra%": "Improvements cost %d%% less",
 "wonder%": "Wonders cost %d%% less", "space%": "Space projects cost %d%% less", "rest": "War weariness fades faster", "calm": "Floods and droughts never reach your cities", "rain": "Drought never comes", "votes": "+%d votes in the world council", "sail": "Boats cross water one stage of seafaring early", "heal": "Troops recover %d more health a turn", 
 "sight": "Troops see %d farther", "ward%": "Disasters strike %d%% less often", "tribute": "+%d gold a turn from each city state that is your friend", "levy": "+%d industry in the capital for each city state under you", "reach": "Borders grow %d%% faster", "zeal": "Preachers convert %d more", "step": "+%d movement", "range": "Strikes %d farther", "hear%": "Transmission from other peoples is %d%% faster", "hold%": "Banks hold %d%% more", "lend%": "Loans cost %d%% less", "lane%": "Domestic routes earn %d%% more", "carry": "Merchants carry %d more",
 "forage": "Stores last %d turns longer without supply", "favor": "Favors for city states earn %d more relations"}
const CANS = {"lakecity": "Settlers may found cities on lakes", "hillfarm": "Farms can climb any hill", "twin": "Mounted troops are trained in pairs", "peaks": "Land troops cross mountains", "woodsmen": "Woods and wetlands never slow your troops", "fords": "Rivers never slow your troops", "nosupply": "Troops need no supply lines", "buywonder": "Wonders can be bought with gold", "sworn": "City states accept you as suzerain at 25 relations", "clans": "Barbarian clans leave you alone", "fearless": "Your troops never lose heart", "seaborn": "Any land troops can put to sea once Seafaring is known"}
const EVENTS = {"win": "Each victory", "sack": "Each captured city", "found": "Each new city", "wonder": "Each wonder you finish", "great": "Each great person who joins you", "age": "Each new age", "vassal": "Each city state that swears to you", "route": "Each new trade route", "work": "Each great work or relic you gain", "build": "Each building you finish", "tech": "Each technology", "favor": "Each favor done for a city state", "peace": "Each peace you make", "lost": "Each time disaster strikes you", "camp": "Each barbarian camp you break", "convert": "Each time you spread your faith", "eclipse": "Each eclipse", "fullmoon": "Each full moon", "hunt": "Each hunt"}
const GIVES = {"gold": "%d gold", "honor": "%d culture", "prod": "%d industry", "food": "%d food", "people": "%d resident", "idea": "completes a technology", "third": "a third of a technology", "xp": "%d XP for all troops", "heal": "%d health for all troops", "faith": "%d new believers at home", "loyal": "%d loyalty everywhere", "love": "%d relations with every people", "envoy": "%d relations with every city state", "great": "a great %s", "work": "a lost %s", "relic": "a relic", "troop": "%d free troops", "drill": "all troops rise a level", "chart": "charts the coasts", "raise": "a free %s", "stuff": "%d %s", "belief": "the next belief", "everyone": "%d resident in every city"}

## ---------------------------------------------------------------- reading the lines
static var book = {}
static func parse(line):
 if book.has(line): return book[line]
 var out = {"sum": [], "rule": {}, "can": [], "att": [], "def": [], "cost": [], "move": [], "on": {}, "every": [], "now": [], "says": []}
 for raw in line.split(", ", false):
  var part = raw.strip_edges()
  if ">" in part:
   var when = part.get_slice(">", 0)
   var gifts = []
   for g in part.get_slice(">", 1).split("+", false):
    var cut = g.find(" ")
    var what = g if cut < 0 else g.left(cut)
    var arg = "1" if cut < 0 else g.substr(cut + 1)
    gifts.append([what, int(arg) if arg.is_valid_int() else arg])
   if when == "now": out.now.append_array(gifts)
   elif when.begins_with("every "): out.every.append([int(when.substr(6)), gifts])
   else: out.on[when] = out.on.get(when, []) + gifts
   out.says.append("%s: %s" % ["At once" if when == "now" else ("Every %s turns" % when.substr(6) if when.begins_with("every ") else EVENTS.get(when, when)), ", ".join(gifts.map(gift_words))])
   continue
  var head = part.get_slice(":", 0) if ":" in part else ""
  if head == "can":
   out.can.append(part.substr(4))
   out.says.append(CANS.get(part.substr(4), part))
   continue
  var sign_ = "-" if "-" in part else "+"
  if head in ["r", "att", "def", "cost", "move"]:
   var body = part.substr(head.length() + 1)
   var at = body.rfind(sign_)
   var key = body.left(at)
   var n = int(body.substr(at + 1)) * (-1 if sign_ == "-" else 1)
   match head:
    "r":
     out.rule[key] = out.rule.get(key, 0) + n
     var form = RULES.get(key, key)
     out.says.append(form % n if "%d" in form else form)
    "cost":
     out.cost.append([key, n])
     out.says.append("%s cost %d%% %s" % [cap(GROUPS.get(key, key)), absi(n), "less" if n < 0 else "more"])
    "move":
     out.move.append([key, n])
     out.says.append("%s move %d farther" % [cap(GROUPS.get(key, key)), n])
    _:
     var who = key.get_slice("/", 0)
     var ground = key.get_slice("/", 1) if "/" in key else ""
     out[head].append([who, ground, n])
     var troops = "" if who == "" else (cap(GROUPS.get(who, who)) + " ")
     out.says.append(cap("%s%s %d%% harder%s" % [troops, "strike" if head == "att" else "hold", n, " " + GROUND.get(ground, ground) if ground else ""]))
   continue
  # A yield or a measure of city life.
  var scope = "here"
  if part[0] == "*": scope = "all"
  if part[0] == "^": scope = "cap"
  if scope != "here": part = part.substr(1)
  var cond = ""
  if "@" in part:
   cond = part.get_slice("@", 1)
   part = part.get_slice("@", 0)
  var row
  if "/" in part:
   var what = part.get_slice("/", 0)
   var rest = part.get_slice("/", 1)
   row = [what, int(rest.get_slice("=", 1)), false, scope, cond, rest.get_slice("=", 0)]
  else:
   var pct = "%" in part
   var cut = part.find("%") if pct else part.rfind(sign_)
   row = [part.left(cut), int(part.substr(cut + 1)) * (-1 if sign_ == "-" and not pct else 1), pct, scope, cond, ""]
  out.sum.append(row)
  out.says.append(sum_words(row))
 book[line] = out
 return out

static func cap(s): return s.left(1).to_upper() + s.substr(1)

## "farm3" counts farms by the three.
static func counted(k):
 if not k.ends_with("3") or k[0] == "~": return COUNTS.get(k, k)
 var word = COUNTS.get(k.left(-1), k.left(-1))
 if word.begins_with("3 "): return "9 " + word.substr(2)
 return "3 " + {"wooded tile": "wooded tiles", "untouched wood": "untouched woods"}.get(word, word + "s")

static func gift_words(g):
 var form = GIVES.get(g[0], g[0])
 if g[0] == "stuff":
  var bits = str(g[1]).split(" ")
  return "%s %s" % [bits[0], bits[1].to_lower()]
 if "%d" in form: return form % int(g[1]) + ("s" if g[0] == "people" and int(g[1]) > 1 else "")
 return form % str(g[1]).to_lower() if "%s" in form else form

static func sum_words(r):
 var key = r[0]
 var word = WORDS.get(key, key)
 var n = r[1]
 var out = ""
 if key == "cult" and not r[2]: out = "%+d%% influence" % (n * 10)
 elif key in ["build", "army"]: out = "%s cost %d%% less" % [cap(word), n]
 elif key == "clean": out = "%d%% less pollution" % n
 elif key == "crime": out = "%d less crime" % n if n > 0 else "%d more crime" % -n
 elif r[2]: out = "%+d%% %s" % [n, word]
 else: out = "%+d %s" % [n, word]
 if r[5]:
  var what = counted(r[5])
  # Yields want hands on the land.
  if r[0] in YIELD and r[5].trim_suffix("3") in LAND: what = "3 worked " + what.substr(2) if what.begins_with("3 ") else "worked " + what
  out += " for each " + what
 if r[4]: out += " " + CONDS.get(r[4], r[4])
 if r[3] == "all": out += " in every city"
 if r[3] == "cap": out += " in the capital"
 return out

## The words a player reads, made from the rule. A name before a bar is the bonus's own.
static func line_of(raw): return raw.get_slice("| ", 1) if "| " in raw else raw
## The plain bonuses of a line, for places that have no land to count or season to wait for.
static func flat(kind, k, key):
 var raw = Data[kind].get(k, "")
 return parse(line_of(raw)).sum.reduce(func(n, r): return n + (r[1] if r[0] == key and not r[2] and not r[4] and not r[5] else 0), 0) if raw else 0
static func title(raw): return raw.get_slice(" |", 0) if " | " in raw else ""
static func say(raw):
 if not raw: return ""
 return ". ".join(parse(line_of(raw)).says)
static func words(kind, k):
 var raw = Data[kind].get(k, "") if Data[kind] is Dictionary else Data[kind][k]
 return say(raw)
static func plus(text, kind, k):
 var more = words(kind, k)
 return text if not more else (more if not text else "%s. %s" % [text.trim_suffix("."), more])

## ---------------------------------------------------------------- what a people holds
## Everything lasting: [parsed line, its city or null, name, kind, only where the faith is followed].
static var kept = {}
static func mark(sim, f): return [sim.get_instance_id(), sim.turn, f.age, f.tech.size(), f.belief.size() if f.has("belief") else 0, f.get("policies", []).duplicate(), f.get("gov", ""), f.trad.size(), f.get("heroes", []).size(), sim.wonders.size(), sim.cities.size(), f.get("skies", 0), f.get("omens", {}).size(), sim.congress.get("active", []).size() if sim.congress.get("active") is Array else 0]
static func forget(): kept.clear()

static func rows(sim, f):
 var now = mark(sim, f)
 var hit = kept.get(f.id)
 if hit and hit.mark == now: return hit.rows
 var out = []
 var add = func(kind, k, c = null, faithful = false):
  var raw = Data[kind].get(k, "") if Data[kind] is Dictionary else (Data[kind][k] if k < Data[kind].size() else "")
  if raw: out.append([parse(line_of(raw)), c, str(k) if kind != "CIVS" else sim.CIVS[k][1], kind, faithful])
 add.call("CIVS", f.civ)
 for k in f.tech: add.call("TECHS", k)
 if f.get("gov", ""): add.call("GOVS", f.gov)
 for k in f.get("policies", []): add.call("POLICIES", k)
 for age in f.trad:
  var card = sim.trad_kind(f.trad[age]) + " " + str(int(age))
  add.call("TRADS", card)
  if int(age) == f.age: add.call("TRADS_NOW", card)
 if f.get("faith", ""): for k in f.get("belief", []): add.call("BELIEFS", k, null, true)
 for k in f.get("heroes", []): add.call("PEOPLE", k)
 for q in sim.posts:
  if q.type != "Envoy" or q.has("star") or q.get("fallen", false): continue
  if q.get("overlord", -1) == f.id: 
   add.call("STATES", sim.Clans.STATES[q.get("trait", 0)][0])
   add.call("CHARTERS", sim.Clans.STATES[q.get("trait", 0)][5])
 for k in sim.statecraft.RESOLUTIONS: if sim.statecraft.active(sim, k): add.call("RESOLUTIONS", k)
 for k in f.get("omens", {}): add.call("SKY", k)
 var nature = {}
 for c in sim.towns(f.id):
  for k in c.built:
   if sim.Boons.DATA.has(k): out.append([wonder(k), c, k, "WONDERS", false])
   elif Data.BUILD.has(k): add.call("BUILD", k, c)
  for w in c.works: add.call("WORKS", w, c)
  var made = {}
  for i in sim.territory(c):
   var t = sim.world.tiles[i]
   var j = t.get("natural_id", -1)
   if j >= 0 and not nature.has(j):
    nature[j] = true
    add.call("NATURALS", sim.Planet.NATURALS[j][1], c)
   if t.improvement and not made.has(t.improvement):
    made[t.improvement] = true
    add.call("INFRA", t.improvement, c)
  var g = sim.Governors.of(sim, c)
  if g and sim.Governors.seated(sim, g): add.call("GOVERNORS", g.name, c)
 var all = {"rule": {}, "can": {}, "att": [], "def": [], "cost": [], "move": []}
 for row in out:
  for k in row[0].rule: all.rule[k] = all.rule.get(k, 0) + row[0].rule[k]
  for k in row[0].can: all.can[k] = true
  for k in ["att", "def", "cost", "move"]: all[k].append_array(row[0][k])
 kept[f.id] = {"mark": now, "rows": out, "all": all, "towns": {}}
 return out

static func whole(sim, f):
 rows(sim, f)
 return kept[f.id]

static var wonders_read = {}
static func wonder(k):
 if wonders_read.has(k): return wonders_read[k]
 var d = load("res://src/boons.gd").DATA[k]
 var out = {"sum": [], "rule": d.get("rule", {}), "can": [], "att": [], "def": [], "cost": [], "move": [], "on": {}, "every": [], "now": [], "says": [d.text]}
 for where in ["all", "city"]:
  for key in d.get(where, {}):
   var n = d[where][key]
   var peace = key.begins_with("peace_")
   key = key.trim_prefix("peace_")
   var pct = key.ends_with("%") and key not in ["build%", "army%"]
   out.sum.append([key.trim_suffix("%"), n, pct, "all" if where == "all" else "here", "peace" if peace else "", "", 0])
 for p in d.get("per", []): out.sum.append([p[1], p[2], false, "here", "", "~" + p[0] + "~" + k, p[3]])
 if d.get("rule", {}).has("temples"): out.sum.append_array([["gold", 4, false, "all", "", "temple", 8], ["cult", 2, false, "all", "", "temple", 4]])
 wonders_read[k] = out
 return out

## ---------------------------------------------------------------- counting
static func hands(sim, c):
 var out = sim.work(c).duplicate()
 var climbers = c.pop
 for i in sim.territory(c):
  if climbers < 1: break
  if i in out or sim.world.tiles[i].kind not in ["Mountains", "Volcano"]: continue
  out.append(i)
  climbers -= 1
 return out

## Everything a bonus can ask of one tile.
static func tags(sim, f, i):
 var out = []
 var t = sim.world.tiles[i]
 const MADE = {"Farm": "farm", "Pasture": "pasture", "Camp": "lodge", "Plantation": "plant", "Mine": "mine", "Quarry": "quarry", "Lumber mill": "mill", "Fishing boats": "boats", "Windmill": "windmill", "Fort": "fort"}
 if MADE.has(t.improvement): out.append(MADE[t.improvement])
 elif t.improvement in ["Standing stone", "Stone alignment", "Stone circle", "Earth mound", "Earth tomb"]: out.append("stones")
 elif "plant" in t.improvement or "farm" in t.improvement or "dam" in t.improvement: out.append("power")
 if t.get("road", ""): out.append("road")
 if t.get("natural_id", 0) > 0: out.append("natural")
 if t.res:
  var shown = sim.shown_res(t, f)
  if shown == "Fish": out.append("fish")
  elif shown in ["Cattle", "Sheep", "Horses"]: out.append("herd")
  elif shown in sim.Planet.ANIMALS or shown == "Furs": out.append("game")
  elif shown in ["Copper", "Iron", "Gold", "Silver", "Uranium", "Aluminium"]: out.append("metal")
  elif shown in ["Stone", "Marble"]: out.append("stone")
  if sim.Works.RES.has(shown) and sim.Works.RES[shown][7]: out.append("lux")
 if t.water:
  if t.kind == "Lake" or t.get("lakebed", false): out.append("lake")
  else:
   out.append("sea")
   out.append("deep" if t.kind == "Deep ocean" else "shallow")
  return out
 if t.river >= 0: out.append("river")
 if t.bio == "Desert" and (t.river >= 0 or t.get("navigable", false)): out.append("flood")
 if t.get("oasis", false): out.append("oasis")
 if t.form == "Coast": out.append("shore")
 if t.kind == "Hills": out.append("hills")
 if t.kind in ["Mountains", "Volcano"]: out.append("peaks")
 match t.bio:
  "Forest": out.append("forest")
  "Jungle": out.append("jungle")
  "Taiga": out.append("taiga")
  "Desert": out.append("desert")
  "Grassland": out.append("grass")
  "Savannah": out.append("savannah")
  "Tundra": out.append("tundra")
  "Ice": out.append("ice")
 if t.bio in sim.Planet.WETLANDS: out.append("wet")
 if t.bio in ["Forest", "Jungle", "Taiga"]:
  out.append("woods")
  if t.improvement == "": out.append("wild")
 return out

## The flat bonuses that one tile can earn for a city, or for a people that has no city there yet: [yield, what it asks for,
## how much, whether it takes three such tiles, where it comes from]. Yields run food, industry, gold, science, culture.
const ORDER = {"food": 0, "prod": 1, "gold": 2, "sci": 3, "cult": 4}
static func laws(sim, f, c = null):
 var all = whole(sim, f)
 if not all.has("laws"): all.laws = {}
 var at = c.at if c else -1
 var now = [sim.turn, c.pop, c.built.size(), f.war.size(), f.stock.get("Gold", 0) >= 200] if c else [sim.turn]
 if all.laws.has(at) and all.laws[at][0] == now: return all.laws[at][1]
 var out = []
 var follow = c != null and f.get("faith", "") != "" and sim.faithful(c)
 # Most lines say nothing about single tiles. Those that do are picked out once for as long as the rows last.
 if not all.has("landed"):
  all.landed = []
  for row in all.rows:
   var some = row[0].sum.filter(func(r): return not (r[2] or not ORDER.has(r[0]) or r[5] == "" or r[5].trim_suffix("3") not in LAND + ["peaks"]))
   if some: all.landed.append([row, some])
 for pair in all.landed:
  var row = pair[0]
  if row[4] and not follow or row[3] == "INFRA" and row[1] != c or c == null and row[1] != null: continue
  for r in pair[1]:
   if row[1] != null and row[1] != c and r[3] != "all": continue
   if r[3] == "cap" and (c == null or not sim.is_capital(c)) or r[4] and (c == null or not holds(sim, c, r[4])): continue
   out.append([ORDER[r[0]], r[5].trim_suffix("3"), r[1], r[5].ends_with("3"), row[2]])
 all.laws[at] = [now, out]
 return out

## What the bonuses that count single tiles add to this one: five yields. Quick, for choosing where people work.
static func per_tile(sim, f, i, list):
 if list.is_empty(): return [0, 0, 0, 0, 0]
 # The same few tiles are asked about again and again while a turn is worked through.
 var t = sim.world.tiles[i]
 if not is_same(near_list, list) or near_turn != sim.turn:
  near_list = list
  near_turn = sim.turn
  near_tiles = {}
 var state = [t.improvement, t.res, t.bio, t.get("road", "")]
 var hit = near_tiles.get(i)
 if hit and hit[0] == state: return hit[1]
 var v = [0, 0, 0, 0, 0]
 near_tiles[i] = [state, v]
 var mine = tags(sim, f, i)
 for r in list: if not r[3] and r[1] in mine: v[r[0]] += r[2]
 return v

static var near_list = []
static var near_turn = -1
static var near_tiles = {}

## Every bonus on one tile of a city, as it is worked now or as it would be: [yield, how much, where it comes from]. A bonus
## for three tiles stands on the third of them.
static func parts(sim, c, i):
 var f = sim.players[c.owner]
 var out = []
 var list = laws(sim, f, c)
 if list:
  var mine = tags(sim, f, i)
  var busy = hands(sim, c) if list.any(func(r): return r[3] or r[1] == "peaks") else []
  for r in list:
   if r[1] not in mine: continue
   if r[1] == "peaks" and i not in busy: continue
   if r[3]:
    var same = busy.filter(func(j): return j == i or r[1] in tags(sim, f, j))
    var place = same.find(i) if i in same else same.size()
    if place % 3 != 2: continue
   out.append([r[0], r[2], r[4]])
 var nat = sim.world.tiles[i].get("natural_id", -1)
 if nat >= 0:
  # One wonder is counted once, on the first of its tiles that is worked.
  var on = sim.work(c).filter(func(j): return sim.world.tiles[j].get("natural_id", -1) == nat)
  if on.is_empty() or on[0] == i: for j in 2: if sim.Planet.NATURALS[nat][4 + j]: out.append([j, sim.Planet.NATURALS[nat][4 + j], sim.world.tiles[i].get("natural", "Natural wonder")])
 if i == c.at: out.append([0, sim.home_food(c), "Settlement"])
 return out

## With `worked`, only land that has hands on it is counted: what the residents work, and as many mountains as there are
## residents, since nobody can be sent to work a peak.
static func census(sim, c, worked = false):
 var n = {}
 var up = func(k): n[k] = n.get(k, 0) + 1
 var f = sim.players[c.owner]
 for i in (hands(sim, c) if worked else sim.territory(c)): for k in tags(sim, f, i): up.call(k)
 for b in c.built:
  if b in sim.WONDERS: up.call("wonders")
  if b in sim.Civics.SCHOLARLY: up.call("school")
  if b in Data.STAGES: up.call("stage")
  if b in ["Temple", "Sacred site"]: up.call("temple")
  if b in ["City walls", "Courthouse", "Barracks"]: up.call("wall")
  if b in ["Market", "Bank", "Harbor", "Stock exchange", "National bank", "Train station"]: up.call("shop")
  if b in ["Workshop", "Watermill", "Sawmill", "Guild hall", "Factory", "Foundry", "Refinery", "Electronics plant", "Fusion plant"]: up.call("works_")
 for w in c.works:
  up.call("works")
  up.call({"Relic": "relic", "Painting": "paint", "Writing": "book", "Music": "song", "Artifact": "dig"}[sim.Treasures.kind(w)])
 n.pop = int(c.pop / 3.0)
 n.built = int(c.built.size() / 3.0)
 n.faiths = c.faith.keys().filter(func(i): return c.faith[i] > 0).size()
 n.cultures = c.culture.keys().filter(func(i): return c.culture[i] > 0).size()
 var mine = nation(sim, f)
 for k in mine: n[k] = mine[k]
 for k in ["farm", "road", "pop", "built", "grass", "forest", "river", "desert", "hills", "sea", "shallow", "woods", "savannah", "taiga", "tundra", "jungle", "wet", "shore", "deep", "wild", "mine", "pasture"]: n[k + "3"] = int(n.get(k, 0) / 3.0)
 n.guards = mine["~troops"].filter(func(at): return sim.world.near(at, c.at) < 2.1).size()
 return n

static func nation(sim, f):
 var k = whole(sim, f)
 if k.has("tally"): return k.tally
 var n = {}
 k.tally = n
 var towns = sim.towns(f.id)
 var army = sim.troops(f.id).filter(func(u): return sim.UNITS[u.kind][2] > 0 and u.kind not in sim.CIVIL)
 n["~troops"] = army.map(func(u): return u.at)
 n.army = int(army.size() / 3.0)
 n.ships = army.filter(func(u): return sim.UNITS[u.kind][7] == "Sea").size()
 n.riders = army.filter(func(u): return group(sim, u.kind, "mounted")).size()
 n.routes = f.get("lanes", f.routes).size()
 n.towns = maxi(0, towns.size() - 1)
 n.ports = towns.filter(func(c): return sim.shore(c) >= 0).size()
 n.friends = sim.players.filter(func(o): return o.id != f.id and not f.war.has(o.id) and f.opinion[o.id] >= 0 and sim.met(f, o) and sim.towns(o.id).size() > 0).size()
 n.colonies = sim.Colonies.held(sim, f).size()
 n.allies = f.allies.size()
 n.states = sim.posts.filter(func(q): return sim.Clans.standing(sim, f, q) > 0).size()
 n.vassals = sim.posts.filter(func(q): return q.type == "Envoy" and q.get("overlord", -1) == f.id and not q.get("fallen", false)).size()
 n.beliefs = f.get("belief", []).size()
 n.age = f.age
 n.greats = f.get("served", 0)
 n.policies = f.policies.size()
 n.ideas = int(f.tech.size() / 10.0)
 n.captured = f.get("captures", 0)
 n.camps = f.get("camps", 0)
 n.projects = f.projects.size()
 n.worlds = sim.worlds(f).size()
 n.skies = f.get("skies", 0)
 n.allwonders = towns.reduce(func(a, c): return a + c.built.filter(func(b): return b in sim.WONDERS).size(), 0)
 n.allworks = int(towns.reduce(func(a, c): return a + c.works.size(), 0) / 3.0)
 n.allnatural = k.rows.filter(func(r): return r[3] == "NATURALS").size()
 return n

static func holds(sim, c, cond):
 var f = sim.players[c.owner]
 var t = sim.world.tiles[c.at]
 match cond:
  "": return true
  "peace": return f.war.is_empty()
  "war": return not f.war.is_empty()
  "coast": return sim.shore(c) >= 0
  "river": return t.river >= 0
  "hills": return t.kind == "Hills" or t.adj.any(func(i): return sim.world.tiles[i].kind in ["Hills", "Mountains"])
  "faith": return f.get("faith", "") != "" and sim.faithful(c)
  "big": return c.pop >= 8
  "small": return c.pop < 5
  "cap": return sim.is_capital(c)
  "spring": return Almanac.season(sim.turn, t.p.y) == 0
  "summer": return Almanac.season(sim.turn, t.p.y) == 1
  "autumn": return Almanac.season(sim.turn, t.p.y) == 2
  "winter": return Almanac.season(sim.turn, t.p.y) == 3
  "night": return Almanac.hour(sim.turn) == 2
  "fullmoon": return Almanac.moon(sim.turn) == 4
  "newmoon": return Almanac.moon(sim.turn) == 0
  "lake": return t.adj.any(func(i): return sim.world.tiles[i].kind == "Lake") or t.get("lakebed", false)
  "desert": return t.bio == "Desert" or t.adj.filter(func(i): return sim.world.tiles[i].bio == "Desert").size() > 1
  "cold": return t.bio in ["Tundra", "Taiga", "Ice"]
  "woods": return t.adj.filter(func(i): return sim.world.tiles[i].bio in ["Forest", "Jungle", "Taiga"]).size() > 1
  "alone": return f.allies.is_empty()
  "walled": return "City walls" in c.built
  "rich": return f.stock.get("Gold", 0) >= 200
  "colony": return sim.Colonies.overseas(c)
  "border": return c.culture.keys().filter(func(i): return c.culture[i] > 0).size() > 1
 return false

## Every flat and percent bonus in one city, added up once a turn or whenever the city changes.
static func city(sim, c):
 if c.owner >= sim.players.size(): return {"flat": {}, "rate": {}}
 var f = sim.players[c.owner]
 var all = whole(sim, f)
 var now = [c.built.size(), c.works.size(), c.pop, c.get("land", []).size(), f.war.size(), sim.active == c.owner, sim.turn, c.focus, hash(c.locked), hash(c.get("desks", {}))]
 var hit = all.towns.get(c.at)
 if hit and hit[0] == now: return hit[1]
 # Counting asks the game things that may ask for this again, so an unfinished answer stands in meanwhile.
 var out = {"flat": {}, "rate": {}, "from": []}
 all.towns[c.at] = [now, out]
 if hit and (hit[0][0] != now[0] or hit[0][1] != now[1] or hit[0][3] != now[3]):
  # The city has changed since the list was made: read its own sources again.
  kept.erase(f.id)
  all = whole(sim, f)
  all.towns[c.at] = [now, out]
 var n = census(sim, c)
 # Food, industry, gold, science and culture come only from land that somebody works. Health, content and the like come from all of it.
 var tilled = census(sim, c, true)
 var capital = sim.is_capital(c)
 var follow = f.get("faith", "") != "" and sim.faithful(c)
 var seen = {}
 for row in all.rows:
  if row[4] and not follow: continue
  if row[3] == "INFRA" and row[1] != c: continue
  for r in row[0].sum:
   if row[1] != null and row[1] != c and r[3] != "all": continue
   if r[3] == "cap" and not capital: continue
   if r[4] and not holds(sim, c, r[4]): continue
   var v = r[1]
   if r[5]:
    var many = sim.Boons.count(sim, c, r[5].get_slice("~", 1), r[5].get_slice("~", 2)) if r[5][0] == "~" else (tilled if r[0] in YIELD else n).get(r[5], 0)
    v = many * r[1]
   if v == 0: continue
   var to = out.rate if r[2] else out.flat
   to[r[0]] = to.get(r[0], 0) + v
   out.from.append([row[2], row[3], r[0], v, r[2]])
 return out

static func sum(sim, c, key):
 return city(sim, c).flat.get(key.trim_suffix("%"), 0)

static func yields(sim, c, v):
 var got = city(sim, c)
 var out = v.duplicate()
 for i in 5:
  out[i] += got.flat.get(YIELD[i], 0)
  out[i] += int(maxi(0, out[i]) * got.rate.get(YIELD[i], 0) / 100.0)
 return out

static func rule(sim, f, key): return whole(sim, f).all.rule.get(key, 0)
static func can(sim, f, key): return whole(sim, f).all.can.has(key)

## ---------------------------------------------------------------- troops
static func group(sim, k, which):
 if which in ["all", ""]: return true
 if not sim.UNITS.has(k):
  match which:
   "wonder": return k in sim.WONDERS
   "build": return sim.BUILD.has(k) and k not in sim.WONDERS
   "infra": return sim.Works.INFRA.has(k)
   "school": return k in sim.Civics.SCHOLARLY
   "walls": return k == "City walls"
   "stage": return k in Data.STAGES
  return false
 var row = sim.UNITS[k]
 var arm = sim.Warfare.arm(k)
 match which:
  "land": return row[7] in ["Land", "Siege"]
  "melee": return arm in ["Melee", "Anti-cavalry"]
  "shot": return arm == "Ranged"
  "siege": return row[7] == "Siege"
  "support": return arm == "Support"
  "mounted": return arm in ["Light cavalry", "Heavy cavalry"] and row[6] not in ["Armor", "Drone"]
  "ships": return row[7] == "Sea"
  "spear": return arm == "Anti-cavalry"
  "recon": return arm == "Scouts"
  "air": return row[7] == "Air"
  "armor": return row[6] == "Armor"
  "holy": return sim.Faiths.UNITS.has(k)
  "elephant": return row[6] == "Elephantry"
  "gun": return arm in ["Ranged", "Siege"] and row[5] in ["Iron", "Steel", "Aluminium"]
  "space": return row[7] == "Space"
  "settler": return k in ["Settler", "Colonist"]
  "civil": return k in sim.CIVIL
 return false

static func moves(sim, f, k):
 var n = 0
 for r in whole(sim, f).all.move: if group(sim, k, r[0]): n += r[1]
 return mini(n, 4)

static func cost(sim, f, k):
 var n = 0
 for r in whole(sim, f).all.cost: if group(sim, k, r[0]) and (r[0] != "all" or sim.UNITS.has(k)): n += r[1]
 return clampf(1.0 + n / 100.0, 0.4, 2.0)

static func ground(sim, u, foe, is_city, spot, key):
 var t = sim.world.tiles[spot]
 match key:
  "": return true
  "open": return t.kind == "Plains" and t.bio not in ["Forest", "Jungle", "Taiga"] and t.bio not in sim.Planet.WETLANDS
  "hills": return t.kind in ["Hills", "Mountains"]
  "woods": return t.bio in ["Forest", "Jungle", "Taiga"]
  "wet": return t.bio in sim.Planet.WETLANDS or t.kind == "Lake"
  "desert": return t.bio == "Desert"
  "savannah": return t.bio == "Savannah"
  "snow": return t.bio in ["Tundra", "Taiga", "Ice"]
  "city": return is_city
  "field": return not is_city
  "wounded": return foe != null and foe.hp < 70
  "hurt": return u != null and u.hp < 80
  "fresh": return u != null and u.hp >= sim.full_hp(u)
  "home": return u != null and t.owner == u.owner
  "away": return u != null and t.owner != u.owner
  "beside", "massed", "alone":
   if u == null: return false
   var n = sim.units.filter(func(v): return v != u and v.owner == u.owner and sim.UNITS[v.kind][2] > 0 and sim.world.near(v.at, spot) < 1.5).size()
   return n > 0 if key == "beside" else (n > 1 if key == "massed" else n == 0)
  "larger": return u != null and foe != null and foe.owner >= 0 and foe.owner < sim.players.size() and sim.towns(foe.owner).size() > sim.towns(u.owner).size()
  "heretic": return u != null and foe != null and foe.owner >= 0 and foe.owner < sim.players.size() and sim.players[u.owner].faith != "" and sim.players[foe.owner].faith != sim.players[u.owner].faith
  "coast": return t.form == "Coast" or t.water or t.adj.any(func(i): return sim.world.tiles[i].water)
  "river": return t.river >= 0
  "night": return Almanac.hour(sim.turn) == 2
  "dawn": return Almanac.hour(sim.turn) == 3
  "faith": return u != null and sim.Faiths.complete(sim.players[u.owner])
  "stronger": return u != null and foe != null and not is_city and sim.UNITS[foe.kind][2] > sim.UNITS[u.kind][2]
  "mounted": return foe != null and not is_city and group(sim, foe.kind, "mounted")
  "ships": return foe != null and not is_city and group(sim, foe.kind, "ships")
  "air": return foe != null and not is_city and group(sim, foe.kind, "air")
  "armored": return foe != null and not is_city and sim.Warfare.ARMS.get(foe.kind, ["", 0])[1] >= 20
  "fort": return foe != null and (is_city or foe.get("fortified", false))
  "walls": return is_city
  "far": return u != null and foe != null and sim.world.near(u.at, foe.at) > 1.5
 return false

## Attack and defense multipliers with their notes. What a people brings to a battle grows more slowly past half as much again.
static func soft(n): return n if n <= 50 else 50 + (n - 50) * 0.4
static func battle(sim, u, target, is_city):
 var notes = []
 var add = func(rows_, kind, who, foe):
  var n = 0
  for r in rows_:
   if r[0] and kind != "" and not group(sim, kind, r[0]) or r[0] and r[0] != "all" and kind == "": continue
   if ground(sim, who, foe, is_city, target.at, r[1]): n += r[2]
  return n
 var a = 0
 var d = 0
 if u.owner < sim.players.size():
  a = soft(add.call(whole(sim, sim.players[u.owner]).all.att, u.kind, u, target))
  if a: notes.append("your people +%d%%" % a)
  var own = add.call(parse(line_of(Data.UNITS.get(u.kind, ""))).att, "", u, target)
  if own: notes.append("%s +%d%%" % [title(Data.UNITS[u.kind]).to_lower(), own])
  a += own + drilled(sim, u, target, is_city, target.at, "att")
 if target.owner >= 0 and target.owner < sim.players.size():
  var kind = "" if is_city else target.kind
  var them = null if is_city else target
  d = soft(add.call(whole(sim, sim.players[target.owner]).all.def, kind, them if them else {"owner": target.owner, "hp": 100, "at": target.at}, u))
  if not is_city: d += add.call(parse(line_of(Data.UNITS.get(kind, ""))).def, "", target, u) + drilled(sim, target, u, false, target.at, "def")
  if d: notes.append("their defense +%d%%" % d)
 return [1.0 + a / 100.0, 1.0 + d / 100.0, notes]

## What promotions add, in the same words.
static func drilled(sim, u, foe, is_city, spot, side):
 var n = 0
 for k in u.get("traits", []):
  if not Data.PROMOTIONS.has(k): continue
  for r in parse(line_of(Data.PROMOTIONS[k][1]))[side]: if ground(sim, u, foe, is_city, spot, r[1]): n += r[2]
 return n
static func trained(u, key):
 var n = 0
 for k in u.get("traits", []): if Data.PROMOTIONS.has(k): n += parse(line_of(Data.PROMOTIONS[k][1])).rule.get(key, 0)
 return n + parse(line_of(Data.UNITS.get(u.kind, ""))).rule.get(key, 0)

## ---------------------------------------------------------------- when things happen
static func event(sim, f, when, c = null, u = null):
 if f == null or f.id >= sim.players.size(): return
 var got = []
 for row in rows(sim, f): if row[0].on.has(when): for g in row[0].on[when]: got.append([g, row[1]])
 if u != null:
  for line in [Data.UNITS.get(u.kind, "")] + u.get("traits", []).map(func(k): return Data.PROMOTIONS[k][1] if Data.PROMOTIONS.has(k) else ""):
   if line: for g in parse(line_of(line)).on.get(when, []): got.append([g, null])
 if got.is_empty(): return
 var tally = {}
 for g in got:
  if g[0][1] is int and g[0][0] not in ["idea", "third", "drill", "chart"]: tally[g[0][0]] = tally.get(g[0][0], 0) + g[0][1]
  else: give(sim, f, c if c else g[1], g[0])
 for k in tally: give(sim, f, c, [k, tally[k]])
 if when not in ["tech", "build", "hunt", "convert", "win"] and tally: sim.log_event(f.id, "%s   ·   %s" % [EVENTS[when], ", ".join(tally.keys().map(func(k): return "+" + gift_words([k, tally[k]])))])

static func turn(sim, f):
 for row in rows(sim, f):
  for e in row[0].every:
   if sim.turn > 1 and (sim.turn + absi(hash(row[2])) % e[0]) % e[0] == 0:
    for g in e[1]: give(sim, f, row[1], g)
    sim.log_event(f.id, "%s   ·   %s" % [row[2], ", ".join(e[1].map(gift_words))], row[1].at if row[1] else -1)
  # Gifts that come once, on the first turn a source is held.
  if row[0].now:
   if not f.has("gifted"): f.gifted = {}
   if not f.gifted.has(row[2]):
    f.gifted[row[2]] = sim.turn
    for g in row[0].now: give(sim, f, row[1], g)
    sim.log_event(f.id, "%s   ·   %s" % [row[2], ", ".join(row[0].now.map(gift_words))], row[1].at if row[1] else -1)
 if Almanac.moon(sim.turn) == 4: event(sim, f, "fullmoon")

static func give(sim, f, c, g):
 if c == null or c.owner != f.id:
  var mine = sim.towns(f.id)
  if mine.is_empty(): return
  c = sim.capital(f.id)
 if c == null: return
 var n = g[1]
 match g[0]:
  "prod": c.prod += n
  "food": c.food += n
  "honor": sim.honor(f, n)
  "xp": for u in sim.troops(f.id): if sim.Warfare.fights(sim, u): u.xp += n
  "heal": for u in sim.troops(f.id): u.hp = mini(sim.full_hp(u), u.hp + n)
  "faith": if f.get("faith", ""): sim.spread(c, "faith", f.id, n)
  "envoy": for q in sim.posts: if q.type == "Envoy" and q.id < f.opinion.size() and sim.Clans.found(sim, f, q): f.opinion[q.id] += n
  "love": for o in sim.players: if o.id != f.id and o.id < f.opinion.size(): f.opinion[o.id] += n
  "third":
   for i in n:
    var aim = f.target if f.get("target", "") and f.target not in f.tech else sim.lore.suggest(sim, f)
    if aim: f.progress[aim] = minf(6.0, f.progress.get(aim, 0.0) + 2.0)
  "relic":
   var left = sim.Treasures.RELICS.keys().filter(func(x): return not sim.legends.has(x))
   if left: sim.Boons.hang(sim, f, c, left[absi(hash([f.id, sim.turn])) % left.size()], "")
   else: sim.honor(f, 15)
  "raise": if sim.BUILD.has(n) and n not in c.built: c.built.append(n)
  "stuff": sim.gain(f, str(n).get_slice(" ", 1), int(str(n).get_slice(" ", 0)), c)
  _: sim.Boons.give(sim, f, c, g, "")

## ---------------------------------------------------------------- reading it back
