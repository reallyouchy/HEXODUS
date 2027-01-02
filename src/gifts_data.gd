extends RefCounted
## Every bonus in the game, written in the language gifts.gd reads. No two lines are the same, and tests/gifts.gd checks it.

## One line for each people in Rules.CIVS, in the same order.
const CIVS = [
# 0 Cleopatra: the river, the wonders and a purse for every friend
"cost:wonder-25, food/flood=2, food/river=1",
# 1 Alexander: hammer, anvil and cities named after himself
"att:mounted/beside+25, att:spear/beside+15, prod/guards=2",
# 2 Mansa Musa: gold that buys anything
"can:buywonder, gold/desert=1, gold/routes=3",
# 3 Tomyris: the steppe that swallows kings
"can:twin, move:mounted+1, att:mounted/wounded+25",
# 4 Pachacuti: an empire stood on end
"can:hillfarm, can:peaks, food/hills=2",
# 5 Wu Zetian: posts by examination, and spies in the copper box
"sci/school=2, r:agents+2, sci%10@river",
# 6 Kamehameha: the deep ocean first, the fishponds second, friends third
"r:sail+1, r:sea+1, food/sea=1",
# 7 Harald: whoever has a coast has a problem
"att:all/coast+25, att:ships+15, win>gold 15",
# 8 Cyrus: conquest forgiven, faiths restored
"gold%20@peace, cult%20@peace, cult/faiths=2, draw+6",
# 9 Nobunaga: three ranks of guns and a castle over the lake
"cost:gun-25, cost:shot-15, att:shot/massed+20",
# 10 Moctezuma: the lake city, the tribute and the stone knife
"can:lakecity, food/lake=3, food/wet=2",
# 11 Amanirenas: the one-eyed queen and her bows
"att:shot+30, prod/mine=2, prod/metal=2",
# 12 Pakal: jungle, stars and the long count
"sci/jungle=1, sci/forest=1, def:all/woods+25",
# 13 Augustus: roads, colonies, marble
"cost:settler-30, r:infra%+30, prod/road=1, loyal+2@colony",
# 14 Ashoka: conquest by righteousness
"food%10@faith, cult/faiths=1, health+9",
# 15 Genghis: one hundred thousand horses and one safe road
"cost:mounted-25, move:mounted+1, att:mounted/open+30",
# 16 Elizabeth: privateers and playhouses
"cost:ships-30, move:ships+2, att:ships/larger+20, gold+3@colony",
# 17 Shaka: the horns close
"cost:melee-30, move:melee+1, att:melee/massed+30",
# 18 Napoleon: grand battery, civil code
"att:siege+30, att:gun/massed+15, xp+2",
# 19 Washington: he crossed on Christmas night
"att:all/home+20, att:all/night+25, cost:land-10",
# 20 Charlemagne: a school in every bishopric
"att:mounted/heretic+25, cost:mounted-20, sci/temple=3",
# 21 Saladin: courtesy to enemies and stone for walls
"def:all/walls+25, gold+3@faith, sci+2@faith",
# 22 Suleyman: the great bombards and the great architect
"cost:siege-25, att:siege/city+30, cost:wonder-15",
# 23 Akbar: a debating hall for every god
"sci/faiths=2, gold/friends=1, cost:elephant-30",
# 24 Bolívar: over the Andes in winter
"move:land+1, att:all/hills+15, att:all/larger+15",
# 25 Catherine: porcelain, paintings and endless forest
"gold/taiga=1, gold/tundra=1, gold/forest=1",
# 26 Boudicca: a wrong answered with fire
"att:all/hurt+30, att:all/larger+15, prod/forest=1",
# 27 Sejong: an alphabet for those who had none
"sci/school=3, cult/school=1, cult/book=3",
# 28 Gajah Mada: no spices until the islands are one
"cost:ships-20, move:ships+1, gold/towns=1",
# 29 Hiawatha: five arrows, one bundle
"can:woodsmen, food/woods=1, prod/forest=1",
# 30 Nzinga: she sat on her attendant and bargained as an equal
"gold/routes=3, att:all/larger+20, food/savannah=1",
# 31 Justinian and Theodora: one law and one dome
"cost:wonder-15, cult/temple=3, gold/allwonders=1",
# 32 Frederick: flute by night, oblique order by day
"att:gun/beside+20, cost:gun-10, xp+1",
# 33 Isabella and Ferdinand: a queen's wager on three ships
"r:sail+1, move:ships+1, att:all/heretic+15, prod+3@colony",
# 34 Harun al-Rashid: a round city full of translators
"sci/routes=1, gold/routes=2, sci/book=3, r:hear%+25",
# 35 Sargon: found in a basket, king of the four quarters
"cost:melee-20, prod/towns=1, sack>gold 30+troop 1",
# 36 Ashurbanipal: takes the city, keeps its library
"cost:siege-20, att:siege/city+25, sack>idea 1",
# 37 Gilgamesh: he saw the deep, with one friend beside him
"att:all/beside+15, def:all/walls+30, prod/allies=3",
# 38 Nebuchadnezzar: blue gates and hanging gardens
"cost:wonder-20, cult/wonders=3, food/river=1",
# 39 Jayavarman: a hundred and two hospitals and a road between them
"health+12, food/wet=2, food/lake=1",
# 40 Kupe: he followed the octopus
"r:sail+2, r:sea+2, food/sea=1, food+3@colony",
# 41 Hammurabi: two hundred and eighty-two laws in stone
"sci+2@peace, r:policy+1, gold/policies=2",
# 42 Ramses: his name on every stone, his battle on every wall
"cost:wonder-20, att:mounted+20, prod/desert=1",
# 43 Pericles: the school of Hellas behind long walls
"cult/stage=3, cult/school=1, sci+2@coast",
# 44 Leonidas: three hundred, and no walls but men
"att:melee/fresh+20, def:melee/hills+30, def:melee/alone+25",
# 45 Qin Shi Huang: one measure, one axle, one wall
"cost:walls-50, cost:wonder-20, armor+20",
# 46 Caesar: across the river before the news of it
"can:fords, move:land+1, att:all/away+15",
# 47 Ezana: the cross on the coin
"gold/routes=2, cult/routes=1, faith/routes=1",
# 48 Dido: as much land as an ox hide will cover
"cost:settler-25, cost:ships-20, found>raise Harbor, loyal+2@colony",
# 49 Pedro II: the emperor with a telescope and no slaves
"sci/school=2, sci/jungle=1, tour/natural=5",
# 50 Attila: grass does not grow where his horse has trod
"can:nosupply, cost:mounted-30, att:mounted/away+25",
# 51 John II: a stone cross on every new cape
"r:sail+1, move:ships+2, r:searchlight+2, r:lane%+50",
# 52 William: the sea is the oldest enemy and the best wall
"food/shallow=1, food/wet=2, gold/wet=1, r:hold%+25",
# 53 David: a sling, a harp and a holy city
"att:all/stronger+30, cult/song=3, cult/beliefs=1",
# 54 Quanah: lords of the southern plains
"can:nosupply, cost:mounted-25, att:mounted/savannah+25",
# 55 Lincoln: a new birth of freedom
"att:gun/larger+20, cost:land-15, prod/works_=3, draw+6",
# 56 Darius: a letter from Susa to Sardis in seven days
"gold/road=1, gold/routes=2, gold/towns=1, r:hear%+20",
# 57 Timur: towers of skulls, towers of turquoise
"cost:mounted-20, att:siege/city+15, att:mounted/city+30",
# 58 Maria Theresa: let others wage war
"cult/friends=1, sci/friends=1, gold/allies=3",
# 59 Samudragupta: a lyre on his coins
"att:all/beside+15, win>honor 12, sci/song=2",
# 60 Rajaraja: temples on the river, fleets on the ocean
"cost:ships-20, move:ships+1, gold/temple=2",
# 61 Tamar: king of kings and queen of queens
"def:all/hills+30, gold/hills=1, cult/hills=1",
# 62 Casimir: he found it in wood and left it in stone
"cost:build-15, cost:walls-20, gold/stone=2, draw+6",
# 63 Askia: scholars, salt and a river of boats
"can:fords, gold/river=1, gold/routes=3",
# 64 Gustavus: leather guns and the salvo
"att:gun+20, cost:siege-20, move:siege+1",
# 65 Cnut: three crowns and one sea between them
"move:ships+1, att:melee/coast+20, gold/ports=1",
# 66 Ram Khamhaeng: there are fish in the water and rice in the fields
"food/wet=1, food/farm=1, food/fish=2",
# 67 Otto: bishops who cannot leave the crown to sons
"cost:mounted-15, prod/temple=3, loyal/temple=2",
# 68 Stephen: riders who became ploughmen
"att:mounted/fresh+20, att:mounted/far+15, food/grass=1",
# 69 William: a castle in every shire and a book of every ox
"cost:mounted-15, armor/towns=4, gold/wall=3",
# 70 al-Mansur: sugar, marble and the guns of Tondibi
"gold/plant=3, gold/desert=1, att:gun/desert+25"]

