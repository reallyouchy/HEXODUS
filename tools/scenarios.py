#!/usr/bin/env python3
"""Writes the scenarios of history into scenarios/ from the short notes in tools/history/*.txt. Washington is written by hand:
scenarios/washington.json, and its peoples in tools/history/washington.world.json. This fills in the rest of that world too.
A note is a line of its own; # starts a remark.
  town Name lat lon                         where a city lies, for every file
  world key year[.month] step [freq]        starts a world; the peoples that follow belong to it
  id look|Name|Ruler|age|gold|soldiers|ships|extras : City pop, City pop        a people
     after pop: * a colony, !40 loyalty, ^8 anger each turn. extras: war=a,b ally= pact= op=a:20,b:-30 gov= face= char= faith= color= tech= known= over= claim=lat/lon/r
  -id                                       takes a people out again
  isles lat/lon/radius, ...                 bits of coast drawn in, 0 for a single tile
  City 5@31.2/121.5                         a city with its place, where no town line gives one
  states Name, Name=Look lat lon [land 2]   city states. "with" adds more of them, "without" takes some out
  block key, then peoples and "with" lines  one part of the world at one time. "use key, key" puts it in a world
  alone                                     nobody but the peoples and states of the story itself; the rest come later
  story look world you year[.month] [step]  starts a scenario; peoples under it change its world
  name / about / brief / won / lost words   brief may come more than once, a paragraph each
  goal id kind fields [by=1192] [until=] [opt]          fields as below
  event id [again] | when; when | then; then
Fields are written in the order of the tables in src/scenario.gd, parted by commas."""
import json, math, multiprocessing, re, sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from ground import settle
import techs
ROOT = pathlib.Path(__file__).resolve().parent.parent
# Natural wonders this coarse Earth can only hold in the wrong country, or in the way of a capital (the same list as in land.gd).
OMIT = [10, 17, 21, 27, 31, 37, 38, 41, 45, 46, 48, 49]
# Single tiles of coast that this coarse Earth drops: parts of Japan, Britain, Greece and Natal, and three small islands of Polynesia.
# tools/land/base.txt has to be written again when this list changes: tools/land.gd base "$ISLES"
ISLES = [[float(a), float(b), int(c)] for a, b, c in (q.split("/") for q in "34.9/139.8/0,37.3/141.2/0,33.8/135.2/0,32.9/133.8/0,33.9/130.4/0,55.2/-1.4/0,54.0/0.0/0,52.8/-3.9/0,52.8/1.3/0,51.6/-4.5/0,37.3/23.4/0,36.4/22.0/0,38.1/24.8/0,-30.6/30.9/0,23.8/-162.1/0,-21.2/-159.6/0,-16.5/-150.9/0".split(","))]
TOWNS, WORLDS, STORIES, BLOCKS = {}, {}, {}, {}
UNIQUE = {r[6]: r[4] for r in (re.findall(r'"([^"]*)"', l) for l in (ROOT / "src/rules.gd").read_text().split("const RULERS")[1].split("\n]")[0].split("\n")) if len(r) > 7}
LEADER = {r[6]: r[1] for r in (re.findall(r'"([^"]*)"', l) for l in (ROOT / "src/rules.gd").read_text().split("const RULERS")[1].split("\n]")[0].split("\n")) if len(r) > 7}
SEA = {"Wa'a", "Longship", "Jong", "Paralos", "Sangara", "Caravela redonda", "Watergeus", "Ship of the line"}
FOOT = {0: ["Stone warrior"], 1: ["Stone warrior", "Spear thrower"], 2: ["Spear thrower", "Stone warrior"], 3: ["Archers", "Spearmen"], 4: ["Spearmen", "Archers", "Chariot"], 5: ["Swordsmen", "Horsemen", "Archers", "Spearmen"], 6: ["Swordsmen", "Knights", "Archers", "Spearmen"],
        7: ["Knights", "Crossbowmen", "Swordsmen", "Trebuchet"], 8: ["Pike and shot", "Musketeers", "Cannon", "Knights"], 9: ["Musketeers", "Line infantry", "Cannon", "Dragoons"], 10: ["Riflemen", "Riflemen", "Cannon", "Dragoons"]}
SHIP = ["Galley"] * 5 + ["Trireme", "Trireme", "Carrack", "Galleon", "Frigate", "Ironclad"]
KINDS = {"hold": ["cities"], "survive": [], "population": ["amount"], "towns": ["amount"], "technology": ["tech"], "gold": ["amount"], "ally": ["who"], "peace": ["who"], "destroy": ["who"], "wonder": ["wonder"]}
WHEN = {"date": ["date"], "city": ["city", "who"], "war": ["who", "with"], "peace": ["who", "with"], "allied": ["who", "with"], "destroyed": ["who"], "opinion": ["who", "with", "amount"], "loyalty": ["city", "amount"], "goal": ["goal"], "event": ["event", "turns"], "chance": ["amount"]}
THEN = {"war": ["who", "with"], "peace": ["who", "with"], "offer": ["who"], "ally": ["who", "with"], "opinion": ["who", "with", "amount"], "arrive": ["who"], "army": ["who", "unit", "count", "at"], "revolt": ["city", "who"], "loyalty": ["city", "amount"], "gold": ["who", "amount"], "tech": ["who", "tech"], "disaster": ["disaster", "at"]}

