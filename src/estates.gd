extends RefCounted
## The country a wonder stands in. A wonder owns its whole tile, so each has its own landform, water,
## paths, planting, village and animals here, and the terrain is shaped to seat it.
##
## Lengths are tile widths, x runs to the right of the front and +z out in front of it.
##  f  which way it faces: sun, sea, river, or hill (its back to the high ground)
##  c  the level court it stands on: half width, half depth, roundness 0..1
##  l  how high the court is lifted (or sunk) above the land, s how steeply its sides fall, o how even the land is made
##  p  the stone it stands in: see STONE
##  h  how far a crag's sides run out from the court, for seats that drop sheer from the walls
##  u  how far round it no tree or house stands, for works that show their sides
##  b  hills: x, z, radius, height, sharpness. A mound is 1, a peak 2 and up
##  m  high country: 0 for a mountain ridge or 1 for sheer cliffs, x, z to x, z, half width, height. These are
##     measured in the tile itself, not the wonder, and join the hills of the tiles around
##  w  water: x, z, half width, half depth, roundness, level below the court (or SEA), 1 when inside the court
##  r  paths: from x, z to x, z, width
##  g  lawns and beds: x, z, half width, half depth
##  t  woods: how many, which trees, ground plants, loose rock
##  v  a village: models, count, nearest and farthest from the middle, size
##  a  animals: kind, count, x, z, spread
##  e  single things: model, x, z, turn, size
##  i  stands in the shallows on ground of its own: width of the shore, of the tidal flats, half width of
##     the neck of land that joins it to the coast (0 for none), height above the sea
##  k  shelves cut in or built out from the heights: x, z, half width, half depth, floor below the court
##  z  ramps up a height: floor at the head below the court, width, parapet, then each ramp as [x, z, how far up 0..1]
##  y  how far the ground under the walls falls toward the two ends and toward the front
##  n  rows of things: model, from x, z to x, z, count, size
const SEA = 9.0
const ROOM = 0.84
## How far across each work is in the world, in metres, or how tall if it is a tower. One rule turns these
## into sizes on the map, for wonders in the country and in the city alike, so that they stand true to one another.
const REAL = {"Stonehenge": 130, "Pyramids": 900, "Hanging Gardens": 120, "Great Library": 110, "Colossus": 45, "Great Lighthouse": 130, "Parthenon": 140, "Colosseum": 189, "Moai": 60, "Chichen Itza": 160, "Potala Palace": 360, "Neuschwanstein": 1250, "Hagia Sophia": 110, "Angkor Wat": 500, "Forbidden City": 900, "Taj Mahal": 450, "Eiffel Tower": 330, "Statue of Liberty": 100, "Apollo Program": 200, "Göbekli Tepe": 150, "Oracle of Delphi": 180, "Temple of Solomon": 150, "Church of the Holy Sepulchre": 110, "Great Mosque of Djenné": 100, "Great Mosque of Samarra": 240, "Mahabodhi Temple": 100, "Varanasi ghats": 350, "Ise Grand Shrine": 160, "Harmandir Sahib": 150, "Fire Temple of Yazd": 70, "Temple of Heaven": 260, "Borobudur": 123, "Shwedagon Pagoda": 250, "Karnak": 500, "Newgrange": 85, "Lalibela": 40, "Teotihuacan": 900, "Uppsala temple": 110, "Mount Athos": 120, "Ellora Caves": 90, "Taputapuātea": 160, "Christ the Redeemer": 95, "Angkor Thom": 300, "Burj Khalifa": 828, "Pantheon": 90, "Abu Simbel": 640, "Terracotta Army": 230, "Prambanan": 220, "Bagan": 400, "Tikal": 300, "Sagrada Família": 172, "Mont-Saint-Michel": 600, "Notre-Dame": 130, "Saint Basil's Cathedral": 80, "Meenakshi Temple": 260, "Las Vegas Strip": 900, "Sydney Opera House": 185, "Temple of Artemis": 130, "Statue of Zeus": 120, "Mausoleum at Halicarnassus": 105, "Alhambra": 400, "Himeji Castle": 250, "Sigiriya": 1250, "Leaning Tower of Pisa": 150}

## The size at which a wonder's model is drawn. Great works are larger, but far less than they are in life.
## Causeways and quays make a work's box larger than the work itself.
const BULK = {"Mont-Saint-Michel": 1.35}
static func look(box: AABB) -> float:
 var tall = clampf(box.end.y, 0.0, 9.0)
 return sqrt(0.5 * (box.size.x + box.size.z) * tall * 0.8 + 0.6 * box.size.x * box.size.z)

static func fit(k, box: AABB):
 if not REAL.has(k): return 0.6
 # All of them fill about the same share of a tile to the eye, the greatest a third more than the least. A long or
 # a tall one is held back so that it stays inside its own country.
 var size = clampf(0.262 * pow(float(REAL[k]), 0.07), 0.34, 0.42) * float(BULK.get(k, 1.0)) / maxf(0.001, look(box))
 return minf(size, minf(0.56 * float(BULK.get(k, 1.0)) / maxf(box.size.x, box.size.z), 0.56 / maxf(0.001, box.end.y)))
const STONE = {"pale": 100, "sand": 101, "red": 102, "granite": 103, "basalt": 104, "brick": 105, "marble": 106, "turf": 107, "gneiss": 108}
const DRY = ["House_dry_0", "House_dry_1", "House_dry_2", "Hut_dry_0"]
const MUD = ["Hut_dry_0", "Hut_dry_1", "House_dry_0"]
const WOOD = ["House_wood_0", "House_wood_1", "House_wood_2"]
const HUTS = ["Hut_wood_0", "Hut_wood_1"]
const WET = ["House_wet_0", "House_wet_1", "House_wet_2", "Hut_wet_0"]
const REEDS = ["Hut_wet_0", "Hut_wet_1"]
const COLD = ["House_cold_0", "House_cold_1", "House_cold_2"]
const ROWS = ["Terrace_0", "Terrace_1", "Terrace_2", "Terrace_3"]
const CITY = ["Block_0", "Block_1", "Block_2", "Block_3", "Terrace_1"]
const HIGH = ["Tower_0", "Tower_1", "Tower_2", "Tower_3", "Arc_0", "Arc_1", "Block_1"]
const JUNGLE = ["Canopy", "Canopy", "Palm", "Canopy", "Teak"]
const FIRS = ["Fir", "Fir", "Sprig", "Fir", "Birchwood"]
const BROAD = ["Aspen", "Rowan", "Alder", "Birchwood", "Rowan"]
const PINES = ["Cedar", "Rowan", "Cedar"]

