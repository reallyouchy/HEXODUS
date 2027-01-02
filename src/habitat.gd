extends RefCounted
const ESTATES = preload("res://src/estates.gd").DATA
const Trifles = preload("res://src/trifles.gd")
const Small = preload("res://src/small_life.gd")
# Tree community, ground layer, exposed lithology. Counts are per standard cell.
const TYPES = {
 "Swamp": [27, ["Willow", "Willow", "Alder", "Snag"], "Rush", "Lichen"],
 "Marsh": [5, ["Willow", "Snag"], "Rush", "Lichen"],
 "Bog": [8, ["Sprig", "Snag", "Birchwood"], "Heath", "Shale"],
 "Mangroves": [24, ["Mangrove"], "Rush", "Lichen"],
 "Redwoods": [48, ["Fir", "Fir", "Fir", "Sprig", "Cedar"], "Fern", "Lichen"],
 "Taiga": [42, ["Fir", "Fir", "Sprig", "Sprig", "Birchwood"], "Heath", "Granite"],
 "Forest": [47, ["Aspen", "Rowan", "Birchwood", "Alder", "Rowan", "Aspen", "Alder", "Birchwood", "Aspen", "Rowan", "Fir"], "Fern", "Lichen"],
 "Jungle": [44, ["Canopy", "Canopy", "Palm", "Canopy", "Willow"], "Fern", "Lichen"],
 "Savannah": [5, ["Thorn"], "Straw", "Redstone"],
 "Grassland": [2, ["Aspen", "Rowan", "Alder", "Rowan", "Birchwood"], "Meadow", "Granite"],
 "Wetland": [14, ["Willow", "Mangrove", "Snag"], "Rush", "Lichen"],
 "Tundra": [12, ["DwarfWillow", "DwarfWillow", "Sprig", "DwarfBirch", "DwarfWillow", "DwarfBirch"], "Heath", "Shale"],
 "Desert": [2, ["Cactus", "Thorn"], "Straw", "Redstone"],
 "Ice": [0, [], "", "IceShard"],
 "Sea ice": [0, [], "", "IceShard"]
}
const GROUND = ["Fireweed", "Lupine", "Yarrow", "Straw", "Sedge", "Meadow", "Heath", "Fern", "Rush", "Reeds"]
const BARE = ["Arch", "Granite", "Redstone", "Shale", "IceShard", "Lichen", "Snag"]
## The great peaks and cones keep their woods below this height, in the units of the ground itself.
const TREELINE = {3: 0.1, 4: 0.13, 9: 0.2, 28: 0.19, 29: 0.1, 33: 0.3, 35: 0.3, 36: 0.17, 37: 0.09, 39: 0.24, 40: 0.2, 48: 0.2, 49: 0.1, 50: 0.16, 53: 0.02, 55: 0.2}
const BROAD = ["Teak", "Sal", "DwarfWillow", "DwarfBirch", "Birchwood", "Aspen", "Rowan", "Alder", "Willow", "Meadow", "Sedge", "Cherry"]
## The heart of a desert, with desert on every side: sand, rock and bones, and nothing green.
static func barren(w, t): return t.bio == "Desert" and not t.water and t.river < 0 and not t.get("oasis", false) and t.get("natural_id", 0) <= 0 and t.adj.all(func(a): return w.tiles[a].bio == "Desert" and not w.tiles[a].water and not w.tiles[a].get("navigable", false))

## Everything that grows on a tile, worked out in one go.
static func plant(g, id):
 var out = lay(g, id)
 return out + Small.strew(g, id, out.filter(func(e): return e[0] not in GROUND))
static func lay(g, id):
 var bed = sow(g, id)
 grow(bed, 0)
 return bed.list

## Go on with a tile until the clock says `until`. True when all of it stands.
static func grow(bed, until):
 while bed.at < bed.count:
  if until > 0 and Time.get_ticks_usec() > until: return false
  bed.each.call(bed.at)
  bed.at += 1
 if bed.each and not bed.has("done"):
  bed.done = true
  bed.end.call()
 return true

static func ready_bed(list): return {"count": 0, "each": null, "list": list, "at": 0}

