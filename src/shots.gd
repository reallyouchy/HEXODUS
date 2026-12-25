extends RefCounted
## How each ruler is photographed once they have come forward. No two are framed alike.
## side: where they stand across the frame, -1 left edge to 1 right edge. frame: metres of picture height, from a
## portrait near 1.1 to a full figure in their setting near 2.6. rise: camera height angle, below nought looks up at them.
## lens: field of view; long and close under 28, wide and heroic over 44. turn: how far the body is turned away while
## the head comes round to you. lean: a tilted horizon. mirror: the set is raised the other way round for those on the left.
const OF = {
 # Portraits: near, long lens, the world a blur of colour behind them
 "Cleopatra": [-0.34, 1.2, -1.0, 24.0, 38, 0.0, true], "Genghis": [0.26, 1.2, -5.0, 25.0, -26, 0.0, false],
 "Harun": [-0.36, 1.35, -2.0, 26.0, 14, 0.0, true], "Lincoln": [0.32, 1.2, -4.0, 23.0, -28, 0.0, false],
 "Suleyman": [0.4, 1.45, -3.0, 25.0, -36, 0.0, false], "Saladin": [-0.4, 1.22, -2.0, 23.0, 40, 0.0, true],
 "Elizabeth": [0.08, 1.35, 1.0, 26.0, -10, 0.0, false], "Dido": [0.38, 1.25, 0.0, 25.0, -42, 0.0, false],
 "Tamar": [0.42, 1.4, -2.0, 25.0, -20, 0.0, false], "Gustavus": [0.4, 1.3, -3.0, 25.0, -38, 0.0, false],
 "Warden": [-0.38, 1.18, -3.0, 25.0, 34, 0.0, true], "Quanah": [-0.42, 1.25, -5.0, 27.0, 14, 0.0, true],
 "Jayavarman": [-0.4, 1.22, 2.0, 25.0, 34, 0.0, true], "Attila": [0.1, 1.2, -6.0, 31.0, 18, -3.0, false],
 "Ashurbanipal": [0.3, 1.35, -4.0, 28.0, -40, 0.0, false], "Hammurabi": [0.44, 1.35, -2.0, 27.0, -32, 0.0, false],
 "Stephen": [0.44, 1.42, 1.0, 26.0, -34, 0.0, false], "PedroII": [0.42, 1.38, 0.0, 26.0, -30, 0.0, false],
 # Half figures: the hands have room to speak
 "Tomyris": [-0.38, 1.55, -6.0, 31.0, 34, 0.0, true], "Amanirenas": [-0.34, 1.5, -8.0, 32.0, 8, 0.0, true],
 "Harald": [-0.3, 1.5, -7.0, 33.0, 28, 2.0, true], "Augustus": [0.4, 1.7, -9.0, 35.0, -28, 0.0, false],
 "Ashoka": [-0.42, 1.65, 0.0, 30.0, 26, 0.0, true], "Napoleon": [0.44, 1.5, -3.0, 28.0, -34, 0.0, false],
 "WuZetian": [0.0, 1.75, -3.0, 31.0, 0, 0.0, false], "Sejong": [0.0, 1.6, 4.0, 27.0, 0, 0.0, false],
 "Timur": [-0.36, 1.6, -9.0, 36.0, 10, 0.0, true], "Samudragupta": [0.38, 1.75, -5.0, 32.0, -26, 0.0, false],
 "Casimir": [0.4, 1.75, -4.0, 32.0, -18, 0.0, false], "Askia": [-0.42, 1.65, -7.0, 33.0, 32, 0.0, true],
 "Ram": [-0.36, 1.65, -2.0, 29.0, 20, 0.0, true], "Otto": [0.06, 1.7, -7.0, 35.0, -8, 0.0, false],
 "Conqueror": [0.3, 1.65, -11.0, 43.0, -22, -2.0, false], "Envoy": [0.38, 1.55, 0.0, 30.0, -24, 0.0, false],
 "David": [-0.4, 1.55, -5.0, 31.0, 26, 0.0, true], "Washington": [0.38, 1.55, -8.0, 37.0, -50, 0.0, false],
 "Nobunaga": [0.32, 1.4, -8.0, 37.0, -36, 3.0, false], "Boudicca": [-0.3, 1.5, -9.0, 41.0, 28, -4.0, true],
 "Hiawatha": [-0.44, 1.5, -1.0, 29.0, 34, 0.0, true], "Nzinga": [0.34, 1.5, -7.0, 33.0, -24, 0.0, false],
 "Frederick": [0.42, 1.55, 0.0, 28.0, -30, 0.0, false], "Isabella": [-0.24, 2.0, -3.0, 34.0, 12, 0.0, true],
 "Sargon": [0.38, 1.75, -8.0, 38.0, -26, 0.0, false], "Pericles": [-0.42, 1.65, -5.0, 33.0, 30, 0.0, true],
 "Leonidas": [-0.26, 1.55, -10.0, 43.0, 2, 3.0, true], "QinShiHuang": [0.0, 1.75, -6.0, 35.0, 0, 0.0, false],
 "Julius": [0.38, 1.6, -9.0, 39.0, -36, 0.0, false], "JohnII": [-0.42, 1.5, 0.0, 29.0, 28, 0.0, true],
 "William": [0.44, 1.5, -1.0, 29.0, -36, 0.0, false], "Akbar": [-0.38, 1.85, -4.0, 35.0, 24, 0.0, true],
 "Justinian": [0.3, 2.05, -4.0, 36.0, -8, 0.0, false], "Catherine": [0.32, 1.95, 2.0, 31.0, -18, 0.0, false],
 "MariaTheresa": [0.3, 2.1, 1.0, 31.0, -14, 0.0, false], "Charlemagne": [0.32, 1.95, -10.0, 44.0, -20, 0.0, false],
 # Monumental: wide and low, the ruler and all they have built
 "Alexander": [0.38, 2.3, -10.0, 45.0, -22, 0.0, false], "Mansa": [0.0, 2.5, -6.0, 41.0, 0, 0.0, false],
 "Pachacuti": [0.44, 2.45, -13.0, 50.0, -20, 0.0, false], "Kamehameha": [0.34, 2.3, -14.0, 53.0, -16, 0.0, false],
 "Cyrus": [-0.42, 2.2, -5.0, 38.0, 22, 0.0, true], "Moctezuma": [0.36, 2.15, -12.0, 45.0, -18, 0.0, false],
 "Pakal": [0.0, 2.1, -10.0, 42.0, 0, 0.0, false], "Shaka": [-0.36, 2.2, -12.0, 48.0, 24, 0.0, true],
 "Darius": [0.0, 2.5, -11.0, 47.0, 0, 0.0, false], "Rajaraja": [0.0, 2.3, -12.0, 46.0, 0, 0.0, false],
 "Cnut": [0.36, 2.3, -8.0, 44.0, -24, 0.0, false], "Mansur": [-0.4, 2.1, -4.0, 37.0, 20, 0.0, true],
 "Bolivar": [0.42, 2.2, -11.0, 46.0, -26, 0.0, false], "Gajah": [0.38, 2.2, -12.0, 48.0, -22, 0.0, false],
 "Gilgamesh": [-0.3, 2.0, -13.0, 50.0, 20, 0.0, true], "Nebuchadnezzar": [0.0, 2.3, -10.0, 46.0, 0, 0.0, false],
 "Kupe": [0.34, 2.1, -9.0, 46.0, -28, 0.0, false], "Ramses": [0.0, 2.3, -13.0, 48.0, 0, 0.0, false],
 "Ezana": [-0.38, 2.1, -6.0, 39.0, 20, 0.0, true]}

## What the advanced menu decides: how well the halls are drawn, and how much the lens softens what is behind.
static var level = 2
static var lens = 2
static func scale(): return [0.6, 0.8, 1.0, 1.25][level]
static func msaa(web):
 if level == 0: return Viewport.MSAA_DISABLED
 if web: return [0, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][level]
 return [0, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_8X][level]
static func taps(): return [8, 10, 18, 32][level]
static func motes(n): return maxi(6, int(n * [0.4, 0.7, 1.0, 1.4][level]))
