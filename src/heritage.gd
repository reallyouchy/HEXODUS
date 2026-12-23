extends RefCounted
## Where the natural wonders stand on the true Earth. Every place was chosen by hand for each of the four
## globes, cell by cell, so that a falls lies on its own river and a fjord on its own coast. The grid of a
## given size is always the same, so a number always means the same patch of the planet.
##
## Two wonders, or a wonder and a people that starts the game at home, may want one cell on a coarse globe.
## Then the wonder is left out, and the setup page says so with the same red mark as two crowded homelands.

## Cells of each wonder by number of tiles on the globe. The first is its heart.
const SITES = {
 1212: {1: [716, 722], 2: [916, 921, 1152], 3: [1188], 4: [1026], 5: [470], 6: [239], 7: [221], 8: [900], 9: [636], 10: [142, 18], 11: [229], 12: [1208], 13: [639], 14: [309], 15: [305], 16: [85, 290], 17: [138, 132], 18: [383], 19: [218], 20: [422], 21: [1033], 22: [316], 23: [720], 24: [1046, 1045], 25: [33, 34], 26: [231, 230, 240], 27: [321, 326, 511], 28: [147], 29: [1034, 1035], 30: [1205], 31: [128, 134, 127], 32: [629], 33: [238]},
 2562: {1: [2048, 1363], 2: [1782, 2363, 1849, 2384], 3: [2556], 4: [2066], 5: [981, 2206], 6: [461, 560], 7: [456, 465], 8: [1854], 9: [1346], 10: [206, 207], 11: [457], 12: [2504, 2507], 13: [1321, 1227], 14: [458], 15: [685], 16: [661, 78, 662], 17: [208, 200], 18: [803], 19: [443], 20: [826], 21: [2148], 22: [580], 23: [1439], 24: [2203, 2199], 25: [586, 574], 26: [463, 455, 462], 27: [567, 626, 999], 28: [218], 29: [2169, 2160], 30: [2509, 2508], 31: [252, 286, 287], 32: [1347], 33: [460]},
 5762: {1: [4659, 4672], 2: [4142, 4154, 4165, 4164], 3: [5636], 4: [4716], 5: [2135, 2112], 6: [1047, 1028, 1027], 7: [941, 964, 987], 8: [4061], 9: [2856], 10: [581, 570], 11: [983], 12: [5724, 5733], 13: [2923, 2909, 2910], 14: [962], 15: [1363], 16: [1251, 1252, 329], 17: [582, 571], 18: [1744], 19: [937], 20: [1897], 21: [4777], 22: [942], 23: [3266], 24: [4825, 4824], 25: [1236, 1235], 26: [986, 1007, 1008], 27: [1440, 1451, 2326], 28: [610], 29: [4775, 4776], 30: [5716, 5725, 2896], 31: [507, 506, 522], 32: [2874], 33: [1046]},
 10242: {1: [7963, 7957], 2: [7233, 6894, 7140, 7139], 3: [10203], 4: [8065], 5: [3788, 3816], 6: [1714, 1722, 1723], 7: [1729, 1733, 1726], 8: [7166], 9: [5273], 10: [730, 737], 11: [1707], 12: [9995, 9994], 13: [9992, 5094, 9985], 14: [1730], 15: [2633], 16: [2511, 2520, 2512], 17: [834, 835], 18: [2816], 19: [1704], 20: [3294], 21: [8405], 22: [1734], 23: [5534], 24: [8642, 8638], 25: [2220, 2177], 26: [1731, 1699, 1724], 27: [2151, 2381, 3845], 28: [830], 29: [8404, 8494], 30: [9990, 9989, 5073], 31: [1026, 1023, 1027], 32: [5279], 33: [1721]}}
## The rivers that river wonders are cut into, from above the wonder down to the sea or the next lake.
const COURSES = {
 1212: {1: [1011, 716, 722, 721], 7: [220, 221, 222, 232], 24: [1054, 1046, 1045, 1052], 25: [33, 34, 35], 30: [646, 1205, 640]},
 2562: {1: [2125, 2044, 2048, 1363, 1445], 7: [459, 456, 465, 464, 433], 24: [2212, 2204, 2203, 2199, 2243, 2240, 2239], 25: [586, 574, 24, 25, 54], 30: [2509, 2508, 1315]},
 5762: {1: [4648, 4647, 4646, 4659, 4672, 4684, 3258, 3257, 3256], 7: [939, 940, 941, 964, 987, 988, 965], 24: [4863, 4845, 4826, 4825, 4824, 4804, 4803, 4822, 4840], 25: [1236, 1235, 145], 30: [5706, 5716, 5725, 2896, 2880]},
 10242: {1: [8295, 7946, 7965, 7963, 7957, 8279, 8043, 5559, 5558, 5551], 7: [1712, 1711, 1728, 1729, 1733, 1726, 2126, 1902], 24: [8662, 8722, 8635, 8642, 8638, 8637, 8623, 8816, 8809, 8823, 8800, 8805], 25: [2220, 2177, 15], 30: [9991, 9990, 9989, 5073, 5105]}}
