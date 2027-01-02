extends RefCounted
## The small powers of the world. City states prize good relations and pay for them, each in its own
## way. Barbarian clans each have a temper: some raid whoever is weak, some keep a bargain,
## some will fight for anyone's gold. Either can be hired, courted or attacked.

## [name, calling, bonus text, per-turn yield for a suzerain, mercenary, what only the suzerain may have, its kind, what it does]
## Yields: food and industry go to the capital, the rest to the treasury, culture and science.
## Kinds: "unit" and "structure" are built in cities, "infrastructure" on the land, "bonus" simply applies.
const STATES = [
 ["Tyre", "Harbor city", "+4 gold each turn", {"gold": 4}, "Galley", "Murex dye works", "structure", "+7 gold in a coastal city"],
 ["Byblos", "Scribe city", "+3 science each turn", {"lore": 3}, "Archers", "Papyrus house", "structure", "+6 science"],
 ["Palmyra", "Caravan city", "+3 gold and +1 culture each turn", {"gold": 3, "culture": 1}, "Horsemen", "Camel archer", "unit", "A fast mounted archer that strikes 30% harder in the desert"],
 ["Argos", "Warrior city", "New soldiers sworn to you arrive every 12 turns", {"troops": 12}, "Spearmen", "Argive hoplite", "unit", "A shield wall that holds 25% better beside a friend"],
 ["Dodona", "Oracle city", "+3 culture and +1 science each turn", {"culture": 3, "lore": 1}, "Archers", "Whispering oaks", "bonus", "+1 science and +10% influence in every settlement"],
 ["Bukhara", "Silk city", "+2 gold, +1 culture and +1 science each turn", {"gold": 2, "culture": 1, "lore": 1}, "Horse Archer", "Mulberry grove", "infrastructure", "+3 gold and +1 influence from silk"],
 ["Kish", "Granary city", "+5 food each turn in your capital", {"food": 5}, "Spearmen", "Canal garden", "infrastructure", "+4 food beside a river"],
 ["Great Zimbabwe", "Mason city", "+4 industry each turn in your capital", {"industry": 4}, "Archers", "Great Enclosure", "structure", "+6 industry"],
 ["Rapa Nui", "Carver city", "+2 culture each turn", {"culture": 2}, "Archers", "Moai", "infrastructure", "+3 influence and +1 science on a coastal tile"],
 ["Nan Madol", "Reef city", "+3 food each turn in your capital", {"food": 3}, "Galley", "Reef islet", "infrastructure", "+3 food, +1 industry and +1 gold on shallow sea"],
 ["Ragusa", "Merchant city", "+4 gold each turn", {"gold": 4}, "Spearmen", "Ragusan charter", "bonus", "Two more trade routes"],
 ["Kathmandu", "Mountain city", "+2 culture and +1 science each turn", {"culture": 2, "lore": 1}, "Archers", "Gurkha", "unit", "Infantry that strikes 35% harder in hills and woods"],
 ["Hattusa", "Forge city", "+3 industry each turn in your capital", {"industry": 3}, "Chariot", "Forge treaty", "bonus", "Military units cost 15% less"],
 ["Caral", "Garden city", "+4 food each turn in your capital", {"food": 4}, "Archers", "Peaceful plazas", "bonus", "+9 health in every settlement"],
 ["Cahokia", "Mound city", "+3 industry each turn in your capital", {"industry": 3}, "Archers", "Platform mound", "infrastructure", "+2 influence, +1 food and +1 gold on open plains"],
 ["Armagh", "Monastery city", "+2 culture and +2 science each turn", {"culture": 2, "lore": 2}, "Spearmen", "Scriptorium", "structure", "+60% influence"],
 ["Beirut", "Printing city", "+3 science and +1 gold each turn", {"lore": 3, "gold": 1}, "Galley", "Printing quarter", "structure", "+7 science"],
 ["Doha", "Pearl city", "+5 gold each turn", {"gold": 5}, "Camel archer", "Pearl bank", "infrastructure", "+4 gold and +1 influence on shallow sea"],
 ["Durban", "Surf city", "+3 food each turn in your capital and +1 culture", {"food": 3, "culture": 1}, "Spearmen", "Golden mile", "bonus", "+2 gold, +2 food and +1 influence in every coastal settlement"],
 ["Havana", "Festival city", "+3 culture and +1 gold each turn", {"culture": 3, "gold": 1}, "Galley", "Cigar hall", "structure", "+60% influence"],
 ["Kuala Lumpur", "Tower city", "+4 industry each turn in your capital", {"industry": 4}, "Archers", "Gold dredge", "infrastructure", "+3 industry and +2 gold beside a river"],
 ["La Paz", "High city", "+2 industry each turn in your capital and +2 culture", {"industry": 2, "culture": 2}, "Archers", "Colorado", "unit", "Riflemen that strike 30% harder at home or from the hills"],
 ["Nassau", "Pirate republic", "+4 gold each turn and +1 culture", {"gold": 4, "culture": 1}, "Galley", "Buccaneer sloop", "unit", "Your best light ship under a black flag. It attacks and pillages any people without a declared war"],
 ["Algiers", "Barbary regency", "+3 gold each turn and +2 industry in your capital", {"gold": 3, "industry": 2}, "Galley", "Barbary corsair", "unit", "Your best light ship under a corsair's flag. It attacks and pillages any people without a declared war"],
 ["Valletta", "Bastion city", "+3 industry each turn in your capital and +1 culture", {"industry": 3, "culture": 1}, "Spearmen", "Knights' hospital", "bonus", "+6 city strength and +4 health in every settlement"],
 ["Geneva", "Treaty city", "+2 science and +2 gold each turn", {"lore": 2, "gold": 2}, "Spearmen", "Watchmakers' guild", "bonus", "+1 science and +1 industry in every settlement"],
 ["Singapore", "Straits city", "+5 gold each turn", {"gold": 5}, "Galley", "Free port", "bonus", "+3 gold and +1 food in every coastal settlement"],
 ["Zanzibar", "Spice city", "+3 gold each turn and +2 food in your capital", {"gold": 3, "food": 2}, "Archers", "Clove groves", "bonus", "+2 gold and +10% influence for each plantation"],
 ["Maragheh", "Star city", "+4 science each turn", {"lore": 4}, "Horse Archer", "Star tables", "bonus", "+8% science in every settlement"],
 ["Venice", "Lagoon city", "+4 gold and +1 culture each turn", {"gold": 4, "culture": 1}, "Galley", "Arsenal of the lagoon", "bonus", "Ships cost 20% less and move 1 farther"],
 ["Lhasa", "Palace city", "+3 culture each turn", {"culture": 3}, "Archers", "Rooftop pilgrimage", "bonus", "+8% influence and +2 happiness in every settlement"],
 ["Tiwanaku", "Lake city", "+4 food each turn in your capital", {"food": 4}, "Archers", "Raised fields", "bonus", "+2 food for each lake tile and +1 food in every settlement"],
 ["Reykjavik", "Hearth city", "+2 industry each turn in your capital and +2 science", {"industry": 2, "lore": 2}, "Galley", "Deep heat", "bonus", "+1 industry and +3 health in every settlement"],
 ["Panama", "Isthmus city", "+3 gold each turn and +2 industry in your capital", {"gold": 3, "industry": 2}, "Galley", "Canal zone", "bonus", "+2 gold for each trade route, and ships move 1 farther"],
 ["Malacca", "Monsoon city", "+4 gold each turn", {"gold": 4}, "Archers", "Harbour law", "bonus", "+1 gold for each trade route and each people at peace with you"],
 ["Muscat", "Incense city", "+3 gold and +2 culture each turn", {"gold": 3, "culture": 2}, "Camel archer", "Monsoon pilots", "bonus", "+2 movement at sea and +1 gold in every coastal settlement"],
 ["Petra", "Cistern city", "+3 gold and +1 culture each turn", {"gold": 3, "culture": 1}, "Camel archer", "Rose cisterns", "bonus", "+2 food and +2 health in every desert settlement"],
 ["Hong Kong", "Exchange city", "+5 gold each turn", {"gold": 5}, "Galley", "Ticker tape", "bonus", "+8% gold in every settlement"],
 ["Timbuktu", "Book city", "+3 science and +1 gold each turn", {"lore": 3, "gold": 1}, "Camel archer", "Desert libraries", "bonus", "+2 science for each place of learning"],
 ["Mogadishu", "Weaver city", "+3 gold each turn and +2 food in your capital", {"gold": 3, "food": 2}, "Archers", "Merchant hosts", "bonus", "+2 gold for each people at peace with you"],
 ["Novgorod", "Assembly city", "+2 culture each turn and +3 industry in your capital", {"culture": 2, "industry": 3}, "Spearmen", "Town assembly", "bonus", "+25% loyalty and +1 happiness in every settlement"],
 ["Riga", "Amber city", "+3 gold and +1 science each turn", {"gold": 3, "lore": 1}, "Spearmen", "Hanse privileges", "bonus", "+1 gold for each market, bank or harbor and 1 more trade route"],
 ["Vilnius", "Tolerant city", "+2 culture and +2 science each turn", {"culture": 2, "lore": 2}, "Horsemen", "Statute of the realm", "bonus", "+1 science and +1 happiness for each faith followed here"],
 ["Monaco", "Casino city", "+4 gold and +1 culture each turn", {"gold": 4, "culture": 1}, "Galley", "House odds", "bonus", "+2 gold and +2 tourism in every coastal settlement"],
 ["Santiago", "Vineyard city", "+3 food each turn in your capital and +2 culture", {"food": 3, "culture": 2}, "Horsemen", "Valley vines", "bonus", "+1 gold and +1 happiness for each plantation"],
 ["Benin City", "Bronze city", "+3 culture each turn and +2 industry in your capital", {"culture": 3, "industry": 2}, "Spearmen", "Brass casters", "bonus", "+20% influence for each great work here"],
 ["Yerevan", "Stone city", "+3 industry each turn in your capital and +1 culture", {"industry": 3, "culture": 1}, "Horsemen", "Cross-stones", "bonus", "+20% influence for each quarry, and quarries give 1 more industry"],
 ["Apia", "Lagoon village", "+3 food each turn in your capital and +2 culture", {"food": 3, "culture": 2}, "Galley", "Sacred lagoon", "bonus", "+1 food for each shallow sea tile"]]
