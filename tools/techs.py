"""What each people and each free city of a scenario knew at its date, by tools/history/techs.lst: the part of the world it
belongs to, the years when things reached that part, and a few exceptions. Used by scenarios.py."""
import pathlib, re
ROOT = pathlib.Path(__file__).resolve().parent.parent
PARTS = "NE MD NO EA IN CH JP ST SE SH ET GU BA SW ME AN NF PL HU SI PO NG FO".split()
TREE = {n: int(a) for n, a in re.findall(r'^\s*\["([^"]+)", (\d+), "', (ROOT / "src/discoveries.gd").read_text(), re.M)}
CAME = {}
for line in (ROOT / "tools/history/techs.lst").read_text().splitlines():
    if not line or line[0] == "#": continue
    *name, = line.split()
    CAME[" ".join(name[:-len(PARTS)])] = {p: -99999 if y == "x" else 99999 if y == "." else int(y) for p, y in zip(PARTS, name[-len(PARTS):])}
names = lambda s: {x.strip() for x in s.split(",")}
# Colonies and the states that grew from them know what their homelands know, a little later.
NORTH = names("Virginia, Massachusetts Bay, Thirteen Colonies, United Colonies, United States, Canada, Confederacy, New France, Cape Colony, New South Wales, Australia, New Zealand, Dutch West India Company, Dutch East Indies, British India, East India Company, French Cochinchina, New Amsterdam, Quebec, Halifax, Saint John's, Victoria, Red River, York Factory, Deseret, Cape Town, Bloemfontein, Pretoria, Hobart, Rockhampton, Christchurch, Hong Kong, Barbados, Jamaica, Nassau, Penang, Singapore, Freetown, Monrovia, Libreville, Pittsburgh, New Caledonia, Reykjavik, Saint-Louis, Surinam, Great Britain, Netherlands, France, Denmark-Norway")
SOUTH = names("New Spain, Peru, New Granada, Mexico, Gran Colombia, Chile, Colombia, Brazil, La Plata, United Provinces, Paraguay, Argentina, Uruguay, Haiti, Portuguese Angola, Portuguese India, Portuguese, Portuguese Africa, Mozambique, Philippines, Havana, Santo Domingo, Saint-Domingue, San Agustin, Panama, Guatemala, Guadalajara, Zacatecas, San Antonio, Santa Fe, Monterey, New Orleans, Saint Louis, Pensacola, Merida, Managua, Cartagena, Bogota, Bogotá, Quito, Lima, Trujillo, Cusco, Potosi, La Paz, Santiago de Chile, Buenos Aires, Montevideo, Asuncion, Jesuit missions, Cuiaba, Manaus, Santarem, Belem, Caracas, Coro, Luanda, Lourenco Marques, Goa, Guam, Canaries, Spain, Portugal")
HOME = names("Great Britain, Netherlands, France, Denmark-Norway, Spain, Portugal, Austria, Bohemia, Prussia, Sweden, Sweden-Norway, Imperial League")
NEAR = names("Ottomans, Georgia, Colchis, Armenia, Lazica, Crimea, Pashas of Timbuktu")
ROMAN = names("Rome, Western Rome, Eastern Rome, Byzantium, Antony's East, Londinium, Burdigala, Massalia, Emporion, Thessalonica, Bosporan Kingdom, Panticapaeum, Olbia, Bosporus, Aquileia, Venice, Pavia, Ragusa, Papal States, Kingdom of Sicily, Italy, Lombard League, Greece, Macedon, Lombards, Ostrogoths")
MOORS = names("Cordoba, Granada, Idrisids, Ifriqiya, Almoravids, Almohads, Marinids, Tunis, Algiers, Morocco, Tlemcen, Barghawata, Tahert, Sijilmasa, Fez, Marrakesh, Constantine, Zaragoza, Tripoli, Barqa, Ouargla, Tuat, Mogador")
RUSSIAN = names("Siberia, Tobolsk, Tomsk, Krasnoyarsk, Yakutsk, Petropavlovsk, New Archangel, Arkhangelsk, Mangazeya, Tyumen, Astrakhan, Kazan, Muscovy, Russia, Moscow, Poland, Poland-Lithuania, Hungary, Kiev, Kievan Rus, Rus, Don Cossacks, Lithuania, Novgorod")
RIDERS = names("Scythia, Sarmatians, Sauromatians, Huns, Kutrigur Huns, Avars, Magyars, Hungarians, Khazars, Atil, Sarkel, Pechenegs, Kipchaks, Sharukan, Golden Horde, White Horde, Nogai, Kalmyks, Old Bulgars, Alans, Andronovo, Massagetae, Saka, Dahae, Oghuz, Kazakhs, Karakalpaks, Saka of the Aral, Kangju, Wusun, Western Turks, Xianbei, Donghu, Kitan, Murong, Tuyuhun, Tibetan clans, Zhangzhung, Qiang, Guifang, Tatars, Jurchens, The Ring, Afanasievo, Pazyryk, Uzbeks, Sargat, Sibir")
HANS = names("Liao, Jin, Qing, Great Qing, Later Jin, Yuan, Tanguts, Western Xia, Dai Nam, Cochinchina, Liaodong, Northern Wei, Yan, Gaochang, Qocho, Former Liang")
KOREAN = names("Goguryeo, Balhae, Buyeo, Gojoseon, Sanggyeong, Baekje, Samhan, Jin of the south, Mumun, Jeulmun")
WILD = names("Sushen, Mohe, Black Water Mohe, Water Tatars, Nivkh, Emishi, Ainu, Nenets, Sami, Sami forebears, Komsa, Fenni, Finns, Komi, Yakuts, Yukaghirs, Koryaks, Old Koryaks, Chukchi, Itelmens, Evenks, Nganasan, Ymyyakhtakh, Buryats")
SWAHILI = names("Kilwa, Zanzibar, Mombasa, Pate, Shanga, Mogadishu, Mahilaka, Antalaotra, Qanbalu, Rhapta")
PLAINS = names("Comanche, Kiowa, Lakota, Cheyenne, Blackfoot, Shoshone, Nez Perce, Apache, Dine, Gran Chichimeca, Tehuelche, Querandi")
GARDENS = names("Omagua, Tukano, Taino, Carib, Saladoid, Formosa, Yuanshan, Dapenkeng, Yizhou, Liuqiu, Papuans, Lapita, Mapuche, Banda, Toraja, Kalumpang")
FARMERS = names("Mandan, Aguada, Tafi, Osage, Pawnee")
FORAGE = re.compile(r"(hunters|foragers|fishers|gatherers|San|shell-gatherers|engravers|Sambaqui|Sambaqui builders|Xavante|Tapuia|Red Paint people|Palawa|Khoekhoe|Cape herders|Cochise|Cueva Fell|Fuegians|Patagonians|Salmon people|Niah|Tabon|Gua Cha)$")
# Ahead of their neighbours, from a year on, or behind them until one.
AHEAD = {"Harappans": [(-2700, "Writing, Government, Sculpture, Engineering, Sailing")], "Minoans": [(-2700, "Sailing"), (-1900, "Writing")], "Purepecha": [(1200, "Metallurgy, Bronze")], "Old Copper people": [(-4000, "Metallurgy")],
    "Oyo": [(1550, "Horseriding, Stirrup")], "Basotho": [(1830, "Horseriding, Stirrup")], "Khoekhoe": [(0, "Pottery, Animal Husbandry")], "Cape herders": [(0, "Pottery, Animal Husbandry")], "Cherokee": [(1825, "Writing, Newspapers, Printing Press")],
    "Mapuche": [(1600, "Horseriding, Animal Husbandry, Iron"), (1650, "Stirrup, Metallurgy, Government")], "Osage": [(1720, "Horseriding, Stirrup")], "Pawnee": [(1720, "Horseriding, Stirrup")], "Garamantes": [(-1000, "Wheel, Horseriding"), (-400, "Iron, Masonry")],
    "Carthage": [(-814, "Glassmaking, Iron, Geometry, Currency")], "Huns": [(400, "Currency")], "Kanem-Bornu": [(1570, "Gunpowder")], "Bornu": [(1570, "Gunpowder")], "Kongo": [(1500, "Writing, Theology"), (1570, "Gunpowder")], "Benin": [(1550, "Gunpowder")], "Haida": [(0, "Sculpture")],
    "Lapita": [(-1500, "Celestial Navigation")], "Merina": [(1000, "Sailing, Masonry"), (1820, "Writing, Printing Press")], "Chola": [(900, "Architecture")], "Cholas": [(900, "Architecture")], "Athens": [(-440, "Sculpture, Drama")], "Israel": [(-1000, "Iron")]}