def date(s):
    y, _, m = s.partition(".")
    return {"year": int(y), "month": int(m or 1)}
def value(k, v):
    v = v.strip()
    if k in ("amount", "count", "turns"): return int(v)
    if k in ("date", "until", "by"): return date(v)
    if k == "at": return [float(x) for x in v.split("/")] if "/" in v else v
    return v
def row(table, words):
    kind, _, rest = words.strip().partition(" ")
    if kind == "msg":  # msg who|Title|Words
        who, title, text = rest.split("|")
        return {"kind": "message", **({"who": who.strip()} if who.strip() else {}), "title": title.strip(), "text": text.strip().replace("~", ";")}
    parts = [x for x in rest.split(",")]
    out = {"kind": kind}
    for k, v in zip(table[kind], parts): out[k] = value(k, v)
    return out
def town(words, home):
    # "City 5@31.2/121.5" gives the place along with it.
    here = re.search(r"@(-?[\d.]+)/(-?[\d.]+)", words)
    if here: words = words.replace(here[0], "")
    m = re.match(r"\s*(.+?) (\d+)(?:!(\d+))?(?:\^(\d+))?(\*?)\s*$", words.replace("*", "") + ("*" if "*" in words else ""))
    assert m, words
    name, pop, loy, anger, col = m.groups()
    if here: TOWNS.setdefault(name, [float(here[1]), float(here[2])])
    out = {"name": name, "at": [float(here[1]), float(here[2])] if here else TOWNS[name], "pop": int(pop)}
    if col: out["colony"] = True
    if loy: out["loyalty"] = int(loy)
    if anger: out["anger"] = int(anger)
    return out