const RAPA = 8
## [name, temper, what it means, chance of a raid each turn, relations needed for peace, mercenary, price factor]
const CLANS = [
 ["Wolf clan", "Raiders", "They strike whoever looks weakest and respect only gold or force", 0.16, 12, "Spearmen", 1.0],
 ["Iron clan", "Sellswords", "They seldom raid. Their riders belong to whoever pays", 0.05, -10, "Horsemen", 0.7],
 ["Sea wolves", "Reavers", "They fall on coasts and river towns", 0.15, 15, "Longship", 1.0],
 ["Horse lords", "Wanderers", "They move camp often, raid deep, and honor a gift for a long time", 0.12, 5, "Horsemen", 0.9],
 ["Stone kin", "Keepers", "They leave others alone until someone settles too near", 0.03, -25, "Archers", 1.2],
 ["Ash people", "Zealots", "They hate cities, and the larger the city the more they hate it", 0.18, 30, "Spearmen", 1.4],
 ["Vine people", "Ambushers", "They strike from the leaves, hurt a garrison badly and lose few of their own", 0.13, 15, "Spearmen", 1.0],
 ["Mire folk", "Poisoners", "Where they raid a town, sickness follows", 0.1, 20, "Archers", 1.1],
 ["Frost kin", "Survivors", "They raid for food, and mostly in winter", 0.12, 8, "Archers", 0.9],
 ["River rats", "Smugglers", "They rob merchants on the road and leave towns alone. Their help is cheap", 0.14, 5, "Longship", 0.5],
 ["Lion clan", "Hunters", "They hunt troops that travel alone and leave towns alone", 0.14, 10, "Spearmen", 1.0],
 ["Fog islanders", "Wreckers", "They lure ships onto the rocks and leave towns alone", 0.15, 15, "Longship", 1.0],
 ["Reef pirates", "Pirates", "They board ships for gold, burn fishing boats and leave towns alone", 0.16, 20, "Longship", 0.9],
 ["Dune riders", "Plunderers", "They ride in for gold, take twice what others do, and burn nothing", 0.14, 12, "Horsemen", 1.1]]

## City states and clans of the later ages live at a star and not on a tile. They keep every rule of the others: a post of
## theirs has a `star`, and its `at` is -1. Row for row the same as STATES and CLANS.
const DOCKS = "Your craft mend at its docks"
const STARS = [
 ["Threeways", "Toll harbor", "+9 gold each turn", {"gold": 9}, "Star cruiser", "Dock rights", "bonus", DOCKS],
 ["Lantern Rock", "Scholar harbor", "+9 science each turn", {"lore": 9}, "Star cruiser", "Dock rights", "bonus", DOCKS],
 ["Oss Anchorage", "Shipwright harbor", "+1 component each turn", {"Components": 1}, "Star cruiser", "Dock rights", "bonus", DOCKS],
 ["Quiet Harbor", "Pilgrim harbor", "+6 culture each turn", {"culture": 6}, "Star cruiser", "Dock rights", "bonus", DOCKS],
 ["Mirrormoor", "Garden harbor", "+8 food each turn in your capital", {"food": 8}, "Star cruiser", "Dock rights", "bonus", DOCKS],
 ["Tollgate", "Miner harbor", "+1 antimatter each turn", {"Antimatter": 1}, "Star cruiser", "Dock rights", "bonus", DOCKS],
 ["Saint Ember", "Soldier harbor", "A warship sworn to you arrives every 18 turns", {"troops": 18}, "Star cruiser", "Dock rights", "bonus", DOCKS]]
const STAR_CLANS = [
 ["Red Wake", "Raiders", "They strike whoever looks weakest and respect only gold or force", 0.0, 12, "Void raider", 1.0],
 ["Hollow Fleet", "Reavers", "They fall on the lanes between the worlds of one star", 0.0, 15, "Orbital interceptor", 1.0],
 ["Rust Kings", "Sellswords", "They seldom raid. Their ships belong to whoever pays", 0.0, -10, "Star corsair", 0.7],
 ["Night Tithe", "Wanderers", "They raid deep, and honor a gift for a long time", 0.0, 5, "Void raider", 0.9],
 ["Bone Sails", "Keepers", "They leave others alone until someone settles too near", 0.0, -25, "Void raider", 1.2],
 ["Grinning Sun", "Zealots", "They hate settled worlds, and the larger the world the more they hate it", 0.0, 30, "Void raider", 1.4]]

## The land each small power looks for, in the words and weights of the peoples' START_BIASES. The peoples choose first, and a
## small power with no such land left to it takes the next best it can find.
const LANDS = {
 "Nassau": ["Warm islands", {"coast": 4.0, "sea": 1.0, "warm": 2.0}],
 "Zanzibar": ["Warm islands", {"coast": 4.0, "sea": 1.0, "warm": 2.0}],
 "Nan Madol": ["Warm islands", {"coast": 4.0, "sea": 1.0, "warm": 2.0}],
 "Apia": ["Warm islands", {"coast": 4.0, "sea": 1.0, "warm": 2.0}],
 "Singapore": ["Warm islands", {"coast": 4.0, "sea": 1.0, "warm": 2.0}],
 "Havana": ["Warm islands", {"coast": 4.0, "sea": 1.0, "warm": 2.0}],
 "Rapa Nui": ["Lonely ocean coasts", {"coast": 4.0, "sea": 1.4}],
 "Algiers": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Tyre": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Byblos": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Beirut": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Ragusa": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Valletta": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Monaco": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Argos": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Durban": ["Mild coasts and hills", {"coast": 4.0, "Hills": 1.2}],
 "Doha": ["Coasts at the desert's edge", {"coast": 3.6, "Desert": 1.8, "warm": 1.0}],
 "Muscat": ["Coasts at the desert's edge", {"coast": 3.6, "Desert": 1.8, "warm": 1.0}],
 "Mogadishu": ["Coasts at the desert's edge", {"coast": 3.6, "Desert": 1.8, "warm": 1.0}],
 "Petra": ["Desert and dry hills", {"Desert": 2.4, "Hills": 1.2}],
 "Palmyra": ["Desert and dry hills", {"Desert": 2.4, "Hills": 1.2}],
 "Timbuktu": ["River at the desert's edge", {"river": 3.4, "Desert": 1.4, "Savannah": 1.0}],
 "Kish": ["River at the desert's edge", {"river": 3.4, "Desert": 1.4, "Savannah": 1.0}],
 "Caral": ["River at the desert's edge", {"river": 3.4, "Desert": 1.4, "Savannah": 1.0}],
 "Bukhara": ["Dry steppe and oases", {"Steppe": 2.0, "Desert": 1.0, "river": 1.6}],
 "Hattusa": ["Dry highlands", {"Hills": 2.2, "Mountains": 1.0, "Steppe": 1.0, "Grassland": 0.5}],
 "Maragheh": ["Dry highlands", {"Hills": 2.2, "Mountains": 1.0, "Steppe": 1.0, "Grassland": 0.5}],
 "Yerevan": ["Dry highlands", {"Hills": 2.2, "Mountains": 1.0, "Steppe": 1.0, "Grassland": 0.5}],
 "Lhasa": ["High mountain valleys", {"Mountains": 2.4, "Hills": 1.6}],
 "Kathmandu": ["High mountain valleys", {"Mountains": 2.4, "Hills": 1.6}],
 "La Paz": ["High mountain valleys", {"Mountains": 2.4, "Hills": 1.6}],
 "Tiwanaku": ["High mountain valleys", {"Mountains": 2.4, "Hills": 1.6}],
 "Geneva": ["Mountains and lakes", {"Lake": 2.6, "Mountains": 1.8, "cool": 0.8}],
 "Santiago": ["Valleys under the mountains", {"Mountains": 1.8, "river": 2.0}],
 "Dodona": ["Wooded hills", {"Forest": 2.0, "Hills": 1.6}],
 "Vilnius": ["Wooded hills", {"Forest": 2.0, "Hills": 1.6}],
 "Great Zimbabwe": ["Savannah and high stone", {"Savannah": 2.4, "Hills": 1.6}],
 "Benin City": ["Rainforest", {"Jungle": 2.6, "warm": 1.4, "river": 1.0}],
 "Kuala Lumpur": ["Rainforest", {"Jungle": 2.6, "warm": 1.4, "river": 1.0}],
 "Panama": ["Rainforest by the sea", {"Jungle": 1.8, "coast": 3.6, "warm": 1.4}],
 "Malacca": ["Rainforest by the sea", {"Jungle": 1.8, "coast": 3.6, "warm": 1.4}],
 "Hong Kong": ["Rainforest by the sea", {"Jungle": 1.8, "coast": 3.6, "warm": 1.4}],
 "Venice": ["Lagoons and wet coasts", {"coast": 3.6, "Wetland": 2.6}],
 "Cahokia": ["Great river plains", {"river": 3.6, "Grassland": 1.0}],
 "Armagh": ["Green hills", {"Grassland": 2.0, "Hills": 1.0, "cool": 1.0}],
 "Novgorod": ["Cold forests and rivers", {"cool": 2.4, "Taiga": 1.6, "Forest": 1.0, "river": 1.6}],
 "Riga": ["Cold coasts and forest", {"coast": 3.6, "cool": 2.0, "Forest": 1.2}],
 "Reykjavik": ["Cold ocean coasts", {"coast": 4.0, "sea": 0.8, "cool": 3.0}],
 "Wolf clan": ["Deep woods", {"Forest": 2.4, "Taiga": 1.6}],
 "Iron clan": ["Hills with ore", {"Hills": 2.0, "ore": 1.6}],
 "Sea wolves": ["Cold islands and coasts", {"isle": 2.5, "coast": 3.0, "cool": 4.0}],
 "Horse lords": ["Open plains and steppe", {"Grassland": 1.8, "Steppe": 2.4, "game": 1.2}],
 "Stone kin": ["Mountain country", {"Mountains": 2.4, "Hills": 1.6}],
 "Ash people": ["Volcanoes", {"Volcano": 6.0, "Mountains": 0.8}],
 "Vine people": ["Jungle", {"Jungle": 3.0, "warm": 1.0}],
 "Mire folk": ["Wetlands", {"Wetland": 5.0}],
 "Frost kin": ["Tundra and ice", {"Tundra": 3.0, "cool": 2.0, "Taiga": 0.6}],
 "River rats": ["Rivers and lakes", {"bank": 2.5, "river": 1.0, "Lake": 2.0}],
 "Lion clan": ["Savannah", {"Savannah": 2.8, "game": 0.8}],
 "Fog islanders": ["Temperate islands", {"isle": 4.0, "coast": 3.0, "mild": 4.0}],
 "Reef pirates": ["Tropical islands", {"isle": 4.0, "coast": 3.0, "warm": 4.0}],
 "Dune riders": ["Desert", {"Desert": 2.8, "warm": 0.6}]}
