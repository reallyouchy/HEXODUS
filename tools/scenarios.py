#!/usr/bin/env python3
"""Writes the scenarios of history into scenarios/ from the short notes in tools/history/*.txt. Washington is written by hand.
A note is a line of its own; # starts a remark.
  town Name lat lon                         where a city lies, for every file
  world key year[.month] step [freq]        starts a world; the peoples that follow belong to it
  id look|Name|Ruler|age|gold|soldiers|ships|extras : City pop, City pop        a people
     after pop: * a colony, !40 loyalty, ^8 anger each turn. extras: war=a,b ally= pact= op=a:20,b:-30 gov= face= char= faith= color= tech= known= over= claim=lat/lon/r
  -id                                       takes a people out again
  isles lat/lon/radius, ...                 islands drawn larger than life, so that towns fit on them
  City 5@31.2/121.5                         a city with its place, where no town line gives one
  states Name, Name=Look lat lon [land 2]   city states. "with" adds more of them, "without" takes some out
  block key, then peoples and "with" lines  one part of the world at one time. "use key, key" puts it in a world
  story look world you year[.month] [step]  starts a scenario; peoples under it change its world
  name / about / brief / won / lost words   brief may come more than once, a paragraph each
  goal id kind fields [by=1192] [until=] [opt]          fields as below
  event id [again] | when; when | then; then
Fields are written in the order of the tables in src/scenario.gd, parted by commas."""
import json, re, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
TOWNS, WORLDS, STORIES, BLOCKS = {}, {}, {}, {}
UNIQUE = {r[6]: r[4] for r in (re.findall(r'"([^"]*)"', l) for l in (ROOT / "src/rules.gd").read_text().split("const RULERS")[1].split("\n]")[0].split("\n")) if len(r) > 7}
SEA = {"Wa'a", "Longship", "Jong", "Trireme", "Sangara", "Caravel", "Watergeus", "Ship of the line"}
FOOT = {0: ["Stone warrior"], 1: ["Stone warrior", "Spear thrower"], 2: ["Spear thrower", "Stone warrior"], 3: ["Archers", "Spearmen"], 4: ["Spearmen", "Archers", "Chariot"], 5: ["Swordsmen", "Horsemen", "Archers", "Spearmen"], 6: ["Swordsmen", "Knights", "Archers", "Spearmen"],
        7: ["Knights", "Crossbowmen", "Halberdiers", "Trebuchet"], 8: ["Pike and shot", "Musketeers", "Cannon", "Knights"], 9: ["Musketeers", "Line infantry", "Cannon", "Dragoons"], 10: ["Riflemen", "Riflemen", "Cannon", "Dragoons"]}
SHIP = ["Galley"] * 5 + ["War galley", "War galley", "Carrack", "Galleon", "Frigate", "Ironclad"]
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
                now = WORLDS[w[0]] = {"map": {"type": "terra", "freq": int(w[3]) if len(w) > 3 else 48, "seed": 1775}, "start": date(w[1]), "step": int(w[2]), "peoples": {}, "states": []}
            elif k == "block":  # peoples and states of one part of the world at one time, for any world to use
                now = BLOCKS[rest.strip()] = {"peoples": {}, "states": []}
            elif k == "use":
                for b in rest.split(","):
                    b = BLOCKS[b.strip()]
                    # Two blocks may call different peoples by one id. The later gets a number.
                    new = {x: x if x not in now["peoples"] else x + "2" for x in b["peoples"]}
                    for x, f in b["peoples"].items():
                        f = json.loads(json.dumps(f))
                        for q in ("war", "allies"):
                            if q in f: f[q] = [new.get(y, y) for y in f[q]]
                        for q in ("opinion", "pacts"):
                            if q in f: f[q] = {new.get(y, y): z for y, z in f[q].items()}
                        now["peoples"][new[x]] = f
                    now["states"] += json.loads(json.dumps(b["states"]))
            elif k == "with":  # city states on top of those there are
                now.setdefault("states", []).extend(states(rest))
            elif k == "without":
                gone = [x.strip() for x in rest.split(",")]
                now["states"] = [x for x in now["states"] if x["name"] not in gone]
            elif k == "story":
                w = rest.split()
                now = STORIES[w[0]] = {"format": 1, "world": w[1], "you": w[2], "look": w[0], "name": "", "about": "", "brief": "", "start": date(w[3]), "goals": [], "events": []}
                if len(w) > 4: now["step"] = int(w[4])
            elif k in ("name", "about", "won", "lost"): now[k] = rest
            elif k == "calm": now[k] = int(rest)
            elif k == "brief": now["brief"] += ("\n\n" if now["brief"] else "") + rest
            elif k == "isles": now.setdefault("map", {})["isles"] = [[float(x) for x in q.split("/")[:2]] + [int(q.split("/")[2])] for q in rest.split(",")]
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
                # What a story says of a people stands in place of everything its world says.
                if "world" in now and pid in WORLDS[now["world"]]["peoples"]:
                    for x in WORLDS[now["world"]]["peoples"][pid]:
                        if x not in f: f[x] = None
                    for x in ("opinion", "pacts"):
                        was = WORLDS[now["world"]]["peoples"][pid].get(x)
                        if was and f.get(x): f[x] = {**{y: None for y in was if y not in f[x]}, **f[x]}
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
for k, w in WORLDS.items(): put(ROOT / f"scenarios/worlds/{k}.json", w)
for k, s in STORIES.items():
    # Peoples that a story leaves out are gone from the treaties of the others too.
    w = WORLDS.get(s["world"]) or json.loads((ROOT / f"scenarios/worlds/{s['world']}.json").read_text())
    gone = {p for p, f in s.get("peoples", {}).items() if f is None}
    for p, f in w["peoples"].items():
        if p in gone or s.get("peoples", {}).get(p): continue
        fix = {}
        for x in ("war", "allies"):
            if gone & set(f.get(x, [])): fix[x] = [o for o in f[x] if o not in gone]
        if fix: s.setdefault("peoples", {})[p] = fix
    for x in ("won", "lost"): s.setdefault(x, "")
    if not s["won"]: del s["won"]
    if not s["lost"]: del s["lost"]
    if not s["events"]: del s["events"]
    put(ROOT / f"scenarios/{k.lower()}.json", s)
print(len(WORLDS), "worlds,", len(STORIES), "stories")
