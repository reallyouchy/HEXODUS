extends RefCounted
## Every bonus in the game, written in the language gifts.gd reads. No two lines are the same, and tests/gifts.gd checks it.

## One line for each people in Rules.CIVS, in the same order.
const CIVS = [
# 0 Cleopatra: the river, the wonders and a purse for every friend
"cost:wonder-25, food/flood=2:12, food/river=1:8, gold/friends=2:10, gold/routes=1:6, route>love 3, wonder>gold 40, r:routes+1",
# 1 Alexander: hammer, anvil and cities named after himself
"att:mounted/beside+25, att:spear/beside+15, prod/guards=2:6, r:war+2, sack>honor 40+third 1, sack>raise Library, cult/captured=2:10",
# 2 Mansa Musa: gold that buys anything
"can:buywonder, gold/desert=1:8, gold/routes=3:18, gold/metal=3:9, r:routes+1, wonder>honor 20, faith+1@rich, cult+3@rich",
# 3 Tomyris: the steppe that swallows kings
"can:twin, move:mounted+1, att:mounted/wounded+25, def:all/larger+20, food/grass=1:8, food/herd=2:6, hunt>food 6, win>honor 5",
# 4 Pachacuti: an empire stood on end
"can:hillfarm, can:peaks, food/hills=2:12, prod/peaks=2:8, def:all/hills+25, r:infra%+25, sci/road=1:4",
# 5 Wu Zetian: posts by examination, and spies in the copper box
"sci/school=2:14, r:agents+2, sci%10@river, gold/school=1:6, age>third 2, r:policy+1, crime+6",
# 6 Kamehameha: the deep ocean first, the fishponds second, friends third
"r:sail+1, r:sea+1, food/sea=1:10, gold/deep=1:8, cult/shallow=1:8, r:ward%+35, lost>stuff 4 Wood+loyal 6, favor>gold 25+love 2, health+4@coast",
# 7 Harald: whoever has a coast has a problem
"att:all/coast+25, att:ships+15, win>gold 15, sack>gold 60, move:ships+1, food/tundra=1:4, food/taiga=1:6, gold+2@coast",
# 8 Cyrus: conquest forgiven, faiths restored
"gold%20@peace, cult%20@peace, cult/faiths=2:8, happy/cultures=3:9, loyal+3, sack>loyal 8+people 2, peace>honor 25",
# 9 Nobunaga: three ranks of guns and a castle over the lake
"cost:gun-25, cost:shot-15, att:shot/massed+20, att:siege+15, prod/built=1:8, armor/built=2:20, win>third 1",
# 10 Moctezuma: the lake city, the tribute and the stone knife
"can:lakecity, food/lake=3:15, food/wet=2:12, prod/lake=1:5, r:tribute+4, r:levy+3, move:melee+1, att:melee+15, xp+2, win>honor 8+prod 8+faith 1, vassal>people 2",
# 11 Amanirenas: the one-eyed queen and her bows
"att:shot+30, prod/mine=2:8, prod/metal=2:8, def:all/home+15, sack>work Artifact, cult/captured=3:9, cost:shot-15",
# 12 Pakal: jungle, stars and the long count
"sci/jungle=1:8, sci/forest=1:4, def:all/woods+25, fullmoon>third 1, eclipse>idea 1+honor 30, food/jungle=1:6, cult+2@fullmoon",
# 13 Augustus: roads, colonies, marble
"cost:settler-30, r:infra%+30, prod/road=1:6, prod/towns=1:5, found>raise Monument, found>loyal 5, gold/road=1:4, happy+3@peace",
# 14 Ashoka: conquest by righteousness
"food%10@faith, cult/faiths=1:6, health+9, r:zeal+2, peace>honor 30+love 5, happy+6@peace, faith+2, def:all/walls+15",
# 15 Genghis: one hundred thousand horses and one safe road
"cost:mounted-25, move:mounted+1, att:mounted/open+30, gold/routes=2:14, gold/pasture=2:8, sack>people 1+troop 1, sci/captured=2:8",
# 16 Elizabeth: privateers and playhouses
"cost:ships-30, move:ships+2, att:ships/larger+20, gold+3@coast, gold/ships=1:8, cult/stage=2:10, r:agents+1, win>gold 12",
# 17 Shaka: the horns close
"cost:melee-30, move:melee+1, att:melee/massed+30, att:melee/beside+10, prod/herd=2:6, food/pasture=1:4, win>xp 1, army+10",
# 18 Napoleon: grand battery, civil code
"att:siege+30, att:gun/massed+15, xp+2, loyal+1, sack>honor 30+loyal 2, cult/allwonders=1:6, loyal/captured=1:6",
# 19 Washington: he crossed on Christmas night
"att:all/home+20, att:all/night+25, cost:land-10, gold+2, cult+1, peace>love 4, r:policy+1, sci/policies=1:4",
# 20 Charlemagne: a school in every bishopric
"att:mounted/heretic+25, cost:mounted-20, sci/temple=3:6, cult/temple=2:4, sack>faith 4+raise School, food/farm=1:4",
# 21 Saladin: courtesy to enemies and stone for walls
"def:all/walls+25, gold+3@faith, sci+2@faith, win>honor 12+heal 10, sack>relic 1, happy+4@war, r:zeal+1",
# 22 Suleyman: the great bombards and the great architect
"cost:siege-25, att:siege/city+30, cost:wonder-15, gold+3@coast, cult/wall=1:4, happy/faiths=2:8, wonder>troop 1",
# 23 Akbar: a debating hall for every god
"sci/faiths=2:10, gold/friends=1:6, cost:elephant-30, r:infra%+10, cult/cultures=2:8, convert>third 1, peace>gold 30",
# 24 Bolívar: over the Andes in winter
"move:land+1, att:all/hills+15, att:all/larger+15, win>honor 12+loyal 2, sack>loyal 3+people 1, def:all/hills+10, r:rest+1",
# 25 Catherine: porcelain, paintings and endless forest
"gold/taiga=1:8, gold/tundra=1:6, gold/forest=1:6, cult/stage=2:8, cult/paint=2:8, tour/paint=2:8, health+6, work>gold 30, r:reach+30",
# 26 Boudicca: a wrong answered with fire
"att:all/hurt+30, att:all/larger+15, prod/forest=1:6, sack>gold 80+honor 40, food/wild=1:4, happy+4@war, loyal+3@war",
# 27 Sejong: an alphabet for those who had none
"sci/school=3:15, cult/school=1:6, cult/book=3:9, food/river=1:6, happy+3@peace, age>idea 1, tech>loyal 1",
# 28 Gajah Mada: no spices until the islands are one
"cost:ships-20, move:ships+1, gold/towns=1:7, r:levy+2, gold/plant=3:9, vassal>gold 60+honor 15, food/ports=1:5",
# 29 Hiawatha: five arrows, one bundle
"can:woodsmen, food/woods=1:6, prod/forest=1:6, def:all/woods+30, cult/allies=3:9, prod/allies=2:6, loyal+1, r:votes+2, peace>honor 20",
# 30 Nzinga: she sat on her attendant and bargained as an equal
"gold/routes=3:15, att:all/larger+20, food/savannah=1:6, r:agents+1, def:all/away+15, peace>gold 60+love 6, prod+3@alone",
# 31 Justinian and Theodora: one law and one dome
"cost:wonder-15, cult/temple=3:6, gold/allwonders=1:7, sci/policies=1:4, loyal+2, def:all/walls+15, wonder>relic 1, crime+5",
# 32 Frederick: flute by night, oblique order by day
"att:gun/beside+20, cost:gun-10, xp+1, sci/school=1:6, cult/song=3:9, food/farm=1:3, prod/guards=1:4, def:all/larger+10",
# 33 Isabella and Ferdinand: a queen's wager on three ships
"r:sail+1, move:ships+1, att:all/heretic+15, gold/relic=4:12, found>raise Sacred site+gold 25, cult+2@faith, gold+3@faith",
# 34 Harun al-Rashid: a round city full of translators
"sci/routes=1:6, gold/routes=2:10, sci/book=3:12, sci/school=1:8, sci+3@river, cult+2@night, work>third 1",
# 35 Sargon: found in a basket, king of the four quarters
"cost:melee-20, prod/towns=1:6, sack>gold 30+troop 1, r:levy+4, prod/captured=2:8, food/river=1:4, att:melee/city+15",
# 36 Ashurbanipal: takes the city, keeps its library
"cost:siege-20, att:siege/city+25, sack>idea 1, sci/school=1:5, sci/dig=3:12, win>gold 8, sci/captured=3:12",
# 37 Gilgamesh: he saw the deep, with one friend beside him
"att:all/beside+15, def:all/walls+30, prod/allies=3:9, sci/allies=2:6, camp>honor 15+third 1, prod/forest=1:4, hunt>honor 1",
# 38 Nebuchadnezzar: blue gates and hanging gardens
"cost:wonder-20, cult/wonders=3:18, food/river=1:6, happy/wonders=3:12, armor/built=2:24, wonder>loyal 10, cult+2@walled",
# 39 Jayavarman: a hundred and two hospitals and a road between them
"health+12, food/wet=2:10, food/lake=1:6, food/river=1:6, cult/temple=4:8, food/pop=1:6, happy+3@big",
# 40 Kupe: he followed the octopus
"r:sail+2, r:sea+2, food/sea=1:8, cult/wild=1:8, prod/fish=2:6, found>chart 5+honor 10, health/wild=1:6, r:searchlight+1",
# 41 Hammurabi: two hundred and eighty-two laws in stone
"sci+2@peace, r:policy+1, gold/policies=2:8, crime+15, loyal+1, cult/policies=1:6, sci/ideas=1:4, tech>gold 4",
# 42 Ramses: his name on every stone, his battle on every wall
"cost:wonder-20, att:mounted+20, prod/desert=1:6, prod/stone=3:9, win>honor 10, peace>honor 40, tour/wonders=3:12, food/oasis=3:6",
# 43 Pericles: the school of Hellas behind long walls
"cult/stage=3:12, cult/school=1:6, sci+2@coast, gold+2@coast, cost:ships-15, cult%15@peace, build>honor 2, armor/ports=5:25",
# 44 Leonidas: three hundred, and no walls but men
"att:melee/fresh+20, def:melee/hills+30, def:melee/alone+25, xp+4, cost:melee-15, can:fearless, prod/wall=2:6, win>xp 2",
# 45 Qin Shi Huang: one measure, one axle, one wall
"cost:walls-50, cost:wonder-20, armor+20, prod/mine=1:5, prod/quarry=1:5, r:infra%+20, crime+10, happy-4, prod/built=1:6",
# 46 Caesar: across the river before the news of it
"can:fords, move:land+1, att:all/away+15, sack>honor 60+gold 30, win>loyal 1, xp+1, prod/captured=1:6, loyal-2",
# 47 Ezana: the cross on the coin
"gold/routes=2:12, cult/routes=1:6, faith/routes=1:4, food/hills=1:6, cult/stones=3:9, gold+2@faith, route>faith 3",
# 48 Dido: as much land as an ox hide will cover
"cost:settler-25, cost:ships-20, found>raise Harbor, gold/ports=1:8, gold+4@coast, r:reach+50, food/boats=2:6, att:mounted+10",
# 49 Pedro II: the emperor with a telescope and no slaves
"sci/school=2:12, sci/jungle=1:5, tour/natural=5:15, cult/stage=2:8, happy+5@peace, eclipse>great Scientist, sci/lux=1:5",
# 50 Attila: grass does not grow where his horse has trod
"can:nosupply, cost:mounted-30, att:mounted/away+25, win>gold 10, sack>gold 90+drill 1, happy-3, prod/riders=1:8",
# 51 John II: a stone cross on every new cape
"r:sail+1, move:ships+2, r:searchlight+2, cost:ships-20, gold/deep=1:6, sci/ports=1:5, gold/routes=3:12, found>chart 6",
# 52 William: the sea is the oldest enemy and the best wall
"food/shallow=1:6, food/wet=2:12, gold/wet=1:6, gold/windmill=4:12, def:all/walls+20, r:calm+1, gold/shop=2:8, def:ships+15",
# 53 David: a sling, a harp and a holy city
"att:all/stronger+30, cult/song=3:9, cult/beliefs=1:3, sci/beliefs=2:6, def:all/hills+20, faith+2, ^happy+10, happy+3@faith",
# 54 Quanah: lords of the southern plains
"can:nosupply, cost:mounted-25, att:mounted/savannah+25, att:mounted/open+15, gold/pasture=2:8, food/game=3:9, win>stuff 2 Horses, hunt>gold 4",
# 55 Lincoln: a new birth of freedom
"att:gun/larger+20, cost:land-15, prod/works_=3:12, cult+2, food/road=1:5, sack>people 2+loyal 3, happy/cultures=2:6, sci/farm=1:4",
# 56 Darius: a letter from Susa to Sardis in seven days
"gold/road=1:8, gold/routes=2:10, gold/towns=1:6, cost:infra-15, loyal+1, cult/cultures=1:6, move:recon+2, loyal+4",
# 57 Timur: towers of skulls, towers of turquoise
"cost:mounted-20, att:siege/city+15, att:mounted/city+30, sack>prod 120+honor 40, cult/allwonders=2:10, wonder>drill 1, happy-2",
# 58 Maria Theresa: let others wage war
"cult/friends=1:6, sci/friends=1:6, gold/allies=3:9, sci/school=1:6, def:all/walls+15, peace>loyal 10+gold 40, r:votes+1, food/pop=1:4",
# 59 Samudragupta: a lyre on his coins
"att:all/beside+15, win>honor 12, sci/song=2:8, cult/song=2:8, sci/school=1:7, r:tribute+3, gold+2@faith, vassal>great Artist",
# 60 Rajaraja: temples on the river, fleets on the ocean
"cost:ships-20, move:ships+1, gold/temple=2:6, cult/temple=3:6, food/river=1:6, prod/ports=1:4, att:ships/coast+15, sack>raise Temple",
# 61 Tamar: king of kings and queen of queens
"def:all/hills+30, gold/hills=1:6, cult/hills=1:6, sci/temple=2:4, cult/book=2:6, can:peaks, happy+3, great>honor 20",
# 62 Casimir: he found it in wood and left it in stone
"cost:build-15, cost:walls-20, gold/stone=2:6, gold/wall=2:6, food/grass=1:6, sci/cultures=2:6, happy/cultures=2:6, found>raise Granary",
# 63 Askia: scholars, salt and a river of boats
"can:fords, gold/river=1:8, gold/routes=3:12, sci/faiths=1:4, sci/school=2:8, att:mounted/river+20, food/boats=1:4, r:zeal+1",
# 64 Gustavus: leather guns and the salvo
"att:gun+20, cost:siege-20, move:siege+1, prod/mine=2:8, prod/metal=1:4, xp+1, gold/mine=1:6, att:all/heretic+10",
# 65 Cnut: three crowns and one sea between them
"move:ships+1, att:melee/coast+20, gold/ports=1:7, cult/ports=1:5, sack>honor 40+loyal 5, loyal+2, r:calm+1, gold+1",
# 66 Ram Khamhaeng: there are fish in the water and rice in the fields
"food/wet=1:8, food/farm=1:5, food/fish=2:6, cost:elephant-25, gold/friends=1:5, happy+5, r:ward%+15, att:elephant+15",
# 67 Otto: bishops who cannot leave the crown to sons
"cost:mounted-15, prod/temple=3:6, loyal/temple=2:4, cult/towns=1:6, prod/allies=2:4, def:mounted+15, loyal+1, r:policy+1",
# 68 Stephen: riders who became ploughmen
"att:mounted/fresh+20, att:mounted/far+15, food/grass=1:7, gold/temple=3:6, cult+2@faith, food/herd=1:4, xp+1, age>people 1",
# 69 William: a castle in every shire and a book of every ox
"cost:mounted-15, armor/towns=4:24, gold/wall=3:9, gold/pop=1:6, sack>raise City walls+honor 40+gold 20, att:mounted/city+15, crime+4",
# 70 al-Mansur: sugar, marble and the guns of Tondibi
"gold/plant=3:12, gold/desert=1:6, att:gun/desert+25, att:shot+15, gold/routes=2:8, sack>gold 70, cult/stone=3:9, can:nosupply"]