## Troops. The name before the bar is what the player sees.
const UNITS = {
"Filament runner": "Outruns the dark | att:/wounded+25, att:/away+15", "Void dreadnought": "From one galaxy over | att:/city+30, att:/fort+30",
"Composite bowmen": "Horn and sinew | att:/open+15, def:/walls+15", "Mounted archers": "Shoot at the turn | att:/wounded+20, def:/open+10", "Greatswordsmen": "Double pay | att:/armored+20, att:/walls+15", "Cuirassiers": "Knee to knee | att:/fresh+15, def:/armored+15", "Armored car": "First across the bridge | att:/wounded+25, att:/away+10", "Mounted scouts": "A day ahead | r:sight+1, def:/away+25", "Motorized scouts": "Gone before the dust settles | r:sight+2, att:/alone+10", "Field cannon": "Galloper guns | att:/field+15, att:/fort+10",
"Bireme": "Two banks of oars | att:/wounded+15, att:/ships+10", "Trireme": "Bronze ram | att:/ships+20, def:/coast+15", "Quinquereme": "Out of the Cothon | att:/harbor+30, def:/harbor+15", "Caravel": "Sails on any wind | r:sight+1, def:/away+15", "Heavy cruiser": "Long guns and longer missiles | att:/city+20, att:/coast+15", "Hydrofoil corvette": "Up on its foils | att:/ships+25, att:/wounded+15", "Phase cutter": "Cuts the wave before it rises | att:/ships+35, att:/wounded+20",
"Nuclear submarine": "Months under the ice | att:/fresh+30", "Abyss hunter": "From below the light | att:/ships+40, def:/alone+20", "Aircraft carrier": "A field that moves | att:/ships+15", "Supercarrier": "Five thousand aboard | att:/ships+20, att:/coast+10", "Swarm carrier": "The deck empties at once | att:/massed+25, att:/ships+15", "Grav carrier": "Launches straight up | att:/ships+25, att:/city+10", "Phase carrier": "They land before they leave | att:/ships+30, att:/city+15", "Stealth bomber": "Not on the screen | att:/fort+20, att:/fresh+15",
"Standard bearers": "Rally to the colors | def:/beside+20", "Field surgeons": "Boiled wine and thread | def:/beside+20", "Combat medics": "Under the red cross | def:/beside+25", "Medevac crew": "The golden hour | def:/beside+20", "Nanite medics": "Stitched from inside | def:/beside+25", "Star surgeons": "Any gravity, any blood | def:/beside+25", "Void menders": "Nobody is lost | def:/beside+30",


"Battering ram": "Roofed ram | att:/walls+30, def:/far+20",

"Mounted crossbowmen": "Ride, loose, ride | att:/far+20, att:/mounted+20",


"Dragoons": "Dismount and fire | def:/hills+15, att:/woods+25",
"Machine gun crew": "Beaten zone | def:/open+35, att:/field+10",
"Mobile air defense": "Locked on | def:/home+15",
"Explorer": "Beyond the map | r:sight+2, def:/away+25",
"Ranger": "Knows every trail | att:/woods+20, def:/hills+25",
"Recon drones": "Eyes everywhere | r:sight+3, att:/alone+10",

"Carrack": "High castles | def:/ships+30, r:sight+1",
"Railgun team": "Through anything | att:/armored+40, att:/walls+15",
"Plasma lancers": "Burning points | att:/mounted+40, def:/beside+20",
"Hoverbikes": "Over any ground | att:/wounded+30, att:/open+10",
"Nanite tank": "Heals its own armor | r:heal+15, att:/fort+20",
"Plasma artillery": "A small sun | att:/fort+30, att:/massed+20",
"Hunter submersible": "Patient machine | att:/ships+40, def:/alone+15",
"Arsenal ship": "A thousand cells | att:/city+30, att:/far+20",
"Swarm fighter": "Too many to count | att:/massed+30, def:/beside+15",
"Stratospheric bomber": "Above the weather | att:/city+35, att:/fresh+10",
"Orbital rangers": "Dropped from above | r:sight+2, def:/alone+20",
"Star marines": "Boarding drill | att:/city+25, def:/fresh+15",
"Graviton lancers": "Weight of a moon | att:/mounted+45, def:/beside+20",
"Photon riflemen": "One long breath of light | att:/armored+25, att:/far+20",
"Grav skimmers": "Never touches down | att:/wounded+30, att:/away+15",
"Fusion walker": "Four feet, one furnace | att:/open+20, def:/hills+20",
"Antimatter mortar": "A thimbleful | att:/fort+35, att:/massed+25",
"Star rangers": "Reads any sky | r:sight+3, def:/woods+25",
"Grav cutter": "Above the swell | att:/ships+30, att:/wounded+20",
"Fusion dreadnought": "Lit from within | att:/city+30, def:/ships+20",
"Star fighter": "Knows the next move | att:/air+30, def:/air+20",
"Antimatter bomber": "Four grams aboard | att:/city+40, att:/armored+20",
"Void legion": "One mind, many hands | def:/beside+30, att:/city+25",
"Singularity lancers": "Nothing rides past | att:/mounted+50, def:/open+20",
"Quasar gunners": "Light older than you | att:/far+30, att:/armored+25",
"Phase riders": "Through the wall | att:/walls+25, att:/wounded+35",
"Titan": "The ground gives way | att:/fresh+20, def:/away+20",
"Worldbreaker": "Bends the wall away | att:/fort+45, att:/city+25",
"Quantum scouts": "In two places | r:sight+4, def:/alone+30",
"Phase submersible": "Between the waves | att:/ships+45, def:/alone+25",
"Leviathan": "The deep looks back | att:/city+35, def:/ships+30",
"Phase fighter": "Arrives before it leaves | att:/air+35, att:/stronger+20",
"Eclipse bomber": "Noon goes dark | att:/city+45, att:/massed+30",
"Powered infantry": "Servo assault | att:/city+20, def:/away+15",
"Orbital interceptor": "Scramble to orbit | att:/home+15, att:/wounded+20",
"Escort corvette": "Screen the fleet | def:/beside+30, att:/beside+10",
"Siege monitor": "Planetfall battery | att:/fort+40",
"Phase skirmisher": "Not where it was | def:/alone+30, att:/stronger+20",
"Heavy line ship": "Hold the line | def:/beside+15, att:/massed+15",
"Hunter-gatherer": "Old paths | att:/woods+15, hunt>food 2", "Scout": "Far sight | r:sight+1, def:/away+30", "Stone warrior": "First blood | att:/beside+10",
"Spear thrower": "Thrown spear | att:/far+20", "Spearmen": "Hedge of points | def:/mounted+20", "Archers": "High arc | att:/hills+15", "Galley": "Rowers' burst | att:/coast+15",
"Medjay": "Desert rangers | att:/desert+25, def:/home+15", "Companion": "Wedge charge | att:/open+20, att:/beside+10", "Mandekalu": "Guardians of gold | win>gold 15, def:/savannah+20", "Warak'aq": "Sling stones | att:/hills+30",
"Crossbowmen": "Repeating bow | att:/far+15, def:/walls+10", "Wa'a": "Double hull | r:heal+8, att:/ships+10", "Longship": "Shield row | att:/coast+25, win>gold 6", "Horse Archer": "Parthian shot | att:/wounded+25",
"Immortals": "Always ten thousand | r:heal+12, def:/beside+10", "Samurai": "One stroke | att:/fresh+25", "Eagle warrior": "Flower war | att:/wounded+15, win>people 1", "Holkan": "Jungle ambush | att:/woods+30", "Ta-Seti archers": "Eye breakers | att:/open+20, att:/armored+15",
"Axemen": "Bronze edge | att:/hills+15, def:/beside+10", "Line infantry": "Bayonet charge | att:/hurt+25, def:/beside+10", "Pike and shot": "Muskets among pikes | def:/mounted+35, att:/open+10",
"Kinetic lance": "Rods from orbit | att:/fort+45", "Plasma torpedo": "White fire | att:/armored+40", "Singularity missile": "A hole in the sky | att:/city+45",
"Swordsmen": "Shield and short blade | att:/beside+10, def:/beside+10", 
 "Legion": "Testudo | def:/city+10, def:/beside+20", "Catapult": "Stone throw | att:/fort+10", "Frigate": "Raking fire | att:/ships+15", "Musketeers": "Volley by rank | att:/beside+15",
"Missile": "Ballistic arc | att:/fort+20", "Tank": "Breakthrough | att:/fort+15, att:/open+10", "Air wing": "Close support | att:/beside+20", "Atomic bomb": "Second sun | att:/city+25", "Nuclear missile": "Deterrent | att:/city+40",
"Orbital fleet": "High ground | att:/far+15", "Chariot": "Scythed wheels | att:/open+15", "Horsemen": "Quick hooves | att:/wounded+15", "Knights": "Couched lance | att:/fresh+20", "Trebuchet": "Counterweight | att:/walls+20",
"Cannon": "Wall breaker | att:/fort+15, att:/walls+10", "Galleon": "Broadside | att:/far+10, att:/coast+10", "Ironclad": "Iron ram | def:/ships+25", "Riflemen": "Skirmish line | def:/hills+20", "Artillery": "Creeping barrage | att:/beside+15, att:/fort+10",
"Infantry": "Dug in | def:/home+20", "Destroyer": "Sub hunter | att:/ships+25", "Jet fighter": "Scramble | def:/home+30", "Submarine": "Silent running | att:/fresh+20", "Mech infantry": "Battle bus | att:/city+15, def:/open+10", 
"Continental": "Winter soldiers | def:/snow+25, att:/home+15", "Paladin": "Oath of the peers | att:/faith+20, def:/beside+10", "Mamluk": "Bought young | r:heal+6, att:/desert+20", "Janissary": "Night assault | att:/night+30, att:/city+10",
"Mansabdar": "Rank of ten thousand | att:/massed+20", "Llanero": "Plains and passes | att:/savannah+20, att:/hills+15", "Cossack": "Across the steppe | att:/snow+20, att:/wounded+15", "Carbantos": "Leap to fight | att:/fresh+15, def:/away+15", "Hwacha": "Two hundred arrows | att:/massed+15, att:/field+20", "Jong": "Four-layered hull | def:+20",
"Mohawk warrior": "Forest shadows | att:/woods+25, def:/woods+15", "Imbangala": "War camp | r:heal+8, att:/larger+15", "Bucellarii": "Biscuit-eaters | att:/far+15, def:/walls+20", "Potsdam Giants": "Six foot tall | att:/massed+15, def:/open+15", "Conquistador": "Allies of the enemy | att:/larger+25", "Ghulam": "Feigned retreat | def:/away+15, att:/open+15",
"Nim warrior": "Axe of Agade | att:/walls+15, att:/field+10", "Siege tower": "Over the wall | att:/walls+35", "War cart": "Onager team | att:/open+25", "Kasir guard": "Under the lions | def:/walls+30", "Ballista elephant": "Bolt from the back | att:/far+20, def:/wet+15", "Toa": "Haka | att:/fresh+20, def:/hills+15", "Redum": "Land for service | def:/home+20, def:/river+15", "Khepesh chariot": "Kadesh wheel | att:/desert+15, att:/larger+15", "Paralos": "Periplous | att:/ships+30",
"Camel archer": "Smell of camels | att:/mounted+20, att:/desert+15", "Argive hoplite": "Duel of champions | def:/beside+25, att:/alone+15", "Gurkha": "Drawn kukri | att:/night+20, att:/hills+20", "Spartiate": "With it or on it | def:/alone+30, att:/beside+10", "Terracotta guard": "Row on row | def:/massed+20, att:/far+10", "Legio X Equestris": "Caesar's own | att:/away+20, def:/away+10", "Sarawit": "Highland lines | def:/hills+25", 
"Dragão": "Dismount and fire | att:/woods+15, def:/hills+15", "Hun raider": "Storm of arrows | win>gold 10, att:/open+15", "Caravela redonda": "Into the wind | r:sight+2, def:/away+20", "Comanche rider": "Under the neck | def:/open+25, att:/savannah+20", "Iron Brigade": "Black hats | def:/larger+25, att:/hurt+20", "Sparabara": "Wicker wall | def:/far+30, def:/beside+15", "Qauchin": "Emir's household | att:/city+20, att:/fresh+10", "Grenzer": "Border watch | def:/hills+15, def:/woods+20", "Ashvapati": "Lord of horses | att:/massed+15, att:/far+10", "Sangara": "Monsoon crew | att:/coast+20, r:heal+5",
"Khevsur": "Chain and blood oath | def:/alone+20, def:/hills+20", "Winged hussar": "Wings behind the saddle | att:/fresh+30, att:/larger+10", "Songhai lancer": "Quilted charge | att:/river+25", "Hakkapeliitta": "Cut them down | att:/snow+20, att:/fresh+15", "Huscarl": "Two-handed axe | att:/armored+20, def:/walls+15", "Chang suek": "Duel on elephants | att:/mounted+30", "Loricatus": "Mail to the knee | def:/fresh+25", "Íjász": "Loose and turn | att:/far+20, def:/open+10", "Norman knight": "Charge uphill | att:/hills+20, att:/walls+15", "Saadi arquebusier": "Desert march | att:/desert+20, def:/desert+20",
"Colorado": "Last to leave | def:/hurt+30, att:/hurt+15", "Gibborim": "The mighty men | att:/stronger+30", "Watergeus": "Sea beggars | att:/ships+15, att:/night+20", "Praetorian": "Double pay | def:/home+20, att:/home+15", "War elephant": "Trample | att:/fresh+15, att:/mounted+15", "Keshig": "Day guard, night guard | def:/night+30, att:/open+15", "Ship of the line": "Hold the line | att:/beside+20, def:/massed+15", "Impi": "Chest and horns | att:/massed+25", "Old Guard": "They grumble and follow | def:/hurt+20, att:/massed+15", "Star cruiser": "Lance battery | att:/armored+25, att:/far+10",
"Cataphract": "Iron horses | def:/far+25", "Pikemen": "Push of pike | def:/mounted+30, att:/beside+10", "Anti-tank gun": "Wait for the flank | att:/armored+35", "Missile team": "Fire and forget | att:/armored+25, def:/woods+15", "Battle tank": "Fire on the move | att:/open+20, def:/armored+15", "Helicopter": "Pop up | att:/armored+20, def:/city+10", "Rocket artillery": "Grid square | att:/massed+20, att:/far+10", "Battleship": "Sixteen inches | att:/coast+30", "Bomber": "Carpet | att:/city+20", "Cruise missile": "Through the window | att:/fort+30",
"Knight Templar": "Non nobis | att:/away+15, win>gold 6", "Hospitaller": "Serve the sick | def:/walls+20", "Warrior monk": "Empty hand | att:/alone+20", "Sōhei": "Mountain temple | def:/hills+15, att:/faith+10", "Ghazi": "Frontier faith | att:/heretic+20", "Zealot": "No master but God | att:/larger+20", "Nihang": "Fearless blue | def:/hurt+25", "Druid": "Mistletoe | r:heal+5, def:/woods+20"}

## Promotions: [who may take it, what it does]. Three are offered at each new level.
const PROMOTIONS = {
"Shock": [["melee", "mounted"], "att:/open+20"], "Woodcraft": [["melee", "shot", "recon", "spear"], "att:/woods+20, def:/woods+20"], "Mountaineer": [["melee", "shot", "recon", "spear", "siege"], "att:/hills+20, def:/hills+20"],
"Shield wall": [["melee", "spear"], "def:/beside+20"], "Stormers": [["melee", "siege", "ships", "air"], "att:/city+20, win>gold 5"], "Volley": [["shot", "siege", "ships"], "att:/far+12, att:/field+8"], "Skirmishers": [["shot", "recon", "mounted"], "r:step+1"],
"Longshot": [["siege", "shot"], "r:range+1"], "Barding": [["mounted"], "def:/far+25, def:/fresh+5"], "Pursuit": [["mounted", "air", "ships"], "att:/wounded+25, win>heal 1"], "Braced": [["spear"], "def:/mounted+40"], "Boarders": [["ships"], "att:/ships+20, win>gold 10"],
"Hull plates": [["ships"], "def:/ships+15, def:+10"], "Pathfinders": [["ships", "recon"], "r:step+1, r:sight+1"], "Aces": [["air"], "att:/field+20"], "Bomb sights": [["air"], "att:/fort+25"], "Drop troops": [["space"], "att:/fort+20, def:/away+10"],
"Field medics": [["any"], "r:heal+7"], "Foragers": [["melee", "shot", "mounted", "spear", "recon", "siege"], "r:forage+2, win>food 4"],
"Night fighters": [["melee", "shot", "recon", "armor"], "att:/night+35"], "Last stand": [["melee", "spear"], "def:/hurt+35"], "Lone wolf": [["recon", "mounted", "melee"], "att:/alone+20, def:/alone+15"], "Band of brothers": [["melee", "shot", "spear"], "att:/massed+15, def:/massed+10"],
"Headhunters": [["melee", "mounted"], "win>honor 6"], "Plunderers": [["melee", "mounted", "ships"], "win>gold 18"], "Giant slayers": [["melee", "spear", "shot"], "att:/stronger+25"], "Can openers": [["spear", "siege", "shot", "air"], "att:/armored+30"],
"Amphibious": [["melee", "ships", "spear"], "att:/coast+20"], "Riverborn": [["melee", "shot", "mounted"], "att:/river+20, def:/river+15"], "Dune striders": [["mounted", "shot", "melee"], "att:/desert+25, def:/desert+15"], "Frost hardened": [["melee", "shot", "mounted", "armor"], "att:/snow+20, def:/snow+20"], "Marsh stalkers": [["recon", "shot", "melee"], "att:/wet+30"],
"Homeguard": [["melee", "spear", "shot", "siege"], "def:/home+25"], "Far campaigners": [["melee", "mounted", "shot", "armor"], "att:/away+15"], "Scalers": [["melee", "spear"], "att:/walls+25, att:/fort+5"], "Crusaders' vow": [["melee", "mounted", "holy"], "att:/heretic+25"], "Counter-battery": [["siege", "ships"], "def:/far+15, att:/far+10"], "Dawn attack": [["mounted", "air", "melee"], "att:/dawn+35"], "Iron nerve": [["armor", "mounted", "spear"], "def:/fresh+20"]}