static func lands(names): return names.map(func(k): return LANDS[k][1] if LANDS.has(k) else {})
## Who stands at each start after the peoples', in the order of `setup`.
static func roll(seed_, minors, n, pool = []):
 return draw(seed_, pool).slice(0, mini(minors, STATES.size())).map(func(j): return STATES[j][0]) + gang(seed_).slice(0, clan_count(n)).map(func(j): return CLANS[j][0])

## The order in which the city states are drawn for a world. Rapa Nui is always among them. A pool names the only ones allowed.
static func draw(seed_, pool = []):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([seed_, "states"])
 var bag = range(STATES.size())
 for j in range(bag.size() - 1, 0, -1):
  var other = rng.randi() % (j + 1)
  var keep = bag[j]
  bag[j] = bag[other]
  bag[other] = keep
 bag.erase(RAPA)
 bag.push_front(RAPA)
 return bag.filter(func(j): return j in pool) if pool else bag

## The order in which the clans are drawn, so that every world meets others.
static func gang(seed_):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([seed_, "clans"])
 var bag = range(CLANS.size())
 for j in range(bag.size() - 1, 0, -1):
  var other = rng.randi() % (j + 1)
  var keep = bag[j]
  bag[j] = bag[other]
  bag[other] = keep
 return bag

static func clan_count(n): return clampi(int(n / 900.0) + 1, 1, CLANS.size())

## Where every people and every free city begins on the real Earth: on its right spot, or on another it truly held when that
## one is taken. Whoever finds none of them free is not in this world. The first seats, the human ones among them, choose
## first, then the other peoples, then the cities in the order of the seed.
static func berths(sim, seed_, civs, map, minors, humans = 1, timed = false, pool = []):
 var n = 10 * map.freq * map.freq + 2 if map.has("freq") else 10 * int(pow(4, map.get("depth", 4))) + 2
 var cell = sqrt(TAU * 2.0 / n) * 1.07
 var at = func(h): return Vector3(cos(deg_to_rad(h[0])) * sin(deg_to_rad(h[1])), sin(deg_to_rad(h[0])), cos(deg_to_rad(h[0])) * cos(deg_to_rad(h[1])))
 var Earth = load("res://src/earth.gd")
 var taken = []
 var berth = func(tries, gap):
  for h in tries:
   var v = at.call(h)
   if taken.all(func(x): return x.angle_to(v) >= cell * gap):
    taken.append(v)
    return h
  return null
 var out = {"civs": civs.duplicate(), "homes": [], "waiting": [], "waits": [], "order": [], "names": [], "lost": [], "moved": [], "clash": {}}
 # History settles who comes first: the oldest people takes its ground before any other, whatever its seat. Where everybody
 # begins on the first turn, the players choose before the rest.
 var line = range(civs.size())
 var born = func(i): return sim.ERA.get(sim.RULERS[civs[i]][6], -3000)
 line.sort_custom(func(a, b):
  if not timed and (a < humans) != (b < humans): return a < humans
  return born.call(a) < born.call(b) if born.call(a) != born.call(b) else a < b)
 var spots = {}
 for i in line:
  var k = civs[i]
  # Rulers of one people follow each other on the same ground, so together they need it only once.
  var kin = spots.keys().filter(func(o): return sim.RULERS[o][0] == sim.RULERS[k][0]) if timed else []
  if kin:
   spots[k] = spots[kin[0]]
   if kin[0] in out.waiting: out.waiting.append(k)
   out.waits.append(i)
   continue
  var places = [sim.HOMELANDS[k]] + Earth.SECOND.get(sim.RULERS[k][6], [])
  if timed: for o in civs: if o != k and sim.RULERS[o][0] == sim.RULERS[k][0]: places += [sim.HOMELANDS[o]] + Earth.SECOND.get(sim.RULERS[o][6], [])
  var spot = berth.call(places, 2.5 if n < 2000 else 3.3)
  # Better near a neighbor than not there at all.
  if spot == null and n >= 2000: spot = berth.call(places, 2.5)
  # With every place taken a player begins on the nearest open country. Anyone else waits in the wings: for free ground, or for
  # a city in its old lands that has had enough of its rulers. See `Simulation.awaken`.
  if spot == null and i >= humans:
   out.waiting.append(k)
   out.waits.append(i)
  elif spot != null and spot != sim.HOMELANDS[k]: out.moved.append(k)
  spots[k] = spot if spot != null else sim.HOMELANDS[k]
 for k in civs: out.homes.append(spots[k])
 for j in draw(seed_, pool):
  var name = STATES[j][0]
  if out.names.size() < minors:
   var spot = berth.call([Earth.STATE_HOMES[name]] + Earth.STATE_SECOND.get(name, []), 2.4 if n < 2000 else 3.0)
   if spot != null:
    out.order.append(j)
    out.names.append(name)
    out.homes.append(spot)
    if spot != Earth.STATE_HOMES[name]: out.clash[j] = "moved"
    continue
   out.clash[j] = "gone"
  out.lost.append(j)
 # How those would fare that the draw left out.
 for j in STATES.size():
  if j in out.order or out.clash.has(j): continue
  var fits = ([Earth.STATE_HOMES[STATES[j][0]]] + Earth.STATE_SECOND.get(STATES[j][0], [])).map(func(h): return taken.all(func(x): return x.angle_to(at.call(h)) >= cell * (2.4 if n < 2000 else 3.0)))
  if not fits[0]: out.clash[j] = "moved" if true in fits else "gone"
 out.minors = out.names.size()
 out.order += out.lost
 var clans = gang(seed_)
 for j in clan_count(n):
  out.names.append(CLANS[clans[j]][0])
  out.homes.append(Earth.STATE_HOMES[CLANS[clans[j]][0]])
 return out

## The usual number of city states for so many peoples: two for each.
static func share(peoples): return mini(2 * peoples, STATES.size())

## The year each city state was founded, for campaigns in which every people enters history when it truly did.
const FOUNDED = {"Tyre": -2750, "Byblos": -5000, "Palmyra": -2000, "Argos": -3000, "Dodona": -1400, "Bukhara": -500, "Kish": -3100, "Great Zimbabwe": 1000, "Rapa Nui": 1100, "Nan Madol": 1180, "Ragusa": 614, "Kathmandu": 723, "Hattusa": -2500, "Caral": -2600, "Cahokia": 1050, "Armagh": 445, "Beirut": -1400, "Doha": 1825, "Durban": 1824, "Havana": 1519, "Kuala Lumpur": 1857, "La Paz": 1548, "Nassau": 1670, "Algiers": 944,
"Valletta": 1566, "Geneva": -121, "Singapore": 1299, "Zanzibar": 1107, "Maragheh": 640, "Petra": -312, "Venice": 421, "Hong Kong": 1842, "Lhasa": 637, "Timbuktu": 1100, "Mogadishu": 900, "Novgorod": 859, "Riga": 1201, "Panama": 1519, "Vilnius": 1323, "Tiwanaku": 110, "Muscat": 100, "Reykjavik": 874, "Malacca": 1402, "Monaco": 1215, "Santiago": 1541, "Benin City": 1180, "Yerevan": -782, "Apia": 850}
## A city state whose time has not come holds its place in the list, like one that has fallen, and stands nowhere on the map.
static func sleep(post, due):
 post.due = due
 post.fallen = true
 post.seat_at = post.at
 post.at = -1