## Troops. The name before the bar is what the player sees.
const UNITS = {
"Fire raiders": "Set the thatch alight | att:/city+30, att:/night+25",
"Ambushers": "Out of the leaves | att:/woods+35, def:/woods+15",
"War canoe": "Beach landing | att:/coast+20, win>gold 6",
"Dagger-axemen": "Hook and thrust | att:/mounted+10, def:/beside+15",
"Boarding galley": "Over the rail | att:/ships+30, win>gold 10",
"Battering ram": "Roofed ram | att:/walls+30, def:/far+20",
"Outriders": "Range ahead | r:sight+2, att:/wounded+25",
"Shieldmen": "Locked rims | def:/far+20, def:/beside+20",
"Mounted crossbowmen": "Ride, loose, ride | att:/far+20, att:/mounted+20",
"Arbalest crew": "Behind the pavise | def:/home+15, att:/armored+20",
"Handgunners": "Through the plate | att:/armored+30, att:/beside+10",
"Bombard": "Stone ball | att:/walls+30",
"Dragoons": "Dismount and fire | def:/hills+15, att:/woods+25",
"Mortar crew": "Plunging fire | att:/fort+35",
"Machine gun crew": "Beaten zone | def:/open+35, att:/field+10",
"Torpedo boat": "Below the waterline | att:/armored+45, att:/night+20",
"Mobile air defense": "Locked on | def:/home+15",
"Explorer": "Beyond the map | r:sight+2, def:/away+25",
"Ranger": "Knows every trail | att:/woods+20, def:/hills+25",
"Recon drones": "Eyes everywhere | r:sight+3, att:/alone+10",
"Heavy chariot": "Three abreast | att:/massed+25, att:/open+10",
"War galley": "Fighting deck | att:/ships+20, def:/coast+15",
"Carrack": "High castles | def:/ships+30, r:sight+1",
"Fast attack craft": "Hit and gone | att:/coast+30, att:/fresh+10",
"Railgun team": "Through anything | att:/armored+40, att:/walls+15",
"Plasma lancers": "Burning points | att:/mounted+40, def:/beside+20",
"Hoverbikes": "Over any ground | att:/wounded+30, att:/open+10",
"Nanite tank": "Heals its own armor | r:heal+15, att:/fort+20",
"Plasma artillery": "A small sun | att:/fort+30, att:/massed+20",
"Hunter submersible": "Patient machine | att:/ships+40, def:/alone+15",
"Arsenal ship": "A thousand cells | att:/city+30, att:/far+20",
"Swarm fighter": "Too many to count | att:/massed+30, def:/beside+15",
"Stratospheric bomber": "Above the weather | att:/city+35, att:/fresh+10",
"Marines": "First ashore | att:/coast+30, att:/river+15",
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
"Swordsmen": "Shield and short blade | att:/beside+10, def:/beside+10", "Mercenary": "Paid by the month | win>gold 6", "Soldiers of fortune": "Any flag, any war | win>gold 10", "Privateer": "Letter of marque | att:/away+15, win>gold 8", "Commerce raider": "False colours | att:/away+20, win>gold 12", "Buccaneer sloop": "Articles of the crew | att:/ships+20, win>gold 12", "Barbary corsair": "Out of the haze | att:/coast+25, win>gold 12",
"Spearman": "Locked shields | def:/beside+15", "Legion": "Testudo | def:/city+10, def:/beside+20", "Catapult": "Stone throw | att:/fort+10", "Frigate": "Raking fire | att:/ships+15", "Musketeers": "Volley by rank | att:/beside+15",
"Missile": "Ballistic arc | att:/fort+20", "Tank": "Breakthrough | att:/fort+15, att:/open+10", "Air wing": "Close support | att:/beside+20", "Atomic bomb": "Second sun | att:/city+25", "Nuclear missile": "Deterrent | att:/city+40",
"Orbital fleet": "High ground | att:/far+15", "Chariot": "Scythed wheels | att:/open+15", "Horsemen": "Quick hooves | att:/wounded+15", "Knights": "Couched lance | att:/fresh+20", "Trebuchet": "Counterweight | att:/walls+20",
"Cannon": "Wall breaker | att:/fort+15, att:/walls+10", "Galleon": "Broadside | att:/far+10, att:/coast+10", "Ironclad": "Iron ram | def:/ships+25", "Riflemen": "Skirmish line | def:/hills+20", "Artillery": "Creeping barrage | att:/beside+15, att:/fort+10",
"Infantry": "Dug in | def:/home+20", "Destroyer": "Sub hunter | att:/ships+25", "Jet fighter": "Scramble | def:/home+30", "Submarine": "Silent running | att:/fresh+30", "Mech infantry": "Battle bus | att:/city+15, def:/open+10", "Drone swarm": "Saturation | att:/armored+25",
"Warp frigate": "Sudden arrival | att:/fresh+15", "Battle station": "Gravity well | def:+25", "Continental": "Winter soldiers | def:/snow+25, att:/home+15", "Paladin": "Oath of the peers | att:/faith+20, def:/beside+10", "Mamluk": "Bought young | r:heal+6, att:/desert+20", "Janissary": "Night assault | att:/night+30, att:/city+10",
"Mansabdar": "Rank of ten thousand | att:/massed+20", "Llanero": "Plains and passes | att:/savannah+20, att:/hills+15", "Cossack": "Across the steppe | att:/snow+20, att:/wounded+15", "Carbantos": "Leap to fight | att:/fresh+15, def:/away+15", "Hwacha": "Two hundred arrows | att:/massed+15, att:/field+20", "Jong": "Four-layered hull | def:+20",
"Mohawk warrior": "Forest shadows | att:/woods+25, def:/woods+15", "Imbangala": "War camp | r:heal+8, att:/larger+15", "Bucellarii": "Biscuit-eaters | att:/far+15, def:/walls+20", "Potsdam Giants": "Six foot tall | att:/massed+15, def:/open+15", "Conquistador": "Allies of the enemy | att:/larger+25", "Ghulam": "Feigned retreat | def:/away+15, att:/open+15",
"Nim warrior": "Axe of Agade | att:/walls+15, att:/field+10", "Siege tower": "Over the wall | att:/walls+35", "War cart": "Onager team | att:/open+25", "Kasir guard": "Under the lions | def:/walls+30", "Ballista elephant": "Bolt from the back | att:/far+20, def:/wet+15", "Toa": "Haka | att:/fresh+20, def:/hills+15", "Redum": "Land for service | def:/home+20, def:/river+15", "Khepesh chariot": "Kadesh wheel | att:/desert+15, att:/larger+15", "Trireme": "Periplous | att:/ships+30",
"Camel archer": "Smell of camels | att:/mounted+20, att:/desert+15", "Argive hoplite": "Duel of champions | def:/beside+25, att:/alone+15", "Gurkha": "Drawn kukri | att:/night+20, att:/hills+20", "Spartiate": "With it or on it | def:/alone+30, att:/beside+10", "Terracotta guard": "Row on row | def:/massed+20, att:/far+10", "Legio X Equestris": "Caesar's own | att:/away+20, def:/away+10", "Sarawit": "Highland lines | def:/hills+25", "Sacred Band": "Sworn in pairs | att:/beside+20, def:/beside+10",
"Dragão": "Dismount and fire | att:/woods+15, def:/hills+15", "Hun raider": "Storm of arrows | win>gold 10, att:/open+15", "Caravel": "Into the wind | r:sight+2, def:/away+20", "Comanche rider": "Under the neck | def:/open+25, att:/savannah+20", "Iron Brigade": "Black hats | def:/larger+25, att:/hurt+20", "Sparabara": "Wicker wall | def:/far+30, def:/beside+15", "Qauchin": "Emir's household | att:/city+20, att:/fresh+10", "Grenzer": "Border watch | def:/hills+15, def:/woods+20", "Ashvapati": "Lord of horses | att:/massed+15, att:/far+10", "Sangara": "Monsoon crew | att:/coast+20, r:heal+5",
"Khevsur": "Chain and blood oath | def:/alone+20, def:/hills+20", "Winged hussar": "Wings behind the saddle | att:/fresh+30, att:/larger+10", "Songhai lancer": "Quilted charge | att:/river+25", "Hakkapeliitta": "Cut them down | att:/snow+20, att:/fresh+15", "Huscarl": "Two-handed axe | att:/armored+20, def:/walls+15", "Chang suek": "Duel on elephants | att:/mounted+30", "Loricatus": "Mail to the knee | def:/fresh+25", "Íjász": "Loose and turn | att:/far+20, def:/open+10", "Norman knight": "Charge uphill | att:/hills+20, att:/walls+15", "Saadi arquebusier": "Desert march | att:/desert+20, def:/desert+20",
"Colorado": "Last to leave | def:/hurt+30, att:/hurt+15", "Gibborim": "The mighty men | att:/stronger+30", "Watergeus": "Sea beggars | att:/ships+15, att:/night+20", "Praetorian": "Double pay | def:/home+20, att:/home+15", "War elephant": "Trample | att:/fresh+15, att:/mounted+15", "Keshig": "Day guard, night guard | def:/night+30, att:/open+15", "Ship of the line": "Hold the line | att:/beside+20, def:/massed+15", "Impi": "Chest and horns | att:/massed+25", "Old Guard": "They grumble and follow | def:/hurt+20, att:/massed+15", "Star cruiser": "Lance battery | att:/armored+25, att:/far+10",
"Cataphract": "Iron horses | def:/far+25", "Pikemen": "Push of pike | def:/mounted+30, att:/beside+10", "Hussars": "Raiders' pelisse | att:/away+15, win>gold 5", "Anti-tank gun": "Wait for the flank | att:/armored+35", "Missile team": "Fire and forget | att:/armored+25, def:/woods+15", "Battle tank": "Fire on the move | att:/open+20, def:/armored+15", "Helicopter": "Pop up | att:/armored+20, def:/city+10", "Rocket artillery": "Grid square | att:/massed+20, att:/far+10", "Battleship": "Sixteen inches | att:/coast+30", "Bomber": "Carpet | att:/city+20", "Cruise missile": "Through the window | att:/fort+30",
"Knight Templar": "Non nobis | att:/away+15, win>gold 6", "Hospitaller": "Serve the sick | def:/walls+20", "Warrior monk": "Empty hand | att:/alone+20", "Sōhei": "Mountain temple | def:/hills+15, att:/faith+10", "Ghazi": "Frontier faith | att:/heretic+20", "Zealot": "No master but God | att:/larger+20", "Nihang": "Fearless blue | def:/hurt+25", "Druid": "Mistletoe | r:heal+5, def:/woods+20"}

