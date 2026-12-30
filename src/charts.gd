extends RefCounted
## What a people of a given date knew of the world: whole countries, shores and seas, and the roads and sea lanes its own
## travellers used. LANDS and WAYS are drawn on the real Earth in degrees [north, east]; a longitude past 180 goes on over the
## date line. KNOWN names what the leader of each scenario from history had heard of. Everyone else knows the countries it lives
## in, those that begin near its towns, and those of its friends and enemies.
const LANDS = {
"Britain": [[50, -11], [59, -9], [61, 0], [53, 3], [50, 2], [49.5, -7]], "Gaul": [[43, -2], [49, -6], [51.5, 2], [50.5, 7], [46, 8], [42.3, 4]],
"Iberia": [[35.5, -10], [44.5, -10], [44, -1], [42, 4], [36, 0]], "Italy": [[36, 11], [46.8, 7], [47, 13.5], [41, 19.5], [36, 16.5]], "Sardinia": [[38, 7], [43.5, 7.5], [43.5, 10.5], [38, 10.5]],
"Germania": [[46, 6], [51, 3], [55.5, 7.5], [55, 15], [47, 14]], "Danube": [[44, 14], [50.5, 12], [50, 23], [46, 27], [43.5, 23]], "Balkans": [[40, 18.5], [46, 14.5], [46, 29.5], [41, 29.5]],
"Greece": [[34, 19], [42, 19], [42, 27], [36, 29], [34, 27]], "Baltic": [[52.5, 14], [56, 14], [60.5, 22], [60, 30], [53, 27]], "Poland": [[48.5, 14], [55, 14], [55, 26], [48.5, 26]],
"Scandinavia": [[54.5, 7], [58, 3.5], [66, 10], [72, 20], [70, 31], [60, 31], [55, 16]], "Rus": [[48, 24], [60, 26], [66, 40], [58, 52], [48, 42]], "Volga": [[45, 42], [58, 42], [60, 60], [46, 56]],
"Pontus": [[44, 27], [50.5, 27], [51, 48], [43.5, 46], [43, 36]], "Caucasus": [[38, 38], [44.5, 37], [44, 51], [37.5, 50]], "Iceland": [[62, -26], [67.5, -26], [67.5, -12], [61, -5], [61, -14]],
"Greenland": [[59, -53], [70, -56], [70, -40], [59, -40]], "Lapland": [[64, 12], [72, 16], [72, 45], [64, 42]],
"Anatolia": [[35.5, 25.5], [42.5, 26], [42.5, 42], [36, 43]], "Levant": [[29, 33.5], [37.5, 34.5], [37.5, 41], [31, 40]], "Mesopotamia": [[29, 46], [33, 39], [38, 39], [37, 46], [30, 50]],
"Persia": [[25.5, 57], [30, 48], [39, 45], [39, 57], [33, 62], [25, 62]], "Khorasan": [[32, 58], [38, 54], [44, 58], [43, 70], [34, 72]], "Sogdia": [[36, 63], [45, 60], [45, 76], [37, 75]],
"Arabia": [[17, 38], [29, 34], [31, 46], [26, 57], [20, 55]], "Yemen": [[11.5, 42], [19, 40], [19, 55], [12, 53]], "Egypt": [[23, 24], [32.5, 24], [32.5, 35], [23, 37]],
"Nubia": [[13, 28], [24.5, 28], [24.5, 38], [13, 37]], "Aethiopia": [[4, 34], [16, 35], [16, 43], [12, 52], [4, 48]], "Africa": [[28, 7.5], [38, 7.5], [34, 20], [33.5, 26], [27, 26]],
"Maghreb": [[28, -13], [36.5, -10], [38, 9], [31, 9]], "Sahara": [[18, -17], [30, -14], [31, 8], [18, 8]], "Garamantes": [[18, 7], [30, 7], [30, 25], [18, 25]],
"Mali": [[9, -18], [19, -18], [19, 3], [9, 3]], "Guinea": [[3, -16], [11, -16], [11, 10], [3, 10]], "Hausa": [[8, 2], [18, 2], [18, 24], [8, 24]], "Kongo": [[-13, 8], [4, 8], [4, 20], [-13, 21]],
"Lunda": [[-14, 19], [4, 19], [4, 31], [-14, 31]], "Benguela": [[-24, 10], [-11, 11], [-11, 24], [-24, 22]], "Swahili": [[-14, 34], [4, 38], [4, 47], [-14, 46]], "Zimbabwe": [[-25, 24], [-14, 24], [-14, 41], [-25, 37]],
"Natal": [[-34, 24], [-24, 25], [-24, 36], [-31, 34]], "Cape": [[-36, 16], [-26, 14], [-26, 27], [-35, 28]], "Madagascar": [[-27, 42], [-11, 47], [-13, 52], [-26, 49]],
"Indus": [[23, 65], [35, 68], [35, 76], [27, 76], [22, 71]], "Ganges": [[22.5, 75], [31, 74.5], [28, 85], [27, 92], [21, 91], [22, 83]], "Gujarat": [[18.5, 67], [25, 67], [26, 76], [19, 77]],
"Deccan": [[13, 72], [22, 71.5], [23, 85], [18, 86], [13, 81]], "Tamil": [[5, 75], [15, 73], [15, 81.5], [6, 83]], "Kashmir": [[31, 72], [37, 71], [36, 80], [30, 81]],
"Tibet": [[27, 78], [36, 78], [37, 100], [28, 100]], "Tarim": [[35, 74], [44, 74], [44, 97], [37, 97]], "Mongolia": [[41, 88], [53, 88], [52, 118], [42, 118]], "Kazakh": [[43, 55], [55, 55], [54, 88], [44, 88]],
"Siberia": [[53, 58], [68, 60], [70, 130], [52, 130]], "Kamchatka": [[50, 128], [70, 128], [67, 190], [50, 165]], "Manchuria": [[40, 117], [53, 117], [52, 138], [42, 135]],
"Hexi": [[34, 95], [42, 95], [42, 108], [33, 107]], "Zhongyuan": [[32, 106], [41, 106], [41, 123], [32, 122]], "Shu": [[25, 99], [34, 101], [33, 111], [25, 110]], "Chu": [[25, 109], [33.5, 110], [33, 123], [25, 121]],
"Lingnan": [[18, 105], [26, 105], [26, 121], [21, 121], [18, 111]], "Taiwan": [[21, 118], [26, 119], [26, 124], [21, 123]], "Korea": [[33, 123], [42.5, 123], [42.5, 131], [34, 130.5]],
"Japan": [[30, 128.5], [35, 128.5], [42, 138], [41.5, 143], [34, 142]], "Kyushu": [[30, 128.5], [34.5, 128.5], [34.5, 132.5], [30, 132.5]], "Ezo": [[40.5, 138], [46, 139], [46, 149], [41, 146]], "Ryukyu": [[23, 122], [31, 128], [31, 132], [24, 129]],
"Burma": [[14, 92], [27, 92], [27, 99], [14, 99]], "Siam": [[6, 97], [20, 97], [20, 105], [8, 103]], "Khmer": [[8, 101], [17, 101], [17, 108.5], [8, 108]], "Vietnam": [[8, 104], [23.5, 102], [22, 110], [11, 111]],
"Malaya": [[-6, 95], [8, 94], [8, 105], [-6, 107]], "Java": [[-10, 104], [-4, 104], [-6, 118], [-10, 118]], "Borneo": [[-5, 107], [8, 108], [8, 120], [-5, 119]], "Moluccas": [[-11, 117], [4, 118], [4, 132], [-11, 132]],
"Philippines": [[5, 117], [20, 118], [19, 125], [5, 128]], "Papua": [[-12, 130], [1, 130], [-3, 153], [-12, 152]], "New Holland": [[-36, 112], [-10, 121], [-10, 143], [-33, 139]], "New South Wales": [[-44, 138], [-10, 141], [-25, 156], [-44, 151]],
"New Zealand": [[-48, 165], [-34, 171], [-37, 180], [-47, 175]], "Melanesia": [[-24, 152], [-3, 148], [-5, 172], [-24, 171]], "Tonga": [[-24, 175], [-11, 175], [-11, 192], [-24, 190]], "Tahiti": [[-26, 197], [-14, 197], [-13, 216], [-26, 216]],
"Marquesas": [[-13, 215], [-6, 215], [-6, 225], [-13, 225]], "Hawaii": [[16, 197], [25, 197], [25, 208], [16, 208]], "Rapa Nui": [[-31, 245], [-23, 245], [-23, 255], [-31, 255]], "Micronesia": [[2, 133], [20, 133], [16, 170], [2, 170]],
"Alaska": [[53, -170], [71, -167], [70, -141], [54, -132]], "Oregon": [[42, -126], [55, -134], [55, -115], [42, -114]], "California": [[31, -118], [43, -126], [43, -114], [33, -113]], "Rupert": [[50, -115], [69, -115], [63, -78], [50, -78]],
"Laurentia": [[43, -84], [51, -84], [52, -58], [44, -59], [42, -73]], "New England": [[40, -76], [47, -75], [47, -60], [40, -68]], "Virginia": [[33.5, -83], [41, -82], [41.5, -71], [34, -74]], "Carolina": [[25, -86], [36, -86], [36, -74], [26, -78]],
"Ohio": [[36, -91], [43, -91], [43, -79], [37, -80]], "Lakes": [[41, -94], [49, -94], [49, -78], [41, -79]], "Louisiana": [[28, -96], [38, -96], [38, -86], [29, -87]], "Dakota": [[39, -106], [50, -112], [50, -93], [39, -94]],
"Comancheria": [[29, -105], [38.5, -105], [38, -96], [30, -97]], "Pueblo": [[30, -115], [39, -114], [38, -103], [30, -104]], "Rockies": [[38, -116], [50, -117], [48, -105], [38, -104]],
"Mexico": [[16, -104], [23, -106], [23, -96.5], [16.5, -95]], "New Spain": [[21, -107], [32, -114], [30, -98], [22, -97]], "Maya": [[13.5, -95], [21.8, -92.5], [21.8, -86], [14, -86]], "Isthmus": [[6.5, -84], [15.5, -91], [15.5, -82], [9.5, -76.5]],
"Antilles": [[17, -86], [24, -85], [21, -67], [17, -67]], "Lesser Antilles": [[10, -67], [19, -68], [18, -58], [10, -59]], "New Granada": [[-1, -80], [12.5, -78], [12.5, -71], [1, -70]], "Venezuela": [[4, -73], [13, -73], [10.5, -59], [4, -60]],
"Guiana": [[1, -62], [9, -61], [5, -50], [0, -50]], "Quito": [[-6, -82], [2, -81], [1, -75], [-5, -76]], "Peru": [[-18.5, -77], [-5, -82], [-5, -75], [-15, -69]], "Charcas": [[-24, -71], [-14, -72], [-15, -61], [-23, -62]],
"Chile": [[-45, -76], [-23, -72], [-23, -67], [-44, -70]], "Patagonia": [[-56, -76], [-40, -74], [-40, -61], [-55, -63]], "La Plata": [[-40, -68], [-24, -66], [-25, -52], [-38, -55]], "Amazon": [[-11, -74], [2, -72], [2, -49], [-10, -50]],
"Bahia": [[-20, -48], [-3, -46], [-4, -33], [-19, -37]], "Minas": [[-33, -54], [-16, -55], [-17, -38], [-26, -45]], "Mato Grosso": [[-23, -61], [-10, -62], [-10, -48], [-22, -50]],
"West Sea": [[35, -6], [41, -2], [44.5, 5], [44, 10], [38, 16], [36, 11]], "East Sea": [[30.5, 11], [36, 11], [40, 18], [37.5, 28], [36.5, 36.5], [31, 35]], "Euxine": [[40.5, 27], [47, 28], [47, 40], [40.5, 42]], "North Sea": [[50, 0], [60, -5], [62, 5], [54, 9]],
"Baltic Sea": [[53.5, 10], [60, 16], [65.5, 22], [60, 30], [54, 21]], "Red Sea": [[12, 42], [30, 32], [28, 36], [13, 45]], "Persian Gulf": [[23, 52], [30, 47], [31, 50], [25, 60]], "Arabian Sea": [[8, 50], [25, 58], [24, 69], [8, 77]],
"Bay of Bengal": [[6, 79], [21, 86], [21, 93], [6, 97]], "South China Sea": [[2, 104], [21, 108], [22, 119], [5, 117]], "East China Sea": [[25, 119], [39, 118], [34, 130], [26, 129]], "Sea of Japan": [[35, 129], [43, 131], [45, 141], [37, 139]],
"Biscay": [[36, -13], [51, -13], [50, -1], [43, -2]], "Macaronesia": [[26, -20], [40, -30], [40, -9], [27, -12]], "Gulf of Mexico": [[18, -97], [30, -97], [30, -82], [21, -84]], "Caribbean": [[9, -84], [21, -87], [19, -60], [10, -60]]}