const DATA = {
"Stonehenge": {"c": [0.23, 0.24, 1.0], "s": 0.25, "o": 0.8, "p": "turf", "b": [[-0.33, -0.2, 0.06, 0.022, 1], [-0.22, -0.34, 0.05, 0.02, 1], [0.34, -0.22, 0.06, 0.024, 1], [0.3, 0.3, 0.05, 0.02, 1]],
 "r": [[0.0, 0.22, 0.12, 0.5, 0.035]], "t": [7, BROAD, "Meadow", "Granite"], "v": [HUTS, 5, 0.36, 0.44, 1.0], "a": [["Sheep", 14, -0.3, 0.2, 0.12], ["Sheep", 8, 0.34, 0.04, 0.09]]},
"Pyramids": {"c": [0.42, 0.44, 0.1], "s": 0.35, "o": 0.7, "p": "sand", "b": [[-0.42, -0.3, 0.14, 0.035, 1], [0.44, -0.22, 0.12, 0.03, 1]], "r": [[0.18, 0.4, 0.3, 0.52, 0.03]], "t": [5, ["Palm"], "Straw", "Redstone"],
 "v": [MUD, 12, 0.46, 0.53, 0.8], "a": [["Camel", 7, -0.32, 0.38, 0.09], ["Camel", 5, 0.4, 0.14, 0.06]], "w": [[0.56, 0.42, 0.09, 0.16, 1.0, 0.03]], "n": [["Dates", 0.44, 0.28, 0.44, 0.6, 6, 1.2]]},
"Hanging Gardens": {"f": "river", "c": [0.27, 0.28, 0.1], "l": 0.012, "s": 0.8, "o": 0.7, "p": "turf", "w": [[-0.36, 0.0, 0.035, 0.3, 0.3, 0.016], [0.36, 0.0, 0.035, 0.3, 0.3, 0.016], [0.0, 0.37, 0.33, 0.03, 0.3, 0.016]],
 "g": [[0.0, -0.36, 0.26, 0.05]], "r": [[0.0, 0.25, 0.0, 0.34, 0.04]], "t": [12, ["Palm", "Palm", "Willow"], "Rush", "Lichen"], "v": [DRY, 26, 0.38, 0.5, 0.95], "n": [["Dates", -0.4, 0.36, 0.4, 0.36, 9, 1.1], ["Dates", -0.3, -0.28, -0.3, 0.28, 7, 1.0], ["Dates", 0.3, -0.28, 0.3, 0.28, 7, 1.0]], "e": [["Rowboat", 0.12, 0.37, 1.5, 1.0]], "a": [["Camel", 5, 0.42, 0.3, 0.05]]},
"Great Library": {"f": "sea", "c": [0.27, 0.25, 0.1], "l": 0.015, "s": 0.8, "o": 0.7, "p": "marble", "g": [[-0.33, 0.0, 0.05, 0.2], [0.33, 0.0, 0.05, 0.2]], "r": [[0.0, 0.24, 0.0, 0.5, 0.05]], "t": [6, ["Palm", "Cedar"], "Meadow", "Lichen"],
 "v": [DRY, 30, 0.34, 0.5, 1.0], "n": [["Cypress tree", -0.33, -0.2, -0.33, 0.2, 6, 1.0], ["Cypress tree", 0.33, -0.2, 0.33, 0.2, 6, 1.0], ["Dates", -0.05, 0.28, -0.05, 0.42, 4, 0.9], ["Dates", 0.05, 0.28, 0.05, 0.42, 4, 0.9]], "e": [["Fountain", 0.0, 0.2, 0, 1.0]], "a": [["Horse", 3, 0.3, 0.32, 0.04]]},
"Colossus": {"f": "sea", "c": [0.15, 0.16, 0.2], "l": 0.012, "s": 1.6, "o": 0.6, "p": "pale", "r": [[0.0, -0.14, 0.0, -0.45, 0.05]], "t": [9, ["Cedar", "Palm"], "Heath", "Lichen"], "v": [DRY, 9, 0.24, 0.34, 1.0],
 "e": [["Jetty", -0.2, 0.18, 0, 1.4], ["Skiff", 0.2, 0.3, 0.6, 1.0], ["Rowboat", 0.12, 0.42, 2.0, 1.0], ["Rowboat", -0.24, 0.38, 1.0, 1.0]], "i": [0.16, 0.0, 0.05, 0.042]},
"Great Lighthouse": {"f": "sea", "c": [0.2, 0.24, 0.2], "l": 0.02, "s": 1.6, "o": 0.6, "p": "pale", "r": [[0.0, -0.2, 0.0, -0.48, 0.045]], "t": [8, ["Palm"], "Straw", "Lichen"], "v": [DRY, 9, 0.3, 0.4, 0.95],
 "e": [["Skiff", 0.26, 0.28, 0.8, 1.0], ["Skiff", -0.27, 0.36, 2.2, 1.0], ["Jetty", -0.23, 0.1, 0, 1.3]], "i": [0.17, 0.0, 0.045, 0.045]},
"Petra": {"t": [9, ["Thorn", "Cactus"], "Straw", "Redstone"], "a": [["Camel", 6, 0.02, 0.24, 0.07], ["Mouflon", 4, 0.25, 0.3, 0.08]]},
"Parthenon": {"c": [0.35, 0.26, 0.35], "h": 0.12, "l": 0.19, "s": 2.4, "o": 0.3, "p": "pale", "r": [[-0.2, 0.32, -0.1, 0.5, 0.035]], "t": [20, ["Cedar", "Rowan"], "Straw", "Granite"], "v": [DRY, 30, 0.42, 0.52, 0.95], "e": [["Amphitheater", 0.2, 0.42, 3.14, 1.3]],
 "n": [["Olive", -0.4, 0.3, -0.26, 0.44, 5, 1.0], ["Olive", 0.4, -0.2, 0.42, 0.2, 5, 1.0]], "a": [["Sheep", 5, -0.42, -0.1, 0.05]]},
"Colosseum": {"c": [0.4, 0.33, 0.8], "s": 0.5, "o": 0.9, "p": "pale", "r": [[0.0, 0.32, 0.0, 0.52, 0.06], [-0.38, 0.0, -0.52, 0.0, 0.05], [0.38, 0.0, 0.52, 0.0, 0.05]], "t": [6, ["Cedar"], "Meadow", "Lichen"], "v": [DRY, 44, 0.4, 0.54, 0.95],
 "n": [["Cypress tree", -0.05, 0.36, -0.05, 0.5, 4, 1.0], ["Cypress tree", 0.05, 0.36, 0.05, 0.5, 4, 1.0]], "e": [["Statue", 0.0, 0.33, 0, 1.0], ["Fountain", -0.3, 0.3, 0, 1.0]]},
"Machu Picchu": {"a": [["Llama", 7, 0.0, 0.16, 0.1]], "t": [0, ["Canopy"], "Fern", "Granite"]},
"Great Wall": {"t": [26, ["Cedar", "Rowan", "Fir"], "Heath", "Granite"], "a": [["Horse", 5, 0.2, 0.3, 0.07]]},
"Chichen Itza": {"c": [0.35, 0.3, 0.2], "s": 0.5, "o": 0.9, "p": "turf", "w": [[-0.36, -0.28, 0.06, 0.06, 1.0, 0.05]], "r": [[-0.2, -0.2, -0.33, -0.24, 0.035], [0.0, 0.28, 0.0, 0.46, 0.04]], "t": [120, JUNGLE, "Fern", "Lichen"], "v": [REEDS, 9, 0.37, 0.47, 1.0], "a": [["Deer", 4, 0.3, 0.34, 0.07]]},
"Potala Palace": {"m": [[0, -0.52, -0.02, -0.1, -0.33, 0.21, 0.33], [0, -0.1, -0.33, 0.52, -0.06, 0.23, 0.42]], "f": "hill", "c": [0.3, 0.1, 0.5], "h": 0.26, "l": 0.24, "s": 1.3, "o": 0.4, "y": [0.05, 0.015], "p": "granite", "r": [[0.0, 0.42, 0.0, 0.62, 0.05]],
 "z": [0.05, 0.036, "White parapet", [[0.0, 0.42, 0.0], [-0.25, 0.33, 0.36], [-0.06, 0.235, 0.68], [-0.17, 0.15, 0.96]], [[0.0, 0.42, 0.0], [0.25, 0.33, 0.36], [0.06, 0.235, 0.68], [0.17, 0.15, 0.96]]], "t": [14, ["Fir", "Willow", "Sprig"], "Heath", "Granite"],
 "v": [COLD, 28, 0.32, 0.5, 0.95], "n": [["Prayer flags", -0.2, 0.3, 0.2, 0.3, 4, 1.4]], "a": [["Bison", 6, -0.32, 0.36, 0.07]], "e": [["Stupa", -0.1, 0.4, 0, 1.2]]},
"Neuschwanstein": {"m": [[0, -0.44, -0.24, -0.08, -0.36, 0.17, 0.34], [0, -0.08, -0.36, 0.44, -0.26, 0.19, 0.4], [0, 0.4, -0.26, 0.42, 0.1, 0.11, 0.22]], "f": "hill", "c": [0.225, 0.075, 0.6], "h": 0.085, "l": 0.17, "s": 1.9, "o": 0.3, "p": "granite", "w": [[-0.3, 0.33, 0.13, 0.09, 1.0, 0.17]], "r": [[0.2, 0.14, 0.32, 0.3, 0.028], [0.32, 0.3, 0.2, 0.48, 0.028]],
 "t": [165, FIRS, "Fern", "Granite"], "v": [WOOD, 13, 0.36, 0.48, 1.0], "a": [["Deer", 6, 0.1, 0.36, 0.09]], "e": [["Rowboat", -0.3, 0.33, 0.5, 1.0], ["Church", 0.26, 0.4, 3.0, 1.2]]},
"Hagia Sophia": {"f": "sea", "c": [0.24, 0.28, 0.2], "l": 0.03, "s": 0.8, "o": 0.6, "p": "pale", "g": [[0.0, 0.34, 0.12, 0.05]], "r": [[0.0, 0.28, 0.0, 0.52, 0.045]], "t": [8, ["Cedar", "Rowan"], "Meadow", "Lichen"], "v": [DRY, 56, 0.28, 0.53, 1.0],
 "n": [["Cypress tree", -0.25, -0.2, -0.25, 0.24, 6, 1.0], ["Cypress tree", 0.25, -0.2, 0.25, 0.24, 6, 1.0]], "e": [["Fountain", 0.0, 0.34, 0, 1.2]]},
"Angkor Wat": {"c": [0.33, 0.42, 0.08], "l": 0.01, "s": 1.6, "o": 0.95, "p": "turf", "w": [[0.0, 0.0, 0.4, 0.485, 0.08, 0.02], [-0.12, 0.31, 0.04, 0.03, 0.3, 0.008, 1], [0.12, 0.31, 0.04, 0.03, 0.3, 0.008, 1]], "t": [105, JUNGLE, "Fern", "Lichen"], "v": [REEDS, 7, 0.46, 0.52, 1.0],
 "n": [["Dates", -0.29, 0.1, -0.29, 0.38, 5, 0.9], ["Dates", 0.29, 0.1, 0.29, 0.38, 5, 0.9]], "e": [["Lotus", -0.12, 0.31, 0, 1.0], ["Lotus", 0.12, 0.31, 1, 1.0], ["Rowboat", -0.37, 0.1, 0, 1.0]], "a": [["Elephant", 3, 0.0, 0.36, 0.05]]},
"Forbidden City": {"c": [0.35, 0.43, 0.03], "l": 0.008, "s": 1.6, "o": 0.95, "p": "brick", "b": [[-0.5, -0.48, 0.2, 0.12, 1], [0.0, -0.53, 0.09, 0.07, 1]], "w": [[0.0, 0.0, 0.4, 0.475, 0.04, 0.018]], "t": [10, ["Cedar", "Willow"], "Meadow", "Lichen"], "v": [WOOD, 46, 0.46, 0.56, 0.85],
 "n": [["Shade tree", -0.43, -0.4, -0.43, 0.4, 9, 0.9], ["Shade tree", 0.43, -0.4, 0.43, 0.4, 9, 0.9]], "a": [["Horse", 5, 0.3, 0.56, 0.05]]},
"Taj Mahal": {"f": "river", "c": [0.265, 0.385, 0.05], "l": 0.015, "s": 1.0, "o": 0.85, "p": "red", "g": [[-0.32, 0.0, 0.05, 0.36], [0.32, 0.0, 0.05, 0.36]], "t": [14, ["Rowan", "Palm", "Sal"], "Meadow", "Lichen"], "v": [DRY, 18, 0.42, 0.53, 0.9],
 "n": [["Cypress tree", -0.29, -0.3, -0.29, 0.34, 9, 1.0], ["Cypress tree", 0.29, -0.3, 0.29, 0.34, 9, 1.0]], "a": [["Elephant", 2, 0.4, 0.3, 0.04]]},
"Eiffel Tower": {"c": [0.28, 0.28, 0.15], "s": 0.5, "o": 0.95, "p": "turf", "g": [[-0.09, 0.4, 0.055, 0.12], [0.09, 0.4, 0.055, 0.12], [-0.09, -0.38, 0.055, 0.1], [0.09, -0.38, 0.055, 0.1]], "w": [[0.0, 0.36, 0.022, 0.035, 0.2, 0.004]], "r": [[0.0, -0.5, 0.0, 0.54, 0.05]], "t": [5, BROAD, "Meadow", "Lichen"],
 "v": [ROWS, 52, 0.33, 0.55, 1.0], "n": [["Shade tree", -0.12, 0.34, -0.12, 0.66, 7, 1.2], ["Shade tree", 0.12, 0.34, 0.12, 0.66, 7, 1.2], ["Shade tree", -0.17, 0.28, -0.17, 0.53, 7, 1.0], ["Shade tree", 0.17, 0.28, 0.17, 0.53, 7, 1.0], ["Shade tree", -0.17, -0.48, -0.17, -0.29, 5, 1.0], ["Shade tree", 0.17, -0.48, 0.17, -0.29, 5, 1.0]], "a": [["Horse", 3, 0.36, 0.3, 0.05]]},
"Statue of Liberty": {"f": "sea", "c": [0.255, 0.25, 0.7], "l": 0.012, "s": 1.6, "o": 0.7, "p": "turf", "r": [[0.0, -0.22, 0.0, -0.3, 0.04]], "t": [4, BROAD, "Meadow", "Granite"], "n": [["Shade tree", -0.33, 0.2, -0.33, -0.2, 6, 1.2], ["Shade tree", 0.33, 0.2, 0.33, -0.2, 6, 1.2]], "e": [["Jetty", 0.0, -0.44, 3.14, 1.4], ["Skiff", 0.14, -0.56, 1.5, 1.2]], "i": [0.2, 0.0, 0.0, 0.05]},
"Hoover Dam": {"t": [6, ["Cactus", "Thorn"], "Straw", "Redstone"], "a": [["Mouflon", 5, 0.32, -0.1, 0.08]], "n": [["Pylon", 0.24, 0.2, 0.4, 0.42, 3, 1.0]]},
"Apollo Program": {"f": "sea", "c": [0.35, 0.3, 0.1], "l": 0.008, "s": 0.8, "o": 0.9, "p": "pale", "w": [[-0.4, 0.28, 0.09, 0.12, 0.9, 0.016], [0.42, -0.24, 0.07, 0.13, 0.9, 0.016]], "r": [[0.0, -0.28, 0.0, -0.52, 0.05]], "t": [20, ["Palm", "Palm", "Alder"], "Rush", "Lichen"], "a": [["Crocodile", 3, -0.28, 0.4, 0.05]], "e": [["Laboratory", -0.2, -0.4, 0, 1.4], ["Tank", 0.2, -0.38, 0, 1.0], ["Tank", 0.25, -0.38, 0, 1.0]]},
"Göbekli Tepe": {"c": [0.37, 0.36, 0.8], "l": 0.07, "s": 0.5, "o": 0.4, "p": "sand", "t": [4, ["Thorn"], "Straw", "Redstone"], "v": [["Ger", "Hut_dry_1"], 7, 0.41, 0.48, 0.8], "a": [["Gazelle", 9, 0.3, 0.36, 0.08], ["Mouflon", 5, -0.38, 0.28, 0.06]], "b": [[-0.5, -0.32, 0.2, 0.1, 1], [0.46, -0.4, 0.18, 0.08, 1]]},
"Oracle of Delphi": {"m": [[1, -0.38, -0.24, -0.05, -0.31, 0.07, 0.24], [1, 0.05, -0.32, 0.38, -0.22, 0.07, 0.28], [0, -0.44, -0.4, 0.44, -0.4, 0.22, 0.4]], "f": "hill", "c": [0.36, 0.35, 0.3], "l": 0.07, "s": 1.5, "o": 0.4, "p": "pale", "r": [[0.1, 0.34, 0.0, 0.52, 0.03]], "t": [44, ["Cedar", "Cedar", "Rowan"], "Heath", "Granite"], "v": [DRY, 9, 0.42, 0.5, 0.9],
 "n": [["Cypress tree", -0.38, -0.2, -0.38, 0.25, 6, 1.1], ["Cypress tree", 0.38, -0.2, 0.38, 0.25, 6, 1.1]], "a": [["Mouflon", 5, 0.3, 0.42, 0.05]]},
"Temple of Solomon": {"c": [0.385, 0.3, 0.05], "l": 0.1, "s": 1.6, "o": 0.6, "p": "pale", "r": [[0.0, 0.3, 0.0, 0.53, 0.04]], "t": [8, ["Cedar", "Rowan"], "Straw", "Lichen"], "v": [DRY, 46, 0.4, 0.55, 0.95], "n": [["Olive", 0.5, 0.1, 0.62, -0.3, 9, 1.3], ["Olive", -0.42, 0.34, -0.1, 0.44, 7, 1.0], ["Olive", 0.12, 0.42, 0.42, 0.34, 6, 1.0]], "a": [["Sheep", 6, 0.3, 0.47, 0.04]], "b": [[0.54, -0.12, 0.22, 0.17, 1], [-0.3, -0.52, 0.2, 0.1, 1]]},
"Church of the Holy Sepulchre": {"c": [0.335, 0.265, 0.1], "l": 0.015, "s": 0.8, "o": 0.7, "p": "pale", "r": [[0.0, 0.26, 0.0, 0.52, 0.035], [-0.32, 0.0, -0.52, 0.05, 0.03]], "t": [4, ["Cedar"], "Straw", "Lichen"], "v": [DRY, 85, 0.33, 0.55, 0.95], "n": [["Olive", 0.36, -0.2, 0.36, 0.2, 4, 0.9]], "e": [["Stall_0", -0.08, 0.32, 0, 1.0], ["Stall_1", 0.08, 0.34, 0, 1.0], ["Well", 0.24, 0.32, 0, 1.0]]},
"Great Mosque of Djenné": {"c": [0.33, 0.35, 0.05], "l": 0.012, "s": 0.8, "o": 0.9, "p": "brick", "w": [[0.4, 0.34, 0.09, 0.05, 1.0, 0.025]], "r": [[0.0, 0.34, 0.0, 0.52, 0.05]], "t": [7, ["Thorn", "Palm"], "Straw", "Redstone"], "v": [MUD, 60, 0.37, 0.55, 1.0],
 "e": [["Stall_0", -0.14, 0.4, 0.2, 1.0], ["Stall_1", -0.06, 0.42, -0.2, 1.0], ["Stall_2", 0.08, 0.4, 0.1, 1.0], ["Stall_0", 0.15, 0.42, 0.4, 1.0], ["Stall_1", 0.22, 0.4, 0, 1.0], ["Cart", -0.2, 0.43, 1.0, 1.0]], "a": [["Cow", 7, 0.34, 0.45, 0.06]]},
"Great Mosque of Samarra": {"c": [0.27, 0.44, 0.05], "s": 0.5, "o": 0.95, "p": "brick", "r": [[-0.24, 0.0, -0.52, 0.0, 0.04]], "t": [5, ["Palm"], "Straw", "Redstone"], "v": [DRY, 40, 0.42, 0.55, 0.95], "n": [["Dates", -0.42, -0.2, -0.42, 0.4, 8, 1.1], ["Dates", 0.33, -0.3, 0.33, 0.35, 8, 1.0]], "a": [["Camel", 8, -0.38, 0.24, 0.07]]},
"Mahabodhi Temple": {"c": [0.33, 0.27, 0.1], "s": 0.6, "o": 0.9, "p": "turf", "w": [[0.38, 0.08, 0.05, 0.09, 0.15, 0.012]], "g": [[-0.38, 0.0, 0.05, 0.22], [0.0, 0.36, 0.26, 0.05]], "r": [[0.0, 0.26, 0.0, 0.5, 0.04]], "t": [34, ["Sal", "Teak", "Palm"], "Meadow", "Lichen"], "v": [WET, 12, 0.44, 0.53, 0.95],
 "n": [["Prayer flags", -0.2, 0.31, 0.2, 0.31, 4, 1.2]], "e": [["Lotus", 0.38, 0.08, 0, 1.0], ["Stupa", -0.38, 0.1, 0, 0.9]], "a": [["Elephant", 2, -0.3, 0.42, 0.04]]},
"Varanasi ghats": {"f": "river", "q": [0.06, 0.03], "c": [0.46, 0.17, 0.05], "l": 0.045, "s": 1.2, "o": 0.7, "p": "pale", "t": [5, ["Sal", "Palm"], "Meadow", "Lichen"], "v": [DRY + DRY, 60, 0.2, 0.52, 1.0], "e": [["Rowboat", -0.3, 0.26, 1.2, 1.0], ["Rowboat", -0.1, 0.3, 1.7, 1.0], ["Rowboat", 0.12, 0.26, 1.4, 1.0], ["Rowboat", 0.3, 0.33, 1.9, 1.0], ["Mandir", -0.2, -0.25, 0, 1.2]], "a": [["Cow", 4, -0.3, -0.3, 0.06]]},
"Ise Grand Shrine": {"c": [0.42, 0.325, 0.1], "s": 0.5, "o": 0.85, "p": "turf", "r": [[0.0, 0.3, 0.0, 0.54, 0.035]], "t": [150, ["Cedar", "Cedar", "Fir", "Cedar", "Rowan"], "Fern", "Lichen"], "e": [["Bridge", 0.0, 0.42, 0, 0.9]], "a": [["Deer", 7, -0.3, 0.48, 0.05]], "b": [[-0.48, -0.4, 0.28, 0.2, 1], [0.3, -0.52, 0.3, 0.24, 1]]},
"Harmandir Sahib": {"c": [0.435, 0.435, 0.03], "l": 0.01, "s": 0.8, "o": 0.95, "p": "marble", "w": [[0.0, 0.0, 0.352, 0.352, 0.02, 0.012, 1]], "t": [4, ["Rowan", "Sal"], "Meadow", "Lichen"], "v": [DRY + MUD, 60, 0.47, 0.57, 0.9], "e": [["Rowboat", 0.24, 0.24, 1.0, 0.8]], "a": [["Cow", 4, 0.5, 0.36, 0.05]]},
"Fire Temple of Yazd": {"c": [0.325, 0.335, 0.05], "l": 0.01, "s": 0.6, "o": 0.9, "p": "brick", "r": [[0.0, 0.33, 0.0, 0.54, 0.04]], "t": [3, ["Thorn"], "Straw", "Redstone"], "v": [DRY, 60, 0.37, 0.55, 1.0], "n": [["Cypress tree", -0.06, 0.36, -0.06, 0.5, 4, 1.0], ["Cypress tree", 0.06, 0.36, 0.06, 0.5, 4, 1.0]], "a": [["Camel", 5, 0.36, 0.38, 0.05]]},
"Temple of Heaven": {"c": [0.395, 0.395, 1.0], "s": 0.5, "o": 0.95, "p": "marble", "g": [[-0.36, 0.36, 0.09, 0.09], [0.36, 0.36, 0.09, 0.09], [-0.36, -0.36, 0.09, 0.09], [0.36, -0.36, 0.09, 0.09]], "r": [[0.0, 0.38, 0.0, 0.55, 0.06]], "t": [38, ["Cedar", "Cedar", "Rowan"], "Meadow", "Lichen"], "v": [WOOD, 16, 0.47, 0.56, 0.85],
 "n": [["Cypress tree", -0.07, 0.42, -0.07, 0.54, 4, 1.0], ["Cypress tree", 0.07, 0.42, 0.07, 0.54, 4, 1.0]], "a": [["Deer", 6, -0.5, 0.2, 0.07]]},
"Borobudur": {"c": [0.34, 0.36, 0.1], "l": 0.035, "s": 0.5, "o": 0.7, "p": "turf", "b": [[-0.38, -0.42, 0.2, 0.34, 3], [0.36, -0.46, 0.17, 0.26, 3]], "r": [[0.0, 0.35, 0.0, 0.54, 0.04]], "t": [95, JUNGLE, "Fern", "Lichen"], "v": [WET, 10, 0.42, 0.52, 0.95], "a": [["Elephant", 3, 0.28, 0.4, 0.05]]},
"Shwedagon Pagoda": {"c": [0.41, 0.41, 0.4], "l": 0.1, "s": 0.8, "o": 0.6, "p": "turf", "w": [[0.4, 0.42, 0.1, 0.07, 1.0, 0.075]], "r": [[0.0, 0.4, 0.0, 0.55, 0.05]], "t": [24, ["Palm", "Teak", "Palm"], "Fern", "Lichen"], "v": [WET, 30, 0.46, 0.56, 0.95], "n": [["Dates", -0.38, 0.0, -0.3, 0.32, 4, 1.0], ["Dates", 0.38, 0.0, 0.3, 0.32, 4, 1.0]], "a": [["Elephant", 2, -0.38, 0.5, 0.05]]},
"Karnak": {"m": [[1, -0.44, -0.24, -0.2, -0.38, 0.07, 0.14]], "f": "river", "c": [0.24, 0.445, 0.05], "s": 0.5, "o": 0.9, "p": "sand", "w": [[0.33, -0.1, 0.065, 0.1, 0.05, 0.02]], "r": [[0.0, 0.43, 0.0, 0.56, 0.05]], "t": [9, ["Palm"], "Rush", "Redstone"], "v": [MUD, 32, 0.4, 0.54, 0.95], "n": [["Dates", -0.3, -0.35, -0.3, 0.4, 9, 1.0], ["Dates", 0.27, 0.05, 0.27, 0.4, 5, 1.0]], "a": [["Cow", 5, -0.4, 0.2, 0.05]], "b": [[-0.54, -0.34, 0.26, 0.2, 2]]},
"Newgrange": {"c": [0.4, 0.41, 0.9], "l": 0.07, "s": 0.4, "o": 0.6, "p": "turf", "b": [[-0.42, 0.34, 0.07, 0.03, 1], [0.43, 0.3, 0.06, 0.026, 1]], "t": [16, ["Alder", "Rowan", "Aspen"], "Meadow", "Granite"], "v": [HUTS, 6, 0.45, 0.52, 0.95], "a": [["Sheep", 14, 0.32, 0.4, 0.07], ["Cow", 5, -0.4, -0.3, 0.06]]},
"Lalibela": {"m": [[0, -0.44, -0.3, 0.0, -0.4, 0.18, 0.2], [0, 0.0, -0.4, 0.44, -0.3, 0.2, 0.26]], "c": [0.165, 0.165, 0.1], "l": -0.125, "s": 7.0, "o": 0.7, "p": "red", "r": [[0.2, 0.2, 0.36, 0.42, 0.03]], "t": [26, ["Thorn", "Cedar", "Thorn"], "Straw", "Redstone"], "v": [["Hut_dry_1", "Hut_wood_0"], 26, 0.3, 0.5, 1.0], "n": [["Olive", -0.3, -0.24, -0.3, 0.24, 5, 1.0]], "a": [["Mouflon", 6, 0.36, 0.0, 0.07], ["Cow", 4, 0.0, 0.42, 0.06]], "b": [[-0.46, -0.4, 0.26, 0.24, 2], [0.46, -0.44, 0.26, 0.3, 2]]},
"Teotihuacan": {"m": [[0, -0.3, -0.4, 0.3, -0.4, 0.2, 0.24]], "f": "hill", "c": [0.31, 0.435, 0.05], "s": 0.4, "o": 0.95, "p": "pale", "t": [16, ["Cactus", "Cactus", "Thorn"], "Straw", "Redstone"], "v": [DRY, 46, 0.4, 0.55, 0.9], "a": [["Deer", 5, -0.45, 0.2, 0.06]]},
"Uppsala temple": {"c": [0.32, 0.18, 0.4], "l": 0.012, "s": 0.4, "o": 0.6, "p": "turf", "b": [[-0.28, -0.28, 0.1, 0.055, 1], [-0.08, -0.33, 0.1, 0.06, 1], [0.13, -0.3, 0.1, 0.055, 1]], "r": [[0.0, 0.17, 0.04, 0.5, 0.03]], "t": [95, ["Fir", "Birchwood", "Sprig", "Fir"], "Heath", "Granite"], "v": [WOOD, 14, 0.3, 0.46, 1.0], "a": [["Wild horses", 7, 0.26, 0.32, 0.08]]},
"Mount Athos": {"m": [[0, -0.1, -0.36, 0.4, -0.24, 0.17, 0.26]], "f": "sea", "c": [0.285, 0.205, 0.3], "h": 0.13, "l": 0.1, "s": 2.4, "o": 0.3, "p": "granite", "b": [[-0.1, -0.46, 0.3, 0.46, 2]], "w": [[0.0, 0.44, 0.5, 0.16, 0.4, SEA]], "t": [90, ["Cedar", "Rowan", "Cedar", "Aspen"], "Heath", "Granite"], "n": [["Cypress tree", -0.26, 0.17, 0.26, 0.17, 7, 0.9]], "e": [["Jetty", 0.2, 0.3, 0, 1.3], ["Rowboat", 0.1, 0.38, 1.0, 1.0]], "a": [["Mouflon", 4, 0.36, 0.0, 0.05]]},
"Ellora Caves": {"m": [[1, -0.42, -0.08, -0.22, -0.13, 0.08, 0.17], [1, 0.22, -0.13, 0.42, -0.08, 0.08, 0.17], [1, -0.26, -0.32, 0.26, -0.32, 0.11, 0.22]], "f": "hill", "c": [0.235, 0.3, 0.05], "l": 0.0, "s": 6.0, "o": 0.5, "p": "basalt", "r": [[0.0, 0.3, 0.0, 0.54, 0.05]], "t": [44, ["Teak", "Thorn", "Sal"], "Straw", "Shale"], "v": [WET, 6, 0.42, 0.5, 0.9], "a": [["Elephant", 3, 0.1, 0.4, 0.06]]},
"Taputapuātea": {"m": [[0, -0.4, -0.3, -0.04, -0.4, 0.17, 0.34], [0, -0.04, -0.4, 0.4, -0.3, 0.17, 0.28]], "f": "sea", "c": [0.37, 0.255, 0.1], "l": 0.01, "s": 0.6, "o": 0.8, "p": "turf", "w": [[0.0, 0.42, 0.5, 0.14, 0.4, SEA]], "t": [75, ["Palm", "Palm", "Canopy"], "Fern", "Shale"], "v": [REEDS, 9, 0.38, 0.5, 1.0], "e": [["Rowboat", -0.2, 0.34, 0.2, 1.3], ["Rowboat", 0.0, 0.38, 0.4, 1.3], ["Rowboat", 0.2, 0.35, 0.1, 1.3]], "a": [["Boar", 5, -0.4, -0.05, 0.05]]},
"Christ the Redeemer": {"f": "sea", "c": [0.085, 0.1, 1.0], "h": 0.24, "l": 0.5, "s": 1.75, "o": 0.3, "p": "turf", "m": [[0, -0.06, -0.02, -0.38, -0.2, 0.17, 0.3], [0, 0.05, -0.04, 0.36, -0.24, 0.16, 0.26]], "b": [[0.4, 0.2, 0.12, 0.26, 1]], "w": [[0.05, 0.5, 0.45, 0.11, 0.6, SEA]], "t": [160, JUNGLE, "Fern", "Granite"], "v": [CITY, 22, 0.42, 0.56, 0.85], "a": [["Deer", 4, 0.34, 0.3, 0.06]]},
"Angkor Thom": {"c": [0.375, 0.36, 0.05], "l": 0.01, "s": 1.6, "o": 0.95, "p": "turf", "w": [[0.0, 0.0, 0.44, 0.425, 0.06, 0.02]], "t": [120, JUNGLE, "Fern", "Lichen"], "v": [REEDS, 6, 0.48, 0.54, 1.0], "a": [["Elephant", 4, 0.0, 0.5, 0.05]], "b": [[0.48, -0.46, 0.2, 0.18, 1]]},
"Burj Khalifa": {"c": [0.3, 0.29, 0.6], "l": 0.006, "s": 0.8, "o": 0.95, "p": "marble", "w": [[0.0, 0.4, 0.3, 0.08, 0.7, 0.014]], "r": [[-0.5, -0.36, 0.5, -0.36, 0.05], [0.39, -0.5, 0.39, 0.52, 0.045]], "t": [3, ["Palm"], "Straw", "Redstone"], "v": [HIGH, 34, 0.42, 0.55, 1.0], "n": [["Dates", -0.26, 0.31, 0.26, 0.31, 10, 0.9], ["Dates", -0.28, 0.5, 0.28, 0.5, 9, 0.9]], "e": [["Fountain", -0.1, 0.4, 0, 1.6], ["Fountain", 0.1, 0.4, 0, 1.6]], "b": [[0.52, 0.36, 0.2, 0.05, 1], [-0.5, 0.42, 0.18, 0.045, 1]]},
"Pantheon": {"c": [0.43, 0.4, 0.05], "s": 0.5, "o": 0.95, "p": "pale", "r": [[0.0, 0.38, 0.0, 0.55, 0.05]], "t": [3, ["Cedar"], "Meadow", "Lichen"], "v": [DRY + DRY, 70, 0.43, 0.57, 0.95], "n": [["Cypress tree", -0.39, 0.2, -0.39, 0.38, 4, 0.9], ["Cypress tree", 0.39, 0.2, 0.39, 0.38, 4, 0.9]]},
"Abu Simbel": {"m": [[1, -0.42, -0.08, -0.24, -0.13, 0.08, 0.16], [1, 0.24, -0.13, 0.42, -0.08, 0.08, 0.15], [1, -0.24, -0.25, 0.24, -0.25, 0.11, 0.22]], "f": "river", "c": [0.44, 0.26, 0.1], "l": 0.01, "s": 1.4, "o": 0.6, "p": "red", "t": [6, ["Palm", "Thorn"], "Straw", "Redstone"], "v": [MUD, 6, 0.44, 0.5, 0.9], "e": [["Skiff", -0.2, 0.36, 1.2, 1.1], ["Rowboat", 0.18, 0.34, 1.7, 1.0]], "a": [["Camel", 5, 0.36, 0.18, 0.04]]},
"Terracotta Army": {"m": [[0, -0.44, -0.36, 0.44, -0.4, 0.17, 0.2]], "f": "hill", "c": [0.325, 0.325, 0.05], "l": 0.0, "s": 0.6, "o": 0.9, "p": "turf", "b": [[0.02, -0.4, 0.17, 0.12, 1]], "w": [], "g": [[-0.41, 0.0, 0.06, 0.28], [0.41, 0.0, 0.06, 0.28]], "r": [[0.0, 0.32, 0.0, 0.55, 0.045]], "t": [26, ["Rowan", "Cedar", "Cherry"], "Meadow", "Lichen"], "v": [WOOD, 14, 0.44, 0.54, 0.9], "a": [["Horse", 6, 0.26, 0.42, 0.06]]},
"Prambanan": {"c": [0.415, 0.42, 0.05], "s": 0.5, "o": 0.9, "p": "turf", "m": [[0, -0.34, -0.38, 0.0, -0.42, 0.2, 0.3], [0, 0.1, -0.42, 0.4, -0.38, 0.15, 0.16]], "r": [[0.0, 0.41, 0.0, 0.56, 0.05]], "t": [60, ["Palm", "Canopy", "Teak"], "Fern", "Lichen"], "v": [WET, 12, 0.47, 0.55, 0.9], "a": [["Cow", 5, 0.3, 0.52, 0.06]]},
"Bagan": {"c": [0.46, 0.43, 0.7], "s": 0.4, "o": 0.95, "p": "turf", "r": [[0.0, 0.41, 0.1, 0.56, 0.03]], "t": [30, ["Thorn", "Palm", "Sal"], "Straw", "Redstone"], "v": [REEDS, 9, 0.48, 0.55, 0.9], "a": [["Cow", 6, -0.3, 0.47, 0.04]], "m": [[0, 0.1, -0.42, 0.42, -0.34, 0.15, 0.13]]},
"Tikal": {"c": [0.385, 0.36, 0.3], "l": 0.01, "s": 0.4, "o": 0.8, "p": "turf", "t": [170, JUNGLE, "Fern", "Lichen"], "v": [REEDS, 5, 0.44, 0.5, 1.0], "a": [["Deer", 4, 0.0, 0.44, 0.05]], "b": [[-0.48, -0.42, 0.25, 0.17, 1], [0.48, -0.38, 0.24, 0.15, 1]], "w": [[0.5, 0.32, 0.1, 0.07, 1.0, 0.04]]},
"Sagrada Família": {"c": [0.23, 0.385, 0.05], "s": 0.5, "o": 0.95, "p": "pale", "w": [[-0.36, 0.0, 0.06, 0.09, 0.8, 0.01]], "g": [[-0.36, 0.0, 0.11, 0.2], [0.35, 0.0, 0.1, 0.2]], "r": [[-0.24, -0.52, -0.24, 0.54, 0.035], [0.24, -0.52, 0.24, 0.54, 0.035], [-0.5, 0.41, 0.5, 0.41, 0.035]], "t": [6, BROAD, "Meadow", "Lichen"], "v": [ROWS + CITY, 44, 0.42, 0.56, 1.05],
 "n": [["Shade tree", -0.27, -0.2, -0.27, 0.22, 5, 0.9], ["Shade tree", 0.27, -0.2, 0.27, 0.22, 5, 0.9], ["Shade tree", 0.42, -0.2, 0.42, 0.2, 5, 0.9]]},
"Mont-Saint-Michel": {"f": "sea", "c": [0.36, 0.3, 1.0], "l": 0.0, "s": 0.7, "o": 0.9, "p": "granite", "t": [3, BROAD, "Rush", "Granite"], "a": [["Sheep", 9, 0.0, -0.5, 0.05]], "e": [["Skiff", 0.4, 0.14, 1.0, 1.0], ["Rowboat", -0.4, 0.1, 0.4, 1.0]], "i": [0.05, 0.34, 0.024, 0.026]},
"Notre-Dame": {"f": "river", "c": [0.22, 0.44, 0.7], "l": 0.012, "s": 1.6, "o": 0.95, "p": "pale", "w": [[0.0, 0.0, 0.3, 0.52, 0.8, 0.02]], "r": [[-0.42, 0.25, 0.42, 0.25, 0.03]], "t": [3, BROAD, "Meadow", "Lichen"], "v": [ROWS, 54, 0.34, 0.56, 1.0], "n": [["Shade tree", -0.33, -0.4, -0.33, 0.4, 9, 0.9], ["Shade tree", 0.33, -0.4, 0.33, 0.4, 9, 0.9]],
 "e": [["Bridge", -0.26, 0.25, 1.57, 1.1], ["Bridge", 0.26, 0.25, 1.57, 1.1], ["Rowboat", 0.26, 0.05, 0.2, 1.1], ["Rowboat", -0.26, -0.12, 0.1, 1.1]]},
"Saint Basil's Cathedral": {"c": [0.33, 0.4, 0.05], "s": 0.5, "o": 0.95, "p": "granite", "r": [[0.0, 0.38, 0.0, 0.55, 0.08]], "t": [8, ["Birchwood", "Fir"], "Meadow", "Granite"], "v": [COLD + WOOD, 46, 0.4, 0.56, 1.0], "n": [["City wall", -0.38, -0.4, -0.38, 0.42, 9, 1.4]], "e": [["City tower", -0.38, -0.44, 0, 1.6], ["City tower", -0.38, 0.45, 0, 1.6], ["Statue", 0.16, 0.34, 0, 1.0]]},
"Meenakshi Temple": {"c": [0.415, 0.41, 0.03], "s": 0.5, "o": 0.95, "p": "red", "r": [[0.0, 0.4, 0.0, 0.56, 0.05]], "t": [8, ["Palm", "Sal"], "Fern", "Lichen"], "v": [WET + DRY, 74, 0.46, 0.57, 0.95], "e": [["Stall_0", -0.06, 0.45, 0, 1.0], ["Stall_2", 0.07, 0.46, 0, 1.0]], "a": [["Elephant", 2, 0.05, 0.5, 0.03]]},
"Las Vegas Strip": {"c": [0.32, 0.43, 0.05], "s": 0.4, "o": 0.95, "p": "sand", "b": [[-0.5, -0.3, 0.2, 0.2, 2], [0.5, -0.34, 0.2, 0.18, 2]], "r": [[0.0, 0.41, 0.0, 0.57, 0.08], [0.0, -0.41, 0.0, -0.57, 0.08]], "t": [8, ["Cactus", "Thorn"], "Straw", "Redstone"], "v": [CITY, 26, 0.4, 0.54, 0.9], "n": [["Dates", -0.35, -0.3, -0.35, 0.36, 9, 1.0], ["Dates", 0.35, -0.3, 0.35, 0.36, 9, 1.0]]},
"Sydney Opera House": {"f": "sea", "c": [0.29, 0.385, 0.35], "l": 0.012, "s": 1.6, "o": 0.7, "p": "granite", "g": [[0.0, -0.42, 0.3, 0.05]], "t": [22, ["Rowan", "Willow", "Cedar"], "Meadow", "Lichen"], "v": [HIGH, 14, 0.46, 0.72, 0.9], "e": [["Skiff", 0.38, 0.12, 0.6, 1.2], ["Skiff", -0.38, 0.22, 2.4, 1.2], ["Skiff", -0.36, 0.0, 1.0, 1.1], ["Trawler", 0.36, 0.34, 1.3, 1.0], ["Jetty", 0.33, -0.12, 1.57, 1.3]], "i": [0.07, 0.0, 0.3, 0.035]},
"Temple of Artemis": {"c": [0.44, 0.26, 0.1], "l": 0.01, "s": 0.5, "o": 0.9, "p": "turf", "w": [[-0.3, 0.4, 0.12, 0.06, 1.0, 0.02], [0.36, -0.38, 0.09, 0.05, 1.0, 0.02]], "r": [[0.0, 0.25, 0.1, 0.52, 0.045]], "t": [34, ["Willow", "Rowan", "Cedar"], "Rush", "Lichen"], "v": [DRY, 12, 0.42, 0.52, 0.9], "n": [["Cypress tree", -0.36, 0.29, -0.08, 0.29, 5, 1.0], ["Cypress tree", 0.1, 0.29, 0.38, 0.29, 5, 1.0]], "a": [["Deer", 8, 0.28, 0.4, 0.08]], "b": [[0.46, -0.44, 0.25, 0.18, 1]]},
"Statue of Zeus": {"c": [0.44, 0.365, 0.1], "l": 0.01, "s": 0.5, "o": 0.9, "p": "pale", "b": [[0.3, -0.5, 0.17, 0.12, 1]], "r": [[0.0, 0.35, 0.0, 0.54, 0.04]], "t": [34, ["Cedar", "Rowan"], "Meadow", "Lichen"], "n": [["Olive", -0.42, 0.42, -0.08, 0.42, 7, 1.0], ["Olive", 0.08, 0.42, 0.42, 0.42, 7, 1.0], ["Olive", -0.4, 0.49, -0.08, 0.49, 6, 1.0]], "v": [DRY, 8, 0.46, 0.53, 0.9], "a": [["Horse", 5, 0.2, 0.48, 0.05]]},
"Mausoleum at Halicarnassus": {"f": "sea", "c": [0.385, 0.365, 0.05], "l": 0.012, "s": 1.6, "o": 0.7, "p": "marble", "r": [[0.0, -0.36, 0.0, -0.6, 0.05]], "t": [11, ["Cedar", "Rowan"], "Heath", "Lichen"], "v": [DRY, 9, 0.44, 0.54, 0.95], "n": [["Cypress tree", -0.42, -0.3, -0.42, 0.33, 6, 1.0], ["Cypress tree", 0.42, -0.3, 0.42, 0.33, 6, 1.0]],
 "e": [["Jetty", -0.24, 0.45, 0, 1.4], ["Skiff", 0.28, 0.6, 1.2, 1.0], ["Skiff", -0.4, 0.62, 1.9, 1.0], ["Rowboat", 0.1, 0.56, 0.7, 1.0]], "i": [0.27, 0.0, 0.055, 0.042]},
"Alhambra": {"m": [[0, -0.44, -0.28, -0.05, -0.38, 0.18, 0.3], [0, -0.05, -0.38, 0.44, -0.3, 0.2, 0.36]], "f": "hill", "c": [0.39, 0.24, 0.3], "l": 0.11, "s": 1.4, "o": 0.4, "p": "red", "r": [[0.3, 0.26, 0.14, 0.5, 0.03]], "g": [[0.0, 0.34, 0.3, 0.06]], "t": [48, ["Cedar", "Rowan", "Aspen"], "Meadow", "Lichen"], "v": [DRY, 26, 0.38, 0.54, 0.95], "n": [["Cypress tree", -0.36, 0.26, 0.24, 0.26, 12, 1.1], ["Olive", -0.3, 0.4, 0.1, 0.4, 7, 1.0]], "a": [["Horse", 5, 0.0, 0.42, 0.06]]},
"Sigiriya": {"u": 0.42, "c": [0.29, 0.19, 1.0], "h": 0.045, "l": 0.34, "s": 1.9, "o": 0.7, "y": [0.012, 0.0], "p": "gneiss", "k": [[0.0, 0.275, 0.135, 0.085, 0.165]],
 "z": [0.165, 0.036, "Brick parapet", [[0.0, 0.6, 0.0], [0.15, 0.51, 0.35], [-0.07, 0.435, 0.7], [0.0, 0.36, 1.0]]], "g": [[-0.32, 0.45, 0.07, 0.07], [0.32, 0.45, 0.07, 0.07]],
 "w": [[-0.32, 0.45, 0.045, 0.045, 0.15, 0.36], [0.32, 0.45, 0.045, 0.045, 0.15, 0.36]], "t": [150, JUNGLE, "Fern", "Granite"], "v": [WET, 10, 0.5, 0.62, 0.9], "a": [["Elephant", 3, 0.3, 0.5, 0.06], ["Deer", 5, -0.42, 0.4, 0.07]]},
"Himeji Castle": {"c": [0.335, 0.345, 0.3], "l": 0.045, "s": 1.6, "o": 0.95, "p": "granite", "w": [[0.0, 0.0, 0.46, 0.47, 0.25, 0.05]], "r": [[0.0, 0.46, 0.0, 0.62, 0.035]], "t": [58, ["Cherry", "Cherry", "Cherry", "Cedar"], "Meadow", "Lichen"], "v": [WOOD, 26, 0.49, 0.57, 0.9], "e": [["Bridge", 0.0, 0.41, 0, 1.1], ["Rowboat", 0.2, 0.41, 1.5, 0.9]], "b": [[-0.5, -0.44, 0.25, 0.2, 1], [0.5, -0.36, 0.2, 0.13, 1]], "a": [["Deer", 5, 0.52, 0.2, 0.05]]},
"Leaning Tower of Pisa": {"c": [0.43, 0.285, 0.05], "s": 0.4, "o": 0.95, "p": "turf", "g": [[0.0, 0.34, 0.38, 0.05], [0.0, -0.33, 0.38, 0.04]], "r": [[-0.45, 0.42, 0.45, 0.42, 0.04]], "t": [6, ["Cedar"], "Meadow", "Lichen"], "v": [DRY + WOOD, 44, 0.44, 0.56, 0.95], "n": [["Cypress tree", -0.4, -0.38, 0.4, -0.38, 10, 1.0]], "e": [["Stall_0", -0.2, 0.41, 0, 1.0], ["Stall_1", 0.2, 0.41, 0, 1.0]], "a": [["Sheep", 9, -0.34, 0.42, 0.06]]}}