## Promotions: [who may take it, what it does]. Three are offered at each new level.
const PROMOTIONS = {
"Shock": [["melee", "mounted"], "att:/open+20"], "Woodcraft": [["melee", "shot", "recon", "spear"], "att:/woods+20, def:/woods+20"], "Mountaineer": [["melee", "shot", "recon", "spear", "siege"], "att:/hills+20, def:/hills+20"],
"Shield wall": [["melee", "spear"], "def:/beside+20"], "Stormers": [["melee", "siege", "ships", "air"], "att:/city+20, win>gold 5"], "Volley": [["shot", "siege", "ships"], "att:/far+12, att:/field+8"], "Skirmishers": [["shot", "recon", "mounted"], "r:step+1"],
"Longshot": [["siege", "shot"], "r:range+1"], "Barding": [["mounted"], "def:/far+25, def:/fresh+5"], "Pursuit": [["mounted", "air", "ships"], "att:/wounded+25, win>heal 1"], "Braced": [["spear"], "def:/mounted+40"], "Boarders": [["ships"], "att:/ships+20, win>gold 10"],
"Hull plates": [["ships"], "def:/ships+15, def:+10"], "Pathfinders": [["ships", "recon"], "r:step+1, r:sight+1"], "Aces": [["air"], "att:/field+20"], "Bomb sights": [["air"], "att:/fort+25"], "Drop troops": [["space"], "att:/fort+20, def:/away+10"],
"Field medics": [["any"], "r:heal+7"], "Foragers": [["melee", "shot", "mounted", "spear", "recon", "siege"], "r:forage+1, win>food 4"],
"Night fighters": [["melee", "shot", "recon", "armor"], "att:/night+35"], "Last stand": [["melee", "spear"], "def:/hurt+35"], "Lone wolf": [["recon", "mounted", "melee"], "att:/alone+20, def:/alone+15"], "Band of brothers": [["melee", "shot", "spear"], "att:/massed+15, def:/massed+10"],
"Headhunters": [["melee", "mounted"], "win>honor 6"], "Plunderers": [["melee", "mounted", "ships"], "win>gold 18"], "Giant slayers": [["melee", "spear", "shot"], "att:/stronger+25"], "Can openers": [["spear", "siege", "shot", "air"], "att:/armored+30"],
"Amphibious": [["melee", "ships", "spear"], "att:/coast+20"], "Riverborn": [["melee", "shot", "mounted"], "att:/river+20, def:/river+15"], "Dune striders": [["mounted", "shot", "melee"], "att:/desert+25, def:/desert+15"], "Frost hardened": [["melee", "shot", "mounted", "armor"], "att:/snow+20, def:/snow+20"], "Marsh stalkers": [["recon", "shot", "melee"], "att:/wet+30"],
"Homeguard": [["melee", "spear", "shot", "siege"], "def:/home+25"], "Far campaigners": [["melee", "mounted", "shot", "armor"], "att:/away+15"], "Scalers": [["melee", "spear"], "att:/walls+25, att:/fort+5"], "Crusaders' vow": [["melee", "mounted", "holy"], "att:/heretic+25"], "Counter-battery": [["siege", "ships"], "def:/far+15, att:/far+10"], "Dawn attack": [["mounted", "air", "melee"], "att:/dawn+35"], "Iron nerve": [["armor", "mounted", "spear"], "def:/fresh+20"]}

const STAGES = ["Theater", "Museum", "Playhouse", "Hermitage", "Odeon", "Salon", "Monument", "Amphitheater", "Broadcast tower", "Ballcourt", "Rostra"]

## Discoveries. These take the place of the old flat yields.
const TECHS = {
"Hunting & Gathering": "food/game=1:2, hunt>food 2", "Stone Tools": "prod/quarry=1:2, r:pow+1", "Fire": "food/forest=1:1, health+2, r:heal+1", "Language": "cult/cultures=1:2, r:pow+1", "Shelter": "happy+2, health+2@winter", "Music": "happy/song=1:4, cult+1@night", "Seafaring": "food/shallow=1:2", "Ritual": "cult+1, happy+1@fullmoon", "Trade": "gold/lux=1:2, r:routes+1",
"Fishing": "food/fish=1:3, food/boats=1:2", "Cave Art": "cult/hills=1:1, cult/dig=1:3", "Domestication": "food/herd=1:3", "Pottery": "food/river=1:2, food/built=1:2", "Animism": "cult/wild=1:1, health/wild=1:3",
"Construction": "prod/built=1:2, armor+4", "Agriculture": "food/farm=1:3", "Shamanism": "health/jungle=1:3, r:heal+2", "Animal Husbandry": "food/pasture=1:3, prod/pasture=1:2",
"Calendar": "food+1@spring, food+2@autumn, fullmoon>food 6, sci+1@night, eclipse>honor 6", "Hierarchy": "loyal+1, prod+1@cap", "Metallurgy": "prod/metal=1:3", "Herblism": "health/woods=1:4, r:heal+2", "Wheel": "gold/road=1:2, att:mounted+3", "Ancestor Worship": "loyal+2, cult/stones=1:2", "Mythology": "cult/natural=1:2, camp>honor 5",
"Masonry": "armor+8, prod/stone=1:3", "Bronze": "r:pow+1, att:spear+4", "Government": "sci+1@cap, crime+2, loyal+1", "Sailing": "gold/ports=1:2, move:ships+1", "Horseriding": "att:mounted/open+6, prod/herd=1:2", "Writing": "sci/book=1:2, sci+1, gold/shop=1:2, sci+1@rich", "Religion": "cult/temple=1:2, faith+1", "Literature": "cult/book=1:5, sci/works=1:2, win>honor 1", "Laws": "crime+4, loyal+1", "Celestial Navigation": "sci/ports=1:2, r:searchlight+1", "Currency": "gold/routes=1:3, gold+1",
"Sculpture": "cult/stone=1:3, prod/works=1:2", "Geometry": "cost:wonder-3, sci/wonders=1:3", "Philosophy": "sci/faiths=1:2, happy+1@peace", "Drama": "cult/stage=1:3", "Medicine": "health+4, r:heal+3", "Engineering": "cost:infra-5, prod/road=1:2", "Iron": "r:pow+2, prod/mine=1:2", "Glassmaking": "gold/desert=1:2, sci/temple=1:2",
"Paper": "sci/book=1:3, gold/book=1:2", "Theology": "cult/temple=1:3, faith+1@faith", "Algebra": "sci/shop=1:3, gold/school=1:2", "Machines": "prod/mill=1:3, att:siege+4", "Stirrup": "att:mounted+6, def:mounted+4", "Alchemy": "sci/metal=1:3, gold/metal=1:2",
"Theater": "cult/stage=1:4, happy/stage=1:3", "Architecture": "cost:wonder-4, cult/built=1:2", "Zero": "sci/school=1:3, gold+1", "Gunpowder": "att:gun+5, r:pow+1", "Compass": "move:ships+1, gold/deep=1:2",
"Diplomacy": "gold/friends=1:3, r:votes+1", "Anatomy": "health+4, cult/paint=1:3", "Banking": "gold/shop=2:6, gold%3@rich", "Scholasticism": "sci/temple=1:4, sci/school=1:2", "Optics": "sci/paint=1:3, r:sight+1", "Painting": "cult/paint=1:4, tour/paint=1:3", "Astronomy": "sci+2@night, eclipse>third 1", "Printing Press": "sci/book=2:6, tech>honor 1", "Opera": "cult/song=1:4, happy/song=1:3", "Cartography": "gold/ports=1:3, found>chart 3",
"Newspapers": "cult/pop=1:3, loyal+1", "Scientific Method": "sci/school=1:5, sci%2", "Classical Physics": "att:siege/far+6, sci/works_=1:3", "Stocks": "gold/routes=1:5, gold/works_=1:3", "Zoology": "sci/game=1:3, tour/pasture=1:3", "Chemistry": "prod/works_=1:4, food/farm=1:2", "Photography": "tour/natural=2:6, cult/dig=1:3", "Botany": "food/plant=1:4, sci/jungle=1:3", "Electromagnetism": "sci/metal=1:4, prod+1@big",
"International Law": "r:votes+1, crime+4, peace>honor 10", "Astrophysics": "sci+3@night, sci/skies=2:8, sci/projects=2:8", "Sociology": "happy/cultures=1:4, cult/cultures=1:4, happy+4, r:rest+1", "Steam Engine": "prod/works_=1:5, move:ships+1, prod/power=2:6, clean+2", "Steel": "r:pow+2, armor+10, build+4, tour/wonders=1:4", "Movies": "cult/stage=1:5, tour/stage=1:4", "Biology": "health+4, sci/wild=1:3, food/pop=1:3, health/pop=1:3", "Quantum Mechanics": "sci/school=1:6, sci/power=1:3, sci/mine=1:4, sci/quarry=1:2", "Electricity": "prod/shop=1:4, gold/stage=1:3, food/routes=1:4, food/fish=2:4, food/river=1:3, prod/river=1:3", "Geology": "prod/hills=1:3, sci/peaks=1:3, sci/deep=1:4, food/sea=1:3", "Archeology": "cult/dig=2:8, sci/dig=2:11, tour/dig=2:6", "Nuclear Physics": "prod/power=2:8, att:air+5", "Petroleum": "gold/power=2:6, att:armor+5", "Mechanization": "food/farm=1:5, cost:land-4", "Pharmacology": "health+6, gold/pop=1:2", "Telecommunications": "gold/towns=1:3, loyal+2, cult/song=1:5, cult+1@night", "Internal Combustion": "move:armor+1, gold/road=1:3", "Aviation": "att:air+6, tour+2",
"Genetics": "food/herd=1:5, health+3", "Fiat Currency": "gold%5, loyal/shop=1:3", "Television": "cult/pop=1:5, happy/stage=1:5, cult/song=2:6, tour/pop=1:4", "Neurology": "sci/pop=1:4, happy+2", "Materials Science": "armor/works_=4:16, prod/metal=1:5", "Jet Engine": "att:air/fresh+8, gold/shop=1:5", "Computers": "sci%5, sci/shop=1:4", "Lasers": "def:all/walls+6, sci/works_=1:5", "Automation": "prod%5, prod/built=1:4, prod/works_=2:8, army+4", "Internet": "sci/friends=1:5, sci/cultures=1:4", "Rocketry": "att:siege/fort+8, r:space%+5", "Ecology": "health/wild=1:6, food/wet=1:4, r:ward%+10, food+2@summer", "Global Positioning": "r:sight+1, move:recon+1", "Renewble Energy": "clean+25, prod/windmill=2:6, prod/woods=1:4", "Social Media": "cult/friends=2:8, crime-2, happy+4@night, gold/song=1:5", "Artificial Intelligence": "sci%6, r:agents+1",
"Quantum Computing": "sci%8, crime+6, sci%8@big, prod%4@big", "Megastructural Engineering": "cost:wonder-8, build+5", "Genetic Engineering": "food%6, xp+1, food/pop=1:5, army+5", "Reusable Heavy-Lift Spacecraft": "r:space%+10, gold/projects=3:9", "Artificial Gravity": "att:space+6, health/worlds=3:9", "Cryptocurrency": "gold%8@night, gold/power=1:4", "Nueral Chip": "sci/pop=1:7, happy-1, att:land+6, def:land+6", "Regenerative Medicine": "r:heal+10, health+8, health+8@cold, great>people 1", "Stellar Constitution": "loyal+2, r:votes+1", "Fusion Power": "prod%8, prod/power=3:9", "Antimatter": "att:space/fort+10, r:space%+6", "Nanobots": "mend+4, prod/built=1:6", "Neural Web": "sci/towns=1:6, loyal+3, sci/cultures=2:8, peace>love 5", "Virtual Reality": "happy+8@small, tour+4, cult/stage=2:8, tour/works=1:6", "Climate Control": "r:calm+1, r:rain+1, clean+10", "Engineered Biospheres": "food/worlds=5:24, health+6, sci/worlds=4:12", "Planetary Engineering": "food%8, food/desert=1:5", "Transhumanism": "happy+4, sci%5@peace",
"Dark Energy": "sci%10@newmoon, move:space+1, sci/skies=3:9, sci+3@newmoon", "Space Navigation": "move:space+1, gold/worlds=5:20", "Interstellar Propulsion": "r:space%+10, att:space/fresh+10", "Stellar Megastructures": "prod/worlds=6:24, cost:wonder-10", "Superintelligent Systems": "sci%12, tech>honor 5", "Galactic Charter": "r:votes+3, cult/worlds=2:10", "Stellar Engineering Science": "prod%12, prod/skies=2:10", "Black Hole Singularity": "sci/worlds=8:32, att:space+10",
"Technological Singularity": "sci%20, prod%10", "Big Bang Singularity": "prod%20, food%10", "Universal Consciousness": "happy+15, cult%20", "Universal Law": "crime+30, loyal+3, gold%15"}