## Roads and sea lanes: [half their breadth in tiles, where they run].
const WAYS = {
"Royal Road": [1, [[38.4, 28], [38.5, 34], [38, 39], [36, 43], [32, 48]]], "Silk Road": [1, [[34, 109], [38, 102], [40, 95], [41.5, 87], [39.5, 76], [39.7, 67], [37.7, 62], [35.7, 51], [33.3, 44], [36, 37]]],
"Tea Horse Road": [1, [[30, 103], [30, 97], [29.6, 91], [28, 85], [26, 83]]], "Steppe Road": [2, [[47, 103], [48, 90], [46, 78], [46, 65], [48, 52], [48, 40], [48, 30], [47, 20]]], "Amber Road": [1, [[54.5, 20], [51, 17], [48, 17], [45.7, 13]]],
"Varangian Road": [1, [[59.5, 18], [60, 30], [57, 31], [50.5, 30.5], [46.5, 32], [43, 30], [41, 29]]], "Volga Road": [1, [[60, 31], [57, 40], [55, 49], [48, 46], [43, 49], [37, 51]]],
"Vinland": [2, [[60.4, 4], [62, -7], [64, -20], [61, -43], [65, -52], [60, -62], [53, -56], [50, -55]]], "Iceland Run": [2, [[60.4, 4], [62, -7], [64, -20]]], "Ocean Road": [1, [[36.5, -6.5], [39, -10], [43.5, -9.5], [48.5, -5.5], [50, -5]]],
"Purple Road": [2, [[33.3, 35], [35, 33], [35, 25], [36, 15], [37, 10], [37, 2], [36, -6]]], "Punt": [2, [[29, 33], [24, 36.5], [18, 39.5], [12.5, 43.5], [11.5, 50]]], "Nile": [1, [[31, 31], [26, 32.5], [21.5, 31], [18, 32], [15.6, 32.5], [12, 34], [10, 33]]],
"Incense Road": [1, [[31.5, 35], [26.5, 38], [21, 40], [15.5, 45], [15, 49]]], "Gold Road": [1, [[31.5, -4], [23.5, -5], [16.8, -3], [12, -9]]], "Pilgrim Road": [2, [[11.5, -9], [16.8, -3], [21, 1], [27, 3], [29, 10], [30, 20], [30, 31], [25, 37], [21.4, 39.8]]],
"Bornu Road": [1, [[13, 14], [19, 13], [26, 14], [32.8, 13]]], "Monsoon": [2, [[-9, 40], [2, 46], [12, 52], [17, 56], [22, 61], [23, 68], [15, 73], [9, 76]]], "Spice Road": [2, [[27, 34], [13, 44], [13, 55], [14, 70], [9, 76], [6, 81], [13, 81]]],
"Meluhha": [2, [[29.5, 48.5], [26.2, 51], [25.5, 57], [24.5, 63], [24.5, 67.5]]], "Srivijaya Road": [2, [[11, 80], [6, 82], [6, 95], [4, 99], [-3, 105], [-7, 110]]], "Nanyang": [2, [[23, 114], [16, 111], [10, 109], [3, 105], [-3, 106], [-7, 112]]],
"Treasure Voyages": [2, [[25, 120], [16, 111], [3, 105], [3, 100], [6, 92], [6, 81], [10, 75], [17, 60], [22, 59], [13, 46], [2, 46], [-4, 40]]], "Suma Oriental": [2, [[9, 76], [6, 92], [2, 102], [-6, 107], [-5, 120], [-3, 128]]],
"Macao Run": [2, [[2, 103], [10, 109], [22, 113.5], [26, 121], [33, 129.5]]], "Guinea Voyage": [2, [[38, -10], [28, -14], [15, -18], [7, -12], [4, -5], [5, 2], [3, 8], [-1, 9]]], "Canary Voyage": [2, [[37, -8], [32, -15], [28, -15]]],
"Cape Voyage": [2, [[38, -10], [28, -16], [15, -20], [0, -20], [-20, -15], [-35, 5], [-36, 19], [-33, 30], [-20, 38], [-4, 42], [5, 60], [10, 75]]], "Congo Voyage": [2, [[3, 8], [-6, 11], [-13, 12], [-22, 13]]],
"Brazil Voyage": [2, [[38, -10], [28, -17], [15, -22], [-5, -32], [-13, -37], [-23, -42]]], "Angola Passage": [2, [[-9, 12], [-14, 0], [-14, -20], [-12, -37]]], "Indies Voyage": [2, [[37, -8], [28, -17], [18, -40], [15, -60], [18, -70], [23, -83], [19, -95]]],
"Gulf Stream": [2, [[23, -82], [31, -78], [38, -65], [40, -40], [38, -20], [37, -9]]], "Plate Voyage": [2, [[-23, -42], [-35, -54], [-45, -62], [-54, -68], [-53, -76], [-40, -76], [-33, -73], [-12, -78], [8, -80]]],
"Manila Galleon": [2, [[17, -100], [13, -130], [13, -170], [13, -215], [14, -237]]], "Galleon Home": [2, [[14, 124], [25, 135], [38, 150], [40, 190], [39, 230], [30, 243], [17, 260]]], "Drake": [2, [[8, 280], [25, 248], [38, 236], [20, 205], [8, 150], [1, 128], [-8, 110], [-20, 70], [-35, 20], [0, -18], [30, -20], [50, -6]]],
"Atlantic Crossing": [3, [[50, -6], [48, -25], [45, -45], [42, -65]]], "Triangle": [3, [[50, -6], [30, -18], [5, -5], [10, -35], [17, -62], [32, -75], [42, -65]]], "Labrador Voyage": [2, [[51, -5], [55, -25], [60, -45], [64, -60], [60, -66]]], "White Sea Run": [2, [[53, 2], [62, 3], [71.5, 20], [70, 35], [65, 40]]],
"East India Voyage": [3, [[50, -6], [15, -22], [-20, -25], [-36, 18], [-35, 60], [-10, 85], [5, 95], [-6, 105], [22, 114]]], "Bengal Voyage": [3, [[-36, 18], [-25, 45], [-10, 60], [7, 80], [21, 88]]], "Botany Bay": [3, [[-36, 18], [-39, 80], [-40, 130], [-43, 147], [-34, 152]]],
"Cook": [3, [[-55, -68], [-30, 230], [-17, 210], [-20, 185], [-40, 175], [-34, 152]]], "Fur Trade": [3, [[49, 233], [35, 220], [21, 203], [19, 170], [18, 140], [21, 114]]], "Bering": [2, [[53, 159], [55, 175], [54, 195], [58, 210], [57, 225]]],
"Siberian Road": [1, [[56, 38], [57, 60], [56, 73], [56, 93], [52, 104], [52, 120], [56, 138]]], "Clipper": [3, [[41, -72], [10, -35], [-35, -45], [-57, -68], [-35, -80], [5, -105], [37, -124]]], "Pacific Mail": [3, [[37, -124], [28, -145], [21, -158], [28, -190], [35, -221], [31, -238]]],
"Kahiki": [2, [[21, 203], [5, 206], [-10, 210], [-17, 208]]], "Hawaiki": [3, [[-17, 208], [-19, 200], [-21, 190], [-28, 183], [-37, 176]]], "Marquesan Crossing": [2, [[-17, 210], [-13, 215], [-9, 220]]], "Lapita": [2, [[-17, 208], [-14, 190], [-18, 178], [-17, 168]]],
"Inca Road": [1, [[1, -77], [-3, -79], [-8, -78.5], [-13.5, -72], [-17, -68], [-24, -67], [-33, -70]]], "Spondylus Voyage": [1, [[-12, -77.5], [-6, -81], [-1, -81], [4, -78], [9, -80]]], "Turquoise Road": [1, [[19.4, -99], [24, -104], [30, -108], [35.5, -107]]],
"Maya Canoes": [1, [[21.5, -87], [18, -87.5], [15.8, -86], [15, -83.5], [9.5, -80]]], "Wampum Road": [1, [[43, -75], [41, -73], [38.5, -76]]], "Mississippi": [1, [[47, -94], [42, -91], [36, -90], [30, -91], [28, -89]]], "Santa Fe Trail": [1, [[39, -95], [38, -100], [36, -105]]],
"Oregon Trail": [1, [[39, -95], [41, -103], [43, -112], [45, -123]]], "Jade Road": [1, [[34, 109], [38, 102], [38, 88], [37, 79]]], "Pytheas": [1, [[43, 5], [40, 0], [36, -6], [43.5, -9.5], [49, -5], [57, -7]]], "Hanno": [1, [[36, -6], [31, -10], [24, -16], [15, -18], [8, -13]]]}