const STAGES = ["Theater", "Museum", "Playhouse", "Hermitage", "Odeon", "Salon", "Monument", "Amphitheater", "Broadcast tower", "Ballcourt", "Rostra"]

## Discoveries. These take the place of the old flat yields.
const TECHS = {
"Hunting & Gathering": "food/game=1, hunt>food 2", "Stone Tools": "prod/quarry=1, r:pow+1", "Fire": "food/forest3=1, health+2", "Language": "cult/cultures=1, r:pow+1", "Shelter": "happy+2, health+2@winter", "Music": "happy/song=1, cult+1@night", "Seafaring": "food/shallow3=1", "Ritual": "cult+1, happy+1@fullmoon", "Trade": "gold/lux=1, r:routes+1",
"Fishing": "food/fish=1, food/boats=1", "Cave Art": "cult/hills3=1, cult/dig=1", "Domestication": "food/herd=1", "Pottery": "food/river3=1, food/built3=1", "Animism": "cult/wild3=1, health/wild3=1",
"Construction": "prod/built3=1, armor+4", "Agriculture": "food/farm3=1", "Shamanism": "health/jungle3=1, r:heal+2", "Animal Husbandry": "food/pasture3=1, prod/pasture3=1",
"Calendar": "food+1@spring, food+2@autumn", "Hierarchy": "loyal+1, prod+1@cap", "Metallurgy": "prod/metal=1", "Herblism": "health/woods3=1, r:heal+2", "Wheel": "gold/road3=1, att:mounted+3", "Ancestor Worship": "loyal+2, cult/stones=1", "Mythology": "cult/natural=1, camp>honor 5",
"Masonry": "armor+8, prod/stone=1", "Bronze": "r:pow+1, att:spear+4", "Government": "sci+1@cap, crime+2", "Sailing": "gold/ports=1, move:ships+1", "Horseriding": "att:mounted/open+6, prod/herd=1", "Writing": "sci/book=1, sci+1", "Religion": "cult/temple=1, faith+1", "Literature": "cult/book=1, sci/works=1", "Laws": "crime+4, loyal+1", "Currency": "gold/routes=1, gold+1",
"Sculpture": "cult/stone=1, prod/works=1", "Geometry": "cost:wonder-3, sci/wonders=1", "Philosophy": "sci/faiths=1, happy+1@peace", "Drama": "cult/stage=1", "Medicine": "health+4, r:heal+3", "Engineering": "cost:infra-5, prod/road3=1", "Iron": "r:pow+2, prod/mine3=1", "Glassmaking": "gold/desert3=1, sci/temple=1",
"Paper": "sci/book=1, gold/book=1", "Theology": "cult/temple=1, faith+1@faith", "Algebra": "sci/shop=1, gold/school=1", "Machines": "prod/mill=1, att:siege+4", "Stirrup": "att:mounted+6, def:mounted+4", "Alchemy": "sci/metal=1, gold/metal=1",
"Theater": "cult/stage=1, happy/stage=1", "Architecture": "cost:wonder-4, cult/built3=1", "Zero": "sci/school=1, gold+1", "Gunpowder": "att:gun+5, r:pow+1", "Compass": "move:ships+1, gold/deep3=1, sci/ports=1, r:searchlight+1",
"Diplomacy": "gold/friends=1, r:votes+2", "Anatomy": "health+4, cult/paint=1", "Banking": "gold/shop=2, gold%3@rich", "Scholasticism": "sci/temple=1, sci/school=1", "Painting": "cult/paint=1, tour/paint=1", "Astronomy": "sci+2@night, eclipse>third 1", "Printing Press": "sci/book=2, tech>honor 1", "Cartography": "gold/ports=1, found>chart 3",
"Newspapers": "cult/pop3=1, loyal+1", "Scientific Method": "sci/school=1, sci%2", "Classical Physics": "att:siege/far+6, sci/works_=1", "Stocks": "gold/routes=1, gold/works_=1", "Zoology": "sci/game=1, tour/pasture3=1", "Chemistry": "prod/works_=1, food/farm3=1", "Photography": "tour/natural=2, cult/dig=1", "Botany": "food/plant=1, sci/jungle3=1", "Electromagnetism": "sci/metal=1, prod+1@big",
"Astrophysics": "sci+3@night, sci/skies=2", "Sociology": "happy/cultures=1, cult/cultures=1", "Steam Engine": "prod/works_=1, move:ships+1", "Steel": "r:pow+2, armor+10", "Biology": "health+4, sci/wild3=1", "Quantum Mechanics": "sci/school=1, sci/power=1", "Electricity": "prod/shop=1, gold/stage=1", "Geology": "prod/hills3=1, sci/peaks=1", "Archeology": "cult/dig=2, sci/dig=2", "Nuclear Physics": "prod/power=2, att:air+5", "Petroleum": "gold/power=2, att:armor+5", "Mechanization": "food/farm3=1, cost:land-4", "Pharmacology": "health+6, gold/pop3=1", "Telecommunications": "gold/towns=1, loyal+2", "Internal Combustion": "move:armor+1, gold/road3=1", "Aviation": "att:air+6, tour+2",
"Fiat Currency": "gold%5, loyal/shop=1", "Television": "cult/pop3=1, happy/stage=1", "Materials Science": "armor/works_=4, prod/metal=1", "Jet Engine": "att:air/fresh+8, gold/shop=1", "Computers": "sci%5, sci/shop=1", "Lasers": "def:all/walls+6, sci/works_=1", "Automation": "prod%5, prod/built3=1", "Internet": "sci/friends=1, sci/cultures=1", "Rocketry": "att:siege/fort+8, r:space%+5", "Ecology": "health/wild=1, food/wet3=1", "Global Positioning": "r:sight+1, move:recon+1", "Renewble Energy": "clean+25, prod/windmill=2", "Social Media": "cult/friends=2, crime-2", "Artificial Intelligence": "sci%6, r:agents+1",
"Quantum Computing": "sci%8, crime+6", "Megastructural Engineering": "cost:wonder-8, build+5", "Genetic Engineering": "food%6, xp+1", "Reusable Heavy-Lift Spacecraft": "r:space%+10, gold/projects=3", "Artificial Gravity": "att:space+6, health/worlds=3", "Cryptocurrency": "gold%8@night, gold/power=1", "Nueral Chip": "sci/pop=1, happy+1", "Regenerative Medicine": "r:heal+10, health+8", "Stellar Constitution": "loyal+2, r:votes+1", "Fusion Power": "prod%8, prod/power=3", "Antimatter": "att:space/fort+10, r:space%+6", "Nanobots": "mend+4, prod/built=1", "Neural Web": "sci/towns=1, loyal+3", "Climate Control": "r:calm+1, r:rain+1", "Engineered Biospheres": "food/worlds=5, health+6", "Planetary Engineering": "food%8, food/desert3=1", "Transhumanism": "happy+4, sci%5@peace",
"Dark Energy": "sci%10@newmoon, move:space+1", "Space Navigation": "move:space+1, gold/worlds=5", "Interstellar Propulsion": "r:space%+10, att:space/fresh+10", "Stellar Megastructures": "prod/worlds=6, cost:wonder-10", "Superintelligent Systems": "sci%12, tech>honor 5", "Galactic Charter": "r:votes+3, cult/worlds=2", "Stellar Engineering Science": "prod%12, prod/skies=2", "Black Hole Singularity": "sci/worlds=8, att:space+10",
"Technological Singularity": "sci%20, prod%10", "Big Bang Singularity": "prod%20, food%10", "Universal Consciousness": "happy+15, cult%20", "Universal Law": "crime+30, loyal+3"}

const GOVS = {
"Chiefdom": "The hunt feeds all | hunt>food 4, win>loyal 2, draw-3", "Council of elders": "The old remember | sci/cultures=1, loyal+3", "Egalitarian band": "Nobody eats alone | happy+4, health+3, draw+3",
"Autocracy": "One voice, one will | prod/built3=1, win>loyal 3, draw-6", "Oligarchy": "The best families | gold/ports=2, prod/shop=1, gold+2@colony", "Democracy": "Every citizen in the square | cult/stage=1, happy+4, draw+6",
"Monarchy": "Crown and court | ^gold+6, ^cult+3, draw-3, loyal+1@colony", "Merchant league": "Counting houses rule | gold/routes=1, gold/ports=1, draw+6, r:lane%+25", "Theocracy": "God's own state | food/temple=2, faith+2, loyal+1@colony",
"Fascism": "The trains are said to run on time | prod/works_=3, crime+6, draw-14", "Communism": "The party plans for everyone | prod/shop=2, sci/school=1, draw-8", "Republic": "By the people | happy+6, great>honor 15, draw+10",
"Technocracy": "Whoever knows, decides | prod/worlds=8, r:space%+10, draw-4", "Corporatocracy": "Citizens are shareholders | gold/worlds=8, move:space+1, gold+6@colony", "Digital democracy": "Every thought a vote | happy+12, cult/worlds=4, draw+12"}

const POLICIES = {
"Guest right": "draw+6, sci/cultures=1", "Closed gates": "loyal+1, guard+4", "Colonial charters": "loyal+2@colony, draw+8@colony, cost:settler-20", "Mercantilism": "gold+3@colony, r:carry+2",
"Open door": "draw+8, prod/cultures=1", "Passport control": "loyal+1, crime+4",
"Granaries": "food/river3=1, lost>food 20", "Storytelling": "cult+1@night, happy/book=1", "Apprentices": "prod/built3=1, build>honor 1", "Conscription": "cost:melee-8, att:melee/home+8", "Poetry": "cult/book=1, win>honor 2", "Tithes": "gold/temple=1, faith+1, loyal+1@colony", "Code of law": "crime+6, gold/wall=1",
"Academies": "sci/school=1, great>third 1", "Supply depots": "def:all/away+10, r:heal+4, r:carry+2", "Guild charters": "gold/works_=1, prod/lux=1, r:lane%+20", "Free trade": "route>gold 25, gold/friends=1, r:routes+1, r:hear%+15", "Patronage": "work>honor 15, cult/works=1", "Standing army": "xp+2, prod/guards=1", "Public schools": "sci/pop3=1, loyal/school=1",
"Factory acts": "health/works_=2, prod/works_=1, draw+3", "Public health": "food/pop3=1, mend+2, draw+4", "Social insurance": "happy+6, lost>loyal 5, draw+8", "Mass media": "tour/stage=2, loyal+4, r:hear%+15", "Open data": "tech>third 1, sci/friends=1, r:hear%+35", "Automation dividend": "gold/power=2, happy+3@rich, draw+6", "Space mobilization": "r:space%+12, prod/projects=2",
"Ancestor rites": "cult+1@winter, lost>loyal 3",
"Court astrologers": "sci+1@fullmoon, eclipse>honor 6",
"Tax rolls": "gold/pop=1",
"Epic tradition": "cult/stage=1, win>honor 1",
"Land survey": "prod/hills3=1, gold/road3=1, prod+2@colony",
"Civil service": "loyal+2, sci/towns=1, gold+2@colony",
"Bookkeeping": "gold/lux=1, route>gold 10, r:hold%+20",
"Place-value reckoning": "sci/road3=1",
"Resident embassies": "gold/friends=1, sci/friends=1, r:hear%+25",
"Surgeons' guild": "mend+4",
"Free press": "cult/school=1, happy+2, draw+5, r:hear%+20",
"Fertilizer bounty": "food/grass=1",
"Laws of war": "loyal+3@war, happy+2@war, draw+3",
"Selective breeding": "food/pasture=1, food/herd=1",
"Physics institutes": "sci/works_=2",
"Vitamin program": "food/pop3=1, health/school=1",
"Cold chain": "food/fish=1, food+3@winter",
"Universal service": "happy/works_=1, gold/towns=1, draw+3",
"Mental health care": "happy+5, mend+1, draw+3",
"Early warning": "r:ward%+25",
"Influencer culture": "tour/works_=2, happy/stage=1, draw+6",
"Machine planning": "prod/school=2, sci/works_=1, r:lane%+30",
"Common tongue": "cult/friends=2, gold/friends=1, draw+6, r:hear%+30",
"Designer crops": "food/tundra3=1, food/desert3=1",
"Regrowth clinics": "mend+8, r:heal+6",
"Cybernetic planning": "prod/pop=1, prod/towns=1",
"Shared dreams": "cult/pop=1, happy+3@night",
"Bodily freedom": "att:all/fresh+10, health/pop=1",
"Oracle engines": "tech>third 2, sci/pop=1",
"Planetary stewardship": "clean+20, food/wild=1", "Stellar doctrine": "att:space+12, sci/worlds=3",
"Free ports": "gold/routes=1, route>gold 40, r:hold%+25, r:hear%+15",
"Schools under glass": "sci/worlds=1, sci/school=1",
"Orbital drill": "xp+3, move:space+1",
"Oxygen rights": "happy+4, food/worlds=1",
"The long letters": "cult/book=1, happy+2",
"Patron stars": "work>honor 25, tour/works=1",
"War against silence": "def:all+10, win>honor 6",
"Filament tithe": "gold/worlds=2, faith+1",
"Shared memory": "tech>third 1, sci/book=1",
"The common dream": "happy+8, cult+2@night"}

