extends RefCounted
const HOURS = ["Midday", "Twilight", "Midnight", "Dawn"]
const MOONS = ["New moon", "Waxing crescent", "First quarter", "Waxing gibbous", "Full moon", "Waning gibbous", "Last quarter", "Waning crescent"]
const SEASONS = ["Spring", "Summer", "Autumn", "Winter"]



const DAY = 4
const SEASON = 8
const YEAR = 32
static func day(turn): return int((turn - 1) / float(DAY))
static func moon(turn): return (turn + 1) % 8
## One eclipse of the sun and one of the moon in each year, about half a year apart and never in the first weeks of a game.
## Which half each falls in belongs to the world. The sun goes dark on the morning after a new moon, the moon on a night
## when it is full.
static func eclipse(turn, seed_):
 if turn < 10: return ""
 var at = (turn - 1) % YEAR + 1
 var early = absi(hash([seed_, "sun"])) % 2 == 0
 if at == (8 if early else 24): return "Solar eclipse"
 if at == (27 if early else 11): return "Lunar eclipse"
 return ""
static func hour(turn): return (turn - 1) % DAY
static func period(turn): return int((turn - 1) / float(SEASON))
static func season(turn, y = 1.0): return (period(turn) + (2 if y < 0.0 else 0)) % 4
static func year(turn): return 1 + int((turn - 1) / float(YEAR))
static func season_turn(turn): return (turn - 1) % SEASON
static func season_day(turn): return int(season_turn(turn) / float(DAY))
static func angle(turn, f = 0.0): return TAU * ((turn - 1) % YEAR + f - 3.5) / float(YEAR)
## How far the cherries are in flower: buds in the first days of spring, full by its third turn, fallen by its end.
static func blossom(turn, side): return flowering(angle(turn), side)
static func flowering(a, side):
 var p = wrapf(a + (PI if side < 0.0 else 0.0), -PI, PI)
 return smoothstep(-0.8, -0.35, p) * (1.0 - smoothstep(0.35, 0.8, p))
static func warmth(turn, t, a = null): return sin(angle(turn) if a == null else a) * signf(t.p.y) * smoothstep(0.08, 0.68, absf(t.p.y))
static func heat(turn, t): return t.heat + 0.205 * warmth(turn, t) + [0.026, 0.0, -0.038, -0.012][hour(turn)]
static func rain(turn, t):
 var a = angle(turn)
 var lat = absf(t.p.y)
 var monsoon = sin(a) * signf(t.p.y)
 return clampf(t.wet + smoothstep(0.035, 0.3, lat) * lerpf(0.24 * monsoon, 0.14 * cos(a) * signf(t.p.y) - 0.09 * monsoon, smoothstep(0.35, 0.62, lat)), 0.0, 1.0)
## What the year does to a field: a lean winter, a green spring, a full autumn. The tropics hardly notice.
static func harvest(turn, t):
 return 1.0 + [0.0, 0.15, 0.4, -0.45][season(turn, t.p.y)] * smoothstep(0.08, 0.4, absf(t.p.y))
static func yield_change(turn, t):
 if t.water or t.kind in ["Mountains", "Volcano"] or absf(t.p.y) < 0.1: return 0
 var s = season(turn, t.p.y)
 if s == 3 and heat(turn, t) < 0.24 and t.bio != "Ice": return -1
 if s == 2 and (t.improvement == "Farm" or t.bio in ["Grassland"]): return 1
 if s == 1 and t.river < 0 and rain(turn, t) < 0.22 and t.bio in ["Savannah", "Grassland"]: return -1
 if s == 1 and t.bio == "Savannah" and rain(turn, t) > 0.54: return 1
 return 0