const GOVS = {
"Chiefdom": "The hunt feeds all | hunt>food 4, win>loyal 2, att:all/home+5", "Council": "Every voice heard | sci/cultures=1:4, happy+3, tech>honor 1", "Monarchy": "Crown and court | ^gold+6, ^cult+3, loyal/wall=1:4, loyal+1", "Republic": "Forum and franchise | cult/stage=1:4, sci/shop=1:4, r:policy+1",
"Theocracy": "God's own state | food/temple=2:4, faith+2, happy+4@faith, att:all/heretic+10", "Merchant league": "Counting houses rule | gold/routes=1:8, gold/ports=1:6, can:buywonder", "Federation": "Strength in many | food/towns=1:6, loyal+4, prod/cultures=1:4", "Democracy": "By the people | happy+6, great>honor 15, cult%10@peace, sci/pop=1:4",
"Technocracy": "Rule by proof | sci%12, prod/school=1:6, build+5", "Union": "Common work | prod/works_=3:12, r:space%+10, health+6", "Star league": "Banner of many suns | gold/worlds=8:32, move:space+1, r:votes+2", "Galactic assembly": "Speaker for the spiral | prod/worlds=10:40, cult/worlds=3:15, loyal+3",
"Colonial compact": "A vote in every dome | food/worlds=3:15, happy+6, loyal+1", "Commonwealth": "Law at the speed of ships | prod/worlds=4:24, loyal+3, move:space+1", "Concord of minds": "Every thought a vote | sci/worlds=4:24, sci%8, tech>honor 10", "The Unity": "One people in many bodies | happy+12, loyal+5, sci/worlds=6:36, food/worlds=6:36"}

const POLICIES = {
"Granaries": "food/river=1:2, lost>food 20", "Storytelling": "cult+1@night, happy/book=1:3", "Apprentices": "prod/built=1:3, build>honor 1", "Conscription": "cost:melee-8, att:melee/home+8", "Poetry": "cult/book=1:4, win>honor 2", "Tithes": "gold/temple=1:3, faith+1", "Code of law": "crime+6, gold/wall=1:3",
"Academies": "sci/school=1:4, great>third 1", "Supply depots": "def:all/away+10, r:heal+4", "Guild charters": "gold/works_=1:5, prod/lux=1:3", "Free trade": "route>gold 25, gold/friends=1:4", "Patronage": "work>honor 15, cult/works=1:5", "Standing army": "xp+2, prod/guards=1:3", "Public schools": "sci/pop=1:5, loyal/school=1:3",
"Factory acts": "health/works_=2:8, prod/works_=1:4", "Public health": "food/pop=1:4, mend+2", "Social insurance": "happy+6, lost>loyal 5", "Mass media": "tour/stage=2:8, loyal+4", "Open data": "tech>third 1, sci/friends=1:6", "Automation dividend": "gold/power=2:8, happy+3@rich", "Space mobilization": "r:space%+12, prod/projects=2:10",
"Ancestor rites": "cult+1@winter, lost>loyal 3",
"Court astrologers": "sci+1@fullmoon, eclipse>honor 6",
"Tax rolls": "gold/pop=1:6",
"Epic tradition": "cult/stage=1:5, win>honor 1",
"Land survey": "prod/hills=1:4, gold/road=1:4",
"Civil service": "loyal+2, sci/towns=1:5",
"Bookkeeping": "gold/lux=1:4, route>gold 10",
"Place-value reckoning": "sci/road=1:4",
"Resident embassies": "gold/friends=1:3, sci/friends=1:3",
"Surgeons' guild": "mend+4",
"Free press": "cult/school=1:4, happy+2",
"Fertilizer bounty": "food/grass=1:6",
"Laws of war": "loyal+3@war, happy+2@war",
"Selective breeding": "food/pasture=1:6, food/herd=1:4",
"Physics institutes": "sci/works_=2:8",
"Vitamin program": "food/pop=1:3, health/school=1:4",
"Cold chain": "food/fish=1:5, food+3@winter",
"Universal service": "happy/works_=1:4, gold/towns=1:6",
"Mental health care": "happy+5, mend+1",
"Early warning": "r:ward%+25",
"Influencer culture": "tour/works_=2:8, happy/stage=1:4",
"Machine planning": "prod/school=2:8, sci/works_=1:6",
"Common tongue": "cult/friends=2:8, gold/friends=1:5",
"Designer crops": "food/tundra=1:5, food/desert=1:5",
"Regrowth clinics": "mend+8, r:heal+6",
"Cybernetic planning": "prod/pop=1:8, prod/towns=1:6",
"Shared dreams": "cult/pop=1:8, happy+3@night",
"Bodily freedom": "att:all/fresh+10, health/pop=1:6",
"Oracle engines": "tech>third 2, sci/pop=1:8",
"Planetary stewardship": "clean+20, food/wild=1:6, r:ward%+15", "Stellar doctrine": "att:space+12, sci/worlds=3:12",
"Free ports": "gold/routes=1:8, route>gold 40",
"Schools under glass": "sci/worlds=1:8, sci/school=1:6",
"Orbital drill": "xp+3, move:space+1",
"Oxygen rights": "happy+4, food/worlds=1:6",
"The long letters": "cult/book=1:6, happy+2",
"Patron stars": "work>honor 25, tour/works=1:8",
"War against silence": "def:all+10, win>honor 6",
"Filament tithe": "gold/worlds=2:20, faith+1",
"Shared memory": "tech>third 1, sci/book=1:8",
"The common dream": "happy+8, cult+2@night"}

## Traditions: "Kind age".
const TRADS = {
"Agrarian 0": "food/game=1:3, happy+1@night", "Agrarian 1": "food/grass=1:3", "Agrarian 2": "food+3@autumn, happy+2@autumn", "Agrarian 3": "food/forest=1:3", "Agrarian 4": "gold/herd=1:3, food+2@winter", "Agrarian 5": "food/farm=1:4, loyal+2", "Agrarian 6": "food%6, food/pasture=1:3", "Agrarian 7": "gold/plant=2:6", "Agrarian 8": "sci/farm=1:4", "Agrarian 9": "food/river=2:6, prod/river=1:4", "Agrarian 10": "found>people 1, food/towns=1:5", "Agrarian 11": "food+6@big", "Agrarian 12": "food+8@winter, r:ward%+10", "Agrarian 13": "food/worlds=5:20", "Agrarian 14": "food%15",
"Scholarly 0": "sci/quarry=1:3, sci/hills=1:2", "Scholarly 1": "sci/road=1:3", "Scholarly 2": "sci+2@river", "Scholarly 3": "sci/towns=1:4", "Scholarly 4": "sci+3@night, eclipse>third 2", "Scholarly 5": "sci/faiths=1:4, sci+1@peace", "Scholarly 6": "sci/book=1:5", "Scholarly 7": "sci/temple=2:4, sci/school=1:3", "Scholarly 8": "sci/ports=1:6", "Scholarly 9": "sci/peaks=1:4, sci+2@fullmoon", "Scholarly 10": "tech>prod 15", "Scholarly 11": "sci/allies=2:8", "Scholarly 12": "sci%8@cap, sci/projects=1:5", "Scholarly 13": "sci/dig=2:10, sci/relic=2:6", "Scholarly 14": "sci%15@peace",
"Maritime 0": "food/lake=1:3, food+1@river", "Maritime 1": "food/fish=2:6", "Maritime 2": "gold/shallow=1:3, food/wet=1:3", "Maritime 3": "cult/ports=1:3, faith+1@coast", "Maritime 4": "r:searchlight+1, sci+1@coast", "Maritime 5": "att:ships+10, xp+1@coast", "Maritime 6": "def:all/coast+12", "Maritime 7": "gold/ports=1:6, r:routes+1", "Maritime 8": "gold/deep=1:4, move:ships+1", "Maritime 9": "prod/deep=1:4, att:ships/far+10", "Maritime 10": "gold/routes=1:6, r:sea+1", "Maritime 11": "gold+8@coast", "Maritime 12": "prod/ships=1:8", "Maritime 13": "move:space+1, att:space+5", "Maritime 14": "food/sea=2:16, gold/worlds=4:16",
"Pastoral 0": "food/savannah=1:3, food/tundra=1:3", "Pastoral 1": "att:mounted+6, prod/pasture=1:3", "Pastoral 2": "health+3@cold, r:march+1", "Pastoral 3": "gold/herd=2:6", "Pastoral 4": "att:mounted/open+10, food/riders=1:4", "Pastoral 5": "cost:mounted-12, att:mounted/fresh+8", "Pastoral 6": "food/hills=1:4, food/peaks=1:3", "Pastoral 7": "gold/pasture=2:6, gold/road=1:3", "Pastoral 8": "food/pasture=2:8", "Pastoral 9": "prod/herd=2:8, food/shop=1:4", "Pastoral 10": "food/desert=1:4, prod/savannah=1:4", "Pastoral 11": "food/grass=1:8", "Pastoral 12": "health/wild=2:10, tour/game=2:8", "Pastoral 13": "food/worlds=4:16, happy/worlds=2:8", "Pastoral 14": "food/herd=4:16, move:all+1",
"Martial 0": "att:spear+6, happy+1@war", "Martial 1": "att:all/fresh+6", "Martial 2": "def:melee/beside+10", "Martial 3": "att:melee/beside+8, loyal+2@war", "Martial 4": "att:mounted/beside+10", "Martial 5": "prod/guards=1:5, def:melee+8", "Martial 6": "att:mounted/heretic+15, faith+1@war", "Martial 7": "win>gold 9", "Martial 8": "xp+3, cost:gun-6", "Martial 9": "att:siege/massed+15", "Martial 10": "cost:land-15", "Martial 11": "att:armor/beside+15, att:air/beside+10", "Martial 12": "att:land/away+12", "Martial 13": "att:space/massed+20", "Martial 14": "att:all+15",
"Mercantile 0": "gold/friends=1:3", "Mercantile 1": "gold/shore=1:3", "Mercantile 2": "gold/pop=1:3", "Mercantile 3": "gold/routes=1:4, gold+1@desert", "Mercantile 4": "gold/shop=2:4, crime+2", "Mercantile 5": "gold/temple=2:4, gold+1@faith", "Mercantile 6": "gold/lux=2:6", "Mercantile 7": "gold/works_=2:6", "Mercantile 8": "gold/book=1:4, gold%4", "Mercantile 9": "gold/ships=1:6", "Mercantile 10": "gold/shop=2:10", "Mercantile 11": "gold/cultures=2:8, gold/ports=1:5", "Mercantile 12": "gold+12@fullmoon, gold/projects=2:8", "Mercantile 13": "gold%12@rich", "Mercantile 14": "gold/worlds=10:50",
"Artisan 0": "prod/quarry=1:3, att:recon+5", "Artisan 1": "gold/fish=1:3, cult+1@coast", "Artisan 2": "prod+2@river", "Artisan 3": "prod/metal=1:4", "Artisan 4": "prod/mine=1:4, armor+5", "Artisan 5": "prod/metal=2:6, army+4", "Artisan 6": "cost:walls-20, cost:wonder-5", "Artisan 7": "prod/shop=1:4, cult/works_=1:3", "Artisan 8": "prod/works=1:5", "Artisan 9": "prod/works_=1:6", "Artisan 10": "army+6, build+4", "Artisan 11": "prod/pop=1:8", "Artisan 12": "prod/projects=2:12, build+6", "Artisan 13": "prod/worlds=5:20, prod/power=2:6", "Artisan 14": "prod%15, cost:wonder-10",
"Devotional 0": "cult/hills=1:2, loyal+1", "Devotional 1": "cult/peaks=1:3, faith+1@hills", "Devotional 2": "cult/stones=2:6", "Devotional 3": "cult/temple=2:4", "Devotional 4": "happy+3@night, cult+1@faith", "Devotional 5": "sci/temple=1:3, sci+1@fullmoon", "Devotional 6": "gold+2@faith, r:zeal+1", "Devotional 7": "cult/relic=2:8, tour/temple=2:6", "Devotional 8": "sci+3@faith, convert>honor 3", "Devotional 9": "happy+5@faith, convert>gold 10", "Devotional 10": "r:zeal+2, health+4@faith", "Devotional 11": "loyal+6, happy/faiths=2:8", "Devotional 12": "cult/projects=1:6, faith+2@night", "Devotional 13": "cult/worlds=3:15, health/temple=4:8", "Devotional 14": "cult%15@faith, happy+10@faith"}