static func sow(g, id):
 var w = g.w
 var t = w.tiles[id]
 var rng = RandomNumberGenerator.new()
 rng.seed = id * 7919 + w.world_seed
 var coast_flora = preload("res://src/littoral.gd")
 # Islands that are wonders carry the full-grown country of their own shores, not the weed of the sea they stand in.
 var works = ESTATES.get(t.get("wonder", ""), {}).has("i")
 var isle = works or t.get("natural_id", -1) in [43, 44, 49, 54, 58]
 if isle:
  t = t.duplicate()
  t.water = false
  t.kind = "Plains"
  t.form = ""
  t.bio = "Grassland" if works else {43: "Savannah", 54: "Tundra"}.get(t.natural_id, "Jungle")
 if t.bio in coast_flora.MARINE: return ready_bed(coast_flora.bed(g, id, rng))
 var redwood = t.get("natural_id", -1) == 6
 var cfg = TYPES.get("Redwoods" if redwood else t.bio, [0, [], "", "Shale"])
 # Conifers belong to the high wonders, whatever the woods round about are made of.
 if t.get("natural_id", -1) in [26, 28, 31, 33]: cfg = TYPES.Taiga
 # Iceland has the dwarf scrub and heath of the tundra, and no trees.
 if t.get("natural_id", -1) == 54: cfg = [90, ["DwarfWillow", "DwarfBirch", "DwarfWillow"], "Heath", "Shale"]
 # A wonder brings its own planting with it.
 var estate = ESTATES.get(t.get("wonder", ""))
 if estate and estate.has("t"): cfg = estate.t
 # Tall pines close in round Old Faithful, and nothing smaller.
 if t.get("natural_id", -1) == 52: cfg = [110, ["Fir", "Fir", "Sprig"], "", "Granite"]
 # The cherries of Yoshino, thousands together, with a few old cedars dark among them.
 if t.get("natural_id", -1) == 57: cfg = [112, ["Cherry", "Cherry", "Cherry", "Cherry", "Cherry", "Cherry", "Cherry", "Cherry", "Cedar"], "Meadow", "Lichen"]
 # Nothing but bamboo grows in the grove.
 if t.get("natural_id", -1) == 32: cfg = [0, [], "Fern", "Lichen"]
 # The shores of a lake carry the plants of the country round about, and reeds in the shallows.
 var lake = t.kind == "Lake"
 if lake:
  var near = t.adj.filter(func(a): return not w.tiles[a].water and TYPES.has(w.tiles[a].bio))
  if near.is_empty(): return ready_bed([])
  var like = TYPES[w.tiles[near[id % near.size()]].bio]
  cfg = [int(like[0] * 0.6), like[1], like[2], like[3]]
 var falls = -1
 for a in t.adj + [id]: if w.tiles[a].get("natural_id", -1) in w.FALLS: falls = w.tiles[a].wonder_center
 var pours = w.tiles[falls].natural_id if falls >= 0 else -1
 var treeline = TREELINE.get(t.get("natural_id", -1), INF)
 var result = []
 var trees = cfg[0]
 if isle and not works: trees = {43: 46, 44: 420, 49: 90, 54: 90, 58: 170}[t.natural_id]
 # The forest is thickest about the cenote, where there is always water.
 if t.get("natural_id", -1) == 56: trees = 120
 # Acadia is one unbroken wood of maple, birch and spruce, thicker than any about it.
 if t.get("natural_id", -1) == 55: trees = 190
 # The Amazon's forest closes over its banks and runs on into the country on every side.
 if t.get("natural_id", -1) == 42 or t.has("amazon"): trees = 230
 elif t.bio in ["Jungle", "Forest", "Swamp"] and t.kind in ["Plains", "Hills"] and t.adj.any(func(a): return w.tiles[a].get("natural_id", -1) == 42 or w.tiles[a].has("amazon")):
  cfg = TYPES.Jungle
  trees = 150
 var geo = cfg[3]
 if t.kind == "Volcano":
  trees = int(trees * 0.6)
  geo = "IceShard" if t.bio in ["Ice", "Tundra"] else ("Redstone" if t.bio in ["Desert", "Savannah"] else "Shale")
 # Angel Falls: the table and the country at its foot carry the very woods of the jungle around them.
 var mesa = t.get("natural_id", -1) == 16
 var foot = w.Landmarks.lift_of(w, t) if mesa else 0.0
 if t.kind == "Mountains" and not mesa: trees = int(trees * 0.67)
 if t.res == "Wood" and trees > 0: trees = maxi(trees, 14)
 var coastal = t.form == "Coast"
 var ice = t.bio == "Sea ice"
 var seaside = not t.water and t.adj.any(func(i): return w.tiles[i].water and w.tiles[i].kind != "Lake")
 if seaside and t.bio == "Desert": trees = maxi(trees, 6)
 if seaside and t.bio == "Savannah": trees += 6
 if t.water and not ice and t.kind != "Lake" and t.adj.any(func(i): return w.tiles[i].bio == "Sea ice"):

  for b in 2 + rng.randi() % 4:
   var k0 = rng.randi() % t.corners.size()
   var f0 = rng.randf_range(0.1, 0.7)
   var vb = t.p.lerp(t.corners[k0], f0).normalized()
   var sb = w.landscape(vb, id)
   var sz = rng.randf_range(0.18, 0.5) * g.cell_scale()
   var trb = Transform3D(g.pose(vb) * Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(1.0, 0.7, 1.0) * sz), vb * (g.R - 0.012))
   result.append(["IceShard", trb, f0, g.site_data(id, sb)])
  return ready_bed(result)
 if t.water and not ice and t.kind != "Shallow ocean" and not lake: return ready_bed(result)
 var under_cliff = t.water and not ice and t.adj.any(func(i): return w.tiles[i].get("cliff", false))
 if t.water and not lake and not ice and t.bio != "Mangroves" and not under_cliff and not t.adj.any(func(i): return w.tiles[i].kind in ["Hills", "Mountains"]): return ready_bed(result)
 var outcrops = 6 if t.kind in ["Mountains", "Volcano", "Hills"] or coastal or t.water else 2
 if t.get("cliff", false): outcrops = 24
 if under_cliff: outcrops = 40
 if t.bio == "Ice": outcrops = 2
 var herbs = 0 if cfg[2] == "" or t.water and not lake or t.kind == "Volcano" else (4 if t.bio == "Desert" else (27 if t.bio in ["Tundra", "Grassland", "Marsh", "Savannah", "Bog"] else 14))
 # Wetlands are carpeted: reeds standing in the pools, sedge and tall grass on the ground between.
 var mire = t.bio in ["Swamp", "Marsh", "Bog", "Wetland"] and t.kind == "Plains"
 if mire: herbs = {"Swamp": 130, "Marsh": 210, "Bog": 150, "Wetland": 130}[t.bio]
 if lake:
  herbs = 0 if cfg[2] == "" else 70
  outcrops = 8
 var oasis = t.get("oasis", false)
 if oasis:
  trees = 11
  herbs = 22
  outcrops = 5
 # Date palms and fields of rush keep to the green strip of a desert river.
 var strip = t.bio == "Desert" and t.kind != "Mountains" and not t.get("canyon", false) and (t.river >= 0 or t.get("navigable", false))
 if strip:
  var broad = t.get("navigable", false)
  trees = maxi(trees, 48 if broad else 26)
  herbs = 150 if broad else 90
  outcrops = 4
 if barren(w, t):
  trees = 0
  herbs = 0
 if t.get("natural_id", -1) == 52: outcrops = 0
 # Fuji is bare from its rim to its foot.
 if t.get("natural_id", -1) == 9: return ready_bed(result)
 var scale = g.cell_scale()
 trees = ceili(trees * g.density)
 herbs = ceili(herbs * g.density)
 outcrops = ceili(outcrops * g.density)
 var each = func(n):
  var k = rng.randi() % t.corners.size()
  var a = rng.randf()
  var b = rng.randf()
  if a + b > 1.0:
   a = 1.0 - a
   b = 1.0 - b
  var v = (t.p + (t.corners[k] - t.p) * a + (t.corners[k - 1] - t.p) * b).normalized()
  var dist = v.distance_to(t.p) / w.spacing
  if t.kind == "Volcano" and dist < 0.37 or t.get("natural_id", 0) == 56 and dist < 0.36: return
  # Glades open between the cherries.
  if t.get("natural_id", 0) == 57 and n < trees and w.detail.get_noise_3dv(v * 4.6) < -0.2: return
  if t.get("natural_id", 0) == 11 and dist < 0.4: return
  if t.get("natural_id", 0) == 52 and dist + 0.16 * w.detail.get_noise_3dv(v * 3.0) < 0.42: return

  if oasis and n < trees + herbs and (dist < 0.17 or dist > 0.46): return
  var s = w.landscape(v, id)
  if strip and n < trees + herbs and s[2] < 0.012: return
  # Nothing takes root on living ice.
  if s.size() > 4 and s[4] and (s[4].y > 0.98 or t.get("natural_id", -1) == 54 and s[4].w > 0.4): return
  # Height as it would be on a world of standard size.
  var h = s[0] / w.lay
  var rock = n >= trees + herbs
  var herb = not rock and n >= trees
  # Forest on the rainy slopes of Hawaii, none on the lava or the high brown country.
  if t.get("natural_id", 0) == 58 and (h < 0.02 or h > 0.135 or s[4] and s[4].w > 0.25 or w.Landmarks.arid(w, id, v)): return
  # Iceland is bare: grass, ash, rock and ice.
  if t.get("natural_id", 0) == 54 and not rock: return
  if t.get("natural_id", 0) == 50 and w.Landmarks.overhang(w, id, v) != Vector3.ZERO: return
  if t.get("natural_id", 0) == 55 and h < w.Landmarks.tarn(w, id, 55) + 0.003: return
  if not rock and not t.water and seaside and t.bio != "Mangroves" and h < 0.022: return
  var kind = geo
  var size = rng.randf_range(0.061, 0.161)
  if rock:
   if t.water and not lake:
    if ice:
     if rng.randf() > 0.22: return
     h = -0.012
    elif h < -0.04 or h > 0.02: return
   elif h < 0.001 or dist < 0.15 or s[2] > 0.5 or h > treeline: return
   if t.water and not lake or coastal or t.kind == "Mountains": size *= 1.38 if not under_cliff else rng.randf_range(1.0, 2.1)
   if not t.water or lake:
    size *= 0.79
    if h > 0.29: size *= 0.76
    h -= size * 0.067 * scale / w.lay
  else:
   var pool = mire and s.size() > 5 and s[5] != null and s[5].x > h * w.lay
   # Reed beds stand here and there along the shallows, never all the way round.
   if lake and herb and s[2] > 0.05 and s[2] < 1.0 and w.detail.get_noise_3dv(v * 2.7) > -0.02: pool = true
   if pool and not herb and t.bio != "Swamp": return
   if pool and herb and rng.randf() < 0.35: return
   if t.get("natural_id", 0) == 51:
    # Papyrus lines the channels; the islands and the open water stay clear enough to be seen.
    var fan = w.Landmarks.delta(w, t.wonder_center, v)
    if fan.x > 0.05 or pool or rng.randf() < 0.55: return
   if h < 0.012 or (s[2] > 0.04 and not pool) or h > 0.26 + 0.24 * t.heat and not mesa: return
   # Nothing clings to the walls between.
   if mesa and h > foot + 0.09 and h < foot + 0.33: return
   # The brink of a great falls stays open, so that the water can be seen.
   if falls >= 0 and w.Landmarks.gorge_at(w, falls, pours, v).x < (0.27 if pours == 24 else 0.36): return
   if falls >= 0:
    var brook = w.Landmarks.feed_at(w, falls, pours, v)
    if brook.y < 0.95 and brook.x < w.Landmarks.fan_half(brook.y, pours) + 0.06: return
    if brook.y < 1.4 and brook.x < 0.5 and h < w.Landmarks.lift_of(w, w.tiles[falls]) + 0.014: return
   if h > treeline or t.get("natural_id", 0) == 33 and dist < 0.38: return
   if herb:
    kind = cfg[2]
    if s[2] > 0.01 or h < 0.029: kind = "Reeds" if mire or pool else "Rush"
    elif mire:
     var patch = w.detail.get_noise_3dv(v * 5.3)
     kind = "Reeds" if patch > 0.0 else ("Sedge" if patch > -0.12 or t.bio != "Marsh" else "Meadow")
     if t.bio == "Bog" and rng.randf() < 0.4: kind = "Heath"
    if oasis: kind = "Rush" if dist < 0.27 else "Meadow"
    elif strip: kind = "Rush" if rng.randf() < 0.4 else "Meadow"
    elif t.bio in ["Tundra", "Grassland", "Savannah", "Forest", "Taiga"]:
     var bloom = w.detail.get_noise_3dv(v * 6.1)
     if bloom > 0.07: kind = "Yarrow" if t.bio in ["Savannah"] else ("Fireweed" if bloom > 0.25 else "Lupine")
    size *= 0.52 if not mire else 0.8
   else:
    if dist < 0.155 and not mesa or w.detail.get_noise_3dv(v * 4.2) < -0.29: return
    kind = cfg[1][rng.randi() % cfg[1].size()]
    if t.bio == "Desert" and (h < 0.035 or s[2] > 0.01 or seaside or oasis): kind = "Palm"
    if kind == "Cactus": size *= 0.62
    if redwood: size *= 1.25
    if t.get("natural_id", 0) == 57:
     size = lerpf(0.075, 0.13, inverse_lerp(0.061, 0.161, size))
     if kind == "Snag": kind = "Cherry"
    if t.get("natural_id", 0) == 52:
     size = lerpf(0.12, 0.17, inverse_lerp(0.061, 0.161, size))
     if kind == "Snag": kind = "Fir"
    if t.bio == "Forest" and kind in BROAD: size *= 1.15
    if t.bio != "Desert" and rng.randf() < 0.032: kind = "Snag"
  var yaw = rng.randf() * TAU

  # Woodland keeps in step with the houses beside it.
  size *= 0.84
  var tr = Transform3D(g.pose(v) * Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * size * scale), v * (g.R + h * w.lay - 0.002 - size * scale * 0.05))
  result.append([kind, tr, dist, g.site_data(id, s)])
 # Every third plant or so plays host; their order is kept, so nothing else moves.
 var end = func(): 
  var hosts = result.filter(func(e): return e[0] not in GROUND)
  result.append_array(Trifles.strew(g, id, rng, hosts))
 return {"count": trees + herbs + outcrops, "each": each, "end": end, "list": result, "at": 0}