## Sets of countries that many shared.
const REALMS = {
"Rome": ["Italy", "Sardinia", "Gaul", "Iberia", "Greece", "Balkans", "Africa", "Maghreb", "Egypt", "Levant", "Anatolia", "West Sea", "East Sea"], "Christendom": ["Britain", "Gaul", "Iberia", "Italy", "Sardinia", "Germania", "Danube", "Balkans", "Greece", "Poland", "West Sea", "East Sea", "North Sea", "Biscay"],
"The North": ["Scandinavia", "Baltic", "Baltic Sea", "North Sea", "Britain"], "Islam": ["Maghreb", "Africa", "Egypt", "Levant", "Mesopotamia", "Arabia", "Yemen", "Persia", "Khorasan", "East Sea", "Red Sea", "Persian Gulf"], "Hindustan": ["Indus", "Ganges", "Gujarat", "Deccan", "Tamil", "Kashmir"],
"China": ["Zhongyuan", "Hexi", "Shu", "Chu", "Lingnan"], "Near East": ["Egypt", "Levant", "Mesopotamia", "Anatolia", "Persia"], "New World": ["Virginia", "New England", "Carolina", "Laurentia", "Ohio", "Louisiana", "New Spain", "Mexico", "Maya", "Isthmus", "Antilles", "Lesser Antilles", "New Granada", "Venezuela", "Guiana", "Quito", "Peru", "Charcas", "Chile", "La Plata", "Bahia", "Minas", "Caribbean", "Gulf of Mexico"],
"Old World": ["Rus", "Volga", "Scandinavia", "Baltic", "Baltic Sea", "Pontus", "Euxine", "Caucasus", "Anatolia", "Levant", "Mesopotamia", "Persia", "Arabia", "Yemen", "Egypt", "Africa", "Maghreb", "Iceland", "Macaronesia", "Lapland"], "Indies": ["Tamil", "Deccan", "Gujarat", "Ganges", "Indus", "Malaya", "Java", "Borneo", "Moluccas", "Philippines", "Lingnan", "Japan", "Arabian Sea", "Bay of Bengal", "South China Sea"],
"Coasts of Africa": ["Mali", "Guinea", "Kongo", "Benguela", "Cape", "Natal", "Zimbabwe", "Swahili", "Madagascar", "Aethiopia"], "South Seas": ["New Holland", "New South Wales", "New Zealand", "Melanesia", "Tonga", "Tahiti", "Marquesas", "Hawaii", "Micronesia", "Papua"],
"Steam": ["Christendom", "Old World", "New World", "Indies", "Coasts of Africa", "South Seas", "China", "Chu", "Korea", "Manchuria", "Siberia", "Kamchatka", "Kazakh", "Khorasan", "Sogdia", "Burma", "Siam", "Khmer", "Vietnam", "Alaska", "Oregon", "California", "Rupert", "Dakota", "Lakes", "Rockies", "Pueblo", "Comancheria", "Patagonia", "Greenland", "Amazon", "Mato Grosso", "Mongolia", "Atlantic Crossing", "Triangle", "East India Voyage", "Bengal Voyage", "Botany Bay", "Plate Voyage", "Pacific Mail", "Clipper", "Cook"]}