## Beliefs count where the faith is followed.
const BELIEFS = {
"Stewardship": "food/farm=1:3, clean+5", "Pilgrimage": "gold/relic=2:8, tour/relic=2:6", "Ora et labora": "prod/temple=1:3, prod+1@winter", "River blessings": "health/river=1:6, food/flood=1:4", "Lord of the tides": "food/sea=1:4, def:ships+10", "High places": "cult/peaks=1:4, def:all/hills+8", "Ancestor veneration": "cult/stones=1:4, loyal+4", "Ahimsa": "food/wild=1:4, health+4@peace", "Ritual purity": "food/lake=1:3, happy+2@river",
"Caravans of faith": "gold/routes=1:5, route>faith 4", "Festival calendar": "fullmoon>honor 8, eclipse>people 1", "Almsgiving": "happy/shop=1:4, loyal+3@big", "Illumination": "sci/book=1:4, sci+2@night", "Tithe": "gold/pop=1:4", "Monastic scriptoria": "cult/book=1:5, work>third 1", "Divine craftsmen": "prod/works=1:5, build>faith 1", "Oracles and omens": "eclipse>idea 1, sci/natural=2:6", "Healing shrines": "health/temple=3:6, r:heal+2",
"Defender of the faith": "def:all/walls+15, armor+20", "Missionary zeal": "convert>honor 6, faith+3", "Cathedral builders": "cost:wonder-10, tour/temple=3:6", "Sabbath rest": "r:rest+1, happy/temple=2:4", "Sacred kingship": "^cult+4, loyal+2, crime+5", "Holy war": "att:all/heretic+20, win>faith 2", "Warrior saints": "cost:holy-10, win>heal 2, xp+2", "Urban ministry": "happy+6@big, crime+10@big", "Mystery rites": "cult+3@newmoon, cult+3@fullmoon", "Mandate of Heaven": "lost>honor 30, r:ward%+15", "Promised land": "cost:settler-30, found>people 1, def:all/home+12"}

## What each great person leaves behind, for good.
const PEOPLE = {
"Imhotep": "health+4, cost:wonder-6", "al-Jazari": "prod/river=1:4, sci/works_=1:4", "Leonardo da Vinci": "sci/paint=2:8, prod/book=1:4", "James Watt": "prod/works_=2:10", "Nikola Tesla": "prod/power=4:16, sci+3@night",
"Enheduanna": "cult/book=1:3, faith+1", "Abraham": "found>faith 4, food/herd=1:3", "Zoroaster": "cult+1@night, happy+3@faith", "Pythia": "fullmoon>third 1", "Laozi": "happy+4@peace, food/lake=1:4", "Mahavira": "health+5@peace, food/plant=1:3", "Buddha": "happy+5, cult/peaks=1:3", "Jesus": "food/fish=1:4, health+4@faith", "Nagarjuna": "sci/temple=2:6", "Mani": "cult/faiths=1:5, cult/paint=1:4", "Muhammad": "gold/routes=1:5, crime+4@faith", "Adi Shankara": "sci+2@faith, faith+1@hills", "Kabir": "happy/faiths=2:6, cult/song=1:4", "Nanak": "food/temple=2:4, happy+3@big", "Martin Luther": "sci/book=1:5, faith+2@cold", "Teresa of Ávila": "health/temple=3:9, cult+2@walled",
"Florence Nightingale": "r:heal+8, health+5", "Mahatma Gandhi": "happy+8@peace, loyal+4@peace", "Nelson Mandela": "loyal/cultures=2:10, loyal+1",
"Hatshepsut": "gold/plant=1:4, gold/river=1:4", "Marco Polo": "gold/routes=2:10", "Ibn Battuta": "gold/faiths=1:5, tour/towns=1:6", "Adam Smith": "gold%8, gold/works_=1:5",
"Sappho": "cult+2@coast, cult/song=1:3", "Herodotus": "sci/cultures=1:5, cult/dig=1:4", "Homer": "win>honor 5, cult+1@war", "Li Bai": "cult+3@fullmoon, happy/lake=1:3", "Murasaki Shikibu": "^cult+3, cult+1@spring", "Zhang Zeduan": "gold/river=1:5, cult/shop=1:3", "Hildegard of Bingen": "health/plant=2:6, cult/song=1:5", "Rumi": "happy+4@night, cult+1@border", "Dante Alighieri": "cult/book=2:6, crime+4", "Sandro Botticelli": "cult/shore=1:4, cult+2@spring", "Michelangelo": "cult/stone=2:6, cult/temple=2:6", "Miguel de Cervantes": "cult/windmill=2:6, gold/book=2:6", "William Shakespeare": "cult/stage=2:8, gold/stage=1:4", "Artemisia Gentileschi": "cult/paint=2:6, def:all/hurt+10", "Rembrandt": "cult/paint=1:6, cult+2@night", "Johannes Vermeer": "tour/paint=3:9, gold/paint=1:5", "Antonio Vivaldi": "food+2@spring, cult+2@winter", "Johann Sebastian Bach": "cult/song=2:8, sci/song=1:5", "Wolfgang Amadeus Mozart": "cult/song=1:8, happy/song=2:8", "Katsushika Hokusai": "cult/peaks=2:8, cult/sea=1:5", "Ludwig van Beethoven": "cult/song=2:10, win>loyal 1", "Jane Austen": "happy+4@small, cult/book=1:6", "Frédéric Chopin": "cult+3@night, tour/song=2:8", "Leo Tolstoy": "food/farm=1:5, cult+3@peace", "Claude Monet": "tour/lake=2:10, tour/river=1:6", "Pyotr Ilyich Tchaikovsky": "cult/stage=2:10, cult+3@winter", "Vincent van Gogh": "cult/farm=1:6, tour+4@night", "Gustav Klimt": "gold/paint=3:12, cult/metal=1:5", "Claude Debussy": "cult+4@fullmoon, tour/sea=1:6", "Scott Joplin": "gold/song=3:12, happy/shop=1:6", "Frida Kahlo": "cult/cultures=2:10, cult/jungle=1:5",
"Sun Tzu": "att:all/fresh+8, def:all/hurt+8", "Hannibal": "att:elephant+20, att:land/hills+10", "Khalid ibn al-Walid": "att:mounted/desert+20, att:all/larger+8", "Joan of Arc": "att:all/faith+10, happy+4@war", "Themistocles": "att:ships/larger+15, prod/ports=1:4", "Zheng He": "gold/ships=1:6, r:searchlight+1", "Yi Sun-sin": "def:ships+25, att:ships/home+15", "Horatio Nelson": "att:ships/far+15, win>heal 3",
"Archimedes": "def:all/walls+12, sci+2@coast", "Hypatia": "sci/book=1:6, sci/stage=1:4", "Ibn Sina": "health+6, sci/school=1:5", "Isaac Newton": "sci%8, sci/farm=1:3", "Ada Lovelace": "sci/works_=2:10, sci/song=2:6", "Marie Curie": "sci/mine=2:8, sci/power=3:9", "Katherine Johnson": "sci/projects=4:16, r:space%+8",
"Zhang Qian": "gold/desert=1:5, r:routes+1", "Magellan": "move:ships+1, food/deep=1:5", "Sacagawea": "food/river=1:5, move:recon+1", "Roald Amundsen": "food/ice=2:8, health+6@cold", "Neil Armstrong": "cult+3@fullmoon, tour/projects=3:12", "Yuri Gagarin": "r:space%+12, happy/projects=2:8", "Valentina Tereshkova": "prod/worlds=4:16, sci/skies=2:8", "Mae Jemison": "health/worlds=4:16, sci/cultures=2:10",
"Ines Okafor": "sci/worlds=2:12, tech>honor 4",
"Tomas Reyk": "cult/paint=1:5, happy+3@night",
"Suri Vale": "happy/song=2:8, loyal+1",
"Bao Lindqvist": "prod/worlds=2:12, cost:ships-8",
"Mara Adeyemi": "gold/worlds=2:12, route>gold 30",
"Brother Anselm Oyelaran": "faith+2, happy+4@faith",
"The Listener of the Belt": "sci+2@faith, faith+1@night",
"Leila Haddad": "loyal+2, happy/policies=1:4",
"Commodore Wren Castellan": "move:space+1, xp+2",
"Yuki Marsh": "food/worlds=1:8, r:space%+5",
"Oru-of-the-Ninth-Tide": "sci/shore=1:8, sci/book=1:5",
"Hask Tel Vennor": "tour/paint=2:10, cult+2",
"Quill": "happy/song=2:10, cult/peaks=1:5",
"Architect Dorn Uluru": "prod/hills=2:10, build+8",
"Zhi Marrow": "gold/shop=2:12, gold+4",
"Seer Amaranth": "cult/temple=2:8, faith+2",
"The Pilgrim Ndiaye": "faith+3, food+3@faith",
"Chancellor Ivo Strand": "loyal+2, gold/friends=2:10",
"Fleetmother Krax": "att:all+4, xp+3",
"Pathfinder Senna Moreau": "move:space+1, food/worlds=1:10",
"The Archivist": "sci/book=3:15, tech>honor 10",
"Sorrel of Two Suns": "tour/works=2:12, cult+3",
"Echo Nine": "happy/song=3:15, cult+3@night",
"Vast Tamsin": "prod/works_=3:18, cost:wonder-10",
"The House of Osei": "gold/routes=2:16, gold/worlds=2:16",
"Last Prophet Ilhan": "faith+4, loyal+1",
"The Quiet One": "happy+6@peace, health/woods=1:8",
"Speaker Amina Rho": "loyal+3, sci/friends=2:12",
"Lord Admiral Thessaly": "att:all+6, win>honor 8",
"Wayfarer Juno Bright": "move:space+2, sci/worlds=1:12"}

## City states: what the one they are sworn to gains, beyond their gift each turn.
const STATES = {
"Tyre": "Purple sails | gold/ports=2:10, favor>gold 40", "Byblos": "Cedar and scroll | sci/book=1:6, prod/forest=1:4", "Palmyra": "Bride of the desert | gold/desert=1:6, att:mounted/desert+15", "Argos": "Hera's shield | def:melee/beside+15, win>honor 4", "Dodona": "Leaves that speak | fullmoon>third 1, cult/forest=1:4", "Bukhara": "The silk knot | gold/routes=2:12, sci/faiths=1:4",
"Kish": "First to sow | food/river=1:6, food/farm=1:4", "Great Zimbabwe": "Dry stone kings | armor/quarry=6:24, prod/stone=2:8, cost:walls-20", "Rapa Nui": "Living faces | cult/shore=1:6, sci/sea=1:4", "Nan Madol": "Built on the reef | food/shallow=1:6, prod/shallow=1:3", "Ragusa": "Liberty is not sold | gold/friends=2:12, peace>gold 40", "Kathmandu": "Hidden valley | can:peaks, cult/temple=2:6",
"Hattusa": "Iron before anyone | cost:melee-10, prod/metal=2:8, armor+15", "Caral": "City without walls | happy+6@peace, food+3@peace", "Cahokia": "Woodhenge | food/grass=1:6, eclipse>honor 25", "Armagh": "Island of scribes | cult/book=2:8, work>idea 1", "Beirut": "Mother of laws | crime+8, sci/policies=1:5", "Doha": "Divers' songs | gold/fish=2:8, cult/fish=1:4", "Durban": "Warm current | tour/shore=2:10, happy+4@coast", "Havana": "Rumba until dawn | cult/song=2:10, gold/plant=2:8, happy+4@night", "Kuala Lumpur": "Muddy confluence | prod/river=1:6, gold/cultures=2:6", "Nassau": "No prey, no pay | cost:ships-10, win>gold 6", "Algiers": "Tribute of the straits | cost:ships-10, gold/ports=2:8",
"La Paz": "Market of witches | food/peaks=2:8, gold/peaks=1:5, r:heal+4"}