static func wake(sim, post):
 # Its own ground, or another seat it truly had.
 var spots = [post.seat_at] + sim.Planet.Earth.STATE_SECOND.get(STATES[post.get("trait", 0)][0], []).map(func(h): return sim.world.home_tile(h)).filter(func(i): return i >= 0)
 for i in spots:
  var t = sim.world.tiles[i]
  if t.water or t.owner >= 0 or t.get("navigable", false) or sim.world.hallowed(i) or t.kind in ["Mountains", "Volcano"] or sim.crowded(i) or sim.unit_at(i) or sim.beast_at(i): continue
  post.at = i
  break
 # With none of them free, its founders wait until one is.
 if post.at < 0:
  post.due = sim.turn + (1 if post.has("comes") else 10)
  return
 for k in ["due", "fallen", "seat_at"]: post.erase(k)
 post.hp = 100
 seat(sim, post)
 sim.claim_land()
 for f in sim.players: if not f.has("dormant"): sim.log_event(f.id, "A new city state has entered history: %s" % post.label, post.at if f.seen.has(post.at) else -1)

static func setup(sim, minors):
 var n = sim.players.size()
 var states = mini(minors, sim.options.pool.size() if sim.options.get("pool", []) else STATES.size())
 var bag = sim.options.map.bag.order if sim.options.map.has("bag") else draw(sim.world.world_seed, sim.options.get("pool", []))
 var clans = gang(sim.world.world_seed)
 for j in states + clan_count(sim.world.tiles.size()):
  if n + j >= sim.world.starts.size(): break
  var state = j < states
  var row = STATES[bag[j]] if state else CLANS[clans[j - states]]
  sim.posts.append({"at": sim.world.starts[n + j], "type": "Envoy" if state else "Warden", "label": row[0], "id": n + j, "trait": bag[j] if state else clans[j - states], "overlord": -1, "hp": 100, "truce": {}, "hired": -99, "target": -1})

## A free city is a town that broke away from its rulers.
## Turns of peace that tribute buys, and how often it is taken in bad faith.
const TRUCE = 10
const TREACHERY = 0.35
const FREE = ["Free city", "Free city", "It broke away from its rulers and joins whichever people's influence wins it over", 0.0, "Spearmen", "", 1.0]
static func guise(post): return "Envoy" if post.type == "Free" else post.type
static func row(post):
 if post.type == "Free": return FREE
 var list = (STARS if post.has("star") else STATES) if post.type == "Envoy" else (STAR_CLANS if post.has("star") else CLANS)
 return list[clampi(post.get("trait", 0), 0, list.size() - 1)]

## A post that has been conquered keeps its place in the list so that every id still points where it did.
## Whether a people has found this small power: it has seen the tile, or surveyed the star.
static func found(sim, f, post): return sim.Starfolk.known(sim, f, post.name) if post.has("star") else f.seen.has(post.at)
static func live(sim): return sim.posts.filter(func(q): return not q.get("fallen", false))

static func unique(post): return row(post)[5] if post.type == "Envoy" else ""
static func unique_kind(post): return row(post)[6]

## The city state that teaches this unit, structure, infrastructure or bonus, or -1.
static var teachers = {}
static func teacher(k):
 if teachers.is_empty():
  for j in STATES.size(): if not teachers.has(STATES[j][5]): teachers[STATES[j][5]] = j
 return teachers.get(k, -1)

## Only the suzerain of a living city state has its gift. Whoever conquers it gets the walls and nothing else.
static func granted(sim, f, k):
 for q in sim.posts: if q.type == "Envoy" and q.get("overlord", -1) == f.id and not q.get("fallen", false) and row(q)[5] == k: return true
 return false

static func calling(post): return row(post)[1]
static func about(post): return row(post)[2]

## How a people stands with a small power: 0 none, 1 friend (half the bonus, but no gold), 2 patron (all of it).
static func standing(sim, f, post):
 if post.type != "Envoy" or post.get("fallen", false) or post.id in f.war: return 0
 if post.get("overlord", -1) == f.id: return 2
 return 1 if f.opinion[post.id] >= 20 and post.get("overlord", -1) < 0 else 0

static func price(sim, f, post):
 var r = row(post)
 var factor = 1.0 if post.type == "Envoy" else r[6]
 return maxi(8, roundi((10 + 7 * f.age) * factor * (1.0 - clampf(f.opinion[post.id], 0.0, 60.0) * 0.006)))

## The best soldier the small power can field in this age.
static func soldier(sim, f, post):
 var r = row(post)
 if post.has("star"): return r[4] if post.type == "Envoy" else r[5]
 if post.type == "Warden": return sim.Instead.of_camp(post.get("trait", 0))
 if post.has("tech"):  # they send the best they have themselves
  var own = "Stone warrior"
  for k in sim.UNITS:
   var u = sim.UNITS[k]
   if u[7] == "Land" and sim.Instead.common(sim, k) and u[2] > sim.UNITS[own][2] and knows(sim, post, u[0]): own = k
  return own
 if f.age < 5: return r[4]
 var best = "Spearmen"
 for k in sim.UNITS:
  var u = sim.UNITS[k]
  if u[7] == "Land" and sim.Instead.common(sim, k) and u[2] > sim.UNITS[best][2] and sim.has(u[0], f): best = k
 return best

## A camp's own company under your banner. Ships need water beside a town, or they march as ambushers.
static func lend(sim, f, kind, at):
 if sim.UNITS[kind][7] == "Sea" and not sim.world.waterway(at):
  var ports = sim.towns(f.id).filter(func(c): return sim.shore(c) >= 0)
  if ports: at = sim.shore(ports[0])
  else: kind = "Ambushers"
 return sim.spawn(f.id, kind, sim.Siege.berth(sim, f.id, kind, at))

## What can be asked of a small power now: [name, note, reason it is refused or ""].
static func choices(sim, f, post):
 var id = post.id
 var gold = f.stock.Gold
 var out = []
 var cost = price(sim, f, post)
 var why = ""
 if not sim.has("Currency", f): why = "Needs Currency"
 elif gold < cost: why = "Needs %d gold" % cost
 elif sim.turn - post.get("hired", -99) < 8: why = "All out on hire"
 elif post.type == "Envoy" and f.opinion[id] < 5: why = "Needs 5 relations"
 out.append(["Hire mercenaries", "%d gold   ·   %s" % [cost, soldier(sim, f, post)], why])
 if post.type == "Free":
  why = "Needs Currency" if not sim.has("Currency", f) else ("Needs %d gold" % court_price(f) if gold < court_price(f) else sim.gift_bar(post.id, f) if sim.gift_bar(post.id, f) else ("They remember your rule" if post.from == id_of(f) and sim.turn - post.since < 12 else ""))
  out.append(["Win hearts", "%d gold   ·   your influence here grows" % court_price(f), why])
 elif post.has("rebel"): out.clear()
 elif post.type == "Envoy":
  why = ""
  var ours = post.get("overlord", -1) == f.id
  if ours and not post.has("star"): out.append([JOIN, "%d of %d turns under you   ·   It becomes a city of yours, with its troops. Its own gift is lost" % [mini(JOINS, served(sim, post)), JOINS], join_bar(sim, f, post)])
  if ours: why = "You are their suzerain"
  elif f.opinion[id] < bar(sim, f): why = "Needs %d relations" % bar(sim, f)
  elif gold < 40: why = "Needs 40 gold"
  elif post.get("overlord", -1) >= 0 and sim.players[post.overlord].opinion[id] >= f.opinion[id]: why = sim.label(post.overlord) + " is their suzerain"
  if out[-1][0] != JOIN: out.append(["Become suzerain", "40 gold   ·   Ally, sight and " + unique(post), why])
 else:
  var truce = post.truce.get(f.id, -1) - sim.turn
  var coin = sim.has("Currency", f)
  var goods = sim.Hordes.goods(f)
  out.append(["Pay tribute", "%s   ·   10 turns of truce, if they keep their word" % ("%d gold" % (6 + 3 * f.age) if coin else sim.Hordes.due(f, goods)), "Peace for %d turns" % truce if truce > 0 else (("" if goods else "You have no good to spare") if not coin else ("Needs %d gold" % (6 + 3 * f.age) if gold < 6 + 3 * f.age else ""))])
  var foe = rival(sim, f, post)
  out.append(["Incite raid", "%d gold   ·   against %s" % [cost + 5, sim.label(foe) if foe >= 0 else "nobody near"], "No rival within reach" if foe < 0 else ("Needs Currency" if not sim.has("Currency", f) else ("Needs %d gold" % (cost + 5) if gold < cost + 5 else ""))])
  out.append(["Settle the clan", "50 relations   ·   they found a city state", "" if f.opinion[id] >= 50 else "Needs 50 relations"])
 return out

## Relations a city state asks for before it swears.
static func bar(sim, f): return 20 if sim.Creeds.has(sim, f, "satraps") else (25 if Gifts.can(sim, f, "sworn") else 45)
static func id_of(f): return f.id
static func court_price(f): return 25 + 10 * f.age