static func rect(x, z, hx, hz, r):
 r *= minf(hx, hz)
 var a = absf(x) - hx + r
 var b = absf(z) - hz + r
 return Vector2(maxf(a, 0.0), maxf(b, 0.0)).length() + minf(0.0, maxf(a, b)) - r

static func seg(x, z, r):
 var a = Vector2(r[0], r[1])
 var ab = Vector2(r[2], r[3]) - a
 var p = Vector2(x, z) - a
 return (p - ab * clampf(p.dot(ab) / ab.length_squared(), 0.0, 1.0)).length()

## Distance from a site whose outline loosens with distance: true to the walls at their foot, a rounded and ragged
## patch of ground a few steps away, so that no terrace, bank or worn earth ever shows the square of the plan.
static func loose(x, z, hx, hz, r, n1, n2):
 var d = rect(x, z, hx, hz, r)
 if d <= 0.0: return d
 var p = Vector2(x, z)
 var far = Vector2(x / hx, z / hz).length()
 var round_ = p.length() * (1.0 - 1.0 / maxf(far, 1.0))
 return maxf(0.0002, lerpf(d, round_, smoothstep(0.0, 0.1, d)) + (0.11 * n1 + 0.035 * n2) * smoothstep(0.0, 0.1, d))

## Height of a sheet of water above the globe's datum.
static func surface(g, q): return 0.004 if q[5] == SEA else g.base - q[5] * g.width * g.k