## Favors: [what they ask, how to do it as a rule the world can check, words, relations, extra gift]. See clans.gd.
const FAVORS = {
"Tyre": ["Murex for the vats", "ports:2", "Hold two coastal cities, so that our dyers never lack shells", 22, "gold 60"], "Byblos": ["Reeds and words", "tech:Writing", "Learn Writing. We are tired of explaining our letters by hand", 22, "third 2"], "Palmyra": ["Lamps on the desert road", "routes:2", "Keep two trade routes running, and our wells will water your camels", 22, "gold 70"], "Argos": ["Funeral games", "wins:2", "Win two battles, so that our poets have something to sing over the wine", 24, "drill 1"],
"Dodona": ["Quiet the bronze", "peace", "Be at war with nobody. The oaks will not speak over drums", 24, "third 2"], "Bukhara": ["A mind for every loom", "tech:Philosophy", "Learn Philosophy and send us someone to argue with", 24, "idea 1"], "Kish": ["The great sowing", "farms:4", "Work four farms, and show the river it was right to choose you", 20, "food 40"], "Great Zimbabwe": ["No mortar", "built:City walls", "Raise City walls in one of your cities. Our masons will know if you cheated", 22, "prod 60"],
"Rapa Nui": ["Leave the palms standing", "wild:5", "Keep five wooded tiles untouched. We remember what happens otherwise", 24, "honor 40"], "Nan Madol": ["Stones on the water", "boats:2", "Work two fishing boats, and we will teach you what the reef forgives", 20, "food 45"], "Ragusa": ["A clean ledger", "gold:200", "Keep 200 gold in your stores. We only sign with the solvent", 22, "gold 50"], "Kathmandu": ["The high pass", "hills:3", "Hold three hills or mountains in your lands", 20, "heal 40"],
"Hattusa": ["Bring us the tablet", "tech:Laws", "Learn Laws, so that the treaty between us can be written twice", 22, "prod 50"], "Caral": ["Flutes, not spears", "music", "Bring a piece of music, or a great artist, into your cities", 24, "people 2"], "Cahokia": ["Feast for the mound", "pop:10", "Let one of your cities reach ten residents", 22, "everyone 1"], "Armagh": ["The lost page", "works:2", "Keep two great works safe. We would like to copy them", 24, "work Artifact"],
"Beirut": ["Type and ink", "built:Library", "Raise a Library. We will send the first hundred books", 20, "third 2"], "Doha": ["Before the pearl season", "ships:2", "Put two ships to sea and keep the sandbars free of raiders", 22, "gold 80"], "Durban": ["Clear water", "built:Harbor", "Build a Harbor, and we will show your children the waves", 20, "loyal 8"], "Havana": ["Carnival", "influence", "Earn 60 influence from today. Come with a band", 24, "honor 45"],
"Kuala Lumpur": ["Drain the pit", "mines:2", "Work two mines, and we will trade you pumps for picks", 20, "prod 70"], "Nassau": ["Sweet trade", "camp", "Break a barbarian camp that hunts the same ships as we do", 26, "troop 1"], "Algiers": ["Safe harbour", "built:Harbor", "Raise a Harbor where our captains may refit", 24, "gold 60"],
"La Paz": ["Llamas for the altiplano", "camp", "Break a barbarian camp on the roads our herders use", 26, "troop 1"]}

## A resolution in force touches each people by how it lives.
const RESOLUTIONS = {
"Trade standards": "gold/ports=1:4, gold/shop=1:3", "Heritage accord": "tour/works=2:8, tour/natural=2:6", "Freedom of faith": "happy/faiths=2:8, cult/faiths=1:4", "Scholars' exchange": "sci/friends=1:6, sci/routes=1:4", "Arms limitation": "happy+4@peace, prod+3@peace", "Embargo": "prod/works_=1:4, gold/farm=1:3", "World's fair": "tour/built=1:8, cult/lux=1:4", "Collective security": "def:all/home+15, loyal+3@peace",
"Climate pact": "health/wild=1:8, prod/windmill=2:8", "Planetary defense": "def:all/walls+10, r:ward%+10, armor+20", "Orbital commons": "r:space%+10, sci/projects=2:8", "Colonial rights": "loyal/worlds=3:15, food/worlds=2:10", "Galactic commons": "gold/worlds=5:25, move:space+1", "Cosmic heritage": "cult/worlds=2:12, tour/worlds=5:25"}

## Held by whoever saw the last one from their own lands, until the next.
const SKY = {
"Solar eclipse": "Black sun | sci+4, faith+2, cult+3, att:all/dawn+15, win>honor 5", "Lunar eclipse": "Red moon | cult+4, happy+5@night, food+3, att:all/night+20, great>third 1"}

## Buildings, on top of what they always did. They count in their own city.
const BUILD = {
"Palace": "Seat of power | loyal/towns=1:6, gold/friends=1:4", "Library": "Quiet rooms | sci/book=2:6", "Workshop": "Good tools | prod/quarry=1:3", "Market": "Stalls for all | gold/lux=2:6, gold/farm=1:2", "Monument": "Remember them | loyal+3, win>honor 1", "Garden": "Shade | happy+3, health/river=1:3", "Watermill": "The wheel turns | food/farm=1:3, prod/river=1:3", "Barracks": "Muster | prod/guards=1:3, army+5", "Stable": "Foals | army+4, prod/pasture=1:3", "City walls": "Watchfires | loyal+2, guard+4", "Temple": "Open doors | happy+3@faith, cult/relic=1:3",
"Aqueduct": "Sweet water | food/peaks=2:6, food/hills=1:3", "Bathhouse": "Steam and gossip | happy+4, cult/cultures=1:3", "Sawmill": "Straight planks | prod/mill=2:6, gold/forest=1:3", "Theater": "Opening night | cult/book=1:4, cult/song=1:3", "Park": "Sunday | happy+5, tour/wild=1:5", "Train station": "On time | gold/road=1:5, prod/towns=1:5", "Sacred site": "Bells | faith+1, cult/pop=1:3", "Manor": "Tenants | food/farm=1:5, gold/farm=1:4", "Guild hall": "Master pieces | gold/works_=2:6, prod/lux=1:4", "Museum": "Hushed halls | tour/works=2:10, sci/dig=2:6",
"Factory": "Second shift | prod/mine=1:6, prod/metal=2:8", "Fusion plant": "Small sun | prod%10, clean+15", "Antimatter reactor": "Mirror fire | prod%15, sci%10", "Foundry": "White heat | army+8, prod/mine=1:5", "Refinery": "Fractions | gold/power=2:6, prod/power=1:4", "Electronics plant": "Clean room | prod/school=2:8, gold/school=1:5", "Spaceport": "Countdown | tour+6, sci/projects=2:10", "School": "Slates | sci/pop=1:3, loyal+1", "University": "Quadrangle | sci/school=1:5, sci/cultures=1:4", "Courthouse": "Fair hearing | gold/cultures=1:4, happy+2", "Hospital": "Night ward | mend+2, food/pop=1:4", "Recycling center": "Nothing wasted | prod/pop=1:5, health+4",
"Granary": "Full by winter | food+2@winter, food/river=1:2", "Harbor": "Cranes | food/fish=1:4, prod/shallow=1:3", "Observatory": "Clear nights | sci+3@night, sci/peaks=1:4", "Amphitheater": "Encore | cult/stage=1:3, happy+3", "Bank": "Vault | gold%5, gold/shop=1:4", "Laboratory": "Controlled trials | sci/plant=1:4, sci/metal=1:5", "Stock exchange": "Opening bell | gold/routes=2:14, gold/works_=1:6", "Broadcast tower": "On the air | cult/song=2:10, loyal/towns=1:5", "Airport": "Arrivals | tour/wonders=3:12, tour/natural=4:12", "Research lab": "Peer review | sci/allies=2:8, sci/school=2:8", "Arcology": "City in a tower | happy+8, food/pop=1:10, clean+15", "Quantum lab": "Both at once | sci%10, sci+6@newmoon",
# The halls no other people can raise.
"Murex dye works": "Royal purple | gold/shallow=1:6, cult/lux=1:4", "Papyrus house": "Rolls from the delta | sci/flood=1:4, sci/wet=1:4", "Great Enclosure": "Walls without corners | armor+20, prod/quarry=2:6", "Printing quarter": "Late editions | sci/book=2:10, loyal/book=1:4", "Cigar hall": "The reader's chair | gold/plant=2:8, happy+4", "Scriptorium": "Gold leaf | cult/book=2:8, sci/relic=2:6",
"Nilometer": "Taxes by the cubit | food/flood=2:10, gold/flood=1:5", "Ballcourt": "The rubber ball | happy+5@war, win>honor 4, cult/lux=1:4", "Basilikoi": "Royal pages | prod/captured=1:6, xp+2", "Caravanserai": "Four hundred camels | gold/desert=1:6, gold/routes=2:12", "Kurgan": "Gold for the dead | cult/grass=1:5, win>gold 6", "Terrace farm": "Steps of maize | food/hills=2:8, food/peaks=1:4", "Imperial academy": "Eight-legged essays | sci/pop=1:6, loyal+3", "Heiau": "Tide altar | cult/sea=1:5, food/fish=1:5, health+5", "Mead hall": "Boasts | prod/ships=1:6, win>loyal 1", "Pairidaeza": "Walled paradise | happy+6, cult/desert=1:5", "Tenshu": "White heron | armor/guards=6:30, prod+2@walled",
"Chinampa": "Floating fields | food/lake=3:15, food/wet=2:10, food/river=1:5", "Iron forge": "Meroë's furnaces | prod/metal=2:10, sci/metal=1:4", "Sun lodge": "Four days of dance | cult/savannah=1:5, cult/grass=1:4, r:heal+3", "Land-grant college": "Agriculture and mechanics | sci/farm=1:6, food/school=1:4", "Apadana": "Gifts of nations | gold/cultures=2:10, gold/towns=1:5", "Registan": "Blue tiles | cult/captured=1:6, cult/desert=1:4", "Coffee house": "Kaffee und Zeitung | sci/friends=1:5, cult/song=2:6", "Mahavihara": "Nine storeys of books | sci/faiths=2:8, sci/book=1:5", "Gopuram": "A thousand painted gods | tour/temple=4:8, gold/temple=2:6", "Svan tower": "One door, high up | def:all/hills+8, armor/hills=5:20", "Sukiennice": "Cloth and salt | gold/pasture=2:8, gold/friends=1:5", "Sankore hall": "Books worth more than gold | sci/river=1:6, gold/book=3:9",
"Bruk": "Bar iron | prod/forest=1:5, prod/mine=2:8", "Trelleborg": "A perfect circle | prod/ships=1:5, armor+15, att:melee/coast+5", "Wat": "Saffron at dawn | cult/wet=1:5, happy+5@faith", "Kaiserpfalz": "The court is on its way | gold/towns=1:7, loyal/towns=1:5", "Ispán castle": "Forty villages | food/grass=1:5, loyal+4", "Motte and bailey": "Up in a fortnight | prod/captured=2:8, armor+25", "Riad": "Water in the courtyard | happy+4@desert, gold/plant=2:6", "Meeting house": "Friends in council | loyal+3, gold/pop=1:4, happy+3", "Palatine school": "Alcuin's class | sci/temple=3:6, cult/school=1:4", "Madrasa": "Stipends | sci+3@faith, sci/pop=1:4", "Külliye": "Soup, books, prayer | health+5, sci/temple=2:4, food+2", "Ibadat Khana": "Thursday debates | sci/faiths=2:10, happy/faiths=1:5",
"Hacienda": "Herds on the llanos | food/savannah=1:5, food/pasture=2:8", "Hermitage": "A palace of pictures | cult/paint=3:12, tour/paint=2:10", "Nemeton": "No roof but oak | cult/wild=1:6, health/wild=1:6", "Hall of Worthies": "Worthies' leave to read | sci/book=2:8, tech>honor 1", "Candi bentar": "The split gate | gold/shallow=1:5, gold/ports=1:4", "Longhouse": "Ten families, one fire | prod/woods=1:5, happy+4, food/pop=1:4", "Kilombo": "Every stranger a soldier | army+8, prod/savannah=1:5, loyal/cultures=1:5", "Basilica": "Gold tesserae | cult/relic=2:8, gold/relic=2:6", "Exerzierhaus": "Drill in all weathers | army+8, xp+3", "Misión": "Bell over new ground | faith+2, food/farm=1:4, cult/cultures=1:4", "House of Wisdom": "Weighed in gold | sci/book=3:12, sci/routes=1:5",
"Tablet house": "Sworn before Shamash | sci/captured=1:5, prod/river=1:4", "Royal library": "Return by the third day | sci/captured=2:8, sci/dig=2:8", "Ziggurat": "Stair for a god | cult/river=1:5, armor+10, cult/temple=2:4", "Processional way": "Lions in blue | cult/wonders=2:12, tour/wall=3:9", "Arogyasala": "Honey, sesame, camphor | health+12, food/lake=1:5", "Marae": "Standing ground | cult/shore=1:5, loyal+5, cult/friends=1:5", "Edubba": "He who does not finish is beaten | sci/built=1:5, gold/built=1:4", "Mortuary temple": "Millions of years | cult/desert=1:5, cult/stone=2:6", "Odeon": "Panathenaic prizes | cult/song=2:8, cult/stage=2:8", "Syssitia": "Black broth | army+10, xp+3, happy-2",
"Straight road": "Eighteen hundred li | prod/road=1:6, prod/wall=2:6", "Rostra": "Beaks of taken ships | win>honor 3, cult/captured=1:6", "Stele field": "Doors that never open | cult/stone=2:8, cult/quarry=2:6", "Cothon": "A harbor within a harbor | gold/deep=1:5, prod/ships=2:10", "Imperial observatory": "Dom Pedro's comet | sci+4@night, sci/jungle=1:5, eclipse>third 2", "Wagon ring": "Always packed | food/riders=1:6, food/grass=1:5", "Feitoria": "Pepper by weight | gold/lux=3:12, gold/deep=1:4", "Polder mill": "Below the sea | food/shallow=1:5, food/wet=2:8, prod/windmill=2:6", "City of David": "Hezekiah's tunnel | armor+20, cult/song=2:6, health+4", "Forum": "Everyone passes here | gold/road=1:5, gold/stage=1:4, loyal+3", "Stupa": "Eighty-four thousand | cult/routes=1:5, happy/temple=3:6",
"Ger camp": "Felt and mare's milk | food/herd=2:8, army+5", "Playhouse": "Penny in the pit | cult/book=2:8, gold/stage=2:6", "Ikanda": "Warriors' ring | army+10, food/herd=1:4", "Salon": "Conversation as an art | cult/paint=2:8, sci/works=1:6"}

