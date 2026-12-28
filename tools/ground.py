"""Sets the towns of a scenario down on the tiles of its Earth (tools/land/*.txt, written by tools/land.gd).
Every town wants its true place. Two towns stand at least two tiles apart, three where there is room. What matters most, the
player's seat, the towns of the goals and the capitals, goes first, and a town is moved aside only when all of them together
lose less by it. A lesser town that would end up far from home is left out."""
import gzip, json, math, pathlib
import numpy as np
HERE = pathlib.Path(__file__).resolve().parent / "land"
AT = np.array(json.load(gzip.open(HERE / "points.json.gz", "rt"))["at"])
R = np.radians(AT)
V = np.stack([np.cos(R[:, 0]) * np.cos(R[:, 1]), np.cos(R[:, 0]) * np.sin(R[:, 1]), np.sin(R[:, 0])], 1).astype(np.float64)
CELL = math.degrees(math.sqrt(4 * math.pi / len(AT)) * 1.07)
def vec(at):
    a, b = math.radians(at[0]), math.radians(at[1])
    return np.array([math.cos(a) * math.cos(b), math.cos(a) * math.sin(b), math.sin(a)])
def away(v, w): return np.degrees(np.arccos(np.clip(w @ v, -1, 1))) / CELL
class Land:
    kept = {}
    def __new__(cls, name):
        if name not in cls.kept:
            self = super().__new__(cls)
            self.kind = np.array([int(c) for c in (HERE / f"{name}.txt").read_text().strip()])
            self.adj = {}
            # which continent or island each tile belongs to
            self.shore = np.full(len(AT), -1)
            for i in range(len(AT)):
                if self.kind[i] == 1 or self.shore[i] >= 0: continue
                self.shore[i] = i
                edge = [i]
                while edge:
                    for j in self.beside(edge.pop()):
                        if self.kind[j] != 1 and self.shore[j] < 0:
                            self.shore[j] = i
                            edge.append(j)
            cls.kept[name] = self
        return cls.kept[name]
    def beside(self, i):
        if i not in self.adj:
            d = away(V[i], V)
            self.adj[i] = [int(j) for j in np.where((d < 1.42) & (d > 0.1))[0]]
        return self.adj[i]
    def wet(self, i): return any(self.kind[j] in (1, 4) for j in self.beside(i))
    def places(self, at, reach):
        """[(cost, tile)] for a town that truly stood at `at`, the best first."""
        v = vec(at)
        d = away(v, V)
        here = int(np.argmin(d))
        dry = np.where(self.kind != 1)[0]
        home = self.shore[dry[np.argmin(d[dry])]]
        port = self.kind[here] == 1 or self.wet(here)
        out = []
        # nobody is moved across the sea, unless the island has next to no ground
        big = sum(self.shore[i] == home and self.kind[i] in (0, 2) for i in np.where(d <= 4.0)[0]) >= 3
        for i in np.where(d <= reach + 0.6)[0]:
            if big and self.shore[i] != home: continue
            if self.kind[i] in (1, 3, 4, 5): continue
            off = float(d[i]) + (0.3 if self.kind[i] == 2 else 0) + (0.5 if port and not self.wet(i) else 0) + (2.0 if self.shore[i] != home else 0)
            out.append((off, int(i)))
        return sorted(out)

CLOSE, FAIR = 1.55, 2.55
ROUND = {}
def round_(i):
    if i not in ROUND:
        d = away(V[i], V)
        ROUND[i] = [int(j) for j in np.where(d < CLOSE)[0]], [int(j) for j in np.where((d >= CLOSE) & (d < FAIR))[0]]
    return ROUND[i]
def settle(land, towns):
    """towns: [{"at", "who", "weight", "goal"}]. Gives each its tile under "tile", or None for one that has no room."""
    land = Land(land)
    order = sorted(range(len(towns)), key=lambda k: -towns[k]["weight"])
    spots, where = {}, {}
    for k in order:
        t = towns[k]
        reach = 4.0 if t["goal"] else (2.6 if t["weight"] >= 25 else 1.9)
        spots[k] = [p for p in land.places(t["at"], reach) if p[0] <= reach + 1.0]
    def lack(k): return 60.0 + towns[k]["weight"] * 3 if towns[k]["goal"] or towns[k]["weight"] >= 25 else 5.0 + towns[k]["weight"] * 0.6
    def price(k, off): return off * off * (5.0 if towns[k]["weight"] >= 1000 else 1.6 if towns[k]["weight"] >= 25 else 1.0)
    held = {}  # which town stands on a tile
    def put(k, i):
        if k in where: held.pop(where.pop(k), None)
        if i is not None: where[k], held[i] = i, k
    def near(i, but=()):
        return [held[j] for j in round_(i)[0] if j in held and held[j] not in but]
    def crowd(k, i):
        """What it costs to stand only two tiles from strangers."""
        return sum(3.2 for j in round_(i)[1] if j in held and held[j] != k and towns[held[j]]["who"] != towns[k]["who"])
    def best(k, but=()):
        low, at = lack(k), None
        for off, i in spots[k]:
            c = price(k, off)
            if c >= low: break
            if near(i, (k,) + tuple(but)): continue
            c += crowd(k, i)
            if c < low: low, at = c, i
        return low, at
    cost = {}
    for k in order:
        cost[k], i = best(k)
        put(k, i)
    for sweep in range(8):
        moved = False
        for k in order:
            if cost[k] < 1.2: continue
            for off, i in spots[k][:20]:
                own = price(k, off)
                if own >= cost[k] - 0.05: break
                out = near(i, (k,))
                if len(out) > 3: continue
                was = {q: (where.get(q), cost[q]) for q in out + [k]}
                for q in was: put(q, None)
                put(k, i)
                own += crowd(k, i)
                new = {k: own}
                for q in sorted(out, key=lambda q: -towns[q]["weight"]):
                    c, j = best(q)
                    new[q] = c
                    put(q, j)
                if sum(new.values()) + 0.05 < sum(c for _, c in was.values()):
                    cost.update(new)
                    moved = True
                    break
                for q in was: put(q, None)
                for q, (j, _) in was.items(): put(q, j)
        if not moved: break
    for k, t in enumerate(towns):
        t["tile"] = where.get(k)
        t["off"] = round(float(away(vec(t["at"]), V[where[k]])), 1) if k in where else None
        if k in where: t["put"] = [float(x) for x in AT[where[k]]]
    return towns