## Traditions: "Kind age". Each card carries one bonus for good...
const TRADS = {
"Agrarian 0": "food/game=1", "Agrarian 1": "food/grass3=1", "Agrarian 2": "food+3@autumn", "Agrarian 3": "food/forest3=1", "Agrarian 4": "gold/herd=1", "Agrarian 5": "food/farm3=1, health+1", "Agrarian 6": "food%6", "Agrarian 7": "gold/plant=2", "Agrarian 8": "sci/farm3=1", "Agrarian 9": "food/river3=2", "Agrarian 10": "found>people 1", "Agrarian 11": "food+6@big", "Agrarian 12": "food+8@winter", "Agrarian 13": "food/worlds=5", "Agrarian 14": "food%15",
"Scientific 0": "sci/quarry=1", "Scientific 1": "sci/road3=1, cult+1", "Scientific 2": "sci+2@river", "Scientific 3": "sci/towns=1", "Scientific 4": "sci+3@night", "Scientific 5": "sci/faiths=1", "Scientific 6": "sci/book=1", "Scientific 7": "sci/temple=2", "Scientific 8": "sci/ports=1", "Scientific 9": "sci/peaks=1", "Scientific 10": "tech>prod 15", "Scientific 11": "sci/allies=2", "Scientific 12": "sci%8@cap", "Scientific 13": "sci/dig=2", "Scientific 14": "sci%15@peace",
"Coastal 0": "food/lake=1", "Coastal 1": "food/fish=2", "Coastal 2": "gold/shallow3=1", "Coastal 3": "cult/ports=1", "Coastal 4": "r:searchlight+1", "Coastal 5": "att:ships+10", "Coastal 6": "def:all/coast+12", "Coastal 7": "gold/ports=1", "Coastal 8": "gold/deep3=1", "Coastal 9": "prod/deep3=1", "Coastal 10": "gold/routes=1", "Coastal 11": "gold+8@coast", "Coastal 12": "prod/ships=1", "Coastal 13": "move:space+1", "Coastal 14": "food/sea=2",
"Pastoral 0": "food/savannah3=1", "Pastoral 1": "att:mounted+6", "Pastoral 2": "health+3@cold", "Pastoral 3": "gold/herd=2", "Pastoral 4": "att:mounted/open+10", "Pastoral 5": "cost:mounted-12", "Pastoral 6": "food/hills3=1", "Pastoral 7": "gold/pasture3=2", "Pastoral 8": "food/pasture3=2", "Pastoral 9": "prod/herd=2", "Pastoral 10": "food/desert3=1", "Pastoral 11": "food/grass=1, health+1", "Pastoral 12": "health/wild3=2", "Pastoral 13": "food/worlds=4", "Pastoral 14": "food/herd=4",
"Military 0": "att:spear+6", "Military 1": "att:all/fresh+6", "Military 2": "def:melee/beside+10", "Military 3": "att:melee/beside+8", "Military 4": "att:mounted/beside+10", "Military 5": "prod/guards=1", "Military 6": "att:mounted/heretic+15", "Military 7": "win>gold 9", "Military 8": "xp+3", "Military 9": "att:siege/massed+15", "Military 10": "cost:land-15", "Military 11": "att:armor/beside+15", "Military 12": "att:land/away+12", "Military 13": "att:space/massed+20", "Military 14": "att:all+15",
"Economic 0": "gold/friends=1", "Economic 1": "gold/shore3=1", "Economic 2": "gold/pop3=1", "Economic 3": "gold/routes=1, happy+1", "Economic 4": "gold/shop=2", "Economic 5": "gold/temple=2", "Economic 6": "gold/lux=2", "Economic 7": "gold/works_=2", "Economic 8": "gold/book=1", "Economic 9": "gold/ships=1", "Economic 10": "gold/shop=2, happy+1", "Economic 11": "gold/cultures=2", "Economic 12": "gold+12@fullmoon", "Economic 13": "gold%12@rich", "Economic 14": "gold/worlds=10",
"Productive 0": "prod/quarry=1", "Productive 1": "gold/fish=1", "Productive 2": "prod+2@river", "Productive 3": "prod/metal=1, armor+2", "Productive 4": "prod/mine3=1", "Productive 5": "prod/metal=2", "Productive 6": "cost:walls-20", "Productive 7": "prod/shop=1", "Productive 8": "prod/works=1", "Productive 9": "prod/works_=1", "Productive 10": "army+6", "Productive 11": "prod/pop=1", "Productive 12": "prod/projects=2", "Productive 13": "prod/worlds=5", "Productive 14": "prod%15",
"Religious 0": "cult/hills3=1", "Religious 1": "cult/peaks=1", "Religious 2": "cult/stones=2", "Religious 3": "cult/temple=2", "Religious 4": "happy+3@night", "Religious 5": "sci/temple=1", "Religious 6": "gold+2@faith", "Religious 7": "cult/relic=2", "Religious 8": "sci+3@faith", "Religious 9": "happy+5@faith", "Religious 10": "r:zeal+2", "Religious 11": "loyal+6", "Religious 12": "cult/projects=1", "Religious 13": "cult/worlds=3", "Religious 14": "cult%15@faith",
"Cultural 0": "happy/stones=1", "Cultural 1": "happy+1@small", "Cultural 2": "cult+1@small", "Cultural 3": "happy/stage=1", "Cultural 4": "cult/book=1", "Cultural 5": "happy/stage=2", "Cultural 6": "cult/book=1, sci+1", "Cultural 7": "cult/song=2", "Cultural 8": "happy/song=2", "Cultural 9": "tour/paint=2", "Cultural 10": "tour/song=2", "Cultural 11": "tour/works=1, cult+1", "Cultural 12": "tour/wonders=2", "Cultural 13": "happy/worlds=3", "Cultural 14": "cult%18",
"Diplomatic 0": "happy/friends=1", "Diplomatic 1": "health+2@peace", "Diplomatic 2": "loyal+3@peace", "Diplomatic 3": "r:favor+3", "Diplomatic 4": "peace>gold 10", "Diplomatic 5": "vassal>honor 15", "Diplomatic 6": "draw+4", "Diplomatic 7": "cult/allies=1", "Diplomatic 8": "gold/states=2", "Diplomatic 9": "r:tribute+1", "Diplomatic 10": "r:votes+1", "Diplomatic 11": "prod/allies=2", "Diplomatic 12": "gold/allies=4", "Diplomatic 13": "sci/friends=1", "Diplomatic 14": "r:votes+2, loyal+4"}
## ... and one that lasts as long as the age it belongs to.
const TRADS_NOW = {
"Agrarian 0": "food/game=2", "Agrarian 1": "food/grass3=2", "Agrarian 2": "food+4@autumn", "Agrarian 3": "found>food 12", "Agrarian 4": "food/river3=2, health+1", "Agrarian 5": "food/farm3=2", "Agrarian 6": "food%12", "Agrarian 7": "happy/plant=2", "Agrarian 8": "food/plant=2", "Agrarian 9": "food/hills3=2", "Agrarian 10": "prod/farm=1", "Agrarian 11": "food/farm3=3", "Agrarian 12": "health/farm=2", "Agrarian 13": "food%20@big", "Agrarian 14": "food/pop=2",
"Scientific 0": "sci/stones=1", "Scientific 1": "sci+2@small", "Scientific 2": "sci+3@river", "Scientific 3": "sci/hills3=2", "Scientific 4": "sci+6@night", "Scientific 5": "sci+3@peace", "Scientific 6": "sci/temple=2, cult+1", "Scientific 7": "sci/school=3", "Scientific 8": "sci/shore=1", "Scientific 9": "sci/peaks=2", "Scientific 10": "sci/works_=3", "Scientific 11": "sci/cultures=4", "Scientific 12": "sci%15@cap", "Scientific 13": "sci/relic=4", "Scientific 14": "sci%25",
"Coastal 0": "food/lake=2", "Coastal 1": "food/fish=3", "Coastal 2": "food/shallow3=1, health+1", "Coastal 3": "cult/shore3=1", "Coastal 4": "gold/shallow3=2", "Coastal 5": "att:ships+20", "Coastal 6": "def:ships+20", "Coastal 7": "gold/ports=3", "Coastal 8": "gold/deep3=2, food+2@colony", "Coastal 9": "att:ships/far+25, loyal+1@colony", "Coastal 10": "gold/ports=4", "Coastal 11": "gold+15@coast", "Coastal 12": "prod/ships=2", "Coastal 13": "move:space+2", "Coastal 14": "food/sea=3",
"Pastoral 0": "food/savannah3=2", "Pastoral 1": "prod/pasture3=2", "Pastoral 2": "r:march+2", "Pastoral 3": "gold/herd=3", "Pastoral 4": "att:mounted/open+20", "Pastoral 5": "cost:mounted-25", "Pastoral 6": "food/peaks=2", "Pastoral 7": "gold/pasture3=3", "Pastoral 8": "food/pasture3=3", "Pastoral 9": "prod/herd=3", "Pastoral 10": "food/desert3=2", "Pastoral 11": "food/grass=2", "Pastoral 12": "health/wild3=3", "Pastoral 13": "happy/worlds=4", "Pastoral 14": "food/herd=6",
"Military 0": "att:spear+15", "Military 1": "att:all/fresh+12", "Military 2": "def:melee/beside+20", "Military 3": "att:melee/beside+18", "Military 4": "att:mounted/beside+20", "Military 5": "prod/guards=2", "Military 6": "att:mounted+18", "Military 7": "win>gold 25", "Military 8": "xp+6", "Military 9": "att:siege+25", "Military 10": "cost:land-25", "Military 11": "att:armor+20", "Military 12": "att:land/away+20", "Military 13": "att:space+25", "Military 14": "att:all+25",
"Economic 0": "gold/friends=2", "Economic 1": "gold/shore3=2", "Economic 2": "gold/pop3=2", "Economic 3": "gold/routes=3", "Economic 4": "gold/shop=3", "Economic 5": "gold/temple=3", "Economic 6": "gold/lux=3", "Economic 7": "gold/works_=4", "Economic 8": "gold%12, r:hold%+15", "Economic 9": "gold/ships=2, gold+3@colony", "Economic 10": "gold/shop=5, r:lend%+25", "Economic 11": "gold/cultures=4", "Economic 12": "gold/projects=4", "Economic 13": "gold%20@rich", "Economic 14": "gold/worlds=15",
"Productive 0": "prod/quarry=2", "Productive 1": "prod/pop3=1", "Productive 2": "prod+4@river", "Productive 3": "prod/metal=2, armor+2", "Productive 4": "prod/mine3=2", "Productive 5": "army+12", "Productive 6": "cost:walls-40", "Productive 7": "prod/shop=2", "Productive 8": "prod/works=2", "Productive 9": "prod/works_=3", "Productive 10": "build+10", "Productive 11": "prod/pop=2", "Productive 12": "prod/projects=4", "Productive 13": "prod/worlds=8", "Productive 14": "prod%25",
"Religious 0": "cult/hills3=2", "Religious 1": "cult/peaks=2", "Religious 2": "cult/stones=3", "Religious 3": "cult/temple=3", "Religious 4": "happy+6@night", "Religious 5": "faith+3", "Religious 6": "r:zeal+3", "Religious 7": "cult/relic=3", "Religious 8": "convert>honor 8", "Religious 9": "happy+8@faith", "Religious 10": "health+8@faith", "Religious 11": "happy/faiths=3", "Religious 12": "cult/projects=2", "Religious 13": "cult/worlds=5", "Religious 14": "cult%30@faith",
"Cultural 0": "happy/stones=2", "Cultural 1": "happy+2@small", "Cultural 2": "cult+2@small", "Cultural 3": "cult/stage=2", "Cultural 4": "cult/book=2", "Cultural 5": "happy/stage=3", "Cultural 6": "cult/book=2, happy+1", "Cultural 7": "cult/song=3", "Cultural 8": "happy/song=3", "Cultural 9": "cult/paint=3", "Cultural 10": "tour/song=3", "Cultural 11": "tour/stage=3", "Cultural 12": "cult/wonders=3", "Cultural 13": "cult/worlds=4", "Cultural 14": "cult%35",
"Diplomatic 0": "cult/friends=1", "Diplomatic 1": "happy+2@peace", "Diplomatic 2": "loyal+5@peace", "Diplomatic 3": "r:favor+6", "Diplomatic 4": "peace>gold 25", "Diplomatic 5": "vassal>honor 35", "Diplomatic 6": "draw+8, gold/states=1", "Diplomatic 7": "cult/allies=2", "Diplomatic 8": "gold/states=3", "Diplomatic 9": "r:tribute+2", "Diplomatic 10": "r:votes+3", "Diplomatic 11": "prod/allies=4", "Diplomatic 12": "gold/allies=8", "Diplomatic 13": "sci/friends=3", "Diplomatic 14": "r:votes+4, happy+4"}