## Great works, relics, artifacts and fossils, where they are kept.
const WORKS = {
"The Iliad": "att:melee+6, win>honor 5", "The Odyssey": "gold/sea=1:6, r:sea+1", "Ode to Aphrodite": "happy+6, food+3@spring", "The Histories": "sci/cultures=2:8, cult/captured=1:6", "Quiet Night Thought": "cult+3@fullmoon, loyal+5", "The Tale of Genji": "cult/pop=1:5, happy+4@spring", "Masnavi": "faith+2, happy+3, cult/faiths=1:4", "The Divine Comedy": "cult/temple=3:6, crime+8", "Hamlet": "cult/stage=2:10, gold/stage=2:8", "Sonnet 18": "food+4@summer, cult+3@summer", "Don Quixote": "att:mounted/larger+10, cult/windmill=3:9", "Pride and Prejudice": "gold/pop=1:6, happy+5@peace", "War and Peace": "cult+4@war, cult+4@peace, def:all/snow+12",
"Along the River During the Qingming Festival": "gold/river=2:10, gold/shop=2:6", "The Birth of Venus": "tour/shore=2:10, food+3@coast", "Mona Lisa": "tour+14, cult+3", "The Creation of Adam": "cult/temple=3:9, great>people 1", "Judith Slaying Holofernes": "att:all/stronger+12, crime+5", "The Night Watch": "guard+8, def:all/night+15, tour+4", "Aristotle with a Bust of Homer": "sci/book=2:8, cult/dig=1:5", "Girl with a Pearl Earring": "gold/lux=2:8, tour+7", "Young Woman with a Water Pitcher": "health+8, happy+4", "The Great Wave": "r:ward%+10, cult/sea=1:7, att:ships+8", "Fine Wind, Clear Morning": "cult/peaks=2:8, tour+5@summer", "Impression, Sunrise": "gold/ports=1:7, tour+6@coast", "Bridge over a Pond of Water Lilies": "happy/lake=2:8, food/lake=1:5", "The Starry Night": "tour+8@night, sci+4@night", "Wheat Field with Cypresses": "food/farm=1:7", "Sunflowers": "food+4@summer, tour+6", "The Kiss": "happy+8, gold/metal=2:8", "The Two Fridas": "cult/cultures=3:12, loyal/cultures=2:8",
"O Vis Aeternitatis": "health+6, faith+2@night", "Spring": "food+6@spring, happy+5@spring", "Prelude in C": "sci/school=1:6, happy+3", "Toccata and Fugue in D minor": "cult/temple=2:8, faith+3@night", "Eine kleine Nachtmusik": "cult+4@night, tour+5@night", "Rondo alla Turca": "att:gun+6, happy+4@war", "Für Elise": "loyal+7, happy/school=1:5", "Fifth Symphony": "r:pow+3, win>loyal 2", "Ode to Joy": "*happy+4, gold/allies=3:12, r:votes+1", "Nocturne in E-flat": "happy+6@night, gold+5@night", "Swan Lake": "cult/lake=2:8, tour/stage=3:9", "Dance of the Sugar Plum Fairy": "happy+10@winter, gold+6@winter", "Clair de Lune": "cult+6@fullmoon, tour+8@fullmoon", "Maple Leaf Rag": "gold/song=3:12, happy+4", "The Entertainer": "gold/stage=3:12, tour+5",
"Ketef Hinnom scrolls": "sci/faiths=1:6, faith+2", "Ankh of Thutmose IV": "health+8, faith+1", "Piprahwa urn": "faith+2, cult/temple=1:5", "Gundestrup cauldron": "happy+5, food/wet=1:5", "Magdala Stone": "sci+3, faith+2", "Holy Chalice of Valencia": "gold+4, tour+6, faith+1", "Kanishka casket": "gold/routes=1:6, faith+2", "Codex Sinaiticus": "cult/book=1:6, sci+3", "Seven-Branched Sword": "att:melee+5, loyal+4", "Cross of Justin II": "faith+2, gold+4", "Bell of Saint Patrick": "happy+4, faith+2", "Lindisfarne Gospels": "cult/shore=1:5, cult/book=1:5", "St Cuthbert Gospel": "sci+3, loyal+4", "Ardagh Chalice": "food/farm=1:5, faith+2", "Monymusk Reliquary": "loyal+5, att:all/hills+4", "Bell of King Seongdeok": "happy+6, faith+2", "Tassilo Chalice": "gold+3, happy+4", "Derrynaflan Paten": "food+3, faith+1", "Book of Kells": "tour+8, cult/book=1:5", "Victory Cross": "att:all/stronger+6, faith+1", "Aleppo Codex": "sci/book=1:6, faith+2", "Holy Lance": "r:pow+1, faith+1", "Cross of Lothair": "gold+5, loyal+4", "Hammer of Skåne": "att:all/snow+5, faith+1", "Chola Nataraja": "cult/song=1:6, faith+2", "Crosier of Clonmacnoise": "faith+2, cult/river=1:4", "Cross of Cong": "faith+2, tour+4", "Emerald Buddha": "happy+3, tour+6, faith+2", "Double-headed serpent": "att:melee/fresh+5, cult/jungle=1:5", "Golden Stool of Asante": "loyal+8, r:votes+1",
"Trundholm sun chariot": "food+4@summer, eclipse>prod 60", "Dead Sea Scrolls": "sci/desert=1:7, sci/faiths=2:8", "Crown of Thorns": "*happy+2, tour+8, faith+3", "Bimaran casket": "gold/routes=2:10, cult/faiths=2:6", "Tooth of the Buddha": "r:rain+1, *food+1, faith+2", "Antioch chalice": "health+10, cult/plant=1:6", "Blue Qur'an": "sci+5@night, cult/book=2:8, faith+2", "Reliquary of Sainte Foy": "gold/relic=5:15, crime+8", "Iron Crown of Lombardy": "loyal+2, loyal+6", "Shrine of the Three Kings": "gold+8, tour/relic=4:12, faith+2", "Cloisters Cross": "cult/book=2:8, health+4, faith+2", "Shroud of Turin": "r:heal+5, tour+10, faith+3",
"Hoxne hand axe": "prod/quarry=2:6, sci/river=1:4", "Clovis point": "att:recon+15, food/game=2:8", "Flint arrowhead": "att:shot+6", "Laurel leaf of Volgu": "cult/quarry=2:6, prod+3", "Antler harpoon": "food/fish=2:8, food/ice=1:5", "Polished jade axe": "prod/forest=1:6, cost:infra-4", "Obsidian blade": "att:melee/fresh+8, gold/peaks=1:5", "Stone club head": "att:melee/wounded+8, camp>gold 30", "Venus of Willendorf": "food+3, happy+4, age>people 1",
"Standard of Ur": "att:mounted/beside+8, gold/herd=2:8", "Marble harp player": "cult/song=2:8, cult/stone=2:6", "William the hippopotamus": "happy+6, tour/river=1:6", "Complaint tablet to Ea-nāṣir": "gold/metal=4:16, happy-1", "Stele of Hammurabi": "crime+15, loyal+1", "Nebra sky disc": "sci+5@fullmoon, eclipse>idea 1", "Mask of Agamemnon": "att:all/city+6, gold/captured=2:8", "Bust of Nefertiti": "tour+10, cult/paint=2:8", "Mask of Tutankhamun": "tour+12, gold/desert=1:6", "Houmuwu ding": "prod/metal=3:12, loyal+4", "Monteleone chariot": "att:mounted/open+8, cult/road=1:5", "Panathenaic amphora": "food/plant=2:8, happy+5@summer", "Terracotta army": "def:all/massed+10, prod/guards=2:8", "Rosetta Stone": "sci/cultures=3:12, tech>gold 5", "Antikythera mechanism": "sci/skies=3:12, eclipse>third 3", "Mask of Pakal": "cult/jungle=1:7, sci/jungle=1:4", "Astrolabe of Umar ibn Yusuf": "r:searchlight+1, sci/ports=1:7", "Mask of Queen Idia": "att:all/larger+8, gold/ports=1:6", "Moctezuma's headdress": "cult/lake=2:8, r:tribute+2",
"Pioneer plaque": "tour+6, r:space%+4", "Wow! signal printout": "sci+5@night, cult+2", "Stardust collector": "sci+5, r:space%+4", "Hubble's VAR! plate": "sci/skies=2:8, sci+3", "Holmdel horn antenna": "sci+4, tour+5", "Event Horizon drives": "sci+6, gold+3", "Strelley Pool stromatolite": "food/shallow=1:4, health+5", "Allan Hills meteorite": "sci/ice=1:5, r:space%+4", "Pikaia": "sci/lake=1:5, health+4", "Tully monster": "tour+4, sci/river=1:4", "Nipponites": "sci/shore=1:5, happy+3", "Patagotitan thigh bone": "tour+7, food/grass=1:4", "Sarira casket of Gameunsa": "faith+2, sci/temple=1:5", "Samarkand Kufic Qur'an": "cult/book=2:8, faith+2", "Kongo crucifix": "loyal+4, faith+2", "Kartarpur Bir": "happy+5, food+4", "Communion chalice of Apollo 11": "r:space%+5, faith+3", "Lunar Bible": "sci+4, faith+3", "Crown of Nahal Mishmar": "prod/metal=2:8, cult+2", "Axe of Ötzi": "prod/forest=1:6, cost:infra-3", "Sutton Hoo helmet": "def:melee+8, tour+4", "Lewis chessmen": "happy+5, sci+2", "David Vases": "gold/lux=2:8, tour+4", "Galileo's telescope": "sci/skies=2:8, sci+3@night", "Harrison's H4": "r:sea+1, gold/ports=1:6", "Stephenson's Rocket": "prod/road=1:6, tour+4", "Edison's light bulb": "happy+4@night, sci+4@night", "Enigma machine": "r:agents+1, sci+3", "Sputnik 1": "r:space%+5, sci+3", "Apple I": "gold+5, sci+4", "Apollo 11 command module": "r:space%+6, tour+8", "Voyager Golden Record": "cult/song=2:8, cult+3", "Dickinsonia of Ediacara": "sci/desert=1:6, sci+2", "Charnia of Charnwood": "sci/school=1:5, sci+2", "Anomalocaris": "att:ships+6, sci/sea=1:5", "Hallucigenia": "sci+4, happy+3", "Opabinia": "happy+5, sci/shallow=1:4", "Trident trilobite": "att:melee+4, tour+3", "Eurypterus": "food/shallow=1:5, sci+2", "Cooksonia": "food/grass=1:5, sci+2", "Dunkleosteus": "def:ships+8, tour+5", "Gilboa tree stump": "prod/forest=1:6, sci/woods=1:4", "Meganeura": "att:air+6, sci/woods=1:4", "Crinoids of Crawfordsville": "cult/shallow=1:5, tour+3", "Dimetrodon": "food+3@summer, tour+5", "Helicoprion": "prod/shop=1:4, sci+3", "Coelophysis of Ghost Ranch": "sci/desert=1:5, att:recon+8", "Petrified log": "tour/desert=1:6, gold+2", "Sophie the Stegosaurus": "def:all/home+5, tour+6", "Pterodactylus": "att:air+6, sci+3", "Mesolimulus and its last walk": "move:recon+1, sci+2", "Plesiosaur of Lyme Regis": "sci/sea=1:5, tour+4", "Claw of Baryonyx": "food/fish=2:6, att:melee+4", "Archaefructus": "food+3@spring, cult/plant=1:4", "Fish within a fish": "food/fish=2:6, happy+3", "Mosquito in Baltic amber": "gold/lux=1:5, health+4", "Shoal of Green River": "food/lake=1:5, tour+3", "Megalodon tooth": "att:ships+6, tour+3", "Smilodon of La Brea": "att:all/wounded+5, tour+4", "Taung Child": "sci/savannah=1:6, sci/quarry=1:4", "Vertebra of Titanoboa": "sci/jungle=1:5, food/jungle=1:4", "Laetoli footprints": "sci/road=1:5, cult+2",
"Isotelus rex": "sci/shallow=1:6, tour+3", "Tiktaalik": "sci/wet=2:8, food/shore=1:4", "Ichthyosaur of Lyme Regis": "sci/sea=1:7, tour/sea=1:5", "Berlin Archaeopteryx": "att:air+8, sci+5", "Giraffatitan of Tendaguru": "tour+12, food/savannah=1:5", "Giant ammonite of Seppenrade": "sci/quarry=3:9, tour/quarry=2:6", "Fighting dinosaurs": "att:all/wounded+6, tour/desert=1:7", "Oviraptorid nest": "food/pop=1:6, happy+4", "Triceratops horridus": "def:mounted+12, tour+8", "Sue the Tyrannosaurus": "tour+16, att:all/fresh+4", "Lucy": "sci/savannah=1:8, great>third 1", "Lyuba the mammoth": "sci/tundra=1:8, sci/ice=1:6, food+3@winter",
"Dawn Without Air": "tour+8, cult+2@night",
"Forty Footprints": "tour+6, food/worlds=1:6",
"Helmet Songs": "happy+6, cult/song=1:4",
"Letters to the Blue": "loyal+3, sci+3",
"The Long Lens": "sci+4, tour/skies=2:10",
"Eclipse in Seven Parts": "tour+10, eclipse>honor 10",
"Concerto for No Wind": "happy+8, cult/worlds=1:5",
"Migration": "food+5, r:sight+1",
"The Slow Mural": "tour+12, cult+2",
"Portrait of a Galaxy Asleep": "tour+14, happy+3@night",
"Hymn on the Hydrogen Line": "cult+4, sci/worlds=1:8",
"What the Void Said Back": "sci+8, cult+2@night"}