const KNOWN = {
"Gilgamesh": ["Mesopotamia", "Persian Gulf", "Levant", "Meluhha"], "Sargon": ["Mesopotamia", "Levant", "Persia", "Persian Gulf", "Meluhha"], "Hammurabi": ["Mesopotamia", "Levant", "Persia", "Persian Gulf", "Anatolia"],
"Ramses": ["Egypt", "Nubia", "Levant", "Anatolia", "Red Sea", "Mesopotamia", "Greece", "East Sea", "Punt", "Nile"], "David": ["Levant", "Egypt", "Mesopotamia", "Incense Road", "Red Sea", "Purple Road"], "Dido": ["Levant", "Africa", "Sardinia", "West Sea", "East Sea", "Iberia", "Greece", "Egypt", "Purple Road", "Ocean Road"],
"Ashurbanipal": ["Near East", "Caucasus", "Red Sea", "Persian Gulf", "Arabia", "Nubia", "East Sea"], "Nebuchadnezzar": ["Near East", "Persian Gulf", "Arabia", "Greece", "East Sea"], "Cyrus": ["Near East", "Khorasan", "Sogdia", "Caucasus", "Persian Gulf", "Royal Road", "Greece", "Indus"],
"Darius": ["Near East", "Khorasan", "Sogdia", "Indus", "Caucasus", "Greece", "Balkans", "Euxine", "Nubia", "Africa", "Persian Gulf", "Red Sea", "Royal Road", "Arabia"], "Tomyris": ["Kazakh", "Sogdia", "Khorasan", "Volga", "Persia", "Caucasus"],
"Leonidas": ["Greece", "Anatolia", "Balkans", "Italy", "East Sea", "Egypt", "Royal Road"], "Pericles": ["Greece", "Anatolia", "Balkans", "Italy", "Euxine", "Pontus", "East Sea", "Egypt", "Levant", "Africa", "West Sea"],
"Alexander": ["Greece", "Balkans", "Near East", "Italy", "Euxine", "East Sea", "Africa", "Royal Road", "Khorasan"], "Ashoka": ["Hindustan", "Khorasan", "Persia", "Bay of Bengal", "Greece", "Egypt", "Levant", "Royal Road", "Burma"], "QinShiHuang": ["China", "Korea", "Mongolia", "East China Sea", "Jade Road"],
"Julius": ["Rome", "Britain", "Germania", "Danube", "Nubia", "Mesopotamia", "Euxine", "Biscay", "Pytheas"], "Cleopatra": ["Rome", "Nubia", "Arabia", "Mesopotamia", "Red Sea", "Nile", "Spice Road", "Aethiopia"], "Amanirenas": ["Nubia", "Egypt", "Aethiopia", "Red Sea", "Levant", "Yemen", "East Sea", "Nile", "Italy"],
"Augustus": ["Rome", "Britain", "Germania", "Danube", "Nubia", "Mesopotamia", "Caucasus", "Euxine", "Arabia", "Biscay", "Red Sea", "Spice Road", "Amber Road", "North Sea"], "Boudicca": ["Britain", "Gaul", "North Sea", "Germania", "Italy", "Biscay", "West Sea"],
"Ezana": ["Aethiopia", "Nubia", "Yemen", "Red Sea", "Egypt", "Levant", "Arabia", "Greece", "East Sea", "Spice Road", "Tamil"], "Samudragupta": ["Hindustan", "Khorasan", "Tibet", "Bay of Bengal", "Persia", "Srivijaya Road", "Burma"],
"Attila": ["Danube", "Pontus", "Balkans", "Germania", "Volga", "Euxine", "Greece", "Italy", "Caucasus", "Steppe Road", "Poland", "Gaul"], "Justinian": ["Rome", "Euxine", "Caucasus", "Mesopotamia", "Persia", "Danube", "Nubia", "Aethiopia", "Yemen", "Red Sea", "Germania", "Pontus", "Britain", "Spice Road"],
"Pakal": ["Maya", "Mexico", "Isthmus", "Maya Canoes"], "Charlemagne": ["Christendom", "Baltic Sea", "Levant", "Egypt", "Maghreb", "Africa", "Anatolia"], "Harun": ["Islam", "Anatolia", "Caucasus", "Sogdia", "Indus", "Volga", "Greece", "Sardinia", "Iberia", "West Sea", "Monsoon", "Spice Road", "Silk Road", "Nubia", "Aethiopia"],
"Kupe": ["Tahiti", "Tonga", "Marquesas", "Hawaiki", "Marquesan Crossing", "Lapita"], "Otto": ["Christendom", "Scandinavia", "Baltic Sea", "Baltic", "Anatolia", "Levant"], "Rajaraja": ["Hindustan", "Bay of Bengal", "Arabian Sea", "Malaya", "Srivijaya Road", "Persian Gulf", "Burma", "Nanyang"],
"Stephen": ["Danube", "Balkans", "Germania", "Italy", "Poland", "Greece", "Rus", "Pontus", "Euxine", "Gaul", "Steppe Road"], "Cnut": ["The North", "Germania", "Gaul", "Iceland", "Poland", "Italy", "Iceland Run", "Rus", "Biscay", "Vinland"], "Harald": ["The North", "Iceland", "Germania", "Gaul", "Rus", "Greece", "Balkans", "Euxine", "Anatolia", "Italy", "Levant", "East Sea", "Varangian Road", "Vinland", "Greenland"],
"Conqueror": ["Britain", "Gaul", "Germania", "Biscay", "North Sea", "Scandinavia", "Italy", "Sardinia", "West Sea", "Iberia", "Greece"], "Jayavarman": ["Khmer", "Siam", "Vietnam", "Burma", "Malaya", "Lingnan", "South China Sea", "Java", "Tamil", "Srivijaya Road"],
"Saladin": ["Islam", "Anatolia", "Nubia", "Greece", "Caucasus", "Italy", "West Sea", "Sardinia", "Maghreb", "Spice Road", "Gaul"], "Tamar": ["Caucasus", "Anatolia", "Mesopotamia", "Persia", "Levant", "Euxine", "Pontus", "Greece", "Rus", "Volga"], "Genghis": ["Mongolia", "Manchuria", "Hexi", "Zhongyuan", "Tarim", "Kazakh", "Jade Road", "Sogdia", "Korea"],
"Ram": ["Siam", "Khmer", "Burma", "Vietnam", "Malaya", "Shu", "Lingnan", "South China Sea", "Bay of Bengal", "Tamil"], "Mansa": ["Mali", "Guinea", "Sahara", "Maghreb", "Hausa", "Egypt", "Red Sea", "Gold Road", "Pilgrim Road", "Iberia"], "Casimir": ["Poland", "Baltic", "Baltic Sea", "Germania", "Danube", "Rus", "Balkans", "Pontus", "Italy", "Gaul", "Euxine", "Scandinavia"],
"Gajah": ["Java", "Borneo", "Malaya", "Moluccas", "South China Sea", "Vietnam", "Khmer", "Siam", "Philippines", "Papua", "Lingnan", "Nanyang", "Srivijaya Road"], "Timur": ["Sogdia", "Khorasan", "Persia", "Mesopotamia", "Caucasus", "Kazakh", "Volga", "Tarim", "Kashmir", "Indus", "Ganges", "Anatolia", "Levant", "Silk Road", "Pontus", "Egypt"],
"Sejong": ["Korea", "Manchuria", "Japan", "Zhongyuan", "Chu", "Sea of Japan", "East China Sea", "Ryukyu", "Lingnan", "Mongolia", "Treasure Voyages"], "Pachacuti": ["Peru", "Charcas", "Quito", "Inca Road", "Spondylus Voyage"], "Hiawatha": ["Laurentia", "New England", "Lakes", "Ohio", "Wampum Road"],
"WuZetian": ["China", "Hexi", "Korea", "Japan", "Mongolia", "Tibet", "Sogdia", "Vietnam", "East China Sea", "South China Sea", "Jade Road"], "William": ["Christendom", "Old World", "Guinea", "Atlantic Crossing"],
"JohnII": ["Christendom", "Maghreb", "Africa", "Macaronesia", "Guinea", "Mali", "Guinea Voyage", "The North", "Egypt", "Levant", "Anatolia"], "Isabella": ["Christendom", "Maghreb", "Africa", "Macaronesia", "Canary Voyage", "Anatolia", "Egypt", "Levant"], "Askia": ["Mali", "Hausa", "Sahara", "Maghreb", "Guinea", "Egypt", "Arabia", "Red Sea", "Gold Road", "Pilgrim Road", "Bornu Road"],
"Moctezuma": ["Mexico", "Maya", "Turquoise Road", "Isthmus", "Gulf of Mexico"], "Suleyman": ["Islam", "Christendom", "Anatolia", "Caucasus", "Euxine", "Pontus", "Nubia", "Aethiopia", "Arabian Sea", "Gujarat", "Volga", "Rus", "Maghreb", "Spice Road", "Indies Voyage", "Sogdia"], "Akbar": ["Hindustan", "Khorasan", "Sogdia", "Persia", "Tibet", "Tarim", "Arabia", "Red Sea", "Arabian Sea", "Mesopotamia", "Bay of Bengal", "Burma", "Swahili"],
"Nobunaga": ["Japan", "Kyushu", "Korea", "Ezo", "Ryukyu", "Sea of Japan", "East China Sea", "Zhongyuan", "Chu", "Lingnan", "Macao Run", "Siam"], "Mansur": ["Maghreb", "Sahara", "Mali", "Iberia", "Africa", "Britain", "Gaul", "Italy", "Sardinia", "West Sea", "East Sea", "Egypt", "Anatolia", "Greece", "Macaronesia", "Gold Road", "Biscay", "Hausa"],
"Elizabeth": ["Christendom", "Old World", "Greenland", "Virginia", "Carolina", "New England", "Antilles", "Lesser Antilles", "Mexico", "Isthmus", "Caribbean", "Gulf of Mexico", "Guinea", "Mali", "Drake", "Labrador Voyage", "White Sea Run", "Indies Voyage", "Gulf Stream", "Plate Voyage", "Atlantic Crossing", "Bahia"],
"Nzinga": ["Kongo", "Lunda", "Benguela", "Congo Voyage", "Angola Passage", "Bahia", "Iberia", "Guinea"], "Gustavus": ["The North", "Christendom", "Old World", "Lapland", "Virginia", "New England", "Guinea", "White Sea Run", "Atlantic Crossing"], "MariaTheresa": ["Christendom", "Old World", "The North", "New World", "Indies", "Coasts of Africa", "Triangle", "Cape Voyage", "East India Voyage"],
"Frederick": ["Christendom", "Old World", "The North", "New World", "Indies", "Coasts of Africa", "Triangle", "Cape Voyage", "East India Voyage"], "Catherine": ["Christendom", "Old World", "The North", "Siberia", "Kamchatka", "Kazakh", "Alaska", "Manchuria", "Mongolia", "Zhongyuan", "New World", "Indies", "Coasts of Africa", "Siberian Road", "Bering", "Triangle", "East India Voyage"],
"Washington": ["Virginia", "New England", "Carolina", "Laurentia", "Ohio", "Lakes", "Louisiana", "Antilles", "Lesser Antilles", "Caribbean", "Gulf of Mexico", "Christendom", "The North", "Guinea", "Mali", "Macaronesia", "Atlantic Crossing", "Triangle", "Mississippi", "Mexico", "Isthmus", "Bahia"],
"Kamehameha": ["Hawaii", "Tahiti", "Marquesas", "Kahiki", "Fur Trade", "Oregon"], "Napoleon": ["Christendom", "Old World", "The North", "New World", "Indies", "Coasts of Africa", "South Seas", "Atlantic Crossing", "Triangle", "East India Voyage", "Bengal Voyage", "Botany Bay", "Plate Voyage", "Siberia", "Oregon", "California", "Mississippi", "China"],
"Bolivar": ["New World", "Christendom", "Patagonia", "Amazon", "Mato Grosso", "Atlantic Crossing", "Triangle", "Indies Voyage", "Gulf Stream", "Plate Voyage", "Mississippi", "Macaronesia", "Guinea", "California"], "Shaka": ["Natal", "Zimbabwe", "Cape", "Madagascar"], "Quanah": ["Comancheria", "Dakota", "Pueblo", "New Spain", "Louisiana", "Rockies", "Santa Fe Trail"],
"Lincoln": ["Steam"], "PedroII": ["Steam"]}