static func rival(sim, f, post):
 if post.has("star"): return sim.Starfolk.quarry(sim, f)
 var best = -1
 var near = 14.0
 for c in sim.cities:
  if c.owner == f.id or c.owner in f.allies: continue
  var d = sim.world.near(c.at, post.at) - (4.0 if c.owner in f.war else 0.0)
  if d < near:
   near = d
   best = c.owner
 return best

static func act(sim, f, post, k):
 for c in choices(sim, f, post): if c[0] == k and c[2]: return c[2]
 var cost = price(sim, f, post)
 match k:
  "Win hearts":
   f.stock.Gold -= court_price(f)
   sim.gifted(f, post.id)
   post.gift[f.id] = minf(3.0, post.gift.get(f.id, 0.0) + 0.9)
   f.opinion[post.id] += 6
   sim.log_event(f.id, "Your gifts were shared out in the squares of %s" % post.label)
  "Hire mercenaries":
   f.stock.Gold -= cost
   if post.has("star"):
    sim.Starfolk.enlist(sim, f, post)
    post.hired = sim.turn
    f.opinion[post.id] += 3
    return ""
   var at = sim.towns(f.id)[0].at if sim.towns(f.id) else sim.p.home
   var kind = soldier(sim, f, post)
   if sim.UNITS[kind][7] == "Sea" and not sim.world.waterway(at):
    var wet = sim.world.tiles[at].adj.filter(func(a): return sim.world.waterway(a) and sim.unit_at(a) == null)
    if wet: at = wet[0]
    else: kind = "Spearmen"
   var u = lend(sim, f, kind, at)
   u.xp = 2
   u.mercenary = post.label
   post.hired = sim.turn
   f.opinion[post.id] += 3
   sim.log_event(f.id, "%s from %s march under your banner" % [kind, post.label])
  JOIN: return join(sim, f, post)
  "Become suzerain":
   f.stock.Gold -= 40
   swear(sim, f, post)
  "Pay tribute":
   if sim.has("Currency", f): f.stock.Gold -= 6 + 3 * f.age
   else: sim.Hordes.hand_over(sim, f)
   post.truce[f.id] = sim.turn + TRUCE
   # Some take the tribute with their fingers crossed. Nothing shows it beforehand.
   var rng = RandomNumberGenerator.new()
   rng.seed = hash([sim.world.world_seed, sim.turn, post.id, f.id, "tribute"])
   if not post.has("scheme"): post.scheme = {}
   post.scheme.erase(f.id)
   if rng.randf() < TREACHERY: post.scheme[f.id] = sim.turn + rng.randi_range(3, 8)
   f.opinion[post.id] += 6
  "Incite raid":
   post.target = rival(sim, f, post)
   f.stock.Gold -= cost + 5
   if post.has("star"):
    sim.Starfolk.row(sim, post.name).prey = post.target
    sim.log_event(f.id, "The %s set out against %s" % [post.label, sim.label(post.target)])
    return ""
   raid(sim, post, true)
  "Settle the clan": settle(sim, f, post)
 return ""

## A clan won over by friendship lays down its spears and becomes a city state.
static func settle(sim, f, post):
 if post.has("star"):
  sim.Starfolk.settle(sim, post)
  post.type = "Envoy"
  post.overlord = -1
  f.war.erase(post.id)
  swear(sim, f, post)
  return
 var used = sim.posts.filter(func(q): return q.type == "Envoy").map(func(q): return q.get("trait", 0))
 var open = range(STATES.size()).filter(func(j): return j not in used)
 var old = post.label
 post.type = "Envoy"
 post.trait = open[0] if open else 3
 post.label = STATES[post.trait][0] if open else old + " hall"
 post.overlord = f.id
 post.sworn = sim.turn
 f.war.erase(post.id)
 sim.log_event(f.id, "The %s have built a city, %s, under your protection" % [old, post.label])

## A suzerain is an ally: they share sight, stand together in war, and the city state's own gift opens.
static func swear(sim, f, post):
 var old = post.get("overlord", -1)
 if old >= 0:
  release(sim, post)
  sim.log_event(old, "%s now looks to %s as suzerain" % [post.label, sim.label(f.id)])
 post.overlord = f.id
 post.sworn = sim.turn
 if post.id not in f.allies: f.allies.append(post.id)
 sim.log_event(f.id, "You are suzerain of %s   ·   %s: %s   ·   %s" % [post.label, unique(post), row(post)[7], row(post)[2] if post.has("star") else Gifts.words("STATES", STATES[post.trait][0])])
 Gifts.forget()
 Gifts.event(sim, f, "vassal")

static func release(sim, post):
 var old = post.get("overlord", -1)
 if old >= 0: sim.players[old].allies.erase(post.id)
 post.overlord = -1
 post.erase("sworn")

## A city state that has long lived under its suzerain can become a city of the empire.
const JOIN = "Join the empire"
const JOINS = 20
static func served(sim, post): return maxi(0, sim.turn - int(post.get("sworn", sim.turn)))
static func join_bar(sim, f, post):
 if post.get("overlord", -1) != f.id: return "Only its suzerain can ask"
 if served(sim, post) < JOINS: return "In %d turns   ·   %d of %d served" % [JOINS - served(sim, post), served(sim, post), JOINS]
 return "" if f.opinion[post.id] >= 30 else "Needs 30 relations"

static func join(sim, f, post):
 var why = join_bar(sim, f, post)
 if why: return why
 var kind = soldier(sim, f, post)
 var c = hand_over(sim, f, post, 1.0)
 c.hp = 100
 c.loyalty = 80.0
 c.culture[f.id] = maxi(1, int(c.pop / 2.0))
 c.erase("armor")
 for n in 2: sim.spawn(f.id, kind, sim.Siege.berth(sim, f.id, kind, c.at))
 for other in sim.players: sim.log_event(other.id, "%s became part of %s" % [c.name, sim.label(f.id)] if other.id != f.id else "%s is a city of your empire now   ·   its troops serve you, its gift %s is lost" % [c.name, unique(post)], c.at)
 sim.claim_land()
 sim.see_town(f, c)
 sim.refresh_vision(f)
 return ""

## Their walls and spears, which grow with the age of the attacker.
static func guard(f, post): return 80.0 + 0.4 * post.hp if post.has("star") else (16.0 + 7.0 * int(post.get("age", f.age)) if post.type in ["Envoy", "Free"] else 10.0 + 4.0 * f.age) + 0.1 * post.hp

## A blow against a small power: [damage dealt, damage taken].
static func brunt(sim, u, post):
 var might = maxf(1.0, sim.power(u) * sim.Warfare.footing(sim, u) * u.hp / 100.0 * u.get("hit", 1.0) * (1.6 if sim.UNITS[u.kind][7] == "Siege" else 1.0))
 var wall = guard(sim.players[u.owner], post)
 var close = sim.world.near(u.at, post.at) < 1.5 and sim.Warfare.exposed(sim, u)
 return [clampi(roundi((34.0 if post.type == "Envoy" else 46.0) * might / wall), 6, 100), sim.wound(u, clampi(roundi(30.0 * wall / might), 5, 55)) if close else 0]

## Troops, ships, guns and aircraft strike a city state or a camp. Only troops at the gates can take it.
static func assault(sim, u, post):
 var f = sim.players[u.owner]
 var due_ = brunt(sim, u, post)
 var close = sim.world.near(u.at, post.at) < 1.5 and sim.UNITS[u.kind][7] not in ["Air", "Missile"]
 u.mp = 0
 u.xp += 2
 u.hp -= due_[1]
 var hurt = due_[0]
 # Its walls take their share first, like those of any city.
 var c = seat(sim, post)
 if c:
  var split = sim.Siege.batter(sim, c, hurt, u.kind)
  c.armor = maxi(0, sim.armor_of(c) - split[0])
  post.hp -= split[1]
  c.hp = maxi(1, post.hp)
 else: post.hp -= hurt
 sim.log_event(f.id, "%s dealt %d damage to %s" % [sim.unit_name(u), hurt, post.label])
 if post.hp <= 0 and not (close and (sim.storms(u.kind) or post.type == "Warden")):
  post.hp = 1
  sim.log_event(f.id, "%s has no defences left. Send in melee troops to take it" % post.label)
 if post.hp <= 0:
  f.victories += 1
  if post.type == "Warden": disperse(sim, f, post)
  else:
   var gate = post.at
   conquer(sim, f, post)
   # Whoever took it walks in.
   if u.hp > 0 and close: sim.enter(u, gate)
 if sim.UNITS[u.kind][7] == "Missile": sim.units.erase(u)
 sim.bury()
 return ""

# ---- a city state is a people of one city
## Its own town: residents, land, buildings and walls that grow with the world's age as anyone's would.
const RAISED = [["Granary", 2], ["Monument", 2], ["Barracks", 4], ["City walls", 4], ["Market", 4], ["Library", 4], ["Temple", 4], ["Workshop", 5], ["Garden", 5], ["Bathhouse", 5], ["Aqueduct", 5], ["Bank", 8], ["School", 8], ["University", 8], ["Hospital", 9], ["Factory", 10], ["Research lab", 11]]
## The age a free city lives in: that of the peoples round it, unless its scenario says what it had reached.
static func era(sim, post):
 var now = sim.Hordes.times(sim)
 return clampi(int(post.age) + maxi(0, now - int(post.get("since", now))), 0, sim.AGES.size() - 1) if post.has("age") else now