JAPAN = "Japan, Yamato, Oda, Ashikaga, Kyushu, Tsushima, Mori, Shimazu, Imagawa, Takeda, Hojo, Date, Tokugawa Japan"
BEHIND = {n: [(1543, "Gunpowder"), (1590, "Printing Press")] for n in names(JAPAN)}

def part(name, at, year):
    """The part of the world, and how many years later than there things arrive."""
    lat, lon = at
    if name in SWAHILI and year >= 700: return "SW", 0
    if name in HOME: return ("MD" if name in ("Spain", "Portugal") else "NO"), 0
    if name in NEAR: return "NE", 0
    if name == "Canaries" and year < 1500: return "NG", 0
    if name == "Palmares": return "GU", 0
    if name in NORTH and year >= 1500: return "NO", 10
    if name in SOUTH and year >= 1500: return "MD", 20
    if name in ROMAN or name == "Thebes" and lat > 35: return "MD", 0
    if name in MOORS and year >= 700: return "NE", 50
    if name in HANS: return "CH", 0
    if name in KOREAN: return "JP", 0
    if name in RUSSIAN: return "EA", 0
    if name in RIDERS: return "ST", 0
    if lat < 0 and lon < -100: return "PO", 0
    if lon < -30 and not (lat < 30 and lon < -140):
        if FORAGE.search(name): return "HU", 0
        if name in PLAINS: return "PL", 0
        if name in GARDENS: return "NG", 0
        if name in FARMERS: return "NF" if lat > 0 else "AN", 0
        if lat >= 24: return ("NF" if lat < 48 and lon > -98 or lat < 38 and -115 < lon < -103 else "HU"), 0
        if lat > 12: return ("ME" if lon < -84 else "NG"), 0
        if lon < -65 and lat > -34: return "AN", 0
        return ("NG" if lat > -30 else "HU"), 0
    if lon < -140 or lon > 170 and lat < 30 or lon > 165 and lat < -30 or lon > 140 and 0 < lat < 25: return "PO", 0
    if lon > 112 and lat < -10.5 and lon < 155: return "FO", 0
    if name in GARDENS: return "NG", 0
    if lon > 129 and lat < 0: return "NG", 0
    if FORAGE.search(name) or name in WILD: return ("FO" if lat < 35 else "SI"), 0
    if lon < 52 and lat < 37.6 and not (lon > 35.5 and lat > 12.4 + max(0, 43 - lon) * 1.6) and not (lon > 26 and lat > 22.5) and not (lat > 34.9 and lon > 13):  # Africa
        if lat >= 29.5 or lat > 35 and lon < 12: return "MD", 0
        if lon >= 28 and 3.5 < lat < 22.5: return "ET", 0
        if lat >= 10: return "SH", 0
        if lat >= -12 and lon < 17.5 or lat > 4: return "GU", 0
        return "BA", 0
    if lon < 60 and lat > 43.4 or lon < 26.4 or lon < 30 and lat > 41.6:  # Europe
        if lat < 44.8 and lon < 19.5 or lat < 41.9 or lat < 46 and 6.5 < lon < 13: return "MD", 0
        if lon < 16.6 or lat > 55.5 and lon < 24.5: return "NO", 0
        return "EA", 0
    if lon < 62.5 or lon < 67.9 and lat < 44: return "NE", 0
    if lat > 54.5: return "SI", 0
    if 73 < lon < 95 and 36 < lat < 43.6: return ("CH" if year > -100 else "ST"), 100
    if lat > 43 and lon < 122: return "ST", 0
    if 78 < lon < 98 and 28.5 < lat < 36: return ("IN" if year >= 640 else "ST"), 100
    if lon < 92.6 or lon < 95 and lat > 25: return "IN", 0
    if lon > 124.4 and lat > 26: return ("JP" if lat < 47 else "SI"), 0
    if lat > 23.4 or lat > 19.9 and lon > 103 and (lon > 108 or year > -100): return "CH", 0
    return "SE", 0