## Natural wonders, for the city that holds them.
const NATURALS = {
"Polar Auroras": "sci+6@night, *happy+2@winter, tour+8@night", "Victoria Falls": "The smoke that thunders | food/river=2:12, tour+6", "Great Barrier Reef": "Living wall | food/shallow=2:14, sci/fish=2:8", "Mount Everest": "Roof of the world | r:sight+1, can:peaks, faith+3", "Mount Kilimanjaro": "Snow on the equator | food/savannah=2:10, att:all/hills+6", "Salar de Uyuni": "Mirror of salt | gold/desert=2:10, sci+5@fullmoon", "Redwood National Park": "Older than nations | prod/forest=2:10, happy/wild=1:8", "Grand Canyon": "Two billion years | sci/hills=2:10, tour+8", "Uluru": "The ground remembers | cult/desert=1:8, faith+4, r:heal+3", "Mount Fuji": "Seen from everywhere | *cult+1, cult/paint=2:8, food+3", "Giant's Causeway": "Forty thousand pillars | prod/stone=3:12, def:all/coast+10",
"Grand Prismatic Spring": "Colors that eat heat | sci+6, health+10", "Ha Long Bay": "Descending dragon | def:ships+20, food/shallow=1:7", "Zhangjiajie Pillars": "Floating hills | cult/woods=1:7, tour+7", "Delicate Arch": "Held up by nothing | cult/desert=1:6, tour+9", "Great Blue Hole": "Eye of the reef | sci/sea=1:8, r:searchlight+1", "Angel Falls": "It falls for eleven seconds | food/jungle=2:12, move:recon+1", "White Cliffs of Dover": "First sight of home | def:all/coast+15, loyal+6", "Pamukkale": "Cotton castle | health+18, gold+5", "Devils Tower": "Claw marks | cult/grass=1:7, loyal+1", "Eye of the Sahara": "Seen from the sky | sci/desert=2:12, r:space%+5", "Perito Moreno Glacier": "The ice still walks | food/ice=2:10, food/tundra=2:8, health+4",
"Meteor Crater": "Iron from heaven | prod/metal=4:16, cost:melee-8", "Avenue of the Baobabs": "Trees upside down | food/savannah=1:7, health/savannah=2:10, happy+4", "Iguazu Falls": "The devil's throat | prod/river=2:12, tour/jungle=1:7", "Niagara Falls": "Barrels and honeymoons | gold/river=2:12, happy+6", "Yosemite Valley": "Granite and granite light | tour/hills=2:10, health/peaks=3:12", "Galápagos Islands": "Fourteen beaks | sci+8, sci/game=3:9, tech>honor 2", "Matterhorn": "Because it is there | prod/peaks=3:12, xp+3", "Torres del Paine": "Blue towers | tour/peaks=3:12, food/grass=1:6", "Li River": "Ten thousand brush strokes | cult/river=1:8, food/river=1:6", "Lysefjord": "Water under the pulpit | att:ships+12, prod/shallow=1:6", "Bamboo Grove": "Wind through green | happy+8, build+8", "Crater Lake": "A mountain drowned | health/lake=4:16, sci+4",
"Kiama Blowhole": "The sea breathes | gold+6@coast, tour+5, r:sea+1", "Guanabara Bay": "River of January | gold/shallow=2:12, happy+5", "Parícutin": "Born in a cornfield | food/farm=2:10, prod+4", "Chocolate Hills": "Tears of a giant | gold/hills=2:10, happy+5@summer", "Socotra": "Dragon's blood | gold/plant=4:12, health+8, sci+3", "Mount Vesuvius": "Ash makes wine | food/plant=3:12, gold+6, cult/dig=2:8", "Table Mountain": "The tablecloth | gold/ports=2:12, r:routes+1", "Jeju Island": "Women of the sea | food/fish=3:12, happy+5", "Amazon River": "River sea | food/jungle=1:10, sci/jungle=1:8, health/jungle=1:8", "Komodo Island": "Here be dragons | att:melee/wounded+12, tour+9", "Puerto Princesa Underground River": "Dark tide | r:agents+1, gold/hills=1:6", "Cliffs of Moher": "Edge of the old world | cult/shore=1:8, cult/song=2:6",
"Milford Sound": "A thousand falls when it rains | food/sea=1:8, tour+8", "Land's End": "Where the land gives up | move:ships+1, gold/deep=1:7", "Mount Bromo": "Offerings to the smoke | faith+4, food/hills=1:6, cult+2@fullmoon", "Krakatoa": "Heard across an ocean | prod/sea=1:8, r:pow+2", "Thor Peak": "The longest drop | att:all/snow+15, armor+20", "Okavanga Delta": "The river that never finds the sea | food/wet=3:15, food/game=2:8", "Old Faithful": "Every ninety minutes | every 6>gold 25+honor 8, tour+6", "Dead Sea": "Nothing sinks | health+15, gold/desert=1:7", "Iceland": "Fire under ice | prod/power=5:15, prod+5, clean+10", "Acadia": "First light | cult+3@spring, food/taiga=1:6, tour+5@autumn", "Cenote Ik Kil": "Door to the rain god | food/jungle=1:7, r:rain+1, faith+2", "Yoshino Cherry Forest": "Thirty thousand trees | happy+12@spring, tour+12@spring, cult+2", "Hawaii Island": "Pele's workshop | food/sea=1:8, prod+4, faith+3, r:reach+30"}

## What the first of each kind of work on the land brings to its city.
const INFRA = {
"Farm": "food/flood=1:3", "Pasture": "health+2, food/grass=1:2", "Hunting lodge": "att:recon+4, food/wild=1:3", "Plantation": "gold/lux=1:4", "Mine": "prod/hills=1:3", "Quarry": "armor/quarry=3:12", "Lumber mill": "prod/woods=1:3", "Fishing boats": "gold/fish=1:4", "Windmill": "food/farm=1:3, prod+1", "Moai": "cult/shore=1:4, loyal+3", "Mulberry grove": "gold/routes=1:6", "Canal garden": "happy+3, food/river=1:4", "Reef islet": "food/fish=2:6, armor+6", "Pearl bank": "gold/lux=2:8, cult+1", "Tin dredge": "prod/metal=2:8", "Platform mound": "cult/pop=1:4, loyal+2",
"Standing stone": "cult+1@fullmoon", "Stone alignment": "sci+1@spring, sci+1@autumn", "Stone circle": "eclipse>honor 12, faith+1", "Earth mound": "loyal+2, cult+1@winter", "Earth tomb": "cult/stones=1:4, win>honor 1", "Fort": "guard+5, army+2", "Sea wall": "r:ward%+4, armor+8", "Oil well": "gold/power=2:4, prod+2", "Oil plant": "prod/shop=1:4", "Coal plant": "prod/works_=2:6", "Hydro dam": "food/river=1:5, prod/river=1:4", "Geothermal plant": "health+5, prod/peaks=2:6", "Wind farm": "clean+6, prod/grass=1:5", "Solar farm": "clean+6, prod/desert=1:6", "Nuclear plant": "sci/works_=1:6, prod+6", "Launch pad": "r:space%+3, tour+4", "Missile silo": "guard+10, def:all/home+4", "Power lines": "prod/built=1:4", "Water main": "health+3, food/farm=1:4", "Road": "gold/towns=1:2", "Railroad": "prod/road=1:5"}

const GOVERNORS = {
"Amara": "Seven locked granaries | lost>food 60, food/farm=1:5, food+4@winter", "Baldric": "Border watch | guard+8, prod/fort=3:9, def:all/hills+6", "Chiyo": "Bridges first | build+12, prod/river=1:5, cult/built=1:4", "Dario": "Every coin twice | gold/routes=2:12, gold/lux=2:6", "Esi": "Three chairs | sci/school=2:10, tech>honor 2, sci/river=1:4", "Farouk": "A friend in every port | gold/friends=2:10, favor>honor 15, r:votes+1", "Ingrid": "Lanterns on the docks | crime+20, gold/ports=1:7, loyal+5", "Joaquin": "Fireworks | happy+8@night, cult/stage=2:8, eclipse>honor 40", "Kamala": "Clean hands | health+15, food/pop=1:6, r:heal+4", "Lucan": "Open doors | happy/faiths=3:12, faith+2, cult/relic=2:6",
"Halima Voss": "Nine docks | prod+4, prod/works_=1:5",
"Ren Ishikawa": "Soil made by hand | food+4, happy+5",
"Cassius Thorne": "Night watch | guard+12, crime+6",
"Ottoline Grey": "Short laws | loyal+3, crime+8",
"Kwame Solari": "Every door open | gold+6, gold/shop=1:5",
"Ix of the Long Count": "The long count | gold+7",
"Tidewife Ulloo": "Eight books at once | sci+6, sci/book=1:4",
"Warden Skarr": "The uncrossed wall | guard+15, loyal+1",
"Sower Mott": "One garden | food+8, health+5",
"Facet Nine": "The choir of light | cult+3, faith+3"}