## Find the wonder a seat on its tile: which way it looks, how much room there is, and how high it stands.
## The best place beside the water of a tile for something with a given foot: [where, which way it faces, its size].
static func beside(scape, i, foot, river, most, yaw, home, quay):
 var best = -9.0
 var out = [scape.g.w.tiles[i].p, yaw, most]
 for j in 61:
  var q = 0.36 * sqrt(j / 60.0)
  var spot = Vector2(sin(j * scape.GOLDEN), cos(j * scape.GOLDEN)) * q
  var u = scape.offset(i, spot.x, spot.y)
  var near = river[0][0]
  for p in river: if u.distance_to(p[0]) < u.distance_to(near): near = p[0]
  var face = scape.yaw_to(u, near) if quay else yaw
  for turn in [0.0, 0.4, -0.4] if quay else [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, PI * 0.5]:
   var room = berth(scape, i, u, face + turn, foot, river, most, 0.002 if quay else 0.02)
   var worth = 3.0 * minf(room / most, 1.0) - 0.12 * absf(turn) - 0.35 * spot.distance_to(home)
   if quay: worth -= 1.5 * u.distance_to(near) / scape.g.w.spacing
   if worth <= best: continue
   best = worth
   out = [u, face + turn, room]
 return out

## The largest size at which a work fits at a spot: clear of every reach of the river and inside its own tile.
static func berth(scape, i, u, yaw, foot, river, most, bank = 0.02) -> float:
 var b: Basis = scape.g.pose(u) * Basis(Vector3.UP, yaw)
 var room: float = minf(most, 0.62 * maxf(0.3, scape.depth(u, i)) / maxf(foot[2], foot[3]))
 var hx: float = absf(foot[0]) + foot[2]
 var hz: float = absf(foot[1]) + foot[3]
 for n in river.size():
  # Between two samples of the river as well as at them.
  for f in [0.0, 0.5]:
   var p: Vector3 = river[n][0]
   if f > 0.0:
    if n + 1 >= river.size() or river[n + 1][0].distance_to(p) > 0.2 * scape.g.w.spacing: continue
    p = p.lerp(river[n + 1][0], 0.5)
   var o: Vector3 = (p - u) / scape.g.w.spacing
   var wide: float = river[n][1] + bank
   room = minf(room, maxf((absf(o.dot(b.x)) - wide) / hx, (absf(o.dot(b.z)) - wide) / hz))
 return maxf(room, 0.12)