## Niagara falls out of one lake into the next. [lakes to fill, cells to keep dry, the lake above the falls]
const LAKES = {1212: [[283], [], 283], 2562: [[595], [15], 595], 5762: [[1258, 145], [], 1258], 10242: [[2218, 15], [], 2218]}
## A river that a wonder already carries is not cut a second time.
const HOSTED = {1: "Zambezi", 7: "Colorado", 24: "Paraná", 30: "Pearl River"}
## The home cell of every people, in the order of HOMELANDS: the nearest dry land to where they lived.
const HOMES = {
 1212: [389, 392, 414, 381, 488, 651, 275, 134, 361, 637, 318, 386, 312, 148, 1187, 660, 138, 708, 147, 43, 144, 383, 387, 1171, 299, 135, 138, 643, 875, 43, 1006, 387, 144, 149, 377, 377, 376, 377, 377, 1207, 811, 377, 389, 392, 392, 651, 148, 386, 401, 1054, 145, 20, 144, 384],
 2562: [749, 726, 844, 802, 979, 1294, 1133, 283, 817, 1361, 668, 781, 672, 199, 2553, 1282, 208, 1464, 232, 33, 219, 809, 726, 2558, 653, 255, 208, 1349, 1958, 15, 2037, 726, 227, 212, 820, 820, 819, 820, 820, 2503, 1749, 820, 749, 726, 726, 1294, 199, 775, 738, 2211, 226, 212, 219, 809],
 5762: [1735, 1763, 1879, 1717, 2177, 2956, 2648, 536, 1626, 2873, 1420, 1727, 1394, 1785, 5618, 2991, 591, 3185, 601, 1237, 593, 1708, 1753, 5562, 1333, 552, 582, 2904, 4478, 164, 4602, 1753, 585, 623, 1678, 1678, 1692, 1678, 1678, 5721, 3643, 1678, 1735, 1764, 1764, 2956, 617, 1700, 1797, 4879, 1761, 31, 593, 1722],
 10242: [2870, 2786, 3268, 3070, 3832, 4992, 4373, 1028, 3138, 5280, 2554, 2986, 2628, 2826, 10205, 4959, 833, 5630, 827, 2225, 779, 3099, 2815, 10212, 2530, 1034, 833, 5214, 7588, 66, 7917, 2815, 818, 750, 3171, 3171, 3173, 3160, 3161, 10012, 6733, 3161, 2861, 2911, 2911, 4992, 707, 2965, 2829, 8666, 804, 416, 788, 3104]}
## Wonders that stand on islands: Fuji, the Causeway, Dover, the baobabs and the bamboo grove.
const ISLANDERS = [9, 10, 17, 23, 32]
## Who chooses first: rivers and the wonders that suit only one place, then the rest.
const ORDER = [7, 1, 24, 25, 30, 3, 9, 26, 27, 28, 29, 31, 33, 2, 4, 5, 6, 8, 12, 13, 15, 16, 17, 10, 11, 14, 18, 19, 20, 21, 22, 23, 32]

static func has_map(n): return SITES.has(n)

static func home_cells(n, civs): return civs.map(func(c): return HOMES[n][int(c)]) if HOMES.has(n) else []

## What stands where, and what had to be left out and why: {"cells": {cell: wonder}, "lost": {wonder: why}}.
## `civs` are the peoples that start at home; leave it empty when they do not.
static func survey(n, wanted, civs):
 var cells = {}
 var lost = {}
 if not SITES.has(n): return {"cells": cells, "lost": lost}
 var homes = home_cells(n, civs)
 for k in ORDER:
  if k not in wanted and float(k) not in wanted: continue
  var ground = SITES[n][k]
  for id in ground:
   if id in homes:
    if not lost.has(k): lost[k] = []
    for j in civs.size(): if homes[j] == id and int(civs[j]) not in lost[k]: lost[k].append(int(civs[j]))
   elif cells.has(id): lost[k] = [-1 - cells[id]]
  if lost.has(k): continue
  for id in ground: cells[id] = k
 return {"cells": cells, "lost": lost}

## Ground that must be land or water before the coasts are drawn.
static func claim(w, e, lakes, lock):
 var n = w.tiles.size()
 for id in w.heritage.cells:
  var k = w.heritage.cells[id]
  var wet = k in w.MARINE_NATURALS or k == 10 and id != SITES[n][k][0]
  lakes.erase(id)
  lock[id] = not wet
  e[id] = -0.05 if wet else clampf(e[id], 0.06, 0.2)
 if 25 in w.heritage.cells.values():
  for id in LAKES[n][0]:
   lakes[id] = true
   lock[id] = false
   e[id] = minf(e[id], -0.03)
  for id in LAKES[n][1]:
   lakes.erase(id)
   lock[id] = true
   e[id] = maxf(e[id], 0.05)

## Lakes that Niagara needs. drain() must not fill them.
static func kept(w): return LAKES[w.tiles.size()][0] if not w.heritage.is_empty() and 25 in w.heritage.cells.values() else []
