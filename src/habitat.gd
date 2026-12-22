extends RefCounted
# Tree community, ground layer, exposed lithology. Counts are per standard cell.
const TYPES={
	"Swamp":[31,["Willow","Willow","Alder","Snag"],"Rush","Lichen"],
	"Marsh":[5,["Willow","Snag"],"Rush","Lichen"],
	"Bog":[8,["Sprig","Snag","Birchwood"],"Heath","Shale"],
	"Mangroves":[27,["Mangrove"],"Rush","Lichen"],
	"Redwoods":[55,["Fir","Fir","Fir","Sprig","Cedar"],"Fern","Lichen"],
	"Taiga":[51,["Fir","Fir","Sprig","Sprig","Birchwood"],"Heath","Granite"],
	"Forest":[58,["Aspen","Rowan","Birchwood","Alder","Rowan","Aspen","Alder","Birchwood","Aspen","Rowan","Fir"],"Fern","Lichen"],
	"Monsoon forest":[30,["Teak","Sal","Teak","Bamboo","Sal","Bamboo","Teak"],"Straw","Redstone"],
	"Jungle":[52,["Canopy","Canopy","Palm","Canopy","Willow"],"Fern","Lichen"],
	"Savannah":[5,["Thorn","Thorn","SavannaGiant"],"Straw","Redstone"],
	"Grassland":[2,["Aspen","Rowan","Alder","Rowan","Birchwood"],"Meadow","Granite"],
	"Steppe":[1,["Cedar","Snag"],"Straw","Shale"],
	"Wetland":[14,["Willow","Mangrove","Snag"],"Rush","Lichen"],
	"Tundra":[16,["DwarfWillow","DwarfWillow","Sprig","DwarfBirch","DwarfWillow","DwarfBirch"],"Heath","Shale"],
	"Desert":[2,["Cactus","Snag"],"Straw","Redstone"],
	"Ice":[0,[],"","IceShard"],
	"Sea ice":[0,[],"","IceShard"]
}
const GROUND=["Fireweed","Lupine","Yarrow","Straw","Sedge","Meadow","Heath","Fern","Rush"]
const BARE=["Arch","Granite","Redstone","Shale","IceShard","Lichen","Snag"]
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
	var seaside=not t.water and t.adj.any(func(i):return w.tiles[i].water and w.tiles[i].kind!="Lake")
	if seaside and t.bio=="Desert":trees=maxi(trees,6)
	if seaside and t.bio=="Savannah":trees+=6
	if t.water and not ice and t.kind!="Lake" and t.adj.any(func(i):return w.tiles[i].bio=="Sea ice"):
		# Icebergs drifting off the pack ice and in polar seas.
		for b in 2+rng.randi()%4:
			var k0=rng.randi()%t.corners.size()
			var f0=rng.randf_range(.1,.7)
			var vb=t.p.lerp(t.corners[k0],f0).normalized()
			var sb=w.landscape(vb,id)
			var sz=rng.randf_range(.18,.5)*g.cell_scale()
			var trb=Transform3D(g.pose(vb)*Basis(Vector3.UP,rng.randf()*TAU)*Basis.from_scale(Vector3(1.,.7,1.)*sz),vb*(g.R-.012))
			result.append(["IceShard",trb,f0,g.site_data(id,sb)])
		return result
	if t.water and not ice and t.kind!="Shallow ocean":return result
	if t.water and not ice and t.bio!="Mangroves" and not t.adj.any(func(i):return w.tiles[i].kind in ["Hills","Mountains"]):return result
	var outcrops=6 if t.kind in ["Mountains","Volcano","Hills"] or coastal or t.water else 2
	if t.get("cliff",false):outcrops=11
	var arch=t.bio=="Desert" and t.kind in ["Hills","Mountains"] and absi(hash([id,w.world_seed,5]))%3==0
	if t.bio=="Ice":outcrops=2
	var herbs=0 if cfg[2]=="" or t.water or t.kind=="Volcano" else (4 if t.bio=="Desert" else (27 if t.bio in ["Tundra","Grassland","Marsh","Savannah","Steppe","Bog"] else 14))
	var oasis=t.get("oasis",false)
	if oasis:
		trees=11
		herbs=22
		outcrops=5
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
		# Oasis life crowds the pond's edge; rocks lie a little further out.
		if oasis and n<trees+herbs and (dist<.17 or dist>.46):continue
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
			elif h<.001 or dist<.15 or s[2]>.5:continue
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
				if oasis:kind="Rush" if dist<.27 else "Meadow"
				elif t.bio in ["Tundra","Grassland","Steppe","Savannah","Forest","Bog","Taiga"]:
					var bloom=w.detail.get_noise_3dv(v*6.1)
					if bloom>.07:kind="Yarrow" if t.bio in ["Savannah","Steppe"] else ("Fireweed" if bloom>.25 else "Lupine")
				size*=.52
			else:
				if dist<.155 or w.detail.get_noise_3dv(v*4.2)<-.29:continue
				kind=cfg[1][rng.randi()%cfg[1].size()]
				if t.bio=="Desert" and (h<.035 or s[2]>.01 or seaside or oasis):kind="Palm"
				if kind=="Cactus":size*=.62
				if redwood:size*=1.25
				if t.bio=="Forest" and kind in BROAD:size*=1.15
				if rng.randf()<.032:kind="Snag"
		if kind=="Arch":size=rng.randf_range(.3,.42)
		var yaw=rng.randf()*TAU
		# Sink each plant and stone a little so it grows out of the ground rather than sitting on it.
		var tr=Transform3D(g.pose(v)*Basis(Vector3.UP,yaw)*Basis.from_scale(Vector3.ONE*size*scale),v*(g.R+h-.002-size*scale*.05))
		result.append([kind,tr,dist,g.site_data(id,s)])
	return result