## Beliefs count where the faith is followed.
const BELIEFS = {
"Pilgrim roads": "tour/faiths=1", "Sacred harvest": "food/farm3=1, health+2", "House of wisdom": "sci/book=1, cult+1", "House of mercy": "happy+4@faith", "Soldiers of light": "xp+4", "Great awakening": "convert>honor 10",
"World church": "cult/temple=2, loyal+1", "Kingdom of plenty": "food/herd=1, health+1", "Cosmic order": "sci/worlds=1", "Universal kinship": "loyal/cultures=2", "Last crusade": "win>honor 8", "Eternal peace": "happy+6@peace",
"Stewardship": "food/farm3=1, clean+5", "Pilgrimage": "gold/relic=2, tour/relic=2", "Ora et labora": "prod/temple=1, prod+1@winter", "River blessings": "health/river=1, food/flood=1", "Lord of the tides": "food/sea3=1, def:ships+10", "High places": "cult/peaks=1, def:all/hills+8", "Ancestor veneration": "cult/stones=1, loyal+4", "Ahimsa": "food/wild3=1, health+4@peace", "Ritual purity": "food/lake=1, happy+2@river",
"Caravans of faith": "gold/routes=1, route>faith 4", "Festival calendar": "fullmoon>honor 8, eclipse>people 1", "Almsgiving": "happy/shop=1, loyal+3@big", "Illumination": "sci/book=1, sci+2@night", "Tithe": "gold/pop3=1, happy+1", "Monastic scriptoria": "cult/book=1, work>third 1", "Divine craftsmen": "prod/works=1, build>faith 1", "Oracles and omens": "eclipse>idea 1, sci/natural=2", "Healing shrines": "health/temple=3, r:heal+2",
"Defender of the faith": "def:all/walls+15, armor+20", "Missionary zeal": "convert>honor 6, faith+3", "Cathedral builders": "cost:wonder-10, tour/temple=3", "Sabbath rest": "r:rest+1, happy/temple=2", "Sacred kingship": "^cult+4, loyal+2", "Holy war": "att:all/heretic+20, win>faith 2", "Warrior saints": "cost:holy-10, win>heal 2", "Urban ministry": "happy+6@big, crime+10@big", "Mystery rites": "cult+3@newmoon, cult+3@fullmoon", "Mandate of Heaven": "lost>honor 30, r:ward%+15", "Promised land": "cost:settler-30, found>people 1, draw+5"}

## What each great person leaves behind, for good.
const PEOPLE = {
"Imhotep": "health+4, cost:wonder-6", "al-Jazari": "prod/river3=1, sci/works_=1", "Leonardo da Vinci": "sci/paint=2, prod/book=1", "James Watt": "prod/works_=2", "Nikola Tesla": "prod/power=4, sci+3@night",
"Enheduanna": "cult/book=1, faith+1", "Abraham": "found>faith 4, food/herd=1", "Zoroaster": "cult+1@night, happy+3@faith", "Pythia": "fullmoon>third 1", "Laozi": "happy+4@peace, food/lake=1", "Mahavira": "health+5@peace, food/plant=1", "Buddha": "happy+5, cult/peaks=1", "Jesus": "food/fish=1, health+4@faith", "Nagarjuna": "sci/temple=2, cult+2", "Mani": "cult/faiths=1, cult/paint=1", "Muhammad": "gold/routes=1, crime+4@faith", "Adi Shankara": "sci+2@faith, faith+1@hills", "Kabir": "happy/faiths=2, cult/song=1", "Nanak": "food/temple=2, happy+3@big", "Martin Luther": "sci/book=1, faith+2@cold", "Teresa of Ávila": "health/temple=3, cult+2@walled",
"Florence Nightingale": "r:heal+8, health+5", "Mahatma Gandhi": "happy+8@peace, loyal+4@peace", "Nelson Mandela": "loyal/cultures=2, loyal+1",
"Hatshepsut": "gold/plant=1, gold/river3=1", "Marco Polo": "gold/routes=2", "Ibn Battuta": "gold/faiths=1, tour/towns=1", "Adam Smith": "gold%8, gold/works_=1",
"Sappho": "cult+2@coast, cult/song=1", "Herodotus": "sci/cultures=1, cult/dig=1", "Homer": "win>honor 5, cult+1@war", "Li Bai": "cult+3@fullmoon, happy/lake=1", "Murasaki Shikibu": "^cult+3, cult+1@spring", "Zhang Zeduan": "gold/river3=1, cult/shop=1", "Hildegard of Bingen": "health/plant=2, cult/song=1", "Rumi": "happy+4@night, cult+1@border", "Dante Alighieri": "cult/book=2, crime+4", "Sandro Botticelli": "cult/shore3=1, cult+2@spring", "Michelangelo": "cult/stone=2, cult/temple=2", "Miguel de Cervantes": "cult/windmill=2, gold/book=2", "William Shakespeare": "cult/stage=2, gold/stage=1", "Artemisia Gentileschi": "cult/paint=2, def:all/hurt+10", "Rembrandt": "cult/paint=1, cult+2@night", "Johannes Vermeer": "tour/paint=3, gold/paint=1", "Antonio Vivaldi": "food+2@spring, cult+2@winter", "Johann Sebastian Bach": "cult/song=2, sci/song=1", "Wolfgang Amadeus Mozart": "cult/song=1, happy/song=2", "Katsushika Hokusai": "cult/peaks=2, cult/sea3=1", "Ludwig van Beethoven": "cult/song=2, win>loyal 1", "Jane Austen": "happy+4@small, cult/book=1", "Frédéric Chopin": "cult+3@night, tour/song=2", "Leo Tolstoy": "food/farm3=1, cult+3@peace", "Claude Monet": "tour/lake=2, tour/river=1", "Pyotr Ilyich Tchaikovsky": "cult/stage=2, cult+3@winter", "Vincent van Gogh": "cult/farm=1, tour+4@night", "Gustav Klimt": "gold/paint=3, cult/metal=1", "Claude Debussy": "cult+4@fullmoon, tour/sea=1", "Scott Joplin": "gold/song=3, happy/shop=1", "Frida Kahlo": "cult/cultures=2, cult/jungle3=1",
"Sun Tzu": "att:all/fresh+8, def:all/hurt+8", "Hannibal": "att:elephant+20, att:land/hills+10", "Khalid ibn al-Walid": "att:mounted/desert+20, att:all/larger+8", "Joan of Arc": "att:all/faith+10, happy+4@war", "Themistocles": "att:ships/larger+15, prod/ports=1", "Zheng He": "gold/ships=1, r:searchlight+1", "Yi Sun-sin": "def:ships+25, att:ships/home+15", "Horatio Nelson": "att:ships/far+15, win>heal 3",
"Archimedes": "def:all/walls+12, sci+2@coast", "Hypatia": "sci/book=1, sci/stage=1", "Ibn Sina": "health+6, sci/school=1", "Isaac Newton": "sci%8, sci/farm3=1", "Ada Lovelace": "sci/works_=2, sci/song=2", "Marie Curie": "sci/mine3=2, sci/power=3", "Katherine Johnson": "sci/projects=4, r:space%+8",
"Zhang Qian": "gold/desert3=1, r:routes+1", "Magellan": "move:ships+1, food/deep3=1", "Sacagawea": "food/river3=1, move:recon+1", "Roald Amundsen": "food/ice=2, health+6@cold", "Neil Armstrong": "cult+3@fullmoon, tour/projects=3", "Yuri Gagarin": "r:space%+12, happy/projects=2", "Valentina Tereshkova": "prod/worlds=4, sci/skies=2", "Mae Jemison": "health/worlds=4, sci/cultures=2",
"Ines Okafor": "sci/worlds=2, tech>honor 4",
"Tomas Reyk": "cult/paint=1, happy+3@night",
"Suri Vale": "happy/song=2, loyal+1",
"Bao Lindqvist": "prod/worlds=2, cost:ships-8",
"Mara Adeyemi": "gold/worlds=2, route>gold 30",
"Brother Anselm Oyelaran": "faith+2, happy+4@faith",
"The Listener of the Belt": "sci+2@faith, faith+1@night",
"Leila Haddad": "loyal+2, happy/policies=1",
"Commodore Wren Castellan": "move:space+1, xp+2",
"Yuki Marsh": "food/worlds=1, r:space%+5",
"Oru-of-the-Ninth-Tide": "sci/shore=1, sci/book=1",
"Hask Tel Vennor": "tour/paint=2, cult+2",
"Quill": "happy/song=2, cult/peaks=1",
"Architect Dorn Uluru": "prod/hills3=2, build+8",
"Zhi Marrow": "gold/shop=2, gold+4",
"Seer Amaranth": "cult/temple=2, faith+2",
"The Pilgrim Ndiaye": "faith+3, food+3@faith",
"Chancellor Ivo Strand": "loyal+2, gold/friends=2",
"Fleetmother Krax": "att:all+4, xp+3",
"Pathfinder Senna Moreau": "move:space+1, food/worlds=1",
"The Archivist": "sci/book=3, tech>honor 10",
"Sorrel of Two Suns": "tour/works=2, cult+3",
"Echo Nine": "happy/song=3, cult+3@night",
"Vast Tamsin": "prod/works_=3, cost:wonder-10",
"The House of Osei": "gold/routes=2, gold/worlds=2",
"Last Prophet Ilhan": "faith+4, loyal+1",
"The Quiet One": "happy+6@peace, health/woods=1",
"Speaker Amina Rho": "loyal+3, sci/friends=2",
"Lord Admiral Thessaly": "att:all+6, win>honor 8",
"Wayfarer Juno Bright": "move:space+2, sci/worlds=1"}

## City states: what the one they are sworn to gains, beyond their gift each turn.
const STATES = {
"Tyre": "Purple sails | gold/ports=2, favor>gold 40", "Byblos": "Cedar and scroll | sci/book=1, prod/forest3=1", "Palmyra": "Bride of the desert | gold/desert=1, att:mounted/desert+15", "Argos": "Hera's shield | def:melee/beside+15, win>honor 4", "Dodona": "Leaves that speak | fullmoon>third 1, cult/forest3=1", "Bukhara": "The silk knot | gold/routes=2, sci/faiths=1",
"Kish": "First to sow | food/river=1, food/farm3=1", "Great Zimbabwe": "Dry stone kings | armor/quarry=6, prod/stone=2", "Rapa Nui": "Living faces | cult/shore=1, sci/sea3=1", "Nan Madol": "Built on the reef | food/shallow=1, prod/shallow3=1", "Ragusa": "Liberty is not sold | gold/friends=2, peace>gold 40", "Kathmandu": "Hidden valley | can:peaks, cult/temple=2",
"Hattusa": "Iron before anyone | cost:melee-10, prod/metal=2", "Caral": "City without walls | happy+6@peace, food+3@peace", "Cahokia": "Woodhenge | food/grass=1, eclipse>honor 25", "Armagh": "Island of scribes | cult/book=2, work>idea 1", "Beirut": "Mother of laws | crime+8, sci/policies=1", "Doha": "Divers' songs | gold/fish=2, cult/fish=1", "Durban": "Warm current | tour/shore3=2, happy+4@coast", "Havana": "Rumba until dawn | cult/song=2, gold/plant=2", "Kuala Lumpur": "Muddy confluence | prod/river=1, gold/cultures=2", "Nassau": "No prey, no pay | cost:ships-10, win>gold 6", "Algiers": "Tribute of the straits | cost:ships-10, gold/ports=2",
"La Paz": "Market of witches | food/peaks=2, gold/peaks=1",
"Valletta": "Stone against the sea | def:all/walls+12, armor/quarry=4", "Geneva": "Neutral ground | happy+3@peace, sci/friends=1", "Singapore": "Garden in the straits | gold/routes=1, health+2@coast", "Zanzibar": "Cloves on the wind | gold/lux=1, happy+1", "Maragheh": "Paper and stars | sci/school=1, gold/routes=1", "Venice": "Bride of the sea | gold/shallow=1, cult/works=1",
"Lhasa": "Above the snows | cult/peaks=1, health/peaks=1", "Tiwanaku": "Gate of the Sun | prod/quarry=1, cult/lake=1", "Reykjavik": "The old assembly | loyal+3, food/fish=1", "Panama": "Between two oceans | gold+1@coast, prod+1@coast", "Malacca": "Four harbour masters | gold/shop=1, happy/cultures=1", "Muscat": "Smoke and sail | cult/lux=1, gold/ports=1",
"Petra": "A mile of shadow | gold/desert=1, def:all/walls+10", "Hong Kong": "Fragrant harbour | gold/shop=1, sci+1@coast", "Timbuktu": "Salt, gold and ink | sci/book=1, gold/desert=1", "Mogadishu": "White city of the coast | gold/ports=1, happy+2@coast", "Novgorod": "The bell decides | gold/forest3=1, loyal+2", "Riga": "The amber shore | gold/shore3=1, cult/song=1", "Vilnius": "Iron wolf | crime+5, sci/cultures=1", "Monaco": "The Rock | def:all/walls+10, tour/lux=1", "Santiago": "Under the Andes | food/peaks=1, prod/peaks=1", "Benin City": "The great earthwork | armor+10, cult/wall=1", "Yerevan": "Seeds of the pomegranate | prod/stone=1, loyal+2", "Apia": "The circle of matai | happy+2, food/fish=1"}