def age_of(year): return sum(year >= y for y in (-3300, -1200, 500, 1000, 1300, 1600, 1800)) + 3
def lore(name, at, year, extra=()):
    """The age and what differs from knowing everything of the ages before it."""
    here, lag = part(name, at, year)
    known = {k for k, a in TREE.items() if a < 10 and k not in CAME}
    for k, came in CAME.items():
        y = came[here]
        if y < 9999 and y + (lag if y > 0 else 0) <= year: known.add(k)
    if here == "FO" and at[1] > 112 and at[0] < -10: known.discard("Domestication")  # no bows in Australia
    for y, ks in AHEAD.get(name, []):
        if year >= y: known |= names(ks)
    for y, ks in BEHIND.get(name, []):
        if year < y: known -= names(ks)
    for k in extra: known.discard(k[1:]) if k[0] == "-" else known.add(k)
    age = 1
    for a in range(1, 10):
        of = [k for k, x in TREE.items() if x == a]
        if sum(k in known for k in of) <= 0.5 * len(of): break
        age = a + 1
    late = 5 if "Iron" in known else 4
    # Only China ran ahead of what the rest of the world would call its age.
    age = min(age, age_of(year) + (here == "CH" and year > 900), {"FO": 1, "HU": 1, "SI": 3, "PO": late, "NF": late, "NG": 3, "PL": late, "SH": 8, "ST": 8}.get(here, 10))
    if age == 5 and "Iron" not in known: age = 4
    if age < 4 and "Iron" in known and here in ("PL", "NG"): age = 4  # riders and gardeners who had traded for iron and horses
    return age, [k for k in sorted(known, key=lambda k: TREE[k]) if TREE[k] >= age] + ["-" + k for k in TREE if TREE[k] < age and k not in known], here