static func knows(sim, post, k):
 return k == "" or k in post.tech or not k in post.lacks and sim.lore.nodes.has(k) and sim.lore.nodes[k].age < era(sim, post)

static func seat(sim, post):
 if post.type != "Envoy" or post.has("star") or post.at < 0 or post.get("fallen", false): return null
 if not post.has("city"):
  var age = era(sim, post)
  var n = 2 + age * 2
  post.city = {"at": post.at, "owner": post.id, "name": post.label, "pop": n, "people": float(n), "census": n, "food": 2, "desks": {}, "prod": 0, "job": "", "built": RAISED.filter(func(r): return r[1] < age).map(func(r): return r[0]), "culture": {}, "faith": {}, "works": [], "focus": "Balanced", "hp": 100, "locked": [], "born": sim.turn, "loyalty": 100.0, "urban": []}
  post.city.land = Array(sim.world.patch(post.at, 1))
 return post.city

static func prosper(sim, post):
 var c = seat(sim, post)
 if c == null: return
 var age = era(sim, post)
 var top = 5.0 + 2.4 * age + (4.0 if "Aqueduct" in c.built else 0.0)
 # An oasis never becomes a capital. In a scenario a town grows to the size its weight at that date allows.
 top *= post.get("weight", 1.0)
 # Births and deaths as everywhere. What its land and its age can feed decides how much food there is to spare.
 var Life = sim.Life
 var has = func(k): return int(k in c.built)
 var held = (Life.LEARNING.keys() + Life.CARE.keys() + Life.EASE.keys()).filter(func(k): return sim.lore.nodes[k].age < age)
 var q = {"pop": c.pop, "net": clampf((top - c.people) * 0.5, -2.0 * c.pop, 2.0 * c.pop), "health": clampf(58 + 10 * int(Life.fresh(sim, c)) + 12 * has.call("Aqueduct") + 10 * has.call("Bathhouse") + 15 * has.call("Hospital") - 1.2 * maxi(0, c.pop - 6), 5, 100),
  "water": Life.fresh(sim, c), "happy": 55, "idle": 0, "room": 16 + 6 * has.call("Aqueduct"), "weary": 0.0, "taxes": 0.0, "plague": c.get("plague", 0) > sim.turn, "siege": false}.merged(Life.works(sim, c)).merged(Life.learning(held))
 var v = Life.parts(q).map(Life.total)
 c.births = v[0]
 c.deaths = v[1]
 c.flow = 0.0
 Life.count(c, minf(top, Life.folk(c) + c.pop * (v[0] - v[1]) / 100.0))
 if (sim.turn + post.id) % 9 == 0:
  for r in RAISED:
   if r[1] > age or r[0] in c.built or post.has("tech") and sim.BUILD.has(r[0]) and not knows(sim, post, sim.BUILD[r[0]][0]): continue
   c.built.append(r[0])
   if r[0] == "City walls": c.wall = sim.era_of(age)
   break
 if "City walls" in c.built and sim.turn % 12 == post.id % 12: c.wall = sim.era_of(age)
 # Its people push the border out by the same rules as everyone's, though never as far as an empire's capital.
 if c.land.size() < 26: sim.grow_border(c, sim.border_rate(c) * 0.8)
 c.armor = mini(sim.armor_max(c), sim.armor_of(c) + maxi(5, int(sim.armor_max(c) * 0.1)))
 c.hp = post.hp

## The borders of a settlement have reached this camp. It moves on without a fight.
static func evict(sim, f, post):
 if post.has("rebel"):
  sim.Loyalty.end(sim, post)
  return
 if f:
  f.camps = f.get("camps", 0) + 1
  f.war.erase(post.id)
  sim.honor(f, 3)
  sim.log_event(f.id, "Your borders reached the %s   ·   they pack up and leave, +3 culture" % post.label, post.at)
 wander(sim, post, 14.0)

static func disperse(sim, f, post):
 if post.has("rebel"):
  var home = sim.city_at(post.rebel)
  if home: home.loyalty = minf(100.0, home.get("loyalty", 40.0) + 20.0)
  sim.log_event(f.id, "The %s are scattered" % post.label.to_lower())
  sim.Loyalty.end(sim, post)
  return
 var loot = 12 + 6 * f.age
 if sim.has("Currency", f): f.stock.Gold += loot
 else: sim.gain(f, "Wood", 6)
 sim.honor(f, 6)
 f.camps = f.get("camps", 0) + 1
 Gifts.event(sim, f, "camp")
 sim.log_event(f.id, "The %s camp is broken   ·   +%s, +6 culture" % [post.label, "%d gold" % loot if sim.has("Currency", f) else "6 food"])
 f.war.erase(post.id)
 f.opinion[post.id] = -10
 wander(sim, post, 12.0)
 post.hp = 60
 post.truce[f.id] = sim.turn + 12

## The city joins its conqueror, but what it taught its suzerain is lost to everyone.
static func conquer(sim, f, post):
 if post.type == "Free":
  var taken = post.at
  sim.Loyalty.join(sim, post, f.id, true)
  if sim.city_at(taken) and sim.city_at(taken).owner == f.id: sim.city_at(taken).fell = -1
  f.captures = f.get("captures", 0) + 1
  return
 for other in sim.players:
  if other.id != f.id: sim.remember(other, f.id, 6.0, "%s conquered %s" % [sim.label(f.id), post.label])
  sim.log_event(other.id, "%s conquered %s   ·   its gift, %s, is lost" % [sim.label(f.id), post.label, unique(post)])
 for u in sim.units: if u.has("trade") and u.trade.get("to", -1) == post.at: sim.Trade.cancel(sim, u, "the city fell")
 var c = hand_over(sim, f, post, 0.6)
 # Its new ruler decides whether it is annexed, becomes a puppet or burns.
 c.fell = -1
 f.captures = f.get("captures", 0) + 1
 sim.claim_land()
 sim.see_town(f, c)

## The city itself changes hands: its people or as many as stay, its land and most of what it built. The city state is no more.
static func hand_over(sim, f, post, stay):
 var at = post.at
 release(sim, post)
 post.fallen = true
 post.hp = 0
 for other in sim.players:
  other.war.erase(post.id)
  other.allies.erase(post.id)
  other.routes.erase(post.id)
 var had = post.get("city", {})
 post.at = -1
 var c = {"at": at, "owner": f.id, "name": post.label, "pop": 3, "people": 3.0, "census": 3, "food": 2, "desks": {}, "prod": 0, "job": "", "built": ["City walls"], "culture": {}, "faith": {}, "works": [], "focus": "Balanced", "hp": 50, "locked": [], "born": sim.turn}
 sim.world.tiles[at].improvement = ""
 c.roots = -1
 if had:
  c.pop = maxi(1, int(had.pop * stay))
  c.people = float(c.pop)
  c.census = c.pop
  c.built = had.built.duplicate()
  c.wall = had.get("wall", 1)
  c.armor = 0
  c.land = had.land.duplicate()
  post.erase("city")
 sim.cities.append(c)
 return c

static func wander(sim, post, reach):
 var rng = RandomNumberGenerator.new()
 rng.seed = hash([sim.world.world_seed, sim.turn, post.id])
 var taste = LANDS.get(post.label, ["", {}])[1]
 var best = -INF
 var goal = -1
 for k in 60:
  var i = rng.randi() % sim.world.tiles.size()
  var t = sim.world.tiles[i]
  if t.water or t.owner >= 0 or sim.world.hallowed(i) or t.kind in ["Mountains", "Volcano"] or sim.world.near(i, post.at) > reach or sim.post_at(i) or sim.unit_at(i) or sim.crowded(i, post): continue
  var worth = sim.world.suits(sim.world.start_features(i), taste)
  if worth > best:
   best = worth
   goal = i
 if goal >= 0: post.at = goal

## Whether a clan leaves this people alone for now.
static func spared(sim, post, f):
 if f.id >= sim.humans and (sim.turn + f.id) % maxi(1, 2 * clampi(sim.options.difficulty, 0, 3)) != 0: return true
 return sim.turn - f.get("emptied", -99) < 30 or post.truce.get(f.id, -1) > sim.turn or f.opinion[post.id] >= row(post)[4] or Gifts.can(sim, f, "clans")

## Clans that never go for a town of their own will: they rob merchants, hunt lone troops, or strike ships.
const ROVERS = ["Smugglers", "Hunters", "Wreckers", "Pirates"]
static func prowl(sim, post):
 var kind = row(post)[1]
 var w = sim.world
 var best = null
 var top = 7.5
 for u in sim.units:
  if u.owner >= sim.players.size() or not w.tiles.size() > u.at or u.at < 0: continue
  var d = w.near(u.at, post.at)
  if d >= top or sim.UNITS[u.kind][7] in ["Air", "Missile", "Space"] or spared(sim, post, sim.players[u.owner]): continue
  var afloat = w.tiles[u.at].water
  if kind == "Smugglers" and not u.has("trade") or kind in ["Wreckers", "Pirates"] and not afloat: continue
  if kind == "Hunters" and (afloat or sim.city_at(u.at) or w.tiles[u.at].adj.any(func(a): return sim.unit_at(a) != null and sim.unit_at(a).owner == u.owner)): continue
  top = d
  best = u
 if best:
  var f = sim.players[best.owner]
  var gold = mini(f.stock.Gold, 5 + 4 * f.age) if kind in ["Smugglers", "Pirates"] else 0
  f.stock.Gold -= gold
  var harm = {"Smugglers": 0, "Hunters": 22, "Wreckers": 28, "Pirates": 12}[kind]
  best.hp = maxi(8, best.hp - harm)
  var took = "%d gold taken" % gold if gold else ("%d health lost" % harm if harm else "they found nothing worth taking")
  sim.log_event(f.id, {"Smugglers": "The %s robbed your %s   ·   %s", "Hunters": "The %s hunted your lone %s   ·   %s", "Wreckers": "The %s lured your %s onto the rocks   ·   %s", "Pirates": "The %s boarded your %s   ·   %s"}[kind] % [post.label, sim.unit_name(best).to_lower(), took], best.at)
  return
 if kind != "Pirates": return
 for i in w.rings(post.at, 7):
  var t = w.tiles[i]
  if t.improvement != "Fishing boats" or t.owner < 0 or t.owner >= sim.players.size() or spared(sim, post, sim.players[t.owner]): continue
  sim.Instead.wreck(sim, i)
  sim.log_event(t.owner, "The %s burned your fishing boats" % post.label, i)
  return