static func seat(scape, i, k):
 var w = scape.g.w
 var t = w.tiles[i]
 var d = DATA[k]
 # An island wonder that an older game left on dry land stands there as any other work does.
 if d.has("i") and not t.water:
  d = d.duplicate()
  d.erase("i")
 var W = scape.width()
 var yaw = scape.sunward(i)
 var river = scape.stream(i)
 match d.get("f", "sun"):
  "sea":
   var dir = Vector3.ZERO
   for j in t.adj: if w.tiles[j].water: dir += w.tiles[j].p - t.p
   if dir.length() > 0.001: yaw = scape.yaw_to(t.p, t.p + dir)
  "hill":
   var dir = Vector3.ZERO
   for j in t.adj:
    var q = w.tiles[j]
    var rise = {"Hills": 1.0, "Mountains": 2.5, "Volcano": 2.5}.get(q.kind, 0.0)
    dir += (t.p - q.p) * rise
   # Its back to the heights, but never with its face quite turned from the south.
   if dir.length() > 0.001: yaw += clampf(wrapf(scape.yaw_to(t.p, t.p + dir) - yaw, -PI, PI), -0.9, 0.9)
  "river":
   var south = yaw
   var least = 9.0
   for j in t.adj:
    if w.tiles[j].river < 0 and not w.tiles[j].water: continue
    var way = scape.yaw_to(t.p, w.tiles[j].p)
    if absf(wrapf(way - south, -PI, PI)) < least:
     least = absf(wrapf(way - south, -PI, PI))
     yaw = way
 var at = t.p
 # Room is kept all round for the land itself.
 var box: AABB = scape.meshes[k].get_aabb() if scape.meshes.has(k) else AABB(Vector3(-d.c[0], 0.0, -d.c[1]), Vector3(d.c[0] * 2.0, 0.2, d.c[1] * 2.0))
 var size = fit(k, box) if scape.meshes.has(k) else 0.5
 var foot = [box.get_center().x, box.get_center().z, box.size.x * 0.5, box.size.z * 0.5]
 var heart = k in scape.Works.HEART
 # A hill inside a city rises beside the middle of the town, which keeps the ground before it.
 if heart: at = scape.offset(i, sin(yaw) * -0.2, cos(yaw) * -0.2)
 if river.size() and k != "Hoover Dam":
  # Nothing stands on a river. Every spot and a few turns are tried, and the work is only as large as the ground beside
  # the water allows. The largest wins, then the one that need not turn or move, and for a quay the one nearest the bank.
  var quay = d.get("f", "") == "river"
  var home = Vector2(sin(yaw), cos(yaw)) * (-0.2 if heart else 0.0)
  var got = beside(scape, i, foot, river, size, yaw, home, quay)
  at = got[0]
  yaw = got[1]
  size = got[2]
 var mean = 0.0
 var top = -9.0
 var frame = scape.g.pose(at) * Basis(Vector3.UP, yaw)
 var lean = Vector2.ZERO
 for j in 13:
  var q = 0.0 if j == 12 else (0.6 if j % 2 else 1.0)
  var h = w.landscape((at + (frame.x * sin(j * TAU / 12.0) * d.c[0] * q + frame.z * cos(j * TAU / 12.0) * d.c[1] * q) * size * w.spacing).normalized(), i)[0]
  mean += h / 13.0
  top = maxf(top, h)
  lean += Vector2(sin(j * TAU / 12.0) / d.c[0], cos(j * TAU / 12.0) / d.c[1]) * q * h * float(j < 12)
 var ground = maxf(mean, 0.022 * w.lay)
 # What stands in the sea stands low, whatever the shore behind it does.
 if d.get("w", []).any(func(q): return q[5] == SEA) and d.get("l", 0.0) < 0.1 and mean < 0.15 * W: ground = minf(ground, 0.03 * w.lay)
 var e = {"kind": k, "width": W, "at": at, "seed": scape.rand(i, 8) * TAU, "mean": ground, "k": size, "land": maxf(size, ROOM), "mid": lerpf(size, maxf(size, ROOM), 0.45), "d": d, "foot": foot, "deep": maxf(0.003, -box.position.y), "ex": frame.x, "ez": frame.z, "yaw": yaw, "lots": []}
 if d.has("i"):
  # An island: it owes nothing to the sea bed but its footing. Its neck runs to the nearest shore behind it.
  e.base = d.i[3] * W
  var back = -frame.z
  var best = -9.0
  for j in t.adj:
   if w.tiles[j].water: continue
   var way = (w.tiles[j].p - at).normalized()
   if way.dot(back) > best:
    best = way.dot(back)
    e.tone = w.color(w.tiles[j])
    e.neck = Vector2(way.dot(frame.x), way.dot(frame.z)).normalized()
  return e
 if heart: e.land = size
 # A work on open country stands in the lie of the land: its ground is a gentle slope like the one that was there, with
 # no rim. The footings take up what the slope leaves, so it may fall only as far as they reach.
 if d.get("l", 0.0) <= 0.05 and d.get("s", 0.6) <= 3.0 and not d.has("h") and not heart:
  lean /= 8.16
  var most_ = 0.45 * e.deep * W * size
  var falls = absf(lean.x) * d.c[0] + absf(lean.y) * d.c[1]
  e.lean = lean * minf(1.0, most_ / maxf(falls, 1e-6))
 e.base = ground + d.get("l", 0.0) * W * (maxf(size, ROOM) if d.get("l", 0.0) > 0.05 else size)
 # The river is led along the foot of the steps, and they go down into it.
 if d.has("q") and river.size():
  var lap = scape.Waters.quay(scape, i, e, d.q)
  e.runs = [lap[0]]
  e.base = lap[1] + d.q[1] * W * size
 return e