UNITS = dict(re.findall(r'"([^"]+)": \["([^"]*)", \d+, \d+', (ROOT / "src/rules.gd").read_text().split("const UNITS = {")[1].split("\n}")[0]))
STEP = {"Riflemen": "Line infantry", "Line infantry": "Musketeers", "Artillery": "Cannon", "Dragoons": "Horsemen", "Musketeers": "Swordsmen", "Pike and shot": "Halberdiers", "Halberdiers": "Swordsmen", "Knights": "Horsemen", "Horsemen": "Swordsmen", "Horse Archer": "Archers", "Chariot": "Spearmen",
    "Swordsmen": "Spearmen", "Spearmen": "Axemen", "Axemen": "Stone warrior", "Cannon": "Trebuchet", "Trebuchet": "Catapult", "Catapult": "Archers", "Longbowmen": "Archers", "Crossbowmen": "Archers", "Archers": "Spear thrower", "Ironclad": "Frigate", "Frigate": "Galley", "Galleon": "Galley", "Carrack": "War galley", "War galley": "Galley"}
def arm(kind, known):
    """The soldier a people without the knowledge for this one would send."""
    while UNITS.get(kind) and UNITS[kind] not in known:
        if kind not in STEP: return "Swordsmen" if "Iron" in known else "Spearmen" if "Bronze" in known else "Axemen" if "Metallurgy" in known else "Stone warrior"
        kind = STEP[kind]
    return kind
def knows(age, delta): return ({k for k, a in TREE.items() if a < age} | {k for k in delta if k[0] != "-"}) - {k[1:] for k in delta if k[0] == "-"}