## What a small power of the later roster lends its suzerain besides, written as a rule. Clans.STATES gives its words.
const CHARTERS = {
"Knights' hospital": "guard+6, health+4", "Watchmakers' guild": "sci+1, prod+1", "Free port": "gold+3@coast, food+1@coast", "Clove groves": "gold/plant=2, cult/plant=1", "Star tables": "sci%8", "Arsenal of the lagoon": "cost:ships-20, move:ships+1",
"Rooftop pilgrimage": "cult%8, happy+2", "Raised fields": "food/lake=2, food+1", "Deep heat": "prod+1, health+3", "Canal zone": "gold/routes=2, move:ships+1", "Harbour law": "gold/routes=1, gold/friends=1", "Monsoon pilots": "r:sea+2, gold+1@coast",
"Rose cisterns": "food+2@desert, health+2@desert", "Ticker tape": "gold%8", "Desert libraries": "sci/school=2", "Guest right": "gold/friends=2", "Town assembly": "loyal+4, happy+1", "Hanse privileges": "gold/shop=1, r:routes+1", "Statute of the realm": "sci/faiths=1, happy/faiths=1", "House odds": "gold+2@coast, tour+2@coast", "Valley vines": "gold/plant=1, happy/plant=1", "Brass casters": "cult/works=2", "Cross-stones": "cult/quarry=2, prod/quarry=1", "Sacred lagoon": "food/shallow=1"}

## Favors: [what they ask, how to do it as a rule the world can check, words, relations, extra gift]. See clans.gd.
const FAVORS = {
"Tyre": ["Murex for the vats", "ports:2", "Hold two coastal cities, so that our dyers never lack shells", 22, "gold 60"], "Byblos": ["Reeds and words", "tech:Writing", "Learn Writing. We are tired of explaining our letters by hand", 22, "third 2"], "Palmyra": ["Lamps on the desert road", "routes:2", "Keep two trade routes running, and our wells will water your camels", 22, "gold 70"], "Argos": ["Funeral games", "wins:2", "Win two battles, so that our poets have something to sing over the wine", 24, "drill 1"],
"Dodona": ["Quiet the bronze", "peace", "Be at war with nobody. The oaks will not speak over drums", 24, "third 2"], "Bukhara": ["A mind for every loom", "tech:Philosophy", "Learn Philosophy and send us someone to argue with", 24, "idea 1"], "Kish": ["The great sowing", "farms:4", "Work four farms, and show the river it was right to choose you", 20, "food 40"], "Great Zimbabwe": ["No mortar", "built:City walls", "Raise City walls in one of your cities. Our masons will know if you cheated", 22, "prod 60"],
"Rapa Nui": ["Leave the palms standing", "wild:5", "Keep five wooded tiles untouched. We remember what happens otherwise", 24, "honor 40"], "Nan Madol": ["Stones on the water", "boats:2", "Work two fishing boats, and we will teach you what the reef forgives", 20, "food 45"], "Ragusa": ["A clean ledger", "gold:200", "Keep 200 gold in your stores. We only sign with the solvent", 22, "gold 50"], "Kathmandu": ["The high pass", "hills:3", "Hold three hills or mountains in your lands", 20, "heal 40"],
"Hattusa": ["Bring us the tablet", "tech:Laws", "Learn Laws, so that the treaty between us can be written twice", 22, "prod 50"], "Caral": ["Flutes, not spears", "music", "Bring a piece of music, or a great artist, into your cities", 24, "people 2"], "Cahokia": ["Feast for the mound", "pop:10", "Let one of your cities reach ten residents", 22, "everyone 1"], "Armagh": ["The lost page", "works:2", "Keep two great works safe. We would like to copy them", 24, "work Artifact"],
"Beirut": ["Type and ink", "built:Library", "Raise a Library. We will send the first hundred books", 20, "third 2"], "Doha": ["Before the pearl season", "ships:2", "Put two ships to sea and keep the sandbars free of raiders", 22, "gold 80"], "Durban": ["Clear water", "built:Harbor", "Build a Harbor, and we will show your children the waves", 20, "loyal 8"], "Havana": ["Carnival", "influence", "Earn 60 influence from today. Come with a band", 24, "honor 45"],
"Kuala Lumpur": ["Drain the pit", "mines:2", "Work two mines, and we will trade you pumps for picks", 20, "prod 70"], "Nassau": ["Sweet trade", "camp", "Break a barbarian camp that hunts the same ships as we do", 26, "troop 1"], "Algiers": ["Safe harbour", "built:Harbor", "Raise a Harbor where our captains may refit", 24, "gold 60"],
"La Paz": ["Llamas for the altiplano", "camp", "Break a barbarian camp on the roads our herders use", 26, "troop 1"],
"Valletta": ["A wall worth the name", "built:City walls", "Raise City walls. We lend our name to nothing thinner", 22, "prod 60"], "Geneva": ["An empty chair", "peace", "Be at war with nobody, and the next treaty will carry your seal", 24, "third 2"], "Singapore": ["On schedule", "built:Harbor", "Build a Harbor. We will time the first ship ourselves", 22, "gold 80"],
"Zanzibar": ["The scent of money", "routes:2", "Keep two trade routes running before the monsoon turns", 20, "gold 60"], "Maragheh": ["One clear night", "built:Library", "Raise a Library, so that our star tables have a shelf far from here", 22, "third 2"], "Venice": ["The wedding fleet", "ships:2", "Put two ships to sea for the feast. The bride likes company", 22, "gold 70"],
"Lhasa": ["The quiet road", "hills:3", "Hold three hills or mountains, so that pilgrims may pass unafraid", 22, "honor 40"], "Tiwanaku": ["Water between the rows", "farms:4", "Work four farms, and our people will show yours how to outwit the frost", 20, "food 45"], "Reykjavik": ["A fair catch", "boats:2", "Work two fishing boats, and we will teach you to dry what you cannot eat", 20, "food 40"],
"Panama": ["Digging season", "mines:2", "Work two mines. We are always short of people who understand a hole", 22, "prod 70"], "Malacca": ["Deep pockets", "gold:200", "Keep 200 gold in your stores, and every tongue on the quay will know your name", 22, "gold 50"], "Muscat": ["The pilot's fee", "ports:2", "Hold two coastal cities, so that our pilots have somewhere to bring you home", 22, "honor 35"],
"Petra": ["Eyes on the road", "routes:2", "Keep two trade routes running past our gorge", 20, "gold 60"], "Hong Kong": ["Liquid assets", "gold:200", "Keep 200 gold in your stores. We do not open small accounts", 22, "gold 60"], "Timbuktu": ["A shelf in the shade", "built:Library", "Raise a Library, and we will lend it a chest of manuscripts", 22, "third 2"], "Mogadishu": ["A clear lane", "ships:2", "Put two ships to sea and keep the reef road open", 22, "gold 70"], "Novgorod": ["The fur road", "wild:5", "Keep five wooded tiles untouched, so that the sable stay", 22, "gold 60"], "Riga": ["Before the ice", "built:Harbor", "Build a Harbor, and the last ship of autumn will winter with you", 20, "gold 60"], "Vilnius": ["Set in type", "built:Library", "Raise a Library. We have a book for it in four alphabets", 22, "honor 40"], "Monaco": ["A seat at the table", "influence", "Earn 60 influence from today. We only play with the famous", 24, "gold 80"], "Santiago": ["The mountain wall", "hills:3", "Hold three hills or mountains, and you will understand us better", 20, "food 45"], "Benin City": ["Figures in bronze", "works:2", "Keep two great works safe, and our casters will make you a third", 24, "honor 45"], "Yerevan": ["Good stone", "mines:2", "Work two mines. We can judge a people by its chisels", 20, "prod 60"], "Apia": ["The first bowl", "boats:2", "Work two fishing boats, and bring the best of the catch to the feast", 20, "food 45"]}

## A resolution in force touches each people by how it lives.
const RESOLUTIONS = {
"Trade standards": "gold/ports=1, gold/shop=1", "Heritage accord": "tour/works=2, tour/natural=2", "Freedom of faith": "happy/faiths=2, cult/faiths=1", "Scholars' exchange": "sci/friends=1, sci/routes=1", "Arms limitation": "happy+4@peace, prod+3@peace", "Embargo": "prod/works_=1, gold/farm3=1", "World's fair": "tour/built=1, cult/lux=1", "Collective security": "def:all/home+15, loyal+3@peace",
"Climate pact": "health/wild=1, prod/windmill=2", "Planetary defense": "def:all/walls+10, r:ward%+10", "Orbital commons": "r:space%+10, sci/projects=2", "Colonial rights": "loyal/worlds=3, food/worlds=2, loyal+2@colony, draw+4@colony", "Galactic commons": "gold/worlds=5, move:space+1", "Cosmic heritage": "cult/worlds=2, tour/worlds=5"}

## Held by whoever saw the last one from their own lands, until the next.
const SKY = {
"Solar eclipse": "Black sun | sci+4, faith+2", "Lunar eclipse": "Red moon | cult+4, happy+5@night"}