## The countries of the globe a world is laid over: {a name in LANDS: its tiles}. Worked out once for each size.
static var laid = {}
static func lands(w):
 var n = w.tiles.size()
 if laid.get("size") == n: return laid
 var out = {"size": n}
 var rows = []
 for k in LANDS:
  var low = Vector2(999, 999)
  var high = -low
  for p in LANDS[k]:
   low = low.min(Vector2(p[1], p[0]))
   high = high.max(Vector2(p[1], p[0]))
  rows.append([k, low, high, PackedVector2Array(LANDS[k].map(func(p): return Vector2(p[1], p[0])))])
  out[k] = PackedInt32Array()
 for i in n:
  var p = w.tiles[i].p
  var lat = rad_to_deg(asin(clampf(p.y, -1.0, 1.0)))
  var lon = rad_to_deg(atan2(p.x, p.z))
  # No country ends on a ruled line.
  var at = Vector2(lon + 1.1 * sin(lat * 0.9 + 1.3 * sin(lon * 0.31)), lat + 0.9 * sin(lon * 0.8 + 1.7 * sin(lat * 0.27)))
  for r in rows:
   for turn in [0.0, 360.0]:
    var q = Vector2(at.x + turn, at.y)
    if q.x < r[1].x or q.y < r[1].y or q.x > r[2].x or q.y > r[2].y: continue
    if Geometry2D.is_point_in_polygon(q, r[3]):
     out[r[0]].append(i)
     break
 laid = out
 return out

