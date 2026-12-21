extends RefCounted
# Tree community, ground layer, exposed lithology. Counts are per standard cell.
const TYPES={
	"Swamp":[31,["Willow","Willow","Alder","Snag"],"Rush","Lichen"],
	"Marsh":[5,["Willow","Snag"],"Rush","Lichen"],
	"Bog":[8,["Sprig","Snag","Birchwood"],"Heath","Shale"],
	"Mangroves":[27,["Mangrove"],"Rush","Lichen"],
	"Redwoods":[55,["Fir","Fir","Fir","Sprig","Cedar"],"Fern","Lichen"],
	"Taiga":[51,["Fir","Fir","Sprig","Sprig","Birchwood"],"Heath","Granite"],
	"Forest":[47,["Fir","Cedar","Fir","Birchwood","Aspen","Sprig","Alder","Sprig","Rowan"],"Fern","Lichen"],
	"Monsoon forest":[30,["Teak","Sal","Teak","Bamboo","Sal","Bamboo","Teak"],"Straw","Redstone"],
	"Jungle":[52,["Canopy","Canopy","Palm","Canopy","Willow"],"Fern","Lichen"],
	"Savannah":[8,["Thorn","Thorn","SavannaGiant"],"Straw","Redstone"],
	"Grassland":[3,["Cedar","Aspen","Rowan","Alder","Fir"],"Meadow","Granite"],
	"Steppe":[1,["Cedar","Snag"],"Straw","Shale"],
	"Wetland":[14,["Willow","Mangrove","Snag"],"Rush","Lichen"],
	"Tundra":[7,["DwarfWillow","DwarfWillow","Sprig","DwarfBirch","DwarfWillow"],"Heath","Shale"],
	"Desert":[2,["Cactus","Snag"],"Straw","Redstone"],
	"Ice":[0,[],"","IceShard"],
	"Sea ice":[0,[],"","IceShard"]
}
const GROUND=["Fireweed","Lupine","Yarrow","Straw","Sedge","Meadow","Heath","Fern","Rush"]
const BARE=["Granite","Redstone","Shale","IceShard","Lichen","Snag"]
const BROAD=["Teak","Sal","DwarfWillow","DwarfBirch","Birchwood","Aspen","Rowan","Alder","Willow","Meadow","Sedge"]
static func plant(g,id):
	var w=g.w
	var t=w.tiles[id]
	var rng=RandomNumberGenerator.new()
	rng.seed=id*7919+w.world_seed
	var coast_flora=preload("res://src/littoral.gd")
	if t.bio in coast_flora.MARINE:return coast_flora.bed(g,id,rng)
	var redwood=t.get("natural_id",-1)==6
	var cfg=TYPES.get("Redwoods" if redwood else t.bio,[0,[],"","Shale"])
	var result=[]
	var trees=cfg[0]
	var geo=cfg[3]
	if t.kind=="Volcano":
		trees=int(trees*.6)
		geo="IceShard" if t.bio in ["Ice","Tundra"] else ("Redstone" if t.bio in ["Desert","Savannah"] else "Shale")
	if t.kind=="Mountains":trees=int(trees*.67)
	if t.res=="Wood" and trees>0:trees=maxi(trees,14)
	var coastal=t.form=="Coast"
	var ice=t.bio=="Sea ice"
	if t.water and not ice and t.kind!="Shallow ocean":return result
	if t.water and not ice and t.bio!="Mangroves" and not t.adj.any(func(i):return w.tiles[i].kind in ["Hills","Mountains"]):return result
	var outcrops=6 if t.kind in ["Mountains","Volcano","Hills"] or coastal or t.water else 2
	if t.bio=="Ice":outcrops=2
	var herbs=0 if cfg[2]=="" or t.water or t.kind=="Volcano" else (4 if t.bio=="Desert" else (27 if t.bio in ["Tundra","Grassland","Marsh","Savannah","Steppe","Bog"] else 14))
	var scale=g.cell_scale()
	for n in trees+herbs+outcrops:
		var k=rng.randi()%t.corners.size()
		var a=rng.randf()
		var b=rng.randf()
		if a+b>1.:
			a=1.-a
			b=1.-b
		var v=(t.p+(t.corners[k]-t.p)*a+(t.corners[k-1]-t.p)*b).normalized()
		var dist=v.distance_to(t.p)/w.spacing
		if t.kind=="Volcano" and dist<.37:continue
		var s=w.landscape(v,id)
		var h=s[0]
		var rock=n>=trees+herbs
		var herb=not rock and n>=trees
		var kind=geo
		var size=rng.randf_range(.061,.161)
		if rock:
			if t.water:
				if ice:
					if rng.randf()>.22:continue
					h=-.012
				elif h<-.04 or h>.02:continue
			elif h<.001 or dist<.15:continue
			if t.water or coastal or t.kind=="Mountains":size*=1.38
			if not t.water:
				size*=.79
				if h>.29:size*=.76
				h-=size*.067*scale
		else:
			if t.bio in ["Swamp","Bog","Marsh"] and h>-.019 and s[2]<.15:h=maxf(.012,h)
			if h<.012 or s[2]>.04 or h>.26+.24*t.heat:continue
			if herb:
				kind=cfg[2]
				if s[2]>.01 or h<.029 or t.bio=="Marsh":kind="Rush"
				elif t.bio in ["Tundra","Grassland","Steppe","Savannah","Forest","Bog","Taiga"]:
					var bloom=w.detail.get_noise_3dv(v*6.1)
					if bloom>.07:kind="Yarrow" if t.bio in ["Savannah","Steppe"] else ("Fireweed" if bloom>.25 else "Lupine")
				size*=.52
			else:
				if dist<.155 or w.detail.get_noise_3dv(v*4.2)<-.29:continue
				kind=cfg[1][rng.randi()%cfg[1].size()]
				if t.bio=="Desert" and (h<.035 or s[2]>.01):kind="Palm"
				if kind=="Cactus":size*=.62
				if redwood:size*=1.25
				if rng.randf()<.032:kind="Snag"
		var yaw=rng.randf()*TAU
		# Sink each plant and stone a little so it grows out of the ground rather than sitting on it.
		var tr=Transform3D(g.pose(v)*Basis(Vector3.UP,yaw)*Basis.from_scale(Vector3.ONE*size*scale),v*(g.R+h-.002-size*scale*.05))
		result.append([kind,tr,dist,g.site_data(id,s)])
	return result