## Buildings, on top of what they always did. They count in their own city.
const BUILD = {
"Palace": "Seat of power | loyal/towns=1, gold/friends=1", "Library": "Quiet rooms | sci/book=2", "Smelter": "Hot metal | prod/metal=1, armor+4", "Workshop": "Good tools | prod/quarry=1, armor+2", "Market": "Stalls for all | gold/lux=2, gold/farm3=1", "Monument": "Remember them | loyal+3, win>honor 1", "Garden": "Shade | happy+3, health/river3=1", "Watermill": "The wheel turns | food/farm3=1, prod/river3=1", "Barracks": "Muster | prod/guards=1, army+5", "Stable": "Foals | army+4, prod/pasture3=1", "City walls": "Watchfires | loyal+2, guard+4", "Temple": "Open doors | happy+3@faith, cult/relic=1",
"Aqueduct": "Sweet water | food/peaks=2, food/hills3=1", "Bathhouse": "Steam and gossip | happy+4, cult/cultures=1", "Sawmill": "Straight planks | prod/mill=2, gold/forest3=1", "Theater": "Opening night | cult/book=1, cult/song=1", "Park": "Sunday | happy+5, tour/wild3=1", "Train station": "On time | gold/road3=1, prod/towns=1", "Sacred site": "Bells | faith+1, cult/pop3=1", "Manor": "Tenants | food/farm3=1, gold/farm3=1", "Guild hall": "Master pieces | gold/works_=2, prod/lux=1", "Museum": "Hushed halls | tour/works=2, sci/dig=2",
"Factory": "Second shift | prod/mine=1, prod/metal=2", "Fusion plant": "Small sun | prod%10, clean+15", "Antimatter reactor": "Mirror fire | prod%15, sci%10", "Foundry": "White heat | army+8, prod/mine3=1", "Refinery": "Fractions | gold/power=2, prod/power=1", "Electronics plant": "Clean room | prod/school=2, gold/school=1", "Spaceport": "Countdown | tour+6, sci/projects=2", "School": "Slates | sci/pop3=1, loyal+1", "University": "Quadrangle | sci/school=1, sci/cultures=1", "Courthouse": "Fair hearing | gold/cultures=1, happy+2", "Hospital": "Night ward | mend+2, food/pop3=1", "Recycling center": "Nothing wasted | prod/pop3=1, health+4",
"Granary": "Full by winter | food+2@winter, food/river3=1", "Harbor": "Cranes | food/fish=1, prod/shallow3=1", "Observatory": "Clear nights | sci+3@night, sci/peaks=1", "Amphitheater": "Encore | cult/stage=1, happy+3", "Bank": "Vault | gold%5, gold/shop=1", "National bank": "Reserve | gold%10, gold/shop=1", "Laboratory": "Controlled trials | sci/plant=1, sci/metal=1", "Stock exchange": "Opening bell | gold/routes=2, gold/works_=1", "Broadcast tower": "On the air | cult/song=2, loyal/towns=1", "Research lab": "Peer review | sci/allies=2, sci/school=2", "Arcology": "City in a tower | happy+8, food/pop=1", "Quantum lab": "Both at once | sci%10, sci+6@newmoon",
# The halls no other people can raise.
"Murex dye works": "Royal purple | gold/shallow=1, cult/lux=1", "Papyrus house": "Rolls from the delta | sci/flood=1, sci/wet3=1", "Great Enclosure": "Walls without corners | armor+20, prod/quarry=2", "Printing quarter": "Late editions | sci/book=2, loyal/book=1", "Cigar hall": "The reader's chair | gold/plant=2, happy+4", "Scriptorium": "Gold leaf | cult/book=2, sci/relic=2",
"Nilometer": "Taxes by the cubit | food/flood=2, gold/flood=1", "Ballcourt": "The rubber ball | happy+5@war, win>honor 4", "Basilikoi": "Royal pages | prod/captured=1, xp+2", "Caravanserai": "Four hundred camels | gold/desert=1, gold/routes=2", "Kurgan": "Gold for the dead | cult/grass3=1, win>gold 6", "Terrace farm": "Steps of maize | food/hills3=2, food/peaks=1", "Imperial academy": "Eight-legged essays | sci/pop=1, loyal+3", "Heiau": "Tide altar | cult/sea3=1, food/fish=1", "Mead hall": "Boasts | prod/ships=1, win>loyal 1", "Pairidaeza": "Walled paradise | happy+6, cult/desert3=1", "Tenshu": "White heron | armor/guards=6, prod+2@walled",
"Chinampa": "Floating fields | food/lake=3, food/wet3=2", "Iron forge": "Meroë's furnaces | prod/metal=2, sci/metal=1", "Sun lodge": "Four days of dance | cult/savannah3=1, cult/grass3=1", "Land-grant college": "Agriculture and mechanics | sci/farm=1, food/school=1", "Apadana": "Gifts of nations | gold/cultures=2, gold/towns=1", "Registan": "Blue tiles | cult/captured=1, cult/desert3=1", "Coffee house": "Kaffee und Zeitung | sci/friends=1, cult/song=2", "Mahavihara": "Nine storeys of books | sci/faiths=2, sci/book=1", "Gopuram": "A thousand painted gods | tour/temple=4, gold/temple=2", "Svan tower": "One door, high up | def:all/hills+8, armor/hills3=5", "Sukiennice": "Cloth and salt | gold/pasture3=2, gold/friends=1", "Sankore hall": "Books worth more than gold | sci/river=1, gold/book=3",
"Bruk": "Bar iron | prod/forest3=1, prod/mine3=2", "Trelleborg": "A perfect circle | prod/ships=1, armor+15", "Wat": "Saffron at dawn | cult/wet3=1, happy+5@faith", "Kaiserpfalz": "The court is on its way | gold/towns=1, loyal/towns=1", "Ispán castle": "Forty villages | food/grass3=1, loyal+4", "Motte and bailey": "Up in a fortnight | prod/captured=2, armor+25", "Riad": "Water in the courtyard | happy+4@desert, gold/plant=2", "Meeting house": "Friends in council | loyal+3, gold/pop3=1", "Palatine school": "Alcuin's class | sci/temple=3, cult/school=1", "Madrasa": "Stipends | sci+3@faith, sci/pop3=1", "Külliye": "Soup, books, prayer | health+5, sci/temple=2", "Ibadat Khana": "Thursday debates | sci/faiths=2, happy/faiths=1",
"Hacienda": "Herds on the llanos | food/savannah3=1, food/pasture3=2", "Hermitage": "A palace of pictures | cult/paint=3, tour/paint=2", "Nemeton": "No roof but oak | cult/wild=1, health/wild=1", "Hall of Worthies": "Worthies' leave to read | sci/book=2, tech>honor 1, cult+1", "Candi bentar": "The split gate | gold/shallow3=1, gold/ports=1", "Longhouse": "Ten families, one fire | prod/woods3=1, happy+4", "Kilombo": "Every stranger a soldier | army+8, prod/savannah3=1", "Basilica": "Gold tesserae | cult/relic=2, gold/relic=2", "Exerzierhaus": "Drill in all weathers | army+8, xp+3", "Misión": "Bell over new ground | faith+2, food/farm3=1", "House of Wisdom": "Weighed in gold | sci/book=3, sci/routes=1",
"Tablet house": "Sworn before Shamash | sci/captured=1, prod/river3=1", "Royal library": "Return by the third day | sci/captured=2, sci/dig=2", "Ziggurat": "Stair for a god | cult/river3=1, armor+10", "Processional way": "Lions in blue | cult/wonders=2, tour/wall=3", "Arogyasala": "Honey, sesame, camphor | health+12, food/lake=1", "Marae": "Standing ground | cult/shore3=1, loyal+5", "Edubba": "He who does not finish is beaten | sci/built3=1, gold/built3=1", "Mortuary temple": "Millions of years | cult/desert3=1, cult/stone=2", "Odeon": "Panathenaic prizes | cult/song=2, cult/stage=2", "Syssitia": "Black broth | army+10, xp+3",
"Straight road": "Eighteen hundred li | prod/road=1, prod/wall=2", "Rostra": "Beaks of taken ships | win>honor 3, cult/captured=1", "Stele field": "Doors that never open | cult/stone=2, cult/quarry=2", "Cothon": "A harbor within a harbor | gold/deep3=1, prod/ships=2", "Imperial observatory": "Dom Pedro's comet | sci+4@night, sci/jungle3=1", "Wagon ring": "Always packed | food/riders=1, food/grass3=1", "Feitoria": "Pepper by weight | gold/lux=3, gold/deep3=1", "Polder mill": "Below the sea | food/shallow3=1, food/wet3=2", "City of David": "Hezekiah's tunnel | armor+20, cult/song=2", "Forum": "Everyone passes here | gold/road3=1, gold/stage=1", "Stupa": "Eighty-four thousand | cult/routes=1, happy/temple=3",
"Ger camp": "Felt and mare's milk | food/herd=2, army+5", "Playhouse": "Penny in the pit | cult/book=2, gold/stage=2", "Ikanda": "Warriors' ring | army+10, food/herd=1", "Salon": "Conversation as an art | cult/paint=2, sci/works=1"}

## Great works, relics, artifacts and fossils, where they are kept.
const WORKS = {
"The Iliad": "att:melee+6, win>honor 5", "The Odyssey": "gold/sea=1, r:sea+1", "Ode to Aphrodite": "happy+6, food+3@spring", "The Histories": "sci/cultures=2, cult/captured=1", "Quiet Night Thought": "cult+3@fullmoon, loyal+5", "The Tale of Genji": "cult/pop3=1, happy+4@spring", "Masnavi": "faith+2, happy+3", "The Divine Comedy": "cult/temple=3, crime+8", "Hamlet": "cult/stage=2, gold/stage=2", "Sonnet 18": "food+4@summer, cult+3@summer", "Don Quixote": "att:mounted/larger+10, cult/windmill=3", "Pride and Prejudice": "gold/pop=1, happy+5@peace", "War and Peace": "cult+4@war, cult+4@peace",
"Along the River During the Qingming Festival": "gold/river3=2, gold/shop=2", "The Birth of Venus": "tour/shore3=2, food+3@coast", "Mona Lisa": "tour+14, cult+3", "The Creation of Adam": "cult/temple=3, great>people 1", "Judith Slaying Holofernes": "att:all/stronger+12, crime+5", "The Night Watch": "guard+8, def:all/night+15", "Aristotle with a Bust of Homer": "sci/book=2, cult/dig=1", "Girl with a Pearl Earring": "gold/lux=2, tour+7", "Young Woman with a Water Pitcher": "health+8, happy+4", "The Great Wave": "r:ward%+10, cult/sea=1", "Fine Wind, Clear Morning": "cult/peaks=2, tour+5@summer", "Impression, Sunrise": "gold/ports=1, tour+6@coast", "Bridge over a Pond of Water Lilies": "happy/lake=2, food/lake=1", "The Starry Night": "tour+8@night, sci+4@night", "Wheat Field with Cypresses": "food/farm=1", "Sunflowers": "food+4@summer, tour+6", "The Kiss": "happy+8, gold/metal=2", "The Two Fridas": "cult/cultures=3, loyal/cultures=2",
"O Vis Aeternitatis": "health+6, faith+2@night", "Spring": "food+6@spring, happy+5@spring", "Prelude in C": "sci/school=1, happy+3", "Toccata and Fugue in D minor": "cult/temple=2, faith+3@night", "Eine kleine Nachtmusik": "cult+4@night, tour+5@night", "Rondo alla Turca": "att:gun+6, happy+4@war", "Für Elise": "loyal+7, happy/school=1", "Fifth Symphony": "r:pow+3, win>loyal 2", "Ode to Joy": "*happy+4, gold/allies=3", "Nocturne in E-flat": "happy+6@night, gold+5@night", "Swan Lake": "cult/lake=2, tour/stage=3", "Dance of the Sugar Plum Fairy": "happy+10@winter, gold+6@winter", "Clair de Lune": "cult+6@fullmoon, tour+8@fullmoon", "Maple Leaf Rag": "gold/song=3, happy+4", "The Entertainer": "gold/stage=3, tour+5",
"Ketef Hinnom scrolls": "sci/faiths=1, faith+2", "Ankh of Thutmose IV": "health+8, faith+1", "Piprahwa urn": "faith+2, cult/temple=1", "Gundestrup cauldron": "happy+5, food/wet3=1", "Magdala Stone": "sci+3, faith+2", "Holy Chalice of Valencia": "gold+4, tour+6", "Kanishka casket": "gold/routes=1, faith+2", "Codex Sinaiticus": "cult/book=1, sci+3", "Seven-Branched Sword": "att:melee+5, loyal+4", "Cross of Justin II": "faith+2, gold+4", "Bell of Saint Patrick": "happy+4, faith+2", "Lindisfarne Gospels": "cult/shore3=1, cult/book=1", "St Cuthbert Gospel": "sci+3, loyal+4", "Ardagh Chalice": "food/farm3=1, faith+2", "Monymusk Reliquary": "loyal+5, att:all/hills+4", "Bell of King Seongdeok": "happy+6, faith+2", "Tassilo Chalice": "gold+3, happy+4", "Derrynaflan Paten": "food+3, faith+1", "Book of Kells": "tour+8, cult/book=1", "Victory Cross": "att:all/stronger+6, faith+1", "Aleppo Codex": "sci/book=1, faith+2", "Holy Lance": "r:pow+1, faith+1", "Cross of Lothair": "gold+5, loyal+4", "Hammer of Skåne": "att:all/snow+5, faith+1", "Chola Nataraja": "cult/song=1, faith+2", "Crosier of Clonmacnoise": "faith+2, cult/river3=1", "Cross of Cong": "faith+2, tour+4", "Emerald Buddha": "happy+3, tour+6", "Double-headed serpent": "att:melee/fresh+5, cult/jungle3=1", "Golden Stool of Asante": "loyal+8, r:votes+1",
"Trundholm sun chariot": "food+4@summer, eclipse>prod 60", "Dead Sea Scrolls": "sci/desert=1, sci/faiths=2", "Crown of Thorns": "*happy+2, tour+8", "Bimaran casket": "gold/routes=2, cult/faiths=2", "Tooth of the Buddha": "r:rain+1, *food+1", "Antioch chalice": "health+10, cult/plant=1", "Blue Qur'an": "sci+5@night, cult/book=2", "Reliquary of Sainte Foy": "gold/relic=5, crime+8", "Iron Crown of Lombardy": "loyal+2, loyal+6", "Shrine of the Three Kings": "gold+8, tour/relic=4", "Cloisters Cross": "cult/book=2, health+4", "Shroud of Turin": "r:heal+5, tour+10",
"The Pinakes": "sci+5", "Codex Athous Lavrensis": "sci+2, cult+2", "The Eighth Wonder": "happy+6, cult+2", "The Arrival of Lohengrin": "cult+4, happy+2", "Vulture Stone": "cult+3, food+2",
"Hoxne hand axe": "prod/quarry=2, sci/river3=1", "Clovis point": "att:recon+15, food/game=2", "Flint arrowhead": "att:shot+6", "Laurel leaf of Volgu": "cult/quarry=2, prod+3", "Antler harpoon": "food/fish=2, food/ice=1", "Polished jade axe": "prod/forest=1, cost:infra-4", "Obsidian blade": "att:melee/fresh+8, gold/peaks=1", "Stone club head": "att:melee/wounded+8, camp>gold 30", "Venus of Willendorf": "food+3, happy+4",
"Standard of Ur": "att:mounted/beside+8, gold/herd=2", "Marble harp player": "cult/song=2, cult/stone=2", "William the hippopotamus": "happy+6, tour/river=1", "Complaint tablet to Ea-nāṣir": "gold/metal=4, happy-1", "Stele of Hammurabi": "crime+15, loyal+1", "Nebra sky disc": "sci+5@fullmoon, eclipse>idea 1", "Mask of Agamemnon": "att:all/city+6, gold/captured=2", "Bust of Nefertiti": "tour+10, cult/paint=2", "Mask of Tutankhamun": "tour+12, gold/desert=1", "Houmuwu ding": "prod/metal=3, loyal+4", "Monteleone chariot": "att:mounted/open+8, cult/road3=1", "Panathenaic amphora": "food/plant=2, happy+5@summer", "Terracotta army": "def:all/massed+10, prod/guards=2", "Rosetta Stone": "sci/cultures=3, tech>gold 5", "Antikythera mechanism": "sci/skies=3, eclipse>third 3", "Mask of Pakal": "cult/jungle=1, sci/jungle3=1", "Astrolabe of Umar ibn Yusuf": "r:searchlight+1, sci/ports=1", "Mask of Queen Idia": "att:all/larger+8, gold/ports=1", "Moctezuma's headdress": "cult/lake=2, r:tribute+2",
"Pioneer plaque": "tour+6, r:space%+4", "Wow! signal printout": "sci+5@night, cult+2", "Stardust collector": "sci+5, r:space%+4", "Hubble's VAR! plate": "sci/skies=2, sci+3", "Holmdel horn antenna": "sci+4, tour+5", "Event Horizon drives": "sci+6, gold+3", "Strelley Pool stromatolite": "food/shallow3=1, health+5", "Allan Hills meteorite": "sci/ice=1, r:space%+4", "Pikaia": "sci/lake=1, health+4", "Tully monster": "tour+4, sci/river3=1", "Nipponites": "sci/shore3=1, happy+3", "Patagotitan thigh bone": "tour+7, food/grass3=1", "Sarira casket of Gameunsa": "faith+2, sci/temple=1", "Samarkand Kufic Qur'an": "cult/book=2, faith+2", "Kongo crucifix": "loyal+4, faith+2", "Kartarpur Bir": "happy+5, food+4", "Communion chalice of Apollo 11": "r:space%+5, faith+3", "Lunar Bible": "sci+4, faith+3", "Crown of Nahal Mishmar": "prod/metal=2, cult+2", "Axe of Ötzi": "prod/forest=1, cost:infra-3", "Sutton Hoo helmet": "def:melee+8, tour+4", "Lewis chessmen": "happy+5, sci+2", "David Vases": "gold/lux=2, tour+4", "Galileo's telescope": "sci/skies=2, sci+3@night", "Harrison's H4": "r:sea+1, gold/ports=1", "Stephenson's Rocket": "prod/road=1, tour+4", "Edison's light bulb": "happy+4@night, sci+4@night", "Enigma machine": "r:agents+1, sci+3", "Sputnik 1": "r:space%+5, sci+3", "Apple I": "gold+5, sci+4", "Apollo 11 command module": "r:space%+6, tour+8", "Voyager Golden Record": "cult/song=2, cult+3", "Dickinsonia of Ediacara": "sci/desert=1, sci+2", "Charnia of Charnwood": "sci/school=1, sci+2", "Anomalocaris": "att:ships+6, sci/sea3=1", "Hallucigenia": "sci+4, happy+3", "Opabinia": "happy+5, sci/shallow3=1", "Trident trilobite": "att:melee+4, tour+3", "Eurypterus": "food/shallow3=1, sci+2", "Cooksonia": "food/grass3=1, sci+2", "Dunkleosteus": "def:ships+8, tour+5", "Gilboa tree stump": "prod/forest=1, sci/woods3=1", "Meganeura": "att:air+6, sci/woods3=1", "Crinoids of Crawfordsville": "cult/shallow3=1, tour+3", "Dimetrodon": "food+3@summer, tour+5", "Helicoprion": "prod/shop=1, sci+3", "Coelophysis of Ghost Ranch": "sci/desert3=1, att:recon+8", "Petrified log": "tour/desert=1, gold+2", "Sophie the Stegosaurus": "def:all/home+5, tour+6", "Pterodactylus": "att:air+6, sci+3", "Mesolimulus and its last walk": "move:recon+1, sci+2", "Plesiosaur of Lyme Regis": "sci/sea3=1, tour+4", "Claw of Baryonyx": "food/fish=2, att:melee+4", "Archaefructus": "food+3@spring, cult/plant=1", "Fish within a fish": "food/fish=2, happy+3", "Mosquito in Baltic amber": "gold/lux=1, health+4", "Shoal of Green River": "food/lake=1, tour+3", "Megalodon tooth": "att:ships+6, tour+3", "Smilodon of La Brea": "att:all/wounded+5, tour+4", "Taung Child": "sci/savannah=1, sci/quarry=1", "Vertebra of Titanoboa": "sci/jungle3=1, food/jungle3=1", "Laetoli footprints": "sci/road3=1, cult+2",
"Isotelus rex": "sci/shallow=1, tour+3", "Tiktaalik": "sci/wet3=2, food/shore3=1", "Ichthyosaur of Lyme Regis": "sci/sea=1, tour/sea3=1", "Berlin Archaeopteryx": "att:air+8, sci+5", "Giraffatitan of Tendaguru": "tour+12, food/savannah3=1", "Giant ammonite of Seppenrade": "sci/quarry=3, tour/quarry=2", "Fighting dinosaurs": "att:all/wounded+6, tour/desert=1", "Oviraptorid nest": "food/pop=1, happy+4", "Triceratops horridus": "def:mounted+12, tour+8", "Sue the Tyrannosaurus": "tour+16, att:all/fresh+4", "Lucy": "sci/savannah=1, great>third 1", "Lyuba the mammoth": "sci/tundra=1, sci/ice=1",
"Dawn Without Air": "tour+8, cult+2@night",
"Forty Footprints": "tour+6, food/worlds=1",
"Helmet Songs": "happy+6, cult/song=1",
"Letters to the Blue": "loyal+3, sci+3",
"The Long Lens": "sci+4, tour/skies=2",
"Eclipse in Seven Parts": "tour+10, eclipse>honor 10",
"Concerto for No Wind": "happy+8, cult/worlds=1",
"Migration": "food+5, r:sight+1",
"The Slow Mural": "tour+12, cult+2",
"Portrait of a Galaxy Asleep": "tour+14, happy+3@night",
"Hymn on the Hydrogen Line": "cult+4, sci/worlds=1",
"What the Void Said Back": "sci+8, cult+2@night"}