static func raid(sim, post, hired = false):
 var r = row(post)
 if r[1] in ROVERS and not hired: return prowl(sim, post)
 var best = null
 var top = -INF
 for c in sim.cities:
  var d = sim.world.near(c.at, post.at)
  if d > (16.0 if hired else 9.0) or (hired and c.owner != post.target): continue
  var f = sim.players[c.owner]
  if not hired:
   if spared(sim, post, f): continue
   if r[1] == "Reavers" and not sim.world.tiles[c.at].adj.any(func(a): return sim.world.waterway(a)): continue
   if r[1] == "Keepers" and d > 4.5: continue
  var score = -d + (c.pop if r[1] == "Zealots" else -0.5 * c.pop) - f.opinion[post.id] * 0.1
  if score > top:
   top = score
   best = c
 if best == null: return
 var f = sim.players[best.owner]
 var guards = sim.troops(best.owner).filter(func(u): return not sim.civilian(u) and sim.UNITS[u.kind][2] > 0 and (u.at == best.at or best.at in sim.world.tiles[u.at].adj))
 if guards or "City walls" in best.built:
  if guards:
   var harm = 22 if r[1] == "Ambushers" else 14
   if guards[0].at == best.at: best.hp = mini(best.hp, maxi(20, best.hp - harm / 2))
   else: guards[0].hp = maxi(12, guards[0].hp - harm)
   guards[0].xp += 1
  post.hp = maxi(20, post.hp - (8 if r[1] == "Ambushers" else 20))
  sim.log_event(best.owner, "Your garrison at %s drove off the %s" % [best.name, post.label])
 else:
  var gold = mini(f.stock.Gold, (5 + 3 * f.age) * (2 if r[1] == "Plunderers" else 1))
  f.stock.Gold -= gold
  if r[1] == "Plunderers":
   sim.log_event(best.owner, "The %s rode through %s   ·   %d gold taken" % [post.label, best.name, gold], best.at)
   if hired: post.target = -1
   return
  sim.blight(best, 4 if r[1] == "Survivors" else 2)
  best.hp = maxi(20, best.hp - 14)
  if r[1] == "Poisoners" and best.pop > 1 and best.get("plague", 0) <= sim.turn:
   best.plague = sim.turn + 4
   sim.log_event(best.owner, "The %s fouled the wells of %s   ·   sickness for 4 turns" % [post.label, best.name], best.at)
  sim.log_event(best.owner, "The %s raided %s   ·   %sharvests lost" % [post.label, best.name, "%d gold and " % gold if gold else ""])
 if hired: post.target = -1

## Of a city state's gold its suzerain is paid this much, and a friend none.
const GOLD_SHARE = 0.5
## What a city state gives in words, with the gold that truly reaches its suzerain.
static func words(r):
 var n = r[3].get("gold", 0)
 return r[2].replace("+%d gold" % n, "+%s gold" % String.num(n * GOLD_SHARE, 1).trim_suffix(".0")) if n else r[2]
## What of it falls to a friend.
static func friendly(r):
 if r[3].has("troops"): return "Suzerain only"
 if not r[3].has("gold"): return "All of it for the suzerain, half for a friend at 20 relations"
 return "Suzerain only" if r[3].size() == 1 else "All of it for the suzerain. A friend at 20 relations gets half, but no gold"

## Patrons collect what their city states give.
static func income(sim, f):
 quests(sim, f)
 var capital = sim.capital(f.id)
 for post in sim.posts:
  var rank = standing(sim, f, post)
  if rank == 0: continue
  var share = 0.5 * rank
  var y = row(post)[3]
  # Goods that cannot be halved come to a friend every other turn.
  for k in ["Components", "Antimatter"]: if y.has(k) and (rank == 2 or sim.turn % 2): sim.gain(f, k, y[k])
  # An odd coin is paid every other turn.
  if rank == 2 and y.has("gold"): f.stock.Gold += int(y.gold * GOLD_SHARE + (sim.turn % 2) * 0.5)
  sim.honor(f, y.get("culture", 0) * share)
  f.knowledge += int(ceil(y.get("lore", 0) * share))
  if capital:
   sim.feed(capital, y.get("food", 0) * share)
   if capital.job: capital.prod += int(y.get("industry", 0) * share)
   if rank == 2 and y.has("troops") and post.has("star") and sim.turn % int(y.troops) == 0: sim.Starfolk.enlist(sim, f, post)
   elif rank == 2 and y.has("troops") and sim.turn % int(y.troops) == 0:
    sim.spawn(f.id, soldier(sim, f, post), sim.Siege.berth(sim, f.id, "Spearmen", capital.at))
    sim.log_event(f.id, "%s sends you soldiers" % post.label)

## The turn has come on which a clan meant to break its word.
static func betray(sim, post):
 for id in post.get("scheme", {}).keys():
  if sim.turn < post.scheme[id]: continue
  post.scheme.erase(id)
  if post.type != "Warden" or post.truce.get(id, -1) <= sim.turn: continue
  post.truce.erase(id)
  # They must dislike their victim again, or their raiders would still pass by.
  sim.players[id].opinion[post.id] = mini(sim.players[id].opinion[post.id], row(post)[4] - 1)
  if post.has("star"): sim.Starfolk.row(sim, post.name).prey = id
  sim.log_event(id, "The %s took your tribute and broke the truce" % post.label)

static func play_round(sim, rng):
 for post in sim.posts:
  if post.get("due", 1 << 30) <= sim.turn: wake(sim, post)
  if not post.has("truce") or post.get("fallen", false): continue
  betray(sim, post)
  if post.type == "Free" or post.has("rebel"):
   defend(sim, post)
   continue
  post.hp = mini(100, post.hp + 3)
  prosper(sim, post)
  defend(sim, post)
  if post.type == "Envoy":
   var lord = post.get("overlord", -1)
   if lord >= 0:
    if not post.has("sworn"): post.sworn = sim.turn
    sim.players[lord].opinion[post.id] -= int(sim.turn % 6 == 0)
    if sim.players[lord].opinion[post.id] < 15:
     sim.log_event(lord, "%s no longer calls you suzerain" % post.label)
     release(sim, post)
   continue
  # Corsairs raid with ships of their own: see starfolk.gd.
  if post.has("star"): continue
  var r = row(post)
  var hunger = 1.0 if r[1] != "Survivors" else (2.2 if sim.Almanac.season(sim.turn, sim.world.tiles[post.at].p.y) == 3 else 0.5)
  if sim.turn > 14 and rng.randf() < hunger * r[3] * [0.5, 1.0, 1.3, 1.6][clampi(sim.options.difficulty, 0, 3)]: raid(sim, post)
  if r[1] == "Wanderers" and sim.turn % 15 == 0: wander(sim, post, 7.0)

## City states and camps shoot back at whoever makes war on them.
static func defend(sim, post):
 if post.has("star"): return
 for u in sim.units:
  var f = sim.players[u.owner]
  if post.id not in f.war or sim.civilian(u) or sim.Strike.flies(sim, u) or sim.world.near(u.at, post.at) > 2.44 or sim.city_at(u.at): continue
  var c = seat(sim, post)
  var hurt = sim.town_blow(c, u) if c and sim.armor_of(c) > 0 else sim.wound(u, (8 if post.type in ["Envoy", "Free"] else 5) + 2 * f.age)
  u.hp -= hurt
  sim.clashed(u.owner, post.at, u.at, -1, "Archers" if post.get("age", f.age) < 7 else ("Musketeers" if post.get("age", f.age) < 10 else "Artillery"), "%s struck your %s for %d" % [post.label, sim.unit_name(u).to_lower(), hurt])
  sim.log_event(u.owner, "%s struck your %s for %d" % [post.label, sim.unit_name(u).to_lower(), hurt], u.at)
  sim.bury()
  return

## Favors a city state may ask. Each city asks for what it cares about, and pays in its own coin: see gifts_data.gd.
## They are read from what a people has done, so they complete by themselves.
const REWARD = 20
const Gifts = preload("res://src/gifts.gd")
const DEEDS = {"ports": "Hold %d coastal cities", "routes": "Keep %d trade routes running", "wins": "Win %d battles in all", "farms": "Work %d farms", "wild": "Keep %d wooded tiles untouched", "boats": "Work %d fishing boats", "hills": "Hold %d hills or mountains", "pop": "Grow a city to %d residents", "works": "Keep %d great works", "ships": "Put %d ships to sea",
 "mines": "Work %d mines", "camp": "Break %d barbarian camps in all", "influence": "Reach %d influence", "music": "Keep %d pieces of music, or welcome a great artist", "gold": "Hold %d gold in your stores", "starroutes": "Keep %d trade routes running among the stars", "raiders": "Destroy %d corsair ships in all", "stars": "Hold %d star systems", "heights": "Raise %d wonders in space", "charts": "Survey %d star systems", "gates": "Raise %d star gates", "peace": "Be at peace for %d turns", "copies": "Have a %s in %d cities"}