## The names behind a list, with every set opened.
static func open(names):
 var out = []
 for k in names:
  if REALMS.has(k):
   for j in open(REALMS[k]): if j not in out: out.append(j)
  elif k not in out: out.append(k)
 return out

static func spread(w, names):
 var all = lands(w)
 var out = {}
 for k in open(names):
  if all.has(k): for i in all[k]: out[i] = true
  elif WAYS.has(k):
   var stops = WAYS[k][1].map(func(h): return w.from_latlon(h[0], h[1]))
   var reach = maxi(1, roundi(WAYS[k][0] * sqrt(w.tiles.size() / 23042.0)))
   var last = -1
   for j in stops.size() - 1:
    var steps = maxi(1, ceili(stops[j].angle_to(stops[j + 1]) / deg_to_rad(1.0)))
    for n in steps + 1:
     last = w.locate(stops[j].slerp(stops[j + 1], float(n) / steps).normalized(), maxi(0, last))
     for i in w.patch(last, reach): out[i] = true
 return out

## How far, in degrees, a people of each age has news of the countries round its towns.
static func news(age): return 5.0 if age < 6 else (8.0 if age < 9 else (18.0 if age < 11 else 60.0))

## Whether the map is the real Earth, as the countries above need.
static func fits(s): return not s.get("map", {}).has("paint") and s.get("map", {}).get("type", "terra") == "terra"

