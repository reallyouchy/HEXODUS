extends SceneTree
## Numeric check, no rendering: share of land in each biome per world, against Earth's.
const EARTH={"Ice":5.,"Tundra":8.,"Taiga":12.,"Forest":15.,"Grassland":14.,"Desert":18.,"Savannah":12.,"Jungle":10.,"Wetland":4.}
const WET=["Swamp","Marsh","Bog","Mangroves"]
func _init():
	var seeds=[1847,12,998,102,20004,1,34803,78]
	if OS.get_environment("SEEDS"):seeds=Array(OS.get_environment("SEEDS").split(",")).map(func(x):return int(x))
	var total={}
	var land_all=0
	var sea_ice=0.
	var ocean=0.
	var ice_lat=90.
	for s in seeds:
		var w=preload("res://src/planet.gd").new()
		w.generate(s)
		var count={}
		var land=0
		for t in w.tiles:
			if t.water:
				if t.kind!="Lake":
					ocean+=1
					if t.bio=="Sea ice":
						sea_ice+=1
						ice_lat=minf(ice_lat,rad_to_deg(asin(absf(t.p.y))))
				continue
			land+=1
			var b="Wetland" if t.bio in WET else t.bio
			count[b]=count.get(b,0)+1
		var line="seed %d:"%s
		for b in EARTH:
			line+=" %s %d%%"%[b,roundi(100.*count.get(b,0)/max(1,land))]
			total[b]=total.get(b,0)+count.get(b,0)
		land_all+=land
		print(line)
	var off=0.
	var line="all worlds:"
	for b in EARTH:
		var pct=100.*total.get(b,0)/max(1,land_all)
		line+=" %s %.0f%% (Earth %.0f%%)"%[b,pct,EARTH[b]]
		off=maxf(off,absf(pct-EARTH[b]))
	print(line)
	print("sea ice %.1f%% of ocean (Earth about 5%%), largest gap from Earth %.1f points"%[100.*sea_ice/max(1.,ocean),off])
	print("sea ice reaches no closer to the equator than %.0f degrees"%ice_lat)
	if off>5. or ice_lat<55.:
		print("FAIL • biome shares")
		quit(1)
	else:
		print("PASS • biome shares within 5 points of Earth's")
		quit()
