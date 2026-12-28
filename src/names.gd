extends RefCounted
## What each people calls its settlements, the places that mattered most to it first. A new settlement takes the first name
## on the list that no city or city state bears, so the name of a camp that is dispersed, abandoned or burned goes back into
## the pool and is given again. A capital keeps its own name from the table of peoples in rules.gd.
const POOL = {
"Egypt": "Thebes|Memphis|Alexandria|Heliopolis|Abydos|Elephantine|Sais|Tanis|Akhetaten|Avaris|Hermopolis|Edfu|Dendera|Bubastis|Rosetta|Pi-Ramesses|Kom Ombo|Herakleopolis|Asyut|Esna|Pelusium|Buto",
"Macedon": "Aigai|Alexandria|Thessalonica|Philippi|Amphipolis|Pella|Dion|Olynthus|Methone|Pydna|Edessa|Beroea|Stagira|Potidaea|Kassandreia|Bucephala|Alexandria Eschate|Herakleia|Therma|Mieza|Demetrias|Lysimachia",
"Mali": "Timbuktu|Djenné|Gao|Kangaba|Walata|Kirina|Taghaza|Dakajalan|Kumbi Saleh|Ségou|Diafarabé|Bamako|Kaarta|Nioro|Tadmekka|Dia|Mopti|Kayes|Bougouni|Sikasso|Kita|Araouane",
"Scythia": "Gelonos|Neapolis|Kamianka|Pazyryk|Arzhan|Olbia|Tanais|Panticapaeum|Bilsk|Kelermes|Solokha|Tolstaya|Chertomlyk|Berel|Trakhtemyriv|Kul-Oba|Ulandryk|Filippovka|Kostromskaya|Ak-Alakha",
"Inca": "Machu Picchu|Ollantaytambo|Quito|Vilcabamba|Písac|Cajamarca|Tumebamba|Choquequirao|Huánuco Pampa|Vilcashuamán|Sacsayhuamán|Chinchero|Vitcos|Hatun Xauxa|Tambo Colorado|Raqchi|Moray|Ingapirca|Pachacámac|Copacabana|Incallajta|Cusco",
"Tang": "Luoyang|Yangzhou|Chengdu|Guangzhou|Taiyuan|Dunhuang|Hangzhou|Suzhou|Bianzhou|Youzhou|Jingzhou|Quanzhou|Turpan|Kucha|Lanzhou|Mingzhou|Tanzhou|Xiangyang|Liangzhou|Fengxiang|Hongzhou|Chang'an",
"Hawaii": "Lahaina|Honolulu|Hilo|Waimea|Hōnaunau|Kawaihae|Wailuku|Līhuʻe|Kāneʻohe|Hāna|Waipiʻo|Keauhou|Kealakekua|Waikīkī|Kaunakakai|Hanalei|Hālawa|Lānaʻi|Kapaʻa|Puna|Kaʻū|Wailua",
"Norse": "Oslo|Bergen|Kaupang|Stavanger|Borgund|Tønsberg|Stiklestad|Hamar|Borg|Jorvik|Reykjavík|Brattahlíð|Lade|Avaldsnes|Skien|Sarpsborg|Gulating|Þingvellir|Skálholt|Garðar|Veøy|Trondheim",
"Persia": "Persepolis|Susa|Ecbatana|Pasargadae|Bactra|Sardis|Ctesiphon|Gordion|Rhagae|Anshan|Arbela|Samaria|Daskyleion|Zranka|Maracanda|Hecatompylos|Isfahan|Shiraz|Bam|Kerman|Gabae|Istakhr",
"Japan": "Kyoto|Nara|Edo|Osaka|Kamakura|Nagoya|Kiyosu|Gifu|Sakai|Hakata|Kanazawa|Hiroshima|Nagasaki|Sendai|Himeji|Kagoshima|Odawara|Matsumoto|Kōfu|Ise|Okayama|Azuchi",
"Aztec": "Texcoco|Tlacopan|Tlatelolco|Xochimilco|Chalco|Cholula|Cuauhnahuac|Azcapotzalco|Coyoacan|Iztapalapa|Malinalco|Tepeyacac|Culhuacan|Huexotla|Tollan|Oztoman|Tochpan|Coixtlahuaca|Tenayuca|Xoconochco|Huaxyacac|Tenochtitlan",
"Kush": "Napata|Kerma|Naqa|Musawwarat|Kawa|Nuri|Dongola|Faras|Sai|Buhen|Pnubs|Sanam|Qasr Ibrim|Wad ban Naqa|El-Kurru|Semna|Sedeinga|Amara|Soba|Hamadab|Dangeil|Meroe",
"Maya": "Tikal|Calakmul|Chichén Itzá|Copán|Uxmal|Yaxchilán|Caracol|Mayapán|El Mirador|Quiriguá|Bonampak|Piedras Negras|Cobá|Naranjo|Tulum|Toniná|Edzná|Lamanai|Xunantunich|Seibal|Dzibilchaltún|Izamal",
"Rome": "Ostia|Mediolanum|Neapolis|Pompeii|Capua|Ravenna|Londinium|Lutetia|Lugdunum|Augusta Treverorum|Aquileia|Hispalis|Tarraco|Emerita Augusta|Arretium|Brundisium|Verona|Aquincum|Vindobona|Leptis Magna|Bononia|Eboracum",
"Maurya": "Taxila|Ujjain|Sarnath|Sanchi|Tosali|Rajagriha|Vaishali|Kausambi|Varanasi|Mathura|Suvarnagiri|Bodh Gaya|Girnar|Shravasti|Champa|Pushkalavati|Nalanda|Tamralipti|Sopara|Bharhut|Indraprastha|Ahichchhatra",
"Mongolia": "Avarga|Khanbaliq|Shangdu|Khovd|Uliastai|Erdenet|Urga|Kharbalgas|Beshbalik|Sarai|Tabriz|Almaliq|Hohhot|Olgii|Dalanzadgad|Choibalsan|Darkhan|Arvaikheer|Tsetserleg|Sükhbaatar|Bayankhongor|Baljuna",
"England": "York|Canterbury|Winchester|Oxford|Bristol|Norwich|Plymouth|Liverpool|Manchester|Cambridge|Lincoln|Exeter|Nottingham|Birmingham|Newcastle|Dover|Southampton|Coventry|Durham|Leicester|Portsmouth|Hastings",
"Zulu": "Ulundi|kwaDukuza|Nodwengu|Eshowe|Umgungundlovu|Nobamba|Isandlwana|Ondini|Hlobane|Mlambongwenya|Emakhosini|Nongoma|Mahlabathini|Kambula|Esiklebheni|Gqokli|Nquthu|Melmoth|Babanango|Ntumeni|Mthonjaneni|Hluhluwe",
"France": "Lyon|Marseille|Versailles|Orléans|Reims|Bordeaux|Toulouse|Strasbourg|Ajaccio|Nantes|Lille|Avignon|Dijon|Tours|Rennes|Montpellier|Chartres|Nice|Grenoble|Rochefort|Calais|Amiens",
"United States": "New York|Boston|Washington|Chicago|Philadelphia|San Francisco|New Orleans|Los Angeles|Richmond|Baltimore|Charleston|St Louis|Detroit|Atlanta|Seattle|Houston|Denver|Savannah|Pittsburgh|Cleveland|Miami|Portland",
"Franks": "Tournai|Soissons|Metz|Paderborn|Ingelheim|Cambrai|Saint-Denis|Cologne|Worms|Nijmegen|Herstal|Laon|Fulda|Corbie|Compiègne|Quierzy|Thionville|Noyon|Attigny|Lorsch|Prüm|Echternach",
"Ayyubids": "Cairo|Aleppo|Hama|Homs|Kerak|Baalbek|Harran|Jerusalem|Bosra|Aden|Mayyafariqin|Edessa|Zabid|Damietta|Fustat|Ascalon|Hisn Kayfa|Taiz|Ajlun|Banias|Salamiyah|Alexandria",
"Ottomans": "Bursa|Edirne|Ankara|Izmir|Söğüt|Konya|Trabzon|Salonica|Gallipoli|Iznik|Amasya|Manisa|Sarajevo|Sivas|Diyarbakır|Kayseri|Erzurum|Belgrade|Adana|Antalya|Van|Skopje",
"Mughals": "Fatehpur Sikri|Delhi|Lahore|Allahabad|Kabul|Ajmer|Kashmir|Burhanpur|Aurangabad|Dhaka|Surat|Gwalior|Ahmedabad|Multan|Thatta|Patna|Kandahar|Srinagar|Jaunpur|Murshidabad|Lucknow|Panipat",
"Gran Colombia": "Caracas|Quito|Cartagena|Guayaquil|Medellín|Panamá|Cúcuta|Maracaibo|Valencia|Popayán|Angostura|Cali|Tunja|Santa Marta|Cumaná|Boyacá|Cuenca|Barquisimeto|Mompox|Pasto|Mérida|Riohacha",
"Russia": "Moscow|Novgorod|Kiev|Kazan|Smolensk|Vladimir|Pskov|Odessa|Yaroslavl|Tula|Sevastopol|Arkhangelsk|Astrakhan|Yekaterinburg|Suzdal|Omsk|Tver|Irkutsk|Rostov|Kherson|Tobolsk|Vladivostok",
"Iceni": "Venta Icenorum|Verulamium|Thetford|Snettisham|Saham Toney|Stonea|Durobrivae|Londinium|Calleva|Maiden Castle|Ratae|Lindum|Isurium|Mona|Burrough Hill|Danebury|Warham|Holkham|Caistor|Wandlebury|Ambresbury|Hod Hill",
"Korea": "Gyeongju|Pyongyang|Kaesong|Busan|Jeonju|Suwon|Gongju|Buyeo|Daegu|Andong|Hamhung|Uiju|Jinju|Gangneung|Jeju|Haeju|Naju|Chungju|Cheongju|Wonju|Ulsan|Gwangju",
"Majapahit": "Kediri|Tuban|Surabaya|Gresik|Singhasari|Daha|Demak|Blambangan|Palembang|Bubat|Malang|Kahuripan|Lamongan|Bedahulu|Pajajaran|Wengker|Lumajang|Panataran|Tumapel|Sadeng|Canggu|Hujung Galuh",
"Haudenosaunee": "Ganondagan|Oneida|Cayuga|Seneca Town|Tionontoguen|Caughnawaga|Oswego|Canajoharie|Kanadaseaga|Oquaga|Kanesatake|Akwesasne|Ossernenon|Gandougarae|Goiogouen|Schoharie|Onaquaga|Chonodote|Tuscarora|Grand River|Canandaigua|Totiakton",
"Ndongo": "Luanda|Matamba|Massangano|Cambambe|Ambaca|Pungo a Ndongo|Mbanza Kongo|Caxito|Malanje|Muxima|Kindonga|Benguela|Golungo|Dondo|Ndalatando|Icolo|Quissama|Libolo|Cassange|Holo|Lucala|Bengo",
"Byzantium": "Thessalonica|Nicaea|Antioch|Ravenna|Trebizond|Ephesus|Adrianople|Mystras|Nicomedia|Chalcedon|Caesarea|Smyrna|Athens|Corinth|Cherson|Amorium|Dyrrhachium|Monemvasia|Edessa|Philippopolis|Attaleia|Iconium",
"Prussia": "Berlin|Königsberg|Breslau|Danzig|Magdeburg|Stettin|Brandenburg|Frankfurt an der Oder|Halle|Marienburg|Tilsit|Cottbus|Küstrin|Spandau|Rheinsberg|Glogau|Elbing|Memel|Kolberg|Minden|Posen|Neuruppin",
"Castile": "Burgos|Seville|Madrid|Salamanca|Valladolid|Segovia|Córdoba|Ávila|León|Granada|Santiago de Compostela|Cádiz|Murcia|Cuenca|Medina del Campo|Palos|Badajoz|Bilbao|Soria|Zamora|Jaén|Palencia",
"Abbasids": "Samarra|Kufa|Basra|Raqqa|Merv|Damascus|Mosul|Fustat|Wasit|Nishapur|Mecca|Medina|Rayy|Anbar|Balkh|Isfahan|Bukhara|Tarsus|Kirkuk|Tikrit|Gundeshapur|Siraf",
"Akkad": "Kish|Nippur|Sippar|Tell Brak|Eshnunna|Mari|Ebla|Assur|Tuttul|Azupiranu|Tell Leilan|Nagar|Der|Gasur|Umma|Adab|Lagash|Kazallu|Dur-Akkad|Urkesh|Tutub|Akshak",
"Assyria": "Assur|Kalhu|Dur-Sharrukin|Arbela|Harran|Guzana|Shibaniba|Kar-Tukulti-Ninurta|Imgur-Enlil|Arrapha|Nisibis|Carchemish|Til Barsip|Tushhan|Balawat|Ekallatum|Shubat-Enlil|Karana|Kilizu|Tarbisu|Dur-Katlimmu|Isana",
"Sumer": "Ur|Eridu|Lagash|Nippur|Kish|Umma|Larsa|Girsu|Shuruppak|Adab|Isin|Sippar|Bad-tibira|Der|Zabala|Akshak|Larak|Kutha|Hamazi|Nina|Kisurra|Kuara",
"Babylon": "Borsippa|Sippar|Kutha|Kish|Nippur|Uruk|Ur|Larsa|Dilbat|Opis|Tayma|Isin|Der|Mari|Eridu|Dur-Kurigalzu|Harran|Marad|Eshnunna|Rapiqum|Hit|Kazallu",
"Khmer": "Hariharalaya|Yasodharapura|Koh Ker|Banteay Srei|Preah Khan|Isanapura|Phimai|Preah Vihear|Banteay Chhmar|Lavo|Phnom Penh|Beng Mealea|Longvek|Oudong|Sambor|Bhavapura|Mahendraparvata|Vat Phou|Battambang|Kampong Thom|Angkor Borei|Phanom Rung",
"Māori": "Maketū|Kāwhia|Waitangi|Rotorua|Tūranga|Whakatāne|Ōtākou|Hokianga|Kororāreka|Tauranga|Kaikōura|Ōrākei|Rangiriri|Pārihaka|Waikaremoana|Ngāruawāhia|Taupō|Whanganui|Kaiapoi|Wairau Bar|Ōhinemutu|Heretaunga",
"Athens": "Piraeus|Eleusis|Marathon|Delphi|Laurion|Brauron|Megara|Delos|Thorikos|Sounion|Amphipolis|Thurii|Salamis|Chalcis|Eretria|Phaleron|Rhamnous|Acharnae|Byzantion|Naxos|Potidaea|Lemnos",
"Sparta": "Amyklai|Gytheion|Sellasia|Taras|Pylos|Messene|Argos|Olympia|Tegea|Kythera|Mantinea|Helos|Therapne|Leuctra|Prasiai|Epidauros Limera|Las|Geronthrai|Pellana|Thouria|Karyai|Methone",
"Qin": "Yong|Yueyang|Linzi|Handan|Daliang|Chengdu|Luoyang|Xinzheng|Shouchun|Jicheng|Langya|Nanhai|Jiuyuan|Taiyuan|Ying|Guiji|Longxi|Hanzhong|Nanyang|Shangdang|Changping|Dongjun",
"Aksum": "Adulis|Yeha|Lalibela|Matara|Qohaito|Gondar|Hawulti|Debre Damo|Aratou|Wuqro|Keskese|Senafe|Harar|Zeila|Dahlak|Mekelle|Adwa|Tokonda|Massawa|Meqaber Ga'ewa|Zafar|Asmara",
"Carthage": "Utica|Gadir|Hadrumetum|Kerkouane|Hippo Regius|Lilybaeum|Panormus|Leptis Magna|Carthago Nova|Tharros|Nora|Motya|Ebusus|Sabratha|Oea|Thapsus|Lixus|Malaka|Tingis|Sulci|Akra Leuke|Caralis",
"Brazil": "São Paulo|Salvador|Brasília|Ouro Preto|Recife|Petrópolis|Belém|Manaus|Porto Alegre|Fortaleza|Olinda|Curitiba|Belo Horizonte|Santos|São Luís|Paraty|Florianópolis|Natal|Goiânia|Vitória|Cuiabá|Maceió",
"Huns": "Aquincum|Szeged|Tápiószentmárton|Sirmium|Margus|Naissus|Durostorum|Singidunum|Viminacium|Savaria|Tokaj|Bátaszék|Pannonhalma|Balamber|Nagyszéksós|Uldin|Bleda|Ruga|Octar|Ellac|Dengizich|Ernak",
"Portugal": "Porto|Coimbra|Guimarães|Braga|Évora|Sagres|Lagos|Funchal|Goa|Sintra|Aveiro|Faro|Setúbal|Malacca|Macau|Elmina|Ceuta|Viseu|Santarém|Tomar|Leiria|Angra",
"Netherlands": "Amsterdam|The Hague|Rotterdam|Utrecht|Leiden|Haarlem|Dordrecht|Breda|Groningen|Middelburg|Nijmegen|Maastricht|Gouda|Arnhem|Enkhuizen|Batavia|Hoorn|Alkmaar|Zwolle|Deventer|Vlissingen|Leeuwarden",
"Israel": "Hebron|Bethlehem|Samaria|Megiddo|Hazor|Beersheba|Gezer|Jericho|Shechem|Lachish|Dan|Jaffa|Shiloh|Bethel|Tirzah|Nazareth|Gibeon|Ein Gedi|Beit She'an|Arad|Tiberias|Eilat",
"Comanche": "Penateka|Kotsoteka|Nokoni|Yamparika|Palo Duro|Adobe Walls|Tenawa|Llano Estacado|Tule Canyon|Blanco Canyon|Cache Creek|Medicine Mounds|Quitaque|Double Mountain|Santa Rosa|Las Lenguas|Mucuchíes|Muleshoe|Tahoka|Cañada Honda|Big Spring|Medicine Lodge",
"Timurids": "Herat|Bukhara|Shahrisabz|Tabriz|Balkh|Shiraz|Kesh|Merv|Isfahan|Khiva|Termez|Sultaniyya|Tashkent|Mashhad|Yazd|Kandahar|Andijan|Turkestan|Karshi|Khujand|Nishapur|Urgench",
"Austria": "Salzburg|Graz|Innsbruck|Linz|Schönbrunn|Klagenfurt|Prague|Pressburg|Trieste|Brünn|Melk|Bregenz|Wiener Neustadt|Krems|Steyr|Eisenstadt|Villach|Laibach|Olmütz|Lemberg|Bozen|Baden",
"Gupta": "Pataliputra|Ujjain|Prayaga|Mathura|Nalanda|Kashi|Eran|Vidisha|Dashapura|Udayagiri|Kausambi|Vaishali|Sarnath|Ahichchhatra|Bhitari|Tamralipti|Deogarh|Sankasya|Valabhi|Indraprastha|Kanauj|Gaya",
"Chola": "Gangaikonda Cholapuram|Kanchipuram|Nagapattinam|Uraiyur|Kaveripattinam|Kumbakonam|Madurai|Chidambaram|Darasuram|Pazhaiyarai|Srirangam|Tiruvarur|Polonnaruwa|Mamallapuram|Vengi|Tiruchirappalli|Karur|Rameswaram|Korkai|Tirunelveli|Uttaramerur|Tiruvannamalai",
"Georgia": "Kutaisi|Mtskheta|Batumi|Gori|Vardzia|Telavi|Akhaltsikhe|Poti|Zugdidi|Mestia|Gelati|Ani|Rustavi|Sokhumi|Dmanisi|Uplistsikhe|Signagi|Bolnisi|Ushguli|Phasis|Artanuji|Borjomi",
"Poland": "Gniezno|Poznań|Warsaw|Lublin|Gdańsk|Wrocław|Sandomierz|Wieliczka|Toruń|Lwów|Płock|Częstochowa|Kalisz|Zamość|Łódź|Bydgoszcz|Przemyśl|Malbork|Kazimierz Dolny|Szczecin|Radom|Kielce",
"Songhai": "Timbuktu|Djenné|Kukiya|Tondibi|Agadez|Bamba|Niamey|Taghaza|Walata|Tindirma|Dendi|Tillabéri|Hombori|Kabara|Bourem|Ansongo|Say|Gaya|Téra|Bentia|Aguelhok|Kidal",
"Sweden": "Uppsala|Birka|Gothenburg|Kalmar|Visby|Lund|Sigtuna|Falun|Karlskrona|Malmö|Norrköping|Linköping|Västerås|Örebro|Turku|Vadstena|Helsingborg|Gävle|Mora|Umeå|Luleå|Riga",
"Denmark": "Copenhagen|Jelling|Ribe|Aarhus|Hedeby|Odense|Lejre|Lund|Viborg|Aalborg|Trelleborg|Helsingør|Aggersborg|Nyborg|Fyrkat|Esbjerg|Randers|Ringsted|Horsens|Svendborg|Winchester|Kalundborg",
"Siam": "Ayutthaya|Bangkok|Si Satchanalai|Lopburi|Chiang Mai|Thonburi|Phitsanulok|Kamphaeng Phet|Nakhon Si Thammarat|Suphan Buri|Nakhon Pathom|Lampang|Ratchaburi|Phetchaburi|Chiang Rai|Nan|Phuket|Songkhla|Surat Thani|Khon Kaen|Chanthaburi|Nakhon Sawan",
"Holy Roman Empire": "Aachen|Regensburg|Nuremberg|Quedlinburg|Mainz|Frankfurt|Cologne|Speyer|Augsburg|Worms|Goslar|Bamberg|Trier|Merseburg|Prague|Lübeck|Memleben|Ulm|Strasbourg|Erfurt|Hildesheim|Würzburg",
"Hungary": "Székesfehérvár|Buda|Pest|Veszprém|Pécs|Eger|Debrecen|Visegrád|Győr|Szeged|Sopron|Kalocsa|Miskolc|Kassa|Kolozsvár|Pannonhalma|Tihany|Szombathely|Várad|Pozsony|Vác|Tokaj",
"Normans": "Caen|Bayeux|Falaise|Winchester|Hastings|Palermo|Durham|Bari|Fécamp|Évreux|Lisieux|Coutances|Jumièges|Aversa|Melfi|Cherbourg|Dieppe|Avranches|Messina|Cefalù|Honfleur|Alençon",
"Morocco": "Fez|Meknes|Rabat|Tangier|Taroudant|Casablanca|Salé|Tétouan|Agadir|Essaouira|Volubilis|Sijilmasa|Safi|Ouarzazate|Chefchaouen|Asilah|Taza|Azemmour|Tiznit|Oujda|Larache|El Jadida"}

## Before a people has words for places, and when every name on its list is taken, these stand in.
const NEW = ["New %s", "Upper %s", "Lower %s", "Great %s", "Old %s", "Far %s"]

static func pool(sim, f): return Array(POOL.get(sim.RULERS[sim.root(f.civ)][0], "").split("|", false))

static func taken(sim):
 var out = {}
 for c in sim.cities: out[c.name] = true
 for q in sim.posts: if q.at >= 0: out[str(q.label)] = true
 return out

## The name for the next settlement of a people.
static func next(sim, f):
 var used = taken(sim)
 var first = sim.CIVS[f.civ][2]
 if sim.towns(f.id).is_empty() and not used.has(first): return first
 var list = pool(sim, f)
 if first not in list: list.push_front(first)
 for k in list: if not used.has(k): return k
 for form in NEW: for k in list: if not used.has(form % k): return form % k
 return "%s %d" % [first, sim.cities.size()]