## Everything the people `id` of scenario `s` has charts of when it begins, as {tile: true}.
static func seen(w, s, id):
 var row = s.peoples[id]
 if id == s.get("you", "") and row.get("look", "") == s.get("look", "-") and KNOWN.has(row.look): return spread(w, KNOWN[row.look])
 var near = cos(deg_to_rad(news(int(row.get("age", 5)))))
 var towns = places(row).map(func(h): return w.from_latlon(float(h[0]), float(h[1])))
 var friends = []
 for k in row.get("war", []) + row.get("allies", []) + row.get("pacts", {}).keys():
  if s.peoples.has(k): friends += places(s.peoples[k]).slice(0, 1).map(func(h): return w.from_latlon(float(h[0]), float(h[1])))
 var names = []
 for k in LANDS:
  var rim = LANDS[k]
  var pts = []
  for j in rim.size():
   var a = Vector2(rim[j][0], rim[j][1])
   var b = Vector2(rim[(j + 1) % rim.size()][0], rim[(j + 1) % rim.size()][1])
   for n in 3: pts.append(a.lerp(b, n / 3.0))
  var mid = pts.reduce(func(t, v): return t + v, Vector2.ZERO) / pts.size()
  pts = (pts + [mid]).map(func(v): return w.from_latlon(v.x, v.y))
  if towns.any(func(t): return holds(k, t) or pts.any(func(v): return v.dot(t) > near)) or friends.any(func(t): return holds(k, t)): names.append(k)
 return spread(w, names)

static func holds(k, v):
 var at = Vector2(rad_to_deg(atan2(v.x, v.z)), rad_to_deg(asin(clampf(v.y, -1.0, 1.0))))
 var rim = PackedVector2Array(LANDS[k].map(func(p): return Vector2(p[1], p[0])))
 return Geometry2D.is_point_in_polygon(at, rim) or Geometry2D.is_point_in_polygon(at + Vector2(360, 0), rim)

static func places(row):
 var out = row.get("cities", []).map(func(c): return c.at) + ([row.at] if row.has("at") else [])
 return out.filter(func(h): return h is Array)
