extends RefCounted
const AGES = ["Old Stone", "Middle Stone", "New Stone", "Copper", "Bronze", "Iron", "Early Middle", "High Middle", "Late Middle", "Early Modern", "Industrial", "Information", "Planetary", "Stellar", "Galactic"]
var TREE = preload("res://src/discoveries.gd").by_age()
const SPINE = ["Hunting & Gathering", "Domestication", "Agriculture", "Metallurgy", "Bronze", "Iron", "Machines", "Architecture", "Printing Press", "Scientific Method", "Mechanization", "Computers", "Fusion Power", "Interstellar Propulsion", "Universal Law"]
const TEMPER = [0, -8, 10, -5, 2, 0, 4, -10, 6, -3, -7, 1, 0, -2, 12, -11, 1, -9, -8]
const CIVS = [
["Egypt", "Cleopatra", "Memphis", "Wonders cost 25% less industry. Worked river, floodplain and oasis tiles give +1 food", "Medjay", "Nilometer", "Cleopatra", "41dbc1"],
["Macedon", "Alexander", "Pella", "+20% attack beside a friendly unit, +2 power, and garrisons near a city add up to +6 industry. Captured cities bring 40 culture", "Companion", "Basilikoi", "Alexander", "ff8267"],
["Mali", "Mansa Musa", "Niani", "+1 gold from worked desert, +3 from gold and salt, +2 per route. Purchases cost a third less", "Mandekalu", "Caravanserai", "Mansa", "f3bf53"],
["Scythia", "Tomyris", "Issyk", "Mounted units ride in pairs, move 2 further and hit the wounded 25% harder. Steppe and herds feed +1, and every hunt brings 3 more food", "Horse Archer", "Kurgan", "Tomyris", "cd9ff6"],
["Inca", "Pachacuti", "Cusco", "Farms can climb any hill. Worked hills give +2 food, and defenders on hills hold 20% better", "Warak'aq", "Terrace farm", "Pachacuti", "c9e265"],
["Tang", "Wu Zetian", "Chang'an", "Each school, library, academy and laboratory adds +2 scholarship. River capitals learn faster still", "Crossbowmen", "Imperial academy", "WuZetian", "e05757"],
["Hawaii", "Kamehameha", "Kailua", "+1 sea move. Every worked water tile gives +1 food and +1 culture", "Wa'a", "Heiau", "Kamehameha", "5fb6ff"],
["Norse", "Harald Hardrada", "Trondheim", "+20% attack on coasts and at sea, victories bring plunder, and taiga and tundra feed +1", "Longship", "Mead hall", "Harald", "9aa7b8"],
["Persia", "Cyrus", "Pasargadae", "At peace with every people, settlements earn 25% more gold and culture", "Immortals", "Pairidaeza", "Cyrus", "b07ad8"],
["Japan", "Himiko", "Yamatai", "Every building adds +1 industry, up to 10. Units fight harder as they are wounded", "Samurai", "Torii gate", "Himiko", "f4f0e6"],
["Aztec", "Moctezuma", "Tenochtitlan", "Lakes, wetlands and floodplains give +2 food. Each victory brings 8 culture and 8 industry", "Eagle warrior", "Chinampa", "Moctezuma", "2fb58a"],
["Kush", "Amanirenas", "Meroe", "Archers strike 30% harder. Mines, quarries and metal give +2 industry", "Ta-Seti archers", "Iron forge", "Amanirenas", "d6884a"],
["Maya", "Pakal", "Lakamha'", "Worked jungle and forest give +1 scholarship each, and woodland defenders hold 25% better", "Holkan", "Ballcourt", "Pakal", "e7c65a"],
["Rome", "Augustus", "Roma", "Settlers and builders cost 30% less. Worked roads add +1 industry each, and every settlement you found strengthens all the others", "Praetorian", "Forum", "Augustus", "c8455a"],
["Maurya", "Ashoka", "Pataliputra", "Settlements that share your faith grow: +10% food, +2 food, +2 culture and 3 more housing. Your cities defend 20% better", "War elephant", "Stupa", "Ashoka", "f0913c"],
["Mongolia", "Genghis Khan", "Karakorum", "Mounted units cost 25% less, move 1 further and charge 30% harder over open plains. Routes and pastures earn +2 gold", "Keshig", "Ger camp", "Genghis", "4f9fd0"],
["England", "Elizabeth I", "London", "Ships cost 30% less and sail 2 further. Coastal settlements earn +3 gold, and +3 more with a Harbor", "Ship of the line", "Playhouse", "Elizabeth", "e8e0f0"],
["Zulu", "Shaka", "Bulawayo", "Melee units cost 30% less and move 1 further. Each friend beside a target adds 12% to the attack. Herds give +2 industry", "Impi", "Ikanda", "Shaka", "b8d04a"],
["France", "Napoleon", "Paris", "New troops start with 2 XP. Artillery hits 30% harder, massed columns 15% harder, and each wonder adds +4 culture", "Old Guard", "Salon", "Napoleon", "5b78e8"]]
## Historical homelands for true starts on the Earth map: [latitude, longitude] per civilization.
const HOMELANDS = [[29.9, 31.2], [40.8, 22.5], [11.4, -8.4], [47.0, 36.0], [-13.5, -72.0], [34.3, 108.9], [19.6, -155.9], [63.4, 10.4], [30.2, 53.2], [34.7, 135.8], [19.4, -99.1], [16.9, 33.7], [17.5, -92.0], [41.9, 12.5], [25.6, 85.1], [47.2, 102.8], [51.5, -0.6], [-28.3, 31.4], [48.9, 2.3]]
## Free peoples on the Earth map: Wolf clan, Tyre, Iron clan, Byblos.
const POST_HOMES = [[51.5, 12.5], [33.3, 35.2], [47.5, 104.0], [34.1, 35.6]]
const CITIES = ["Camp", "Village", "Town", "City", "Metropolis", "Megacity", "Megalopolis", "Ecumopolis"]
const CIVIL = ["Merchant", "Hunter-gatherer", "Settler", "Builder", "Missionary", "Great person"]
# prerequisite, production, power, range, moves, material, model, domain
const UNITS = {
"Hunter-gatherer": ["", 5, 3, 1, 2, "Wood", "Hunter", "Land"],
"Settler": ["Agriculture", 13, 0, 0, 2, "Wood", "Worker", "Land"],
"Builder": ["Agriculture", 9, 0, 0, 3, "Stone", "Worker", "Land"],
"Merchant": ["Trade", 9, 0, 0, 3, "Wood", "Worker", "Land"],
"Missionary": ["Shamanism", 10, 0, 0, 3, "Wood", "Worker", "Land"],
"Great person": ["Never", 0, 0, 0, 3, "Gold", "Worker", "Land"],
"Spearmen": ["Fire", 8, 12, 1, 2, "Wood", "Soldier", "Land"],
"Archers": ["Stone Tools", 11, 11, 3, 2, "Wood", "Archer", "Land"],
"Galley": ["Sailing", 12, 15, 2, 4, "Wood", "Ship", "Sea"],
"Medjay": ["Metallurgy", 13, 23, 1, 3, "Copper", "Soldier", "Land"],
"Companion": ["Metallurgy", 14, 27, 1, 4, "Copper", "Companion", "Land"],
"Mandekalu": ["Metallurgy", 12, 21, 1, 4, "Copper", "Mandekalu", "Land"],
"Warak'aq": ["Stone Tools", 11, 13, 3, 2, "Wood", "Archer", "Land"],
"Crossbowmen": ["Bronze", 15, 24, 3, 2, "Wood", "Archer", "Land"],
"Wa'a": ["Sailing", 10, 12, 2, 5, "Wood", "Ship", "Sea"],
"Longship": ["Sailing", 13, 20, 2, 4, "Wood", "Ship", "Sea"],
"Horse Archer": ["Metallurgy", 14, 18, 3, 4, "Wood", "MountedBow", "Land"],
"Immortals": ["Bronze", 16, 28, 1, 3, "Bronze", "Soldier", "Land"],
"Samurai": ["Hierarchy", 24, 38, 1, 3, "Iron", "Soldier", "Land"],
"Eagle warrior": ["Fire", 9, 15, 1, 3, "Wood", "Soldier", "Land"],
"Holkan": ["Fire", 10, 16, 1, 3, "Wood", "Soldier", "Land"],
"Ta-Seti archers": ["Stone Tools", 11, 14, 3, 2, "Wood", "Archer", "Land"],
"Bronze Guard": ["Bronze", 17, 26, 1, 2, "Bronze", "Soldier", "Land"],
"Legion": ["Iron", 21, 32, 1, 2, "Iron", "Soldier", "Land"],
"Catapult": ["Engineering", 24, 24, 3, 1, "Wood", "Catapult", "Siege"],
"Frigate": ["Celestial Navigation", 30, 39, 4, 5, "Wood", "Frigate", "Sea"],
"Musketeers": ["Gunpowder", 32, 41, 2, 3, "Tools", "Soldier", "Land"],
"Missile": ["Rocketry", 43, 70, 7, 1, "Steel", "Rocket", "Missile"],
"Tank": ["Mechanization", 52, 55, 2, 4, "Machinery", "Armor", "Land"],
"Air wing": ["Aviation", 62, 61, 8, 1, "Machinery", "Plane", "Air"],
"Nuclear missile": ["Nuclear Physics", 95, 150, 15, 1, "Uranium", "Rocket", "Missile"],
"Orbital fleet": ["Rocketry", 105, 77, 6, 7, "Components", "Orbital", "Space"],
"Scout": ["", 6, 4, 1, 4, "Wood", "Hunter", "Land"],
"Chariot": ["Wheel", 13, 17, 1, 4, "Wood", "Chariot", "Land"],
"Horsemen": ["Horseriding", 13, 19, 1, 4, "Wood", "Horseman", "Land"],
"Knights": ["Stirrup", 25, 35, 1, 4, "Iron", "Knight", "Land"],
"Trebuchet": ["Architecture", 30, 33, 3, 1, "Wood", "Catapult", "Siege"],
"Cannon": ["Gunpowder", 36, 45, 3, 1, "Iron", "Cannon", "Siege"],
"Galleon": ["Cartography", 38, 47, 4, 6, "Wood", "Galleon", "Sea"],
"Ironclad": ["Steam Engine", 44, 56, 4, 5, "Steel", "Ironclad", "Sea"],
"Riflemen": ["Steam Engine", 40, 51, 2, 3, "Steel", "Rifleman", "Land"],
"Artillery": ["Rocketry", 46, 58, 4, 1, "Steel", "Cannon", "Siege"],
"Infantry": ["Television", 52, 63, 2, 3, "Steel", "Infantry", "Land"],
"Destroyer": ["Internal Combustion", 58, 70, 5, 7, "Fuel", "Destroyer", "Sea"],
"Jet fighter": ["Rocketry", 80, 82, 10, 1, "Machinery", "Jet", "Air"],
"Submarine": ["Nuclear Physics", 84, 90, 6, 6, "Uranium", "Submarine", "Sea"],
"Mech infantry": ["Automation", 72, 84, 2, 4, "Electronics", "Mech", "Land"],
"Drone swarm": ["Internet", 68, 76, 9, 1, "Electronics", "Drone", "Air"],
"Warp frigate": ["Interstellar Propulsion", 130, 96, 8, 10, "Components", "Warpship", "Space"],
"Battle station": ["Stellar Megastructures", 210, 150, 10, 3, "Components", "Station", "Space"],
"Praetorian": ["Iron", 22, 37, 1, 2, "Iron", "Soldier", "Land"],
"War elephant": ["Metallurgy", 18, 30, 1, 2, "Wood", "Elephantry", "Land"],
"Keshig": ["Horseriding", 16, 23, 3, 5, "Wood", "MountedBow", "Land"],
"Ship of the line": ["Cartography", 40, 56, 4, 6, "Wood", "Galleon", "Sea"],
"Impi": ["Fire", 9, 15, 1, 3, "Wood", "Soldier", "Land"],
"Old Guard": ["Gunpowder", 36, 52, 2, 3, "Tools", "Rifleman", "Land"],
"Star cruiser": ["Antimatter", 150, 108, 9, 9, "Uranium", "Cruiser", "Space"],
"Cataphract": ["Horseriding", 19, 27, 1, 3, "Iron", "Knight", "Land"],
"Pikemen": ["Machines", 22, 30, 1, 2, "Iron", "Soldier", "Land"],
"Hussars": ["Gunpowder", 31, 40, 1, 5, "Iron", "Horseman", "Land"],
"Anti-tank gun": ["Mechanization", 44, 50, 1, 2, "Steel", "Cannon", "Land"],
"Missile team": ["Automation", 66, 74, 2, 3, "Electronics", "Infantry", "Land"],
"Battle tank": ["Computers", 78, 90, 2, 5, "Machinery", "Armor", "Land"],
"Helicopter": ["Computers", 74, 78, 2, 6, "Machinery", "Drone", "Land"],
"Rocket artillery": ["Computers", 76, 84, 4, 2, "Steel", "Cannon", "Siege"],
"Battleship": ["Mechanization", 66, 78, 5, 5, "Steel", "Destroyer", "Sea"],
"Bomber": ["Aviation", 70, 74, 9, 1, "Machinery", "Plane", "Air"],
"Cruise missile": ["Rocketry", 34, 58, 9, 1, "Steel", "Rocket", "Missile"]}
# technology, cost, benefit
const PRODUCTION_RATES = {"Workshop": 1, "Basilikoi": 1, "Mead hall": 1, "Iron forge": 1, "Guild hall": 1, "Factory": 1, "Fusion plant": 2, "Pyramids": 1, "Machu Picchu": 2, "Ikanda": 1}
const BUILD = {
"Library": ["Writing", 12, "+4 scholarship"], "Workshop": ["Engineering", 16, "+1 per resident"], "Market": ["Trade", 14, "+5 gold"],
"Nilometer": ["Agriculture", 10, "+5 food"], "Ballcourt": ["Agriculture", 10, "+5 culture"], "Basilikoi": ["Agriculture", 10, "+1 per resident"], "Caravanserai": ["Agriculture", 10, "+6 gold"], "Kurgan": ["Agriculture", 10, "+5 culture"], "Terrace farm": ["Agriculture", 10, "+5 food"], "Imperial academy": ["Agriculture", 10, "+5 scholarship"], "Heiau": ["Agriculture", 10, "+5 culture"], "Mead hall": ["Agriculture", 10, "+1 per resident"], "Pairidaeza": ["Agriculture", 10, "+5 culture"], "Torii gate": ["Agriculture", 10, "+5 culture"], "Chinampa": ["Agriculture", 10, "+5 food"], "Iron forge": ["Agriculture", 10, "+1 per resident"],
"Forum": ["Agriculture", 10, "+5 gold"], "Stupa": ["Agriculture", 10, "+5 culture"], "Ger camp": ["Agriculture", 10, "+5 food"], "Playhouse": ["Agriculture", 10, "+5 culture"], "Ikanda": ["Agriculture", 10, "+1 per resident"], "Salon": ["Agriculture", 10, "+5 culture"],
"Monument": ["Stone Tools", 8, "+2 culture"], "Garden": ["Agriculture", 13, "+3 culture"], "Watermill": ["Wheel", 15, "+4 industry"], "Barracks": ["Bronze", 18, "New troops start with 3 XP"], "Stable": ["Horseriding", 18, "+4 industry"], "City walls": ["Masonry", 20, "+40 settlement health"],
"Temple": ["Religion", 20, "+4 culture"], "Aqueduct": ["Engineering", 26, "Room for 4 more residents"], "Bathhouse": ["Engineering", 24, "+10 health"], "Sawmill": ["Machines", 28, "+6 industry"], "Theater": ["Theater", 30, "+6 culture"], "Park": ["Botany", 36, "+6 culture and +5 health"], "Train station": ["Steam Engine", 44, "+10 gold"],
"Sacred site": ["Ritual", 18, "Spread faith and hold one work"], "Manor": ["Hierarchy", 28, "+4 food"], "Guild hall": ["Machines", 32, "+1 per resident"],
"Museum": ["Printing Press", 46, "3 slots for art, artifacts or relics"], "Factory": ["Mechanization", 62, "+1 per resident, +3 with power"], "Fusion plant": ["Fusion Power", 115, "+2 per resident, supplies power"],
"Foundry": ["Steel", 40, "Turns iron and coal into steel"], "Refinery": ["Internal Combustion", 55, "Turns oil into fuel"], "Electronics plant": ["Materials Science", 80, "Turns copper and machinery into electronics"], "Spaceport": ["Rocketry", 110, "Turns electronics and steel into spacecraft components"],
"School": ["Scholasticism", 20, "+2 scholarship and +10 education"], "University": ["Scholasticism", 42, "+5 scholarship and +15 education"], "Courthouse": ["Government", 22, "Less crime and steadier rule"], "Hospital": ["Medicine", 34, "+15 health"], "Recycling center": ["Ecology", 60, "Halves pollution"],
"Granary": ["Pottery", 11, "+3 food"], "Harbor": ["Sailing", 14, "+4 food"], "Observatory": ["Astronomy", 24, "+4 scholarship"], "Amphitheater": ["Philosophy", 26, "+4 culture"],
"Bank": ["Banking", 36, "+8 gold"], "Laboratory": ["Scientific Method", 50, "+8 scholarship"], "Stock exchange": ["Stocks", 58, "+12 gold"], "Broadcast tower": ["Television", 54, "+8 culture"], "Airport": ["Aviation", 60, "+10 gold from visitors"],
"Research lab": ["Computers", 76, "+12 scholarship"], "Arcology": ["Planetary Engineering", 120, "+15 food"], "Quantum lab": ["Quantum Computing", 130, "+20 scholarship"],
"Pyramids": ["Masonry", 48, "+1 per resident"], "Great Wall": ["Architecture", 87, "+50 city health"], "Colosseum": ["Iron", 65, "+10 culture"],
"Hanging Gardens": ["Agriculture", 55, "+8 food"], "Great Library": ["Writing", 60, "+8 scholarship"], "Colossus": ["Bronze", 58, "+8 gold"],
"Great Lighthouse": ["Sailing", 50, "+6 food"], "Machu Picchu": ["Engineering", 72, "+2 per resident"], "Hagia Sophia": ["Theology", 92, "+12 culture"],
"Forbidden City": ["Architecture", 100, "+12 gold"], "Stonehenge": ["Shamanism", 26, "+5 culture"], "Petra": ["Masonry", 56, "+10 gold"], "Parthenon": ["Philosophy", 70, "+10 culture"], "Moai": ["Sculpture", 54, "+8 culture"], "Angkor Wat": ["Architecture", 90, "+12 food"],
"Taj Mahal": ["Architecture", 98, "+14 culture"], "Statue of Liberty": ["Structural Engineering", 150, "+18 culture"], "Chichen Itza": ["Astronomy", 64, "+9 culture"], "Potala Palace": ["Architecture", 92, "+12 culture"], "Neuschwanstein": ["Mechanization", 130, "+16 culture"], "Hoover Dam": ["Electricity", 140, "+20 industry and +120 MW"], "Eiffel Tower": ["Mechanization", 160, "+20 culture"], "Apollo Program": ["Rocketry", 220, "+25 scholarship"]}
const WONDERS = ["Pyramids", "Great Wall", "Colosseum", "Hanging Gardens", "Great Library", "Colossus", "Great Lighthouse", "Machu Picchu", "Hagia Sophia", "Forbidden City", "Eiffel Tower", "Apollo Program", "Stonehenge", "Petra", "Parthenon", "Moai", "Angkor Wat", "Taj Mahal", "Statue of Liberty", "Hoover Dam", "Chichen Itza", "Potala Palace", "Neuschwanstein"]
const GOVS = {"Council": ["Government", 1, "+3 scholarship"], "Monarchy": ["Bronze", 2, "+4 gold"], "Republic": ["Iron", 3, "+4 culture"], "Federation": ["Printing Press", 4, "+5 food"], "Union": ["Rocketry", 5, "+12 production"]}
const POLICIES = {"Granaries": "+2 food", "Apprentices": "+2 production", "Tithes": "+3 gold", "Academies": "+3 scholarship", "Conscription": "+4 power", "Poetry": "+4 culture"}
## Tradition families grow out of what a people has actually done. [effect key, amount, description]
const TRAD_KINDS = {
"Agrarian": ["food", 2, "+2 food per settlement"], "Scholarly": ["sch", 2, "+2 scholarship per settlement"],
"Maritime": ["food", 1, "+1 food per settlement and +1 movement at sea"], "Pastoral": ["food", 1, "+1 food per settlement and +1 movement on land"],
"Martial": ["pow", 3, "+3 power for every combat unit"], "Mercantile": ["gold", 3, "+3 gold per settlement"],
"Artisan": ["prod", 2, "+2 production per settlement"], "Devotional": ["cult", 2, "+2 culture per settlement"]}
const TRAD_NAMES = {
"Agrarian": ["Hearth songs", "Seed keepers", "Harvest feast", "Orchards", "Salt stores", "Commons", "Three fields", "Spice gardens", "Botanists", "Canal works", "Land grants", "Hydroponics", "Seed vaults", "Gardens of air", "Living worlds"],
"Scholarly": ["Stone lore", "Trail signs", "Clay tablets", "Surveyors", "Astronomers", "Philosophers", "Scriptoria", "Scholasticism", "Cartography", "Observatories", "Inventors", "Networking", "Simulations", "Deep archives", "Cosmic schools"],
"Maritime": ["River rafts", "Net weavers", "Reed boats", "Harbor gods", "Sea charts", "Trireme crews", "Coast guards", "Hanse towns", "Ocean pilots", "Blue water", "Clipper lines", "Container ports", "Orbital docks", "Void sailors", "Starwake"],
"Pastoral": ["Herd paths", "Horse whisperers", "Hide tents", "Cattle wealth", "Steppe riders", "Horse lords", "Transhumance", "Drovers", "Ranch lands", "Stockyards", "Rangelands", "Open range", "Wild reserves", "Ark herds", "Star herds"],
"Martial": ["Spear dances", "War paint", "Shield walls", "Bronze oaths", "Chariot clans", "Legions", "Knightly orders", "Condottieri", "Drill", "General staff", "Mass levies", "Combined arms", "Orbital marines", "Fleet doctrine", "Void legions"],
"Mercantile": ["Gift circles", "Shell beads", "Market days", "Caravan roads", "Weights and measures", "Coin cults", "Fairs", "Guild seals", "Letters of credit", "Joint stock", "Exchanges", "Free ports", "Lunar markets", "Stellar banks", "Galactic exchange"],
"Artisan": ["Flint knappers", "Bead makers", "Potters' marks", "Copper smiths", "Bronze casters", "Iron masters", "Masons", "Guild masters", "Workshops", "Machinists", "Assembly lines", "Fabricators", "Printers of worlds", "Forge stars", "World smiths"],
"Devotional": ["Ancestor fires", "Cave shrines", "Stone circles", "Temple hills", "Mystery rites", "Oracles", "Pilgrim roads", "Cathedrals", "Reformers", "Revivals", "Missions", "Civic faiths", "Orbital chapels", "Star temples", "Cosmic rites"]}
const TRADS = [["Hearth songs", "Stone lore"], ["Seed keepers", "Trail signs"], ["Harvest feast", "Clay tablets"], ["Copper bowls", "Surveyors"], ["Orchards", "Astronomers"], ["Salt stores", "Philosophers"], ["Commons", "Scriptoria"], ["Guild feasts", "Scholasticism"], ["Spice gardens", "Cartography"], ["Botanists", "Observatories"], ["Canal works", "Inventors"], ["Hydroponics", "Networking"], ["Seed vaults", "Simulations"], ["Star gardens", "Xenology"], ["Biospheres", "Cosmology"]]
## Great people: [kind, how to earn them first, what using them does, condition code, amount]
const PEOPLE = {
"Hatshepsut": ["Merchant", "Establish a route", "Gain 90 gold", "route:1", 90],
"Zoroaster": ["Prophet", "Discover Ritual", "Found a faith and choose a belief", "tech:Ritual", 0],
"Hypatia": ["Scientist", "Build a Library", "Complete the focused discovery", "build:Library", 1],
"Sappho": ["Artist", "Reach 35 culture", "Compose a work of art", "culture:35", 0],
"Sun Tzu": ["General", "Win a battle", "Promote all troops", "win:1", 0],
"Imhotep": ["Engineer", "Reach 5 residents", "Gain 60 production", "pop:5", 60],
"Nagarjuna": ["Prophet", "Build a sacred site", "Choose another belief", "build:Sacred site", 0],
"Hammurabi": ["Statesman", "Discover Law", "+30 legitimacy and +10 relations with every people", "tech:Law", 30],
"Archimedes": ["Scientist", "Discover Engineering", "Complete the focused discovery", "tech:Engineering", 1],
"Herodotus": ["Artist", "Build the Great Library", "Write a history", "build:Great Library", 0],
"Zhang Qian": ["Explorer", "Run trade lanes to two peoples", "Chart the lands around every settlement", "lanes:2", 5],
"Zheng He": ["Admiral", "Build a Frigate", "+25 sea power", "unit:Frigate", 0],
"Murasaki Shikibu": ["Artist", "Reach 150 culture", "Write a tale", "culture:150", 0],
"Ibn Sina": ["Scientist", "Build a Hospital", "Complete two discoveries", "build:Hospital", 2],
"Ibn Battuta": ["Merchant", "Open three routes", "Gain 250 gold", "route:3", 250],
"Joan of Arc": ["General", "Win five battles", "Promote all troops", "win:5", 0],
"Leonardo da Vinci": ["Engineer", "Discover Printing", "Gain 120 production", "tech:Printing", 120],
"Magellan": ["Explorer", "Discover Cartography", "Chart the lands around every settlement", "tech:Cartography", 7],
"Isaac Newton": ["Scientist", "Discover Classical Physics", "Complete two discoveries", "tech:Classical Physics", 2],
"Adam Smith": ["Merchant", "Build a Stock exchange", "Gain 500 gold", "build:Stock exchange", 500],
"Frida Kahlo": ["Artist", "Build a Museum", "Paint a work of art", "build:Museum", 0],
"Florence Nightingale": ["Statesman", "Discover Vaccination", "+30 legitimacy and +10 relations with every people", "tech:Vaccination", 30],
"Nikola Tesla": ["Engineer", "Discover Electricity", "Gain 250 production", "tech:Electricity", 250],
"Ada Lovelace": ["Scientist", "Discover Computing", "Complete three discoveries", "tech:Computing", 3],
"Marie Curie": ["Scientist", "Discover Fission", "Complete three discoveries", "tech:Fission", 3],
"Mahatma Gandhi": ["Statesman", "Have twelve settlements", "+30 legitimacy and +10 relations with every people", "towns:12", 30],
"Yuri Gagarin": ["Astronaut", "Launch a satellite", "Gain 6 spacecraft components", "project:Satellite", 6],
"Katherine Johnson": ["Scientist", "Discover Rocketry", "Complete three discoveries", "tech:Rocketry", 3],
"Valentina Tereshkova": ["Astronaut", "Build a Lunar port", "Gain 12 spacecraft components", "project:Lunar port", 12]}
const BELIEFS = {"Stewardship": "+3 food in faithful cities", "Pilgrimage": "+4 gold in faithful cities", "Illumination": "+1 scholarship per follower"}
const MARKETS = ["Coinage", "Banking", "Stocks", "Fiat Currency", "Cryptocurrency"]
# discovery, production, effect, spacecraft components
const SPACE = {"Satellite": ["Rocketry", 80, "Reveal the planet", 2], "Lunar port": ["Rocketry", 140, "+15 scholarship", 4], "Star ark": ["Interstellar Propulsion", 260, "+30 production", 6], "Exodus": ["Galactic Charter", 480, "Launch a galactic civilization", 10]}
