extends RefCounted
## What makes each civilization play differently. Every people has a way of living that rewards a
## particular kind of map and strategy, so choosing a leader changes where to settle and what to build.
const Works = preload("res://src/works.gd")
const Gifts = preload("res://src/gifts.gd")
const Planet = preload("res://src/planet.gd")
const SCHOLARLY = ["Library", "School", "University", "Imperial academy", "Observatory", "Laboratory", "Research lab", "Palatine school", "Madrasa", "Hall of Worthies", "House of Wisdom", "Tablet house", "Royal library", "Edubba", "Imperial observatory"]
const TITLES = ["Gift of the river", "Hammer and anvil", "Lords of the gold road", "Riders of the open steppe", "Terraces in the sky", "Imperial examinations", "Wayfinders", "Sea kings", "The King's Peace", "Rule the realm by force", "Lake city", "Land of the bow", "Keepers of the long count", "All roads lead here", "The Dhamma", "The great migration", "Mistress of the seas", "Horns of the buffalo", "The Grand Army",
"The Delaware crossing", "Father of Europe", "Righteousness of the faith", "The Lawgiver", "Peace with all", "The Liberator", "The brightest star of the north", "Fury of the Iceni", "Correct sounds for the people", "The Palapa oath", "The Great Law of Peace", "She who would not kneel", "One empire, one law, one throne for two", "First servant of the state", "The keys of Granada", "The round city", "King of the four quarters", "King of the world, reader of tablets", "He who saw the deep", "Builder of Babylon", "A hundred and two hospitals", "The long white cloud", "An eye for an eye", "The great builder", "The school of Hellas", "Come and take them", "All under heaven, one measure", "The die is cast", "The cross on the coin", "An ox hide's worth of land", "The scholar emperor", "The scourge of God", "The perfect prince", "I will maintain", "The shepherd king", "Lords of the southern plains", "A house divided", "The Royal Road", "Lord of the fortunate conjunction", "Mother of the empire", "A golden age", "Lord of the three crowns", "King of kings, queen of queens", "Found it in wood, left it in stone", "Masters of the great river", "The Lion of the North", "The North Sea empire", "Fish in the water, rice in the fields", "Crown of the empire", "The apostolic crown", "The Domesday book", "The Golden"]

## How each people plays, in a few words.
const STYLES = ["Wonder builder on a flooding river", "Relentless conqueror with cavalry and spears", "Desert gold and purchased wonders", "Hit and run on the open steppe", "Mountain farms and safe highlands", "Scholars, posts and spies", "Ocean first, storm-proof, everyone's friend", "Raids on every coast", "Tolerant empire that wins over the conquered", "Massed gunners behind castle walls", "Lake city, tribute and sacrifice", "Bows, iron and stubborn defense", "Jungle scholars who read the sky", "Roads, colonies and building without end", "Peaceful faith and healthy cities", "Horse armies that feed on trade", "Rule the waves, fill the theaters", "Swarms of spearmen in close ranks", "Guns, columns and glory", "Citizen army that fights best at home", "Holy knights and cathedral schools", "Defense, faith and mercy", "Bombards and domes", "Many faiths, one debate", "Mountain campaigns and liberation", "Northern riches and grand collections", "Vengeance from the forest", "Literacy and invention", "Island empire of spice and vassals", "Alliances and deep forest", "Bargain hard, fight larger powers", "Law, faith and one great city", "Drill, discipline and flutes", "Faith, relics and new shores", "City of translators and trade", "Conquer neighbors, tax them all", "Siege armies that bring home books", "Walls, friends and great hunts", "A splendid walled capital", "Water cities and hospitals", "Explore far, tread lightly", "Law and order as an engine of learning", "Colossal building and chariot war", "Theater, thought and a strong harbor", "Few soldiers, each worth ten", "Standardize, fortify, build", "Lightning marches and quick sieges", "Holy trade from the highlands", "Cheap colonies and rich harbors", "Science, rainforest and peace", "Plunder without a homeland", "Charts, capes and far markets", "Wetlands, windmills and shops", "Faith and song against giants", "Riders of the plains with no supply train", "Free farms, workshops and a cause", "Provinces, roads and royal couriers", "Storm cities, beautify your own", "Marry well, avoid war, reform", "Poet conqueror with tributary kings", "Temples and blue-water fleets", "Mountain fortress of poets", "Build in stone, welcome everyone", "River trade and science", "Firepower and mines", "Kingdom around a shared sea", "Rice, fish and gentle rule", "Bishops, knights and many towns", "Riders turned settled farmers", "Castles, cavalry and tax rolls", "Sugar, marble and desert guns"]

static func civ(sim, owner): return sim.players[owner].civ if owner >= 0 and owner < sim.players.size() else -1

static func moves(sim, f, k): return Gifts.moves(sim, f, k)

## Industry needed for an item, after a people's own traditions.
static func price(sim, f, k):
 k = sim.order_name(k)
 if sim.Projects.ROWS.has(k): return roundi(sim.Projects.price(k) * (1.0 - (sim.Boons.rule(sim, f, "space%") / 100.0 if sim.Projects.ROWS[k][5] else 0.0)))
 var base = sim.UNITS[k][1] if k in sim.UNITS else (sim.BUILD[k][1] if k in sim.BUILD else 6 + 4 * sim.address(Works.INFRA[k].tech)[0] - 2 * int(Works.INFRA[k].get("link", false)))
 if k in Works.INFRA: base *= 1.0 - sim.Boons.rule(sim, f, "infra%") / 100.0
 if k in sim.WONDERS: base *= 1.0 - sim.Boons.rule(sim, f, "wonder%") / 100.0
 # Everything takes twice the work it did before 0.32.
 base *= 2
 # Wages and materials rise with the world: each age makes the same work a little dearer.
 base *= 1.0 + 0.05 * f.get("age", 0)
 # Whoever leaves for new land takes more to send every time. The band a people begins with does not count.
 if k == "Hunter-gatherer": base *= sim.CAMP.band
 if k in sim.Bands.FOUNDERS: base *= 1.0 + sim.CAMP.dearer * f.get("sent", {}).get(k, 0)
 return maxi(1, roundi(base * Gifts.cost(sim, f, k) * sim.Creeds.price(sim, f, k) * sim.Faiths.price(f, k) * (0.85 if sim.UNITS.has(k) and sim.UNITS[k][2] > 0 and sim.Clans.granted(sim, f, "Forge treaty") else 1.0)))

static func gold_rate(f): return 2.0 if f.civ == 2 else 3.0

## A new unit leaves the settlement that raised it.
static func trained(sim, c, u):
 var f = sim.players[c.owner]
 if sim.Creeds.has(sim, f, "bows") and Gifts.group(sim, u.kind, "shot"): sim.spawn(c.owner, u.kind, sim.Siege.berth(sim, c.owner, u.kind, c.at)).hp = 70
 if Gifts.can(sim, f, "twin") and Gifts.group(sim, u.kind, "mounted") and u.kind != "War elephant":
  var twin = sim.spawn(c.owner, u.kind, sim.Siege.berth(sim, c.owner, u.kind, c.at))
  twin.hp = 70

## Ground only some peoples know how to use.
static func adapts(sim, k, id):
 var t = sim.world.tiles[id]
 if t.water or t.owner != sim.p.id or sim.city_at(id) or t.has("urban") or t.improvement == k or t.get("wonder", ""): return false
 return k == "Farm" and t.kind == "Hills" and t.bio not in ["Ice"] and Gifts.can(sim, sim.p, "hillfarm") and Works.farm_lacks(sim, id, null, true).is_empty()