def people(line):
    head, _, tail = line.partition(" : ")
    pid, _, rest = head.partition(" ")
    f = [x.strip() for x in rest.split("|")]
    look, name, ruler, age, gold, foot, ships = f[:7]
    age = int(age)
    cities = [town(c, pid) for c in tail.split(",") if c.strip()]
    out = {"look": look, "name": name, "ruler": ruler, "age": age, "gold": int(gold), "cities": cities, "units": []}
    if cities: out["capital"] = cities[0]["name"]
    for e in f[7].split(";") if len(f) > 7 else []:
        k, _, v = e.strip().partition("=")
        if not k: continue
        if k == "war": out["war"] = v.split(",")
        elif k == "ally": out["allies"] = v.split(",")
        elif k == "pact": out["pacts"] = {x: ["Trade pact", "Non-aggression"] for x in v.split(",")}
        elif k == "op": out["opinion"] = {x.split(":")[0]: int(x.split(":")[1]) for x in v.split(",")}
        elif k == "gov": out["government"] = v
        elif k == "char": out["character"] = v
        elif k == "faith": out["faith"] = {"name": v}
        elif k == "tech": out["tech"] = v.split(",")
        elif k == "known": out["known"] = v if v == "all" else int(v)
        elif k == "over": out["overlord"] = v
        elif k == "land": out["land"] = int(v)
        elif k == "claim": out["claims"] = [[float(x) if j < 2 else int(x) for j, x in enumerate(q.split("/"))] for q in v.split(",")]
        else: out[k] = v
    # The troops: a third of them the people's own kind, at the capital first and then in the other cities by size.
    own = UNIQUE[look]
    seats = [c["name"] for c in cities[:1]] + [c["name"] for c in sorted(cities[1:], key=lambda c: -c["pop"])]
    row_, n = FOOT[min(age, 10)], int(foot)
    for j in range(n):
        kind = own if own not in SEA and j % 3 == 0 else row_[(j - 1 if j else 0) % len(row_)]
        out["units"].append({"unit": kind, "at": seats[(j // 2) % len(seats)] if seats else "", "count": 1})
    for j in range(int(ships)): out["units"].append({"unit": own if own in SEA and j % 2 == 0 else SHIP[min(age, 10)], "at": seats[0] if out.get("port") is None else out["port"], "count": 1})
    if "port" in out: del out["port"]
    merged = []
    for u in out["units"]:
        same = [v for v in merged if (v["unit"], v["at"]) == (u["unit"], u["at"])]
        if same: same[0]["count"] += 1
        else: merged.append(u)
    for u in merged:
        if u["count"] == 1: del u["count"]
    out["units"] = merged
    return pid, out

def states(rest):
    out = []
    for s in rest.split(","):
        m = re.match(r"\s*([^=]+?)(?:=(.+?))?(?: (-?[\d.]+) (-?[\d.]+))?(?: land (\d))?\s*$", s)
        q = {"name": m[1]}
        if m[2]: q["look"] = m[2]
        if m[3]: q["at"] = [float(m[3]), float(m[4])]
        if m[5]: q["land"] = int(m[5])
        out.append(q)
    return out
def read(path):
    now = None
    for n, raw in enumerate(path.read_text().split("\n")):
        line = raw.split(" #")[0].strip()
        if not line or line.startswith("#"): continue
        try:
            k, _, rest = line.partition(" ")
            if k == "town":
                name, lat, lon = rest.rsplit(" ", 2)
                TOWNS[name] = [float(lat), float(lon)]
            elif k == "world":
                w = rest.split()
                now = WORLDS[w[0]] = {"map": {"type": "terra", "freq": int(w[3]) if len(w) > 3 else 48, "seed": 1775, "omit": OMIT, "sail": True, "isles": ISLES}, "start": date(w[1]), "step": int(w[2]), "peoples": {}, "states": []}
            elif k == "block":  # peoples and states of one part of the world at one time, for any world to use
                now = BLOCKS[rest.strip()] = {"peoples": {}, "states": []}
            elif k == "use":
                now["use"] = [b.strip() for b in rest.split(",")]
                for b in now["use"]: assert b in BLOCKS, "no block " + b
            elif k == "with":  # city states on top of those there are
                now.setdefault("with" if "world" in now else "states", []).extend(states(rest))
            elif k == "without":
                gone = [x.strip() for x in rest.split(",")]
                now.setdefault("without", []).extend(gone)
            elif k == "story":
                w = rest.split()
                now = STORIES[w[0]] = {"format": 1, "world": w[1], "you": w[2], "look": w[0], "name": "", "about": "", "brief": "", "start": date(w[3]), "goals": [], "events": []}
                if len(w) > 4: now["step"] = int(w[4])
            elif k in ("name", "about", "won", "lost"): now[k] = rest
            elif k == "calm": now[k] = int(rest)
            elif k == "alone": now[k] = True
            elif k == "brief": now["brief"] += ("\n\n" if now["brief"] else "") + rest
            elif k == "isles": now.setdefault("map", {})["isles"] = [[float(x) for x in q.split("/")[:2]] + [int(q.split("/")[2])] for q in rest.split(",")]
            elif k == "land":  # which drawing of tools/land the world stands on, with the islands it adds
                now.setdefault("map", {})["land"] = rest
            elif k == "states":
                now["states"] = states(rest)
            elif k == "goal":
                gid, kind, *more = rest.split(" ", 2)
                more = more[0] if more else ""
                g = {"id": gid, "kind": kind}
                for e in re.findall(r"\b(by|until|count)=(\S+)", more): g[e[0]] = value(e[0], e[1])
                if re.search(r"\bopt\b", more): g["optional"] = True
                body = re.sub(r"\b(by|until|count)=\S+|\bopt\b", "", more).strip()
                if kind == "hold": g["cities"] = [c.strip() for c in body.split(",")]
                elif KINDS[kind]: g[KINDS[kind][0]] = value(KINDS[kind][0], body)
                now["goals"].append(g)
            elif k == "event":
                head, when, then = rest.split(" | ", 2)
                e = {"id": head.split()[0], "when": [row(WHEN, x) for x in when.split(";")], "then": [row(THEN, x) for x in then.split(";")]}
                if "again" in head.split()[1:]: e["again"] = True
                now["events"].append(e)
            elif k.startswith("-") and not rest: now.setdefault("peoples", {})[k[1:]] = None
            else:
                pid, f = people(line)
                old = now.setdefault("peoples", {})
                old[pid] = f
        except Exception as err:
            raise SystemExit(f"{path.name}:{n + 1}: {err!r}\n{raw}")

for f in sorted((ROOT / "tools/history").glob("*.txt")): read(f)
def put(path, data):
    text = json.dumps(data, ensure_ascii=False, indent=1)
    # "Kyoto of the Shogun" keeps two places of one name apart in the notes. In the game it is Kyoto.
    for n in TOWNS:
        if " of " in n: text = text.replace(f'"{n}"', f'"{n.split(" of ")[0]}"')
    path.write_text(text + "\n")
def apart(a, b):  # in degrees along the ground
    (x, y), (u, v) = ([math.radians(q) for q in a], [math.radians(q) for q in b])
    return math.degrees(math.acos(max(-1.0, min(1.0, math.sin(x) * math.sin(u) + math.cos(x) * math.cos(u) * math.cos(y - v)))))
STATES = {n: [float(a), float(b)] for n, a, b in re.findall(r'"([^"]+)": \[(-?[\d.]+), (-?[\d.]+)\]', (ROOT / "src/earth.gd").read_text().split("STATE_HOMES")[1].split("}")[0])}
def alike(c):
    lat, lon = c["at"]
    looks = (["Santiago", "Havana", "Tiwanaku", "Caral", "La Paz"] if lon < -30 else ["Geneva", "Ragusa", "Venice", "Riga", "Monaco"] if lat > 36 and lon < 45
        else ["Palmyra", "Petra", "Tyre", "Kish"] if lat > 15 and lon < 60 else ["Timbuktu", "Benin City", "Mogadishu", "Great Zimbabwe"] if lon < 60 else ["Kathmandu", "Bukhara", "Maragheh", "Singapore", "Lhasa"])
    return looks[sum(map(ord, c["name"])) % len(looks)]
BECAME = [("Burdigala", 900, "Bordeaux"), ("Ecbatana", 640, "Hamadan"), ("Taxila", 650, "Peshawar"), ("Lugdunum", 700, "Lyon"), ("Mogontiacum", 700, "Mainz"), ("Barcino", 700, "Barcelona"), ("Massilia", 800, "Marseille"), ("Massalia", -120, "Massilia"), ("Lutetia", 400, "Paris"),
    ("Meroe", 400, "Alwa"), ("Pataliputra", 1100, "Patna"), ("Gurganj", 1250, "Urgench"), ("Ji", 940, "Yanjing"), ("Gauda", 1150, "Gaur"), ("Luguvalium", 650, "Carlisle"), ("Roma", 800, "Rome"), ("Corduba", 711, "Cordoba"), ("Otrar", 1500, "Turkistan"), ("Ray", 1230, "Tehran"), ("Koenigsberg", 0, "Königsberg"),
    ("St Petersburg", 0, "Saint Petersburg"), ("Bogota", 1538, "Bogotá"), ("Pune", 0, "Poona"), ("Cuzco", -9999, "Cusco")]
# When each people and each free city had its day (tools/history/chronicle.lst). Peoples without cities or kings are out.
SPAN, FREE, OUT = {}, {}, set()
for line in (ROOT / "tools/history/chronicle.lst").read_text().splitlines():
    kind, _, rest = line.partition(": ")
    if kind == "out": OUT |= {x.strip() for x in rest.split(",")}
    if kind in ("people", "state"):
        for name, a, b in re.findall(r"([^,]+?) (-?\d+) (-?\d+)(?:, |$)", rest): (SPAN if kind == "people" else FREE).setdefault(name, []).append((int(a), int(b)))
def lives(spans, year):
    """Whether one of the spans holds the year. A date in the books is rarely exact, but nobody comes before Sumer."""
    early = 20 if year > -2600 else 0
    return any(a - early <= year <= b + 15 for a, b in spans)
def present(name, year): return name not in OUT and lives(SPAN.get(name, [(-9999, 9999)]), year)
TURNED = [("Buyids", 1055, "Seljuks"), ("Tang", -9999, "Sui", 617), ("Karakhanids", -9999, "Samanids", 989), ("Song", -9999, "Later Zhou", 959), ("Majapahit", -9999, "Singhasari", 1292), ("Hausa cities", 1808, "Sokoto")]  # peoples whose land another house held by then
REIGN = {}
for line in (ROOT / "tools/history/reigns.lst").read_text().splitlines():
    if ":" not in line or line.startswith("#"): continue
    name, _, rest = line.partition(":")
    for r in rest.split(","):
        y, who = r.strip().split(" ", 1)
        REIGN.setdefault(name, {})[int(y)] = who
def reign(name, year, known):
    """Who led a people in a year. A name stands for seventy years at most, a title until the next name."""
    list_ = sorted(REIGN.get(name, {}).items())
    if not list_: return known
    now = [(y, w) for y, w in list_ if y <= year]
    if now and (now[-1][1].startswith("The ") or year - now[-1][0] <= 70): return now[-1][1]
    if not now and list_[0][0] - year <= 20: return list_[0][1]
    titles = [w for y, w in list_ if w.startswith("The ")] + [known if known.startswith("The ") else "The ruler of " + name]
    return titles[0]
# Women who ruled.
QUEENS = set("""Dido|Tomyris|Cleopatra|Amanirenas|Amanikhatashan|Boudicca|Cartimandua|Himiko|Empress Suiko|Empress Jito|Empress Genmei|Wu Zetian|Irene|Olga|Gudit|Tamar|Margaret|Joanna I|Joanna II|Tribhuwana|Suhita|Isabella|Isabella and Ferdinand|Mary of Burgundy|Mary I|Mary|Elizabeth I|Elizabeth|Anna|Empress Elizabeth|Catherine II|Maria Theresa|Maria I|Anne of Hanover|Victoria|Isabella II|Ranavalona I|Rasoherina|Ranavalona II|Nzinga|Queen Muongo|Amalasuntha|Jigonsaseh|The queen of the tigrakhauda|The queen of the Aorsi""".split("|"))
HOUR = {k: int(y) for k, y in re.findall(r'"(\w+)": (-?\d+)', (ROOT / "src/scenario.gd").read_text().split("const HOUR = {")[1].split("}")[0])}
# Whose portrait suits whom, by the parts of the world in tools/techs.py: men, then women.
LIKE = {k: [x.split() for x in v.split("|")] for k, v in {
    "NE": "Gilgamesh Sargon Hammurabi Nebuchadnezzar Ashurbanipal Cyrus Darius Harun Saladin Suleyman Timur|Dido Tamar", "NILE": "Ramses Saladin Harun|Cleopatra", "MOOR": "Mansur Harun Saladin|Dido", "CAUC": "Justinian Cyrus Stephen|Tamar",
    "MD": "Pericles Leonidas Alexander Julius Augustus Justinian Conqueror JohnII Napoleon|Dido Isabella", "NO": "Julius Charlemagne Otto Conqueror Harald Cnut William Gustavus Frederick Napoleon|Boudicca Elizabeth MariaTheresa",
    "WILD": "Attila Harald Charlemagne|Boudicca", "EA": "Attila Stephen Casimir Gustavus Frederick|Tomyris Catherine", "ST": "Attila Genghis Timur|Tomyris", "SI": "Genghis Attila|Tomyris", "IN": "Ashoka Samudragupta Rajaraja Akbar|Tomyris", "MUSL": "Akbar Saladin Suleyman|Tamar",
    "CH": "QinShiHuang Sejong|WuZetian", "JP": "Nobunaga Sejong|WuZetian", "SE": "Jayavarman Ram Gajah|WuZetian", "SH": "Mansa Askia|Amanirenas", "ET": "Ezana Mansa|Amanirenas", "GU": "Mansa Shaka Askia|Nzinga", "BA": "Shaka|Nzinga", "SW": "Harun Mansur Mansa|Nzinga",
    "ME": "Pakal Moctezuma|Nzinga", "AN": "Pachacuti Moctezuma|Nzinga", "NF": "Hiawatha Quanah|Nzinga", "PL": "Quanah Hiawatha|Nzinga", "PO": "Kupe Kamehameha|Nzinga", "SETTLER": "Washington Frederick Lincoln Napoleon PedroII|Elizabeth", "LATIN": "JohnII Bolivar PedroII Napoleon|Isabella"}.items()}
KIND = {"Haiti": "SH", "Egypt": "NILE", "Old Kingdom Egypt": "NILE", "Ptolemaic Egypt": "NILE", "Alexandria": "NILE", "Fatimids": "NILE", "Mamluks": "NILE", "Ayyubids": "NILE", "Georgia": "CAUC", "Armenia": "CAUC", "Pashas of Timbuktu": "MOOR", "Numidians": "MOOR", "Numidia": "MOOR", "Mauri": "MOOR", "Garamantes": "MOOR",
    **{k: "MUSL" for k in ("Mughals", "Delhi Sultanate", "Delhi", "Bahmanis", "Bengal", "Gujarat", "Bijapur", "Golconda", "Hyderabad", "Awadh", "Mysore", "Suris", "Afghans", "Ghaznavids", "Ghurids")}, "Netherlands": "NO", "Great Britain": "NO", "Spain": "LATIN", "Portugal": "LATIN", "Castile": "LATIN", "Aragon": "LATIN"}
def portraits(peoples, you, year):
    """A face for everybody of the right sex, from the same part of the world and as near in time as the game has one. Few share one."""
    used = {}
    you_ = peoples[you].get("face", peoples[you]["look"]) if you else ""
    order = sorted((p for p in peoples if p != you), key=lambda p: peoples[p]["ruler"] != LEADER[peoples[p]["look"]])
    for p in order:
        f = peoples[p]
        at = f.get("at") or next((c["at"] for c in f["cities"] if c["name"] == f["capital"]), f["cities"][0]["at"])
        here = techs.part(f["name"], at, year)[0]
        kind = KIND.get(f["name"]) or ("MOOR" if f["name"] in techs.MOORS else "SETTLER" if f["name"] in techs.NORTH and f["name"] not in techs.HOME else "LATIN" if f["name"] in techs.SOUTH else "WILD" if here == "NO" and year < 500 else "SH" if here in ("NG", "FO", "HU") and at[1] > -30 and at[1] < 60 else {"NG": "AN", "HU": "NF", "FO": "PO"}.get(here, here))
        if kind == "MD" and year >= 1300 and at[1] > -30: kind = "LATIN"
        woman = f["ruler"] in QUEENS
        own = next((k for k, w in LEADER.items() if w == f["ruler"]), None)
        if own: new = own
        else: new = min(LIKE[kind][woman], key=lambda k: min(1.5, abs(HOUR[k] - year) / 300) + 0.6 * used.get(k, 0) + 1.5 * (k == you_) - 1.2 * (k == f["look"]))
        used[new] = used.get(new, 0) + 1
        if new != f["look"]: f["face"] = new
        else: f.pop("face", None)
RANK = {}
for line in (ROOT / "tools/history/states.lst").read_text().splitlines():
    if ":" in line and not line.startswith("#"):
        for n in line.split(":")[1].split(","): RANK[n.strip()] = line.split(":")[0]
def weigh(name, year):
    """Residents of a free city: a band, a small town, a town or a great one, by the measure of its time."""
    kind = RANK.get(name) or ("band" if re.search(r"(hunters|foragers|fishers|herders|gatherers|peoples?|San|Islanders|islanders|builders|engravers|forebears|potters|farmers)$", name) else "small")
    old = year < -900
    return {"band": 2, "small": 3 if old else 4, "town": 4 if old else 6, "great": 6 if old else 9}[kind]
ROOM = 2.7  # two towns nearer than this many degrees stand on each other's toes
def full(k, s, w):
    """The whole world of one story: its own peoples first, then those of the blocks wherever there is still room."""
    peoples = {p: json.loads(json.dumps(f)) for p, f in {**w["peoples"], **s.get("peoples", {})}.items() if f}
    towns = json.loads(json.dumps(s.get("states", w["states"]) + s.get("with", [])))
    told = json.dumps([s["goals"], s["events"], s.get("peoples", {})])
    for p in list(peoples):  # a world shared by several stories can hold a people that was gone, or not there yet, in this one
        f = peoples[p]
        if p in s.get("peoples", {}) or p == s["you"] or f'"{p}"' in told or present(f["name"], s["start"]["year"]): continue
        towns += [{"name": c["name"], "look": alike(c), "at": c["at"]} for c in f["cities"]]
        del peoples[p]
    never = s.get("without", []) + w.get("without", []) + [p for p, f in {**w["peoples"], **s.get("peoples", {})}.items() if not f]
    towns = [q for q in towns if q["name"] not in never]
    for q in towns: q.setdefault("at", STATES.get(q.get("look", q["name"])) or TOWNS.get(q["name"]))
    held = [c["at"] for f in peoples.values() for c in f["cities"]] + [q["at"] for q in towns]
    room = lambda at, n=ROOM: all(apart(at, h) >= n for h in held)
    names = {f["name"] for f in peoples.values()} | {q["name"] for q in towns}
    lost = []
    names |= {c["name"] for f in peoples.values() for c in f["cities"]}
    use = s.get("use", w.get("use", []))
    if s.get("alone"): use = []
    if use: use = ["majors"] + use
    now = s["start"]["year"]
    copy = lambda x: json.loads(json.dumps(x))
    fresh, late = [], []  # the lesser towns wait until every capital has its place
    for b in use:
        new = {x: x if x not in peoples else x + "2" for x in BLOCKS[b]["peoples"]}
        for x, f in BLOCKS[b]["peoples"].items():
            if x in never or f["name"] in never: continue
            f = copy(f)
            known = "years" not in f
            here = present(f["name"], now) if known else (lambda a, b: int(a) <= now <= int(b))(*f.pop("years").split("/"))
            if not here:  # not a people of this day: its towns stand alone
                if known: late += [("", c) for c in f["cities"]]
                continue
            seat = f["cities"][0]
            same = [p for p, o in peoples.items() if o["cities"] and (o["name"] == f["name"] or o["look"] == f["look"] and any(apart(c["at"], seat["at"]) < 2.0 for c in o["cities"]))]
            if same:  # the world has this people already: it only lends its towns
                late += [(same[0] if same[0] != s["you"] else "", c) for c in f["cities"]]
                continue
            if w.get("heirs") and not room(seat["at"], 2.0):  # in a world written by hand, whoever holds the capital holds its towns
                near, heir = min((apart(c["at"], seat["at"]), q) for q, o in peoples.items() for c in o["cities"])
                if near < 2.0:
                    late += [(heir if heir != s["you"] else "", c) for c in f["cities"]]
                    continue
            if not room(seat["at"], 2.0):  # somebody else holds the capital: what is left stands alone
                lost.append(f["name"])
                late += [("", c) for c in f["cities"][1:]]
                continue
            late += [(new[x], c) for c in f["cities"][1:]]
            f["cities"] = [seat]
            for u in f["units"]: u["at"] = seat["name"]
            for q in ("war", "allies"):
                if q in f: f[q] = [new.get(y, y) for y in f[q]]
            for q in ("opinion", "pacts"):
                if q in f: f[q] = {new.get(y, y): z for y, z in f[q].items()}
            peoples[new[x]] = f
            fresh.append(new[x])
            names |= {f["name"], seat["name"]}
            held.append(seat["at"])
    for b in use:  # some free cities matter more than the lesser towns round them
        for q in BLOCKS[b]["states"]:
            if q["name"] not in ("Rome", "Mecca", "Venice") or q["name"] in never or q["name"] in names: continue
            q = copy(q)
            q.setdefault("at", STATES.get(q.get("look", q["name"])) or TOWNS.get(q["name"]))
            if not room(q["at"], 2.2): continue
            towns.append(q)
            names.add(q["name"])
            held.append(q["at"])
    for who, c in late:
        if c["name"] in names or c["name"] in never or not room(c["at"]): continue
        c = copy(c)
        if who: peoples[who]["cities"].append(c)
        else: towns.append({"name": c["name"], "look": alike(c), "at": c["at"]})
        names.add(c["name"])
        held.append(c["at"])
    def free(q):  # only places that ruled themselves at the time, and those the story speaks of
        return q["name"] in sharp or lives(FREE.get(q["name"], []), now)
    sharp = {c for g in s["goals"] for c in g.get("cities", [])} | {r[x] for e in s["events"] for r in e["when"] + e["then"] for x in ("city", "at") if isinstance(r.get(x), str)}
    towns = [q for q in towns if free(q)]
    held = [c["at"] for f in peoples.values() for c in f["cities"]] + [q["at"] for q in towns]
    for p in fresh:  # their soldiers guard the greater towns two by two, the capital first
        f = peoples[p]
        seats = [c["name"] for c in f["cities"][:1] + sorted(f["cities"][1:], key=lambda c: -c["pop"])]
        men = [u["unit"] for u in f["units"] for _ in range(u.get("count", 1))]
        f["units"] = [{"unit": m, "at": seats[0] if m in SEA or m in SHIP else seats[(j // 2) % len(seats)]} for j, m in enumerate(men)]
    for b in use:
        for q in json.loads(json.dumps(BLOCKS[b]["states"])):
            if q["name"] in never or q["name"] in names or not free(q): continue
            q.setdefault("at", STATES.get(q.get("look", q["name"])) or TOWNS.get(q["name"]))
            if not room(q["at"]):
                lost.append(q["name"])
                continue
            towns.append(q)
            names.add(q["name"])
            held.append(q["at"])
    seats = [{"at": c["at"], "who": p, "row": c, "goal": c["name"] in sharp or p == s["you"] and j == 0, "weight": (1000 if p == s["you"] else 0) * (j == 0) + 200 * (c["name"] in sharp) + 40 * (j == 0) + c["pop"]} for p, f in peoples.items() for j, c in enumerate(f["cities"])]
    seats += [{"at": q["at"], "who": "*" + q["name"], "row": q, "goal": q["name"] in sharp, "weight": 5} for q in towns]
    settle({**w["map"], **s.get("map", {})}.get("land", "base"), seats)
    far = []
    for t in seats:
        if t["tile"] is None: far.append(t["row"]["name"] + (" LOST" if t["weight"] >= 25 else " -"))
        else:
            t["row"]["at"], t["row"]["fixed"] = t["put"], True
            if t["off"] > 1.6: far.append(f"{t['row']['name']} {t['off']}")
    gone = {id(t["row"]) for t in seats if t["tile"] is None}
    towns = [q for q in towns if id(q) not in gone]
    for p in list(peoples):
        f = peoples[p]
        f["cities"] = [c for c in f["cities"] if id(c) not in gone]
        if not f["cities"]:
            if p == s["you"]: raise SystemExit(k + ": no ground for the player")
            del peoples[p]
            continue
        kept = [c["name"] for c in f["cities"]]
        if f["capital"] not in kept: f["capital"] = kept[0]
        for u in f["units"]:
            if u["at"] not in kept: u["at"] = kept[0]
    if REPORT and k in REPORT:
        near = [(a["row"]["name"], b["row"]["name"]) for i, a in enumerate(seats) for b in seats[:i] if a["tile"] is not None and b["tile"] is not None and a["who"] != b["who"] and apart(a["put"], b["put"]) < 2.55 * 1.43]
        print("   close:", len(near), ", ".join("~".join(x) for x in near if any(t["weight"] >= 25 for t in seats if t["row"]["name"] in x)))
    if REPORT and k in REPORT: print("   moved:", ", ".join(far))
    for p, f in peoples.items():
        if p in s.get("peoples", {}): continue
        for old, a, new, *b in TURNED:
            if f["name"] == old and a <= now <= (b or [9999])[0]:
                f["name"] = new
                if new == "Sui": f["ruler"] = "Emperor Yang"
        if p != s["you"]: f["ruler"] = reign(f["name"], now, f.get("ruler", LEADER[f["look"]]))
    portraits(peoples, s["you"], now)
    every = {c["name"] for f in peoples.values() for c in f["cities"]} | {q["name"] for q in towns}
    for old, since, new in BECAME:  # a place goes by the name of its time, unless the story itself uses the other
        if old not in every or s["start"]["year"] < since or old in sharp or new in every: continue
        for f in peoples.values():
            if f["capital"] == old: f["capital"] = new
            for c in f["cities"]:
                if c["name"] == old: c["name"] = new
            for u in f["units"]:
                if u["at"] == old: u["at"] = new
        for q in towns:
            if q["name"] == old:
                q.setdefault("look", old)
                q["name"] = new
        every = every - {old} | {new}
    held = [c["at"] for f in peoples.values() for c in f["cities"]] + [q["at"] for q in towns]
    for q in towns:  # those with nobody near roam wide
        near = min((apart(q["at"], h) for h in held if h != q["at"]), default=99)
        q["land"] = max(q.get("land", 1), 1 if near < 5 else 2 if near < 9 else 3)
    for f in peoples.values():
        for x in ("war", "allies"):
            if x in f:
                f[x] = [o for o in f[x] if o in peoples]
                if not f[x]: del f[x]
        for x in ("opinion", "pacts"):
            if x in f:
                f[x] = {o: v for o, v in f[x].items() if o in peoples}
                if not f[x]: del f[x]
        seen = {}  # one kind of soldier in one town is one line
        for u in f["units"]: seen.setdefault((u["unit"], u["at"]), []).append(u.get("count", 1))
        f["units"] = [{"unit": k[0], "at": k[1], **({"count": sum(n)} if sum(n) > 1 else {})} for k, n in seen.items()]
        if f.get("overlord", "") and f["overlord"] not in peoples: del f["overlord"]
    year, learn = s["start"]["year"], {g["tech"] for g in s["goals"] if g.get("tech")}
    for p, f in peoples.items():  # what they knew by then, with what the note itself says
        seat = next((c["at"] for c in f["cities"] if c["name"] == f["capital"]), f["cities"][0]["at"])
        f["age"], f["tech"], _ = techs.lore(f["name"], seat, year, f.get("tech", []) + (["-" + k for k in learn] if p == s["you"] else []))
        known = techs.knows(f["age"], f["tech"])
        if not f["tech"]: del f["tech"]
        troops = {}
        for u in f["units"]:
            kind = u["unit"] if u["unit"] == UNIQUE.get(f["look"]) and p == s["you"] else techs.arm(u["unit"], known)
            troops[kind, u["at"]] = troops.get((kind, u["at"]), 0) + u.get("count", 1)
        f["units"] = [{"unit": k[0], "at": k[1], **({"count": n} if n > 1 else {})} for k, n in troops.items()]
    for q in towns:
        q["age"], q["tech"], _ = techs.lore(q["name"], q["at"], year, q.get("tech", []))
        if not q["tech"]: del q["tech"]
    for q in towns: q.setdefault("pop", weigh(q["name"], s["start"]["year"]))
    if REPORT and k in REPORT: print(k, len(peoples), "peoples", len(towns), "states, start", s["start"]["year"], "; no room:", ", ".join(lost))
    m = {x: v for x, v in {**w["map"], **s.get("map", {})}.items() if x != "land"}
    return {"map": m, "start": s["start"], "step": s.get("step", w["step"]), "peoples": peoples, "states": towns, "later": True}

REPORT = sys.argv[1:]
(ROOT / "scenarios/worlds").mkdir(exist_ok=True)
for f in (ROOT / "scenarios/worlds").glob("*.json"):
    f.unlink()
def write(k):
    s = STORIES[k]
    w = WORLDS.get(s["world"])
    if w: put(ROOT / f"scenarios/worlds/{k.lower()}.json", full(k, s, w))
    out = {x: v for x, v in s.items() if not w or x not in ("peoples", "states", "with", "without", "use", "map", "alone")}
    if w: out["world"] = k.lower()
    for x in ("won", "lost", "events"):
        if not out.get(x): out.pop(x, None)
    put(ROOT / f"scenarios/{k.lower()}.json", out)
def by_hand():
    s = json.loads((ROOT / "scenarios/washington.json").read_text())
    w = json.loads((ROOT / "tools/history/washington.world.json").read_text())
    s["start"] = w["start"]
    w["map"].update({"omit": OMIT, "sail": True, "isles": ISLES})
    out = full("washington", s, w)
    if "calm" in w: out["calm"] = w["calm"]
    put(ROOT / "scenarios/worlds/washington.json", out)
def later():
    """Who enters history after the first of the worlds, for every world to draw on: scenarios/worlds/later.json."""
    known, free = {}, {}
    for b in BLOCKS.values():
        for f in b["peoples"].values(): known.setdefault(f["name"], f)
        for q in b["states"]: free.setdefault(q["name"], q)
    for w in [*WORLDS.values(), *STORIES.values()]:
        for f in w.get("peoples", {}).values():
            if f and f["name"] in SPAN: known.setdefault(f["name"], f)
    for name in SPAN:
        if name not in known and name not in OUT: print("nobody knows", name)
    peoples, states = [], []
    for name, spans in SPAN.items():
        year = spans[0][0]
        if name in OUT or name not in known or year <= -2700: continue
        f = known[name]
        seat = next((c for c in f["cities"] if c["name"] == f["capital"]), f["cities"][0])
        age, tech, _ = techs.lore(name, seat["at"], year, [])
        g = {"name": name, "look": f["look"], "ruler": reign(name, year, f["ruler"]), "at": seat["at"], "cities": f["cities"], "capital": seat["name"]}
        portraits({name: g}, "", year)
        del g["cities"]
        peoples.append({**g, "year": year, "age": age, "tech": tech, **{x: f[x] for x in ("government", "color") if x in f}})
    for name, spans in FREE.items():
        year = spans[0][0]
        q = free.get(name, {})
        at = q.get("at") or STATES.get(q.get("look", name)) or TOWNS.get(name)
        if year <= -2700: continue
        if not at:
            print("no place for", name)
            continue
        look = q.get("look") or (name if name in STATES else alike({"name": name, "at": at}))
        age, tech, _ = techs.lore(name, at, year, [])
        states.append({"name": name, "look": look, "at": at, "year": year, "age": age, "tech": tech, "pop": weigh(name, year)})
    for l in (peoples, states):
        l.sort(key=lambda q: q["year"])
        for q in l:
            if not q["tech"]: del q["tech"]
    put(ROOT / "scenarios/worlds/later.json", {"peoples": peoples, "states": states})
    return len(peoples), len(states)
with multiprocessing.Pool() as pool:
    hand = pool.apply_async(by_hand)
    pool.map(write, STORIES, 4)
    hand.get()
print(len(STORIES) + 1, "stories; to come: %d peoples and %d city states" % later())