## [height, how worked it is] at a spot. `h` is the wild land there, `wet` how much river runs through it.
## Ridges and cliffs, as [how much of a spot they cover, how high they stand there].
static func heights(w, g, v, deep, x, z, n1, n2):
 var got = Vector2.ZERO
 # They die away toward the rim over a wide and ragged margin, so the next tile's country runs into this one's.
 var near = smoothstep(0.0, 0.46, deep + 0.14 * n1 + 0.05 * n2)
 if near <= 0.0: return got
 var p = Vector2(x, z) * g.k + Vector2(0.035 * n1 + 0.012 * n2, 0.03 * w.detail.get_noise_3dv(v * 9.0 + Vector3.ONE))
 for q in g.d.m:
  var a = Vector2(q[1], q[2])
  var ab = Vector2(q[3], q[4]) - a
  var f = clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
  var off = (p - a - ab * f).length()
  var fold = absf(w.ridges.get_noise_3dv(v * 4.5))
  var crest = q[6] * (0.86 + 0.34 * w.detail.get_noise_3dv(v * 3.1) + 0.1 * n2)
  var cover = 0.0
  if q[0] == 0:
   # Flanks steepen toward a broken crest and are furrowed by gullies.
   var s = maxf(0.0, 1.0 - off / q[5] * (1.0 + 0.22 * n1))
   cover = (0.55 * s + 0.45 * s * s) * (1.0 - 0.42 * fold * smoothstep(1.0, 0.55, s)) * 1.12
  else:
   # A rock face in ledges over a skirt of fallen stone, with clefts running back into it.
   var face = 1.0 - smoothstep(0.0, 0.055, off - q[5] * (0.75 + 0.5 * n1 - 0.5 * fold))
   var steps = (floorf(face * 4.0) + smoothstep(0.45, 0.95, fposmod(face * 4.0, 1.0))) / 4.0
   cover = maxf(lerpf(face, steps, 0.6), 0.24 * (1.0 - smoothstep(0.0, 0.17, off - q[5] * 0.7)))
  cover *= near
  if cover * crest > got.x * got.y: got = Vector2(minf(cover, 1.0), crest)
 return got

