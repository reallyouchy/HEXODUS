extends RefCounted
const HOURS=["Midday","Twilight","Midnight","Dawn"]
const MOONS=["New moon","Waxing crescent","First quarter","Waxing gibbous","Full moon","Waning gibbous","Last quarter","Waning crescent"]
const SEASONS=["Spring","Summer","Autumn","Winter"]
## Four turns make a day (midday, twilight, midnight, dawn). The moon moves one phase a day,
## so one full lunar cycle of eight days (32 turns) is one season, and a year is 128 turns.
## Historical dates and technological ages run independently of this calendar.
const DAY=4
const SEASON=32
const YEAR=128
static func day(turn):return int((turn-1)/float(DAY))%(YEAR/DAY)
static func moon(turn):return day(turn)%8
static func hour(turn):return (turn-1)%DAY
static func period(turn):return int((turn-1)/float(SEASON))
static func season(turn,y=1.):return (period(turn)+(2 if y<0. else 0))%4
static func year(turn):return 1+int((turn-1)/float(YEAR))
static func season_turn(turn):return (turn-1)%SEASON
static func season_day(turn):return int(season_turn(turn)/float(DAY))
## Continuous position in the year, eased within the day so seasons blend instead of switching.
static func angle(turn,f=0.):return TAU*((turn-1)%YEAR+f-15.5)/float(YEAR)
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