static func tally(sim, f, k):
 var towns = sim.towns(f.id)
 var land = func(ok): return towns.reduce(func(n, c): return n + sim.territory(c).filter(func(i): return ok.call(sim.world.tiles[i])).size(), 0)
 match k:
  "ports": return towns.filter(func(c): return sim.shore(c) >= 0).size()
  "routes": return f.get("lanes", []).size()
  "wins": return f.get("victories", 0)
  "farms": return land.call(func(t): return t.improvement == "Farm")
  "mines": return land.call(func(t): return t.improvement == "Mine")
  "boats": return land.call(func(t): return t.improvement in ["Fishing boats", "Fish trap", "Reef islet", "Pearl bank"])
  "wild": return land.call(func(t): return t.bio in ["Forest", "Jungle", "Taiga"] and t.improvement == "")
  "hills": return land.call(func(t): return t.kind in ["Hills", "Mountains", "Volcano"])
  "pop": return towns.reduce(func(n, c): return maxi(n, c.pop), 0)
  "works": return f.works.size()
  "music": return f.works.filter(func(w): return sim.Treasures.kind(w) == "Music").size()
  "ships": return sim.troops(f.id).filter(func(u): return sim.UNITS[u.kind][7] == "Sea").size()
  "camp": return f.get("camps", 0)
  "influence": return int(sim.influence(f))
  "gold": return int(f.stock.Gold)
 return sim.Starfolk.count(sim, f, k) if k in ASKS else 0

## What the harbors among the stars ask for: [title, how much more than you have, their words].
const ASKS = {"starroutes": ["Open lanes", 1, "Ships that call only once are strangers. Send one that comes back."], "raiders": ["Quiet the lanes", 1, "Somebody is burning our freighters. We would like them to stop."], "stars": ["Neighbors", 2, "It is dark out here. Light a few windows."], "heights": ["Something to look at", 1, "Pilots talk of great works. Give them one to talk about."], "charts": ["Better charts", 12, "Half our maps end in guesses. Finish them."], "gates": ["A door", 1, "The old captains hate gates. Everyone else wants one."]}
static func ask_star(sim, f, post):
 var k = ASKS.keys()[absi(hash([sim.world.world_seed, post.id, f.id, sim.turn])) % ASKS.size()]
 var n = tally(sim, f, k) + ASKS[k][1]
 return {"until": sim.turn + 45, "fresh": true, "love": 25, "gift": "gold 20", "said": ASKS[k][2], "kind": "tally", "arg": k, "count": n, "deed": DEEDS[k] % n, "text": "%s   ·   %s" % [ASKS[k][0], DEEDS[k] % n]}

static func ask(sim, f, post):
 if post.has("star"): return ask_star(sim, f, post)
 var name = STATES[post.get("trait", 0)][0]
 var row = Gifts.Data.FAVORS[name]
 var rounds = post.get("rounds", {}).get(f.id, 0)
 var k = row[1].get_slice(":", 0)
 var arg = row[1].get_slice(":", 1) if ":" in row[1] else "1"
 var q = {"until": sim.turn + 45, "fresh": true, "love": row[3], "gift": row[4], "said": row[2]}
 match k:
  "tech":
   if arg in f.tech:
    var open = sim.lore.order.filter(func(x): return x not in f.tech and sim.lore.nodes[x].needs.all(func(n): return n in f.tech))
    if open: arg = open[absi(hash([sim.world.world_seed, post.id, f.id, sim.turn])) % open.size()]
   q.merge({"kind": "tech", "arg": arg, "deed": "Learn " + arg})
  "built":
   # What nobody builds any more gives way to what took its place.
   while sim.obsolete(arg, f) and sim.successor(arg)[1]: arg = sim.successor(arg)[1]
   q.merge({"kind": "copies", "arg": arg, "count": sim.towns(f.id).filter(func(c): return arg in c.built).size() + 1})
  "peace": q.merge({"kind": "peace", "arg": sim.turn, "count": 10})
  _:
   var now = tally(sim, f, k)
   var goal = int(arg) + rounds
   if k in ["influence"]: goal = now + 60
   elif k == "gold": goal = 200 + 100 * rounds
   elif k in ["wins", "camp"]: goal = now + int(arg)
   elif now >= goal: goal = now + 1
   q.merge({"kind": "tally", "arg": k, "count": goal})
 if not q.has("deed"): q.deed = DEEDS.copies % [q.arg.to_lower(), q.count] if q.kind == "copies" else DEEDS[q.arg if q.kind == "tally" else q.kind] % q.count
 q.text = "%s   ·   %s" % [row[0], q.deed]
 return q

static func met(sim, f, q):
 var towns = sim.towns(f.id)
 match q.kind:
  "tally":
   if q.arg == "music" and f.get("heroes", []).any(func(k): return sim.PEOPLE.has(k) and sim.PEOPLE[k][0] == "Artist"): return true
   return tally(sim, f, q.arg) >= q.count
  "copies": return towns.filter(func(c): return q.arg in c.built).size() >= q.count
  "peace":
   if f.war.any(func(w): return w < sim.players.size()): q.arg = sim.turn
   return sim.turn - q.arg >= q.count
  "build": return towns.any(func(c): return q.arg in c.built)
  "unit": return sim.troops(f.id).any(func(u): return (u.kind == q.arg or u.get("company", "") == q.arg) and u.uid > q.uid and not u.has("mercenary"))
  "tech": return q.arg in f.tech
  "towns": return towns.size() >= q.arg
  "pop": return towns.any(func(c): return c.pop >= q.arg)
  "camp": return f.get("camps", 0) >= q.arg
  "route": return q.arg in f.routes
  "temple": return towns.filter(func(c): return q.arg in c.built).size() >= q.count
 return false

## What the favor pays: relations, and the city's own gift, which grows with every age.
static func love(sim, f, q): return int(q.get("love", REWARD)) + Gifts.rule(sim, f, "favor")
static func pay(f, q):
 var part = q.get("gift", "").split(" ")
 if part.size() < 2: return []
 var n = int(part[1])
 if part[0] in ["gold", "prod", "food", "honor"]: n = int(n * (1.0 + 0.25 * f.age))
 return [part[0], n if part[1].is_valid_int() else part[1]]

## True while a city state has asked a favor that this player has not read.
static func waiting(post, id):
 var q = quest(post, id)
 return q != null and q.get("fresh", false)

static func quest(post, id): return post.get("quests", {}).get(id)

static func quests(sim, f):
 if not sim.towns(f.id): return
 for post in sim.posts:
  if post.type != "Envoy" or post.get("fallen", false) or not found(sim, f, post) or post.id in f.war: continue
  if not post.has("quests"): post.quests = {}
  var q = post.quests.get(f.id)
  if q == null or q.has("rest"):
   if q == null or sim.turn >= q.rest:
    post.quests[f.id] = ask(sim, f, post)
    sim.log_event(f.id, "%s asks a favor   ·   %s" % [post.label, post.quests[f.id].text])
  elif met(sim, f, q):
   f.opinion[post.id] += love(sim, f, q)
   var gift = pay(f, q)
   sim.log_event(f.id, "%s thanks you   ·   +%d relations%s" % [post.label, love(sim, f, q), "   ·   " + Gifts.gift_words(gift) if gift else ""])
   post.quests[f.id] = {"rest": sim.turn + 4}
   if not post.has("rounds"): post.rounds = {}
   post.rounds[f.id] = post.rounds.get(f.id, 0) + 1
   if gift: Gifts.give(sim, f, null, gift)
   Gifts.event(sim, f, "favor")
  elif sim.turn >= q.until: post.quests[f.id] = {"rest": sim.turn + 4}

## Computer peoples court the small powers they can reach.
static func ai(sim, f):
 if (sim.turn + f.id) % 6 or not sim.has("Currency", f) or f.stock.Gold < 30: return
 var near = live(sim).filter(func(q): return found(sim, f, q) and q.id not in f.war)
 if near.is_empty(): return
 var post = near[(sim.turn / 6 + f.id) % near.size()]
 # A camp that keeps raiding is worth marching on once there are troops to spare.
 if post.type == "Warden" and not post.has("star") and f.opinion[post.id] < 5 and post.truce.get(f.id, -1) < sim.turn and f.war.is_empty() and sim.towns(f.id).any(func(c): return sim.world.near(c.at, post.at) < 6.0) and sim.troops(f.id).filter(func(u): return u.kind not in sim.CIVIL).size() >= 4:
  sim.diplomacy(post.id, "Declare war")
  return
 for k in ["Win hearts", "Become suzerain", JOIN, "Pay tribute" if f.stock.Gold < 90 else "Hire mercenaries"]:
  if choices(sim, f, post).any(func(c): return c[0] == k and c[2] == "") and (k != "Become suzerain" or f.stock.Gold >= 60):
   act(sim, f, post, k)
   return
 if f.stock.Gold >= 40: sim.diplomacy(post.id, "Offer gift")