static func shape(w, g, v, deep, h, wet, n1, n2):
 var d = g.d
 var W = g.width * g.k
 var o = v - g.at
 var x = o.dot(g.ex) / w.spacing / g.k
 var z = o.dot(g.ez) / w.spacing / g.k
 # Level ground reaches only as far as the walls do, unless a moat or a cutting sets it.
 var hx: float = d.c[0]
 var hz: float = d.c[1]
 var foot = g.get("foot", [0.0, 0.0, hx, hz])
 if d.get("s", 0.6) <= 3.0 and not d.get("w", []).any(func(q): return q.size() > 6):
  hx = minf(hx, absf(foot[0]) + foot[2] + 0.012)
  hz = minf(hz, absf(foot[1]) + foot[3] + 0.012)
 # Its outline is worn by wind and feet and never runs straight.
 var out = loose(x, z, hx + 0.035, hz + 0.035, maxf(d.c[2], 0.75), n1, n2) + 0.055 * n1 + 0.02 * n2 if d.get("s", 0.6) <= 3.0 and not d.has("h") else rect(x, z, hx, hz, d.c[2]) if d.get("s", 0.6) > 3.0 else loose(x, z, hx, hz, d.c[2], n1, n2)
 # Feet wear the ground about the walls in patches, more before the doors than behind.
 var worn = 1.0 - smoothstep(-0.03, 0.085, loose(x - foot[0], z - foot[1], foot[2], foot[3], 0.3, n1, n2) + 0.1 * n1 + 0.07 * n2 - 0.02 * signf(z))
 if d.has("i"): return isle(w, g, v, deep, h, n1, n2, x, z, out, worn)
 # The land keeps its own roll. Only the roughest of it is eased around the site.
 var y = lerpf(h, g.mean + (h - g.mean) * 0.45, d.get("o", 0.5) * 0.7 * smoothstep(0.0, 0.35, deep) * (1.0 - smoothstep(0.12, 0.42, out * g.k)))
 var cut = 0.0
 for b in d.get("b", []):
  var q = Vector2(x * g.k / g.mid - b[0], z * g.k / g.mid - b[1]).length() / b[2]
  if q > 1.35: continue
  var rise = 0.0
  if b[4] < 2: rise = pow(1.0 - smoothstep(0.0, 1.15, q * (1.0 + 0.18 * n1)), 0.8)
  else:
   # Peaks have flanks that steepen upward, broken by gullies. Cones stay clean.
   var rough = 0.3 if b[4] == 2 else 0.06
   q *= 1.0 + rough * n1 + rough * 0.6 * n2
   rise = 0.62 * maxf(0.0, 1.0 - q) + 0.38 * pow(maxf(0.0, 1.0 - q), 2.4)
   if b[4] == 2: rise *= 1.0 - 0.28 * absf(w.ridges.get_noise_3dv(v * 5.0)) * smoothstep(0.03, 0.3, q)
   else: rise = minf(rise, 0.86)
  y += b[3] * rise * g.width * g.land * 1.1
 var high = Vector2.ZERO
 if d.has("m"):
  high = heights(w, g, v, deep, x, z, n1, n2)
  y = maxf(y, lerpf(y, maxf(y, g.mean + high.y * g.width), high.x))
 for r in d.get("r", []): cut = maxf(cut, 0.8 * (1.0 - smoothstep(r[4] * 0.42, r[4] * 0.6, seg(x, z, r) + 0.004 * n2)))
 for q in d.get("g", []): cut = maxf(cut, 0.4 * (1.0 - smoothstep(-0.02, 0.035, rect(x - q[0], z - q[1], q[2], q[3], 0.8) + 0.05 * n1 + 0.02 * n2)))
 for q in d.get("w", []):
  if q.size() > 6: continue
  var m = rect(x - q[0], z - q[1], q[2], q[3], q[4]) + (0.02 * n1 + 0.006 * n2) * (1.0 if q[4] > 0.35 else 0.55)
  if m > 0.3: continue
  var lvl = surface(g, q)
  # The sea reaches no further than low ground lets it.
  if q[5] == SEA and y > 0.16 * W: continue
  if m < 0.0: y = lerpf(minf(y, lvl), lvl - 0.05 * W, smoothstep(0.0, 0.05, -m))
  else: y = lerpf(clampf(y, lvl + minf(m, 0.02) * 0.4 * W, lvl + (0.006 + 0.75 * m) * W), y, smoothstep(0.12, 0.3, m))
  cut = maxf(cut, 0.55 * (1.0 - smoothstep(0.004, 0.02, m)))
 var lift = d.get("l", 0.0)
 # The ground falls short of the floor by no more than the footings of the model reach down.
 var sill: float = g.get("deep", 0.02)
 var brow: float = minf(0.7 * sill, 0.012 + 0.03 * clampf(0.5 + 0.7 * n1 + 0.3 * n2, 0.0, 1.0))
 if out <= 0.0:
  # Even inside, the ground sinks and swells a little away from the walls, and rounds over toward the rim.
  var rim = smoothstep(-0.1, 0.0, out)
  # Rock under a great house is no table: it falls toward the ends and the front, and the walls go down to meet it.
  var sag = d.get("y", [0.0, 0.0])
  var under = sag[0] * pow(absf(x) / hx, 2.0) + sag[1] * smoothstep(-0.2, 1.0, z / hz) * (1.0 + 0.5 * n1)
  if g.has("lean"): y = g.base + g.lean.x * x + g.lean.y * z - W * (under + 0.004 + 0.004 * n1)
  else: y = g.base - W * under - W * (minf(0.012, 0.4 * sill) * smoothstep(0.35, 0.8, 0.5 + 0.5 * n1) * (1.0 - rim) + rim * rim * brow) * float(d.get("s", 0.6) <= 3.0)
  for q in d.get("w", []):
   if q.size() < 7: continue
   var m = rect(x - q[0], z - q[1], q[2], q[3], q[4])
   if m < 0.0:
    y = surface(g, q) - 0.03 * W * smoothstep(0.0, 0.02, -m)
    cut = 0.55
 elif d.get("s", 0.6) > 3.0:
  # Courts sunk into the rock keep sheer walls; what is cut away is all that changes.
  y = lerpf(g.base, y, smoothstep(0.0, 0.3 / d.s, out + 0.012 * n2))
 else:
  # The level ground under the walls runs out into the lie of the land, wide on one side and short on
  # another, so there is no edge to see. High seats are hills with spurs and gullies, not tables.
  var turn = atan2(x, z)
  var way = 0.5 + 0.5 * sin(turn * 2.0 + g.seed) * 0.6 + 0.2 * sin(turn * 3.0 - g.seed * 1.7) + 0.35 * n1
  var skirt = (lerpf(0.16, 0.32, clampf(way, 0.0, 1.0)) if lift > 0.05 else lerpf(0.26, 0.42, clampf(way, 0.0, 1.0))) + 0.2 * minf(lift, 0.4) * float(lift > 0.05)
  # Crags fall away from the very skirt of the walls.
  if d.has("h"): skirt = d.h * (1.0 + 0.5 * n1 + 0.25 * n2)
  skirt *= g.land / g.k if not d.has("h") else 1.0
  # A moat leaves the walls only a narrow bank to stand on.
  for q in d.get("w", []): if q.size() < 7 and absf(q[0]) < 0.01 and absf(q[1]) < 0.01: skirt = minf(skirt, 0.3 * (q[2] - d.c[0]))
  # A cliff may come right down to the court.
  skirt = lerpf(skirt, minf(skirt, 0.07), smoothstep(0.25, 0.8, high.x))
  var f = clampf((out + 0.02 * n2 * smoothstep(0.0, 0.05, out)) / skirt, 0.0, 1.0)
  var ease = f * f * (3.0 - 2.0 * f)
  if lift > 0.05: ease = lerpf(ease, 1.0 - pow(1.0 - f, 1.7), 0.55)
  var was = y
  var sag = d.get("y", [0.0, 0.0])
  if g.has("lean"):
   # From there it runs out into the country without an edge, as far as the tile goes.
   f = clampf(out / 0.34, 0.0, 1.0)
   ease = f * f * f * (f * (f * 6.0 - 15.0) + 10.0)
   brow = 0.004 + 0.004 * n1
  y = lerpf(g.base + (g.lean.x * x + g.lean.y * z if g.has("lean") else 0.0) - W * (brow + sag[0] * pow(clampf(absf(x) / hx, 0.0, 1.0), 2.0) + sag[1] * smoothstep(-0.2, 1.0, z / hz) * (1.0 + 0.5 * n1)), y, ease)
  if lift > 0.05 or absf(was - g.base) > 0.06 * W:
   var mid = 4.0 * ease * (1.0 - ease)
   y += absf(was - g.base) * mid * (0.34 * n1 + 0.16 * n2 - 0.3 * absf(w.ridges.get_noise_3dv(v * 6.0)))
 for q in d.get("k", []):
  var m = rect(x - q[0], z - q[1], q[2], q[3], 0.4) + 0.012 * n1 + 0.006 * n2
  var floor_ = g.base - q[4] * W
  y = floor_ if m < 0.0 else maxf(y, lerpf(floor_, y, smoothstep(0.0, 0.07 * (1.0 + 0.8 * n1), m)))
  if m < 0.0: cut = maxf(cut, 0.6 + 0.4 * smoothstep(0.0, 0.02, -m))
 if d.has("z") and out > -0.02:
  var on = ramp(g, x, z)
  var half: float = d.z[1] * 0.5
  if on.x < half + 0.03:
   y = lerpf(on.y, y, smoothstep(half, half + 0.022, on.x))
   cut = maxf(cut, 0.8 * (1.0 - smoothstep(half * 0.8, half + 0.004, on.x)))
 # Feet wear the ground near the walls, less and less with distance.
 if cut < 0.5: cut = maxf(cut, worn)
 # Rivers keep their beds, the sea its shore and the neighbours their side of the border.
 var hold = smoothstep(0.0, clampf(0.25 + 0.16 * n1 + 0.05 * n2, 0.14, 0.4), deep)
 if out > 0.0: hold *= (1.0 - smoothstep(0.02, 0.12, wet)) * lerpf(1.0, smoothstep(-0.004, 0.012, h), smoothstep(0.0, 0.05, out))
 return [lerpf(h, y, hold), cut * hold]

## The nearest ramp at a spot: how far off its middle line runs, and its height there.
static func ramp(g, x, z) -> Vector2:
 var W = g.width * g.k
 var best = Vector2(9.0, 0.0)
 var p = Vector2(x, z)
 var foot: float = g.mean
 var head: float = g.base - g.d.z[0] * W
 for way in g.d.z.slice(3): for n in way.size() - 1:
  var a = Vector2(way[n][0], way[n][1])
  var ab = Vector2(way[n + 1][0], way[n + 1][1]) - a
  var f = clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
  var off = (p - a - ab * f).length()
  if off < best.x: best = Vector2(off, lerpf(foot, head, lerpf(way[n][2], way[n + 1][2], f)))
 return best