## Natural wonders, for the city that holds them.
const NATURALS = {
"Polar Auroras": "sci+6@night, *happy+2@winter", "Victoria Falls": "The smoke that thunders | food/river=2, tour+6", "Great Barrier Reef": "Living wall | food/shallow=2, sci/fish=2", "Mount Everest": "Roof of the world | r:sight+1, can:peaks", "Mount Kilimanjaro": "Snow on the equator | food/savannah3=2, att:all/hills+6", "Salar de Uyuni": "Mirror of salt | gold/desert3=2, sci+5@fullmoon", "Redwood National Park": "Older than nations | prod/forest3=2, happy/wild=1", "Grand Canyon": "Two billion years | sci/hills3=2, tour+8", "Uluru": "The ground remembers | cult/desert=1, faith+4", "Mount Fuji": "Seen from everywhere | *cult+1, cult/paint=2", "Giant's Causeway": "Forty thousand pillars | prod/stone=3, def:all/coast+10",
"Grand Prismatic Spring": "Colors that eat heat | sci+6, health+10", "Ha Long Bay": "Descending dragon | def:ships+20, food/shallow=1", "Zhangjiajie Pillars": "Floating hills | cult/woods=1, tour+7", "Delicate Arch": "Held up by nothing | cult/desert=1, tour+9", "Great Blue Hole": "Eye of the reef | sci/sea=1, r:searchlight+1", "Angel Falls": "It falls for eleven seconds | food/jungle=2, move:recon+1", "White Cliffs of Dover": "First sight of home | def:all/coast+15, loyal+6", "Pamukkale": "Cotton castle | health+18, gold+5", "Devils Tower": "Claw marks | cult/grass=1, loyal+1", "Eye of the Sahara": "Seen from the sky | sci/desert=2, r:space%+5", "Perito Moreno Glacier": "The ice still walks | food/ice=2, food/tundra3=2",
"Meteor Crater": "Iron from heaven | prod/metal=4, cost:melee-8", "Avenue of the Baobabs": "Trees upside down | food/savannah=1, health/savannah3=2", "Iguazu Falls": "The devil's throat | prod/river=2, tour/jungle=1", "Niagara Falls": "Barrels and honeymoons | gold/river=2, happy+6", "Yosemite Valley": "Granite and granite light | tour/hills3=2, health/peaks=3", "Galápagos Islands": "Fourteen beaks | sci+8, sci/game=3", "Matterhorn": "Because it is there | prod/peaks=3, xp+3", "Torres del Paine": "Blue towers | tour/peaks=3, food/grass=1", "Li River": "Ten thousand brush strokes | cult/river=1, food/river=1", "Lysefjord": "Water under the pulpit | att:ships+12, prod/shallow=1", "Bamboo Grove": "Wind through green | happy+8, build+8", "Crater Lake": "A mountain drowned | health/lake=4, sci+4",
"Kiama Blowhole": "The sea breathes | gold+6@coast, tour+5", "Guanabara Bay": "River of January | gold/shallow=2, happy+5", "Parícutin": "Born in a cornfield | food/farm3=2, prod+4", "Chocolate Hills": "Tears of a giant | gold/hills3=2, happy+5@summer", "Socotra": "Dragon's blood | gold/plant=4, health+8", "Mount Vesuvius": "Ash makes wine | food/plant=3, gold+6", "Table Mountain": "The tablecloth | gold/ports=2, r:routes+1", "Jeju Island": "Women of the sea | food/fish=3, happy+5", "Amazon River": "River sea | food/jungle=1, sci/jungle=1", "Komodo Island": "Here be dragons | att:melee/wounded+12, tour+9", "Puerto Princesa Underground River": "Dark tide | r:agents+1, gold/hills=1", "Cliffs of Moher": "Edge of the old world | cult/shore=1, cult/song=2",
"Milford Sound": "A thousand falls when it rains | food/sea=1, tour+8", "Land's End": "Where the land gives up | move:ships+1, gold/deep=1", "Mount Bromo": "Offerings to the smoke | faith+4, food/hills=1", "Krakatoa": "Heard across an ocean | prod/sea=1, r:pow+2", "Thor Peak": "The longest drop | att:all/snow+15, armor+20", "Okavanga Delta": "The river that never finds the sea | food/wet3=3, food/game=2", "Old Faithful": "Every ninety minutes | every 6>gold 25+honor 8, tour+6", "Dead Sea": "Nothing sinks | health+15, gold/desert=1", "Iceland": "Fire under ice | prod/power=5, prod+5", "Acadia": "First light | cult+3@spring, food/taiga=1", "Cenote Ik Kil": "Door to the rain god | food/jungle=1, r:rain+1", "Yoshino Cherry Forest": "Thirty thousand trees | happy+12@spring, tour+12@spring", "Hawaii Island": "Pele's workshop | food/sea=1, prod+4"}

## What the first of each kind of work on the land brings to its city.
const INFRA = {
"Farm": "food/flood=1", "Pasture": "health+2, food/grass3=1", "Camp": "att:recon+4, food/wild3=1", "Plantation": "gold/lux=1", "Mine": "prod/hills3=1", "Quarry": "armor/quarry=3", "Lumber mill": "prod/woods3=1", "Fishing boats": "gold/fish=1, happy+1", "Windmill": "food/farm3=1, prod+1", "Moai": "cult/shore3=1, loyal+3", "Mulberry grove": "gold/routes=1, happy+2", "Canal garden": "happy+3, food/river3=1", "Reef islet": "food/fish=2, armor+6", "Pearl bank": "gold/lux=2, cult+1", "Gold dredge": "prod/metal=2, armor+4", "Platform mound": "cult/pop3=1, loyal+2",
"Standing stone": "cult+1@fullmoon", "Stone alignment": "sci+1@spring, sci+1@autumn", "Stone circle": "eclipse>honor 12, faith+1", "Earth mound": "loyal+2, cult+1@winter", "Earth tomb": "cult/stones=1, win>honor 1", "Fort": "guard+5, army+2", "Airport": "tour/wonders=3, tour/natural=4", "Sky dome": "happy+3", "Sea wall": "r:ward%+4, armor+8", "Oil well": "gold/power=2, prod+2", "Oil plant": "prod/shop=1, armor+2", "Coal plant": "prod/works_=2, armor+2", "Hydro dam": "food/river3=1, prod/river3=1", "Geothermal plant": "health+5, prod/peaks=2", "Wind farm": "clean+6, prod/grass3=1", "Solar farm": "clean+6, prod/desert=1", "Nuclear plant": "sci/works_=1, prod+6", "Launch pad": "r:space%+3, tour+4", "Missile silo": "guard+10, def:all/home+4", "Power lines": "prod/built3=1", "Water main": "health+3, food/farm3=1", "Path": "food/road3=1", "Stone road": "gold/road3=1", "Road": "gold/towns=1", "Highway": "gold/road3=2", "Railroad": "prod/road3=1"}

const GOVERNORS = {
"Amara": "Seven locked granaries | lost>food 60, food/farm3=1", "Baldric": "Border watch | guard+8, prod/fort=3", "Chiyo": "Bridges first | build+12, prod/river3=1", "Dario": "Every coin twice | gold/routes=2, gold/lux=2", "Esi": "Three chairs | sci/school=2, tech>honor 2", "Farouk": "A friend in every port | gold/friends=2, favor>honor 15", "Ingrid": "Lanterns on the docks | crime+20, gold/ports=1", "Joaquin": "Fireworks | happy+8@night, cult/stage=2", "Kamala": "Clean hands | health+15, food/pop=1", "Lucan": "Open doors | happy/faiths=3, faith+2, draw+10",
"Halima Voss": "Nine docks | prod+4, prod/works_=1",
"Ren Ishikawa": "Soil made by hand | food+4, happy+5",
"Cassius Thorne": "Night watch | guard+12, crime+6",
"Ottoline Grey": "Short laws | loyal+3, crime+8",
"Kwame Solari": "Every door open | gold+6, gold/shop=1",
"Ix of the Long Count": "The long count | gold+7",
"Tidewife Ulloo": "Eight books at once | sci+6, sci/book=1",
"Warden Skarr": "The uncrossed wall | guard+15, loyal+1",
"Sower Mott": "One garden | food+8, health+5",
"Facet Nine": "The choir of light | cult+3, faith+3"}
