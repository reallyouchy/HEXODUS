extends RefCounted
const HOURS=["Midday","Twilight","Midnight","Dawn"]
const MOONS=["New moon","Waxing crescent","First quarter","Waxing gibbous","Full moon","Waning gibbous","Last quarter","Waning crescent"]
const SEASONS=["Spring","Summer","Autumn","Winter"]
## Each turn moves one step through the day (4 steps = 1 day) and one phase of the moon.
## One full moon cycle (8 turns) is one season, so a year is 32 turns.
## Full and new moon fall on the midnight turns, so the night sky shows them.
static func day(turn):return int((turn-1)/4.)
static func moon(turn):return (turn+1)%8
static func hour(turn):return (turn-1)%4
static func period(turn):return int((turn-1)/8.)
static func season(turn,y=1.):return (period(turn)+(2 if y<0. else 0))%4
static func year(turn):return 1+int((turn-1)/32.)
static func season_turn(turn):return (turn-1)%8
static func angle(turn):return TAU*((turn-1)%32-3.5)/32.
static func warmth(turn,t):return sin(angle(turn))*signf(t.p.y)*smoothstep(.08,.68,absf(t.p.y))
static func heat(turn,t):return t.heat+.205*warmth(turn,t)+[.026,0.,-.038,-.012][hour(turn)]
static func rain(turn,t):
	var a=angle(turn)
	var lat=absf(t.p.y)
	var monsoon=sin(a)*signf(t.p.y)
	return clampf(t.wet+smoothstep(.035,.3,lat)*lerpf(.24*monsoon,.14*cos(a)*signf(t.p.y)-.09*monsoon,smoothstep(.35,.62,lat)),0.,1.)
static func yield_change(turn,t):
	if t.water or t.kind in ["Mountains","Volcano"] or absf(t.p.y)<.1:return 0
	var s=season(turn,t.p.y)
	if s==3 and heat(turn,t)<.24 and t.bio!="Ice":return -1
	if s==2 and (t.improvement=="Farm" or t.bio in ["Grassland","Steppe"]):return 1
	if s==1 and t.river<0 and rain(turn,t)<.22 and t.bio in ["Savannah","Steppe","Grassland"]:return -1
	if s==1 and t.bio=="Savannah" and rain(turn,t)>.54:return 1
	return 0
