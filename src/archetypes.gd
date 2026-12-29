extends RefCounted
## What a city state or a tradition is about. City states and cultural traditions read the same table, so a colour means the
## same thing on the map, in an audience and among the traditions of a people.

## [colour, emblem, in a few words], in the order in which they are always shown.
const ALL = {
"Agrarian": ["7cc27e", "../production/wheat", "Fields and full granaries"],
"Pastoral": ["f08a2c", "../production/ranch", "Herds, riders and open range"],
"Coastal": ["2f7fe6", "../production/tide", "Ships, harbors and the sea"],
"Military": ["d42a3c", "../production/sword", "Soldiers and strong walls"],
"Economic": ["f2c62e", "../production/wagons", "Trade, markets and coin"],
"Productive": ["9aa3ab", "../production/forge", "Workshops, mines and masons"],
"Scientific": ["22b8a8", "../production/scrolls", "Books, schools and the stars"],
"Cultural": ["9a55e0", "../production/masks", "Art, music and festivals"],
"Religious": ["f4f2ec", "../production/candles", "Shrines, pilgrims and faith"],
"Diplomatic": ["14785a", "../production/quill", "Treaties, councils and friends"]}

## Every city state by name: the forty-eight of a common world, those of history and the harbors among the stars.
const TOWNS = {
"Agrarian": "Kish; Caral; Tiwanaku; Santiago; Zanzibar; Lagash; Jiaozhi; Kotte; Hadramawt; Fezzan; Bunyoro; Kamarupa; Pandya; Lakhnauti; Kwararafa; Vatsa; Buyeo; Bavarians; Britons; Coosa; Choctaw; Managua; Ovimbundu; Kadamba; Chernihiv; Takrur; Po-ni; Pagaruyung; Mirrormoor",
"Pastoral": "Palmyra; Petra; Mogadishu; Reykjavik; Donghu; Jurchens; Magyars; Merkits; Naiman; Nogai; Qedar; Sibir; Tatars; Tuyuhun; Volga Bulgars; White Horde; Xianbei; Kitara; Shilluk; Wadai; Riyadh; Former Liang; Kerait; Trarza; Darfur; Asmaka; Picts; Bloemfontein; Zhangzhung",
"Coastal": "Tyre; Nan Madol; Durban; Nassau; Venice; Muscat; Apia; Aceh; Aden; Butuan; Cape Town; Hormuz; Jamaica; Mombasa; Massalia; Olbia; Emporion; Panormus; Pate; Rhodes; Sulu; Kition; Zeila; Rhapta; Dublin; Mahilaka; Kantoli; Sunda; Ryukyu; Bahrain; Brunei; Frisians; Sakalava; Gowa; Kedah; Montevideo; Bretons; Yue",
"Military": "Argos; Kathmandu; La Paz; Algiers; Valletta; Ahom; Alans; Antes; Ardiaei; Daulatabad; Diriyah; Galatia; Gorkha; Gwalior; Hesse; Khiva; Kidarites; Mewar; Moghuls; Ndebele; Punjab; Ziyarids; Sennar; Murong; Sistan; Rozvi; Don Cossacks; Bikaner; Serbs; Pontus; Thuringians; Wallachia; Palmares; Smolensk; Shawnee; Kazembe; Troy; Wilusa; Croats; Kabul; Rome; Saint Ember",
"Economic": "Bukhara; Doha; Singapore; Hong Kong; Monaco; Riga; Panama; Agadez; Aleppo; Astrakhan; Barcelona; Barus; Calicut; Dilmun; Flanders; Gao; Goa; Gujarat; Kano; Khotan; Kashgar; Lepcis; Loulan; Muziris; New Amsterdam; Pasai; Sijilmasa; Sogdians; Suyab; Taras; Tayma; Tondo; Thatta; Trebizond; Yarkand; Zawila; Maynila; Jenne-jeno; Santo Domingo; Paquime; Rostov; Gondwana; Threeways",
"Productive": "Great Zimbabwe; Hattusa; Kuala Lumpur; Cahokia; Dian; Gojoseon; Khami; Colchis; Panlongcheng; Shimao; Pretoria; Noricum; Mosul; Kakatiya; Sarawak; Malwa; Shu; Mysore; Kutai; Oss Anchorage; Tollgate",
"Scientific": "Byblos; Beirut; Maragheh; Timbuktu; Fez; Mansura; Valabhi; Taxila; Videha; Jaunpur; Gaochang; Bidar; Baekje; Song; Multan; Tahert; Lantern Rock",
"Cultural": "Rapa Nui; Havana; Benin City; Bali; Bono; Chandela; Gandhara; Igbo-Ukwu; Kuba; Kongo; Pegu; Pukara; Spiro; Etowah; Tairona; Vengi; Zuni; Bavaria; Quito; Guatemala; Wu; Travancore; Zaragoza; Kashmir; Teke; Zhongshan; Tarnovo; Kucha; Natchez",
"Religious": "Dodona; Lhasa; Armagh; Yerevan; Alodia; Futa Jallon; Guge; Mecca; Medina; Yathrib; Najran; Qarmatians; Harar; Luang Prabang; Tara; Kandy; Nepal; Lan Xang; Ladakh; Dvaravati; Madurai; Lihyan; Tsongkha; Qocho; Haripunjaya; Gajapati; Ifat; Kaabu; Quiet Harbor",
"Diplomatic": "Geneva; Ragusa; Malacca; Vilnius; Novgorod; Atropatene; Bithynia; Creek; Wendat; Powhatan; Cherokee; Halych; Jolof; Samhan; Shirvan; Lazica; Moldavia; Monrovia; Western Satraps; Kinda; Freetown; Libreville; Johor; Lozi; Bucharest; Ghassan; Kalat"}

## The families of traditions had names of their own before they followed the archetypes. Older saves still hold those.
const FORMER = {"Scholarly": "Scientific", "Maritime": "Coastal", "Martial": "Military", "Mercantile": "Economic", "Artisan": "Productive", "Devotional": "Religious"}

static var book = {}
static func named(name):
 if book.is_empty(): for k in TOWNS: for town in TOWNS[k].split("; "): book[town] = k
 return book.get(name, "")

## A scenario may say it outright. Otherwise the name settles it, or else the city whose gift this one has.
static func of(post):
 for k in [post.get("archetype", ""), named(post.get("label", "")), named(load("res://src/clans.gd").row(post)[0])]: if ALL.has(k): return k
 return "Cultural"

## The icon of its own that a city state wears (tools/state_icons.py), or else that of the city whose gift it has.
static var icons = {}
static func icon(name):
 if not icons.has(name):
  var plain = RegEx.create_from_string("[^a-z]+").sub(name.to_lower(), "_", true)
  icons[name] = "../states/" + plain if named(name) else ""
 return icons[name]
static func emblem(post):
 for name in [post.get("label", ""), load("res://src/clans.gd").row(post)[0]]: if icon(name): return icon(name)
 return "../production/city_state"

static func hue(k): return Color(ALL[k][0])
static func sign(k): return ALL[k][1]
static func about(k): return ALL[k][2]