## Ground raised from the shallows: a level heart, grass running down to a ragged shore, sand and shoals
## beyond it, and for some a causeway or a point of land back to the coast.
static func isle(w, g, v, deep, h, n1, n2, x, z, out, worn):
 var W = g.width * g.k
 var r = g.d.i
 var shore = maxf(0.03, r[0] * (1.0 + 0.55 * n1 + 0.2 * n2))
 var hold = smoothstep(0.0, 0.14, deep)
 var y = h
 var f = out / shore
 if f <= 0.0: y = g.base - 0.006 * W * smoothstep(-0.1, 0.0, out)
 elif f < 1.0: y = lerpf(g.base, 0.0, f * f * (2.0 - f)) + 0.008 * W * n1 * f * (1.0 - f)
 else:
  # Shoals first, then the slope to the sea bed. On tidal flats the sand lies just awash.
  var bar = lerpf(0.0, minf(h, -0.02), smoothstep(1.0, 1.0 + 0.16 / shore, f))
  if r[1] > 0.0: bar = lerpf(0.0035 * (0.4 + 2.2 * n1 + n2), bar, smoothstep(r[1] * 0.7, r[1] * 1.25, out + 0.08 * n1))
  y = maxf(h, bar)
 var cut = worn
 var land = 1.0 - smoothstep(0.85, 1.02, f)
 for q in g.d.get("r", []): cut = maxf(cut, 0.8 * land * (1.0 - smoothstep(q[4] * 0.42, q[4] * 0.6, seg(x, z, q))))
 for q in g.d.get("g", []): cut = maxf(cut, 0.4 * land * (1.0 - smoothstep(-0.02, 0.035, rect(x - q[0], z - q[1], q[2], q[3], 0.8) + 0.05 * n1 + 0.02 * n2)))
 if r[2] > 0.0 and g.has("neck"):
  var p = Vector2(x, z)
  var along = p.dot(g.neck)
  var off = absf(p.cross(g.neck)) + (0.05 * n1 if r[2] > 0.1 else 0.006 * n2)
  if along > 0.0:
   var side = smoothstep(r[2], r[2] + (0.12 if r[2] > 0.1 else 0.035), off)
   var road = lerpf(g.base * (0.9 if r[2] > 0.1 else 0.55), minf(y, 0.0), side)
   if side < 1.0 and road > y:
    y = road
    hold = maxf(hold, smoothstep(0.0, 0.05, deep) * (1.0 - side))
    if r[2] < 0.1: cut = maxf(cut, 1.0 - side)
 return [lerpf(h, y, hold), cut * hold]

## Where a spot of the tile lies in the wonder's own measure.
static func local(w, g, v):
 var o = v - g.at
 return Vector2(o.dot(g.ex), o.dot(g.ez)) / w.spacing / g.k

static func afloat(g, p):
 for q in g.d.get("w", []): if rect(p.x - q[0], p.y - q[1], q[2], q[3], q[4]) < 0.012: return q
 return null

## Open ground: off the court, the paths, the lawns and the water.
static func open(g, p, room = 0.03):
 var d = g.d
 if not d.has("c"): return true
 if rect(p.x, p.y, d.c[0], d.c[1], d.c[2]) < room or p.length() < d.get("u", 0.0): return false
 var foot = g.get("foot", [0.0, 0.0, 0.0, 0.0])
 if rect(p.x - foot[0], p.y - foot[1], foot[2], foot[3], 0.0) < room: return false
 for q in d.get("w", []): if rect(p.x - q[0], p.y - q[1], q[2], q[3], q[4]) < room: return false
 # A clear view of the front: tall things keep to the sides, and leave a widening glade before the doors.
 if not d.has("i") and p.y > d.c[1] and p.y < 0.62 and absf(p.x) < d.c[0] * 0.6: return false
 for q in d.get("g", []): if rect(p.x - q[0], p.y - q[1], q[2], q[3], 0.1) < room * 0.6: return false
 for r in d.get("r", []): if seg(p.x, p.y, r) < r[4] * 0.5 + room * 0.7: return false
 for q in d.get("k", []): if rect(p.x - q[0], p.y - q[1], q[2], q[3], 0.4) < room: return false
 if d.has("z") and ramp(g, p.x, p.y).x < d.z[1] * 0.5 + room: return false
 for r in d.get("n", []): if seg(p.x, p.y, [r[1], r[2], r[3], r[4]]) < room * 0.7: return false
 for r in d.get("e", []): if p.distance_to(Vector2(r[1], r[2])) < room * 1.6 and r[4] > 0: return false
 return true

## Everything that stands on the tile besides the wonder's own model.
static func dress(scape, i, g, out):
 var w = scape.g.w
 var d = g.d
 var place = func(x, z): return (g.at + (g.ex * x + g.ez * z) * w.spacing * g.k).normalized()
 g.lots = []
 for r in d.get("e", []):
  if r[4] <= 0 or not scape.meshes.has(r[0]): continue
  var v = place.call(r[1], r[2])
  var q = afloat(g, Vector2(r[1], r[2]))
  if scape.depth(v, i) < 0.03: continue
  var big = r[4] * lerpf(g.k, 1.0, 0.3) * (1.0 if r[0] in ["Rowboat", "Jetty", "Fountain", "Statue", "Well", "Cart", "Lotus"] or r[0].begins_with("Stall") else 1.4)
  var tr = scape.spot(v, i, g.yaw + r[3], big)
  if q: tr.origin = v * (scape.g.R + surface(g, q) + (0.012 * scape.width() if r[0] == "Bridge" else 0.0))
  elif scape.level(v, i) < 0.004:
   if r[0] in ["Skiff", "Rowboat", "Trawler", "Jetty"]: tr.origin = v * (scape.g.R + 0.004)
   else: continue
  elif r[0] in ["Skiff", "Trawler", "Lotus"]: continue
  scape.put(out, r[0], tr)
 for r in d.get("n", []):
  for j in r[5]:
   var f = j / maxf(1.0, r[5] - 1.0)
   var x = lerpf(r[1], r[3], f)
   var z = lerpf(r[2], r[4], f)
   var v = place.call(x, z)
   if not scape.meshes.has(r[0]) or scape.depth(v, i) < 0.03 or afloat(g, Vector2(x, z)) or not scape.ground_ok(v, i, 0.015, 1.6): continue
   var turn = g.yaw + (scape.rand(i, j + 11) * TAU if r[0].ends_with("tree") or r[0] in ["Olive", "Dates"] else atan2(r[3] - r[1], r[4] - r[2]))
   scape.put(out, r[0], scape.spot(v, i, turn, r[6] * lerpf(g.k, 1.0, 0.35) * (0.92 + 0.16 * scape.rand(i, j + 71)) * (1.0 if r[0] != "Dates" else 1.3)), 0 if j % 2 == 0 else 1)
 # The outer edge of every ramp has its parapet, in one line from joint to joint.
 if d.has("z") and scape.meshes.has(d.z[2]):
  for way in d.z.slice(3): for n in way.size() - 1:
   var a = Vector2(way[n][0], way[n][1])
   var b = Vector2(way[n + 1][0], way[n + 1][1])
   var side = (b - a).orthogonal().normalized()
   if side.y < 0.0: side = -side
   a += side * d.z[1] * 0.42
   b += side * d.z[1] * 0.42
   var many = maxi(2, int(a.distance_to(b) / 0.03))
   var pts = []
   for m in many + 1:
    var p = a.lerp(b, float(m) / many)
    pts.append(place.call(p.x, p.y))
   scape.chain(d.z[2], scape.joints(pts, i, false), i, out, 0, g.k)
 if d.has("v"):
  var r = d.v
  var room = 0.03 if r[4] < 0.95 else 0.034
  if r[0] == HIGH or r[0] == CITY: room = 0.045
  # Houses are the size of houses in town. A city next door spills over into the wonder's own streets.
  var home = 0.78 * r[4]
  room *= 0.8 / g.k
  var many = r[1]
  for c in scape.g.sim.cities if scape.g.sim else []:
   if scape.Works.cores(c).any(func(j): return i in w.tiles[j].adj): many = int(r[1] * (1.4 + minf(1.6, c.pop / 10.0)))
  var stood = 0
  for j in many * 9:
   if stood >= many: break
   var a = j * scape.GOLDEN + g.seed
   var q = lerpf(r[2], r[3], sqrt(scape.rand(i, j + 301))) * lerpf(1.0, g.mid / g.k, 0.6)
   var p = Vector2(sin(a), cos(a)) * q
   # Streets: houses keep to a loose grid so that lanes open between them.
   p = (p / (room * 1.9)).round() * room * 1.9 + Vector2(scape.rand(i, j + 5) - 0.5, scape.rand(i, j + 6) - 0.5) * room * 0.35
   if not open(g, p, room): continue
   var v = place.call(p.x, p.y)
   if scape.depth(v, i) < 0.07 or g.lots.any(func(b): return b.distance_to(p) < room * 1.7) or not scape.ground_ok(v, i, 0.03, 0.6): continue
   g.lots.append(p)
   var face = g.yaw + (atan2(-p.x, -p.y) if r[0] in [HUTS, REEDS] else PI * 0.5 * roundf(atan2(-p.x, -p.y) / (PI * 0.5)))
   scape.put(out, r[0][int(scape.rand(i, j + 401) * r[0].size()) % r[0].size()], scape.spot(v, i, face, home), 0 if stood % 2 == 0 else 1)
   stood += 1
 for r in d.get("a", []):
  for j in r[1]:
   var a = j * scape.GOLDEN + scape.rand(i, j) * 2.0
   var q = r[4] * sqrt((j + 0.6) / r[1])
   var p = Vector2(r[2] + sin(a) * q, r[3] + cos(a) * q) * g.mid / g.k
   var v = place.call(p.x, p.y)
   if d.has("c") and (afloat(g, p) or rect(p.x, p.y, d.c[0], d.c[1], d.c[2]) < 0.012) or scape.depth(v, i) < 0.04 or g.lots.any(func(b): return b.distance_to(p) < 0.03): continue
   if scape.ground_ok(v, i, 0.02, 0.8): scape.put(out, "~" + r[0], scape.spot(v, i, scape.rand(i, j + 60) * TAU, scape.scale_of(r[0]) * 0.52 * (0.86 + 0.22 * scape.rand(i, j + 7)), 0.0, 0.7), 1)

## The still water of the tile as one mesh.
static func water(scape, i, g):
 var d = g.d
 if not d.get("w", []): return null
 var w = scape.g.w
 var R = scape.g.R
 var t = w.tiles[i]
 var st = SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var any = false
 for q in d.w:
  var lvl = surface(g, q) + 0.002
  var n = 20
  var hx = q[2] + 0.014
  var hz = q[3] + 0.014
  if q.size() > 6:
   hx = q[2]
   hz = q[3]
  var grid = []
  for a in n + 1:
   var row = []
   for b in n + 1:
    var x = lerpf(-hx, hx, float(a) / n)
    var z = lerpf(-hz, hz, float(b) / n)
    var v = (g.at + (g.ex * (q[0] + x) + g.ez * (q[1] + z)) * w.spacing * g.k).normalized()
    var deep = scape.depth(v, i)
    var m = -rect(x, z, q[2], q[3], q[4]) / minf(q[2], q[3])
    row.append([v * (R + lvl), clampf(1.0 - m * 1.2, 0.0, 0.94), smoothstep(0.0, 0.16, deep) if q[5] == SEA else 1.0, deep > 0.01 and m > -0.35])
   grid.append(row)
  for a in n: for b in n:
   var f = [grid[a][b], grid[a + 1][b], grid[a + 1][b + 1], grid[a][b + 1]]
   if not (f[0][3] and f[1][3] and f[2][3] and f[3][3]): continue
   any = true
   for c in [0, 1, 2, 0, 2, 3]:
    st.set_normal(g.ex)
    st.set_color(Color(t.heat, f[c][2], 0.75 if q[5] == SEA else 0.45, 0.0))
    st.set_uv(Vector2(i, f[c][1] * f[c][1]))
    st.set_uv2(Vector2.ZERO)
    st.add_vertex(f[c][0])
 return st.commit() if any else null
